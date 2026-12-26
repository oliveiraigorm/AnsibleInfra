# base

Base setup for a small host, such as a single-board computer. The full home server uses
the `system` role instead, which shares the SSH part (`tasks/ssh.yml`).

## What it does

- Sets the timezone.
- Creates the user (`username`) in the `sudo` group. The password is set only
  when the user is created, so an existing user is never rewritten.
- Installs the public SSH key, then turns off root login and password login.
- Allows only post-quantum hybrid SSH key exchange (`base_ssh_kex_algorithms`).
  The SSH client must support one of them too: OpenSSH 8.5 or newer.
- Pings Healthchecks.io every 30 minutes, if `up_healthcheck_id` is set.

`sshd -t` checks the new SSH settings before they are installed. Use the role
together with `firewall`.
