# Demo Instructions

This guide brings up the full CDC demo (Kafka, Connect, Kafka UI, PostgreSQL, SQL Server), registers connectors, seeds data, and shows how to verify and clean up.

## 1) Prerequisites
- Create your environment file and set strong passwords:
```bash
cp .env.example .env
# edit .env and set strong values for:
# POSTGRES_PASSWORD, PGADMIN_DEFAULT_PASSWORD, SA_PASSWORD
```
- Connector configs use placeholders:
  - Postgres connector at `postgres/connectors/inventory-postgres.json` has `"database.password": "CHANGE_ME"`.
  - SQL Server connector at `sql/connectors/sqlserver-inventory.json` has `"database.password": "CHANGE_ME"`.

  For SQL Server, set the connector password to the SA password from your `.env`:
  ```bash
  # macOS (BSD sed)
  sed -i '' "s/\"database.password\": \"CHANGE_ME\"/\"database.password\": \"${SA_PASSWORD}\"/" sql/connectors/sqlserver-inventory.json
  ```

  For Postgres, either keep `CHANGE_ME` in both the connector and the created role (see init SQL) for a quick demo, or update both in sync.

## 2) Start the Root Stack (Kafka, Connect, UI)
```bash
# from repo root
docker compose up -d
```

- Kafka UI will be at http://localhost:8080 when ready.

## 3) Start PostgreSQL Stack and Register Connector
```bash
cd postgres
# start Postgres + pgAdmin; seeds app.customers on first boot
docker compose up -d

# ensure Kafka Connect container can see this network
make connect-network

# register or update Debezium Postgres connector
make register

# optional: generate extra CDC events (INSERT/UPDATE/DELETE)
make demo
cd ..
```

## 4) Start SQL Server Stack and Register Connector
```bash
cd sql
# start SQL Server + one-shot initializer; enables CDC and seeds data
docker compose up -d

# ensure Kafka Connect container can see this network
make connect-network

# register or update Debezium SQL Server connector
make register

# optional: generate extra CDC events
make demo
cd ..
```

## 5) Verify in Kafka UI
- Open http://localhost:8080
- Look for topics:
  - Postgres: `dbserver1.app.customers`
  - SQL Server: `sqlserver1.app.customers`
- You should see messages produced by the seed data and any demo actions.

## 6) Helpful Commands
- Check connector status:
```bash
# Postgres
curl -s http://localhost:8083/connectors/postgres-inventory/status | jq
# SQL Server
curl -s http://localhost:8083/connectors/sqlserver-inventory/status | jq
```
- Run quick SQL against SQL Server using the helper (reads SA_PASSWORD from env):
```bash
cd sql
./bin/sqlcmd.sh -q "SELECT TOP 5 * FROM app.customers ORDER BY id DESC"
cd ..
```

## 7) Stop and Clean Up (Best Practices)
- Stop services (keep containers/images/volumes):
```bash
docker compose stop
( cd postgres && docker compose stop )
( cd sql && docker compose stop )
```
- Remove containers + default networks (keep volumes, images):
```bash
docker compose down --remove-orphans
( cd postgres && docker compose down --remove-orphans )
( cd sql && docker compose down --remove-orphans )
```
- Full reset (removes containers, data volumes, and local images for each project):
```bash
# WARNING: --volumes deletes data; --rmi local removes local images used by the project
docker compose down --volumes --rmi local --remove-orphans
( cd postgres && docker compose down --volumes --rmi local --remove-orphans )
( cd sql && docker compose down --volumes --rmi local --remove-orphans )
```
- Global cleanup of unused resources (use with care):
```bash
# remove unused containers, networks, images, and build cache
docker system prune -a
# add --volumes if you also want to remove unused volumes
```

## Notes
- Prefer `docker compose` (space) over legacy `docker-compose`.
- If Connect cannot reach a DB, re-run the "connect-network" step in that folder.
- The Postgres init script creates role `debezium` using a placeholder password; align the connector config with the same value for simple demos.
- The SQL helper `sql/bin/sqlcmd.sh` requires `SA_PASSWORD` to be present in your environment.
