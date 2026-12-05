# Mac setup

- Keep repeatable provisioning in `provision/`, portable configs in `dotfiles/`, and app or OS defaults in `preferences/`.
- Keep private configuration and authentication in local files. Review exactly what `--pull` captured before staging it.
- Preserve the non-mutating `--check` mode and keep existing backups when changing installers.
- Follow the organization guidance in `../AGENTS.md` when this repo is checked out inside the Frontierism workspace.
