
#!/bin/sh
# Wait for HashiCorp Vault to become ready.
# https://developer.hashicorp.com/vault/api-docs/system/health
set -eu

# Configuration
VAULT_ADDR="${VAULT_ADDR:-http://vault:8200}"
VAULT_ENDPOINT="${VAULT_ENDPOINT:-/v1/sys/health}"
INTERVAL="${INTERVAL:-3}"
TIMEOUT="${TIMEOUT:-300}"

# Logging
log()   { echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1"; }
error() { echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" >&2; }

# Logic
log "Waiting for Vault at ${VAULT_ADDR}${VAULT_ENDPOINT}..."
log "HINT   : information on status codes can be found at https://developer.hashicorp.com/vault/api-docs/system/health"

START=$(date +%s)
LAST_STATUS=""

while true; do
    STATUS=$(curl -sS \
        -o /dev/null \
        -w '%{http_code}' \
        --connect-timeout 2 \
        --max-time 5 \
        "${VAULT_ADDR}${VAULT_ENDPOINT}" \
        2>/dev/null || true)

    READY=0
    FATAL=0

    case "$STATUS" in
        200) MESSAGE="Initialized, unsealed and active."; READY=1 ;;
        429) MESSAGE="Unsealed and standby. Ready to serve requests through HA forwarding."; READY=1 ;;
        472) MESSAGE="Vault is operating as a Disaster Recovery secondary. Not accepted by readiness policy." ;;
        473) MESSAGE="Performance standby. Unsealed and ready to serve requests."; READY=1 ;;
        474) MESSAGE="Standby node cannot connect to the active node. Waiting for HA recovery." ;;
        501) MESSAGE="Vault is not initialized. Waiting for initialization." ;;
        503) MESSAGE="Vault is sealed or temporarily unavailable. Waiting for unseal/readiness." ;;
        530) MESSAGE="Vault node has been removed from the HA cluster. Cannot continue."; FATAL=1 ;;
        000|"") MESSAGE="Cannot connect to Vault. Checking address, network and listener." ;;
        *) MESSAGE="Unexpected HTTP status: ${STATUS}." ;;
    esac

    if [ "$STATUS" != "$LAST_STATUS" ]; then
        log "STATUS : Vault HTTP response ${STATUS} - ${MESSAGE}"
        LAST_STATUS="$STATUS"
    fi

    if [ "$READY" -eq 1 ]; then
        NOW=$(date +%s)
        ELAPSED=$((NOW - START))
        log "READY  : Vault available. Startup wait took ${ELAPSED}s."
        exit 0
    fi

    if [ "$FATAL" -eq 1 ]; then
        error "FATAL  : ${MESSAGE} - terminating"
        exit 1
    fi

    NOW=$(date +%s)
    ELAPSED=$((NOW - START))

    if [ "$ELAPSED" -ge "$TIMEOUT" ]; then
        error "TIMEOUT: Vault did not become ready within ${TIMEOUT}s."
        exit 1
    fi

    sleep "$INTERVAL"
done
