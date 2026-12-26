# git_mirror

Keeps a bare mirror of every GitHub repository of `git_mirror_owner` (private
ones, forks and wikis included, organizations not) in `~/backups/git`. The
restic backup runs the script first and saves the result under the tag
`github`.

The mirrors only gain things. A branch, tag or repository deleted on GitHub
stays here, and commits dropped by a force-push are kept.

The host needs two things first:

- `gh auth login`, as the owner. The script lists the repositories with it.
- An SSH key that GitHub accepts, without a passphrase prompt.

The role runs only on a host that has a `github` entry in
`restic_backup_source_paths`.
