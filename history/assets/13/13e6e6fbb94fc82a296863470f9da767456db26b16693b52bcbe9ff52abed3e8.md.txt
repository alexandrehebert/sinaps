# Charlie shared head and bandana masters v14

[Final turn replay](bandana-turns-v14.mp4) · [Dressed headings and midpoints](native-dressed-v14.png) · [Bare headings and midpoints](native-bare-v14.png) · [Clockwise pairs](route-0-paired-v14.png) · [Counterclockwise pairs](route-1-paired-v14.png) · [S bends](route-2-paired-v14.png) · [Native checks](native-checks-v14.json)

Alexandre rejected v13 because the separate collar crossed the skull and wrapped poorly around the neck. The new source is generated as one assembled head/short-neck/bandana painting for each of 32 poses, then split into registered layers. [Original generated sheet](../../source/round-33-bandana-master/assembled-32-v14.png) · [Exact built-in ImageGen prompt](../../source/round-33-bandana-master/master-v14.prompt.txt) · [Registered masters](registered-masters-v14.png) · [Extracted cloth](split-cloth-v14.png)

## Runtime contract

The generated sheet changed scale slightly, so each assembled source head is registered to its corresponding original head canvas during export. The original head pixels, including the approved East face, remain unchanged. The cloth retains its relationship to that source pose after registration. Dark fabric edges and gold embroidery are included in the cloth extraction; generated green neck paint remains a fit reference, not a frozen strip in the engine.

Head and cloth use the same 160 × 160 canvas, pivot, frame ID and transform. The renderer selects one authored direction while socket/muzzle geometry and residual rotation remain continuous. No independent collar offsets, width fitting, rim deformation or sway remain. Discrete directional frame changes are intentional; this is not a continuously redrawn head turnaround. Skin shading runs before cloth composition, so it cannot recolor the fabric.

The body ribbon supplies the visible neck. A neck-only transverse remap brings the existing cream belly band toward the painted throat without changing longitudinal texture phase or alpha silhouette. A neck-only dorsal projection removes the pale U beneath the rear skull; the established body projection outside the neck stays intact. [Bare neck sheet](neck-directions-verified-v14.png) · [Profile readback](neck-checks-verified-v14.json)

## Verification and limits

- All 17 Godot suites cover the integration. The skin/cloth suite checks 1,944 shared-pose states, 752 view boundaries, 408 visibility states and 183 joins. Split-layer recomposition checks 819,200 RGBA pixels within one byte. The approved East test retains 2,018 exact source pixels and 363 rigid geometry samples.
- The native combined capture covers 64 authored/midpoint headings plus 123 curved, feeding and short-body poses. It checks visible cloth, the bare skull/body overlap, and protected face/muzzle pixels. The replay shows clockwise and counterclockwise turns with feeding, growth and the stopped hold. Crops are enlarged 2× with nearest sampling; H.264 is lossy, so PNG sheets remain the static reference.
- Five [native GPU composition cases](composite-blend-check-v14.json) cover the split assets, partial alpha, source order, bare visibility and protection from rear skin shading. The optional neighboring-pose shader blend remains tested but is disabled in the final runtime.
- A separate 32-heading bare-neck capture measures East/West cream bands. East body spans y66–77 and throat y64–77: the lower edge matches exactly and centers differ by 1 px. West spans y70–75 versus y68–73: both boundaries and centers differ by 2 px. The check requires every boundary and center within 2 px. This is an improvement with a measured residual, not proof of perfect joins in every direction.
- Artistic approval, live steering/collision integration, packaged Web and real-phone validation remain open. Passing the above checks does not establish appearance approval.

```sh
versions/epsilon/tools/godot.sh --headless --path versions/epsilon --script res://tools/pack_bandana_master.gd
SINAPS_CHECK_REPORT_DIR=versions/epsilon/art/previews/round-33-bandana-master/engine-checks versions/epsilon/tools/check_godot.sh
versions/epsilon/tools/godot.sh --path versions/epsilon --script res://tests/capture_bandana_master_blend.gd --audio-driver Dummy
SINAPS_NECK_CAPTURE_REVISION=verified-v14 versions/epsilon/tools/godot.sh --path versions/epsilon --script res://tests/capture_bandana_master_neck.gd --audio-driver Dummy
versions/epsilon/tools/godot.sh --path versions/epsilon --script res://tests/capture_bandana_master.gd --audio-driver Dummy -- --record
SWIFT_MODULECACHE_PATH=/tmp/sinaps-bandana-swift-cache swift -module-cache-path /tmp/sinaps-bandana-swift-cache versions/epsilon/tools/encode_coordination_video.swift /tmp/sinaps-bandana-master-v14 versions/epsilon/art/previews/round-33-bandana-master/bandana-turns-v14.mp4 24
```

Run native captures and the macOS encoder through the outside-sandbox launch path. Exporting again must be recorded as a new visual iteration before changing historical assets.

## Retained trials

The source folder retains the exact prompt, generated image, input templates and supplied rejection screenshots. `trial-registration-a/` and the `trial-a-*` sheets retain the first extraction, which also picked up unwanted warm jaw/eye fragments. The final selection confines seeds to posterior coral fabric and excludes those fragments.

The `early-native-*` captures retain the first runtime composition. The `neck-*` files retain isolated body/head diagnostics and successive shading trials; `after-v14` was a global projection experiment, while `verified-v14` is the final local correction. The [blended trial replay](trial-blended/bandana-blended-trial-v14.mp4) and `trial-blended-*` sheets retain the subsequent rejected artwork crossfade: its midpoint heads were muddy despite shared layer registration. The final renderer selects authored frames instead.

[Architecture decision](../../../../../docs/decisions/0002-shared-charlie-poses.md)
