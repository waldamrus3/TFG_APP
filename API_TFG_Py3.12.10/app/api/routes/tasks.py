from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session

from app.core.security import get_current_user
from app.crud.task import (
    create_task,
    create_task_list,
    delete_task,
    delete_task_list,
    get_or_create_default_task_list,
    get_task_by_id,
    get_task_list_by_id,
    get_task_lists_by_user,
    get_tasks_by_user,
    list_colors,
    update_task,
    update_task_list,
    update_task_position,
)
from app.db.database import get_db
from app.db.models import UserDB
from app.schemas.schemas import (
    ColorResponse,
    PositionUpdate,
    TaskCreate,
    TaskListCreate,
    TaskListResponse,
    TaskResponse,
    WorldResponse,
)

router = APIRouter(tags=["tasks"])


@router.get("/colors", response_model=list[ColorResponse])
def read_colors(db: Session = Depends(get_db)) -> list[ColorResponse]:
    return list_colors(db)


@router.get("/task-lists", response_model=list[TaskListResponse])
def read_task_lists(
    current_user: UserDB = Depends(get_current_user),
    db: Session = Depends(get_db),
) -> list[TaskListResponse]:
    return get_task_lists_by_user(db, current_user.id)


@router.post("/task-lists", response_model=TaskListResponse, status_code=201)
def create_task_list_endpoint(
    task_list: TaskListCreate,
    current_user: UserDB = Depends(get_current_user),
    db: Session = Depends(get_db),
) -> TaskListResponse:
    try:
        return create_task_list(db, task_list, current_user.id)
    except ValueError as exc:
        raise HTTPException(status_code=400, detail=str(exc)) from exc


@router.put("/task-lists/{task_list_id}", response_model=TaskListResponse)
def update_task_list_endpoint(
    task_list_id: int,
    updated_task_list: TaskListCreate,
    current_user: UserDB = Depends(get_current_user),
    db: Session = Depends(get_db),
) -> TaskListResponse:
    db_task_list = get_task_list_by_id(db, task_list_id, current_user.id)
    if db_task_list is None:
        raise HTTPException(status_code=404, detail="Lista no encontrada")

    try:
        return update_task_list(db, db_task_list, updated_task_list)
    except ValueError as exc:
        raise HTTPException(status_code=400, detail=str(exc)) from exc


@router.delete("/task-lists/{task_list_id}")
def delete_task_list_endpoint(
    task_list_id: int,
    current_user: UserDB = Depends(get_current_user),
    db: Session = Depends(get_db),
) -> dict[str, str]:
    db_task_list = get_task_list_by_id(db, task_list_id, current_user.id)
    if db_task_list is None:
        raise HTTPException(status_code=404, detail="Lista no encontrada")

    delete_task_list(db, db_task_list)
    return {"message": "Lista eliminada"}


@router.get("/tasks", response_model=list[TaskResponse])
def read_tasks(
    current_user: UserDB = Depends(get_current_user),
    db: Session = Depends(get_db),
) -> list[TaskResponse]:
    return get_tasks_by_user(db, current_user.id)


@router.post("/tasks", response_model=TaskResponse, status_code=201)
def create_task_endpoint(
    task: TaskCreate,
    current_user: UserDB = Depends(get_current_user),
    db: Session = Depends(get_db),
) -> TaskResponse:
    target_list_id = task.task_list_id
    if target_list_id is None:
        target_list_id = get_or_create_default_task_list(db, current_user.id).id
    elif get_task_list_by_id(db, target_list_id, current_user.id) is None:
        raise HTTPException(status_code=404, detail="Lista no encontrada")

    try:
        return create_task(db, task, current_user.id, target_list_id)
    except ValueError as exc:
        raise HTTPException(status_code=400, detail=str(exc)) from exc


@router.post("/task-lists/{task_list_id}/tasks", response_model=TaskResponse, status_code=201)
def create_task_in_list_endpoint(
    task_list_id: int,
    task: TaskCreate,
    current_user: UserDB = Depends(get_current_user),
    db: Session = Depends(get_db),
) -> TaskResponse:
    db_task_list = get_task_list_by_id(db, task_list_id, current_user.id)
    if db_task_list is None:
        raise HTTPException(status_code=404, detail="Lista no encontrada")

    try:
        return create_task(db, task, current_user.id, db_task_list.id)
    except ValueError as exc:
        raise HTTPException(status_code=400, detail=str(exc)) from exc


@router.put("/tasks/{task_id}", response_model=TaskResponse)
def update_task_endpoint(
    task_id: int,
    updated_task: TaskCreate,
    current_user: UserDB = Depends(get_current_user),
    db: Session = Depends(get_db),
) -> TaskResponse:
    db_task = get_task_by_id(db, task_id, current_user.id)
    if db_task is None:
        raise HTTPException(status_code=404, detail="Tarea no encontrada")

    target_list_id = updated_task.task_list_id or db_task.task_list_id
    if target_list_id is None:
        target_list_id = get_or_create_default_task_list(db, current_user.id).id

    if get_task_list_by_id(db, target_list_id, current_user.id) is None:
        raise HTTPException(status_code=404, detail="Lista no encontrada")

    try:
        return update_task(db, db_task, updated_task, target_list_id)
    except ValueError as exc:
        raise HTTPException(status_code=400, detail=str(exc)) from exc


@router.put("/tasks/{task_id}/position")
def update_position_endpoint(
    task_id: int,
    position: PositionUpdate,
    current_user: UserDB = Depends(get_current_user),
    db: Session = Depends(get_db),
) -> dict[str, str]:
    db_task = get_task_by_id(db, task_id, current_user.id)
    if db_task is None:
        raise HTTPException(status_code=404, detail="Tarea no encontrada")

    update_task_position(db, db_task, position)
    return {"message": "Posicion actualizada correctamente"}


@router.delete("/tasks/{task_id}")
def delete_task_endpoint(
    task_id: int,
    current_user: UserDB = Depends(get_current_user),
    db: Session = Depends(get_db),
) -> dict[str, str]:
    db_task = get_task_by_id(db, task_id, current_user.id)
    if db_task is None:
        raise HTTPException(status_code=404, detail="Tarea no encontrada")

    delete_task(db, db_task)
    return {"message": "Tarea eliminada"}


@router.get("/world", response_model=WorldResponse)
def get_world(
    current_user: UserDB = Depends(get_current_user),
    db: Session = Depends(get_db),
) -> WorldResponse:
    return WorldResponse(lists=get_task_lists_by_user(db, current_user.id))
