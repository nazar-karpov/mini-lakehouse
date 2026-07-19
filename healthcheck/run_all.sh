#!/bin/sh
# Health-check отчёт по всем сервисам mini-Lakehouse.
set -e
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

"$SCRIPT_DIR/check_minio.sh"
"$SCRIPT_DIR/check_trino.sh"
python3 "$SCRIPT_DIR/check_postgres.py"

echo "All services healthy."
