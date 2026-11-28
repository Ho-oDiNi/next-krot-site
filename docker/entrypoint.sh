#!/bin/sh
set -eu

echo "[ENTRYPOINT] Checking DATABASE_URL..."

: "${DATABASE_URL:?DATABASE_URL is not set}"

echo "[ENTRYPOINT] Applying Prisma migrations..."

cd /opt/migrations

./node_modules/.bin/prisma migrate deploy

echo "[ENTRYPOINT] Migrations completed successfully."

cd /app

echo "[ENTRYPOINT] Starting Next.js..."

exec "$@"
