#!/bin/sh
set -eu
review_dir=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
exec "$review_dir/tools/godot.sh" --path "$review_dir" --resolution 1360x920 presentation/charlie2d/perspective_workshop.tscn
