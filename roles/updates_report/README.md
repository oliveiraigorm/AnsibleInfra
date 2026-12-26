# updates_report

A weekly Pushbullet note: updates that are waiting, whether a reboot is needed,
and how long the release still gets security updates. The title starts with
`WARN` when something needs attention.

The script only reads. It installs, refreshes and restarts nothing. It needs the
`pushbullet` role.

Settings are in `defaults/main.yml`. `updates_report_support_ends` must list the
release of every host.
