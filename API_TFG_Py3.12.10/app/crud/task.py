from sqlalchemy import func, select
from sqlalchemy.orm import Session
from sqlalchemy.orm import selectinload

from app.db.color_catalog import DEFAULT_TASK_COLOR, DEFAULT_TASK_LIST_COLOR
from app.db.models import ColorDB, TaskDB, TaskListDB
from app.schemas.schemas import PositionUpdate, TaskCreate, TaskListCreate


def get_tasks_by_user(db: Session, user_id: int) -> list[TaskDB]:
    return list(
        db.execute(
            select(TaskDB)
            .options(selectinload(TaskDB.color_entry))
            .where(TaskDB.owner_id == user_id)
            .order_by(TaskDB.id.asc())
        )
        .scalars()
        .all()
    )


def get_task_lists_by_user(db: Session, user_id: int) -> list[TaskListDB]:
    return (
        db.execute(
            select(TaskListDB)
            .options(
                selectinload(TaskListDB.color_entry),
                selectinload(TaskListDB.tasks).selectinload(TaskDB.color_entry),
            )
            .where(TaskListDB.owner_id == user_id)
            .order_by(TaskListDB.id.asc())
        )
        .scalars()
        .unique()
        .all()
    )


def get_task_list_by_id(db: Session, task_list_id: int, user_id: int) -> TaskListDB | None:
    return (
        db.execute(
            select(TaskListDB)
            .options(
                selectinload(TaskListDB.color_entry),
                selectinload(TaskListDB.tasks).selectinload(TaskDB.color_entry),
            )
            .where(TaskListDB.id == task_list_id, TaskListDB.owner_id == user_id)
        )
        .scalars()
        .unique()
        .first()
    )


def get_or_create_default_task_list(db: Session, user_id: int) -> TaskListDB:
    default_list = (
        db.query(TaskListDB)
        .filter(TaskListDB.owner_id == user_id, TaskListDB.name == "Mis tareas")
        .first()
    )
    if default_list is not None:
        return default_list

    default_list = TaskListDB(
        name="Mis tareas",
        description="Lista creada automaticamente para tareas existentes",
        color_id=get_color_by_name_or_raise(db, DEFAULT_TASK_LIST_COLOR).id,
        container_type="task_list",
        owner_id=user_id,
    )
    db.add(default_list)
    db.commit()
    db.refresh(default_list)
    return default_list


def create_task_list(db: Session, task_list: TaskListCreate, user_id: int) -> TaskListDB:
    color = resolve_color(
        db,
        color_id=task_list.color_id,
        default_name=DEFAULT_TASK_LIST_COLOR,
    )
    payload = task_list.model_dump(exclude={"color_id"})
    new_task_list = TaskListDB(
        **payload,
        color_id=color.id,
        owner_id=user_id,
    )
    db.add(new_task_list)
    db.commit()
    db.refresh(new_task_list)
    return get_task_list_by_id(db, new_task_list.id, user_id) or new_task_list


def update_task_list(
    db: Session,
    db_task_list: TaskListDB,
    task_list: TaskListCreate,
) -> TaskListDB:
    color = resolve_color(
        db,
        color_id=task_list.color_id,
        default_name=DEFAULT_TASK_LIST_COLOR,
    )
    payload = task_list.model_dump(exclude={"color_id"})
    for field, value in payload.items():
        setattr(db_task_list, field, value)
    db_task_list.color_id = color.id

    db.commit()
    db.refresh(db_task_list)
    return get_task_list_by_id(db, db_task_list.id, db_task_list.owner_id) or db_task_list


def delete_task_list(db: Session, db_task_list: TaskListDB) -> None:
    db.delete(db_task_list)
    db.commit()


def get_task_by_id(db: Session, task_id: int, user_id: int) -> TaskDB | None:
    return (
        db.execute(
            select(TaskDB)
            .options(selectinload(TaskDB.color_entry))
            .where(TaskDB.id == task_id, TaskDB.owner_id == user_id)
        )
        .scalars()
        .first()
    )


def create_task(db: Session, task: TaskCreate, user_id: int, task_list_id: int) -> TaskDB:
    task_list = get_task_list_by_id(db, task_list_id, user_id)
    if task_list is None:
        raise ValueError("Lista no encontrada")

    task_data = _normalize_task_payload(
        db,
        task,
        task_list.container_type,
    )
    new_task = TaskDB(
        **task_data,
        owner_id=user_id,
        task_list_id=task_list_id,
    )
    db.add(new_task)
    db.commit()
    db.refresh(new_task)
    return new_task


def update_task(db: Session, db_task: TaskDB, task: TaskCreate, task_list_id: int) -> TaskDB:
    task_list = get_task_list_by_id(db, task_list_id, db_task.owner_id)
    if task_list is None:
        raise ValueError("Lista no encontrada")

    for field, value in _normalize_task_payload(db, task, task_list.container_type).items():
        setattr(db_task, field, value)
    db_task.task_list_id = task_list_id

    db.commit()
    db.refresh(db_task)
    return db_task


def update_task_position(
    db: Session,
    db_task: TaskDB,
    position: PositionUpdate,
) -> TaskDB:
    db_task.pos_x = position.pos_x
    db_task.pos_y = position.pos_y
    db_task.pos_z = position.pos_z
    db.commit()
    db.refresh(db_task)
    return db_task


def delete_task(db: Session, db_task: TaskDB) -> None:
    db.delete(db_task)
    db.commit()


def list_colors(db: Session) -> list[ColorDB]:
    return list(
        db.execute(select(ColorDB).order_by(ColorDB.id.asc())).scalars().all()
    )


def get_color_by_id(db: Session, color_id: int) -> ColorDB | None:
    return db.get(ColorDB, color_id)


def get_color_by_name(db: Session, color_name: str) -> ColorDB | None:
    normalized_name = color_name.strip().lower()
    return (
        db.execute(
            select(ColorDB).where(func.lower(ColorDB.name) == normalized_name)
        )
        .scalars()
        .first()
    )


def get_color_by_name_or_raise(db: Session, color_name: str) -> ColorDB:
    color = get_color_by_name(db, color_name)
    if color is None:
        raise ValueError(f"Color no valido: {color_name}")
    return color


def resolve_color(
    db: Session,
    *,
    color_id: int | None,
    default_name: str,
) -> ColorDB:
    if color_id is not None:
        color = get_color_by_id(db, color_id)
        if color is None:
            raise ValueError("Color no encontrado")
        return color

    return get_color_by_name_or_raise(db, default_name)


def _normalize_task_payload(db: Session, task: TaskCreate, container_type: str) -> dict:
    resolved_color = resolve_color(
        db,
        color_id=task.color_id,
        default_name=DEFAULT_TASK_COLOR,
    )
    task_data = task.model_dump(exclude={"task_list_id"})
    task_data["color_id"] = resolved_color.id
    task_data["title"] = task_data["title"].strip()
    task_data["description"] = task_data["description"].strip()
    task_data["content"] = task_data["content"].strip()

    if container_type == "task_list":
        if not task_data["title"]:
            raise ValueError("El nombre de la tarea es obligatorio")
        task_data["reminder_at"] = None
        task_data["content"] = ""
        return task_data

    if container_type == "reminder":
        if not task_data["title"]:
            raise ValueError("El nombre del recordatorio es obligatorio")
        if task_data["reminder_at"] is None:
            raise ValueError("La fecha y hora del recordatorio son obligatorias")
        task_data["completed"] = False
        task_data["content"] = ""
        return task_data

    note_content = task_data["content"] or task_data["description"] or task_data["title"]
    note_content = note_content.strip()
    if not note_content:
        raise ValueError("La nota no puede estar vacia")

    task_data["content"] = note_content
    task_data["title"] = note_content[:80]
    task_data["description"] = ""
    task_data["completed"] = False
    task_data["reminder_at"] = None
    return task_data
