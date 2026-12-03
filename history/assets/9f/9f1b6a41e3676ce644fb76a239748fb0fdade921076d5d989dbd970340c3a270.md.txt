# Canopy v2: remove the ghost leaf

The central green clump was already painted into the forest rim. The foreground packer copied it lower down and keyed its opacity from pigment warmth, producing a translucent duplicate. V2 omits that cutting and its generated shadow. The original rim and both side overhangs retain their pixels. No new artwork or image-generation prompt was used.

![Before and after, uniformly enlarged from native captures](comparison-v2.png)

The arena and motion study share the corrected export. Twilight Forest v10 remains the approved fixed reference; this small correction awaits visual review. No Web or phone check was performed.

The clean, guide and shadows-disabled captures in [before](before/) and [after](after/) use the approved v10 pose, 744 × 764 px frame and 48 px tiles. Their filenames identify the pose; the enclosing canopy-v2 directory identifies this new correction. [Pixel report](pixel-checks-v2.json): the changed native pixels stay within x=294–355, y=56–119, including the removed shadow. Every pixel elsewhere is identical. The exported central cutting is fully transparent, and the other two clusters are identical to v1.

All twelve Godot 4.6.3 suites pass. [Native motion captures](motion/) pass 12 rendered states, body coverage, held scales, 285 flowing neck pixels, 3,121 protected head/cloth pixels and the fixed food bulge. [Engine reports](../../../exports/engine-validation/canopy-v2/). The initial restricted headless check encountered the documented macOS certificate error; the outside-sandbox rerun passed.

Rebuild the export and pixel comparison from `versions/epsilon/`:

```sh
swift -module-cache-path /tmp/sinaps-swift-cache art/source/round-17-arena/canopy/pack-v2.swift
swift -module-cache-path /tmp/sinaps-swift-cache art/source/round-17-arena/canopy/review-v2.swift
```

Recheck from the repository root, choosing fresh output directories to preserve recorded evidence. Native launches from Codex on macOS need the outside-sandbox repository launcher:

```sh
SINAPS_CHECK_REPORT_DIR=versions/epsilon/art/exports/engine-validation/new-canopy-check versions/epsilon/tools/check_godot.sh
SINAPS_CAPTURE_DIR=res://art/previews/round-17-arena/new-canopy-check/arena versions/epsilon/tools/godot.sh --path versions/epsilon --script res://tests/capture_arena_review.gd --audio-driver Dummy -- --v4 --reference-pose
SINAPS_CAPTURE_DIR=res://art/previews/round-17-arena/new-canopy-check/motion versions/epsilon/tools/godot.sh --path versions/epsilon --script res://tests/capture_arena_motion.gd --audio-driver Dummy
```
