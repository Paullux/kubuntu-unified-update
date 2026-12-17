#!/usr/bin/env bash
set -euo pipefail

alias_name=màj
source_url=''
while (( $# )); do
    case "$1" in
        --alias) alias_name="${2:?Missing alias name}"; shift 2 ;;
        --source) source_url="${2:?Missing raw source URL}"; shift 2 ;;
        -h|--help)
            printf '%s\n' 'Usage: bash install.sh [--alias NAME] [--source HTTPS_RAW_BASE]'
            exit 0 ;;
        *) printf 'Unknown option: %s\n' "$1" >&2; exit 2 ;;
    esac
done

if [[ ! "$alias_name" =~ ^[a-zA-Z0-9_àÀ][a-zA-Z0-9_àÀ-]*$ ]]; then
    printf '%s\n' 'Use letters A-Z, à, digits, underscores or hyphens for the alias.' >&2
    exit 2
fi
if [[ -n "$source_url" && "$source_url" != https://* ]]; then
    printf '%s\n' 'The raw source URL must use HTTPS.' >&2
    exit 2
fi
if [[ -z "$source_url" && ! -f "${BASH_SOURCE[0]:-}" ]]; then
    printf '%s\n' 'Installation from a pipe requires --source HTTPS_RAW_BASE.' >&2
    exit 2
fi

aliases="$HOME/.bash_aliases"
if [[ -L "$aliases" || ( -e "$aliases" && ! -f "$aliases" ) ]]; then
    printf '%s\n' 'Expected a regular ~/.bash_aliases file.' >&2
    exit 1
fi

alias_tmp=$(mktemp "$HOME/.bash_aliases.XXXXXX")
stage=''
trap 'rm -f -- "$alias_tmp"; if [[ -n "$stage" ]]; then rm -rf -- "$stage"; fi' EXIT
if [[ -f "$aliases" ]]; then
    chmod --reference="$aliases" "$alias_tmp"
    awk '!/^alias .* # kubuntu-unified-update$/' "$aliases" > "$alias_tmp"
fi

for startup_file in "$alias_tmp" "$HOME/.bashrc"; do
    if [[ -f "$startup_file" ]] && awk -v name="$alias_name" '
        $1 == "alias" && $2 ~ ("^" name "=") { found = 1 }
        END { exit !found }
    ' "$startup_file"; then
        printf 'Alias %s already exists. Choose another name with --alias.\n' "$alias_name" >&2
        exit 1
    fi
done

if [[ -z "$source_url" ]]; then
    source_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
fi
app_dir="$HOME/.local/share/kubuntu-unified-update"
mkdir -p -- "$app_dir"
stage=$(mktemp -d "$app_dir/.install.XXXXXX")

for script in run.sh update-sera uninstall.sh; do
    if [[ -n "$source_url" ]]; then
        curl -qfsSL --proto '=https' --proto-redir '=https' --connect-timeout 10 --max-time 60 \
            -o "$stage/$script" "${source_url%/}/$script"
    else
        cp -- "$source_dir/$script" "$stage/$script"
    fi
    if ! head -n 1 "$stage/$script" | grep -Fxq '#!/usr/bin/env bash' ||
       ! bash -n "$stage/$script"; then
        printf 'Invalid Bash script: %s\n' "$script" >&2
        exit 1
    fi
    chmod u+x "$stage/$script"
done

bash "$stage/update-sera" --install
# Expand HOME when the installed alias runs.
# shellcheck disable=SC2016
printf 'alias %s=\x27bash "$HOME/.local/share/kubuntu-unified-update/run.sh"\x27 # kubuntu-unified-update\n' \
    "$alias_name" >> "$alias_tmp"

for script in run.sh update-sera uninstall.sh; do
    mv -fT -- "$stage/$script" "$app_dir/$script"
done
mv -fT -- "$alias_tmp" "$aliases"

printf 'Alias %s installed. Open a new Bash session or run: source ~/.bash_aliases\n' "$alias_name"
