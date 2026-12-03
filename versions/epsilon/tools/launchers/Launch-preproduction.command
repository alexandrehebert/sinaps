#!/bin/sh
set -eu
project_dir="$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)"
exec "$project_dir/tools/godot.sh" --path "$project_dir" res://presentation/preproduction_review.tscn --resolution 1200x930
