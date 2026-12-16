# Infrastructure

Hosting and deployment for [fitness.petrixon.com](https://fitness.petrixon.com).

| Path | Purpose |
| --- | --- |
| `deploy/backend/` | Build and install `fch-api` on the VPS (systemd units, env examples) |
| `deploy/marketing.sh` | Tailwind build + rsync static site to `/var/www/fitness-petrixon` |
| `deploy/web-root-perms.sh` | `fchapi` in group `www-data`, `WEB_ROOT` mode `2775` — admin uloženie plánu zapisuje `slug.html` |
| `apache/` | Apache snippets (e.g. admin plan preview iframe) |

From repo root, prefer `make deploy-backend`, `make deploy-marketing`.