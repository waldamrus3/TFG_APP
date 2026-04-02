from datetime import datetime
from typing import Literal

from pydantic import BaseModel, ConfigDict, Field, field_validator


class UserCreate(BaseModel):
    username: str = Field(min_length=3, max_length=50)
    email: str = Field(min_length=5, max_length=255)
    password: str = Field(min_length=4, max_length=72)

    @field_validator("email")
    @classmethod
    def validate_email(cls, value: str) -> str:
        email = value.strip().lower()
        if "@" not in email or "." not in email.split("@")[-1]:
            raise ValueError("Correo invalido")
        return email


class UserResponse(BaseModel):
    id: int
    username: str
    email: str | None = None

    model_config = ConfigDict(from_attributes=True)


class Token(BaseModel):
    access_token: str
    token_type: str = "bearer"


class MessageResponse(BaseModel):
    message: str


class TaskBase(BaseModel):
    title: str = Field(default="", max_length=255)
    description: str = Field(default="", max_length=500)
    pos_x: float = 0.0
    pos_y: float = 0.0
    pos_z: float = 0.0
    color: str = Field(default="blue", max_length=50)
    completed: bool = False
    reminder_at: datetime | None = None
    content: str = Field(default="", max_length=4000)
    task_list_id: int | None = None

    @field_validator("content", mode="before")
    @classmethod
    def normalize_content(cls, value: object) -> str:
        if value is None:
            return ""
        return str(value)


class TaskCreate(TaskBase):
    pass


class TaskResponse(TaskBase):
    id: int

    model_config = ConfigDict(from_attributes=True)


class TaskListBase(BaseModel):
    name: str = Field(min_length=1, max_length=255)
    description: str = Field(default="", max_length=500)
    color: str = Field(default="orange", max_length=50)
    container_type: Literal["task_list", "reminder", "notes"] = "task_list"


class TaskListCreate(TaskListBase):
    pass


class TaskListResponse(TaskListBase):
    id: int
    tasks: list[TaskResponse] = Field(default_factory=list)

    model_config = ConfigDict(from_attributes=True)


class PositionUpdate(BaseModel):
    pos_x: float
    pos_y: float
    pos_z: float


class WorldResponse(BaseModel):
    lists: list[TaskListResponse]
