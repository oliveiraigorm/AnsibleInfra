# AnsibleInfra

Ansible playbooks and roles for a self-hosted server: apps in Docker, an optional
standby machine that takes over the password vault when the server is down, and
encrypted backups in several places.

> **This is a public copy of a private repository.** Every address, domain,
> token, ID, machine and drive name is an example, and the encrypted vault files are left out. Set
> your own values before you run anything: see [What to set](#what-to-set).

## What it runs

| Part | Where |
| --- | --- |
| **Reverse proxy**: Caddy with HTTPS for every app. Only the LAN and the VPN can reach it; certificates come through a DNS check, so no port is open to the internet. | `roles/containers/caddy` |
| **Failover**: if the server stops answering, the standby takes over Vaultwarden at the same address, with a copy at most 5 minutes old. | `roles/failover`, `playbooks/failback.yaml` |
| **Backups**: daily restic backup, copied to other drives, to cloud storage and to an append-only server on the standby. | `roles/restic_backup`, `roles/cron`, `roles/containers/restic_server` |
| **Backup checks**: a weekly report, and a monthly restore of the off-site copy into temporary containers. | `roles/restic_backup` |
| **Hardening**: firewall that denies by default, SSH with keys only, automatic system updates. | `roles/firewall`, `roles/base`, `roles/auto_updates` |
| **Monitoring**: Netdata, Scrutiny (disk health), Healthchecks.io alerts when a backup or copy does not run, and Pushbullet notes for new container images and pending updates. | `roles/containers/{netdata,scrutiny,diun}`, `roles/updates_report` |
| **Antivirus**: ClamAV scans new files when they arrive. No resident daemon. | `roles/containers/clamav` |
| **Start on demand**: Sablier starts the heavy apps when somebody opens them and stops them when idle. | `roles/containers/sablier` |
| **Apps**: Vaultwarden, Immich, Plex, Sonarr, Radarr, Prowlarr, Jackett, Transmission, Tautulli, Snapotter, UniFi, Homer (dashboard) and a shared PostgreSQL for apps you add. xTeVe is created but stopped. | `roles/containers` |

Many roles have a README that explains how they work and why.

## Structure

```
├── hosts                      # The machines, and the failover pair
├── group_vars/
│   ├── all/vars.yml           # Common settings
│   ├── all/vault.yml.example  # Every secret, with sample values
│   └── failover/vars.yml      # The floating address
├── host_vars/                 # Settings of each machine
├── playbooks/
│   ├── main.yaml              # Everything
│   ├── failback.yaml          # Move the vault back after a failover
│   └── immich-import.yaml     # Import a folder of photos into Immich
├── roles/
│   ├── system/  base/         # The full server / a small host such as the standby
│   ├── docker/  firewall/  mounts/  cron/  restic_backup/  failover/  ...
│   └── containers/            # One role for each app
│       └── media/
└── windows-scripts/           # PowerShell scripts, run by hand on Windows
```

`main.yaml` has three parts: the server, the standby, and the backup of all
hosts. `roles/opencode` is not in it. It is a small separate role that installs
the opencode CLI.

## Requirements

- On your computer: Ansible, and the collections in `requirements.yml`. Run it
  from Linux, macOS or WSL. In WSL, clone into your Linux home, not to `/mnt/c`:
  Ansible ignores `ansible.cfg` in a folder that everyone can write to.
- On the server: Ubuntu, and a user with your SSH key and `sudo`.
- For the apps: a domain with its DNS at Cloudflare. For notes and alerts:
  accounts at Pushbullet and Healthchecks.io.
- Optional: a second machine for the standby (a Raspberry Pi is enough), and
  cloud storage that rclone supports.

## Try it on one host

This sets up Docker and the dashboard on one server.

```bash
git clone https://github.com/oliveiraigorm/AnsibleInfra.git
cd AnsibleInfra
ansible-galaxy collection install -r requirements.yml

# The secrets: put your sudo password in vault_ansible_become_password.
# The sample values are fine for the rest of this test.
echo "your-vault-password" > .ansible_vault_pass
cp group_vars/all/vault.yml.example group_vars/all/vault.yml
ansible-vault encrypt group_vars/all/vault.yml --vault-password-file .ansible_vault_pass
ansible-vault edit group_vars/all/vault.yml --vault-password-file .ansible_vault_pass
```

Then set the server's address in `hosts` and your user name in
`group_vars/all/vars.yml`, and run:

```bash
ansible-playbook playbooks/main.yaml --vault-password-file .ansible_vault_pass \
  --limit server --tags docker,homer
```

Homer listens on the server itself only (Caddy publishes it), so look at it
through SSH: `ssh -L 8095:127.0.0.1:8095 <user>@<server>`, then open
<http://localhost:8095>. The links in it work once the other roles are deployed.

Every role has a tag (see `playbooks/main.yaml`). Add them one by one, or leave
`--tags` out to deploy everything.

`.gitignore` leaves out `vault.yml` and the password file, so they are not
committed by accident.

## What to set

| File | What |
| --- | --- |
| `hosts` | The address of each machine. Remove the ones you don't have. With one server, remove `standby` and the `[failover]` group, and in `host_vars/server/vars.yml` the `restic_standby_*` settings and the `standby` entry of `cron_remote_mirrors`. |
| `group_vars/all/vars.yml` | `username`, `timezone`, `home_domain`, and `lan_network`. **The firewall trusts `lan_network`, so set it before you run that role.** |
| `group_vars/all/vault.yml` | The secrets. `vault.yml.example` lists all of them. |
| `group_vars/failover/vars.yml` | `failover_vip` (a free address on your LAN) and `failover_router`. |
| `host_vars/server/vars.yml` | `lan_host`, `failover_interface`, the external drives (`mounts_drives`), what to back up (`restic_backup_source_paths`), where the copies go (`cron_drive_mirrors`, `cron_remote_mirrors`) and the Healthchecks.io IDs. |
| `host_vars/standby/vars.yml` | The same kind of settings for the standby. |
| `host_vars/workstation`, `host_vars/laptop` | Other computers that back up to the server. Remove the ones you don't have. |

Search for `192.0.2.`, `example.com` and `your-` to find the placeholders. The
other settings, with their defaults, are in `defaults/main.yml` of each role.

`mounts_drives`, `restic_backup_source_paths` and the lists of copies are
examples. Empty them, or put yours there, before you run `mounts`, `cron` or
`restic-backup`.

## Backups

- Each entry in `restic_backup_source_paths` is saved every day under its own
  tag. Vaultwarden and the Postgres databases you list are saved from a
  consistent copy, not from the live data.
- The primary drive holds the repository. `restic copy` then writes it to the
  other drives, to cloud storage (off-site) and to the standby. Each copy is a
  repository of its own.
- The REST server on the standby is append-only: the main server can add to that
  copy but cannot delete from it.
- Every week, `restic check` runs on the repository and on each copy, and a note
  shows the newest snapshot of each app and the free space.
- Every month, the off-site copy is restored into containers without network
  access. The test checks the data and that Vaultwarden starts from it.
- A backup or copy that fails, or does not run, raises an alert at
  Healthchecks.io.

Details: [`roles/restic_backup`](roles/restic_backup/README.md) and
[`roles/cron`](roles/cron/README.md).

## How it is checked

[`.github/workflows/lint.yml`](.github/workflows/lint.yml) runs `ansible-lint` on
every push and pull request, which includes a syntax check of the playbooks. To
run the same on your computer:

```bash
ansible-lint
ansible-playbook playbooks/main.yaml --syntax-check
```

There are no automated tests that deploy to a real machine.

## Import photos into Immich

```bash
ansible-playbook playbooks/immich-import.yaml -e import_path=/path/to/photos \
  --vault-password-file .ansible_vault_pass
```

The folder is one on the server. It needs `vault_immich_api_key`.

## Author

*   Igor Oliveira
