#!/bin/sh
set -eu
reference_dir=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
exec "$reference_dir/tools/godot.sh" --path "$reference_dir" --resolution 720x1080 presentation/reference_scene.tscn
