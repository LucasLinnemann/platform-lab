from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    model_config = SettingsConfigDict(env_prefix="HELLO_")

    greeting: str = "hello from platform-lab"
    environment: str = "local"
    api_key: str = ""
    database_url: str = "postgresql://lab@localhost:5432/lab"
    fault_rate: float = 0.0


settings = Settings()
