import secrets
import string

from sqlalchemy.orm import Session

from app.models import Workspace


def generate_join_code(db: Session, length: int = 8) -> str:
    alphabet = string.ascii_uppercase + string.digits
    for _ in range(50):
        code = "".join(secrets.choice(alphabet) for _ in range(length))
        exists = db.query(Workspace).filter(Workspace.join_code == code).first()
        if not exists:
            return code
    raise RuntimeError("Could not generate unique join code")
