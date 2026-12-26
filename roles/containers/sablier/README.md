# sablier

[Sablier](https://sablierapp.dev/) starts a container when a request for it
reaches Caddy, and stops it after 30 minutes without requests. Here it saves
the memory of Immich (four containers).

- Turn it on with `sablier_enabled: true`. When it is off, those containers
  always run.
- A container opts in with the labels `sablier.enable=true` and
  `sablier.group=<name>`. Its role creates it without starting it.
- The browser gets a "starting" page. API calls, such as the ones of a phone
  app, wait until the container is healthy. The rules are in the Caddyfile.
- Sablier uses the Docker socket, which is the same as root on the host. So its
  port is on `127.0.0.1` only.

It runs last in the playbook: when it starts, it stops every container that has
its label.
