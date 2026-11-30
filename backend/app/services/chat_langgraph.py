"""Chat engine built on LangChain + LangGraph (`create_agent`) with MCP tools.

Same SSE contract and DB persistence as `app.services.chat` (the raw OpenAI SDK engine), so the
frontend renders both identically. History is rebuilt from the `messages` table on every turn;
the agent graph itself is stateless (no checkpointer).
"""

from __future__ import annotations

import json
import logging
from collections.abc import AsyncIterator
from typing import Any
from uuid import UUID

import openai
from langchain.agents import create_agent
from langchain_core.messages import AIMessage, AIMessageChunk, ToolMessage
from langchain_openai import ChatOpenAI
from langgraph.errors import GraphRecursionError

from app.config import get_settings
from app.database import SessionLocal
from app.lg_mcp import LangGraphToolRegistry
from app.models import Conversation, Message
from app.services.chat import (
    DEFAULT_TITLE,
    SYSTEM_PROMPT,
    TOOL_RESULT_PREVIEW_CHARS,
    _history_for_openai,
    _save_message,
    sse,
)

logger = logging.getLogger(__name__)


def _text(content: Any) -> str:
    """Flatten LangChain message content (str or list of content blocks) to plain text."""
    if isinstance(content, str):
        return content
    if isinstance(content, list):
        parts: list[str] = []
        for block in content:
            if isinstance(block, str):
                parts.append(block)
            elif isinstance(block, dict) and block.get("type") == "text":
                parts.append(str(block.get("text", "")))
        return "".join(parts)
    return ""


async def stream_reply_langgraph(
    *, conversation_id: UUID, user_content: str, registry: LangGraphToolRegistry | None
) -> AsyncIterator[str]:
    """Persist the user message, then stream the agent's reply (running MCP tools as needed)."""
    settings = get_settings()
    db = SessionLocal()
    partial_content = ""
    # tool_call id -> tool name, for calls whose result has not been saved yet.
    pending_calls: dict[str, str] = {}
    try:
        conversation = db.get(Conversation, conversation_id)
        if conversation is None:
            yield sse({"type": "error", "message": "Conversation not found"})
            return

        user_message = _save_message(db, conversation_id, role="user", content=user_content)
        if conversation.title == DEFAULT_TITLE:
            conversation.title = user_content.strip().replace("\n", " ")[:60] or DEFAULT_TITLE
            db.commit()
        yield sse(
            {
                "type": "start",
                "user_message_id": str(user_message.id),
                "title": conversation.title,
            }
        )

        tools = []
        if registry is not None:
            await registry.wait_ready()
            tools = registry.tools

        stored = (
            db.query(Message)
            .filter(Message.conversation_id == conversation_id)
            .order_by(Message.created_at.asc())
            .all()
        )
        # Reuse the OpenAI-format history (windowing, tool-exchange safety); the agent gets the
        # system prompt separately, and LangChain converts the OpenAI-style dicts itself.
        history = _history_for_openai(stored, settings.chat_history_limit)[1:]

        agent = create_agent(
            model=ChatOpenAI(
                model=settings.openai_model, api_key=settings.openai_api_key, streaming=True
            ),
            tools=tools,
            system_prompt=SYSTEM_PROMPT,
        )
        # Each tool round is two graph steps (model -> tools); +1 for the final answer.
        config = {"recursion_limit": 2 * (settings.chat_max_tool_rounds + 1) + 1}

        async for mode, data in agent.astream(
            {"messages": history}, config=config, stream_mode=["messages", "updates"]
        ):
            if mode == "messages":
                chunk, metadata = data
                if (
                    isinstance(chunk, AIMessageChunk)
                    and metadata.get("langgraph_node") == "model"
                ):
                    delta = _text(chunk.content)
                    if delta:
                        partial_content += delta
                        yield sse({"type": "token", "content": delta})
                continue

            for update in data.values():
                if not isinstance(update, dict):
                    continue
                for message in update.get("messages", []):
                    if isinstance(message, AIMessage):
                        calls = [
                            {
                                "id": c["id"],
                                "type": "function",
                                "function": {"name": c["name"], "arguments": json.dumps(c["args"])},
                            }
                            for c in message.tool_calls
                        ]
                        saved = _save_message(
                            db,
                            conversation_id,
                            role="assistant",
                            content=_text(message.content) or None,
                            tool_calls=calls or None,
                        )
                        partial_content = ""
                        if not calls:
                            yield sse({"type": "done", "message_id": str(saved.id)})
                            return
                        for call in calls:
                            pending_calls[call["id"]] = call["function"]["name"]
                            yield sse(
                                {
                                    "type": "tool_call",
                                    "id": call["id"],
                                    "name": call["function"]["name"],
                                    "arguments": call["function"]["arguments"],
                                }
                            )
                    elif isinstance(message, ToolMessage):
                        result = _text(message.content)
                        pending_calls.pop(message.tool_call_id, None)
                        _save_message(
                            db,
                            conversation_id,
                            role="tool",
                            content=result,
                            tool_call_id=message.tool_call_id,
                            tool_name=message.name,
                        )
                        yield sse(
                            {
                                "type": "tool_result",
                                "id": message.tool_call_id,
                                "name": message.name,
                                "content": result[:TOOL_RESULT_PREVIEW_CHARS],
                            }
                        )

        yield sse({"type": "error", "message": "Agent finished without a reply"})
    except GraphRecursionError:
        yield sse({"type": "error", "message": "Tool loop limit reached"})
    except openai.AuthenticationError:
        logger.error("OpenAI rejected the API key")
        yield sse({"type": "error", "message": "OpenAI API key is invalid. Check OPENAI_API_KEY in .env."})
    except openai.RateLimitError:
        yield sse({"type": "error", "message": "OpenAI rate limit or quota exceeded."})
    except openai.OpenAIError as exc:
        logger.exception("OpenAI request failed")
        yield sse({"type": "error", "message": f"OpenAI error: {type(exc).__name__}"})
    except Exception:
        logger.exception("LangGraph chat stream failed")
        yield sse({"type": "error", "message": "Something went wrong generating the reply."})
    finally:
        # A stored assistant tool_calls message must always have a result for every call, or the
        # next turn is rejected by OpenAI. Close out calls interrupted by an error or a disconnect.
        for call_id, name in pending_calls.items():
            try:
                _save_message(
                    db,
                    conversation_id,
                    role="tool",
                    content="Error: tool call was interrupted before it finished",
                    tool_call_id=call_id,
                    tool_name=name,
                )
            except Exception:
                logger.exception("Could not close out interrupted tool call")
        # Client disconnected mid-answer: keep what was already generated.
        if partial_content:
            try:
                _save_message(db, conversation_id, role="assistant", content=partial_content)
            except Exception:
                logger.exception("Could not save partial assistant message")
        db.close()
