#!/bin/sh
# Runs once, on first start of an empty data volume.
# Creates the database used by integration tests.
set -e
psql -v ON_ERROR_STOP=1 --username "$POSTGRES_USER" --dbname "$POSTGRES_DB" \
  -c "CREATE DATABASE \"${DB_TEST_NAME:-relic_app_test}\" OWNER \"$POSTGRES_USER\";"
