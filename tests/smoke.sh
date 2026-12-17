#!/usr/bin/env bash
set -euo pipefail

root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
sandbox=$(mktemp -d)
trap 'rm -rf -- "$sandbox"' EXIT
export HOME="$sandbox/home"
export PATH="$sandbox/bin:/usr/bin:/bin"
export FIXTURES="$sandbox"
export PROJECT="$root"
mkdir -p "$HOME" "$sandbox/bin"

cat > "$sandbox/bin/curl" <<'STUB'
#!/usr/bin/env bash
set -euo pipefail
while [[ "$1" != -o ]]; do shift; done
case "$3" in
    https://gitlab.com/cscs/sera/-/raw/main/sera)
        [[ ! -f "$FIXTURES/offline" ]] || exit 22
        cp -- "$FIXTURES/upstream" "$2" ;;
    https://fixture.example/raw/*) cp -- "$PROJECT/${3##*/}" "$2" ;;
    *) exit 2 ;;
esac
STUB
for command_name in sudo flatpak snap jq kpackagetool6; do
    cat > "$sandbox/bin/$command_name" <<'STUB'
#!/usr/bin/env bash
exit 0
STUB
done
chmod +x "$sandbox/bin/"*

write_upstream() {
    printf '#!/usr/bin/env bash\nversion="%s"\nprintf "%%s\\n" "$*" >> "%s"\n' \
        "$1" "$sandbox/sera-args" > "$sandbox/upstream"
}
write_upstream 1.0
printf '%s\n' "alias ll='ls -l'" "alias màj='echo personal'" > "$HOME/.bash_aliases"

if bash "$root/install.sh"; then
    printf '%s\n' 'Existing alias was overwritten.' >&2
    exit 1
fi
[[ ! -e "$HOME/.local/bin/sera" ]]

bash "$root/install.sh" --alias maj-kde
bash -s -- --alias maj-kde --source https://fixture.example/raw < "$root/install.sh"
[[ $(grep -c '# kubuntu-unified-update$' "$HOME/.bash_aliases") == 1 ]]
cmp "$sandbox/upstream" "$HOME/.local/bin/sera"
test -x "$HOME/.local/bin/sera"

project_dir="$HOME/.local/share/kubuntu-unified-update"
bash "$project_dir/update-sera" | grep -q 'déjà à jour'
bash -O expand_aliases -c 'source "$HOME/.bash_aliases"
maj-kde'
[[ $(cat "$sandbox/sera-args") == -u ]]

write_upstream 1.1
printf 'n\n' | bash "$project_dir/update-sera"
grep -q 'version="1.0"' "$HOME/.local/bin/sera"
printf 'o\n' | bash "$project_dir/update-sera"
cmp "$sandbox/upstream" "$HOME/.local/bin/sera"
grep -q 'version="1.0"' "$HOME/.local/bin/sera.bak"

printf '<html>GitLab</html>\n' > "$sandbox/upstream"
if bash "$project_dir/update-sera"; then
    printf '%s\n' 'Invalid payload accepted.' >&2
    exit 1
fi
grep -q 'version="1.1"' "$HOME/.local/bin/sera"

touch "$sandbox/offline"
if bash "$project_dir/run.sh"; then
    printf '%s\n' 'Failed download returned success.' >&2
    exit 1
fi
[[ $(wc -l < "$sandbox/sera-args") == 2 ]]

bash "$project_dir/uninstall.sh"
bash "$root/uninstall.sh"
printf '%s\n' "alias ll='ls -l'" "alias màj='echo personal'" | cmp - "$HOME/.bash_aliases"
[[ -x "$HOME/.local/bin/sera" && ! -d "$project_dir" ]]

export HOME="$sandbox/fresh home"
mkdir -p "$HOME/.local/bin"
printf '#!/usr/bin/env bash\nexit 0\n' > "$HOME/.local/bin/sera"
chmod +x "$HOME/.local/bin/sera"
bash "$root/install.sh"
grep -q '^alias màj=' "$HOME/.bash_aliases"
bash "$root/install.sh"
[[ $(grep -c '^alias màj=' "$HOME/.bash_aliases") == 1 ]]

printf '%s\n' 'Smoke tests passed.'
