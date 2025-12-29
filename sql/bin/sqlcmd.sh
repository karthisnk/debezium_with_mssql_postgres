#!/usr/bin/env bash
set -euo pipefail

# Wrapper to run sqlcmd against the mssql container using a transient tools image.
# Usage:
#   ./bin/sqlcmd.sh -q "SELECT 1"                # run inline query
#   ./bin/sqlcmd.sh -f ./init/01_enable_cdc.sql   # run file

NET=${NET:-sql_default}
HOST=${HOST:-mssql}
DB_USER=${DB_USER:-sa}
PASS=${SA_PASSWORD:?Set SA_PASSWORD env var (e.g., via .env)}
export SA_PASSWORD="$PASS"

if [[ ${1:-} == "-q" ]]; then
  Q=$2
  docker run --rm --network "$NET" --platform linux/amd64 \
    -e SA_PASSWORD="$PASS" mcr.microsoft.com/mssql-tools:latest \
    /bin/bash -lc \
    "/opt/mssql-tools/bin/sqlcmd -S $HOST -U $DB_USER -P \"$SA_PASSWORD\" -Q \"$Q\""
elif [[ ${1:-} == "-f" ]]; then
  F=$2
  docker run --rm --network "$NET" --platform linux/amd64 \
    -e SA_PASSWORD="$PASS" -v "$(pwd)":"/work" mcr.microsoft.com/mssql-tools:latest \
    /bin/bash -lc \
    "/opt/mssql-tools/bin/sqlcmd -S $HOST -U $DB_USER -P \"$SA_PASSWORD\" -i '/work/$F'"
else
  echo "Usage: $0 -q 'SQL' | -f path/to/file.sql" >&2
  exit 2
fi
