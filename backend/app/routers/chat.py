from uuid import UUID

from fastapi import APIRouter, Depends, HTTPException, Request, status
from fastapi.responses import StreamingResponse
from sqlalchemy.orm import Session, joinedload

from app.config import get_settings
from app.database import get_db
from app.deps import get_workspace_membership
from app.models import Conversation, WorkspaceMember, WorkspaceRole
from app.schemas import (
    ChatEngine,
    ChatRequest,
    ConversationCreate,
    ConversationDetail,
    ConversationOut,
    ConversationUpdate,
    MessageOut,
)
from app.services.chat import DEFAULT_TITLE, stream_reply
from app.services.chat_langgraph import stream_reply_langgraph

router = APIRouter(prefix="/api/chat", tags=["chat"])


def _conversation_out(c: Conversation) -> ConversationOut:
    return ConversationOut(
        id=c.id,
        title=c.title,
        engine=c.engine,
        created_by_user_id=c.created_by_user_id,
        created_by_name=c.creator.full_name if c.creator else None,
        created_at=c.created_at,
        updated_at=c.updated_at,
    )


def _get_conversation(
    db: Session, conversation_id: UUID, membership: WorkspaceMember
) -> Conversation:
    conversation = (
        db.query(Conversation)
        .options(joinedload(Conversation.creator))
        .filter(
            Conversation.id == conversation_id,
            Conversation.workspace_id == membership.workspace_id,
        )
        .first()
    )
    if conversation is None:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Conversation not found")
    return conversation


def _require_owner_or_admin(conversation: Conversation, membership: WorkspaceMember) -> None:
    if (
        conversation.created_by_user_id != membership.user_id
        and membership.role != WorkspaceRole.admin
    ):
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="Only the creator or a workspace admin can change this conversation",
        )


@router.get("/conversations", response_model=list[ConversationOut])
def list_conversations(
    engine: ChatEngine | None = None,
    membership: WorkspaceMember = Depends(get_workspace_membership),
    db: Session = Depends(get_db),
) -> list[ConversationOut]:
    query = (
        db.query(Conversation)
        .options(joinedload(Conversation.creator))
        .filter(Conversation.workspace_id == membership.workspace_id)
    )
    if engine is not None:
        query = query.filter(Conversation.engine == engine)
    rows = query.order_by(Conversation.updated_at.desc()).all()
    return [_conversation_out(c) for c in rows]


@router.post(
    "/conversations", response_model=ConversationOut, status_code=status.HTTP_201_CREATED
)
def create_conversation(
    body: ConversationCreate,
    membership: WorkspaceMember = Depends(get_workspace_membership),
    db: Session = Depends(get_db),
) -> ConversationOut:
    conversation = Conversation(
        workspace_id=membership.workspace_id,
        created_by_user_id=membership.user_id,
        title=(body.title or DEFAULT_TITLE).strip() or DEFAULT_TITLE,
        engine=body.engine,
    )
    db.add(conversation)
    db.commit()
    return _conversation_out(_get_conversation(db, conversation.id, membership))


@router.get("/conversations/{conversation_id}", response_model=ConversationDetail)
def get_conversation(
    conversation_id: UUID,
    membership: WorkspaceMember = Depends(get_workspace_membership),
    db: Session = Depends(get_db),
) -> ConversationDetail:
    conversation = _get_conversation(db, conversation_id, membership)
    base = _conversation_out(conversation)
    return ConversationDetail(
        **base.model_dump(),
        messages=[MessageOut.model_validate(m) for m in conversation.messages],
    )


@router.patch("/conversations/{conversation_id}", response_model=ConversationOut)
def rename_conversation(
    conversation_id: UUID,
    body: ConversationUpdate,
    membership: WorkspaceMember = Depends(get_workspace_membership),
    db: Session = Depends(get_db),
) -> ConversationOut:
    conversation = _get_conversation(db, conversation_id, membership)
    _require_owner_or_admin(conversation, membership)
    conversation.title = body.title.strip()
    db.commit()
    return _conversation_out(_get_conversation(db, conversation_id, membership))


@router.delete("/conversations/{conversation_id}", status_code=status.HTTP_204_NO_CONTENT)
def delete_conversation(
    conversation_id: UUID,
    membership: WorkspaceMember = Depends(get_workspace_membership),
    db: Session = Depends(get_db),
) -> None:
    conversation = _get_conversation(db, conversation_id, membership)
    _require_owner_or_admin(conversation, membership)
    db.delete(conversation)
    db.commit()


@router.post("/conversations/{conversation_id}/messages")
async def send_message(
    conversation_id: UUID,
    body: ChatRequest,
    request: Request,
    membership: WorkspaceMember = Depends(get_workspace_membership),
    db: Session = Depends(get_db),
) -> StreamingResponse:
    """Append a user message and stream the assistant reply as Server-Sent Events."""
    if not get_settings().openai_api_key:
        raise HTTPException(
            status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
            detail="OPENAI_API_KEY is not configured on the server",
        )
    conversation = _get_conversation(db, conversation_id, membership)
    if conversation.engine == "langgraph":
        stream = stream_reply_langgraph(
            conversation_id=conversation_id,
            user_content=body.content,
            registry=getattr(request.app.state, "mcp_lg", None),
        )
    else:
        stream = stream_reply(
            conversation_id=conversation_id,
            user_content=body.content,
            registry=getattr(request.app.state, "mcp", None),
        )
    return StreamingResponse(
        stream,
        media_type="text/event-stream",
        headers={"Cache-Control": "no-cache", "X-Accel-Buffering": "no"},
    )


@router.get("/tools")
def list_tools(
    request: Request,
    engine: ChatEngine = "openai",
    _membership: WorkspaceMember = Depends(get_workspace_membership),
) -> dict:
    if engine == "langgraph":
        lg_registry = getattr(request.app.state, "mcp_lg", None)
        if lg_registry is None:
            return {"servers": {}, "tools": []}
        return {"servers": lg_registry.server_status(), "tools": lg_registry.tool_names}
    registry = getattr(request.app.state, "mcp", None)
    if registry is None:
        return {"servers": {}, "tools": []}
    return {
        "servers": registry.server_status(),
        "tools": [t["function"]["name"] for t in registry.openai_tools],
    }
