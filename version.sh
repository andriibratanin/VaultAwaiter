
#!/bin/sh
# Shared project values.
# This file MUST be sourced by other scripts

if [ "${0##*/}" = "version.sh" ]; then
    echo "ERROR: version.sh must be sourced by other scripts, not executed directly." >&2
    exit 1
fi

# Project metadata
PROJECT_NAME="Vault Awaiter"
PROJECT_SLUG="vault-awaiter"
PROJECT_DESCRIPTION="Lightweight container that waits for HashiCorp Vault to become ready before allowing dependent services to start."
PROJECT_VERSION="1.0.0"

# Image
DOCKER_IMAGE_NAME="${PROJECT_SLUG}"
DOCKER_IMAGE_TAG="${PROJECT_VERSION}"
DOCKER_IMAGE="${DOCKER_IMAGE_NAME}:${DOCKER_IMAGE_TAG}"

# Build metadata
BUILD_REVISION="unknown"
if command -v git >/dev/null 2>&1 && git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    BUILD_REVISION="$(git rev-parse HEAD)"
fi

BUILD_CREATED="$(date -u +%Y-%m-%dT%H:%M:%SZ)"
