# Website DR runbook: GitHub is down

The website normally deploys through Cloudflare's GitHub connection: push to `main`, it goes live at https://web.cinderstacklabs.workers.dev.
If GitHub is down, use this runbook.

## Is GitHub actually down?
- https://www.githubstatus.com
- `git ls-remote https://github.com/cinderstacklabs/wesbite` fails or hangs

## 1. Push the change to Entire
`main` on Entire syncs through to GitHub, so it fails while GitHub is down. Use a hotfix branch instead:

```bash
git fetch entire
git checkout -b hotfix/<incident-id> entire/main
# make the change in public/
git commit -am "Hotfix: <what and why>"
git push entire hotfix/<incident-id>
```

## 2. Deploy

**Option A: Buildkite (preferred).** Start a build of the `website-breakglass` pipeline on branch `hotfix/<incident-id>`. It checks the files, waits for a second person to approve, then deploys.

**Option B: from a laptop (last resort).**
```bash
export CLOUDFLARE_API_TOKEN=...      # from the password manager, never committed
export CLOUDFLARE_ACCOUNT_ID=4c5621faef3bb51e725ecb5ccbd0c9f6
scripts/deploy-breakglass.sh
```
Tell a second person before you run it, and note the time in the incident log.

## 3. Check
Open https://web.cinderstacklabs.workers.dev and confirm the change is live.

## 4. When GitHub is back
- Confirm Entire has synced `hotfix/<incident-id>` to GitHub (`git ls-remote https://github.com/cinderstacklabs/wesbite refs/heads/hotfix/<incident-id>`).
- Open a PR `hotfix/<incident-id>` → `main` and merge it (no squash), so GitHub `main` matches what's live.
- The next normal push redeploys through Cloudflare's GitHub connection as usual.
- Delete the hotfix branch on GitHub and Entire.
- The `github-recovery-sync` skill in `cinderstacklabs/claude-skills` walks through this.

## Drill
Once a quarter, pretend GitHub is down: push a tiny change to a `hotfix/drill-<date>` branch on Entire, deploy it with Buildkite, then sync it back. Record how long it took from push to live.

## Secrets parity (ci-secrets-parity)
| Name | Used by | Source of truth | Buildkite |
|---|---|---|---|
| CLOUDFLARE_API_TOKEN | backup deploy only (primary deploy uses Cloudflare's own GitHub connection) | Buildkite Secrets (or AWS Secrets Manager `/ci/wesbite/prod/CLOUDFLARE_API_TOKEN`) | loaded by `.buildkite/scripts/load-secrets.sh` |
| CLOUDFLARE_ACCOUNT_ID | backup deploy | Buildkite Secrets (or `/ci/wesbite/prod/CLOUDFLARE_ACCOUNT_ID`) | same |

GitHub Actions uses no secrets in this repo (only the drift check runs there).

## Automation in this repo
- `.buildkite/pipeline.yml`: backup pipeline (drift check, file check, nightly dry-run, approval, deploy).
- `.buildkite/scripts/check-drift.sh`: fails if `wrangler.jsonc` changes without updating the pipeline. Also runs on every PR via `.github/workflows/dr-drift-check.yml`.
- `.buildkite/scripts/load-secrets.sh`: loads deploy secrets at runtime and redacts them from logs.
- `scripts/check-mirror.sh`: compares `main` on GitHub and Entire. Run it in the nightly build.
- `scripts/deploy-breakglass.sh`: the deploy itself.

## Setup checklist
- [ ] Mirror `cinderstacklabs/wesbite` and `cinderstacklabs/claude-skills` on Entire
- [ ] Add the Entire remote locally: `git remote add entire <entire-repo-url>`
- [ ] Buildkite pipeline `website-breakglass`, repository = Entire URL, steps from `.buildkite/pipeline.yml`
- [ ] `CLOUDFLARE_API_TOKEN` and `CLOUDFLARE_ACCOUNT_ID` added to Buildkite Secrets
- [ ] Nightly schedule on the `website-breakglass` pipeline (Pipeline Settings → Schedules), with `ENTIRE_URL` set for the mirror check
- [ ] Cloudflare API token ("Edit Cloudflare Workers") stored in the password manager
- [ ] First drill done
