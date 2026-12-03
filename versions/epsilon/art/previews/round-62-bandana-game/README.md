# Folded bandana in the map — v6

The live Charlie map now uses the coral fold and compact opposite tie extracted from [assembled study v5](../round-61-bandana-study/README.md). **B** toggles the bandana; **V** opens the live detail panel. The new triangle begins inside the wrap and has real overlapping paint instead of a disconnected badge.

![Current native map with live-detail composition](current-map-detail-v3.png)

<video controls preload="metadata" src="bandana-in-game-turns-v2.mp4" poster="bandana-in-game-turns-v2.proof.png"></video>

[Open the six-second in-game turn clip](bandana-in-game-turns-v2.mp4): dressed left, bare right, each from the same 192×128 native crop enlarged nearest 3×. First 3 seconds show one turn sense; the next 3 its reverse, at 0.7 simulation speed and 24fps. The approved camera remains 48px per cell. MP4 is a lossy viewing copy; source PNGs remain authoritative.

## Paint and fitting

[The exporter](../../../tools/pack_bandana_assembled.gd) extracts the triangle and small tie from the retained v5 image, removes outside skin/background while retaining enclosed creases, and samples its curved coral/rust fold for the wrap. It uses nearest resampling. No new generation prompt or replacement snake anatomy is introduced. [Source provenance](../../source/round-62-bandana-game/source-art-v1.json) · [Three exported textures](../../exports/charlie-bandana-assembled-v6/manifest.json).

These are three new continuously projected materials, **not 32 new authored directional paintings**. They follow the actual flexible-neck center, tangent and width 30px behind the skull. The wrap samples curved body sections with a curved hem. The triangle's wide base starts inside the wrap; its compact tip extends about 2 native px below the profile belly. One small tied assembly stays opposite, with a short painted continuation into the collar. Head-frame selection does not swap, mirror or fade the cloth texture.

## Actual checks

- [Final source/geometry sweep](worker-geometry-v3.json): 11,610 poses, 1,555,740 actual triangles, zero folded/degenerate triangles, 31 head-frame boundaries, pause/seek/toggle and short-body/lift cases. Maximum boundary mesh step 0.00013648px.
- [Native raster checks](worker-native-v2.json): 32 retained head positions, 31 boundary pairs, 18 curved poses and 112 junction inspections. The isolated wrap+triangle is 100% one connected substantial component with the outer outline disabled. At least 8 opaque native pixels overlap near each tested junction. Minimum final visible triangle/knot contributions are 63/28 pixels. Exactly one substantial knot assembly remains visible and opposite. All 34,589 protected face/eye/muzzle comparisons are unchanged; pause is exact.
- [Every recorded frame](worker-film-raster-v2.json): 144 original PNGs and 288 actual painted landmarks remain present and opposite. Maximum landmark distance 1.42687px and consecutive raster residual change 1.34638px. Head-frame boundary centroid step is 0px.
- All 18 required Godot suites pass. [Final package check](pack-checks-v2.json) loads the game in an isolated native project and verifies all 3 decoded cloth textures match checkout pixels, movement and the map toggle. This is packaging evidence, not a browser/WebGL test.
- Both native capture revisions are retained: [final 288-frame archive checks](frame-archives-v2.json), [earlier 288-frame archive checks](frame-archives-v1.json). The six-second H264 passes dimensions, duration, 24fps and independent decoded-proof checks. [Movie report](bandana-in-game-turns-v2.json).

[Independent visual review](worker-independent-review-v1.txt) sees a connected North fold, compact opposite tie and no duplicate knot, disappearing part or face crossing in the inspected poses/frames. At map scale, the garment still reads predominantly as a coral collar; the triangular fold/gold mark is clearer in closeup. Artistic acceptance remains open.

## Iterations and shared-checkout limits

The first silhouette trial left the point inside the collar; the second extends it slightly beyond the belly. Initial strict geometry also caught the opposite winding of the separate tie continuation; its indices were corrected. Native v1 passed the actual cloth junction but found the asymmetric triangle paint up to 2.8px off its declared diagonal landmark. A 2 native px source-pivot correction fixed that without loosening acceptance thresholds. Failed reports, captures and source-frame archives remain retained.

Other tasks changed the rig, map shadow and combined outline during this session. During native v2, the body skin shader also changed on disk; the bandana scripts, worker tests and geometry stayed stable. The movie uses resources loaded at process startup. [Fingerprints and exact limits](worker-source-fingerprints-v1.json). A subsequent [current map/detail capture](current-map-checks-v3.json) records stable final on-disk rig/skin/shadow/outline/bandana hashes. Its North forced-pose image is a cloth inspection fixture, not validation of that override's map-shadow footprint. Concurrent work was preserved.

The bandana is integrated and the native map is opened. Artistic approval, arbitrary gameplay steering/feeding, other platform rendering and real-phone validation remain open. The separate jaw/belly surface alignment defect is unchanged by this task. No commit, push or deployment was performed.
