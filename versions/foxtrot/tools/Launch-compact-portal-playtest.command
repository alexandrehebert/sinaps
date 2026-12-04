#!/bin/sh
set -eu
tool_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
exec "$tool_dir/Launch-foxtrot.command" "$@" res://debug/sluice/sluice_compact_portal_playtest.tscn
