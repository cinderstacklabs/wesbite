#!/usr/bin/env bash
# Secrets loader (ci-secrets-parity). Source this file; never echo values.
# Reads from Buildkite Secrets first, then AWS Secrets Manager if configured.
#   Buildkite Secrets names: CLOUDFLARE_API_TOKEN, CLOUDFLARE_ACCOUNT_ID
#   AWS fallback paths:      /ci/wesbite/prod/<NAME>  (set SECRETS_BACKEND=aws)
set -euo pipefail
for name in CLOUDFLARE_API_TOKEN CLOUDFLARE_ACCOUNT_ID; do
  if [ -n "${!name:-}" ]; then continue; fi
  if [ "${SECRETS_BACKEND:-buildkite}" = "aws" ]; then
    val=$(aws secretsmanager get-secret-value --secret-id "/ci/wesbite/prod/${name}" --query SecretString --output text)
  else
    val=$(buildkite-agent secret get "$name")
  fi
  if [ -z "$val" ]; then echo "MISSING secret: $name"; exit 1; fi
  buildkite-agent redactor add <<<"$val" 2>/dev/null || true
  export "$name=$val"
  echo "loaded: $name"
done
unset val
