#!/bin/bash

set -euo pipefail

ENVIRONMENT="${1:-}"

if [ "$ENVIRONMENT" = "staging" ]; then
    export DEPLOY_ENV="staging"
    export HOST_PORT="5000"
    export SECRET_KEY="staging-secret-key"
elif [ "$ENVIRONMENT" = "production" ]; then
    export DEPLOY_ENV="production"
    export HOST_PORT="5001"
    export SECRET_KEY="production-secret-key"
else
    echo "Usage: $0 staging|production"
    exit 1
fi

PROJECT_NAME="flask-${DEPLOY_ENV}"

echo "Deploying ${DEPLOY_ENV}"
echo "Compose project: ${PROJECT_NAME}"
echo "Host port: ${HOST_PORT}"

docker compose \
  -p "${PROJECT_NAME}" \
  down \
  --remove-orphans || true

docker compose \
  -p "${PROJECT_NAME}" \
  up \
  -d \
  --build

docker compose \
  -p "${PROJECT_NAME}" \
  ps
