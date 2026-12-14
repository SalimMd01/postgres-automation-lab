#!/usr/bin/env bash
# backup_postgres.sh - back up one PostgreSQL database running in a Docker container.
# Keeps backups for KEEP_DAYS days and removes older ones.
# Settings can be changed without editing the script, for example:
#   CONTAINER=pg-lab DB_NAME=mydb ./backup_postgres.sh

set -euo pipefail

CONTAINER="${CONTAINER:-postgres}"
DB_NAME="${DB_NAME:-postgres}"
DB_USER="${DB_USER:-postgres}"
BACKUP_DIR="${BACKUP_DIR:-./backups}"
KEEP_DAYS="${KEEP_DAYS:-7}"

mkdir -p "$BACKUP_DIR"
FILE="$BACKUP_DIR/${DB_NAME}_$(date +%Y%m%d_%H%M%S).sql.gz"

echo "$(date '+%F %T') Backup of $DB_NAME started"

if ! docker exec "$CONTAINER" pg_dump -U "$DB_USER" "$DB_NAME" | gzip > "$FILE"; then
    rm -f "$FILE"
    echo "$(date '+%F %T') ERROR: backup of $DB_NAME failed" >&2
    exit 1
fi

echo "$(date '+%F %T') Backup written to $FILE ($(du -h "$FILE" | cut -f1))"

# Remove backups older than KEEP_DAYS days
find "$BACKUP_DIR" -name "${DB_NAME}_*.sql.gz" -mtime +"$KEEP_DAYS" -print -delete
