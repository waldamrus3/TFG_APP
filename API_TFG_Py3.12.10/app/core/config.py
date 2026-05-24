from dataclasses import dataclass, field
import os

from dotenv import load_dotenv

load_dotenv()


def _parse_csv_env(name: str) -> tuple[str, ...]:
    raw_value = os.getenv(name, "")
    if not raw_value.strip():
        return ()

    return tuple(
        item.strip().rstrip("/")
        for item in raw_value.split(",")
        if item.strip()
    )


def _parse_bool_env(name: str, default: bool = False) -> bool:
    raw_value = os.getenv(name)
    if raw_value is None:
        return default

    return raw_value.strip().lower() in {"1", "true", "yes", "on"}


def _default_cors_origin_regex(app_env: str) -> str | None:
    if app_env == "production":
        return None

    return r"^https?://(localhost|127\.0\.0\.1)(:\d+)?$"


@dataclass(frozen=True)
class Settings:
    app_env: str = os.getenv("APP_ENV", "development").strip().lower() or "development"
    secret_key: str = os.getenv("SECRET_KEY", "change-me")
    database_url: str = os.getenv("DATABASE_URL", "sqlite:///./app.db")
    access_token_expire_minutes: int = int(
        os.getenv("ACCESS_TOKEN_EXPIRE_MINUTES", "30")
    )
    algorithm: str = "HS256"
    allow_all_cors_origins: bool = _parse_bool_env("ALLOW_ALL_CORS_ORIGINS", False)
    backend_cors_origins: tuple[str, ...] = field(
        default_factory=lambda: _parse_csv_env("BACKEND_CORS_ORIGINS")
    )
    backend_cors_origin_regex: str | None = field(
        default_factory=lambda: os.getenv("BACKEND_CORS_ORIGIN_REGEX") or None
    )

    @property
    def cors_origins(self) -> list[str]:
        if self.allow_all_cors_origins:
            return ["*"]

        return list(self.backend_cors_origins)

    @property
    def cors_origin_regex(self) -> str | None:
        if self.allow_all_cors_origins:
            return None

        if self.backend_cors_origin_regex:
            return self.backend_cors_origin_regex

        return _default_cors_origin_regex(self.app_env)

    @property
    def cors_allow_credentials(self) -> bool:
        return not self.allow_all_cors_origins


settings = Settings()
