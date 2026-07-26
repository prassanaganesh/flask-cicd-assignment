#!/usr/bin/env bash

set -euo pipefail

ENVIRONMENT="${1:-staging}"

case "$ENVIRONMENT" in
  staging)
    DEPLOY_DIR="/home/ubuntu/flask-app/${ENVIRONMENT}"
    APP_PORT="5000"
    PROJECT_NAME="flask-staging"
    ;;

  production)
    DEPLOY_DIR="/opt/flask-app/production"
    APP_PORT="5001"
    PROJECT_NAME="flask-production"
    ;;

  *)
    echo "Usage: $0 [staging|production]"
    exit 1
    ;;
esac

echo "Deploying Flask application to: $ENVIRONMENT"
echo "Deployment directory: $DEPLOY_DIR"
echo "Application port: $APP_PORT"

cd "$DEPLOY_DIR"

cat > docker-compose.override.yml <<EOF
services:
  flask-app:
    container_name: flask-${ENVIRONMENT}-app
    ports:
      - "${APP_PORT}:5000"

  mongodb:
    container_name: flask-${ENVIRONMENT}-mongodb

volumes:
  mongodb_data:
    name: flask_${ENVIRONMENT}_mongodb_data
EOF

docker compose \
  -p "$PROJECT_NAME" \
  -f docker-compose.yml \
  -f docker-compose.override.yml \
  down --remove-orphans || true

docker compose \
  -p "$PROJECT_NAME" \
  -f docker-compose.yml \
  -f docker-compose.override.yml \
  build --no-cache

docker compose \
  -p "$PROJECT_NAME" \
  -f docker-compose.yml \
  -f docker-compose.override.yml \
  up -d

echo "Waiting for application startup..."
sleep 15

docker compose \
  -p "$PROJECT_NAME" \
  -f docker-compose.yml \
  -f docker-compose.override.yml \
  ps

curl --fail \
  --retry 10 \
  --retry-delay 5 \
  "http://localhost:${APP_PORT}/"

echo "Deployment to ${ENVIRONMENT} completed successfully."
