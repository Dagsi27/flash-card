DOCKER_COMPOSE_FILE = .docker/local/docker-compose.yml
ENV_FILE = $(if $(wildcard .env),--env-file .env,)
DOCKER_COMPOSE = docker compose $(ENV_FILE) -f $(DOCKER_COMPOSE_FILE)
FLUTTER_RUN = $(DOCKER_COMPOSE) run --rm flutter sh -c
HOST_OWNER = $(shell id -u):$(shell id -g)

.PHONY: help up down restart logs build apk get test analyze full-install

help: ## Displays this help
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "\033[36m%-20s\033[0m %s\n", $$1, $$2}'

up: ## Starts nginx container serving the Flutter web build
	@mkdir -p build/web
	$(DOCKER_COMPOSE) up -d

down: ## Stops and removes containers
	$(DOCKER_COMPOSE) down

restart: down up ## Restarts nginx

logs: ## Displays container logs
	$(DOCKER_COMPOSE) logs -f

get: ## Installs Flutter dependencies
	$(FLUTTER_RUN) "flutter pub get && chown -R $(HOST_OWNER) /app"

build: ## Builds Flutter web app into build/web
	$(FLUTTER_RUN) "flutter pub get && flutter build web --release --pwa-strategy=none && chown -R $(HOST_OWNER) /app"

apk: ## Builds standalone Android APK into release/fiszki-simple.apk
	$(FLUTTER_RUN) "flutter pub get && flutter build apk --release --split-per-abi && mkdir -p release && cp build/app/outputs/flutter-apk/app-arm64-v8a-release.apk release/fiszki-simple.apk && chown -R $(HOST_OWNER) /app"
	@echo "Gotowy plik APK: release/fiszki-simple.apk"

test: ## Runs Flutter tests
	$(FLUTTER_RUN) "flutter pub get && flutter test; status=\$$?; chown -R $(HOST_OWNER) /app; exit \$$status"

analyze: ## Runs Flutter static analysis
	$(FLUTTER_RUN) "flutter pub get && flutter analyze; status=\$$?; chown -R $(HOST_OWNER) /app; exit \$$status"

full-install: ## Full setup: .env, Flutter web build and start nginx
	@if [ ! -f .env ]; then cp .env.example .env; echo ".env created"; fi
	$(MAKE) build
	$(MAKE) up
	@echo "Aplikacja działa pod adresem: http://localhost:$${NGINX_PORT:-8080}"
