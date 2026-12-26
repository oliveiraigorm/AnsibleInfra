# mounts

Mounts the external drives in `mounts_drives` on `~/mnt/<name>`, by file system
label.

- **A missing drive does not stop the boot** (`nofail`, with a short timeout).
- **The folders under the mounts are immutable** (`chattr +i`). When a drive is
  not plugged in, nothing can write into the empty folder and fill the system
  disk.
- **Docker starts after the drives** marked `docker_waits: true`, so a container
  never starts on an empty folder. It does not depend on them: if a drive is
  missing, Docker starts without it.

The list is empty by default, and then no drive is touched. There is an example
in `host_vars/server/vars.yml`. The host needs `ntfs-3g`, or set
`fstype` for each drive.
