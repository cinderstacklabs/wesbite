#!/usr/bin/env bash
# Drift check (gha-to-buildkite-sync): fails if the primary CI config changed
# but the backup pipeline was not regenerated.
set -euo pipefail
cd "$(dirname "$0")/../.."
pipeline=.buildkite/pipeline.yml
src=$(sed -n 's/^# source-file: //p' "$pipeline")
want=$(sed -n 's/^# source-sha256: //p' "$pipeline")
have=$(sha256sum "$src" | cut -d' ' -f1)
if [ "$want" != "$have" ]; then
  echo "DRIFT: $src changed (expected $want, got $have)."
  echo "Update .buildkite/pipeline.yml to match, then refresh the source-sha256 header."
  exit 1
fi
echo "No drift: $pipeline matches $src"
