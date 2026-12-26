# auto_updates

Installs the distribution's updates each day at 14:30 with
`unattended-upgrades`, away from the nightly backups. It never reboots.

Docker, containerd, Tailscale and keepalived are left out: their updates stop
every container, cut the VPN or move the failover address. Update them by hand.

The role works on Ubuntu, Debian and Raspberry Pi OS. `updates_report` tells
you what is still waiting.
