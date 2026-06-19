# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this is

Self-hosted Ghost 6 blog (`nos09.com`) behind Caddy + Cloudflare. The stack is **local-first** — develop locally, deploy to the server later. No build step, no CI.

## Local development

Requires Docker Desktop or OrbStack.

```bash
# Start (first run pulls Ghost + MySQL images)
docker compose -f docker-compose.local.yml up -d

# Ghost admin
open http://localhost:2368/ghost

# Stop (data persists in Docker volumes)
docker compose -f docker-compose.local.yml down

# Full reset (wipes all local data)
docker compose -f docker-compose.local.yml down -v
```

Dev credentials are hardcoded in `docker-compose.local.yml` — no `.env` needed locally.

Theme changes in `themes/prose/` are live-reloaded via volume mount; no container restart needed.

## Architecture

```
Visitor → Cloudflare edge → server:443 → Caddy (Dockerfile.caddy) → Ghost:2368
                                                                      └→ MySQL 8
```

Two compose files serve different purposes:
- `docker-compose.local.yml` — local dev only; Ghost on `localhost:2368`, no TLS, credentials inline
- `docker-compose.yml` — production; requires `.env` (copy from `.env.example`); Caddy handles TLS via Cloudflare DNS-01

Caddy is built from `Dockerfile.caddy` with the `caddy-dns/cloudflare` plugin because DNS-01 is required to get TLS certs while behind Cloudflare's proxy. The `Caddyfile` handles the apex domain and `www` redirect.

## Theme: `themes/prose`

Ghost Handlebars theme. Key files:
- `default.hbs` — shell layout (head, header, footer); all pages extend this via `{{{body}}}`
- `index.hbs`, `post.hbs`, `page.hbs`, `tag.hbs`, `author.hbs` — per-context templates
- `partials/post-card.hbs`, `partials/content.hbs` — reusable fragments
- `assets/css/prose.css` — all styles; custom property `--content-width` is set from Ghost's custom setting
- `assets/js/` — vanilla JS; `prose.js` is the main bundle

Design tokens (used in all diagrams and article callouts):
- Background: `#0D1117`, fills: `#1C2333`, accent/borders: `#E8834A`, text: `#CDD9E5`, green: `#57AB5A`
- No emojis anywhere in content, headings, or callouts
- Callout icons use Lucide SVGs with stroke `#E8834A`
- Diagrams use Excalidraw hand-drawn dark style with the above tokens

## Article pipeline

`ARTICLES.md` tracks all planned and published articles with status, effort, and full outlines. Update statuses there when publishing.

## Production deploy

The server is `emanual.theaftermarket.club` which already runs another site — check for port conflicts before deploying (`ss -tlnp`). See README.md for the full deploy checklist. The `.env` file (never committed) provides `DB_PASSWORD`, `DB_ROOT_PASSWORD`, and `CLOUDFLARE_API_TOKEN`.

## Backup (production)

```bash
# Manual run
./scripts/backup.sh

# Install as daily cron (run on the server)
echo "30 2 * * * /opt/nos09/scripts/backup.sh >> /var/log/nos09-backup.log 2>&1" | crontab -

# Restore DB
gunzip < backups/db-<STAMP>.sql.gz | docker compose exec -T db mysql -u root -p<DB_ROOT_PASSWORD> ghostdb
```

Backups rotate automatically after 14 days. Offsite push via `rclone` is stubbed in the script (uncomment and configure).
