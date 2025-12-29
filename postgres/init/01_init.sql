-- Create application schema, user, and seed data for Debezium POC
CREATE SCHEMA IF NOT EXISTS app;

-- App user with privileges on schema
DO $$
BEGIN
   IF NOT EXISTS (
      SELECT FROM pg_catalog.pg_roles WHERE rolname = 'debezium'
   ) THEN
      CREATE ROLE debezium LOGIN PASSWORD 'CHANGE_ME';
   END IF;
END$$;

ALTER ROLE debezium SET search_path = app, public;
GRANT USAGE ON SCHEMA app TO debezium;

-- Sample table
CREATE TABLE IF NOT EXISTS app.customers (
  id SERIAL PRIMARY KEY,
  first_name TEXT NOT NULL,
  last_name  TEXT NOT NULL,
  email      TEXT UNIQUE NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- Ensure WAL logs old row for UPDATE/DELETE so Debezium can populate "before"
ALTER TABLE app.customers REPLICA IDENTITY FULL;

INSERT INTO app.customers (first_name, last_name, email)
VALUES
  ('Anne', 'Jenkins', 'anne@example.com'),
  ('Bob', 'Reeves', 'bob@example.com'),
  ('Cara', 'Lopez', 'cara@example.com')
ON CONFLICT DO NOTHING;

-- Grant minimal privileges for Debezium to read contents
GRANT SELECT ON ALL TABLES IN SCHEMA app TO debezium;
ALTER DEFAULT PRIVILEGES IN SCHEMA app GRANT SELECT ON TABLES TO debezium;

-- Optional: create publication now (Debezium can autocreate if configured)
-- CREATE PUBLICATION dbz_publication FOR TABLE app.customers;
