# Charlie neck and shoulder fit v15

[Right-side before/after](right-shoulder-before-after-v15.png) · [Left-side before/after](left-shoulder-before-after-v15.png) · [Turn replay](neck-shoulder-turns-v15.mp4) · [Worst bends](worst-bends-v15.png) · [Bare headings](native-bare-v15.png) · [Dressed headings](native-dressed-v15.png) · [S bends](route-2-paired-v15.png)

In the before/after sheets, the original v14 is above and v15 below. Both use the same native camera and head paintings, enlarged 2× with nearest sampling. The worst-bend sheet shows bare poses above dressed poses for one-, two-, three- and six-cell snakes.

## Cause and correction

The angular right/up-facing join reproduced on straight, stationary poses, so turn speed was not its cause. The old skull landmark sat near the lower outline in those paintings. At 315°, its skull section spanned transverse −21…+1 px while the body spanned −14…+15.5 px, leaving 45 opaque body pixels outside the head in the intended overlap. The opposite 150° pose had none. [Original isolated layers and measurements](diagnosis-sections-v14.json)

Runtime calibration retains that artwork point as `authored_socket` and derives a covered shoulder section 6–12 px farther inside the skull. It applies the smallest transverse correction that contains the neck width. This keeps the approved head painting in place and avoids moving the entire East neck upward to the center of its tall crown. The body ribbon also tucks beneath the actual registered skull alpha, blending into that contour over 4 px before the original landmark. The mask is independent of bandana visibility.

The moving neck uses a smooth cubic bend over at most the final 68 px, clamped ahead of the held tail/body join. An analytic entrance handle preserves its full entrance width and tangent; no per-frame winner search or head-view-dependent cost remains. Width sections use the nominal bend curve's derivative. Tight bends compress only the inner side and shift the projected section outward, retaining the outer profile. Straight skin and the covered seat stay full width. Lengthwise material coordinates and head-direction timing are unchanged; skin-color fitting remains within the last 50 px.

Separately, the v14 cloth extraction contained small green fragments and disconnected specks. The [v15 cleanup](cloth-cleanup-v15.json) removes 510 green-hue/edge pixels and 122 disconnected non-gold pixels while retaining all 975 original gold-class pixels and every retained fabric RGBA value. It does not redraw the head, cloth or embroidery. [Cleaned master comparison](cloth-before-after-v15.png) · [Layer reconstruction](cloth-recomposition-v15.json)

## Evidence and limits

- All 18 Godot suites pass. The new shoulder regression checks 3,648 source-alpha samples, 1,212 poses and 29,972 width sections, including the full detected opaque edges. There are zero exposed opaque-width reversals. Seven reversed quads remain exactly at the covered skull port; these are reported rather than called zero geometric folds. The maximum nominal-frame/end-tangent errors are 0.130°/0.124°.
- The minimum tested exposed projected width is 0.739 of nominal, about 22 px for a 30 px body. The outside of the bend remains substantial. Entrance width step is zero. Across 379 head-frame and growth-crossover pairs, the largest nominal point step is 0.013464 px and exposed width step 0.000990; the separate width reset at the masked port is recorded as covered. [Final regression report](diagnosis-regression-v15.txt)
- The [final static readback](diagnosis-sections-final-v15.json) finds zero protruding opaque body pixels over all 32 headings in both the original authored overlap and the new covered port. The 315° original authored region goes from 45 to zero. These are the same original regions, not just measurements moved forward with the socket.
- [Native combined readback](native-checks-v15.json) covers 64 authored/midpoint headings and 123 curved, feeding and short-body poses. All retain visible cloth and an actual bare skull/body overlap, with zero changes across 128,886 protected face/muzzle samples. Existing tests preserve all 2,018 approved East RGBA source pixels, the shared cloth transform and held growth.
- [Profile readback](neck-checks-final-v15.json) covers 32 bare directions. East body cream spans y65–77 versus throat y65–75; West spans y64–72 versus y64–73. Boundaries and centers remain within 2 px. This is not an assertion of perfect all-pose artistic alignment.
- The final movie shows both turn orders with feeding, growth and the stopped hold. Its native crops are enlarged 2×; H.264 is lossy. Static sheets, representative final frames and the decoded proof were inspected. Artist approval, arbitrary live steering/collision integration, packaged Web and real-phone validation remain open.

```sh
versions/epsilon/tools/godot.sh --headless --path versions/epsilon --script res://tools/clean_neck_shoulder_cloth.gd
versions/epsilon/tools/godot.sh --headless --path versions/epsilon --script res://tools/inspect_neck_shoulder_cloth.gd -- --verify-v15
SINAPS_CHECK_REPORT_DIR=versions/epsilon/art/previews/round-34-neck-shoulder/engine-checks versions/epsilon/tools/check_godot.sh
SINAPS_SHOULDER_REVISION=final-v15 versions/epsilon/tools/godot.sh --path versions/epsilon --script res://tests/capture_neck_shoulder_diagnosis.gd --audio-driver Dummy
SINAPS_NECK_CAPTURE_REVISION=final-v15 versions/epsilon/tools/godot.sh --path versions/epsilon --script res://tests/capture_neck_shoulder_profile.gd --audio-driver Dummy
versions/epsilon/tools/godot.sh --path versions/epsilon --script res://tests/capture_neck_shoulder_worst.gd --audio-driver Dummy
versions/epsilon/tools/godot.sh --path versions/epsilon --script res://tests/capture_neck_shoulder.gd --audio-driver Dummy -- --record
versions/epsilon/tools/godot.sh --headless --path versions/epsilon --script res://tools/compare_neck_shoulder.gd
SWIFT_MODULECACHE_PATH=/tmp/sinaps-bandana-swift-cache swift -module-cache-path /tmp/sinaps-bandana-swift-cache versions/epsilon/tools/encode_coordination_video.swift /tmp/sinaps-neck-shoulder-v15 versions/epsilon/art/previews/round-34-neck-shoulder/neck-shoulder-turns-v15.mp4 24
```

Native captures and encoding use the outside-sandbox macOS launch path. Keep new captures under a new revision before changing a recorded iteration.

## Retained investigation

The `diagnosis-*` files retain isolated v14, calibrated, covered and final native layers, plus failed curve/width/handle candidates. A full-suite runner caught a typed-array error in the new growth-crossover test despite Godot returning exit code zero; the fixture was corrected and the final suite rerun cleanly. The final runtime uses a single continuous analytic handle rather than the discrete or soft search trials. The failed quintic and symmetric-width variants are not the selected appearance.

`cloth-trial-a/` retains the first cleanup that lost two isolated gold pixels. The final cleanup explicitly preserves every gold-class pixel. Two accessible supplied feedback screenshots are retained unchanged in the source folder; the third attachment's temporary filesystem path had already disappeared. No generated source artwork or older archived bytes were replaced.
