from sqlalchemy import Boolean, Column, DateTime, Float, ForeignKey, Integer, String
from sqlalchemy.orm import relationship

from app.db.database import Base


class UserDB(Base):
    __tablename__ = "users"

    id = Column(Integer, primary_key=True, index=True)
    username = Column(String(50), unique=True, index=True, nullable=False)
    email = Column(String(255), unique=True, index=True, nullable=True)
    password_hash = Column(String(255), nullable=False)

    task_lists = relationship(
        "TaskListDB",
        back_populates="owner",
        cascade="all, delete-orphan",
    )
    tasks = relationship(
        "TaskDB",
        back_populates="owner",
        cascade="all, delete-orphan",
    )


class ColorDB(Base):
    __tablename__ = "colors"

    id = Column(Integer, primary_key=True, index=True)
    name = Column(String(50), unique=True, index=True, nullable=False)

    task_lists = relationship("TaskListDB", back_populates="color_entry")
    tasks = relationship("TaskDB", back_populates="color_entry")


class TaskListDB(Base):
    __tablename__ = "task_lists"

    id = Column(Integer, primary_key=True, index=True)
    name = Column(String(255), index=True, nullable=False)
    description = Column(String(500), default="", nullable=False)
    color_id = Column(Integer, ForeignKey("colors.id"), index=True, nullable=False)
    container_type = Column(String(20), default="task_list", nullable=False)
    owner_id = Column(Integer, ForeignKey("users.id"), index=True, nullable=False)

    owner = relationship("UserDB", back_populates="task_lists")
    color_entry = relationship("ColorDB", back_populates="task_lists")
    tasks = relationship(
        "TaskDB",
        back_populates="task_list",
        cascade="all, delete-orphan",
    )

    @property
    def color(self) -> str:
        return self.color_entry.name if self.color_entry is not None else "orange"


class TaskDB(Base):
    __tablename__ = "tasks"

    id = Column(Integer, primary_key=True, index=True)
    title = Column(String(255), index=True, nullable=False)
    description = Column(String(500), default="", nullable=False)
    pos_x = Column(Float, default=0.0, nullable=False)
    pos_y = Column(Float, default=0.0, nullable=False)
    pos_z = Column(Float, default=0.0, nullable=False)
    color_id = Column(Integer, ForeignKey("colors.id"), index=True, nullable=False)
    completed = Column(Boolean, default=False, nullable=False)
    reminder_at = Column(DateTime(timezone=True), nullable=True)
    content = Column(String(4000), nullable=True)
    owner_id = Column(Integer, ForeignKey("users.id"), index=True, nullable=False)
    task_list_id = Column(Integer, ForeignKey("task_lists.id"), index=True, nullable=True)

    owner = relationship("UserDB", back_populates="tasks")
    color_entry = relationship("ColorDB", back_populates="tasks")
    task_list = relationship("TaskListDB", back_populates="tasks")

    @property
    def color(self) -> str:
        return self.color_entry.name if self.color_entry is not None else "blue"


class RevokedTokenDB(Base):
    __tablename__ = "revoked_tokens"

    id = Column(Integer, primary_key=True, index=True)
    jti = Column(String(64), unique=True, index=True, nullable=False)
    expires_at = Column(DateTime(timezone=True), nullable=False)
