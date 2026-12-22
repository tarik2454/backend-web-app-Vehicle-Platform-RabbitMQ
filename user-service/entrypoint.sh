#!/bin/sh
set -eu

: "${DATABASE_URL:?DATABASE_URL is required}"
export USER_SERVICE_PORT="${PORT:-${USER_SERVICE_PORT:-4001}}"
case "${RABBIT_URL:-}" in
  amqps://*|amqp://*@rabbitmq.railway.internal:5672/*) ;;
  *) echo "Use AMQPS or the private Railway RabbitMQ host" >&2; exit 1 ;;
esac

./node_modules/.bin/drizzle-kit migrate
exec node dist/main.js
