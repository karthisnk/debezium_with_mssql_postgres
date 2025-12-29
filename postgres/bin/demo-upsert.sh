#!/usr/bin/env bash
set -euo pipefail

DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" >/dev/null 2>&1 && pwd)
ROOT=$(cd "$DIR/.." && pwd)

"$ROOT/bin/psql.sh" -q "UPDATE app.customers SET first_name='Evan' WHERE id=1;"
"$ROOT/bin/psql.sh" -q "INSERT INTO app.customers(first_name,last_name,email) VALUES ('Nina','Park','nina@example.com') ON CONFLICT (email) DO NOTHING;"

echo "Upsert demo executed. Check topic dbserver1.app.customers in Kafka UI."
