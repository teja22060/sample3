from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session, joinedload

from app.database import get_db
from app.deps import get_current_user, get_workspace_membership
from app.models import User, WorkspaceMember, WorkspaceRole
from app.schemas import DashboardStats, MemberOut

router = APIRouter(prefix="/api/dashboard", tags=["dashboard"])


@router.get("/stats", response_model=DashboardStats)
def dashboard_stats(
    membership: WorkspaceMember = Depends(get_workspace_membership),
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
) -> DashboardStats:
    members = (
        db.query(WorkspaceMember)
        .options(joinedload(WorkspaceMember.user))
        .filter(WorkspaceMember.workspace_id == membership.workspace_id)
        .order_by(WorkspaceMember.joined_at.desc())
        .all()
    )
    admin_count = sum(1 for m in members if m.role == WorkspaceRole.admin)
    member_count = sum(1 for m in members if m.role == WorkspaceRole.member)
    my_workspaces_count = (
        db.query(WorkspaceMember).filter(WorkspaceMember.user_id == current_user.id).count()
    )
    recent = [
        MemberOut(
            id=m.id,
            user_id=m.user_id,
            email=m.user.email,
            full_name=m.user.full_name,
            role=m.role,
            joined_at=m.joined_at,
        )
        for m in members[:5]
    ]
    return DashboardStats(
        workspace_id=membership.workspace_id,
        workspace_name=membership.workspace.name,
        total_members=len(members),
        admin_count=admin_count,
        member_count=member_count,
        my_workspaces_count=my_workspaces_count,
        recent_members=recent,
    )
