# vaultwarden

[Vaultwarden](https://github.com/dani-garcia/vaultwarden), a small server for
the Bitwarden apps.

- Caddy serves it under `/vault`. The container itself listens on `127.0.0.1`
  only.
- Sign-up is closed. Invite accounts from `/vault/admin`, with the token whose
  hash is `vaultwarden_admin_token`.
- It runs as the normal user, so the restic backup can read its data.
- `roles/failover` can keep a copy on a second machine, and
  `roles/restic_backup` backs it up from a consistent copy of its database.

With the failover pair, point the Bitwarden apps at the name in
`failover_names` (`https://vault.<home_domain>`). It follows the address.
