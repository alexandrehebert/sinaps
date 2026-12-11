#!/bin/sh
set -eu
tool_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
exec "$tool_dir/Launch-foxtrot.command" --debug --maximized res://game/sluice/play/sluice_key_level.tscn -- --full-map
