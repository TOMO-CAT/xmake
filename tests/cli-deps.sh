#!/usr/bin/env bash
set -eu

binary=${1:-$(command -v xmake)}
dynamic=$(readelf -d "$binary")
if grep -E 'NEEDED.*\[lib(readline|ncursesw?|curses|tinfo)\.so' <<< "$dynamic"; then
    echo 'Unexpected terminal library dependency' >&2
    exit 1
fi

for action in config global; do
    help=$("$binary" "$action" --help)
    if grep -F -- '--menu' <<< "$help"; then
        echo "Unexpected menu option in $action" >&2
        exit 1
    fi
done
