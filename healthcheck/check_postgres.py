#!/usr/bin/env python3
"""TCP-probe for the Iceberg JDBC catalog's Postgres — no psycopg2 dependency."""
import socket
import sys

HOST, PORT = "localhost", 5433

with socket.socket(socket.AF_INET, socket.SOCK_STREAM) as s:
    s.settimeout(3)
    try:
        s.connect((HOST, PORT))
    except OSError as exc:
        print(f"Postgres: FAIL ({exc})")
        sys.exit(1)

print("Postgres: OK")
