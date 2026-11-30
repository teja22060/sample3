from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.orm import Session

from app.database import get_db
from app.deps import get_current_user, get_workspace_membership, require_workspace_admin
from app.models import User, Workspace, WorkspaceMember, WorkspaceRole
from app.schemas import WorkspaceCreate, WorkspaceJoin, WorkspaceOut
from app.utils import generate_join_code

router = APIRouter(prefix="/api/workspaces", tags=["workspaces"])


@router.get("", response_model=list[WorkspaceOut])
def list_my_workspaces(
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
) -> list[WorkspaceOut]:
    memberships = (
        db.query(WorkspaceMember)
        .filter(WorkspaceMember.user_id == current_user.id)
        .all()
    )
    result: list[WorkspaceOut] = []
    for m in memberships:
        ws = db.get(Workspace, m.workspace_id)
        if ws:
            result.append(
                WorkspaceOut(
                    id=ws.id,
                    name=ws.name,
                    join_code=ws.join_code if m.role == WorkspaceRole.admin else "***",
                    created_at=ws.created_at,
                    my_role=m.role,
                )
            )
    return result


@router.post("", response_model=WorkspaceOut, status_code=status.HTTP_201_CREATED)
def create_workspace(
    body: WorkspaceCreate,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
) -> WorkspaceOut:
    workspace = Workspace(
        name=body.name,
        join_code=generate_join_code(db),
        created_by_user_id=current_user.id,
    )
    db.add(workspace)
    db.flush()
    db.add(
        WorkspaceMember(
            workspace_id=workspace.id,
            user_id=current_user.id,
            role=WorkspaceRole.admin,
        )
    )
    db.commit()
    db.refresh(workspace)
    return WorkspaceOut(
        id=workspace.id,
        name=workspace.name,
        join_code=workspace.join_code,
        created_at=workspace.created_at,
        my_role=WorkspaceRole.admin,
    )


@router.post("/join", response_model=WorkspaceOut)
def join_workspace(
    body: WorkspaceJoin,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
) -> WorkspaceOut:
    code = body.join_code.strip().upper()
    workspace = db.query(Workspace).filter(Workspace.join_code == code).first()
    if not workspace:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Invalid join code")

    existing = (
        db.query(WorkspaceMember)
        .filter(
            WorkspaceMember.workspace_id == workspace.id,
            WorkspaceMember.user_id == current_user.id,
        )
        .first()
    )
    if existing:
        return WorkspaceOut(
            id=workspace.id,
            name=workspace.name,
            join_code="***",
            created_at=workspace.created_at,
            my_role=existing.role,
        )

    membership = WorkspaceMember(
        workspace_id=workspace.id,
        user_id=current_user.id,
        role=WorkspaceRole.member,
    )
    db.add(membership)
    db.commit()
    return WorkspaceOut(
        id=workspace.id,
        name=workspace.name,
        join_code="***",
        created_at=workspace.created_at,
        my_role=WorkspaceRole.member,
    )


@router.get("/current", response_model=WorkspaceOut)
def get_current_workspace(
    membership: WorkspaceMember = Depends(get_workspace_membership),
) -> WorkspaceOut:
    ws = membership.workspace
    return WorkspaceOut(
        id=ws.id,
        name=ws.name,
        join_code=ws.join_code if membership.role == WorkspaceRole.admin else "***",
        created_at=ws.created_at,
        my_role=membership.role,
    )


@router.post("/current/regenerate-join-code", response_model=WorkspaceOut)
def regenerate_join_code(
    membership: WorkspaceMember = Depends(require_workspace_admin),
    db: Session = Depends(get_db),
) -> WorkspaceOut:
    ws = membership.workspace
    ws.join_code = generate_join_code(db)
    db.commit()
    db.refresh(ws)
    return WorkspaceOut(
        id=ws.id,
        name=ws.name,
        join_code=ws.join_code,
        created_at=ws.created_at,
        my_role=membership.role,
    )
