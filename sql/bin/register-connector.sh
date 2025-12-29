#!/usr/bin/env bash
set -euo pipefail

CONFIG_PATH=${1:-./connectors/sqlserver-inventory.json}
NAME=$(jq -r '.name' "$CONFIG_PATH")

status=$(curl -s -o /dev/null -w "%{http_code}" http://localhost:8083/connectors/"$NAME")
if [[ "$status" == "200" ]]; then
  jq -c '.config' "$CONFIG_PATH" | \
    curl -s -X PUT http://localhost:8083/connectors/"$NAME"/config \
      -H 'Content-Type: application/json' --data-binary @- | jq .
else
  curl -s -X POST http://localhost:8083/connectors \
    -H 'Content-Type: application/json' --data-binary @"$CONFIG_PATH" | jq .
fi

echo "---"
curl -s http://localhost:8083/connectors/"$NAME"/status | jq .
