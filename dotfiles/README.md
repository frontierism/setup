# Dotfiles

My terminal, shell, editor and agent config for macOS.

| Here                           | Goes to                                                      |
| ------------------------------ | ------------------------------------------------------------ |
| `cursor/settings.json`        | `~/Library/Application Support/Cursor/User/settings.json`   |
| `cursor/keybindings.json`     | `~/Library/Application Support/Cursor/User/keybindings.json` |
| `cursor/extensions.txt`       | installed with Grok Build's desktop CLI                    |
| `cursor/preferences.json`    | selected editor preferences, merged into its local storage |
| `ghostty/config`               | `~/Library/Application Support/com.mitchellh.ghostty/config` |
| `rex/rex`                     | `~/.local/bin/rex`                                          |
| `rex/init.lua`                | `~/.config/rex/init.lua`                                    |
| `rex/preferences.json`        | selected Rex Mac settings, applied with `defaults`          |
| `zsh/zprofile`                 | `~/.zprofile`                                                |
| `zsh/zshrc`                    | `~/.zshrc`                                                   |

## Use

From the repo root:

```sh
./dotfiles/install.sh          # add what is missing and report differences
./dotfiles/install.sh --check  # only report
./dotfiles/install.sh --pull   # copy home's versions here, to review and commit
./dotfiles/install.sh --push   # overwrite home's copies from here, keeping a .bak-<time> of each
```

The files are copied, not linked, because the apps rewrite their config, and installers add lines to the zsh files. After changing a setting in an app, run `--pull` and commit. After editing a file here, run `--push`.

To bring another laptop up to date, pull what it changed first, so git can merge the two:

```sh
./dotfiles/install.sh --pull   # copy this laptop's changes here, then review and commit them
git pull --rebase
./dotfiles/install.sh --push
```

This repo is public, so `--pull` refuses a file that looks like it holds a credential.

## Editors and Rust

Grok Build is the only GUI code editor installed by [provision](../provision/README.md)
and configured here. Vim is the shell's preferred editor (`EDITOR` and `VISUAL` use `vim`).
The [preferences installer](../preferences/README.md) sets Git's global
`core.editor` to `vim` for commit messages, amend and interactive rebase.
Vim comes with macOS, so no extra package is needed. Grok Build is the default for
code/text files in macOS and for opening files and repositories from Codex.
It uses JetBrains Mono at 16 px, automatic line height and the GitHub Light Default and GitHub Dark Default themes, following the system appearance.

Grok Build continues to use `~/Library/Application Support/Cursor/User` for
the editor profile. The `cursor/` files capture its settings, keyboard shortcuts
and extension IDs. The installer uses the desktop CLI `grok-build` or `cursor`
to install extensions, including the Anysphere Python and remote-development extensions.

Project rules use `.cursor/rules/`, and the editor also reads the repo's `AGENTS.md`.
MCP settings use `.cursor/mcp.json` for a project and `~/.cursor/mcp.json` for the user.
[Grok Build rules](https://docs.grok.com/build/agents-window/help/customization/rules) · [Grok Build MCP settings](https://docs.grok.com/build/agents-window/help/customization/mcp)

`cursor/preferences.json` also captures a selected set of app preferences:
Cursor Tab is disabled, and the current privacy, agent, model, notification and
sidebar-size preferences and disabled-extension list are saved.
The helper reads and merges only explicitly named fields; it never exports the
whole database, sign-ins, team/account identifiers, chat history, MCP connections
or crash-reporting identifiers. Close Cursor before applying changed app
preferences; `--pull` and `--check` work while it is open. Existing local state is
backed up beside its database before a change. Cursor's storage format is internal,
so app upgrades may require updating this helper. Model availability still follows
the signed-in account. To sync just these preferences, run
`python3 dotfiles/cursor/preferences.py --pull`, `--push` or `--check` from the repo root.

The Cursor extension list includes rust-analyzer and Even Better TOML. Provision
installs rustup's `rust-src`, `rustfmt` and `clippy` components for analysis,
formatting and linting.

Cursor excludes directories named `worktrees` or `.worktrees` at any depth,
including `.claude/worktrees/` and `.codex/worktrees/`, so opening a parent repo
doesn't scan the nested checkouts. Open a particular worktree as its own project
when working in it. Cursor excludes these folders from its explorer, recursive
watcher and Git repository discovery; searches inherit the explorer exclusions.
It also excludes Cargo's `target` build output from scanning/watching. If adding
another worktree container name, update Cursor's settings here. Project settings
that override these lists should keep these patterns.

## Rex

The [provisioner](../provision/README.md) installs Rex from the `rex-app` cask.
The dotfile installer sets up the Rex launcher, Zsh completion, terminal
support, and Claude Code and Codex skills and hooks. See the
[Rex workflow guide](rex/README.md) for configuration and shortcuts.

`--check` checks the generated pieces too. `--push` backs up and applies the
selected Mac preferences; `--pull` reads only those preferences, never
the app's full preferences or its list of hosts. Rex's generated skill stays
managed by the installed app.

## zsh

`zsh/zshrc` loads Oh My Zsh with the plugins it names, then zsh-autosuggestions and zsh-syntax-highlighting. The [provisioner](../provision/README.md) installs all three, along with the commands the plugins complete. `zsh/zprofile` runs `brew shellenv`, which lets zsh find the completions Homebrew installs.

Tokens and work details go in `~/.zshrc.private`, which `~/.zshrc` reads if it is there. That file isn't in this repo, so it is carried to a new Mac by hand. When something adds a credential to `~/.zshrc`, `--pull` refuses the file until the line is moved there.

For a fresh Mac, follow the [new Mac guide](../provision/README.md#new-machine). Claude Code settings and shared agent skills are maintained in [frontierism/context](https://github.com/frontierism/context).
