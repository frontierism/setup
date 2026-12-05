# Preferences

macOS and app defaults to apply after [provision](../provision/README.md) installs the apps
and [dotfiles](../dotfiles/README.md) copies their configuration. This step changes
app preferences and macOS file associations rather than copying entire settings
stores into this public repo.

```sh
./preferences/install.sh          # apply the defaults and verify them
./preferences/install.sh --check  # report differences without applying changes
```

Run it on each new Mac after provision and dotfiles. Repeated runs are safe; a run
with nothing to change creates no backup. Quit Claude before applying a changed
editor preference. Reopen ChatGPT/Codex after changing its preferences, and open a
new terminal to pick up the shell's `EDITOR` and `VISUAL` values.
macOS may ask you to confirm a group of file types. Choose **Use Grok Build**
or **Use Cursor**, depending on the name macOS shows for the installed app.

## Automatic appearance

The installer sets macOS Appearance to **Auto** so system-following apps use light
mode during the day and dark mode at night. It checks the saved
`AppleInterfaceStyleSwitchesAutomatically` preference and changes only that key.
Grok Build follows system appearance. `--check` reports if Auto has been turned off.

## Editor defaults

[`editor.json`](editor.json) selects Grok Build for the following actions.

- Code and plain-text file types in macOS, including Rust, Cargo/TOML, Markdown,
  TXT, CSV/TSV, source languages, scripts, configuration files and diffs. Broad
  text/source types provide a fallback; explicit extensions replace older specific choices.
- Files and repositories opened from Codex desktop. Existing per-project editor overrides
  are cleared so they inherit the global choice. This uses Codex's configuration API to update
  selected settings in its local `config.toml`.
- Codex CLI file links, through `file_opener = "cursor"`.
- Claude desktop's **Open in** actions, through the selected editor preference in
  `preferences.epitaxyPrefs` inside `claude_desktop_config.json`. Only that field is
  merged; MCP servers, sign-ins and other local preferences are preserved.

The desktop app keeps Cursor's macOS bundle ID. The installer accepts either
`Grok Build.app` or `Cursor.app` with that ID.

Codex desktop's **Cursor** choice looks for the legacy app filename. If the
editor is installed only under `Grok Build.app`, the preferences installer creates
a `~/Applications/Cursor.app` symlink for that choice. An existing app at the
compatibility path takes precedence in Codex and is reported if it points elsewhere.
Codex CLI file links and Claude's **Open in Cursor** action still use `cursor://`.
The installer reports those actions as blocked if the installed editor drops the
scheme. This requires support in the respective app before changing those values.

GitHub Desktop recognizes the editor by bundle ID and currently labels it
**Cursor**. If an existing profile has another editor selected, choose **GitHub
Desktop → Settings → Integrations → External Editor → Cursor**.
[GitHub Desktop editor settings](https://docs.github.com/en/desktop/configuring-and-customizing-github-desktop/configuring-a-default-editor-in-github-desktop)

Git's global `core.editor` uses `vim` for commit messages, amend and interactive
rebase. The dotfiles also set `EDITOR` and `VISUAL` to `vim` for terminal editing.
Vim is included with macOS and checked by provision; no Homebrew package is needed.

macOS folder handlers, web links, images, PDFs, office documents and spreadsheet
workbooks are outside this file-type list. CSV and TSV are plain-text formats and
open in Grok Build. HTML also keeps its browser handler because macOS treats changing
the HTML default through this API as changing the default web browser.
Extensionless files use the content type macOS recognizes.

## Codex project roots

The same preferences step sets these portable values in `~/.codex/config.toml`:

```toml
project_root_markers = [".codex-root"]
project_doc_max_bytes = 65536
file_opener = "cursor"
```

Codex uses `.codex-root` to find the workspace's project instructions. The
context installer creates this marker at `~/Developer/frontierism`, so Codex can
load organization guidance and the guidance in each child checkout. Add a marker
to other projects where explicit root discovery is wanted. The instruction size
limit is 64 KiB.

The helper writes only the listed keys through Codex's configuration API. It
preserves unrelated settings and TOML comments. It does not copy authentication,
session history, paths or project trust decisions from the old Mac; sign in and
trust the checkout on the new Mac as usual.

## Applying and backups

The helper uses Apple's
[default-application API](https://developer.apple.com/documentation/appkit/nsworkspace/setdefaultapplication(at:toopen:completion:))
and the installed Codex CLI's
[configuration API](https://learn.chatgpt.com/docs/app-server#config-rpc-examples-for-app-settings).
It sends configuration requests only, without starting a Codex chat or a model run.
Apple's Command Line Tools, installed during provision, compile the small native
helper into a local cache on its first use. Using the current macOS API also covers
uncommon extensions with dynamic content types that older association tools reject.

Before making changes it saves only the previous file handlers, selected Codex
settings, Claude editor choice, Git editor and automatic appearance setting to
`~/.local/state/frontierism/preferences/` (or under
`XDG_STATE_HOME`). Backups are private local files and never enter the repo.
They record the previous handlers for restoring an association through Finder's
**Get Info → Open with → Change All**; `null` means no previous default could be
resolved. The appearance value is `true`, `false` or `null` for an unset key.
No other app preferences or Codex state are exported.
