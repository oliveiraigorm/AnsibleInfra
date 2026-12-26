# diun

[Diun](https://crazymax.dev/diun/) checks once a week if the images of the
running containers have an update, and sends a Pushbullet note for each one. It
updates nothing: run the role of that container to update it.

Diun has no Pushbullet notifier, so it calls a small script
(`templates/diun-pushbullet.sh.j2`).

It watches every container. To leave one out, give it the label
`diun.enable=false`. The schedule is in `defaults/main.yml`.
