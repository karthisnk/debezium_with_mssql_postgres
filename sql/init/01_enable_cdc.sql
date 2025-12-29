-- Create database (if missing) and enable CDC
IF DB_ID('inventory') IS NULL
BEGIN
  PRINT 'Creating database inventory';
  CREATE DATABASE inventory;
END
GO

USE inventory;
GO

-- Enable CDC at database level (safe to call repeatedly)
IF EXISTS (SELECT 1 FROM sys.databases WHERE name = 'inventory' AND is_cdc_enabled = 0)
BEGIN
  EXEC sys.sp_cdc_enable_db;
END
ELSE IF NOT EXISTS (SELECT 1 FROM sys.databases WHERE name = 'inventory')
BEGIN
  RAISERROR('Database inventory not found', 16, 1);
END
GO

-- Create schema app
IF NOT EXISTS (SELECT * FROM sys.schemas WHERE name = 'app')
BEGIN
  EXEC('CREATE SCHEMA app');
END
GO

-- Create table app.customers
IF OBJECT_ID('app.customers', 'U') IS NULL
BEGIN
  CREATE TABLE app.customers (
    id INT IDENTITY(1,1) PRIMARY KEY,
    first_name NVARCHAR(200) NOT NULL,
    last_name  NVARCHAR(200) NOT NULL,
    email      NVARCHAR(255) NOT NULL UNIQUE,
    created_at DATETIME2(6) NOT NULL DEFAULT SYSUTCDATETIME()
  );
END
GO

-- Seed data
IF NOT EXISTS (SELECT 1 FROM app.customers WHERE email = 'anne@example.com')
BEGIN
  INSERT INTO app.customers(first_name, last_name, email)
  VALUES ('Anne','Jenkins','anne@example.com'),
         ('Bob','Reeves','bob@example.com'),
         ('Cara','Lopez','cara@example.com');
END
GO

-- Enable CDC on table
IF NOT EXISTS (SELECT 1 FROM sys.tables t JOIN sys.schemas s ON t.schema_id = s.schema_id WHERE t.name='customers' AND s.name='app')
BEGIN
  RAISERROR('Table app.customers not found', 16, 1);
END
ELSE IF NOT EXISTS (
  SELECT 1
  FROM sys.tables t
  JOIN sys.schemas s ON t.schema_id = s.schema_id
  WHERE s.name = 'app' AND t.name = 'customers' AND t.is_tracked_by_cdc = 1
)
BEGIN
  EXEC sys.sp_cdc_enable_table @source_schema = 'app', @source_name = 'customers', @role_name = NULL, @supports_net_changes = 1;
END
GO
