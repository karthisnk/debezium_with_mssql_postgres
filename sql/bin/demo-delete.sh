#!/usr/bin/env bash
set -euo pipefail

DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" >/dev/null 2>&1 && pwd)
ROOT=$(cd "$DIR/.." && pwd)

"$ROOT/bin/sqlcmd.sh" -q "DELETE FROM inventory.app.customers WHERE email='nina@example.com';"

echo "Delete demo executed. Check topic sqlserver1.app.customers in Kafka UI."
