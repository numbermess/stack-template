# Load environment variables from .env (if present) so they're available to recipes.
-include .env
export

ENV_FILE      := .env
ENV_TEMPLATE  := env.example

#################################################
# HELP
#################################################

.PHONY: help
help: ## Display this help message
	@echo "Usage: make [target]"
	@echo ""
	@echo "Targets:"
	@awk 'BEGIN {FS = ":.*?## "} /^[a-zA-Z_-]+:.*?## / {printf "  \033[36m%-15s\033[0m %s\n", $$1, $$2}' $(MAKEFILE_LIST)

.DEFAULT_GOAL := help

#################################################
# ENV FILE MANAGEMENT
#################################################

.PHONY: env
env: ## Create .env from env.example (will not overwrite an existing .env)
	@if [ -f $(ENV_FILE) ]; then \
		echo "$(ENV_FILE) already exists — refusing to overwrite. Delete it first if you want a fresh copy."; \
		exit 1; \
	fi
	@if [ ! -f $(ENV_TEMPLATE) ]; then \
		echo "Template $(ENV_TEMPLATE) not found."; \
		exit 1; \
	fi
	cp $(ENV_TEMPLATE) $(ENV_FILE)
	@echo "Created $(ENV_FILE) from $(ENV_TEMPLATE). Edit it to fill in real values."

#################################################
# DOCKER COMPOSE MANAGEMENT
#################################################

.PHONY: up
up: ## Start the stack in detached mode
	docker compose up -d

.PHONY: down
down: ## Stop and remove the stack's containers
	docker compose down

.PHONY: restart
restart: down up ## Restart the stack (down + up — recreates containers)

.PHONY: bounce
bounce: ## Soft-restart all services without recreating containers
	docker compose restart

.PHONY: pull
pull: ## Pull the latest images for all services
	docker compose pull

.PHONY: update
update: pull up ## Pull latest images and recreate containers

.PHONY: ps
ps: ## Show the status of stack containers
	docker compose ps

.PHONY: logs
logs: ## Tail logs from all services (Ctrl-C to exit)
	docker compose logs -f --tail=100

.PHONY: logs-web
logs-web: ## Tail logs from the webserver service
	docker compose logs -f --tail=100 webserver
