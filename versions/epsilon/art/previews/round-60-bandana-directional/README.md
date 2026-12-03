# Opposed directional bandana — v4

The triangle now occupies one ventrolateral flank, usually covering the cream neck in profile. There is exactly one tied knot assembly on the opposite side. The current map uses the integrated result; **Bandana · B** still toggles it. Original head, body, slither, path and source-art bytes remain unchanged.

[Watch the six-second close-up turn comparison](opposed-bandana-turns-v1.mp4): **dressed on the left, bare on the right**, both from the same native 192×128 crop enlarged by nearest 3×. The first three seconds show one turn sense; the next three its reverse. Simulation runs at 0.7×, with 24fps playback. The underlying camera remains the approved 48px grid. All native and comparison PNG frames are archived separately; H264 is a lossy viewing copy.

![Current East fit at nearest 4×](east-detail-nearest4x-v1.png)

[All 32 dressed/bare poses](native32-dressed-above-bare-v1.png) · [Isolated triangle and single knot](native32-triangle-above-single-knot-v1.png) · [Opposite-turn strip](opposite-turns-strip-nearest2x-v1.png) · [Map interface](desktop-bandana-v1.png) · [Tight map turn](map-route-2-v1.png).

## Sprites and fit

Every retained head ID has a fitted wrap, triangle and knot image: **[32 registered sets / 96 sprite files](../../exports/charlie-bandana-directional-v4/manifest.json)**. The original coral/gold cloth paint supplies the triangular point and single connected upper tie; no new generated artwork or prompt was used. Cropped templates and source hashes are retained. A narrow native plum hem delineates the wrap; the existing whole-snake outline still covers the exposed garment silhouette.

The exporter rasterizes each registered pose at 3 texture pixels per native pixel. Runtime material vertices remain continuous. Their UVs map into the selected head’s registered sprite, so changing a discrete head/cloth frame changes texture sampling rather than root or mesh position. Triangle/knot planes use the local neck frame even when a curved neck points differently from the head. The wrap follows the actual curved body sections.

The neck center is sampled 30 native px behind the leading skull, near the base of the existing 32px flexible rise. Let t be the local ground tangent, n=(-t.y,t.x), w the actual tapered/modulated half-width and C the displayed neck center. One projected material offset is `d = w * (0.75 * (n.x,0.20*n.y) + (0,0.60))`. The triangle is rooted at `C+d`, the single knot at `C-d`. This keeps the triangle on the cream/lower flank in profile and off-center on vertical necks, with the knot exactly opposed. It is an explicit 2D projection, not a 3D cloth simulation. No branch changes sides, no complete garment is mirrored, no per-heading layer swap is used and neither part has an opacity fade.

The 127.5° retained study receives inspection assets like every other head ID but remains omitted from normal runtime selection. Earlier generated concept sheets and rejected bandanas stay preserved and are not used by this renderer. [Architecture decision](../../../../../docs/decisions/0004-directional-bandana.md).

## Actual motion and raster checks

[Source/geometry checks](geometry-checks-worker-v2.json) pass **993,414 checks / 11,610 poses**, including 563 complete rig updates, 11,052 direct garment updates, three map routes, five lengths, 0/6/12px lift and all 31 actual head-frame boundaries. All 417,960 inspected triangles are finite and nondegenerate with no folds. Center and paired-root error are zero. Maximum actual vertex movement across a tiny head-frame boundary pair is 0.00013648px. All 32 source sets have paint near their registered roots and one substantial connected knot assembly.

[Native GPU checks](native-checks-v1.json) cover the 32 retained views, 31 painted head-frame boundary pairs and 18 curved short/normal/long poses. They isolate actual rendered part alpha, check painted attachment patches on opposite neck sides and require each part to remain visible after final head/body occlusion. Independently toggling a part changes at least **96 triangle / 95 knot native pixels** across the tested cases. The knot remains one substantial connected assembly. East and West triangles cover **62 and 87 cream pixels**, respectively. All **34,589 protected front-face/iris/muzzle comparisons** are unchanged. Paused pixels are exact.

At a head-frame switch, maximum measured actual part-centroid movement is **0.27344 native px**; maximum distance from a declared root to its actual painted attachment is **0.68299px**. These are raster measurements, not only reported root coordinates.

The [recorded-frame postcheck](film-raster-checks-v1.json) inspects all **144 original motion PNGs / 288 painted root neighborhoods**. Both painted roots remain on opposite sides throughout. Maximum root-to-paint distance is 0.67334px; maximum consecutive pixel-grid residual change is 1.01388px. This CPU inspection uses the already recorded pixels. Full isolated-part connectedness and face/occlusion checks are established by the separate native capture. [Independent visual review](independent-review-v1.txt) found no duplicate knot, disappearing cloth, side flip or facial crossing in these fixtures.

## Delivery and limits

All 18 required Godot suites pass. The isolated exported map pack loads all 32 sets and its **96 decoded sprite images match checkout pixels exactly**, with movement, opposite roots and the B preference preserved. [Package checks](pack-checks-v1.json).

Native evidence uses macOS Godot 4.6.3 Compatibility / Apple M1 Pro. The recorded six-second 1152×384 movie passes dimension, duration and independent decoded-proof verification. All 288 native/comparison PNG frames pass SHA256 and ZIP CRC checks: [native archive](native-frames-v1.zip), [comparison archive](comparison-frames-v1.zip), [archive report](frame-archives-v1.json). Seventy-two protected head/source/rig/path/motion/profile states match the task baseline. The live map review also starts successfully with the current renderer.

These checks cover the recorded native views and replay fixtures, including tight turns and one-cell stress bodies. They do not prove every arbitrary gameplay curve, real feeding/collision clearance, Web/WebGL or phone behavior. Final artistic approval remains Alexandre’s. The separate cream jaw/belly alignment defect remains open. No commit, push or deployment was requested or performed.
