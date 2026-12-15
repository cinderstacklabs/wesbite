#!/usr/bin/env bash
# Mirror check: alerts if the Entire mirror's main lags GitHub's main.
# Usage: ENTIRE_URL=<entire-repo-url> scripts/check-mirror.sh
set -euo pipefail
: "${ENTIRE_URL:?Set ENTIRE_URL to the Entire repo URL}"
gh_main=$(git ls-remote https://github.com/cinderstacklabs/wesbite refs/heads/main | cut -f1)
en_main=$(git ls-remote "$ENTIRE_URL" refs/heads/main | cut -f1)
echo "github main: ${gh_main:-unreachable}"
echo "entire main: ${en_main:-unreachable}"
if [ -n "$gh_main" ] && [ "$gh_main" != "$en_main" ]; then
  echo "Mirror is behind or different from GitHub main"; exit 1
fi
echo "Mirror OK"
