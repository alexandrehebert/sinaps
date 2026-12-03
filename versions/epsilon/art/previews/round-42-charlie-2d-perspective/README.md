# Charlie fixed-camera 2D direction prototype

[Normal turns and slow perspective sweep](turns-final-v6.mp4) · [All-case overview](case-overview-final-v6.mp4) · [Native workshop](workshop-final-v6.png) · [32 sampled headings](directions-final-v6.png) · [Open prototype](../../../tools/launchers/Launch-charlie-2d.command)

Alexandre clarified that the head must turn on the board, rather than keep looking right while tilting upward. The pale jaw and belly must progressively become occluded as the snake turns away. This prototype implements that correction and expands the previous single movement into configurable direction, route and length reviews. The original artwork, approved arena, previous assembled turn and expression studies remain unchanged. No bandana is drawn.

## Result and controls

The native 744 × 640 board uses 48 px cells. A 2× head/neck panel follows the selected pose. Choose a route and length, or switch to **All headings** for a complete rotation. Controls provide play/pause, restart, previous/next frame, timeline/angle scrub, quarter/half/normal/double speed, repeat, plain silhouette and path guides. Space pauses, arrows step and Home restarts. The launcher now opens this workshop; [the retained master-v1 launcher](../../../tools/launchers/Launch-charlie-2d-master-v1.command) opens the earlier eight-frame study.

There are 24 authored whole head-and-short-bare-neck views at 15° intervals. East/West show a side eye and pale lower jaw. North shows green crown/back, with no profile eye or cream jaw/neck stripe. The intermediate away-facing views progressively hide the eye and jaw beneath the crown. South shows the frontal face. This is changed drawn perspective; runtime never manufactures it by fading white head pixels, rotating a profile, warping facial features or crossfading neighboring faces.

The body and single tapered tail follow one continuous shared rail. Their exposed belly narrows continuously with `abs(tangent.x)^1.6`, disappearing on vertical runs. The front's measured posterior port attaches to the same rail endpoint and tangent. The front image remains unrotated at scale 1; the nearest authored view supplies its anatomy. A small width transition over the last 8 px joins the nominal 30 px body to the measured source port. No fitted skull/neck curve or separate jaw layer is involved.

```mermaid
flowchart LR
    P[Shared ordered path and clock] --> B[Continuous painted body and one tail]
    P --> F[Same endpoint and tangent]
    F --> V[Nearest whole head and bare-neck drawing]
    B --> R[Native 2D review]
    V --> R
```

## Case coverage

| Fixture | Review case |
| --- | --- |
| Clockwise / counterclockwise | All eight ordered cardinal corner types |
| Double left | East → North → West |
| Double right | East → South → West |
| Tight S | Alternating turns separated by one cell |
| Compact U | Two turns on adjacent rows |
| Serpentine | Repeated opposite turns and multiple occupied bends |
| East / West | Long straight body and boundary approaches |
| South / North | Frontal and back approaches; static mode supplies pure vertical straight poses |
| Growth | Two queued scripted accepted growth events and a held tail |

Every fixture is exercised at lengths **1, 2, 3, 6 and 10 cells**: 60 combinations. Native matrix captures sample three times per combination, totaling 180 states. [One-cell matrix](matrix-1-cells-final-v6.png) · [Two-cell](matrix-2-cells-final-v6.png) · [Three-cell](matrix-3-cells-final-v6.png) · [Six-cell](matrix-6-cells-final-v6.png) · [Ten-cell](matrix-10-cells-final-v6.png). The corresponding `joins-*` sheets isolate the front/turn junctions.

The 20-second main movie uses normal simulation time for double-left, double-right and tight-S segments, followed by a four-second slow East-to-North view comparison. The 28-second overview includes all 12 fixtures and full heading sweeps in both senses. Its route clocks are compressed; the exact factors are recorded in [the native report](native-checks-final-v6.json). These are presentation fixtures. They do not establish collision-valid steering, wall/self-clearance or every possible snake configuration.

## Artwork, ports and preserved iterations

[Source artwork and exact prompts](../../sources/charlie-2d-perspective-v2/) retain three original generated sheets. Built-in ImageGen is used throughout; no API/CLI fallback is used.

1. `turnaround-v1` uses a guide made from the old correctly oriented v7 yaw drawings, the approved East profile and only the horizontal C expression reference. Bad upward-pitch drawings are not used as turnaround references. The result establishes genuine fixed-camera yaw, but its rear neck is dark and interrupts the pale body/jaw connection.
2. `turnaround-v2` corrects the pale underside continuity on visible side-facing necks while retaining North occlusion.
3. `turnaround-v3` matches the short posterior neck to an exact crop of the approved body scale/cream palette and removes the collar-like dark cap. This is the final art source. A small pattern/cream transition at the posterior cut still needs artistic refinement.

The original PNGs contain low-alpha background glow. The packer selects the 24 complete alpha≥220 foreground components and uses one shared nearest scale. Initial 0.7-scale assets are retained; final art uses 0.6. The final artwork is in `front-v4-*.png`, each on a 256 × 256 canvas with posterior port at (128,128). There is no independent face/neck scale fitting. Measured widths and a cropped rear cap provide a single explicit attachment port, with a 3 px body overlap.

Manifest v6 reuses the exact v4 PNGs. It calibrates the declared port width against the actual opaque terminal corridor over ±7.5° of view quantization, using 55 samples at an absolute 1 px inset and a ±0.01 px boundary guard. This resolves source-edge coverage without repainting heads or weakening the independent test. [Final asset checks](asset-checks-v6.json)

Earlier pack/manifests remain separately named. V3's attempt to require full coverage at every interior overlap line overnarrows a source port and aborts; its partial output/log is retained. V4/V5 producer checks use a proportional 10% inset, which misses edge samples required by the independent 1 px inset contract. V5's floating-point guard alone is insufficient. V6 corrects that producer contract. The earlier independent failures remain in their own reports; they are not passing evidence.

## Verification and limits

- All **18 existing Epsilon suites** pass. [Logs](engine-checks-final-v6/)
- The independent [final test](independent-checks-v6.json) passes 10,249,253 assertions, 5,820 route/length poses and 1,705,870 actual rendered triangle examinations. There are zero reversed/degenerate triangles and exactly zero measured port/rail and section-center/rail error. All 24 authored views and eight ordered turns are exercised.
- All **720 half-degree headings** pass all 55 actual terminal source-alpha samples; the 24 exact authored headings also pass. Pause/reset and held-growth body UV checks pass. This validates the specific attachment/geometry contract, not artistic approval.
- The [native body proof](independent-native-body-v6.json) compares actual expected source coordinates: **417/417 RGB samples match exactly**, including 228 beyond the first 249 px texture repeat. An earlier native probe exposed clamping after the first repeat. Explicit `fract(UV.x)` in all body texture lookups fixes it on macOS Compatibility rendering. Old flat-stripe failure images/reports and shaders are preserved.
- Bilateral dorsal sampling initially created a mirrored fern/chevron pattern. Continuous unmirrored green-row sampling fixes that separate visual issue. Body/front source patterns remain different and do not establish continuous skin-phase advection through the attachment.
- [Final native capture](native-checks-final-v6.json) passes 32 headings, 180 route/length states, identical paused pixels, held growth and source hash stability. During growth the tail stays at 96 px while growth advances 7.2 → 28.8 px. Independent validation also records before/after hashes for all 33 selected runtime/art states.
- Both H.264 movies pass duration, dimensions, frame rate and decoded proof: 744 × 640 at 24 fps, 480 frames/20 seconds and 672 frames/28 seconds. H.264 is lossy. [PNG archive verification](frame-archives-final-v6.json) preserves all 1,152 original native frames with CRC and every source SHA256 verified.
- [Preservation check](preserved-sources-final-v6.json) confirms 113 earlier source/art/master states match the factory start. Native macOS Godot 4.6.3 Compatibility/M1 Pro workshop startup and live process are checked. Native capture rejects headless rendering; an early invalid headless blank capture is explicitly retained as rejected evidence.

The goal is an expanded **presentation prototype**, not a finished solo game. Its rail endpoint is a posterior presentation port; the painted head extends ahead of it. It is not a production collision-head center. Wall/self-overlap, real steering/collision events, feeding, arena lighting, Web/phone performance and artistic approval remain separate work. The front's skin is attached to the whole drawing while the body UV is tail-relative; growth does not establish continuous material phase across that cut. The body texture is still bolder than the head/neck, a thin cream/pattern step remains at the posterior joint, and the 24 drawn poses have some volume/pattern differences. These remain visible review items rather than being called fixed by numerical checks.

## Commands

Run from repository root, using the permitted outside-sandbox path for native macOS graphics and video encoding. Named outputs refuse overwriting; choose new revisions for further captures.

```sh
swift -module-cache-path /tmp/sinaps-2d-swift-cache versions/epsilon/tools/charlie_2d_perspective_reference.swift
swift -module-cache-path /tmp/sinaps-2d-swift-cache versions/epsilon/tools/charlie_2d_perspective_body_reference.swift
swift -module-cache-path /tmp/sinaps-2d-swift-cache versions/epsilon/tools/charlie_2d_perspective_pack.swift --v4
swift -module-cache-path /tmp/sinaps-2d-swift-cache versions/epsilon/tools/charlie_2d_perspective_pack.swift --v6
versions/epsilon/tools/godot.sh --headless --path versions/epsilon --script res://tests/test_charlie2d_perspective.gd -- --revision=v6
versions/epsilon/tools/godot.sh --path versions/epsilon --script res://tests/capture_charlie2d_perspective.gd --audio-driver Dummy -- --record --record-overview --revision=final-v6
SINAPS_CHECK_REPORT_DIR=versions/epsilon/art/previews/round-42-charlie-2d-perspective/engine-checks-final-v6 versions/epsilon/tools/check_godot.sh
swift -module-cache-path /tmp/sinaps-2d-swift-cache versions/epsilon/tools/encode_coordination_video.swift /tmp/sinaps-charlie2d-perspective-final-v6 versions/epsilon/art/previews/round-42-charlie-2d-perspective/turns-final-v6.mp4 24
swift -module-cache-path /tmp/sinaps-2d-swift-cache versions/epsilon/tools/encode_coordination_video.swift /tmp/sinaps-charlie2d-perspective-final-v6-overview versions/epsilon/art/previews/round-42-charlie-2d-perspective/case-overview-final-v6.mp4 24
python3 versions/epsilon/tools/charlie_2d_perspective_archive.py
versions/epsilon/tools/launchers/Launch-charlie-2d.command
python3 history/tools/history.py build
python3 tools/factory.py verify --session charlie-2d-perspective-v2
```

`retained-investigation/` contains useful intermediate logs and source helpers; `independent-*` preserves the independent diagnostics and actual failures alongside final passing results. No commit, push or deployment was requested or performed.
