#!/bin/sh
# Script to test Vault Awaiter using Docker Compose stack
set -eu

# Include shared variables
SCRIPT_DIR="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
. "${SCRIPT_DIR}/version.sh"

# Run the example stack
# Note: it is not right to rely on compose exit status as it will always be 0 - you need to get the exit code of the main container
set +e
DOCKER_IMAGE="${DOCKER_IMAGE}" \
  docker compose --project-directory "${SCRIPT_DIR}" up --exit-code-from app
# Preserve the compose exit status
STATUS=$?
set -e

# Cleanup
DOCKER_IMAGE="${DOCKER_IMAGE}" \
  docker compose --project-directory "${SCRIPT_DIR}" down --remove-orphans

# Return the preserved exit status
exit "$STATUS"
