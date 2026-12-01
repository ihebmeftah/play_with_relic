.PHONY: serve dev test test-unit analyze format check gen watch db-up db-down db-reset db-logs db-psql

serve:
	dart run bin/play_with_relic.dart

dev:
	dart run --enable-vm-service bin/play_with_relic.dart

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

# Code generation (freezed + json_serializable + drift)
gen:
	dart run build_runner build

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

db-psql:
	docker compose exec postgres sh -c 'psql -U "$$POSTGRES_USER" -d "$$POSTGRES_DB"'
