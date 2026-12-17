#!/usr/bin/env bash
set -euo pipefail

aliases="$HOME/.bash_aliases"
app_dir="$HOME/.local/share/kubuntu-unified-update"

if [[ -L "$aliases" || ( -e "$aliases" && ! -f "$aliases" ) ]]; then
    printf '%s\n' 'Expected a regular ~/.bash_aliases file.' >&2
    exit 1
fi

if [[ -f "$aliases" ]] && grep -q '^alias .* # kubuntu-unified-update$' "$aliases"; then
    alias_tmp=$(mktemp "$HOME/.bash_aliases.XXXXXX")
    trap 'rm -f -- "$alias_tmp"' EXIT
    chmod --reference="$aliases" "$alias_tmp"
    awk '!/^alias .* # kubuntu-unified-update$/' "$aliases" > "$alias_tmp"
    mv -fT -- "$alias_tmp" "$aliases"
fi

if [[ -d "$app_dir" ]]; then
    rm -f -- "$app_dir/run.sh" "$app_dir/update-sera" "$app_dir/uninstall.sh"
    rmdir -- "$app_dir" 2>/dev/null || true
fi
printf '%s\n' 'Kubuntu Unified Update removed. Open a new Bash session to clear its alias.'
