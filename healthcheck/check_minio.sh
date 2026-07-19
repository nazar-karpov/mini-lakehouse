#!/bin/sh
set -e
curl -f -s -o /dev/null http://localhost:9011/minio/health/live
echo "MinIO: OK"
