# PostgreSQL backup scripts (lab)

Two small Bash scripts for the PostgreSQL lab (Docker).

| Script | What it does |
| --- | --- |
| `backup_postgres.sh` | Runs `pg_dump` inside the container, compresses the result, removes backups older than `KEEP_DAYS`. Stops with an error if the dump fails. |
| `check_backup.sh` | Checks that the newest backup exists, is not corrupt (`gzip -t`) and is younger than `MAX_AGE_HOURS`. Exit code 0 = OK, 1 = WARNING, 2 = CRITICAL, the same standard that Nagios, Icinga and OP5 use. |

## Use

```bash
chmod +x backup_postgres.sh check_backup.sh
CONTAINER=<your-container> DB_NAME=<db> ./backup_postgres.sh
./check_backup.sh
echo $?        # 0, 1 or 2
```

Settings (all optional): `CONTAINER`, `DB_NAME`, `DB_USER`, `BACKUP_DIR`, `KEEP_DAYS`, `MAX_AGE_HOURS`.

## Schedule (cron, every night at 02:00)

```
0 2 * * * cd /path/to/lab && CONTAINER=<your-container> ./backup_postgres.sh >> backup.log 2>&1
```

## Next steps

- Restore test script (restore the newest backup into a test database).
- Run the same steps with Ansible.
- Show the check result in Grafana / Prometheus.
