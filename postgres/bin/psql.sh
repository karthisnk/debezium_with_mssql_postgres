#!/usr/bin/env bash
set -euo pipefail

# Wrapper to run psql against the postgres service in this compose project.
# Usage:
#   ./bin/psql.sh -q "SELECT 1"                # run inline query
#   ./bin/psql.sh -f ./init/01_init.sql        # run file

CONTAINER=${CONTAINER:-pg-poc}
DB=${DB:-inventory}
USER=${DB_USER:-postgres}

if [[ ${1:-} == "-q" ]]; then
  Q=$2
  docker exec -i "$CONTAINER" psql -U "$USER" -d "$DB" -v ON_ERROR_STOP=1 -c "$Q"
elif [[ ${1:-} == "-f" ]]; then
  F=$2
  docker exec -i "$CONTAINER" psql -U "$USER" -d "$DB" -v ON_ERROR_STOP=1 -f "$F"
else
  echo "Usage: $0 -q 'SQL' | -f path/to/file.sql" >&2
  exit 2
fi
