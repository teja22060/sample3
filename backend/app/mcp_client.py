"""Bridge between stdio MCP servers (DuckDuckGo, time/timezone) and OpenAI function tools.

All MCP sessions are opened and closed inside one long-lived task (anyio cancel scopes
must exit in the task that entered them). The API stays responsive while `uvx` starts.
"""

from __future__ import annotations

import asyncio
import logging
from contextlib import AsyncExitStack
from dataclasses import dataclass
from typing import Any

from mcp import ClientSession, StdioServerParameters
from mcp.client.stdio import stdio_client

logger = logging.getLogger(__name__)

MAX_TOOL_RESULT_CHARS = 12_000


def _tool_schema(tool: Any) -> dict[str, Any]:
    # mcp 2.x exposes `input_schema`; mcp 1.x (needed by langchain-mcp-adapters) uses `inputSchema`.
    schema = getattr(tool, "input_schema", None) or getattr(tool, "inputSchema", None)
    return schema or {"type": "object", "properties": {}}


@dataclass(frozen=True)
class MCPServerConfig:
    key: str
    command: str
    args: tuple[str, ...]


MCP_SERVERS: tuple[MCPServerConfig, ...] = (
    # [browser] adds curl-cffi (Chrome TLS impersonation); the default httpx backend is blocked by DuckDuckGo.
    MCPServerConfig(
        key="ddg",
        command="uvx",
        args=(
            "--from",
            "duckduckgo-mcp-server[browser]",
            "duckduckgo-mcp-server",
            "--search-backend",
            "curl",
        ),
    ),
    MCPServerConfig(key="time", command="uvx", args=("mcp-server-time",)),
)


class MCPToolRegistry:
    def __init__(self, servers: tuple[MCPServerConfig, ...] = MCP_SERVERS) -> None:
        self._servers = servers
        self._sessions: dict[str, ClientSession] = {}
        self._tool_index: dict[str, tuple[str, str]] = {}
        self._openai_tools: list[dict[str, Any]] = []
        self._ready = asyncio.Event()
        self._stop = asyncio.Event()
        self._task: asyncio.Task[None] | None = None

    # -- lifecycle ---------------------------------------------------------

    def start(self) -> None:
        if self._task is None:
            self._task = asyncio.create_task(self._run(), name="mcp-registry")

    async def stop(self) -> None:
        self._stop.set()
        if self._task is not None:
            try:
                await asyncio.wait_for(self._task, timeout=15)
            except (asyncio.TimeoutError, asyncio.CancelledError):
                self._task.cancel()
            self._task = None

    async def wait_ready(self, timeout: float = 90.0) -> None:
        try:
            await asyncio.wait_for(self._ready.wait(), timeout)
        except asyncio.TimeoutError:
            logger.warning("MCP servers not ready after %ss; continuing without them", timeout)

    async def _run(self) -> None:
        stacks: list[AsyncExitStack] = []
        try:
            for cfg in self._servers:
                stack = AsyncExitStack()
                try:
                    params = StdioServerParameters(command=cfg.command, args=list(cfg.args))
                    read, write = await stack.enter_async_context(stdio_client(params))
                    session = await stack.enter_async_context(ClientSession(read, write))
                    await session.initialize()
                    listed = await session.list_tools()
                except Exception:
                    logger.exception("MCP server %s failed to start; its tools are disabled", cfg.key)
                    await stack.aclose()
                    continue

                stacks.append(stack)
                self._sessions[cfg.key] = session
                for tool in listed.tools:
                    openai_name = f"{cfg.key}__{tool.name}"
                    self._tool_index[openai_name] = (cfg.key, tool.name)
                    self._openai_tools.append(
                        {
                            "type": "function",
                            "function": {
                                "name": openai_name,
                                "description": (tool.description or tool.name)[:1024],
                                "parameters": _tool_schema(tool),
                            },
                        }
                    )
                logger.info("MCP server %s ready with %d tools", cfg.key, len(listed.tools))
        finally:
            self._ready.set()

        await self._stop.wait()
        for stack in reversed(stacks):
            try:
                await stack.aclose()
            except Exception:
                logger.exception("Error closing MCP server")

    # -- usage -------------------------------------------------------------

    @property
    def openai_tools(self) -> list[dict[str, Any]]:
        return list(self._openai_tools)

    def server_status(self) -> dict[str, bool]:
        return {cfg.key: cfg.key in self._sessions for cfg in self._servers}

    async def call(self, openai_name: str, arguments: dict[str, Any]) -> str:
        target = self._tool_index.get(openai_name)
        if target is None:
            return f"Error: unknown tool '{openai_name}'"
        server_key, tool_name = target
        session = self._sessions[server_key]
        try:
            result = await session.call_tool(tool_name, arguments=arguments)
        except Exception as exc:
            logger.exception("MCP tool %s failed", openai_name)
            return f"Error: tool '{openai_name}' failed ({type(exc).__name__})"

        text = "\n".join(
            part.text for part in result.content if getattr(part, "text", None)
        ).strip() or "(tool returned no text)"
        if len(text) > MAX_TOOL_RESULT_CHARS:
            text = text[:MAX_TOOL_RESULT_CHARS] + "\n...[truncated]"
        is_error = getattr(result, "is_error", getattr(result, "isError", False))
        return f"Error: {text}" if is_error else text
