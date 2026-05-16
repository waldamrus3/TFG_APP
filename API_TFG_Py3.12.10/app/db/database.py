from sqlalchemy import create_engine, inspect, text
from sqlalchemy.orm import declarative_base, sessionmaker

from app.core.config import settings
from app.db.color_catalog import COLOR_PALETTE, DEFAULT_TASK_COLOR, DEFAULT_TASK_LIST_COLOR


engine_kwargs: dict = {}
if settings.database_url.startswith("sqlite"):
    engine_kwargs["connect_args"] = {"check_same_thread": False}

engine = create_engine(settings.database_url, **engine_kwargs)
SessionLocal = sessionmaker(autocommit=False, autoflush=False, bind=engine)
Base = declarative_base()


def ensure_schema() -> None:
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
    task_list_indexes = (
        {index["name"] for index in inspector.get_indexes("task_lists")}
        if "task_lists" in table_names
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
    task_color_fk_exists = (
        _has_color_foreign_key(inspector, "tasks")
        if "tasks" in table_names
        else False
    )
    task_list_color_fk_exists = (
        _has_color_foreign_key(inspector, "task_lists")
        if "task_lists" in table_names
        else False
    )

    with engine.begin() as connection:
        _seed_color_catalog(connection)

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
            _populate_task_list_color_ids(connection, task_list_columns)
            if "color" in task_list_columns:
                _drop_legacy_color_column(connection, "task_lists")
                task_list_columns = set(task_list_columns)
                task_list_columns.discard("color")

        if "tasks" in table_names:
            for statement in _get_missing_task_column_statements(
                task_columns,
                connection.dialect.name,
            ):
                connection.execute(text(statement))
            connection.execute(text("UPDATE tasks SET content = '' WHERE content IS NULL"))
            _populate_task_color_ids(connection, task_columns)
            if "color" in task_columns:
                _drop_legacy_color_column(connection, "tasks")
                task_columns = set(task_columns)
                task_columns.discard("color")
            _drop_task_position_columns(
                connection,
                task_columns,
                connection.dialect.name,
            )

        _enforce_color_catalog(connection, table_names)

        if (
            "task_lists" in table_names
            and connection.dialect.name != "sqlite"
            and not task_list_color_fk_exists
        ):
            _add_color_foreign_key(
                connection,
                table_name="task_lists",
                constraint_name="fk_task_lists_color_id",
            )

        if (
            "tasks" in table_names
            and connection.dialect.name != "sqlite"
            and not task_color_fk_exists
        ):
            _add_color_foreign_key(
                connection,
                table_name="tasks",
                constraint_name="fk_tasks_color_id",
            )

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

        if "tasks" in table_names and "ix_tasks_color_id" not in task_indexes:
            if connection.dialect.name == "sqlite":
                connection.execute(
                    text("CREATE INDEX IF NOT EXISTS ix_tasks_color_id ON tasks (color_id)")
                )
            else:
                connection.execute(text("CREATE INDEX ix_tasks_color_id ON tasks (color_id)"))

        if "task_lists" in table_names and "ix_task_lists_color_id" not in task_list_indexes:
            if connection.dialect.name == "sqlite":
                connection.execute(
                    text(
                        "CREATE INDEX IF NOT EXISTS ix_task_lists_color_id "
                        "ON task_lists (color_id)"
                    )
                )
            else:
                connection.execute(
                    text("CREATE INDEX ix_task_lists_color_id ON task_lists (color_id)")
                )

    migrate_existing_tasks_to_lists()


def _get_missing_task_column_statements(
    task_columns: set[str],
    dialect_name: str,
) -> list[str]:
    integer_type = "INTEGER" if dialect_name == "sqlite" else "INT"
    boolean_type = "BOOLEAN" if dialect_name == "sqlite" else "TINYINT(1)"

    statements: list[str] = []

    if "color_id" not in task_columns:
        statements.append(f"ALTER TABLE tasks ADD COLUMN color_id {integer_type} NULL")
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
    if "color_id" not in task_list_columns:
        statements.append("ALTER TABLE task_lists ADD COLUMN color_id INTEGER NULL")

    if "container_type" not in task_list_columns:
        statements.append(
            "ALTER TABLE task_lists ADD COLUMN container_type VARCHAR(20) "
            "NOT NULL DEFAULT 'task_list'"
        )

    return statements


def _has_color_foreign_key(inspector, table_name: str) -> bool:
    return any(
        foreign_key.get("referred_table") == "colors"
        and foreign_key.get("constrained_columns") == ["color_id"]
        for foreign_key in inspector.get_foreign_keys(table_name)
    )


def _add_color_foreign_key(connection, *, table_name: str, constraint_name: str) -> None:
    connection.execute(
        text(
            f"ALTER TABLE {table_name} "
            f"ADD CONSTRAINT {constraint_name} "
            "FOREIGN KEY (color_id) REFERENCES colors (id)"
        )
    )


def _drop_legacy_color_column(connection, table_name: str) -> None:
    connection.execute(text(f"ALTER TABLE {table_name} DROP COLUMN color"))


def _drop_task_position_columns(
    connection,
    task_columns: set[str],
    dialect_name: str,
) -> None:
    position_columns = [
        column_name
        for column_name in ("pos_x", "pos_y", "pos_z")
        if column_name in task_columns
    ]
    if not position_columns:
        return

    if dialect_name == "sqlite":
        for column_name in position_columns:
            connection.execute(text(f"ALTER TABLE tasks DROP COLUMN {column_name}"))
        return

    drop_clause = ", ".join(
        f"DROP COLUMN {column_name}" for column_name in position_columns
    )
    connection.execute(text(f"ALTER TABLE tasks {drop_clause}"))


def _seed_color_catalog(connection) -> None:
    existing_colors = {
        row["name"].strip().lower()
        for row in connection.execute(text("SELECT name FROM colors")).mappings().all()
        if row["name"] and row["name"].strip()
    }

    for raw_color_name in COLOR_PALETTE:
        color_name = raw_color_name.strip().lower()
        if not color_name:
            continue
        if color_name in existing_colors:
            continue
        connection.execute(
            text("INSERT INTO colors (name) VALUES (:name)"),
            {"name": color_name},
        )
        existing_colors.add(color_name)


def _get_color_id_map(connection) -> dict[str, int]:
    return {
        row["name"].strip().lower(): row["id"]
        for row in connection.execute(text("SELECT id, name FROM colors")).mappings().all()
        if row["name"] and row["name"].strip()
    }


def _enforce_color_catalog(connection, table_names: list[str]) -> None:
    color_rows = connection.execute(text("SELECT id, name FROM colors")).mappings().all()
    palette_names = set(COLOR_PALETTE)
    color_map = {
        row["name"].strip().lower(): row["id"]
        for row in color_rows
        if row["name"] and row["name"].strip()
    }
    default_task_list_color_id = color_map[DEFAULT_TASK_LIST_COLOR]
    default_task_color_id = color_map[DEFAULT_TASK_COLOR]

    for row in color_rows:
        color_name = row["name"].strip().lower() if row["name"] else ""
        if color_name in palette_names:
            continue

        if "task_lists" in table_names:
            connection.execute(
                text(
                    "UPDATE task_lists SET color_id = :default_color_id "
                    "WHERE color_id = :legacy_color_id"
                ),
                {
                    "default_color_id": default_task_list_color_id,
                    "legacy_color_id": row["id"],
                },
            )

        if "tasks" in table_names:
            connection.execute(
                text(
                    "UPDATE tasks SET color_id = :default_color_id "
                    "WHERE color_id = :legacy_color_id"
                ),
                {
                    "default_color_id": default_task_color_id,
                    "legacy_color_id": row["id"],
                },
            )

        connection.execute(
            text("DELETE FROM colors WHERE id = :legacy_color_id"),
            {"legacy_color_id": row["id"]},
        )


def _populate_task_list_color_ids(connection, task_list_columns: set[str]) -> None:
    color_map = _get_color_id_map(connection)
    if "color_id" not in task_list_columns:
        task_list_columns = set(task_list_columns)
        task_list_columns.add("color_id")

    if "color" in task_list_columns:
        for color_name, color_id in color_map.items():
            connection.execute(
                text(
                    "UPDATE task_lists SET color_id = :color_id "
                    "WHERE color_id IS NULL AND LOWER(color) = :color_name"
                ),
                {"color_id": color_id, "color_name": color_name},
            )

    connection.execute(
        text(
            "UPDATE task_lists SET color_id = :color_id "
            "WHERE color_id IS NULL OR color_id NOT IN (SELECT id FROM colors)"
        ),
        {"color_id": color_map[DEFAULT_TASK_LIST_COLOR]},
    )


def _populate_task_color_ids(connection, task_columns: set[str]) -> None:
    color_map = _get_color_id_map(connection)
    if "color_id" not in task_columns:
        task_columns = set(task_columns)
        task_columns.add("color_id")

    if "color" in task_columns:
        for color_name, color_id in color_map.items():
            connection.execute(
                text(
                    "UPDATE tasks SET color_id = :color_id "
                    "WHERE color_id IS NULL AND LOWER(color) = :color_name"
                ),
                {"color_id": color_id, "color_name": color_name},
            )

    connection.execute(
        text(
            "UPDATE tasks SET color_id = :color_id "
            "WHERE color_id IS NULL OR color_id NOT IN (SELECT id FROM colors)"
        ),
        {"color_id": color_map[DEFAULT_TASK_COLOR]},
    )


def migrate_existing_tasks_to_lists() -> None:
    with engine.begin() as connection:
        color_map = _get_color_id_map(connection)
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
                        "INSERT INTO task_lists "
                        "(name, color_id, owner_id) "
                        "VALUES (:name, :color_id, :owner_id)"
                    ),
                    {
                        "name": "Mis tareas",
                        "color_id": color_map[DEFAULT_TASK_LIST_COLOR],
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
