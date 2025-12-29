# Makefile for PostgreSQL Debezium POC
SHELL := /bin/bash
COMPOSE := docker compose
BIN := bin
CONNECTOR_CONFIG := connectors/inventory-postgres.json

.PHONY: help up down reset ps logs register remove demo demo-upsert demo-delete connect-network

help:
	@echo "Targets: up, down, reset, ps, logs, register, remove, demo, demo-upsert, demo-delete, connect-network"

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
	$(COMPOSE) logs -f postgres

register:
	@$(BIN)/register-connector.sh $(CONNECTOR_CONFIG)

remove:
	@$(BIN)/remove-connector.sh

demo-upsert:
	@$(BIN)/demo-upsert.sh

demo-delete:
	@$(BIN)/demo-delete.sh

demo: demo-upsert demo-delete

connect-network:
	@docker network connect postgres_default connect 2>/dev/null || echo "connect already attached or not running"
