#!/bin/sh
# Script to build a Docker image of Vault Awaiter
set -eu

# Include shared variables
SCRIPT_DIR="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
. "${SCRIPT_DIR}/version.sh"

# Build the image
echo "Building ${PROJECT_NAME} v${PROJECT_VERSION}"

docker build \
  --build-arg NAME="${PROJECT_NAME}" \
  --build-arg SLUG="${PROJECT_SLUG}" \
  --build-arg VERSION="${PROJECT_VERSION}" \
  --build-arg REVISION="${BUILD_REVISION}" \
  --build-arg CREATED="${BUILD_CREATED}" \
  -t "${DOCKER_IMAGE}" .
#--no-cache
