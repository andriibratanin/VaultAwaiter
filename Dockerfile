# Dockerfile to build a Docker image of Vault Awaiter

# External build parameters
ARG NAME
ARG SLUG
ARG VERSION
ARG REVISION
ARG CREATED

# Internal build parameters
# Note: Don't forget to increment the project version value on update
ARG CURL_IMAGE=alpine/curl
ARG CURL_VERSION=8.24.0

# Main build stage
FROM ${CURL_IMAGE}:${CURL_VERSION}

# Build parameters
ARG NAME
ARG SLUG
ARG VERSION
ARG REVISION
ARG CREATED
ARG CURL_IMAGE
ARG CURL_VERSION

# Metadata
LABEL org.opencontainers.image.title="$NAME" \
      org.opencontainers.image.ref.name="$SLUG" \
      org.opencontainers.image.description="Lightweight container that waits for HashiCorp Vault to become ready before allowing dependent services to start." \
      org.opencontainers.image.source="https://github.com/andriibratanin/VaultAwaiter" \
      org.opencontainers.image.url="https://github.com/andriibratanin/VaultAwaiter" \
      org.opencontainers.image.documentation="https://github.com/andriibratanin/VaultAwaiter/blob/master/readme.md" \
      org.opencontainers.image.authors="Andrii Bratanin" \
      org.opencontainers.image.vendor="Andrii Bratanin" \
      org.opencontainers.image.licenses="MIT" \
      org.opencontainers.image.version="${VERSION}" \
      org.opencontainers.image.revision="${REVISION}" \
      org.opencontainers.image.created="${CREATED}" \
      org.opencontainers.image.base.name="${CURL_IMAGE}:${CURL_VERSION}"

# Main script
COPY vault-awaiter.sh /usr/local/bin/vault-awaiter

RUN chmod 755 /usr/local/bin/vault-awaiter

# Environment with default values
ENV VAULT_ADDR="http://vault:8200" \
    VAULT_ENDPOINT="/v1/sys/health" \
    INTERVAL="3" \
    TIMEOUT="300"

# Entrypoint
ENTRYPOINT ["/bin/sh", "/usr/local/bin/vault-awaiter"]
