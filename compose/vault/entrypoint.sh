#!/bin/sh
# Vault dev server (in-memory) plus the internal-idp OIDC provider backend-portal
# discovers at boot (OIDC_PROVIDER.INTERNAL_IDP.ISSUER_URL). Dev mode loses state on
# restart, so the provider is recreated every time the container starts.
set -e

vault server -dev -dev-root-token-id="${VAULT_DEV_ROOT_TOKEN_ID}" -dev-listen-address=0.0.0.0:8200 &
VAULT_PID=$!

export VAULT_ADDR=http://127.0.0.1:8200
until vault status >/dev/null 2>&1; do sleep 0.5; done

# Issuer must equal backend-portal's ISSUER_URL (SKIP_ISSUER_CHECK is false).
vault write identity/oidc/provider/internal-idp \
  issuer="http://127.0.0.1:8200" \
  allowed_client_ids="*" >/dev/null
echo "internal-idp OIDC provider ready"

wait "$VAULT_PID"
