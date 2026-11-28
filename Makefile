DOCKER_COMPOSE_FILE = .docker/local/docker-compose.yml
ENV_FILE = $(if $(wildcard .env),--env-file .env,)
DOCKER_COMPOSE = HOST_UID=$(shell id -u) GID=$(shell id -g) docker compose $(ENV_FILE) -f $(DOCKER_COMPOSE_FILE)
PHP_CONTAINER = app
PHP_EXEC = $(DOCKER_COMPOSE) exec -T -u www-data $(PHP_CONTAINER)
CONSOLE = $(PHP_EXEC) php bin/console
FLUTTER_RUN = $(DOCKER_COMPOSE) run --rm flutter sh -c
HOST_OWNER = $(shell id -u):$(shell id -g)

.PHONY: help up down build restart logs bash install full-install migrate fixtures setup-db db-reset setup-test-db test flutter-create flutter-get flutter-build flutter-test flutter-analyze start cmd

help: ## Displays this help
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "\033[36m%-20s\033[0m %s\n", $$1, $$2}'

up: ## Starts containers in background
	@mkdir -p frontend/build/web
	$(DOCKER_COMPOSE) up -d

down: ## Stops and removes containers
	$(DOCKER_COMPOSE) down

build: ## Builds Docker images (with --no-cache)
	$(DOCKER_COMPOSE) build --no-cache

restart: down up ## Restarts the environment

logs: ## Displays container logs
	$(DOCKER_COMPOSE) logs -f

bash: ## Enters PHP container shell
	$(DOCKER_COMPOSE) exec -it -u www-data $(PHP_CONTAINER) bash

install: build up ## Builds, starts and installs backend dependencies
	$(PHP_EXEC) composer install

full-install: ## Full fresh install: .env, images, vendor, database, Flutter web build
	@if [ ! -f .env ]; then cp .env.example .env; echo ".env created"; fi
	$(MAKE) build
	$(MAKE) up
	$(PHP_EXEC) composer install
	$(MAKE) wait-db
	$(MAKE) setup-db
	$(MAKE) flutter-build
	@echo "Aplikacja: http://localhost:$${NGINX_PORT:-8080}"

start: up flutter-build ## Starts containers and rebuilds the Flutter web app

wait-db: ## Waits until MariaDB accepts connections
	@until $(DOCKER_COMPOSE) exec -T db mariadb-admin ping -uroot -proot --silent; do echo "Waiting for db..."; sleep 2; done

migrate: ## Runs database migrations
	$(CONSOLE) doctrine:migrations:migrate --no-interaction --allow-no-migration

fixtures: ## Loads sample flashcards (purges data)
	$(CONSOLE) doctrine:fixtures:load --no-interaction

setup-db: migrate fixtures ## Migrations + fixtures

db-reset: ## Drops and recreates database with fixtures
	$(CONSOLE) doctrine:database:drop --force --if-exists
	$(CONSOLE) doctrine:database:create --if-not-exists
	$(MAKE) setup-db

setup-test-db: ## Sets up the test database (SQLite)
	$(CONSOLE) doctrine:schema:drop --env=test --force --full-database
	$(CONSOLE) doctrine:schema:create --env=test

test: setup-test-db ## Runs PHPUnit tests
	$(PHP_EXEC) vendor/bin/phpunit

flutter-get: ## Installs Flutter dependencies
	$(FLUTTER_RUN) "flutter pub get && chown -R $(HOST_OWNER) /app"

flutter-build: ## Builds Flutter web app served by nginx
	$(FLUTTER_RUN) "flutter pub get && flutter build web --release && chown -R $(HOST_OWNER) /app"

flutter-test: ## Runs Flutter tests
	$(FLUTTER_RUN) "flutter pub get && flutter test; status=\$$?; chown -R $(HOST_OWNER) /app; exit \$$status"

flutter-analyze: ## Runs Flutter static analysis
	$(FLUTTER_RUN) "flutter pub get && flutter analyze; status=\$$?; chown -R $(HOST_OWNER) /app; exit \$$status"

flutter-apk: ## Builds Android APK
	$(FLUTTER_RUN) "flutter pub get && flutter build apk --release --dart-define=API_BASE_URL=$${API_BASE_URL:-http://10.0.2.2:8080/api}; status=\$$?; chown -R $(HOST_OWNER) /app; exit \$$status"

cmd: ## Runs command inside PHP container
	$(PHP_EXEC) sh -c "$(filter-out $@,$(MAKECMDGOALS))"

%:
	@:
