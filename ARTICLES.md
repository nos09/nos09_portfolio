# nos09.com — Article Pipeline

> Ordered by effort (Low first). All fit the infrastructure / systems theme.
>
> **Rules for every article:**
> - No emojis in headings, callouts, or anywhere in content
> - Tip/callout cards use the theme's own Lucide SVG icons (stroke `#E8834A`) — never emoji
> - Diagrams use the Excalidraw hand-drawn dark style matching theme tokens:
>   bg `#0D1117`, fills `#1C2333`, borders/accents `#E8834A`, text `#CDD9E5`, green `#57AB5A`

---

## Status

| # | Title | Tags | Effort | Status |
|---|-------|------|--------|--------|
| 1 | SSH Config Mastery: `~/.ssh/config` Tricks You're Not Using | SSH, Linux, DevOps | Low | [x] published |
| 2 | WireGuard VPN from Scratch — No Client App Required | Networking, Linux, Security | Medium | [ ] |
| 3 | Cloudflare Tunnel: Expose Any Local Service with Zero Open Ports | Networking, DevOps, Security | Low | [x] published |
| 4 | Caddy Reverse Proxy: Automatic TLS for Every Service on One Box | Networking, Linux, DevOps | Medium | [ ] |
| 5 | `systemd` Timers: Replace Your Cron Jobs and Never Look Back | Linux, Automation, DevOps | Low | [x] published |
| 6 | Hardening a Fresh Linux VPS in 15 Minutes | Linux, Security, DevOps | Low | [x] published |
| 7 | `rclone`: One Tool to Back Up Everything, Everywhere | Linux, Automation, DevOps | Medium | [ ] |
| 8 | `btop` / `ps` / `lsof` — Reading What Your Server Is Actually Doing | Linux, SRE, Debugging | Medium | [ ] |
| 9 | Tailscale in 10 Minutes: A Mesh VPN That Just Works | Networking, Security, DevOps | Low | [x] published |
| 10 | Home Lab Monitoring: Prometheus + Grafana + Alertmanager | SRE, Infrastructure, DevOps | High | [ ] |

---

## 1 · SSH Config Mastery: `~/.ssh/config` Tricks You're Not Using

**Tags:** `SSH` `Linux` `DevOps` · **Effort:** Low

**Real-world use case:**
You manage 12 servers — staging, prod, 3 clients, a home lab, a relay. Right now you type
`ssh -i ~/.ssh/key_client1 -p 2200 deploy@192.168.1.40` every single time. One `~/.ssh/config`
file later, it's just `ssh client1-prod`. Covers `ProxyJump` chaining, `ControlMaster`
connection multiplexing (so the 2nd SSH to a host is instant), per-host identity files,
`LocalForward`/`RemoteForward` shortcuts, and `Match` blocks for conditional config.

---

## 2 · WireGuard VPN from Scratch — No Client App Required

**Tags:** `Networking` `Linux` `Security` · **Effort:** Medium

**Real-world use case:**
You're at a café. Your home lab, NAS, and self-hosted services are behind a residential NAT
you can't touch. A WireGuard peer on a $5 VPS acts as the gateway — your laptop connects to
the VPS and gets routed into your home network. No app install on either end, just
kernel-native WireGuard. Covers key generation, `wg0.conf`, `PostUp`/`PreDown` iptables
rules, `systemd-networkd` persistence, and adding mobile peers (iOS/Android).

---

## 3 · Cloudflare Tunnel: Expose Any Local Service with Zero Open Ports

**Tags:** `Networking` `DevOps` `Security` · **Effort:** Low

**Real-world use case:**
You built a side project on your laptop. You want to demo it to a client right now without
deploying it or opening your router. `cloudflared tunnel` gives you a public HTTPS URL in
under 30 seconds — no account needed for quick demos, or a named tunnel with a real subdomain
for permanent services. Covers quick-demo mode, named persistent tunnels, `config.yml`, and
running as a systemd service.

---

## 4 · Caddy Reverse Proxy: Automatic TLS for Every Service on One Box

**Tags:** `Networking` `Linux` `DevOps` · **Effort:** Medium

**Real-world use case:**
You're running Ghost, Gitea, Vaultwarden, and Grafana on one VPS. You want all subdomains
HTTPS with auto-renewing certs — not four separate Nginx configs and four `certbot` cron jobs.
One `Caddyfile`, done. Covers Caddyfile syntax, Docker label routing, DNS-01 wildcard certs
(direct tie-in to the Cloudflare setup in this repo), and header hardening.

---

## 5 · `systemd` Timers: Replace Your Cron Jobs and Never Look Back

**Tags:** `Linux` `Automation` `DevOps` · **Effort:** Low

**Real-world use case:**
A cron job silently fails at 3 AM and you find out three weeks later when the backup is
missing. A `systemd` timer logs to journald, surfaces failure status via `systemctl status`,
supports human-readable `OnCalendar` schedules, `RandomizedDelaySec` to avoid thundering
herd, and `Persistent=true` to catch up missed runs after a reboot. Walk through converting a
real backup cron job to a timer + service pair with `OnFailure=` alerting.

---

## 6 · Hardening a Fresh Linux VPS in 15 Minutes

**Tags:** `Linux` `Security` `DevOps` · **Effort:** Low

**Real-world use case:**
You spin up a new Debian/Ubuntu droplet. Within 60 seconds it's already being port-scanned
and brute-forced. This is the exact checklist: non-root user + sudo, SSH key-only auth,
`ufw` default-deny, `fail2ban`, unattended-upgrades, `sysctl` network hardening, optional
`auditd`. Delivered as a single reproducible bash script you can run on any fresh box.

---

## 7 · `rclone`: One Tool to Back Up Everything, Everywhere

**Tags:** `Linux` `Automation` `DevOps` · **Effort:** Medium

**Real-world use case:**
Your Ghost content volume, Postgres dumps, and Gitea repos all need off-server copies.
`rclone` speaks to Backblaze B2, Cloudflare R2, S3, Google Drive, SFTP, and 40+ other
backends with one config. Covers `rclone config`, encrypted remotes (`rclone crypt`),
`rclone sync` vs `rclone copy`, bandwidth throttling, and wiring into `scripts/backup.sh`
already in this repo.

---

## 8 · `btop` / `ps` / `lsof` — Reading What Your Server Is Actually Doing

**Tags:** `Linux` `SRE` `Debugging` · **Effort:** Medium

**Real-world use case:**
Production is "slow". You SSH in and stare at `top`. This post teaches the mental model for
reading system state fast: `btop` for an instant dashboard, `ps auxf` for the process tree,
`lsof -i :3000` to find what owns a port, `ss -tlnp` for socket state, `iotop` for the disk
hog, `strace -p <pid>` to watch exactly what a process is doing. Illustrated with real
debugging scenarios — runaway Ghost worker, MySQL lock contention, zombie process.

---

## 9 · Tailscale in 10 Minutes: A Mesh VPN That Just Works

**Tags:** `Networking` `Security` `DevOps` · **Effort:** Low

**Real-world use case:**
You want all your devices — home desktop, work laptop, phone, VPS, Raspberry Pi — on one
private network with stable hostnames, regardless of physical location. Tailscale: no server
to run, no open ports, NAT traversal built in. Covers install on Linux/Windows/macOS/iOS,
`tailscale up --ssh` to replace bastion hosts, subnet routing, and exit nodes.

---

## 10 · Home Lab Monitoring: Prometheus + Grafana + Alertmanager

**Tags:** `SRE` `Infrastructure` `DevOps` · **Effort:** High

**Real-world use case:**
Your self-hosted services run fine — until they don't — and you only notice when something
is already down. Full observability stack in Docker Compose: `node_exporter` for system
metrics, Prometheus scraping, Grafana dashboards (one-click community import), and
Alertmanager firing Telegram alerts when disk > 85% or a service goes offline. Directly
applicable to monitoring the Ghost + MySQL stack in this repo.
