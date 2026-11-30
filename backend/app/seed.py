from sqlalchemy.orm import Session

from app.models import User, Workspace, WorkspaceMember, WorkspaceRole
from app.security import hash_password
from app.utils import generate_join_code

SEED_PASSWORD = "Test@1234"
DEFAULT_WORKSPACE_NAME = "Acme Inc"


def seed_default_data(db: Session) -> None:
    admin = db.query(User).filter(User.email == "admin@example.com").first()
    if not admin:
        admin = User(
            email="admin@example.com",
            full_name="Admin User",
            hashed_password=hash_password(SEED_PASSWORD),
        )
        db.add(admin)
        db.flush()

    member = db.query(User).filter(User.email == "user@example.com").first()
    if not member:
        member = User(
            email="user@example.com",
            full_name="Regular User",
            hashed_password=hash_password(SEED_PASSWORD),
        )
        db.add(member)
        db.flush()

    workspace = (
        db.query(Workspace)
        .filter(Workspace.name == DEFAULT_WORKSPACE_NAME, Workspace.created_by_user_id == admin.id)
        .first()
    )
    if not workspace:
        # Prefer a stable demo join code if free; otherwise generate.
        preferred = "ACME2024"
        existing_code = db.query(Workspace).filter(Workspace.join_code == preferred).first()
        join_code = preferred if not existing_code else generate_join_code(db)
        workspace = Workspace(
            name=DEFAULT_WORKSPACE_NAME,
            join_code=join_code,
            created_by_user_id=admin.id,
        )
        db.add(workspace)
        db.flush()

    admin_membership = (
        db.query(WorkspaceMember)
        .filter(WorkspaceMember.workspace_id == workspace.id, WorkspaceMember.user_id == admin.id)
        .first()
    )
    if not admin_membership:
        db.add(
            WorkspaceMember(
                workspace_id=workspace.id,
                user_id=admin.id,
                role=WorkspaceRole.admin,
            )
        )

    member_membership = (
        db.query(WorkspaceMember)
        .filter(WorkspaceMember.workspace_id == workspace.id, WorkspaceMember.user_id == member.id)
        .first()
    )
    if not member_membership:
        db.add(
            WorkspaceMember(
                workspace_id=workspace.id,
                user_id=member.id,
                role=WorkspaceRole.member,
            )
        )

    db.commit()
