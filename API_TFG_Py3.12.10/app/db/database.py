from sqlalchemy import create_engine, inspect, text
from sqlalchemy.engine import make_url
from sqlalchemy.orm import declarative_base, sessionmaker

from app.core.config import settings


engine_kwargs: dict = {}
if settings.database_url.startswith("sqlite"):
    engine_kwargs["connect_args"] = {"check_same_thread": False}

engine = create_engine(settings.database_url, **engine_kwargs)
SessionLocal = sessionmaker(autocommit=False, autoflush=False, bind=engine)
Base = declarative_base()


def ensure_schema() -> None:
    from app.db import models  # noqa: F401

    _ensure_mysql_database_exists()

    try:
        Base.metadata.create_all(bind=engine)
    except RuntimeError as exc:
        if "cryptography" in str(exc):
            raise RuntimeError(
                "MySQL requires the 'cryptography' package when the server uses "
                "'caching_sha2_password' or 'sha256_password'. "
                "Install dependencies with 'pip install -r requirements.txt' "
                "or install 'cryptography' in the active virtual environment."
            ) from exc
        raise

    inspector = inspect(engine)
    table_names = inspector.get_table_names()
    if "users" not in table_names:
        return

    user_columns = {column["name"] for column in inspector.get_columns("users")}
    user_indexes = {index["name"] for index in inspector.get_indexes("users")}
    task_indexes = (
        {index["name"] for index in inspector.get_indexes("tasks")}
        if "tasks" in table_names
        else set()
    )
    task_list_columns = (
        {column["name"] for column in inspector.get_columns("task_lists")}
        if "task_lists" in table_names
        else set()
    )
    task_columns = (
        {column["name"] for column in inspector.get_columns("tasks")}
        if "tasks" in table_names
        else set()
    )

    with engine.begin() as connection:
        if "email" not in user_columns:
            connection.execute(text("ALTER TABLE users ADD COLUMN email VARCHAR(255) NULL"))

        if "ix_users_email" not in user_indexes:
            if connection.dialect.name == "sqlite":
                connection.execute(
                    text("CREATE UNIQUE INDEX IF NOT EXISTS ix_users_email ON users (email)")
                )
            else:
                connection.execute(text("CREATE UNIQUE INDEX ix_users_email ON users (email)"))

        if "task_lists" in table_names:
            for statement in _get_missing_task_list_column_statements(task_list_columns):
                connection.execute(text(statement))

        if "tasks" in table_names:
            for statement in _get_missing_task_column_statements(
                task_columns,
                connection.dialect.name,
            ):
                connection.execute(text(statement))
            connection.execute(text("UPDATE tasks SET content = '' WHERE content IS NULL"))

        if "tasks" in table_names and "ix_tasks_task_list_id" not in task_indexes:
            if connection.dialect.name == "sqlite":
                connection.execute(
                    text(
                        "CREATE INDEX IF NOT EXISTS ix_tasks_task_list_id ON tasks (task_list_id)"
                    )
                )
            else:
                connection.execute(
                    text("CREATE INDEX ix_tasks_task_list_id ON tasks (task_list_id)")
                )

    migrate_existing_tasks_to_lists()


def _ensure_mysql_database_exists() -> None:
    if not settings.database_url.startswith("mysql"):
        return

    database_url = make_url(settings.database_url)
    database_name = database_url.database

    if not database_name:
        return

    if not _is_safe_mysql_identifier(database_name):
        raise RuntimeError(
            "The MySQL database name in DATABASE_URL contains unsupported characters. "
            "Use only letters, numbers, '_' or '$'."
        )

    admin_engine = create_engine(
        database_url.set(database=""),
        pool_pre_ping=True,
    )

    try:
        with admin_engine.begin() as connection:
            connection.execute(
                text(
                    f"CREATE DATABASE IF NOT EXISTS `{database_name}` "
                    "CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci"
                )
            )
    except RuntimeError as exc:
        if "cryptography" in str(exc):
            raise RuntimeError(
                "MySQL requires the 'cryptography' package when the server uses "
                "'caching_sha2_password' or 'sha256_password'. "
                "Install dependencies with 'pip install -r requirements.txt' "
                "or install 'cryptography' in the active virtual environment."
            ) from exc
        raise
    finally:
        admin_engine.dispose()


def _is_safe_mysql_identifier(value: str) -> bool:
    return all(character.isalnum() or character in {"_", "$"} for character in value)


def _get_missing_task_column_statements(
    task_columns: set[str],
    dialect_name: str,
) -> list[str]:
    integer_type = "INTEGER" if dialect_name == "sqlite" else "INT"
    boolean_type = "BOOLEAN" if dialect_name == "sqlite" else "TINYINT(1)"

    statements: list[str] = []

    if "description" not in task_columns:
        statements.append(
            "ALTER TABLE tasks ADD COLUMN description VARCHAR(500) NOT NULL DEFAULT ''"
        )
    if "pos_x" not in task_columns:
        statements.append("ALTER TABLE tasks ADD COLUMN pos_x FLOAT NOT NULL DEFAULT 0")
    if "pos_y" not in task_columns:
        statements.append("ALTER TABLE tasks ADD COLUMN pos_y FLOAT NOT NULL DEFAULT 0")
    if "pos_z" not in task_columns:
        statements.append("ALTER TABLE tasks ADD COLUMN pos_z FLOAT NOT NULL DEFAULT 0")
    if "color" not in task_columns:
        statements.append(
            "ALTER TABLE tasks ADD COLUMN color VARCHAR(50) NOT NULL DEFAULT 'blue'"
        )
    if "completed" not in task_columns:
        statements.append(
            f"ALTER TABLE tasks ADD COLUMN completed {boolean_type} NOT NULL DEFAULT 0"
        )
    if "reminder_at" not in task_columns:
        statements.append("ALTER TABLE tasks ADD COLUMN reminder_at DATETIME NULL")
    if "content" not in task_columns:
        statements.append("ALTER TABLE tasks ADD COLUMN content VARCHAR(4000) NULL")
    if "task_list_id" not in task_columns:
        statements.append(
            f"ALTER TABLE tasks ADD COLUMN task_list_id {integer_type} NULL"
        )

    return statements


def _get_missing_task_list_column_statements(task_list_columns: set[str]) -> list[str]:
    statements: list[str] = []

    if "container_type" not in task_list_columns:
        statements.append(
            "ALTER TABLE task_lists ADD COLUMN container_type VARCHAR(20) "
            "NOT NULL DEFAULT 'task_list'"
        )

    return statements


def migrate_existing_tasks_to_lists() -> None:
    with engine.begin() as connection:
        user_rows = connection.execute(text("SELECT id FROM users")).mappings().all()

        for user_row in user_rows:
            user_id = user_row["id"]
            orphan_tasks = connection.execute(
                text(
                    "SELECT id FROM tasks "
                    "WHERE owner_id = :owner_id AND task_list_id IS NULL"
                ),
                {"owner_id": user_id},
            ).mappings().all()

            if not orphan_tasks:
                continue

            default_list = connection.execute(
                text(
                    "SELECT id FROM task_lists "
                    "WHERE owner_id = :owner_id AND name = :name "
                    "LIMIT 1"
                ),
                {"owner_id": user_id, "name": "Mis tareas"},
            ).mappings().first()

            if default_list is None:
                result = connection.execute(
                    text(
                        "INSERT INTO task_lists (name, description, color, owner_id) "
                        "VALUES (:name, :description, :color, :owner_id)"
                    ),
                    {
                        "name": "Mis tareas",
                        "description": "Lista creada automaticamente para tareas existentes",
                        "color": "orange",
                        "owner_id": user_id,
                    },
                )
                default_list_id = result.lastrowid
            else:
                default_list_id = default_list["id"]

            connection.execute(
                text(
                    "UPDATE tasks SET task_list_id = :task_list_id "
                    "WHERE owner_id = :owner_id AND task_list_id IS NULL"
                ),
                {
                    "task_list_id": default_list_id,
                    "owner_id": user_id,
                },
            )


def get_db():
    db = SessionLocal()
    try:
        yield db
    finally:
        db.close()
