import psycopg

from hello.config import settings


def fetch_one(query: str, params: tuple = ()) -> tuple | None:
    with psycopg.connect(settings.database_url) as conn, conn.cursor() as cur:
        cur.execute(query, params)
        return cur.fetchone()
