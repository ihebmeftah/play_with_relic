.PHONY: serve dev seed test test-unit analyze format check gen gen-orm migration-draft watch db-up db-down db-reset db-logs db-psql

serve:
	dart run bin/play_with_relic.dart

dev:
	dart run --enable-vm-service bin/play_with_relic.dart

# Demo data (dev only): admin@admin.com + user1..5@gmail.com, password useruser.
# Does nothing when the demo admin already exists.
seed:
	dart run bin/seed.dart

# Integration tests need the database: run `make db-up` first.
test:
	dart test

test-unit:
	dart test test/unit

analyze:
	dart analyze

format:
	dart format .

check: gen format analyze test

# Code generation: ORM client (package:orm) + freezed/json_serializable
gen: gen-orm
	dart run build_runner build

# Regenerates database/app_database.db.dart + .snapshot.dart from models/models.dart
gen-orm:
	dart run orm generate --schema lib/src/models/models.dart --out lib/src/database/app_database.db.dart --name AppDatabase --engine postgresql

# Drafts a reviewed migration from the current snapshot. Then append it to
# lib/src/database/migrations/history.dart.
#   make migration-draft V=3 NAME=add_avatar FROM=v002_add_auth_to_users
# (FROM = latest migration). See docs/database-migrations.md.
migration-draft:
	dart run orm migration draft $(if $(FROM),--from lib/src/database/migrations/$(FROM).dart) --to lib/src/database/app_database.snapshot.dart --out lib/src/database/migrations/v$(shell printf '%03d' $(V))_$(NAME).dart --version $(V) --name $(NAME)

watch:
	dart run build_runner watch

# --- Database (docker compose: postgres + pgadmin, configured from .env)
db-up:
	docker compose up -d --wait

db-down:
	docker compose down

# Stops containers and DELETES the postgres + pgadmin volumes.
db-reset:
	docker compose down -v

db-logs:
	docker compose logs -f postgres

redis-cli:
	docker compose exec redis redis-cli

redis-logs:
	docker compose logs -f redis

db-psql:
	docker compose exec postgres sh -c 'psql -U "$$POSTGRES_USER" -d "$$POSTGRES_DB"'
