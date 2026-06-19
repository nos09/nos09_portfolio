#!/usr/bin/env bash
# Nightly backup for the nos09.com Ghost stack:
#   - mysqldump of the Ghost database
#   - tar of the Ghost content volume (themes, images, settings)
# Rotates local copies (keeps 14 days). Optional offsite push via rclone.
#
# Usage:    ./scripts/backup.sh
# Cron:     30 2 * * *  /opt/nos09/scripts/backup.sh >> /var/log/nos09-backup.log 2>&1
set -euo pipefail

# Resolve project dir (parent of this script) so cron works regardless of CWD.
PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$PROJECT_DIR"

# Load DB password from .env
set -a; source ./.env; set +a

BACKUP_DIR="$PROJECT_DIR/backups"
STAMP="$(date +%Y%m%d-%H%M%S)"
mkdir -p "$BACKUP_DIR"

DB_SERVICE="db"
GHOST_SERVICE="ghost"

echo "[$(date)] Starting backup $STAMP"

# 1) Database dump (stream out of the running MySQL container)
docker compose exec -T "$DB_SERVICE" \
  mysqldump -u root -p"$DB_ROOT_PASSWORD" --single-transaction --quick ghostdb \
  | gzip > "$BACKUP_DIR/db-$STAMP.sql.gz"

# 2) Ghost content volume (copy from the running container, then tar)
docker compose cp "$GHOST_SERVICE":/var/lib/ghost/content "$BACKUP_DIR/content-$STAMP"
tar -czf "$BACKUP_DIR/content-$STAMP.tar.gz" -C "$BACKUP_DIR" "content-$STAMP"
rm -rf "$BACKUP_DIR/content-$STAMP"

# 3) Rotate: delete local backups older than 14 days
find "$BACKUP_DIR" -name 'db-*.sql.gz'      -mtime +14 -delete
find "$BACKUP_DIR" -name 'content-*.tar.gz' -mtime +14 -delete

# 4) Optional offsite copy (configure an rclone remote named "nos09-backups")
# rclone copy "$BACKUP_DIR/db-$STAMP.sql.gz"      nos09-backups:nos09/db/
# rclone copy "$BACKUP_DIR/content-$STAMP.tar.gz" nos09-backups:nos09/content/

echo "[$(date)] Backup complete: db-$STAMP.sql.gz, content-$STAMP.tar.gz"
