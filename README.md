# nos09.com — Ghost blog (self-hosted)

Self-hosted [Ghost](https://ghost.org) blog/portfolio behind **Caddy** (automatic TLS via
Cloudflare DNS-01) with **Cloudflare** proxied in front for CDN/DDoS. Domain `nos09.com`
(registered at GoDaddy, DNS delegated to Cloudflare).

> ⚠️ This folder is intentionally **standalone** — no dependency on its parent directory.
> Move it anywhere / `git init` / push to the server independently.

## Stack
```
Visitor → Cloudflare edge (CDN/DDoS/SSL) → server:443 → Caddy → Ghost:2368
                                                                  └→ MySQL 8
```

## Status
**Local-first.** We develop locally now; public deployment is a later step. The production
files below are kept ready as the future deploy plan.

## Files
| File | Purpose |
|------|---------|
| `docker-compose.local.yml` | **Local dev** — Ghost + MySQL on `localhost:2368` (no TLS/proxy) |
| `docker-compose.yml` | *(deploy)* Ghost + MySQL 8 + Caddy |
| `Dockerfile.caddy`   | *(deploy)* Caddy built with the `caddy-dns/cloudflare` plugin (DNS-01) |
| `Caddyfile`          | *(deploy)* TLS (DNS-01) + reverse proxy to Ghost; www→apex redirect |
| `.env.example`       | *(deploy)* Template for secrets → copy to `.env` |
| `scripts/backup.sh`  | *(deploy)* Nightly DB dump + content tar, 14-day rotation |

---

## Local development (start here)
Requires Docker Desktop or OrbStack running.
```bash
docker compose -f docker-compose.local.yml up -d    # first run pulls Ghost + MySQL
open http://localhost:2368/ghost                     # create admin, write, try themes
docker compose -f docker-compose.local.yml down      # stop (data persists)
docker compose -f docker-compose.local.yml down -v   # full reset (wipes local data)
```
Dev creds are inline in the local compose (not secret). Build your content, theme, nav, and
About/Projects pages here; export later and import into production.

---

## ⏭️ FUTURE DEPLOY (when ready to go public)

## 1. Cloudflare + GoDaddy (one-time, dashboard)
1. Cloudflare → **Add site** `nos09.com` (Free). Note the 2 assigned nameservers.
2. GoDaddy → Domain → **Nameservers → Use my own** → enter the 2 Cloudflare NS. Wait for "Active".
3. Cloudflare **DNS**: `A @ → <SERVER_IP>` (proxied) and `CNAME www → nos09.com` (proxied).
4. Cloudflare **SSL/TLS**: mode **Full (strict)**; enable Always Use HTTPS + Auto HTTPS Rewrites.
5. Cloudflare **API token** (My Profile → API Tokens → "Edit zone DNS"): `Zone:DNS:Edit` scoped
   to `nos09.com`. Put it in `.env` as `CLOUDFLARE_API_TOKEN`.
6. (Optional) Cloudflare **Email Routing** → forward `hardik@nos09.com` to your Gmail.

## 2. Deploy on the server
```bash
# copy this folder to the server, e.g.:
scp -r nos09-blog/ emanual.theaftermarket.club:/opt/nos09
ssh emanual.theaftermarket.club
cd /opt/nos09
cp .env.example .env && chmod 600 .env   # then edit .env with real secrets
docker compose up -d --build             # Caddy auto-issues the LE cert via DNS-01 (~1 min)
```
> ⚠️ **Shared server:** `emanual.theaftermarket.club` already runs another site. If something
> is already bound to ports 80/443, this stack's Caddy cannot also bind them. See
> "Shared-server / port conflict" below before running `up`.

Then open `https://nos09.com/ghost` → create admin → set title/theme/nav
(`Home · Writing · Projects · About · Contact`).

## 3. Backups
```bash
chmod +x scripts/backup.sh
# cron (daily 02:30):
echo "30 2 * * * /opt/nos09/scripts/backup.sh >> /var/log/nos09-backup.log 2>&1" | crontab -
```
Configure an `rclone` remote and uncomment the offsite lines in `scripts/backup.sh` for
off-server copies. **Restore:** `gunzip < db-*.sql.gz | docker compose exec -T db mysql -u root -p<pw> ghostdb` and untar `content-*.tar.gz` into the `ghost_content` volume.

## 4. Shared-server / port conflict (IMPORTANT)
This box already serves `emanual.theaftermarket.club`. Pick one:
- **A — single shared reverse proxy** (preferred): if the existing site is already fronted by a
  proxy (nginx/Caddy/Traefik), add `nos09.com` as another vhost/route there → Ghost runs without
  its own Caddy (drop the `caddy` service, expose Ghost to the existing proxy network).
- **B — this stack owns 80/443**: only if nothing else uses them (e.g., existing site is also
  Dockerized and can join one proxy). Don't double-bind ports.

The exact choice depends on what's currently running — confirm with `ss -tlnp` before deploying.

## Notes
- ⚠️ **Confidentiality:** keep posts sanitized — no employer-internal system names/architecture.
- **Branding:** make the real name **"Hardik Baravaliya"** prominent (About, bylines, `<title>`)
  so the `nos09` handle maps to you in search; keep consistent with LinkedIn/resume.
- **SMTP:** newsletters need Mailgun (or similar) — see commented block in `docker-compose.yml`.
# nos09_portfolio
