# Mac setup

Provision a Mac with Homebrew and developer tools, sync portable dotfiles, and
apply selected macOS and app preferences. Claude Code and Codex are installed
here. Their shared skills and instructions live in [frontierism/context](https://github.com/frontierism/context).

## Set up a new Mac

Follow the [new Mac guide](provision/README.md#new-machine). Once installed, run
`./install.sh --check` to check every component on this Mac.

| Command | Purpose |
| --- | --- |
| `./provision/install.sh` | Install Homebrew, packages, and tools. [Packages and options](provision/README.md) |
| `./dotfiles/install.sh` | Install missing shell, editor, terminal, and Rex configs. [Sync dotfiles](dotfiles/README.md) |
| `./preferences/install.sh` | Apply appearance, file associations, and selected app preferences. [Defaults and backups](preferences/README.md) |

`./install.sh` runs the three components in order and stops when a component
needs attention. Each component accepts `--check`. The dotfiles installer also
accepts `--pull` to capture local changes and `--push` to apply the saved
version with backups.

Run the installer tests with `python3 -m unittest discover -s tests`, the editor
sync tests with `python3 -m unittest discover -s dotfiles/cursor`, and the
preference tests with `python3 -m unittest discover -s preferences`.
Reproducible macOS provisioning, dotfiles, and app preferences.
