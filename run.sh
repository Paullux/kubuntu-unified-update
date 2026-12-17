#!/usr/bin/env bash
set -uo pipefail

app_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd) || exit 1
status=0

if command -v apt >/dev/null; then
    if ! (sudo apt update && sudo apt upgrade -y && sudo apt autoremove); then
        status=1
    fi
fi

if command -v snap >/dev/null; then
    sudo snap refresh || status=1
fi

if command -v flatpak >/dev/null; then
    flatpak update --appstream || status=1
    if ! (flatpak update && flatpak uninstall --unused); then
        status=1
    fi
fi

if ! bash "$app_dir/update-sera"; then
    status=1
fi
sera="$HOME/.local/bin/sera"
if [[ ! -x "$sera" ]]; then
    sera=$(type -P sera) || exit 1
fi
if ! command -v jq >/dev/null || ! command -v kpackagetool6 >/dev/null; then
    printf '%s\n' 'Sera requires jq and kpackagetool6.' >&2
    exit 1
fi
sera_tmp=$(mktemp -d) || exit 1
trap 'rm -rf -- "$sera_tmp"' EXIT
TMPDIR="$sera_tmp" "$sera" -u || status=1

exit "$status"
