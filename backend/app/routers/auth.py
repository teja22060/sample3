from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.orm import Session, joinedload

from app.database import get_db
from app.deps import get_current_user
from app.models import User, Workspace, WorkspaceMember, WorkspaceRole
from app.schemas import (
    LoginRequest,
    RegisterRequest,
    TokenResponse,
    UserOut,
    WorkspaceMembershipOut,
)
from app.security import create_access_token, hash_password, verify_password
from app.utils import generate_join_code

router = APIRouter(prefix="/api/auth", tags=["auth"])


def _user_out(user: User) -> UserOut:
    memberships = [
        WorkspaceMembershipOut(
            workspace_id=m.workspace_id,
            workspace_name=m.workspace.name,
            join_code=m.workspace.join_code,
            role=m.role,
        )
        for m in user.memberships
        if m.workspace is not None
    ]
    return UserOut(
        id=user.id,
        email=user.email,
        full_name=user.full_name,
        created_at=user.created_at,
        memberships=memberships,
    )


@router.post("/register", response_model=TokenResponse, status_code=status.HTTP_201_CREATED)
def register(body: RegisterRequest, db: Session = Depends(get_db)) -> TokenResponse:
    existing = db.query(User).filter(User.email == body.email.lower()).first()
    if existing:
        raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail="Email already registered")

    user = User(
        email=body.email.lower(),
        full_name=body.full_name,
        hashed_password=hash_password(body.password),
    )
    db.add(user)
    db.flush()

    workspace_name = body.workspace_name or f"{body.full_name.split()[0]}'s Workspace"
    workspace = Workspace(
        name=workspace_name,
        join_code=generate_join_code(db),
        created_by_user_id=user.id,
    )
    db.add(workspace)
    db.flush()

    db.add(
        WorkspaceMember(
            workspace_id=workspace.id,
            user_id=user.id,
            role=WorkspaceRole.admin,
        )
    )
    db.commit()

    token = create_access_token(user_id=user.id, email=user.email)
    return TokenResponse(access_token=token)


@router.post("/login", response_model=TokenResponse)
def login(body: LoginRequest, db: Session = Depends(get_db)) -> TokenResponse:
    user = db.query(User).filter(User.email == body.email.lower()).first()
    if not user or not verify_password(body.password, user.hashed_password):
        raise HTTPException(status_code=status.HTTP_401_UNAUTHORIZED, detail="Invalid email or password")
    token = create_access_token(user_id=user.id, email=user.email)
    return TokenResponse(access_token=token)


@router.get("/me", response_model=UserOut)
def me(current_user: User = Depends(get_current_user), db: Session = Depends(get_db)) -> UserOut:
    user = (
        db.query(User)
        .options(joinedload(User.memberships).joinedload(WorkspaceMember.workspace))
        .filter(User.id == current_user.id)
        .first()
    )
    assert user is not None
    return _user_out(user)
