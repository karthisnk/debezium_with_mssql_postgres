# Simple Makefile to manage the SQL Server Debezium POC

SHELL := /bin/bash
COMPOSE := docker compose
BIN := bin
CONNECTOR_NAME := sqlserver-inventory
CONNECTOR_CONFIG := connectors/sqlserver-inventory.json

.PHONY: help up down reset ps logs status register remove demo demo-upsert demo-delete connect-network

help:
	@echo "Targets:"
	@echo "  up                - Start SQL stack (mssql + init)"
	@echo "  down              - Stop stack (keep volumes)"
	@echo "  reset             - Down -v and start fresh"
	@echo "  ps                - Show compose services"
	@echo "  logs              - Tail mssql logs"
	@echo "  status            - Show connector status"
	@echo "  register          - Register or update Debezium connector"
	@echo "  remove            - Remove Debezium connector"
	@echo "  connect-network   - Attach 'connect' container to sql_default"
	@echo "  demo-upsert       - Run upsert demo (produces CDC events)"
	@echo "  demo-delete       - Run delete demo (produces CDC events)"
	@echo "  demo              - Run both demos"

up:
	$(COMPOSE) up -d

down:
	$(COMPOSE) down

reset:
	$(COMPOSE) down -v || true
	$(COMPOSE) up -d

ps:
	$(COMPOSE) ps

logs:
	$(COMPOSE) logs -f mssql

status:
	@curl -s http://localhost:8083/connectors/$(CONNECTOR_NAME)/status | jq . || echo "Connector not found"

register:
	@$(BIN)/register-connector.sh $(CONNECTOR_CONFIG)

remove:
	@$(BIN)/remove-connector.sh $(CONNECTOR_NAME)

demo-upsert:
	@$(BIN)/demo-upsert.sh

demo-delete:
	@$(BIN)/demo-delete.sh

demo: demo-upsert demo-delete

connect-network:
	@docker network connect sql_default connect 2>/dev/null || echo "connect already on sql_default or not running"
