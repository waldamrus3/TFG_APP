from sqlalchemy.orm import Session

from app.core.security import get_password_hash, verify_password
from app.db.models import UserDB
from app.schemas.schemas import UserCreate


def get_user_by_username(db: Session, username: str) -> UserDB | None:
    return db.query(UserDB).filter(UserDB.username == username).first()


def get_user_by_email(db: Session, email: str) -> UserDB | None:
    return db.query(UserDB).filter(UserDB.email == email).first()


def create_user(db: Session, user_data: UserCreate) -> UserDB:
    new_user = UserDB(
        username=user_data.username,
        email=user_data.email,
        password_hash=get_password_hash(user_data.password),
    )
    db.add(new_user)
    db.commit()
    db.refresh(new_user)
    return new_user


def authenticate_user(
    db: Session,
    username: str,
    password: str,
) -> UserDB | None:
    user = get_user_by_username(db, username)
    if user is None:
        return None
    if not verify_password(password, user.password_hash):
        return None
    return user
