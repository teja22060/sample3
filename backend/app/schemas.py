from datetime import datetime
from typing import Any, Literal
from uuid import UUID

from pydantic import BaseModel, ConfigDict, EmailStr, Field

from app.models import WorkspaceRole

# Sample values for OpenAPI / Swagger UI (see seeded users in app/seed.py).
EXAMPLE_LOGIN = {"email": "admin@example.com", "password": "Test@1234"}
EXAMPLE_REGISTER = {
    "email": "newuser@example.com",
    "password": "Test@1234",
    "full_name": "New User",
    "workspace_name": "My Workspace",
}
EXAMPLE_WORKSPACE_CREATE = {"name": "Product Team"}
EXAMPLE_WORKSPACE_JOIN = {"join_code": "ACME2024"}
EXAMPLE_MEMBER_ROLE = {"role": "admin"}
EXAMPLE_CONVERSATION_CREATE = {"title": "Research assistant", "engine": "openai"}
EXAMPLE_CONVERSATION_RENAME = {"title": "Renamed chat"}
EXAMPLE_CHAT_MESSAGE = {"content": "What time is it in Tokyo?"}


def _body_example(example: dict[str, Any]) -> ConfigDict:
    return ConfigDict(json_schema_extra={"example": example, "examples": [example]})


class RegisterRequest(BaseModel):
    model_config = _body_example(EXAMPLE_REGISTER)

    email: EmailStr
    password: str = Field(min_length=8)
    full_name: str = Field(min_length=1, max_length=255)
    workspace_name: str | None = Field(default=None, max_length=255)


class LoginRequest(BaseModel):
    model_config = _body_example(EXAMPLE_LOGIN)

    email: EmailStr
    password: str


class TokenResponse(BaseModel):
    access_token: str
    token_type: str = "bearer"


class WorkspaceMembershipOut(BaseModel):
    workspace_id: UUID
    workspace_name: str
    join_code: str
    role: WorkspaceRole

    model_config = {"from_attributes": True}


class UserOut(BaseModel):
    id: UUID
    email: EmailStr
    full_name: str
    created_at: datetime
    memberships: list[WorkspaceMembershipOut] = []

    model_config = {"from_attributes": True}


class WorkspaceCreate(BaseModel):
    model_config = _body_example(EXAMPLE_WORKSPACE_CREATE)

    name: str = Field(min_length=1, max_length=255)


class WorkspaceJoin(BaseModel):
    model_config = _body_example(EXAMPLE_WORKSPACE_JOIN)

    join_code: str = Field(min_length=4, max_length=16)


class WorkspaceOut(BaseModel):
    id: UUID
    name: str
    join_code: str
    created_at: datetime
    my_role: WorkspaceRole | None = None

    model_config = {"from_attributes": True}


class MemberOut(BaseModel):
    id: UUID
    user_id: UUID
    email: EmailStr
    full_name: str
    role: WorkspaceRole
    joined_at: datetime


class MemberRoleUpdate(BaseModel):
    model_config = _body_example(EXAMPLE_MEMBER_ROLE)

    role: WorkspaceRole


ChatEngine = Literal["openai", "langgraph"]


class ConversationCreate(BaseModel):
    model_config = _body_example(EXAMPLE_CONVERSATION_CREATE)

    title: str | None = Field(default=None, max_length=255)
    engine: ChatEngine = "openai"


class ConversationUpdate(BaseModel):
    model_config = _body_example(EXAMPLE_CONVERSATION_RENAME)

    title: str = Field(min_length=1, max_length=255)


class ConversationOut(BaseModel):
    id: UUID
    title: str
    engine: ChatEngine
    created_by_user_id: UUID | None
    created_by_name: str | None
    created_at: datetime
    updated_at: datetime


class MessageOut(BaseModel):
    id: UUID
    role: str
    content: str | None
    tool_calls: list[dict] | None = None
    tool_call_id: str | None = None
    tool_name: str | None = None
    created_at: datetime

    model_config = {"from_attributes": True}


class ConversationDetail(ConversationOut):
    messages: list[MessageOut]


class ChatRequest(BaseModel):
    model_config = _body_example(EXAMPLE_CHAT_MESSAGE)

    content: str = Field(min_length=1, max_length=8000)


class DashboardStats(BaseModel):
    workspace_id: UUID
    workspace_name: str
    total_members: int
    admin_count: int
    member_count: int
    my_workspaces_count: int
    recent_members: list[MemberOut]
