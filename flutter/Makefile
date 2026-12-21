ENV_FILE ?= .env
WEB_PORT ?= $(shell grep -E '^WEB_PORT=' $(ENV_FILE) 2>/dev/null | cut -d= -f2)
WEB_PORT := $(if $(WEB_PORT),$(WEB_PORT),3000)
DEFINES  := --dart-define-from-file=$(ENV_FILE)

.PHONY: help env deps gen watch run run-release analyze test format check build clean

help: ## List targets
	@grep -E '^[a-z-]+:.*##' $(MAKEFILE_LIST) | awk -F':.*## ' '{printf "  %-12s %s\n", $$1, $$2}'

env: ## Create .env from .env.example if missing
	@test -f .env || (cp .env.example .env && echo "Created .env")

deps: ## flutter pub get
	flutter pub get

gen: ## Run code generation (json, retrofit, riverpod, go_router)
	dart run build_runner build

watch: ## Code generation in watch mode
	dart run build_runner watch

run: env ## Run in Chrome on WEB_PORT with .env
	flutter run -d web-server --web-port $(WEB_PORT) $(DEFINES)

run-release: env ## Run a release build in Chrome
	flutter run -d chrome --release --web-port $(WEB_PORT) $(DEFINES)

analyze: ## Static analysis (must be clean)
	flutter analyze

test: ## Unit + widget tests
	flutter test

format: ## Format sources
	dart format lib test

check: format analyze test ## Format, analyze, test

build: env ## Release web build into build/web
	flutter build web --release $(DEFINES)

clean: ## Remove build outputs
	flutter clean
