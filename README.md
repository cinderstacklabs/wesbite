# CinderStack Labs website

Static site for CinderStack Labs, deployed on Cloudflare Workers (static assets).

- Site files live in `public/` (`index.html`, `favicon.svg`). No build step.
- `wrangler.jsonc` tells Cloudflare to serve `public/`.

## Deploy (GitHub Actions)
Pushing to `main` runs `.github/workflows/deploy.yml`, which deploys with Wrangler.
Repo secrets needed: `CLOUDFLARE_API_TOKEN`, `CLOUDFLARE_ACCOUNT_ID`.

## Cloudflare dashboard settings (alternative)
- Project name: `cinderstack-labs` (must match `name` in wrangler.jsonc)
- Build command: (empty)
- Deploy command: `npx wrangler deploy`
- Preview command: `npx wrangler versions upload`

Every push to `main` deploys automatically.
