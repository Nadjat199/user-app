#!/bin/bash

set -euo pipefail

URL="${1:-http://localhost:3000}"

echo "Waiting for application..."

curl -fsS --retry 30 --retry-all-errors \
  --retry-delay 5 --max-time 10 "$URL/api/users/health"

echo "Testing frontend..."
curl -fsS "$URL/"

echo "Testing backend..."
curl -fsS "$URL/api/users/health"

echo "Testing database connection..."
curl -fsS "$URL/api/users"

echo "All smoke tests passed!"
