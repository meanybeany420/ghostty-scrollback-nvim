#!/usr/bin/env bash
# Rejected paths must never be removed. Use only disposable files.
set -eu
cd "$(dirname "$0")/.."
scratch=$(mktemp -d)
export TMPDIR=$scratch
trap 'rm -rf -- "$scratch"' EXIT
export HOME=$TMPDIR XDG_CONFIG_HOME=$TMPDIR XDG_STATE_HOME=$TMPDIR
folder=$TMPDIR/abcdefghijklmnopqrstuv
mkdir -m 700 "$folder"
dump=$folder/screen.txt
printf 'private test\n' > "$dump"
viewer=.local/bin/terminal-scrollback
# Exercise the opener branch without launching a desktop application.
opener() {
    bash -c '
        readlink() { printf "/usr/bin/ghostty\n"; }
        exec() { [[ $1 == /usr/bin/xdg-open ]] && exit 42; exit 99; }
        source .local/bin/terminal-scrollback
    ' xdg-open "$1"
}
status=0
opener "$TMPDIR/ordinary.txt" || status=$?
[[ $status == 42 ]] || exit 1
reject() {
    local status=0
    opener "$dump" || status=$?
    [[ $status == 1 && -f $dump ]] || { printf 'Unsafe capture reached opener or was removed\n' >&2; exit 1; }
    if timeout 3 "$viewer" --agent-view "$dump" </dev/null >/dev/null 2>&1 || [[ ! -f $dump ]]; then
        printf 'Unsafe capture accepted or removed\n' >&2
        exit 1
    fi
}
chmod 644 "$dump"
reject
chmod 600 "$dump"
chmod 777 "$folder"
reject
chmod 700 "$folder"
mv "$dump" "$folder/original"
ln -s original "$dump"
reject
printf 'PASS: refused unsafe capture paths\n'
