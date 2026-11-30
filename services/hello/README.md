# hello

A small FastAPI service. It is the workload the platform lab deploys:
simple on purpose, so the interesting part is everything around it.

## Endpoints

| Path | Returns |
|---|---|
| `/` | Service name, greeting, environment, and whether an API key is set |
| `/healthz` | `{"status": "ok"}`, used by the Kubernetes probes |

## Settings

Read from environment variables with the `HELLO_` prefix:
`HELLO_GREETING`, `HELLO_ENVIRONMENT`, `HELLO_API_KEY`,
`HELLO_DATABASE_URL`.

## Run and test

From this folder:

```bash
uv run uvicorn hello.main:app --reload
uv run pytest
uv run ruff check .
```

The two database tests need the lab's Postgres. They skip when it is
not reachable. To run them, forward the port first:

```bash
kubectl port-forward -n db pod/postgres-0 5432:5432
```

## Image

The Dockerfile builds with uv from the lock file and runs as a
non-root user on port 8000. GitHub Actions builds it on every push to
`main` that touches this folder.
