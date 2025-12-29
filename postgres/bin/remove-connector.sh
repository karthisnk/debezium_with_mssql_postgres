#!/usr/bin/env bash
set -euo pipefail

NAME=${1:-postgres-inventory}

curl -s -X DELETE http://localhost:8083/connectors/"$NAME" | jq . || true

echo "Requested delete for connector: $NAME"
