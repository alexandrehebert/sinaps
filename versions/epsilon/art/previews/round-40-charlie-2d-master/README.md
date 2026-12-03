# Charlie art-first 2D turn study

[Native normal/slow replay](turn-final-master-v3.mp4) · [Native workshop](workshop-final-master-v3.png) · [Eight assembled poses](assembled-poses-v3.png) · [Native paint readback](native-checks-final-master-v3.json) · [Launcher](../../../tools/launchers/Launch-charlie-2d.command)

This is the first bounded prototype after Alexandre requested a return to drawn 2D characters following the Octopath gameplay review. Its purpose is to inspect one complete bare-neck East-to-North turn before building a general snake renderer. The original Charlie remains the identity reference. No bandana is drawn. The approved arena, original paintings, earlier directional renderer and 3D experiments are preserved.

## Current result

Eight whole 320 × 176 frames contain the head, bare neck, belly, body bend and tail together. The complete painted front remains one rigid image. A shared straight posterior, taken from the first pose, advances its tapered tail 13 px per key and shortens the rear straight run. The exporter chooses each straight-body cut in the 172–188 px interval by contour/color agreement; this is fixed asset calibration, not a runtime search or a fitted skull socket. It never changes the painted head, neck or bend. Native rendering uses one whole-frame sprite at 1×, with a 2× nearest-filtered inspection view. There are no face crossfades, head warps, separate runtime neck layers or garment nodes.

Alexandre correctly identified an anatomical error in the first sheets: their white belly continued up the side of a North-facing vertical section. V3 corrects the source artwork. The cream band tapers out around the bend as the underside becomes occluded; the upward-facing neck and crown show green back. The remaining cream jaw edge in the penultimate pose belongs to its visible side-facing head, rather than a stripe down the vertical body.

One shared travel value selects the frame at 12 keys per second at normal speed. The player supports pause, previous/next key, scrub, restart, optional repeat and ¼×/½×/1×/2× speed. Repeat restarts this study; its route endpoints are not a seamless locomotion loop. Space toggles pause, arrows step, Home restarts. The six-second native movie shows an initial hold, the normal turn, a final hold, the same turn at quarter speed and a final hold. It captures both 1× and 2× panels and controls at 1040 × 720; the independent paint viewport remains 320 × 176.

## Art and registration limits

This is a reviewable local animation, not a complete production rig or artistic approval. The generated drawings retain Charlie's visual family but are not exact copies of the original head pixels. Crown pattern, eye placement and scale groups change between keys. In particular, the last visible amber eye disappears between the final two poses; assess that in the normal and slow replay before authoring an additional occlusion key. The posterior cut has no obvious high-contrast seam in the inspected contact sheet, but still needs motion review for pattern continuity.

The [layout guide](../../sources/charlie-2d-master-v1/layout-guide-v2.png) describes intended anchors and a 48 px quarter-circle. Generated drawings do not precisely follow that guide. The exporter registers whole fronts using visually estimated source landmarks, approximately ±3 native px, aligns their straight-body axes and attaches one shared posterior. Those operations improve tail progression without deforming the front; they do **not** prove an exact 170 px physical centerline, a collision-perfect corner or continuously advected scales. Travel in this player is an animation parameter. Do not use its nominal guide landmarks as measured simulation occupancy.

Before expanding production, approve the assembled appearance, measure the real centerlines and common ports, and author the missing occlusion/scale-flow corrections. Then extract a bounded local-shape library and cover opposite corners, cardinal directions, consecutive and S bends, short/long snakes, stopping and one accepted growth event. Live steering/collisions, feeding, arena shadows, bandana customization, packaged Web and real phones remain later work. No performance or all-situations claim is made.

## Preserved iterations and prompts

All three original PNGs and exact prompts are in [the source folder](../../sources/charlie-2d-master-v1/). They were produced with the built-in ImageGen tool, not an API/CLI fallback.

| Iteration | Inputs and outcome |
| --- | --- |
| `master-sheet-v1` | Approved East painting as identity, 16-pose layout guide, previous bare-neck paint study as anatomy reference. Recognizable character and connected belly, but North travel shortened the snake and changed crown pattern. Retained as a failed movement study. The 1254 × 1254 output also crosses nominal row boundaries; the first grid-crop trial includes a neighboring crown. Complete-component extraction fixes that packing issue but not animation geometry. [First replay](turn-master-v1.mp4) |
| `master-sheet-v2` | Approved East identity, shorter eight-key turn guide and v1 as style reference. Better local front/neck/bend drawings, but wrong vertical belly visibility, approximate pose geometry and extensive low-alpha background noise. Raw 2172 × 724 source and matte comparison are retained. It is not the current runtime source. |
| `master-sheet-v3` | Edit of v2, correcting dorsal/ventral visibility and requesting clean transparency while preserving complete poses. The vertical belly stripe is removed. Low-alpha background noise remains in the raw generated file; the export selects the eight connected alpha≥220 character components. A single common nearest scale, 320/543, preserves the relative artwork scale. Whole-front translations and the posterior assembly are recorded in [registration checks](registration-checks-v3.json). |

The v1 source, partial failed grid crops, initial/export logs, two native readback versions, raw v2/v3 matte comparisons and intermediate manifests remain separately named. `manifest-v1.json` retains the first 16-frame definition; `manifest-v3.json` records the new eight-frame definition; `manifest.json` selects v3. No older snapshot or recorded media bytes were overwritten. The unmodified approved reference includes its historical bandana; this is only the reference panel, not a garment on the new character.

## Actual verification

- All 18 existing Epsilon suites pass on Godot 4.6.3, preserving existing scenes and contracts. [Logs](engine-checks-v3/)
- The new [component check](component-v3.txt) passes 64 assertions over eight frames: exact exported texture bytes, whole-canvas/no-warp drawing, frame boundaries, same-distance speed parity, pause, clamp, repeat, frame stepping and restart.
- The [final native readback](native-checks-final-master-v3.json) compares 51,889 source pixels with alpha≥0.95 against expected composition over the plum matte. All pass within 2/255, with maximum RGB difference 0.001953125. The separate 73 fully opaque samples are exact. Paused native pixels are identical. These checks prove preservation of exported paint, not identity, anatomy or artistic quality.
- The [H.264 readback](turn-final-master-v3.json) verifies 144 PNGs → six seconds at 24 fps and 1040 × 720, including decoded proof. H.264 is lossy; PNGs remain authoritative.
- [Frame archives](frame-archives-v3.json) preserve all 240 PNGs across the first and final recordings with ZIP CRC and every source SHA256 verified. [Source hashes](delivery-source-sha256-v3.json) identify the 54 maintained source/art/export states at final capture.
- Native macOS Godot 4.6.3 Compatibility/M1 Pro workshop startup is clean and its live process was checked. No interactive button-click, packaged Web or real-phone acceptance is claimed.
- Independent visual review examined the original, v1/v2 sheets, v3 assembled silhouettes and final North poses. It identified the v1 travel/length failure, v2 radius/eye issues and confirmed the v3 dorsal-visibility correction. It does not substitute for Alexandre's approval.

## Reproduce

Run from repository root. Generation outputs are retained; export scripts refuse replacement of named outputs. Use new revision names for new artwork/captures instead of overwriting these files. Native graphics and macOS encoding use the permitted outside-sandbox launch path.

```sh
swift -module-cache-path /tmp/sinaps-2d-swift-cache versions/epsilon/tools/charlie_2d_guide.swift
swift -module-cache-path /tmp/sinaps-2d-swift-cache versions/epsilon/tools/charlie_2d_guide.swift --v2
swift -module-cache-path /tmp/sinaps-2d-swift-cache versions/epsilon/tools/charlie_2d_pack.swift
swift -module-cache-path /tmp/sinaps-2d-swift-cache versions/epsilon/tools/charlie_2d_register.swift
versions/epsilon/tools/godot.sh --headless --path versions/epsilon --editor --import --quit
versions/epsilon/tools/godot.sh --headless --path versions/epsilon --script res://tests/test_charlie2d.gd
versions/epsilon/tools/godot.sh --path versions/epsilon --script res://tests/capture_charlie2d.gd --audio-driver Dummy -- --record --revision=final-master-v3
swift -module-cache-path /tmp/sinaps-2d-swift-cache versions/epsilon/tools/encode_coordination_video.swift /tmp/sinaps-charlie2d-final-master-v3 versions/epsilon/art/previews/round-40-charlie-2d-master/turn-final-master-v3.mp4 24
python3 versions/epsilon/tools/charlie_2d_archive.py
SINAPS_CHECK_REPORT_DIR=versions/epsilon/art/previews/round-40-charlie-2d-master/engine-checks-v3 versions/epsilon/tools/check_godot.sh
versions/epsilon/tools/launchers/Launch-charlie-2d.command
```

These are the actual production commands; exact existing destinations intentionally cannot be regenerated in place. No commit, push or deployment was requested or performed.
