#!/usr/bin/env bash
# Break-glass deploy for the CinderStack Labs website.
# Deploys public/ to the Cloudflare Worker "web" without going through GitHub.
# Run from a laptop or a Buildkite agent that has a checkout from the Entire mirror.
#
# Needs (from the environment, never hard-coded):
#   CLOUDFLARE_API_TOKEN   token with "Edit Cloudflare Workers" permission
#   CLOUDFLARE_ACCOUNT_ID  Cloudflare account ID
set -euo pipefail

cd "$(dirname "$0")/.."

: "${CLOUDFLARE_API_TOKEN:?Set CLOUDFLARE_API_TOKEN (see RUNBOOK.md)}"
: "${CLOUDFLARE_ACCOUNT_ID:?Set CLOUDFLARE_ACCOUNT_ID (see RUNBOOK.md)}"

commit="$(git rev-parse --short HEAD 2>/dev/null || echo unknown)"
branch="$(git rev-parse --abbrev-ref HEAD 2>/dev/null || echo unknown)"

echo "Break-glass deploy of the website"
echo "  branch: ${branch}"
echo "  commit: ${commit}"
echo "  files:  $(find public -type f | wc -l | tr -d ' ') in public/"

test -f public/index.html || { echo "public/index.html missing, aborting"; exit 1; }

npx --yes wrangler@4 deploy --message "break-glass ${branch}@${commit}"

echo "Deployed. Check https://web.cinderstacklabs.workers.dev"
