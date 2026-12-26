# docker

Installs Docker and writes `/etc/docker/daemon.json`: no userland proxy (so
containers see the real client address) and a log limit for each container
(`docker_log_max_size` × `docker_log_max_file`).

## A changed `daemon.json` does not restart Docker

Docker reads these settings only when it starts, and a restart stops every
container. So a run only writes the file and says that a restart is pending.
The settings start with the next restart of Docker: a reboot, an update of
Docker, or this, at a quiet moment:

```bash
ansible-playbook playbooks/main.yaml --tags docker --limit server -e docker_restart=true
```

With the failover pair, stop keepalived on the standby first and start it again
after: otherwise the restart can move the address there.

## The log limit reaches a container when it is created again

A restart is not enough. To see which containers have the limit:

```bash
docker ps -aq | xargs docker inspect -f '{{.Name}} {{json .HostConfig.LogConfig.Config}}'
```
