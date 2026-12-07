# CinderStack Labs website

Static site for CinderStack Labs, deployed on Cloudflare Workers (static assets).

- Site files live in `public/` (`index.html`, `favicon.svg`). No build step.
- `wrangler.jsonc` tells Cloudflare to serve `public/`.

## Cloudflare settings (Workers Builds, connected to this repo)
- Worker name: `web` (must match `name` in wrangler.jsonc). Live: https://web.cinderstacklabs.workers.dev
- Build command: (empty)
- Deploy command: `npx wrangler deploy`
- Preview command: `npx wrangler versions upload`

Every push to `main` deploys automatically.
