import random

from fastapi import FastAPI, HTTPException
from prometheus_fastapi_instrumentator import Instrumentator

from hello.config import settings

app = FastAPI(title="hello")

Instrumentator().instrument(app, latency_lowr_buckets=(0.1, 0.3, 0.5, 1)).expose(app)


@app.get("/healthz")
def healthz() -> dict[str, str]:
    return {"status": "ok"}


@app.get("/")
def root() -> dict[str, str | bool]:
    if random.random() < settings.fault_rate:
        raise HTTPException(status_code=500, detail="injected fault")
    return {
        "service": "hello",
        "message": settings.greeting,
        "environment": settings.environment,
        "api_key_set": settings.api_key != "",
    }
