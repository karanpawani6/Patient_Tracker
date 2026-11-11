import getpass
import os

import psycopg
from dotenv import load_dotenv

from security import hash_password

load_dotenv()


def main():
    full_name = input("Admin full name: ").strip()
    email = input("Admin email: ").strip()
    password = getpass.getpass("Admin password (min 8 characters): ")

    if len(password) < 8:
        print("Password must be at least 8 characters.")
        return

    with psycopg.connect(os.environ["DATABASE_URL"]) as conn:
        conn.execute(
            """
            INSERT INTO users (full_name, email, password_hash, role)
            VALUES (%s, %s, %s, 'admin')
            """,
            (full_name, email, hash_password(password)),
        )
    print(f"Admin account created for {email}")


if __name__ == "__main__":
    main()