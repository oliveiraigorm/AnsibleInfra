# cron

The scheduled jobs of the home server.

| When | Job |
| --- | --- |
| 02:00 | Pull the cloud folders in `cloud_mirror_folders` to the primary drive |
| 03:00 | The restic backup (`roles/restic_backup`) |
| per entry | Copy the restic repository to each remote in `cron_remote_mirrors` |
| per entry | Copy the restic repository and some folders to each drive in `cron_drive_mirrors` |
| every 30 min | Tell Healthchecks.io that the server is up |
| every 30 min | Set the power options of the spinning disks |

- The copies use `restic copy`, not a file copy. Each one is a repository of its
  own, so a snapshot deleted from the first one stays in the others.
- A job checks that the drive is mounted before it writes, and the drive copies
  also check the free space.
- Each job pings its own Healthchecks.io check at the start and at the end. A
  job that failed, or never ran, raises an alert.
- The logs are in `/var/log/backup-copies`, one file for each copy.

All lists are empty by default. There are examples in
`host_vars/server/vars.yml`. The host needs `rsync` and `hdparm`.
