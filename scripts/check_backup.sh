#!/usr/bin/env bash
# check_backup.sh - check that the newest backup is recent and not corrupt.
# Exit codes follow the monitoring plugin standard (Nagios / Icinga / OP5):
#   0 = OK, 1 = WARNING, 2 = CRITICAL
# Example: MAX_AGE_HOURS=24 ./check_backup.sh

set -u

DB_NAME="${DB_NAME:-postgres}"
BACKUP_DIR="${BACKUP_DIR:-./backups}"
MAX_AGE_HOURS="${MAX_AGE_HOURS:-24}"

NEWEST=$(ls -t "$BACKUP_DIR"/"${DB_NAME}"_*.sql.gz 2>/dev/null | head -n 1)

if [ -z "$NEWEST" ]; then
    echo "CRITICAL: no backup found for $DB_NAME in $BACKUP_DIR"
    exit 2
fi

AGE_HOURS=$(( ( $(date +%s) - $(stat -c %Y "$NEWEST") ) / 3600 ))

if ! gzip -t "$NEWEST" 2>/dev/null; then
    echo "CRITICAL: newest backup is corrupt: $NEWEST"
    exit 2
fi

if [ "$AGE_HOURS" -ge "$MAX_AGE_HOURS" ]; then
    echo "CRITICAL: newest backup is ${AGE_HOURS}h old (limit ${MAX_AGE_HOURS}h): $NEWEST"
    exit 2
fi

if [ "$AGE_HOURS" -ge $(( MAX_AGE_HOURS * 3 / 4 )) ]; then
    echo "WARNING: newest backup is ${AGE_HOURS}h old: $NEWEST"
    exit 1
fi

echo "OK: newest backup is ${AGE_HOURS}h old: $NEWEST"
exit 0
