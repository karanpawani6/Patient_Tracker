import os
from typing import Annotated

from dotenv import load_dotenv
from fastapi import Depends
from psycopg import Connection
from psycopg.rows import dict_row
from psycopg_pool import ConnectionPool

load_dotenv()

pool = ConnectionPool(
    conninfo=os.environ["DATABASE_URL"],
    min_size=1,
    max_size=10,
    kwargs={"row_factory": dict_row},
    open=False,
)


def get_db():
    """One connection per request. Leaving the `with` block commits if the
    endpoint succeeded and rolls back if it raised."""
    with pool.connection() as conn:
        yield conn


# Type for helper functions that receive a connection.
DB = Connection

# What endpoints ask for: `conn: DBSession`.
# scope="function" makes FastAPI finish get_db (and so COMMIT) as soon as the
# endpoint returns, BEFORE the response is sent. With the default scope the
# commit ran after the response, so a client acting on a 201 straight away
# (register, then log in) could reach the database before the row existed.
DBSession = Annotated[Connection, Depends(get_db, scope="function")]