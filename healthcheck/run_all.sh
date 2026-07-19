#!/bin/sh
# Health-check отчёт по всем сервисам mini-Lakehouse.
set -e
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

"$SCRIPT_DIR/check_minio.sh"
"$SCRIPT_DIR/check_trino.sh"

# Prefer `python`: on Windows, `python3` is often a Microsoft Store alias
# stub that exists on PATH but fails to actually run.
PY=python
command -v python >/dev/null 2>&1 || PY=python3
"$PY" "$SCRIPT_DIR/check_postgres.py"

echo "All services healthy."
