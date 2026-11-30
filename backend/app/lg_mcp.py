"""MCP tools for the LangChain/LangGraph chat engine, via `langchain-mcp-adapters`.

Same MCP servers as `app.mcp_client` (DuckDuckGo, time). Sessions stay open for the app's
lifetime inside one task (anyio cancel scopes must exit in the task that entered them), so tool
calls reuse the running `uvx` process instead of spawning one per call.
"""

from __future__ import annotations

import asyncio
import logging
from contextlib import AsyncExitStack

from langchain_core.tools import BaseTool
from langchain_mcp_adapters.client import MultiServerMCPClient
from langchain_mcp_adapters.tools import load_mcp_tools

from app.mcp_client import MCP_SERVERS, MCPServerConfig

logger = logging.getLogger(__name__)


class LangGraphToolRegistry:
    def __init__(self, servers: tuple[MCPServerConfig, ...] = MCP_SERVERS) -> None:
        self._servers = servers
        self._client = MultiServerMCPClient(
            {
                cfg.key: {"transport": "stdio", "command": cfg.command, "args": list(cfg.args)}
                for cfg in servers
            }
        )
        self._tools: list[BaseTool] = []
        self._ready_servers: set[str] = set()
        self._ready = asyncio.Event()
        self._stop = asyncio.Event()
        self._task: asyncio.Task[None] | None = None

    # -- lifecycle ---------------------------------------------------------

    def start(self) -> None:
        if self._task is None:
            self._task = asyncio.create_task(self._run(), name="mcp-langgraph-registry")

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
            logger.warning("LangGraph MCP servers not ready after %ss; continuing without them", timeout)

    async def _run(self) -> None:
        stacks: list[AsyncExitStack] = []
        try:
            for cfg in self._servers:
                stack = AsyncExitStack()
                try:
                    session = await stack.enter_async_context(self._client.session(cfg.key))
                    tools = await load_mcp_tools(session, server_name=cfg.key)
                except Exception:
                    logger.exception("LangGraph MCP server %s failed to start; its tools are disabled", cfg.key)
                    await stack.aclose()
                    continue

                stacks.append(stack)
                self._ready_servers.add(cfg.key)
                for tool in tools:
                    # Same naming as the OpenAI engine (`ddg__search`) so one system prompt fits both.
                    tool.name = f"{cfg.key}__{tool.name}"
                    self._tools.append(tool)
                logger.info("LangGraph MCP server %s ready with %d tools", cfg.key, len(tools))
        finally:
            self._ready.set()

        await self._stop.wait()
        for stack in reversed(stacks):
            try:
                await stack.aclose()
            except Exception:
                logger.exception("Error closing LangGraph MCP server")

    # -- usage -------------------------------------------------------------

    @property
    def tools(self) -> list[BaseTool]:
        return list(self._tools)

    @property
    def tool_names(self) -> list[str]:
        return [t.name for t in self._tools]

    def server_status(self) -> dict[str, bool]:
        return {cfg.key: cfg.key in self._ready_servers for cfg in self._servers}
