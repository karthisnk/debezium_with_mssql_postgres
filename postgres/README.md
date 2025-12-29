# PostgreSQL Debezium POC

Self‑contained PostgreSQL CDC POC using Docker and Debezium.

## Stack
- PostgreSQL 16 (`postgres`) on host port 55432
- One‑shot init via entrypoint scripts (`init/01_init.sql`)
- Optional pgAdmin on http://localhost:5051
- Debezium connector config in `connectors/inventory-postgres.json`

## Architecture
```mermaid
flowchart LR
    subgraph postgres_default
      PG[(PostgreSQL 16\ninventory DB)]
      PGA[pgAdmin]
    end
    CN(CONNECT\nKafka Connect)
    KFK[(Kafka Broker)]
    KUI[Kafka UI]

    PG -- WAL/Logical (pgoutput) --> CN
    CN -- Debezium Postgres Connector --> KFK
    KFK -->|dbserver1.app.customers| KUI

    classDef svc fill:#1f6feb,stroke:#1b4b91,color:#fff;
    class PG,PGA,CN,KFK,KUI svc;
```

## Event Flow
```mermaid
sequenceDiagram
    autonumber
    participant App as App/DB Client
    participant PG as Postgres (inventory)
    participant WAL as Logical Decoding (pgoutput)
    participant Conn as Kafka Connect + Debezium
    participant Kafka as Kafka Broker
    participant UI as Kafka UI

    App->>PG: INSERT/UPDATE/DELETE app.customers
    PG->>WAL: Write change to WAL
    WAL-->>Conn: Stream logical changes
    Conn->>Kafka: Produce dbserver1.app.customers
    Kafka-->>UI: Display messages
```

## Quick Start
```bash
cd ./postgres
# Fresh start
docker compose down -v
docker compose up -d
```

Attach Connect to this network (one‑time per container start):
```bash
docker network connect postgres_default connect || true
```

Register or update the connector:
```bash
./bin/register-connector.sh
```

Generate CDC events:
```bash
./bin/demo-upsert.sh
./bin/demo-delete.sh
```

## Connection details
- Postgres: host localhost, port 55432, db inventory, user postgres, password postgres
- pgAdmin: http://localhost:5051 (admin@example.com / admin)

## Notes
- `REPLICA IDENTITY FULL` is set on `app.customers` so update/delete events include `before` images.
- If Connect runs elsewhere, set `database.hostname` in the connector to a reachable host and port.
