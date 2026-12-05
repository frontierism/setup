# Provision

What I install on a new Mac: Homebrew and its formulae and casks, and a few tools that come from their own installers.

| Here         | What it is                                                                                  |
| ------------ | ------------------------------------------------------------------------------------------- |
| `Brewfile`   | The taps, formulae and casks, as `brew bundle dump` writes them.                            |
| `install.sh` | Installs Homebrew, whatever in the `Brewfile` isn't installed yet, and the [tools](#tools). |

## New machine

1. Install Apple's Command Line Tools and wait for the installer to finish.

   ```sh
   xcode-select --install
   ```

2. Clone both repositories. HTTPS works before you've configured a GitHub SSH key.

   ```sh
   mkdir -p ~/Developer/frontierism
   cd ~/Developer/frontierism
   git clone https://github.com/frontierism/setup.git
   git clone https://github.com/frontierism/context.git
   ```

3. Bring over `~/.Brewfile.private` and `~/.zshrc.private` if you use them. Run the
   provisioner from `setup`. It installs Homebrew, packages and apps from the
   Brewfile, and rustup, Claude Code, Codex, and Oh My Zsh. It also checks for Vim.

   ```sh
   cd ~/Developer/frontierism/setup
   ./provision/install.sh
   ```

4. Open a fresh terminal. Close Cursor before applying saved editor
   preferences. Applying the dotfiles replaces starter files with backups.

   ```sh
   cd ~/Developer/frontierism/setup
   ./dotfiles/install.sh --push
   ~/Developer/frontierism/context/install.sh
   ./preferences/install.sh
   ```

   The context installer links the skills and instructions for both agents.
   Follow the [context README](https://github.com/frontierism/context#install)
   to apply saved Claude Code settings if the app already wrote different ones.
   If you use Rex, its [workflow guide](../dotfiles/rex/README.md) covers shortcuts
   and the one-time Codex hook approval.

5. Reopen the apps after updating their preferences. Run `./install.sh --check`
   from `setup` and `./install.sh --check` from `context` to check the setup.

Install App Store apps and any other tools outside this Brewfile separately.

## Use

From the repo root:

```sh
./provision/install.sh          # install Homebrew, tools, and what is missing from the Brewfile
./provision/install.sh --check  # only report
./provision/install.sh --pull   # rewrite the Brewfile from what is installed here, to review and commit
```

An entry in the `Brewfile` that isn't installed here is `missing`, and one that is installed here but isn't in the `Brewfile` is `unlisted`. Nothing is uninstalled, and nothing already installed is upgraded unless a new install needs it.

Homebrew ships the GUI editor through the [`grok-build-app` cask](https://formulae.brew.sh/cask/grok-build-app),
formerly named `cursor`. Its editor profile still lives under `Cursor/User`.
The [`grok-build` cask](https://formulae.brew.sh/cask/grok-build) provides the
terminal agent command `grok`.

VS Code and Zed, including their
Insiders/Preview casks, are excluded from installs and `--pull`, even if an older
Mac or private Brewfile still lists them. Existing installations are reported as
`unlisted`; the scripts do not uninstall apps from the current Mac.

After installing or removing something with `brew`, run `./provision/install.sh --pull` and commit. After adding a line here, run `./provision/install.sh`. Run `--pull` on the Mac that has everything because it rewrites the Brewfile in Homebrew's order and drops custom comments.

Homebrew only loads a formula or cask from a third-party tap once it has been told to trust it. The `Brewfile` carries that as `trusted: true`, so a new Mac trusts the same ones. Something that is installed but not trusted is left out by `brew bundle dump`, and reported here as `skipped`.

## Kept out of this repo

This repo is public. A formula or cask that I'd rather not list in it goes in `~/.Brewfile.private`, written as it would be in the `Brewfile`:

```ruby
cask "some-app"
```

The installer installs from both files, and `--pull` leaves those entries out of the `Brewfile`. `--pull` refuses to run on a Mac that doesn't have the file, because it would put everything installed there into the `Brewfile`. An empty file is enough to say that nothing is private.

## Tools

These have their own installers and update themselves, so they aren't taken from Homebrew. Each is installed only if it isn't there yet.

The installer also ensures rustup has `rust-src`, `rustfmt` and `clippy` for editor
analysis, formatting and linting, including on Macs where Rust is already installed.

| Tool        | Installer                                                                   |
| ----------- | --------------------------------------------------------------------------- |
| rustup      | `https://sh.rustup.rs`                                                      |
| Claude Code | `https://claude.ai/install.sh`                                              |
| Codex       | `https://chatgpt.com/codex/install.sh`                                      |
| Oh My Zsh   | `https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh` |

Oh My Zsh's installer writes a starter `~/.zshrc` when there isn't one, and leaves one that is there alone. The [dotfiles](../dotfiles/README.md#zsh) put mine in its place.
