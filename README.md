# Debezium CDC POCs

Two self-contained change data capture POCs sharing one Kafka + Kafka Connect stack:

- PostgreSQL POC in [postgres/](postgres/)
- SQL Server POC in [sql/](sql/)

Both produce events into Kafka topics you can inspect with Kafka UI.

## Top‑Level Architecture
```mermaid
flowchart LR
  subgraph Databases
    PG[(PostgreSQL 16\npostgres/inventory)]
    MSSQL[(SQL Server 2022\nsql/inventory)]
  end

  subgraph Connect
    KC[Kafka Connect]
    subgraph Debezium_Connectors
      DBZPG[Debezium Postgres]
      DBZSQL[Debezium SQL Server]
    end
  end

  KFK[(Kafka Broker)]
  KUI[Kafka UI]

  PG -- WAL/pgoutput --> DBZPG
  MSSQL -- CDC/LSN --> DBZSQL
  DBZPG --> KC
  DBZSQL --> KC
  KC --> KFK
  KFK -->|data topics| KUI

  classDef svc fill:#1f6feb,stroke:#1b4b91,color:#fff;
  classDef infra fill:#30363d,stroke:#0d1117,color:#fff;
  class PG,MSSQL,KC,DBZPG,DBZSQL,KFK,KUI svc;
```

Notes
- Kafka, Kafka Connect, and Kafka UI are defined at the repo root in [docker-compose.yml](docker-compose.yml).
- Each POC folder (postgres/ and sql/) has its own database stack, init scripts, connector config, helper scripts, and README with a detailed diagram.

## Quick Links
- PostgreSQL POC: see [postgres/README.md](postgres/README.md)
- SQL Server POC: see [sql/README.md](sql/README.md)

## Minimal Workflow
Before starting, create your env file from the example and set strong passwords:
```bash
cp .env.example .env
# edit .env and choose strong, unique values
```

- Start/confirm the root stack (Kafka, Connect, UI) from repo root:
```bash
# from repo root
docker compose up -d
```
- PostgreSQL:
```bash
cd postgres
make reset
make connect-network   # attach Connect to postgres_default
make register          # register/update Debezium Postgres connector
make demo              # generate CDC events
```
- SQL Server:
```bash
cd sql
make reset
make connect-network   # attach Connect to sql_default
make register          # register/update Debezium SQL Server connector
make demo              # generate CDC events
```
- Inspect events in Kafka UI:
  - http://localhost:8080
  - Topics: `dbserver1.app.customers` (Postgres) and `sqlserver1.app.customers` (SQL Server)

Troubleshooting
- If Connect cannot reach a DB container, ensure the `connect` container is attached to that POC's Docker network:
```bash
docker network connect postgres_default connect || true
docker network connect sql_default connect || true
```

## Security and Credentials
- Passwords are not committed. Compose files read sensitive values from `.env`.
- Connector configs in `postgres/connectors/` and `sql/connectors/` use `CHANGE_ME` placeholders.
  - Either edit those JSON files locally before running `make register`, or pass a custom path to the register script.
  - Example:
  ```bash
  cd sql
  ./bin/register-connector.sh ./connectors/sqlserver-inventory.json
  ```
- The Postgres init scripts create a `debezium` role with password `CHANGE_ME` by default. For real use, change it in the SQL and in the connector config so they match.

Never commit real credentials. Keep your `.env` file private (ignored by git).
