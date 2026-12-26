# rclone

Installs rclone and puts its config in place for two jobs in `roles/cron`: the
off-site copy of the backups (restic uses the `cloud` remote) and the pull of
cloud folders to the primary drive.

Create the remote once with `rclone config` on any machine, and store the
resulting `rclone.conf` as `vault_rclone_conf`. The role writes it only if the
host has none: rclone refreshes the login in that file, so the live copy is
always the newer one.
