#!/usr/bin/env bash
# Run the Mac installers in order. --check only reports.
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
mode="${1:-}"
case "$#:$mode" in
    0: | 1:--check) ;;
    1:-h | 1:--help)
        echo "usage: $0 [--check]"
        exit 0
        ;;
    *)
        echo "usage: $0 [--check]" >&2
        exit 2
        ;;
esac

# Make newly installed commands available to the later steps.
export PATH="$PATH:$HOME/.local/bin:$HOME/.cargo/bin:/opt/homebrew/bin:/usr/local/bin"
failed=0
for component in provision dotfiles preferences; do
    printf '\n%s\n' "$component"
    if "$root/$component/install.sh" ${mode:+"$mode"}; then
        continue
    fi
    failed=1
    if [[ "$mode" != --check ]]; then
        echo "stopped  $component needs attention. See ./$component/install.sh." >&2
        exit "$failed"
    fi
done
exit "$failed"
