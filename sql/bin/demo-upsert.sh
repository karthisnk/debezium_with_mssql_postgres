#!/usr/bin/env bash
set -euo pipefail

DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" >/dev/null 2>&1 && pwd)
ROOT=$(cd "$DIR/.." && pwd)

"$ROOT/bin/sqlcmd.sh" -q "UPDATE inventory.app.customers SET first_name='Evan' WHERE id=1;"
"$ROOT/bin/sqlcmd.sh" -q "INSERT INTO inventory.app.customers(first_name,last_name,email) VALUES ('Nina','Park','nina@example.com');"

echo "Upsert demo executed. Check topic sqlserver1.app.customers in Kafka UI."
