#!/usr/bin/env bash
# Copies the dotfiles here into place on macOS. A plain run adds what is missing and reports files
# that differ, without overwriting them. --check only reports, --push overwrites home's copies from
# here (keeping a backup of each), and --pull copies home's versions back here to review and commit.
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
mode="${1:-}"
case "$#:$mode" in
    0: | 1: | 1:--check | 1:--push | 1:--pull) ;;
    *) echo "usage: $0 [--check | --push | --pull]" >&2; exit 2 ;;
esac
failed=0
support="$HOME/Library/Application Support"
stamp="$(date +%Y%m%d-%H%M%S)"

# The apps rewrite their config, and installers add to the zsh files, so the files are copied, not
# linked.
files=(
    "cursor/settings.json|$support/Cursor/User/settings.json"
    "cursor/keybindings.json|$support/Cursor/User/keybindings.json"
    "ghostty/config|$support/com.mitchellh.ghostty/config"
    "rex/rex|$HOME/.local/bin/rex"
    "rex/init.lua|${XDG_CONFIG_HOME:-$HOME/.config}/rex/init.lua"
    "zsh/zprofile|$HOME/.zprofile"
    "zsh/zshrc|$HOME/.zshrc"
)

# Replaces $2 with a copy of $1, keeping the mode of the file it replaces.
copy() {
    mkdir -p "$(dirname "$2")"
    cp "$1" "$2.tmp.$$"
    if [[ -e "$2" ]]; then
        chmod "$(stat -f %Lp "$2")" "$2.tmp.$$"
    fi
    mv "$2.tmp.$$" "$2"
}

# This repo is public, so --pull refuses a file that looks like it holds a credential.
key_formats='(^|[^A-Za-z0-9_-])(sk-(ant-)?[A-Za-z0-9_-]{20}|gh[pousr]_[A-Za-z0-9]{30}|github_pat_[A-Za-z0-9_]{20}|xox[abprs]-[A-Za-z0-9-]{10}|(AKIA|ASIA)[0-9A-Z]{16}|AIza[0-9A-Za-z_-]{35})|-----BEGIN [A-Z ]*PRIVATE KEY'
assignments="(api[_-]?key|secret|token|passw(or)?d)[a-z_]*[\"']?[[:space:]]*[:=][[:space:]]*[\"']?[A-Za-z0-9+/_.-]{16}"
holds_credential() {
    grep -Eq -e "$key_formats" "$1" || grep -Eiq -e "$assignments" "$1"
}

for entry in "${files[@]}"; do
    src="$root/${entry%%|*}"
    dst="${entry#*|}"
    if [[ ! -e "$dst" ]]; then
        if [[ "$mode" == --check || "$mode" == --pull ]]; then
            echo "missing  $dst"
            failed=1
        else
            copy "$src" "$dst"
            echo "copied   $dst"
        fi
    elif cmp -s "$src" "$dst"; then
        echo "ok       $dst"
    elif [[ "$mode" == --push ]]; then
        cp -p "$dst" "$dst.bak-$stamp"
        copy "$src" "$dst"
        echo "updated  $dst (the old one is $dst.bak-$stamp)"
    elif [[ "$mode" == --pull ]] && holds_credential "$dst"; then
        echo "REFUSED  $dst looks like it holds a credential; take it out before pulling"
        failed=1
    elif [[ "$mode" == --pull ]]; then
        copy "$dst" "$src"
        echo "pulled   $dst"
    else
        echo "drift    $dst differs: --pull keeps home's, --push keeps this repo's"
        failed=1
    fi
done

"$root/rex/setup.sh" "$mode" || failed=1

list="$root/cursor/extensions.txt"
editor_cli="$(command -v grok-build || command -v cursor || true)"
# The desktop bundle can provide the CLI before its shell command is installed.
if [[ -z "$editor_cli" ]]; then
    for app in "/Applications/Grok Build.app" "$HOME/Applications/Grok Build.app" \
               "/Applications/Cursor.app" "$HOME/Applications/Cursor.app"; do
        bundle_id="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleIdentifier' "$app/Contents/Info.plist" 2>/dev/null || true)"
        [[ "$bundle_id" == com.todesktop.230313mzl4w4u92 ]] || continue
        for command in grok-build cursor; do
            candidate="$app/Contents/Resources/app/bin/$command"
            if [[ -x "$candidate" ]]; then
                editor_cli="$candidate"
                break 2
            fi
        done
    done
fi
if [[ -z "$editor_cli" ]]; then
    echo "missing  Grok Build. Run ./provision/install.sh first"
    failed=1
elif ! installed="$("$editor_cli" --list-extensions)"; then
    echo "FAILED   Grok Build extensions: couldn't list the installed ones"
    failed=1
elif [[ "$mode" == --pull ]]; then
    sort -f <<<"$installed" >"$list.tmp.$$"
    mv "$list.tmp.$$" "$list"
    echo "pulled   Grok Build extensions"
else
    installed="$(tr '[:upper:]' '[:lower:]' <<<"$installed")"
    missing=0
    while IFS= read -r extension; do
        [[ -n "$extension" ]] || continue
        if grep -qxF "$(tr '[:upper:]' '[:lower:]' <<<"$extension")" <<<"$installed"; then
            continue
        fi
        missing=1
        if [[ "$mode" == --check ]]; then
            echo "missing  Grok Build extension $extension"
            failed=1
        elif "$editor_cli" --install-extension "$extension" >/dev/null; then
            echo "added    Grok Build extension $extension"
        else
            echo "FAILED   Grok Build extension $extension"
            failed=1
        fi
    done <"$list"
    if [[ "$missing" == 0 ]]; then
        echo "ok       Grok Build extensions"
    fi
fi

python3 "$root/cursor/preferences.py" "$mode" || failed=1

exit "$failed"
