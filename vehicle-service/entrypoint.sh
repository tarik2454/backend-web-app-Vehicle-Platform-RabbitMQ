#!/bin/sh
set -eu

: "${DATABASE_URL:?DATABASE_URL is required}"
export VEHICLE_SERVICE_PORT="${PORT:-${VEHICLE_SERVICE_PORT:-4002}}"
case "${RABBIT_URL:-}" in
  amqps://*|amqp://*@rabbitmq.railway.internal:5672/*) ;;
  *) echo "Use AMQPS or the private Railway RabbitMQ host" >&2; exit 1 ;;
esac

./node_modules/.bin/drizzle-kit migrate
exec node dist/main.js
