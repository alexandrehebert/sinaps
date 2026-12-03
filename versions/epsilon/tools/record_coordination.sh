#!/bin/sh
# Native capture + media encoding. Does not modify project.godot or existing art.
set -eu
project_dir="$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)"
revision="${1:-v3}"
case "$revision" in v*) ;; *) echo "Expected a revision such as v3 or v4." >&2; exit 2;; esac
case "${revision#v}" in ''|*[!0-9]*) echo "Expected a numeric revision." >&2; exit 2;; esac
output="$project_dir/art/previews/round-12-coordination/engine/coordination-$revision.mp4"
if [ -e "$output" ]; then
  echo "This revision already exists. Choose the next number." >&2
  exit 2
fi
recording_dir="$project_dir/.tools/coordination-recording"
frames_dir=$(mktemp -d "${TMPDIR:-/private/tmp}/sinaps-coordination-frames.XXXXXX")
python3 - "$project_dir" "$recording_dir" <<'PY'
from pathlib import Path
import sys
root, target = map(Path, sys.argv[1:])
target.mkdir(parents=True, exist_ok=True)
for name in ('presentation', 'data', 'art', 'tests', '.godot'):
    link = target / name
    if link.is_symlink():
        assert link.resolve() == (root / name).resolve(), link
    elif link.exists():
        raise RuntimeError(f'Unexpected capture path: {link}')
    else:
        link.symlink_to(root / name, target_is_directory=True)
(target / 'project.godot').write_text('''config_version=5
[application]
config/name="SINAPS Coordination Recording"
config/features=PackedStringArray("4.6", "GL Compatibility")
[display]
window/size/viewport_width=720
window/size/viewport_height=1080
window/size/window_width_override=720
window/size/window_height_override=1080
window/stretch/mode="canvas_items"
[rendering]
renderer/rendering_method="gl_compatibility"
renderer/rendering_method.mobile="gl_compatibility"
textures/canvas_textures/default_texture_filter=0
''')
PY
"$project_dir/tools/godot.sh" --path "$recording_dir" --script res://tests/record_coordination.gd --write-movie "$frames_dir/frame.png" --fixed-fps 30 --quit-after 360 --audio-driver Dummy
SWIFT_MODULECACHE_PATH="$project_dir/.swift-cache" swift -module-cache-path "$project_dir/.swift-cache" "$project_dir/tools/encode_coordination_video.swift" "$frames_dir" "$output" 30
echo "Native frames saved in: $frames_dir"
