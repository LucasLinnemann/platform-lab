from fastapi import FastAPI

from hello.config import settings

app = FastAPI(title="hello")


@app.get("/healthz")
def healthz() -> dict[str, str]:
    return {"status": "ok"}


@app.get("/")
def root() -> dict[str, str | bool]:
    return {
        "service": "hello",
        "message": settings.greeting,
        "environment": settings.environment,
        "api_key_set": settings.api_key != "",
    }
