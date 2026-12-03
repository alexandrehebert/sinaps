# Wall shadow v11: match the lower wall to the upper wall

The two runtime shadows already used the same plum tint, opacity steps and 86% modulation. The lower wall's receiving ground still contained the original illustration's baked cast in the forest rim. The runtime cast darkened that ground again.

V11 continues clean floor through an 18 px strip immediately below the four-cell bottom-left wall before drawing the shared shadow and unchanged masonry/moss. The top-right wall, shadow settings, original assets and approved v10 captures are retained. This is a runtime floor correction; no artwork was generated or retouched.

![Top reference, bottom before and bottom after, uniformly enlarged from native captures](comparison-v11.png)

The [before](before/) and [after](after/) captures use the approved v10 pose at 744 × 764 px with 48 px tiles. Their names identify the pose; this wall-shadow-v11 directory identifies the new iteration. Clean, guide and shadows-disabled comparisons confirm that all changed pixels remain within the receiving strip (x=36–227, y=670–687). Every other pixel, including the complete top-right wall and its shadow, is identical. [Pixel report](pixel-checks-v11.json)

Equal unobstructed 40 × 10 px shadow samples reduce the top/bottom mean brightness gap from 11.16 to 2.79 on a 0–255 sRGB scale. The two receiving floor tiles retain their natural material variation. The [initial diagnostic](diagnostic-before.png) compares both walls with runtime shadows enabled (top row) and disabled (bottom row), exposing the old painted shade below the lower wall.

All twelve Godot 4.6.3 suites pass. The [native motion capture](motion/) passes 12 rendered states, body coverage, held scales, flowing neck skin and board-fixed bulge checks. [Reports](../../../exports/engine-validation/wall-shadow-v11/). Native macOS rendering is verified; this correction awaits visual review. Web and mobile were not checked.

Run from the repository root, choosing fresh capture/report directories to retain this evidence. Native launches from Codex on macOS require the outside-sandbox repository launcher:

```sh
SINAPS_CHECK_REPORT_DIR=versions/epsilon/art/exports/engine-validation/new-wall-shadow-check versions/epsilon/tools/check_godot.sh
SINAPS_CAPTURE_DIR=res://art/previews/round-17-arena/new-wall-shadow-check versions/epsilon/tools/godot.sh --path versions/epsilon --script res://tests/capture_arena_review.gd --audio-driver Dummy -- --v4 --reference-pose
```

From `versions/epsilon/`, rebuild the comparison and its pixel report from the retained captures:

```sh
swift -module-cache-path /tmp/sinaps-swift-cache art/source/round-17-arena/wall-shadow-v11/review.swift
```
