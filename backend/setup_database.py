"""Creates or updates the tables in a database: runs sql/001...sql in order.

Used for the online database (Neon), which starts empty. On the laptop the
files were run by hand in pgAdmin, so this script is not needed there.

It remembers which files it has run in a small table, schema_migrations, so
running it again only runs new files (for example a future 011_...sql).

Run from backend/ with the database's address in DATABASE_URL:

    $env:DATABASE_URL = "postgresql://...neon.tech/neondb?sslmode=require"
    python setup_database.py

(Without that line it uses DATABASE_URL from .env, the laptop's database.)
"""

import os
from pathlib import Path

import psycopg
from dotenv import load_dotenv

load_dotenv()  # never overrides a DATABASE_URL set in the terminal

SQL_DIR = Path(__file__).resolve().parent / "sql"


def main() -> None:
    url = os.environ["DATABASE_URL"]
    host = url.split("@")[-1].split("/")[0]  # print where, never the password
    print(f"Database: {host}")

    # autocommit: each SQL file has its own BEGIN ... COMMIT.
    with psycopg.connect(url, autocommit=True) as conn:
        conn.execute(
            """
            CREATE TABLE IF NOT EXISTS schema_migrations (
                file_name  TEXT PRIMARY KEY,
                run_at     TIMESTAMPTZ NOT NULL DEFAULT now()
            )
            """
        )
        done = {r[0] for r in conn.execute("SELECT file_name FROM schema_migrations")}

        for sql_file in sorted(SQL_DIR.glob("*.sql")):
            if sql_file.name in done:
                print(f"  already run  {sql_file.name}")
                continue
            text = sql_file.read_text(encoding="utf-8")
            if not text.strip():
                # pgAdmin has emptied files before (006, 008): stop loudly.
                raise SystemExit(f"{sql_file.name} is empty; restore it first.")
            conn.execute(text)
            conn.execute(
                "INSERT INTO schema_migrations (file_name) VALUES (%s)",
                (sql_file.name,),
            )
            print(f"  ran          {sql_file.name}")

    print("Done.")


if __name__ == "__main__":
    main()
