#!/usr/bin/env bash
set -Eeuo pipefail
: "${POSTGRES_USER:?}"
: "${APP_DB_NAME:?}"
: "${APP_DB_USER:?}"
: "${APP_DB_PASSWORD:?}"
: "${PS_STORAGE_DB:?}"
: "${PS_STORAGE_USER:?}"
: "${PS_STORAGE_PASSWORD:?}"
: "${PS_SOURCE_USER:?}"
: "${PS_SOURCE_PASSWORD:?}"
psql --username "$POSTGRES_USER" --dbname postgres \
  --set=app_db="$APP_DB_NAME" --set=app_user="$APP_DB_USER" \
  --set=app_password="$APP_DB_PASSWORD" --set=storage_db="$PS_STORAGE_DB" \
  --set=storage_user="$PS_STORAGE_USER" --set=storage_password="$PS_STORAGE_PASSWORD" \
  --set=source_user="$PS_SOURCE_USER" --set=source_password="$PS_SOURCE_PASSWORD" <<'SQL'
CREATE ROLE :"app_user" LOGIN PASSWORD :'app_password';
CREATE ROLE :"storage_user" LOGIN PASSWORD :'storage_password';
CREATE ROLE :"source_user" LOGIN REPLICATION BYPASSRLS PASSWORD :'source_password';
CREATE DATABASE :"app_db" OWNER :"app_user";
CREATE DATABASE :"storage_db" OWNER :"storage_user";
SQL
psql --username "$POSTGRES_USER" --dbname "$APP_DB_NAME" \
  --set=app_db="$APP_DB_NAME" --set=app_user="$APP_DB_USER" --set=source_user="$PS_SOURCE_USER" <<'SQL'
SET ROLE :"app_user";
CREATE TABLE public.llp_test_records (
  id uuid PRIMARY KEY,
  owner_id text NOT NULL,
  payload jsonb NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now()
);
ALTER TABLE public.llp_test_records REPLICA IDENTITY FULL;
RESET ROLE;
CREATE PUBLICATION powersync FOR ALL TABLES;
GRANT CONNECT ON DATABASE :"app_db" TO :"source_user";
GRANT USAGE ON SCHEMA public TO :"source_user";
GRANT SELECT ON ALL TABLES IN SCHEMA public TO :"source_user";
ALTER DEFAULT PRIVILEGES FOR ROLE :"app_user" IN SCHEMA public
  GRANT SELECT ON TABLES TO :"source_user";
SQL
echo "LLP_LOCAL_DATABASES_INITIALIZED"
