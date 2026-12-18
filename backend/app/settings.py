"""Réglages du serveur, lus dans l'environnement ou dans le fichier .env."""

from functools import lru_cache

from pydantic import Field, SecretStr
from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    """Chaque champ correspond à une variable : groq_api_key → GROQ_API_KEY."""

    model_config = SettingsConfigDict(env_file=".env", extra="ignore")

    # SecretStr affiche des étoiles : la clé ne peut pas finir dans les logs.
    groq_api_key: SecretStr = Field(min_length=1)
    groq_model: str = "openai/gpt-oss-120b"


@lru_cache
def get_settings() -> Settings:
    """Lit les réglages une seule fois, à la première utilisation."""
    return Settings()
