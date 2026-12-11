#!/bin/sh
set -eu

tool_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
game_pid=

stop() {
    if [ -n "$game_pid" ]; then
        kill "$game_pid" 2>/dev/null || :
        wait "$game_pid" 2>/dev/null || :
    fi
    exit 0
}

trap stop HUP INT TERM
printf '%s\n' 'First Bites reopens when Godot exits. Press Ctrl+C here to stop.'

while :; do
    "$tool_dir/Launch-foxtrot.command" --debug --maximized res://game/sluice/play/sluice_first_bites.tscn -- --full-map &
    game_pid=$!
    wait "$game_pid" || :
    game_pid=

    printf '%s\n' 'Godot exited. Reopening First Bites in 2 seconds.'
    sleep 2
done
