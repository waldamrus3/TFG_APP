from contextlib import asynccontextmanager

from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from app.api.routes.auth import router as auth_router
from app.core.config import settings
from app.api.routes.tasks import router as tasks_router
from app.db.database import ensure_schema


def _validate_runtime_configuration() -> None:
    if settings.app_env != "production":
        return

    if settings.secret_key == "change-me":
        raise RuntimeError(
            "SECRET_KEY must be configured before starting the API in production."
        )

    if not settings.allow_all_cors_origins and not settings.backend_cors_origins:
        raise RuntimeError(
            "Set BACKEND_CORS_ORIGINS in production so the deployed frontend "
            "can access the API."
        )


@asynccontextmanager
async def lifespan(_: FastAPI):
    _validate_runtime_configuration()
    ensure_schema()
    yield


app = FastAPI(
    title="API_TFG_PY3",
    version="1.0.0",
    lifespan=lifespan,
)

cors_options: dict[str, object] = {
    "allow_origins": settings.cors_origins,
    "allow_credentials": settings.cors_allow_credentials,
    "allow_methods": ["*"],
    "allow_headers": ["*"],
}
if settings.cors_origin_regex:
    cors_options["allow_origin_regex"] = settings.cors_origin_regex

app.add_middleware(CORSMiddleware, **cors_options)

app.include_router(auth_router)
app.include_router(tasks_router)


@app.get("/")
def healthcheck() -> dict[str, str]:
    return {"status": "ok"}
