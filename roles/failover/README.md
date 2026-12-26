# failover

If the server stops answering, a small second machine (the standby) takes over the password vault
(Vaultwarden), at the same address and with a copy at most 5 minutes old.

The two machines are the `failover` group in `hosts`. Settings are in
`group_vars/failover/vars.yml`, and each host has its own
`failover_interface`, `failover_lan_ip` and `failover_priority`.

## How it works

- **One floating address** (`failover_vip`) belongs to the machine that is
  serving. keepalived moves it with VRRP over the LAN.
- **Health checks.** The primary is healthy while every service in
  `failover_services` answers. After 45 seconds without an answer, or at once
  when it loses its network link, it gives up the address. The standby only
  checks that it can reach the router, so a standby that lost its own cable does not
  take the address.
- **Sync.** Every 5 minutes the primary exports the data and sends it with
  rsync. Its SSH key reaches only one folder on the standby (`rrsync`).
  The export is a consistent copy made by `vaultwarden backup`, never the live
  database file. One note is sent when the last good sync is an hour old.
- **Takeover.** The standby loads the last copy, then starts the container. A
  service with no synced copy is not started.
- **No automatic way back** (`nopreempt`). The standby then has the newer data,
  so moving back is a playbook that copies it first.
- **Certificates.** Both machines run Caddy with the same internal CA for the
  address, and each gets its own Let's Encrypt certificate for the name
  (`failover_names`), so clients don't notice the change.

Everything goes through one script, `/usr/local/bin/failover`. Run it without
arguments to see its commands.

## What you lose in a failover

Up to 5 minutes of changes: the ones made after the last sync. They stay on the
primary, and the failback replaces them with the standby's data.

## First deploy

1. Run the play on the primary. It creates the sync key, and keepalived there
   takes the address.
2. Run the play on the standby. It trusts the sync key.
3. Wait for the first sync (5 minutes), then run the play on the standby again.
   It starts keepalived only when every service has a synced copy. Before that
   it would take the address with nothing to serve.

## Moving back

When the primary is healthy again:

```bash
ansible-playbook playbooks/failback.yaml --vault-password-file .ansible_vault_pass
```

It stops the vault on the standby, copies the data to the primary, starts it
there and moves the address. The replaced data is kept as `data.prev-*`.

## Checking the state

- Who holds the address: `failover active && echo yes` on each machine.
- State changes: `journalctl -t failover` and `journalctl -u keepalived`.
- Syncs: `journalctl -t failover-push` on the primary.

## Adding a service

1. Add `templates/services/<name>.sh.j2` with `CONTAINERS`, `healthy`,
   `export_data` and `import_data`.
2. Add the service to `failover_services`.
3. Include its role in `tasks/standby.yml`, with the container created but not
   started.
4. Serve it in `templates/Caddyfile.standby.j2`.
