# Continuous belly-to-jaw runtime v18

[Bare before/after](before-after-bare-v18.png) · [Dressed before/after](before-after-dressed-v18.png) · [Three corrected poses](right-turn-v18.png) · [Turn replay](belly-jaw-turns-v18.mp4) · [Paint target v17](../round-36-belly-jaw-study/README.md)

The before/after sheets show v15 above and the corrected native renderer below, at identical positions and camera scale, enlarged 3× with nearest sampling. The three-pose sheet shows bare above dressed. These are game renders, not generated replacement artwork.

## Applied correction

The right/up paintings still expose a cream jaw where the previous body shading had already switched to dorsal scales. The early skull mask also narrowed the visible body before it reached the jaw. V18 retains the substantial body beneath the head and fits a continuous pale ventral surface into the painted jaw.

- At 300° and 307.5°, the covered body seat continues 12 px forward of the original landmark and meets the ventral side of that covered skull section. The local mask moves to the covered seat; it no longer carves an earlier notch into the tube. The covered end still terminates under the head.
- The cream band starts farther back along the existing ribbon, fitting its width and color to the painted jaw. It samples the same body scutes with the same lengthwise coordinates, retaining their movement. The band's coordinate follows the ribbon's continuous +normal side through bends; the profile shading's side switch cannot flip this band.
- The surface treatment is strongest over 300–345°, fading smoothly from 285° and toward East. Other directions retain the previous rendering. The blend begins ahead of the held tail/body join, including short snakes during growth. The source head and cloth paintings and head-turn timing are retained.
- A posterior outline between the overlapping head and cream body is an internal seam, rather than an external contour. Fit the same moving cream material across that dark rim only where the actual body lies underneath. The head shader receives the final body triangles and uses their real texture coordinates and coverage; it preserves head alpha, the outside silhouette and all cloth pixels. The source painting itself remains unchanged.

The body is not narrowed to manufacture a thin neck connector. Existing inner-side compression still applies in tight bends to avoid folding the ribbon; full projected width through every curve is not claimed.

## Evidence

[Static surface readback](surface-v18.json) · [Before/after connectivity and unaffected pixels](connections-v18.json) · [Source jaw-section inspection](source-cream-root-v18.json)

The static native capture covers all 32 authored headings and their 32 midpoints. The corrected 296.25–345° samples connect exposed cream belly to painted jaw cream for more than 20 px behind the jaw root. The five main 300°, 307.5°, 315°, 330° and 345° poses reach approximately 23.1–24.0 px. Connectivity permits a one-pixel dark scute/outline line. It is a material regression check, not an artistic-quality score; warm-pixel classification can include painted details and miss deep shadows.

All four native layers—bare, dressed, isolated body and isolated head—retain exactly the same RGBA pixels outside the affected angular range, through 285°. The initial narrow/sliver trials A–C, the extended-seat trial D, and the interrupted pre-growth-fix motion capture are retained with their own filenames. Candidate E's static and motion evidence is retained under `trial-e-motion`: its focused turns exposed the residual dark internal head rim. An initial engine failure caught the new blend reaching the held join of a short snake; that failure and its focused recheck are retained separately from final passing reports.

- At the four sections 12, 8, 4 and 2 px behind the painted jaw root, the old 300° body widths were 29, 15, 26 and 27.5 px; the corrected readback is 28.5, 28.5, 29.5 and 29.5 px. At 315°, the old 18 px notch returns to 30 px. These native samples measure the actual masked body, rather than just the geometry under the skull.
- All 18 existing Godot suites pass. The independent [belly/jaw regression](engine-checks/test_belly_jaw.txt) also passes: 1,212 poses, 30,006 width sections, 1,212 held joins and 379 nearby-time frame/growth pairs. It tests exposed triangles against the actual uploaded clipping origin. There are zero exposed folds; seven geometric folds remain hidden beneath the head. Maximum nearby-time geometry point/width changes are 0.012723 px / 0.000606; active ventral boundary change is 0.015561 px.
- [Native motion checks](native-checks-v18.json) cover 64 authored/midpoint headings and 123 curved, feeding and short-body poses. All have skull/body contact and visible registered cloth; zero protected face/muzzle pixels change between dressed and bare across 128,922 samples. Source hashes stayed fixed throughout capture. These checks do not by themselves score the artistic appearance of every bend.
- The replay retains both turn orders, feeding, growth and the stopped hold. Its 876 native PNG frames are preserved exactly in the [frame archive](belly-jaw-native-frames-v18.zip); representative frames and a decoded proof are separate PNGs. The 640 × 320 H.264 movie runs at 24 fps for 36.5 s and is lossy. [Encoder readback](belly-jaw-turns-v18.json) · [Frame archive integrity](native-frame-archive-v18.json)
- The [final internal-rim on/off proof](rim-proof-v18.json) compares identical geometry in four tight-turn cases plus East. The correction changes 17, 18, 12 and 12 posterior head pixels respectively, all supported by the actual body with alpha above 0.9; East changes zero. Composed alpha changes zero pixels across every full viewport, and all sampled face/opaque-cloth pixels remain exact. The early helper-sampler compile failure and rejected overly strict coverage trials are retained as investigations, not passing results.
- The [focused native turn check](focused-checks-v18.json) covers 40 poses across five right/up headings, both turn orders and one-, two-, three- and six-cell lengths. All connect at least 33 exposed body-cream pixels near the actual socket to the anterior painted jaw. All 36,493 protected face samples remain unchanged.

For curved poses, the belly can lie ahead of the painted jaw's posterior when projected onto the head axis. A projected “24 px behind” region can therefore select unrelated warm scale highlights and miss the actual cream contact. The focused check uses exposed body cream within 24 px of the actual body socket, connected to the anterior painted-jaw component, while retaining the same strict color classification and one-pixel outline tolerance. Projected rear reach remains diagnostic for curves. The retained shadow investigation verifies this distinction; it did not justify whitening additional scales or removing the throat shading.

Artistic approval, arbitrary live steering/collision integration, packaged Web and real-phone verification remain open.

## Reproduce

Use the outside-sandbox macOS launcher for native rendering and engine checks:

```sh
SINAPS_CHECK_REPORT_DIR=versions/epsilon/art/previews/round-37-belly-jaw/engine-checks versions/epsilon/tools/check_godot.sh
versions/epsilon/tools/godot.sh --headless --path versions/epsilon --script res://tests/test_belly_jaw.gd
versions/epsilon/tools/godot.sh --path versions/epsilon --script res://tests/test_belly_jaw_rim.gd --audio-driver Dummy
versions/epsilon/tools/godot.sh --path versions/epsilon --script res://tests/capture_belly_jaw.gd --audio-driver Dummy
versions/epsilon/tools/godot.sh --headless --path versions/epsilon --script res://tests/analyze_belly_jaw.gd
versions/epsilon/tools/godot.sh --headless --path versions/epsilon --script res://tools/compare_belly_jaw.gd
versions/epsilon/tools/godot.sh --path versions/epsilon --script res://tests/capture_belly_jaw_motion.gd --audio-driver Dummy -- --record
versions/epsilon/tools/godot.sh --path versions/epsilon --script res://tests/capture_belly_jaw_focused.gd --audio-driver Dummy
```

Set `SINAPS_BELLY_CAPTURE_REVISION` to a new suffix for later static captures rather than replacing this recorded iteration. Preserve final motion outputs before recording another runtime revision.
