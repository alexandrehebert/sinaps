#!/bin/sh
set -eu
tool_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
exec "$tool_dir/Launch-foxtrot.command" "$@" res://game/sluice/play/sluice_level_one.tscn
