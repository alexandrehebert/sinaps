#!/bin/sh
set -eu
coordination_dir=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
exec "$coordination_dir/tools/godot.sh" --path "$coordination_dir" --resolution 720x1080 presentation/coordination_scene.tscn
