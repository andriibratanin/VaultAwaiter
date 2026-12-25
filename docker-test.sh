#!/bin/sh
# Script to test Vault Awaiter using Docker run command
# Prerequisite: vault-awaiter Docker image must be built already
# Prerequisite: fix VAULT_ADDR value to correspond to your infrastructure
set -eu

# Include shared variables
SCRIPT_DIR="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
. "${SCRIPT_DIR}/version.sh"

# Example run command
docker run --rm \
  --pull=never \
  -e VAULT_ADDR=http://vault:8200 \
  -e VAULT_ENDPOINT=/v1/sys/health \
  -e INTERVAL=3 \
  -e TIMEOUT=300 \
  "${DOCKER_IMAGE}"
