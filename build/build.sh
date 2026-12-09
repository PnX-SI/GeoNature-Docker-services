#!/bin/bash

set -x
set -o nounset
set -e
# It is necessary to build base-* images before building final images, and compose does not support build
# dependencies yet (solved with additional_contexts in compose 2.36.2 - not in Debian 13).

# docker-compose.build must come first, as dev file (if present in COMPOSE_FILE) override build sections
export COMPOSE_FILE=docker-compose.build.yml:$(docker compose config --environment | grep COMPOSE_FILE | awk -F= '{print $2}' || echo "docker-compose.yml")

docker compose build base-backend
# if dev mode
if docker compose config --services | grep -qx base-backend-dev; then
  docker compose build base-backend-dev
fi
docker compose build geonature-backend # requires base-backend

docker compose build base-frontend-source
docker compose build base-frontend-nginx
docker compose build geonature-frontend  # requires base-frontend-source and base-frontend-nginx

docker compose build usershub
