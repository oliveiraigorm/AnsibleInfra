# restic_backup

Installs restic and three scripts in `~/bin`. All three report to
Healthchecks.io or Pushbullet, so a silent failure is noticed.

| Script | When | What it does |
| --- | --- | --- |
| `restic-custom-backup` | daily | Backs up each entry of `restic_backup_source_paths` under its own tag, after dumping the databases. Then it forgets old snapshots (7 daily, 8 weekly, 12 monthly). |
| `restic-health-check` | weekly | Runs `restic check` on the repository and on every copy, marks tags with no recent snapshot, shows free disk space, and prunes every four weeks. |
| `restic-restore-test` | monthly | Restores the off-site copy into temporary containers and checks the result. |

A backup counts as failed if any source, dump or path failed. The other sources
are still backed up.

The jobs that copy the repository to other places are in `roles/cron`.

## Variables

Required: `restic_backup_repository`, `restic_backup_password`,
`restic_backup_source_paths` and `healthcheck_url`. The role is skipped on a
host without `restic_backup_repository`.

On a new host, run the first backup by hand (`~/bin/restic-custom-backup`) and
then run the role again: the copies are created from the finished repository.

## The restore test

Set `restic_backup_restore_test_enabled: true`. Each month it:

- reads the newest snapshots from `restic_backup_restore_test_repository` and
  fails if they are older than 2 days;
- restores Vaultwarden, checks its SQLite database, starts the server and asks
  for `/alive`;
- loads each database in `restic_backup_restore_test_databases` into a new
  Postgres container and compares its row counts with production;
- removes everything and sends one note, OK or FAILED with the step that failed.

The containers have no published ports and sit on an internal Docker network
with no route out. The only contact with production is `SELECT count(*)` in a
read-only session.

It runs under a time limit, with memory limits and a lock. If it is killed,
`restic-restore-test --cleanup` (daily and at boot) removes what it left.

To run it by hand:

```bash
~/bin/restic-restore-test --no-notify
```

It does not prove that a person can log in, or that the backup can be read
without this host: keep the restic password somewhere else too.

It needs `jq` and Docker 28 or newer (for the `isolated` bridge gateway mode).
