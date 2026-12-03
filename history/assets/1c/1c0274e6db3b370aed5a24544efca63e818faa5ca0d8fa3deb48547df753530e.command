#!/bin/sh
set -eu
lab_dir=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
exec "$lab_dir/tools/godot.sh" --path "$lab_dir" presentation/sprite_lab.tscn
