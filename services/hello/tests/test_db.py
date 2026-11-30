import psycopg
import pytest

from hello.config import settings
from hello.db import fetch_one


@pytest.fixture(autouse=True, scope="module")
def require_database():
    """Skip this file when no Postgres answers at the configured address."""
    try:
        psycopg.connect(settings.database_url, connect_timeout=2).close()
    except psycopg.OperationalError:
        pytest.skip("no Postgres reachable; see the README to run these")


def test_reads_the_note_row():
    row = fetch_one("SELECT body FROM notes WHERE id = %s", (1,))
    assert row == ("written before the pod was deleted",)


def test_vector_extension_is_on():
    row = fetch_one(
        "SELECT extversion FROM pg_extension WHERE extname = %s", ("vector",)
    )
    assert row is not None
