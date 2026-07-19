#!/bin/sh
set -e
curl -f -s http://localhost:8081/v1/info | grep -q '"starting":false'
echo "Trino: OK"
