#!/bin/sh
set -eu
project_dir=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
if [ -n "${GODOT_BIN:-}" ]; then
    engine=$GODOT_BIN
elif [ -x "$project_dir/../epsilon/.tools/Godot.app/Contents/MacOS/Godot" ]; then
    engine="$project_dir/../epsilon/.tools/Godot.app/Contents/MacOS/Godot"
elif command -v godot >/dev/null 2>&1; then
    engine=$(command -v godot)
else
    printf '%s\n' 'Godot 4.6 is required. Set GODOT_BIN or put godot on PATH.' >&2
    exit 1
fi
if [ "$(uname -s)" = Darwin ]; then
    engine=$(command -v "$engine")
    mode=player
    if [ "$#" -eq 0 ]; then
        mode=debug
    fi
    for arg in "$@"; do
        case "$arg" in
            --|++) break ;;
            --editor|-e|--debug|-d|res://debug/*) mode=debug ;;
        esac
    done
    engine=$(python3 "$project_dir/tools/prepare-macos-app.py" "$engine" "$mode")
fi
mkdir -p "$project_dir/.godot/logs"
exec "$engine" --path "$project_dir" --log-file "$project_dir/.godot/logs/foxtrot.log" "$@"
