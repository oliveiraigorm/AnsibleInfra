# firewall

Host firewall (ufw): nothing comes in unless it is from the LAN or the VPN.

IPv6 usually has no NAT, so with a public IPv6 address everything that listens
on `[::]` can be reached from the internet unless a firewall stops it. This
role does that on the host itself and does not depend on the router.

## Rules

- **Allowed:** the LAN (`lan_network` in `group_vars/all/vars.yml`), IPv6
  link-local and the Docker bridges (`firewall_trusted_networks`), and
  everything in on `tailscale0` (`firewall_trusted_interfaces`).
- **Routed through `tailscale0`:** allowed, for a subnet router or an exit node.
- **Open to everyone:** nothing (`firewall_public_ports` is empty).
- **Everything else in:** denied. Outgoing traffic is allowed.

Ports published by Docker do not go through ufw. A container that only Caddy
should reach is published on `127.0.0.1` in its own role.

## Safety net

A wrong rule could cut off SSH. So on the first run the role schedules
`ufw disable` in 10 minutes (`systemd-run --unit=ufw-safety-disable`), enables
ufw and opens a fresh SSH connection. It cancels the timer only if that
connection works. If the run dies partway, ufw turns itself off.

Set `lan_network` before the first run.
