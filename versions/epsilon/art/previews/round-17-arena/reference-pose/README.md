# Approved Twilight Forest arena

Alexandre approved the v10 still on November 28, 2026. Use it as the visual baseline for future arena and motion work. [Original board and Godot side by side](comparison-v10.png)

| View | Capture |
| --- | --- |
| Latest native frame | [Godot v10](godot-pose-v10.png) |
| Same frame with guides | [Grid and placement](godot-pose-grid-v10.png) |
| Same frame with calculated shadows disabled | [Without shadows](godot-pose-no-shadows-v10.png) |
| Wall shadow opacity | [Reference, before and after](wall-details-v10.png) |
| Actor shadow fringe | [Earlier and final lateral reach](lateral-shadow-details-v9.png) |
| Vertical sides and belly | [Top turns and side profile](belly-details-v4.png) |
| Moss across tile intersections | [Detail](moss-details-v7.png) |

## Review mode

Open the [arena launcher](../../../../Launch-arena.command) and select the original-pose comparison. The scene matches the reference wall footprints, snake route and object positions at equivalent cell size. The current East sprite is sampled along the measured path. Its head and bandana retain their native size. The rising and descending sections are almost straight, show dorsal scales and turn into the visible cream belly on horizontal sections. The belly has a single dark contour. In Godot the body remains thinner than in the original board.

The blueberry uses the cherry placement, the rose hip uses the strawberry placement and the amber slug uses the banana placement. The comparison follows the painted coordinates. Standard arena mode uses geometric food centers aligned to the cell centers. G shows the technical overlays and O toggles the calculated shadows. The shaded perimeter remains part of the painted background.

Eight moss motifs are centered on joints and can overlap adjacent tiles. Foreground foliage covers part of the first row. Shadows project south with 3 × 3 px steps and a common plum hue. Charlie and food have a denser contact and lighter lateral fringe. Wall shadows meet the base of the stones. V10 applies 86% of the previous wall opacity, retaining its shape and reach.

## Reproduce

Run from the repository root with native window access on macOS:

```sh
SINAPS_CAPTURE_DIR=res://art/previews/round-17-arena/new-capture-version versions/epsilon/tools/godot.sh --path versions/epsilon --script res://tests/capture_arena_review.gd --audio-driver Dummy -- --v4 --reference-pose
```

The script uses the v10 pose and writes three 744 × 764 px captures into the chosen fresh directory. The current renderer includes the [canopy v2 ghost-leaf correction](../canopy-v2/README.md); retain the approved captures in this folder as the original reference. The original board is normalized to the same 48 px cell pitch in the comparison. [Comparison assembler](../../round-14-arena/README.md) · [Art sources](../../../source/README.md)

The approval covers this still and its visual settings. Animation, the full directional rig, gameplay, browser export and mobile behavior have separate reviews.
