# restic_server

A restic REST server on a second machine (here the standby), which holds a
copy of the backup repository.

- **Append-only.** The server that sends the copy can add snapshots, but cannot
  delete or change them. If that server is compromised, this copy survives.
- **Capped.** Above `restic_server_max_size_gb` an upload fails, and the copy
  job reports it. The standby's disk does not fill up.
- **TLS.** The role creates a self-signed certificate, and
  `roles/restic_backup` makes the sending server trust exactly that one.

One user (`restic_server_user`) with a password: `restic_rest_password` on the
sending side, its bcrypt hash in `restic_rest_password_hash` here.
