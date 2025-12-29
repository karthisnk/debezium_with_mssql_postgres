# SQL Server Debezium POC

This folder contains a self‑contained SQL Server CDC POC using Docker and Debezium.

## Stack
- SQL Server 2022 Developer (`mssql`) on port 1433
- One‑shot init job (`mssql-init`) enabling CDC and seeding `inventory.app.customers`
- Debezium connector config in `connectors/sqlserver-inventory.json`

## Architecture
```mermaid
flowchart LR
    subgraph Docker_Networks
      subgraph sql_default
        MSSQL[(SQL Server 2022\ninventory DB)]
      end
      subgraph debezium_default
        KFK[(Kafka Broker)]
        KUI[Kafka UI]
      end
      CN(CONNECT\nKafka Connect)
    end

    MSSQL -- CDC (LSN) --> CN
    CN -- Debezium SQL Server Connector --> KFK
    KFK -->|topics: sqlserver1.app.customers| KUI

    classDef svc fill:#1f6feb,stroke:#1b4b91,color:#fff;
    classDef infra fill:#30363d,stroke:#0d1117,color:#fff;
    class MSSQL,KFK,CN,KUI svc;
```

## Event Flow
```mermaid
sequenceDiagram
    autonumber
    participant App as App/DB Client
    participant MSSQL as SQL Server (inventory)
    participant CDC as SQL Server CDC
    participant Conn as Kafka Connect + Debezium
    participant Kafka as Kafka Broker
    participant UI as Kafka UI

    App->>MSSQL: INSERT/UPDATE/DELETE app.customers
    MSSQL->>CDC: Log change (transaction log)
    CDC-->>Conn: Expose changes with LSNs
    Conn->>Kafka: Produce events to sqlserver1.app.customers
    Kafka-->>UI: Display messages
```

## Quick Start
```bash
cd ./sql
# Fresh start
docker compose down -v
docker compose up -d

# Register or update the Debezium connector (requires the main stack running: kafka/connect)
./bin/register-connector.sh

# Watch connector status
curl -s http://localhost:8083/connectors/sqlserver-inventory/status | jq
```

Or use Makefile helpers:
```bash
cd ./sql
make reset         # down -v && up -d
make connect-network
make register      # register/update Debezium connector
make demo          # run upsert + delete demos
make status        # view connector status
```

## How it works (at a glance)
- Debezium’s SQL Server connector reads CDC change tables by LSN and converts them to Kafka records.
- Schema history is stored in topic `schema-changes.sqlserver1` so schema evolution is tracked.
- The data topic `sqlserver1.app.customers` contains one record per row-level change.
- Delete events produce value with `after=null`; updates include the new row in `after` (enable before images if needed).


## VS Code / Client Connection
- Host: localhost
- Port: 1433
- User: sa
- Password: Str0ngPassw0rd1
- Database: inventory
- Encryption: enabled; Trust server certificate: true

## Generate CDC Events
```bash
# Update an existing row (produces UPDATE with before/after)
./bin/demo-upsert.sh

# Delete a row (produces DELETE with before)
./bin/demo-delete.sh
```
Then open Kafka UI (http://localhost:8080) and inspect topic `sqlserver1.app.customers`.

## Maintenance
```bash
# Remove connector
./bin/remove-connector.sh

# Tear down and reset data
docker compose down -v
```

## Troubleshooting
- mssql unhealthy: healthcheck waits for "SQL Server is now ready for client connections" in errorlog.
- Login failures: scripts assume `SA_PASSWORD=Str0ngPassw0rd1`. Change in compose and rerun `down -v && up -d`.
- Connect can’t resolve `mssql`: the `connect` container must be attached to the `sql_default` network:
  ```bash
  docker network connect sql_default connect || true
  ```
# SQL Server Debezium POC

This folder sets up Microsoft SQL Server (Docker) with CDC enabled and a Debezium SQL Server connector config. It reuses the Kafka + Connect stack you already have running in the parent folder.

## Services
- `mssql`: SQL Server 2022 Developer edition on port 1433, SQL Server Agent enabled.
- `mssql-init`: One-shot container that enables CDC on the database and table and seeds sample data.

## Start
```bash
cd sql
docker compose up -d
```
Wait for `mssql-init` to exit successfully.

## Register connector (uses existing Connect at http://localhost:8083)
```bash
curl -s -X POST http://localhost:8083/connectors \
  -H 'Content-Type: application/json' \
  --data-binary @connectors/sqlserver-inventory.json

# Check status
curl -s http://localhost:8083/connectors/sqlserver-inventory/status | jq
```

## Quick test
```bash
# Insert
docker exec -it mssql /opt/mssql-tools/bin/sqlcmd -S localhost -U sa -P Passw0rd!Strong -d inventory -Q \
  "INSERT INTO app.customers(first_name,last_name,email) VALUES ('Drew','Lane','drew@example.com');"

# Update
docker exec -it mssql /opt/mssql-tools/bin/sqlcmd -S localhost -U sa -P Passw0rd!Strong -d inventory -Q \
  "UPDATE app.customers SET last_name='Lane-Smith' WHERE email='drew@example.com';"
```

Open Kafka UI (http://localhost:8080) and look for topics prefixed with `dbserver2`, including `dbserver2.app.customers`.

## Notes
- Connect reaches SQL Server via `host.docker.internal:1433` (macOS).
- The SA password is set to `Passw0rd!Strong` for local POC only.
- CDC is enabled on `inventory` database and `app.customers` table.
