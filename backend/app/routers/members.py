from uuid import UUID

from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.orm import Session, joinedload

from app.database import get_db
from app.deps import require_workspace_admin
from app.models import WorkspaceMember, WorkspaceRole
from app.schemas import MemberOut, MemberRoleUpdate

router = APIRouter(prefix="/api/members", tags=["members"])


def _member_out(m: WorkspaceMember) -> MemberOut:
    return MemberOut(
        id=m.id,
        user_id=m.user_id,
        email=m.user.email,
        full_name=m.user.full_name,
        role=m.role,
        joined_at=m.joined_at,
    )


@router.get("", response_model=list[MemberOut])
def list_members(
    membership: WorkspaceMember = Depends(require_workspace_admin),
    db: Session = Depends(get_db),
) -> list[MemberOut]:
    members = (
        db.query(WorkspaceMember)
        .options(joinedload(WorkspaceMember.user))
        .filter(WorkspaceMember.workspace_id == membership.workspace_id)
        .order_by(WorkspaceMember.joined_at.asc())
        .all()
    )
    return [_member_out(m) for m in members]


@router.put("/{member_id}", response_model=MemberOut)
def update_member_role(
    member_id: UUID,
    body: MemberRoleUpdate,
    membership: WorkspaceMember = Depends(require_workspace_admin),
    db: Session = Depends(get_db),
) -> MemberOut:
    target = (
        db.query(WorkspaceMember)
        .options(joinedload(WorkspaceMember.user))
        .filter(
            WorkspaceMember.id == member_id,
            WorkspaceMember.workspace_id == membership.workspace_id,
        )
        .first()
    )
    if not target:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Member not found")

    if target.user_id == membership.user_id and body.role != WorkspaceRole.admin:
        admin_count = (
            db.query(WorkspaceMember)
            .filter(
                WorkspaceMember.workspace_id == membership.workspace_id,
                WorkspaceMember.role == WorkspaceRole.admin,
            )
            .count()
        )
        if admin_count <= 1:
            raise HTTPException(
                status_code=status.HTTP_400_BAD_REQUEST,
                detail="Cannot demote the last admin",
            )

    target.role = body.role
    db.commit()
    db.refresh(target)
    return _member_out(target)


@router.delete("/{member_id}", status_code=status.HTTP_204_NO_CONTENT)
def remove_member(
    member_id: UUID,
    membership: WorkspaceMember = Depends(require_workspace_admin),
    db: Session = Depends(get_db),
) -> None:
    target = (
        db.query(WorkspaceMember)
        .filter(
            WorkspaceMember.id == member_id,
            WorkspaceMember.workspace_id == membership.workspace_id,
        )
        .first()
    )
    if not target:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Member not found")

    if target.user_id == membership.user_id:
        raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail="Cannot remove yourself")

    if target.role == WorkspaceRole.admin:
        admin_count = (
            db.query(WorkspaceMember)
            .filter(
                WorkspaceMember.workspace_id == membership.workspace_id,
                WorkspaceMember.role == WorkspaceRole.admin,
            )
            .count()
        )
        if admin_count <= 1:
            raise HTTPException(
                status_code=status.HTTP_400_BAD_REQUEST,
                detail="Cannot remove the last admin",
            )

    db.delete(target)
    db.commit()
