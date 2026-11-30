from __future__ import annotations

import json
import logging
from collections.abc import AsyncIterator
from datetime import datetime, timezone
from typing import Any
from uuid import UUID

import openai
from openai import AsyncOpenAI
from sqlalchemy.orm import Session

from app.config import get_settings
from app.database import SessionLocal
from app.mcp_client import MCPToolRegistry
from app.models import Conversation, Message

logger = logging.getLogger(__name__)

DEFAULT_TITLE = "New chat"
TOOL_RESULT_PREVIEW_CHARS = 2000

SYSTEM_PROMPT = (
    "You are a helpful assistant in a team workspace chat.\n"
    "- For the current date or time, or time in any timezone, ALWAYS call the time__ tools; "
    "never guess.\n"
    "- For recent events, facts you are unsure about, or anything on the web, call ddg__search "
    "(and ddg__fetch_content to read a page), then answer from the results and mention the "
    "source URLs.\n"
    "- Answer in Markdown. Be concise."
)


def sse(event: dict[str, Any]) -> str:
    return f"data: {json.dumps(event, default=str)}\n\n"


def _history_for_openai(messages: list[Message], limit: int) -> list[dict[str, Any]]:
    window = messages[-limit:]
    # Never start mid tool-exchange: OpenAI rejects tool messages without their assistant call.
    while window and window[0].role != "user":
        window = window[1:]

    out: list[dict[str, Any]] = [{"role": "system", "content": SYSTEM_PROMPT}]
    for m in window:
        if m.role == "user":
            out.append({"role": "user", "content": m.content or ""})
        elif m.role == "assistant":
            entry: dict[str, Any] = {"role": "assistant", "content": m.content}
            if m.tool_calls:
                entry["tool_calls"] = m.tool_calls
            out.append(entry)
        elif m.role == "tool":
            out.append(
                {"role": "tool", "tool_call_id": m.tool_call_id or "", "content": m.content or ""}
            )
    return out


def _save_message(db: Session, conversation_id: UUID, **fields: Any) -> Message:
    message = Message(conversation_id=conversation_id, **fields)
    db.add(message)
    conversation = db.get(Conversation, conversation_id)
    if conversation is not None:
        conversation.updated_at = datetime.now(timezone.utc)
    db.commit()
    db.refresh(message)
    return message


async def stream_reply(
    *, conversation_id: UUID, user_content: str, registry: MCPToolRegistry | None
) -> AsyncIterator[str]:
    """Persist the user message, then stream the assistant reply (running MCP tools as needed)."""
    settings = get_settings()
    client = AsyncOpenAI(api_key=settings.openai_api_key)
    # Own session: FastAPI closes request-scoped dependencies before a StreamingResponse finishes.
    db = SessionLocal()
    partial_content = ""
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

        tools: list[dict[str, Any]] = []
        if registry is not None:
            await registry.wait_ready()
            tools = registry.openai_tools

        for _round in range(settings.chat_max_tool_rounds + 1):
            stored = (
                db.query(Message)
                .filter(Message.conversation_id == conversation_id)
                .order_by(Message.created_at.asc())
                .all()
            )
            history = _history_for_openai(stored, settings.chat_history_limit)
            request: dict[str, Any] = {
                "model": settings.openai_model,
                "messages": history,
                "stream": True,
            }
            # After the last allowed tool round, force a plain answer.
            if tools and _round < settings.chat_max_tool_rounds:
                request["tools"] = tools

            partial_content = ""
            pending_calls: dict[int, dict[str, str]] = {}
            stream = await client.chat.completions.create(**request)
            async for chunk in stream:
                if not chunk.choices:
                    continue
                delta = chunk.choices[0].delta
                if delta.content:
                    partial_content += delta.content
                    yield sse({"type": "token", "content": delta.content})
                for call in delta.tool_calls or []:
                    entry = pending_calls.setdefault(
                        call.index, {"id": "", "name": "", "arguments": ""}
                    )
                    if call.id:
                        entry["id"] = call.id
                    if call.function:
                        if call.function.name:
                            entry["name"] += call.function.name
                        if call.function.arguments:
                            entry["arguments"] += call.function.arguments

            if not pending_calls:
                assistant = _save_message(
                    db, conversation_id, role="assistant", content=partial_content
                )
                partial_content = ""
                yield sse({"type": "done", "message_id": str(assistant.id)})
                return

            calls = [pending_calls[i] for i in sorted(pending_calls)]
            tool_calls_payload = [
                {
                    "id": c["id"],
                    "type": "function",
                    "function": {"name": c["name"], "arguments": c["arguments"] or "{}"},
                }
                for c in calls
            ]
            _save_message(
                db,
                conversation_id,
                role="assistant",
                content=partial_content or None,
                tool_calls=tool_calls_payload,
            )
            partial_content = ""

            for call in tool_calls_payload:
                name = call["function"]["name"]
                yield sse(
                    {
                        "type": "tool_call",
                        "id": call["id"],
                        "name": name,
                        "arguments": call["function"]["arguments"],
                    }
                )
                try:
                    arguments = json.loads(call["function"]["arguments"])
                    if not isinstance(arguments, dict):
                        raise ValueError("arguments must be an object")
                except ValueError:
                    result = "Error: tool arguments were not valid JSON"
                else:
                    result = (
                        await registry.call(name, arguments)
                        if registry is not None
                        else "Error: tools are unavailable"
                    )
                _save_message(
                    db,
                    conversation_id,
                    role="tool",
                    content=result,
                    tool_call_id=call["id"],
                    tool_name=name,
                )
                yield sse(
                    {
                        "type": "tool_result",
                        "id": call["id"],
                        "name": name,
                        "content": result[:TOOL_RESULT_PREVIEW_CHARS],
                    }
                )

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
        logger.exception("Chat stream failed")
        yield sse({"type": "error", "message": "Something went wrong generating the reply."})
    finally:
        # Client disconnected mid-answer: keep what was already generated.
        if partial_content:
            try:
                _save_message(db, conversation_id, role="assistant", content=partial_content)
            except Exception:
                logger.exception("Could not save partial assistant message")
        db.close()
