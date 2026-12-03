# Put the new folded bandana on Charlie in the moving map

[Main changelog](../../CHANGELOG.md) · [History guide](../README.md) · [Previous change](r24-37-charlie-clean-outline-v4.md) · [Next change](r24-38-charlie-paint-contrast-v1.md)

Integrate the assembled study's coral fold and compact opposite tie, with actual connected cloth paint and native in-game motion evidence.

Status: rejected. Change date: 2026-11-30.

Files first archived on 2026-11-30. This page displays immutable snapshots; source links open working files.

## What changed

Alexandre asked to see the generated result in the game. The map now uses new cloth paint extracted from the smaller assembled v5 study, replacing rejected v4's old collar/tip crops. The existing Bandana · B toggle and Detail · V view remain available. The final map is opened natively, with its ready log retained. This task does not commit, push or deploy.

The deterministic exporter extracts the new triangular fold and one compact tie, keeps enclosed dark creases, removes outside skin/background and samples the same curved coral/rust fold for the wrap. Source crops, exported textures, input image hash and original v5 prompts are preserved. Three material textures are continuously projected; this is not a claim of 32 newly authored directional paintings.

The bandana follows the existing flexible neck 30 native px behind the leading skull. Its broad triangle base begins inside the wrap at C+0.25d; the triangle extends along the fixed ventrolateral side and one knot is rooted at C-d. The wrap samples actual curved body sections with a curved hem. A short painted continuation connects the compact tie. No head-index texture swap, whole-garment mirror, heading fade or discrete side choice can teleport the cloth.

The first silhouette trial hid the triangular point inside the wrap, so its height was fitted to extend about two native px beyond the profile belly. A strict geometry sweep found opposite winding on the independent tie continuation; indices were corrected. Native v1 confirmed a connected junction but found diagonal triangle paint up to 2.8px from its declared landmark. Moving the triangle's source pivot two native px toward its actual painted center fixed that without weakening thresholds. Earlier source/capture reports and both 288-frame revisions remain retained.

Final geometry/source checks pass 2,784,884 checks over 11,610 poses, 1,555,740 actual triangles with no folds or degeneracy, 31 head-frame boundaries and pause/seek/toggle. Maximum boundary mesh step is 0.00013648px. This checks the actual new textures and provenance, 563 complete rig poses and dense updates across three routes, five lengths and three lift values.

Native Godot 4.6.3 Compatibility / Apple M1 Pro renders 32 retained head positions, 31 boundary pairs and 18 curved poses. Across 112 isolated junction inspections, the wrap/triangle union is one fully connected substantial cloth component with the outer outline disabled and at least eight actual overlapping opaque pixels near each junction. Minimum final triangle/knot contributions are 63/28 native pixels; one substantial knot remains opposite. East/West cream overlaps are 50/64px. All 34,589 protected face/eye/muzzle comparisons remain unchanged. Pause is exact and head-boundary part centroid step is zero.

All 144 original native film frames and 288 painted landmarks pass. Maximum actual root-paint distance is 1.42687px and maximum consecutive raster residual change 1.34638px. The six-second 24fps 1152×384 H264 compares dressed left with bare right at nearest 3×, with opposite turn senses at 0.7 simulation speed. All 576 native/comparison PNG frames from failed and final revisions are SHA256/CRC archived. The final MP4 passes dimensions, duration, frame rate and independent decoded-proof checks; the first sandbox encoder attempt failed to access H264 and the outside-sandbox retry succeeded.

All 18 required Godot suites pass on the final files. The isolated native resource pack loads the new renderer, movement and toggle; all three decoded cloth texture images match checkout exactly. This verifies packaging rather than WebGL/browser rendering.

Independent visual review finds the North triangle joined to the wrap, a compact opposite tie and no duplicate knot, disappearance or face crossing in inspected fixtures and representative movie frames. At map scale the garment still reads mainly as a coral collar; the fold/gold mark is clearer in closeup. Artistic approval, arbitrary steering/feeding and Web/phone acceptance remain open.

Concurrent tasks changed other Charlie presentation files during this session, including rig, skin/palette, shadow and combined outline. Those changes were preserved. During native v2 the on-disk skin shader changed, while this task's bandana scripts and worker tests stayed stable; the movie uses startup-loaded resources. A later static native map/detail capture records stable listed final rig/skin/shadow/outline/bandana hashes. Source fingerprints state this limit rather than claiming the whole character remained byte-exact to the task baseline. The North forced-pose screenshot is a cloth fixture, not validation of that override's map-shadow footprint.

Alexandre subsequently rejected the in-game appearance: “it's still not even close to the original artwork.” He requested that this feedback be recorded and that nothing be changed for now. Further bandana work is on hold. This clarification changes review status only; all previously frozen source/media bindings and engineering results remain intact.

## Verification

PASS: final geometry/source, 112 real connected/overlapping native cloth junctions, one opposite knot, final visibility and protected face; all144film frames; 18required suites; three packaged cloth images pixel-exact; 576archived frames and decoded movie proof; native map opened. Earlier winding/root calibration and sandbox encoder failures are retained separately. Concurrent body/outline/shadow/palette edits preserved and fingerprinted. Artistic, arbitrary gameplay, Web and phone acceptance remain open; final history/factory result reported in delivery.

```sh
epsilon/tools/godot.sh --headless --path epsilon --script res://tools/pack_bandana_assembled.gd
epsilon/tools/godot.sh --headless --path epsilon --quit-after 3 presentation/charlie_map_review.tscn
epsilon/tools/godot.sh --path epsilon --script res://art/previews/round-62-bandana-game/capture-trial-v6a.gd
epsilon/tools/godot.sh --path epsilon --script res://art/previews/round-62-bandana-game/capture-detail-v6a.gd
epsilon/tools/godot.sh --path epsilon --script res://art/previews/round-62-bandana-game/capture-detail-v6b.gd
epsilon/tools/godot.sh --headless --path epsilon --script res://tests/test_bandana_assembled.gd --log-file /Users/axoune/Projects/axoon/sinaps/epsilon/art/previews/round-62-bandana-game/worker-geometry-v3.log -- --revision=v3
epsilon/tools/godot.sh --path epsilon --script res://tests/capture_bandana_assembled.gd --log-file /Users/axoune/Projects/axoon/sinaps/epsilon/art/previews/round-62-bandana-game/worker-native-v2.log -- --revision=v2 --record
SINAPS_CHECK_REPORT_DIR=epsilon/art/previews/round-62-bandana-game/engine-validation-v3 epsilon/tools/check_godot.sh
epsilon/tools/godot.sh --headless --path epsilon --export-pack 'Web proof' /tmp/sinaps-bandana-assembled-v6-v2.pck
epsilon/tools/godot.sh --headless --path epsilon --script res://art/previews/round-62-bandana-game/pack-probe-v2.gd -- --reference
epsilon/tools/godot.sh --headless --path /tmp/sinaps-assembled-bandana-pack-probe --quit-after 300 --script res://probe.gd
python3 epsilon/art/previews/round-62-bandana-game/archive-frames.py v1
python3 epsilon/art/previews/round-62-bandana-game/archive-frames.py v2
swift -module-cache-path /tmp/sinaps-bandana-v6-swift-cache epsilon/tools/encode_coordination_video.swift /tmp/sinaps-bandana-directional-assembled-worker-v2/comparison epsilon/art/previews/round-62-bandana-game/bandana-in-game-turns-v2.mp4 24
epsilon/tools/godot.sh --path epsilon --script res://art/previews/round-62-bandana-game/capture-current-map-v3.gd
epsilon/tools/godot.sh --path epsilon --resolution 1360x920 presentation/charlie_map_review.tscn
python3 history/tools/history.py build
python3 tools/factory.py verify --session charlie-bandana-in-game-v6
```

## Videos

### bandana-in-game-turns-v2.mp4

<video controls preload="metadata" src="../assets/19/19efcb4b6c3da8cd101edcf6a03b5dffb769cef5bb27c39d837690ef018c07d9.mp4" poster="../assets/9c/9cf00f42f5849c0f4abf615663f5f95aec63a94be58a48cc312764aabf20d20c.png"></video>

[Open video](../assets/19/19efcb4b6c3da8cd101edcf6a03b5dffb769cef5bb27c39d837690ef018c07d9.mp4)

Live source: [versions/epsilon/art/previews/round-62-bandana-game/bandana-in-game-turns-v2.mp4](../../versions/epsilon/art/previews/round-62-bandana-game/bandana-in-game-turns-v2.mp4)

## Images and artwork

### knot-v1.png

![knot-v1.png](../assets/02/0260ff7079aeab038a2815e66eda1e4081178f0fb49386801623fcd34c2007cc.png)

Live source: [versions/epsilon/art/exports/charlie-bandana-assembled-v6/knot-v1.png](../../versions/epsilon/art/exports/charlie-bandana-assembled-v6/knot-v1.png)

### triangle-v1.png

![triangle-v1.png](../assets/55/550fdc90a6466cd45e0e41ccaff1b3afef88f4469aa0e62746bc2ef0b67eb984.png)

Live source: [versions/epsilon/art/exports/charlie-bandana-assembled-v6/triangle-v1.png](../../versions/epsilon/art/exports/charlie-bandana-assembled-v6/triangle-v1.png)

### wrap-v1.png

![wrap-v1.png](../assets/e8/e8c8273ffb07c3b0e967bfcad41d739f67c2a24dce5662bca8c04886cec74def.png)

Live source: [versions/epsilon/art/exports/charlie-bandana-assembled-v6/wrap-v1.png](../../versions/epsilon/art/exports/charlie-bandana-assembled-v6/wrap-v1.png) · [versions/epsilon/art/source/round-62-bandana-game/wrap-fold-sampled-v1.png](../../versions/epsilon/art/source/round-62-bandana-game/wrap-fold-sampled-v1.png)

### bandana-in-game-turns-v2.proof.png

![bandana-in-game-turns-v2.proof.png](../assets/9c/9cf00f42f5849c0f4abf615663f5f95aec63a94be58a48cc312764aabf20d20c.png)

Live source: [versions/epsilon/art/previews/round-62-bandana-game/bandana-in-game-turns-v2.proof.png](../../versions/epsilon/art/previews/round-62-bandana-game/bandana-in-game-turns-v2.proof.png)

### current-map-detail-v3.png

![current-map-detail-v3.png](../assets/ea/ea6cd9dd8e9224037de49da76a41ef963e374be9e6fee335b9b381fc7fd330c3.png)

Live source: [versions/epsilon/art/previews/round-62-bandana-game/current-map-detail-v3.png](../../versions/epsilon/art/previews/round-62-bandana-game/current-map-detail-v3.png)

### current-map-north-detail-v3.png

![current-map-north-detail-v3.png](../assets/1d/1d54958e1f5a119ec655166324a2f159ed0927749f2c4a00201718a32fa8131b.png)

Live source: [versions/epsilon/art/previews/round-62-bandana-game/current-map-north-detail-v3.png](../../versions/epsilon/art/previews/round-62-bandana-game/current-map-north-detail-v3.png)

### directions-trial-v6a.png

![directions-trial-v6a.png](../assets/94/94c7fe6407c0a0b4ad383ddc4234a6c3104d3692277ed9a8773ec6188602aa91.png)

Live source: [versions/epsilon/art/previews/round-62-bandana-game/directions-trial-v6a.png](../../versions/epsilon/art/previews/round-62-bandana-game/directions-trial-v6a.png)

### east-north-nearest4x-v6a.png

![east-north-nearest4x-v6a.png](../assets/a5/a5dabb0d2c37f60d444be86cbed4b161b13fa8d0d98a257239b195c2147fd58f.png)

Live source: [versions/epsilon/art/previews/round-62-bandana-game/east-north-nearest4x-v6a.png](../../versions/epsilon/art/previews/round-62-bandana-game/east-north-nearest4x-v6a.png)

### east-north-nearest4x-v6b.png

![east-north-nearest4x-v6b.png](../assets/4a/4ad1d73a4a7ca9ea7837e9a4f0341c831eeb0d799a45eeaa7bf2835012a38735.png)

Live source: [versions/epsilon/art/previews/round-62-bandana-game/east-north-nearest4x-v6b.png](../../versions/epsilon/art/previews/round-62-bandana-game/east-north-nearest4x-v6b.png)

### worker-connected-wrap-triangle-native32-v1.png

![worker-connected-wrap-triangle-native32-v1.png](../assets/22/22ef620dc8451f53f310646e44b700f9753efd399a26ec48bc3ee19db42d0b50.png)

Live source: [versions/epsilon/art/previews/round-62-bandana-game/worker-connected-wrap-triangle-native32-v1.png](../../versions/epsilon/art/previews/round-62-bandana-game/worker-connected-wrap-triangle-native32-v1.png)

### worker-connected-wrap-triangle-native32-v2.png

![worker-connected-wrap-triangle-native32-v2.png](../assets/8f/8f99e3ca8837b51befa551d93692a755a2e6d2808c482055e083a275ac730312.png)

Live source: [versions/epsilon/art/previews/round-62-bandana-game/worker-connected-wrap-triangle-native32-v2.png](../../versions/epsilon/art/previews/round-62-bandana-game/worker-connected-wrap-triangle-native32-v2.png)

### worker-desktop-bandana-v1.png

![worker-desktop-bandana-v1.png](../assets/e7/e70f848d6bf9e9cb8ecbc896694a1ba07676b5c4383ea439f48480f5f61ff423.png)

Live source: [versions/epsilon/art/previews/round-62-bandana-game/worker-desktop-bandana-v1.png](../../versions/epsilon/art/previews/round-62-bandana-game/worker-desktop-bandana-v1.png)

### worker-desktop-bandana-v2.png

![worker-desktop-bandana-v2.png](../assets/c5/c590f255f98e7e05fb53a6705dbde82ac3b887a8ae04ffa396c3d3db2ef6a374.png)

Live source: [versions/epsilon/art/previews/round-62-bandana-game/worker-desktop-bandana-v2.png](../../versions/epsilon/art/previews/round-62-bandana-game/worker-desktop-bandana-v2.png)

### worker-map-route-0-v1.png

![worker-map-route-0-v1.png](../assets/c3/c3e2c7ab0593b31a318399a31028336d2b468f9b88812509b85d0f4cadd6a472.png)

Live source: [versions/epsilon/art/previews/round-62-bandana-game/worker-map-route-0-v1.png](../../versions/epsilon/art/previews/round-62-bandana-game/worker-map-route-0-v1.png)

### worker-map-route-0-v2.png

![worker-map-route-0-v2.png](../assets/3d/3d24cd49606aab01dba910db230f132f47e5fe9a229de0914cb12e0539b6558d.png)

Live source: [versions/epsilon/art/previews/round-62-bandana-game/worker-map-route-0-v2.png](../../versions/epsilon/art/previews/round-62-bandana-game/worker-map-route-0-v2.png)

### worker-map-route-1-v1.png

![worker-map-route-1-v1.png](../assets/13/13dbe21e1e78a6fff2798f0f4a519a10303bf307be2f6648dc3cf54249f4559d.png)

Live source: [versions/epsilon/art/previews/round-62-bandana-game/worker-map-route-1-v1.png](../../versions/epsilon/art/previews/round-62-bandana-game/worker-map-route-1-v1.png)

### worker-map-route-1-v2.png

![worker-map-route-1-v2.png](../assets/58/58c7acdca7b5a512ccb6a5f5c6fcac00784a8068a7ced163943f45e04cace945.png)

Live source: [versions/epsilon/art/previews/round-62-bandana-game/worker-map-route-1-v2.png](../../versions/epsilon/art/previews/round-62-bandana-game/worker-map-route-1-v2.png)

### worker-map-route-2-v1.png

![worker-map-route-2-v1.png](../assets/f6/f6fc0ce2c8d099d7677356619fe201ed1576fca6b09c3c91f2cdd69ba1042f50.png)

Live source: [versions/epsilon/art/previews/round-62-bandana-game/worker-map-route-2-v1.png](../../versions/epsilon/art/previews/round-62-bandana-game/worker-map-route-2-v1.png)

### worker-map-route-2-v2.png

![worker-map-route-2-v2.png](../assets/e4/e4525268ddec91e412e365bf556918b9b408f38a7400afe7b61d12e45da87e39.png)

Live source: [versions/epsilon/art/previews/round-62-bandana-game/worker-map-route-2-v2.png](../../versions/epsilon/art/previews/round-62-bandana-game/worker-map-route-2-v2.png)

### worker-native32-dressed-above-bare-v1.png

![worker-native32-dressed-above-bare-v1.png](../assets/1b/1b79913344d4aceb66200b4c6f3d910db2c4f85890dcaa05d733481893b14222.png)

Live source: [versions/epsilon/art/previews/round-62-bandana-game/worker-native32-dressed-above-bare-v1.png](../../versions/epsilon/art/previews/round-62-bandana-game/worker-native32-dressed-above-bare-v1.png)

### worker-native32-dressed-above-bare-v2.png

![worker-native32-dressed-above-bare-v2.png](../assets/63/63aedc2fffcb4587ab3504988dfd13fc6aa38af586bbd767db3713fbce3efc8b.png)

Live source: [versions/epsilon/art/previews/round-62-bandana-game/worker-native32-dressed-above-bare-v2.png](../../versions/epsilon/art/previews/round-62-bandana-game/worker-native32-dressed-above-bare-v2.png)

### worker-native32-triangle-above-single-knot-v1.png

![worker-native32-triangle-above-single-knot-v1.png](../assets/6f/6f055b1b572999aff1e0a7a66f8f8053177c40d0d8af7e65e245ae2031b21ba9.png)

Live source: [versions/epsilon/art/previews/round-62-bandana-game/worker-native32-triangle-above-single-knot-v1.png](../../versions/epsilon/art/previews/round-62-bandana-game/worker-native32-triangle-above-single-knot-v1.png)

### worker-native32-triangle-above-single-knot-v2.png

![worker-native32-triangle-above-single-knot-v2.png](../assets/77/77bbb0415c31b1dfc6f43168dd1a539821311c986af0d1a74adf7e4203b78cfa.png)

Live source: [versions/epsilon/art/previews/round-62-bandana-game/worker-native32-triangle-above-single-knot-v2.png](../../versions/epsilon/art/previews/round-62-bandana-game/worker-native32-triangle-above-single-knot-v2.png)

### assembled-cloth-v2.png

![assembled-cloth-v2.png](../assets/7b/7ba62a25d17b916aefb5cecdf7cd90b29a3a2302f64907296ac57cc640cf5298.png)

Live source: [versions/epsilon/art/source/round-61-bandana-study/assembled-cloth-v2.png](../../versions/epsilon/art/source/round-61-bandana-study/assembled-cloth-v2.png)

### knot-extracted-v1.png

![knot-extracted-v1.png](../assets/a0/a0991a665cbbc098bd17373e20ce506bb0f0eadba8a422f1df9a8efa5df3edec.png)

Live source: [versions/epsilon/art/source/round-62-bandana-game/knot-extracted-v1.png](../../versions/epsilon/art/source/round-62-bandana-game/knot-extracted-v1.png)

### triangle-extracted-v1.png

![triangle-extracted-v1.png](../assets/f7/f75a335151fd20fcfa415e320981ac0d763f1fad6448856bf03b2fac60fe3e4d.png)

Live source: [versions/epsilon/art/source/round-62-bandana-game/triangle-extracted-v1.png](../../versions/epsilon/art/source/round-62-bandana-game/triangle-extracted-v1.png)

## Sources, prompts and reports

- [ART-DIRECTION.md](../assets/ed/ed99bfdd53f08be241b121374c58124768ab3dceca01b9901fdc6992590740e0.md.txt) — [versions/epsilon/ART-DIRECTION.md](../../versions/epsilon/ART-DIRECTION.md)
- [COORDINATION.md](../assets/b4/b4748e79e1782a8b13f6206bb13d5285105d66cc14123471d342bd09b9bfeb23.md.txt) — [versions/epsilon/COORDINATION.md](../../versions/epsilon/COORDINATION.md)
- [PLAN.md](../assets/cb/cb62be383a4494bedccb3fdc20c68b152388d237981de2fed008e25760c8c506.md.txt) — [versions/epsilon/PLAN.md](../../versions/epsilon/PLAN.md)
- [PRODUCTION.md](../assets/20/200109cf03731fddba4602a8af78e356ad1c994d61414d40894b1a26e3f546cb.md.txt) — [versions/epsilon/PRODUCTION.md](../../versions/epsilon/PRODUCTION.md)
- [README.md](../assets/5c/5c19aa69262595008fb35826708ba21705802f2c54727470c1ff635b4ffd2063.md.txt) — [versions/epsilon/README.md](../../versions/epsilon/README.md)
- [manifest.json](../assets/04/04bec5b16adaaa30c8da262eb487c29182540c5c8a1a9a63c0bc696d60c9474d.json) — [versions/epsilon/art/exports/charlie-bandana-assembled-v6/manifest.json](../../versions/epsilon/art/exports/charlie-bandana-assembled-v6/manifest.json)
- [README.md](../assets/39/39017480f7463abd6c975fb96b21977c69c0dfb14ef8142f65228000d0be89c0.md.txt) — [versions/epsilon/art/previews/round-62-bandana-game/README.md](../../versions/epsilon/art/previews/round-62-bandana-game/README.md)
- [archive-frames.py](../assets/c9/c9a807f4bc5cdfe9d232b96e228e339b6f26ae1fab8392949b7375da72d588a1.py) — [versions/epsilon/art/previews/round-62-bandana-game/archive-frames.py](../../versions/epsilon/art/previews/round-62-bandana-game/archive-frames.py)
- [bandana-in-game-turns-v2.json](../assets/6a/6aeabdb043ec515e6bec19bc3a93d2c8d4d09cb3baa2f6d76b3e20c415888f93.json) — [versions/epsilon/art/previews/round-62-bandana-game/bandana-in-game-turns-v2.json](../../versions/epsilon/art/previews/round-62-bandana-game/bandana-in-game-turns-v2.json)
- [capture-current-map-v3.gd](../assets/e9/e9795dc18235a302b99cd07bddd706648249ca066dbc8d17fc8ed99c77630ced.gd) — [versions/epsilon/art/previews/round-62-bandana-game/capture-current-map-v3.gd](../../versions/epsilon/art/previews/round-62-bandana-game/capture-current-map-v3.gd)
- [capture-detail-v6a.gd](../assets/12/12ff54c6d14b5c01c571cf0ad8d89040dfa2fec510d6463b7d97e6fb52bc3952.gd) — [versions/epsilon/art/previews/round-62-bandana-game/capture-detail-v6a.gd](../../versions/epsilon/art/previews/round-62-bandana-game/capture-detail-v6a.gd)
- [capture-detail-v6b.gd](../assets/17/17862d217d154bc1a1cef3597c0a7fd22c4378fc48dd845f41b2acc3fbe53ad2.gd) — [versions/epsilon/art/previews/round-62-bandana-game/capture-detail-v6b.gd](../../versions/epsilon/art/previews/round-62-bandana-game/capture-detail-v6b.gd)
- [capture-trial-v6a.gd](../assets/29/29da7e86d60384fd5df6bed4744ff84b0dab23a226617eaad4f6d6159877b03b.gd) — [versions/epsilon/art/previews/round-62-bandana-game/capture-trial-v6a.gd](../../versions/epsilon/art/previews/round-62-bandana-game/capture-trial-v6a.gd)
- [comparison-frames-v1.zip](../assets/c2/c23e2b08321f8fa3824cf3019f422c5e7585dac9316f4477a6a5fa26d0a8aa0e.zip) — [versions/epsilon/art/previews/round-62-bandana-game/comparison-frames-v1.zip](../../versions/epsilon/art/previews/round-62-bandana-game/comparison-frames-v1.zip)
- [comparison-frames-v2.zip](../assets/cb/cb017e2ad80e1b50c2cb0acede92b01ee4eb3438a6e576009f4e046adf6fdfa2.zip) — [versions/epsilon/art/previews/round-62-bandana-game/comparison-frames-v2.zip](../../versions/epsilon/art/previews/round-62-bandana-game/comparison-frames-v2.zip)
- [current-map-checks-v3.json](../assets/ce/ce7a3c2d1e4cdbce1e1cbb37c56cf2c052f328adba3e80b7c91cbfcb465ef832.json) — [versions/epsilon/art/previews/round-62-bandana-game/current-map-checks-v3.json](../../versions/epsilon/art/previews/round-62-bandana-game/current-map-checks-v3.json)
- [current-map-v3.log](../assets/a9/a99b03534b80aa3cec478d225cf2ed963bbf0779a6f918eb5dea5e97e20544c5.log) — [versions/epsilon/art/previews/round-62-bandana-game/current-map-v3.log](../../versions/epsilon/art/previews/round-62-bandana-game/current-map-v3.log)
- [encode-v2-native.log](../assets/26/26a87c78bbd6b50f4bcd39ef2f0b25b29329ec3f344d617bc1fc9708cdea32cf.log) — [versions/epsilon/art/previews/round-62-bandana-game/encode-v2-native.log](../../versions/epsilon/art/previews/round-62-bandana-game/encode-v2-native.log)
- [encode-v2.log](../assets/dd/ddaaeca352fa1e0beb3c36f61b61a1ad16c41ed68e318860db5e28b79c1bf741.txt) — [versions/epsilon/art/previews/round-62-bandana-game/encode-v2.log](../../versions/epsilon/art/previews/round-62-bandana-game/encode-v2.log)
- [engine-suite-v2.log](../assets/06/06d70d64697c4b34d7531eff34eb36e4275900015bc06476d3db69868cfbe3f2.log) — [versions/epsilon/art/previews/round-62-bandana-game/engine-suite-v2.log](../../versions/epsilon/art/previews/round-62-bandana-game/engine-suite-v2.log)
- [engine-suite-v3.log](../assets/49/49b03596496ec5ca5dd635e57fcd029efab1e0ccdfdf9e77961bd78aebe53ba9.log) — [versions/epsilon/art/previews/round-62-bandana-game/engine-suite-v3.log](../../versions/epsilon/art/previews/round-62-bandana-game/engine-suite-v3.log)
- [test_arena_motion_path.txt](../assets/3d/3d06bf9018c212c2b0d080f064510a8e1abd2de4497b960126230a62c91f897b.txt) — [versions/epsilon/art/previews/round-62-bandana-game/engine-validation-v2/test_arena_motion_path.txt](../../versions/epsilon/art/previews/round-62-bandana-game/engine-validation-v2/test_arena_motion_path.txt)
- [test_arena_motion_review.txt](../assets/ec/ece43b371ff749c5682c6dda09b33528755fd1287d8277b684150c2032b4a40d.txt) — [versions/epsilon/art/previews/round-62-bandana-game/engine-validation-v2/test_arena_motion_review.txt](../../versions/epsilon/art/previews/round-62-bandana-game/engine-validation-v2/test_arena_motion_review.txt)
- [test_arena_review.txt](../assets/84/8491b1d5c71923ad1ab67e2e2b27087bb794e7783ca088e50e129fb5d6be6bf4.txt) — [versions/epsilon/art/previews/round-62-bandana-game/engine-validation-v2/test_arena_review.txt](../../versions/epsilon/art/previews/round-62-bandana-game/engine-validation-v2/test_arena_review.txt)
- [test_arena_review_v2.txt](../assets/f4/f4b480769f95516f6f064548a8d2867ee7270e6c39e5465a01b0ee0393e1867a.txt) — [versions/epsilon/art/previews/round-62-bandana-game/engine-validation-v2/test_arena_review_v2.txt](../../versions/epsilon/art/previews/round-62-bandana-game/engine-validation-v2/test_arena_review_v2.txt)
- [test_arena_review_v3.txt](../assets/d0/d04203d7327b5372e586959f3aab22018caf31678a53e82a79765b1c1d70b48d.txt) — [versions/epsilon/art/previews/round-62-bandana-game/engine-validation-v2/test_arena_review_v3.txt](../../versions/epsilon/art/previews/round-62-bandana-game/engine-validation-v2/test_arena_review_v3.txt)
- [test_arena_review_v4.txt](../assets/3b/3b041f2c93868ca38c3ad2752000a91723e0842983293d3ece593fc42f1ab4f2.txt) — [versions/epsilon/art/previews/round-62-bandana-game/engine-validation-v2/test_arena_review_v4.txt](../../versions/epsilon/art/previews/round-62-bandana-game/engine-validation-v2/test_arena_review_v4.txt)
- [test_coordinated_head.txt](../assets/ce/ce72c31a20c6808ef9cab58443857fe28c16943c450aae4233879432185e017c.txt) — [versions/epsilon/art/previews/round-62-bandana-game/engine-validation-v2/test_coordinated_head.txt](../../versions/epsilon/art/previews/round-62-bandana-game/engine-validation-v2/test_coordinated_head.txt)
- [test_coordination.txt](../assets/ec/ec491cebbe6d9583b7729358d3f1a182ff8ac6bf01dd871fd0ec746c12e1b19d.txt) — [versions/epsilon/art/previews/round-62-bandana-game/engine-validation-v2/test_coordination.txt](../../versions/epsilon/art/previews/round-62-bandana-game/engine-validation-v2/test_coordination.txt)
- [test_directional_review.txt](../assets/26/267ac1e296bb8a788506dfc303b561e0919b94d9a4c1157654c1ca29fae0d667.txt) — [versions/epsilon/art/previews/round-62-bandana-game/engine-validation-v2/test_directional_review.txt](../../versions/epsilon/art/previews/round-62-bandana-game/engine-validation-v2/test_directional_review.txt)
- [test_food_library.txt](../assets/b5/b542b837acbaad4cc46b225a80b43c86c5cbca209c9404e3bf00b157d2a7515f.txt) — [versions/epsilon/art/previews/round-62-bandana-game/engine-validation-v2/test_food_library.txt](../../versions/epsilon/art/previews/round-62-bandana-game/engine-validation-v2/test_food_library.txt)
- [test_neck_shoulder.txt](../assets/84/84a751b59fcb6f5322cadd5d1d18277bb651070173674d1dea4498a2acd57b8f.txt) — [versions/epsilon/art/previews/round-62-bandana-game/engine-validation-v2/test_neck_shoulder.txt](../../versions/epsilon/art/previews/round-62-bandana-game/engine-validation-v2/test_neck_shoulder.txt)
- [test_reference_scene.txt](../assets/e7/e7ae8dacf94c4908a35f0fe16835bd329a8f43f7fff66f91a2d256e5d1aaf3a5.txt) — [versions/epsilon/art/previews/round-62-bandana-game/engine-validation-v2/test_reference_scene.txt](../../versions/epsilon/art/previews/round-62-bandana-game/engine-validation-v2/test_reference_scene.txt)
- [test_snake_approved_head.txt](../assets/ac/ac1b4f78e5d5e34f35637adee1f6d70a5971385c400c67b918ff12f0a8f9d327.txt) — [versions/epsilon/art/previews/round-62-bandana-game/engine-validation-v2/test_snake_approved_head.txt](../../versions/epsilon/art/previews/round-62-bandana-game/engine-validation-v2/test_snake_approved_head.txt)
- [test_snake_motion_path.txt](../assets/11/1105072474fe9bce51c96d18be5c0466303ac722a8a9ea8c434855321f61a02f.txt) — [versions/epsilon/art/previews/round-62-bandana-game/engine-validation-v2/test_snake_motion_path.txt](../../versions/epsilon/art/previews/round-62-bandana-game/engine-validation-v2/test_snake_motion_path.txt)
- [test_snake_rig.txt](../assets/4f/4f52d12ac158e8842506a9de15fd19a4c8360bd353265302eab66eb6249f6c25.txt) — [versions/epsilon/art/previews/round-62-bandana-game/engine-validation-v2/test_snake_rig.txt](../../versions/epsilon/art/previews/round-62-bandana-game/engine-validation-v2/test_snake_rig.txt)
- [test_snake_skin_cloth.txt](../assets/47/47a862bef943e3af2df5be09c664cb56be79e77a89271e9daa40a2a07e389c31.txt) — [versions/epsilon/art/previews/round-62-bandana-game/engine-validation-v2/test_snake_skin_cloth.txt](../../versions/epsilon/art/previews/round-62-bandana-game/engine-validation-v2/test_snake_skin_cloth.txt)
- [test_sprite_lab.txt](../assets/fb/fb49521b9f0218f1a11b31cfa055ef84509dec5b63a925cbf78029d6b4779ce2.txt) — [versions/epsilon/art/previews/round-62-bandana-game/engine-validation-v2/test_sprite_lab.txt](../../versions/epsilon/art/previews/round-62-bandana-game/engine-validation-v2/test_sprite_lab.txt)
- [test_web_review.txt](../assets/11/11d15205d7185f3dc570ae7a39f8cbc7760ce4aef6176d63e483d72760d90339.txt) — [versions/epsilon/art/previews/round-62-bandana-game/engine-validation-v2/test_web_review.txt](../../versions/epsilon/art/previews/round-62-bandana-game/engine-validation-v2/test_web_review.txt)
- [test_arena_motion_path.txt](../assets/48/48e5b297d3819e89b8843993ef917f0372e616477999062a18aee31c9c449567.txt) — [versions/epsilon/art/previews/round-62-bandana-game/engine-validation-v3/test_arena_motion_path.txt](../../versions/epsilon/art/previews/round-62-bandana-game/engine-validation-v3/test_arena_motion_path.txt)
- [test_arena_motion_review.txt](../assets/87/8773d2bd28bd8b10d8c64d1a8db4e46a89ecf79654a860512ed06c020a81ec03.txt) — [versions/epsilon/art/previews/round-62-bandana-game/engine-validation-v3/test_arena_motion_review.txt](../../versions/epsilon/art/previews/round-62-bandana-game/engine-validation-v3/test_arena_motion_review.txt)
- [test_arena_review.txt](../assets/51/51c4a65be9be2d72d18ceca6a2761effa2feb3904355611faf3d077f6881312d.txt) — [versions/epsilon/art/previews/round-62-bandana-game/engine-validation-v3/test_arena_review.txt](../../versions/epsilon/art/previews/round-62-bandana-game/engine-validation-v3/test_arena_review.txt)
- [test_arena_review_v2.txt](../assets/7a/7a38e05e7a945d9bba5eee251b3152a2f3eb0aa7e5bd4c828e5b798d75d7f531.txt) — [versions/epsilon/art/previews/round-62-bandana-game/engine-validation-v3/test_arena_review_v2.txt](../../versions/epsilon/art/previews/round-62-bandana-game/engine-validation-v3/test_arena_review_v2.txt)
- [test_arena_review_v3.txt](../assets/a6/a63fae99fd08ea5f6867bb9ae4777758f878ea6b598a9dbf9310b2292c8b41ca.txt) — [versions/epsilon/art/previews/round-62-bandana-game/engine-validation-v3/test_arena_review_v3.txt](../../versions/epsilon/art/previews/round-62-bandana-game/engine-validation-v3/test_arena_review_v3.txt)
- [test_arena_review_v4.txt](../assets/90/90aec9537ddeebeb3de69d262fc8324bfa6411aae68c3cf505036583a0528514.txt) — [versions/epsilon/art/previews/round-62-bandana-game/engine-validation-v3/test_arena_review_v4.txt](../../versions/epsilon/art/previews/round-62-bandana-game/engine-validation-v3/test_arena_review_v4.txt)
- [test_coordinated_head.txt](../assets/85/853e83c6899b5ca9db2a9a1d546865294463974891b6b1c07fd1df0e63854844.txt) — [versions/epsilon/art/previews/round-62-bandana-game/engine-validation-v3/test_coordinated_head.txt](../../versions/epsilon/art/previews/round-62-bandana-game/engine-validation-v3/test_coordinated_head.txt)
- [test_coordination.txt](../assets/d4/d44e97ef189a86156bf81b1940fc5ea39e0dbab3890bc70605d39024dca5707e.txt) — [versions/epsilon/art/previews/round-62-bandana-game/engine-validation-v3/test_coordination.txt](../../versions/epsilon/art/previews/round-62-bandana-game/engine-validation-v3/test_coordination.txt)
- [test_directional_review.txt](../assets/de/de91d1ced67d4f7c921979d9d9787cdd8bc2af5bff5a7268b3156f0586e50753.txt) — [versions/epsilon/art/previews/round-62-bandana-game/engine-validation-v3/test_directional_review.txt](../../versions/epsilon/art/previews/round-62-bandana-game/engine-validation-v3/test_directional_review.txt)
- [test_food_library.txt](../assets/9a/9a3942d34985993dea087796562f12202b5ff9bc61fbf3be6c2c5129159cad48.txt) — [versions/epsilon/art/previews/round-62-bandana-game/engine-validation-v3/test_food_library.txt](../../versions/epsilon/art/previews/round-62-bandana-game/engine-validation-v3/test_food_library.txt)
- [test_neck_shoulder.txt](../assets/58/586c64cc18e424830854b6433611d25799fc3973c6d817139409f6324ce69a76.txt) — [versions/epsilon/art/previews/round-62-bandana-game/engine-validation-v3/test_neck_shoulder.txt](../../versions/epsilon/art/previews/round-62-bandana-game/engine-validation-v3/test_neck_shoulder.txt)
- [test_reference_scene.txt](../assets/c9/c9d717a74a647149f50b1cefea4bf845e5794f910e830a6ea0079185774f758d.txt) — [versions/epsilon/art/previews/round-62-bandana-game/engine-validation-v3/test_reference_scene.txt](../../versions/epsilon/art/previews/round-62-bandana-game/engine-validation-v3/test_reference_scene.txt)
- [test_snake_approved_head.txt](../assets/f9/f9c37a58369cf20533bac6a1e3ed604d92bd46d08cdad84f680e74b121d4ab8c.txt) — [versions/epsilon/art/previews/round-62-bandana-game/engine-validation-v3/test_snake_approved_head.txt](../../versions/epsilon/art/previews/round-62-bandana-game/engine-validation-v3/test_snake_approved_head.txt)
- [test_snake_motion_path.txt](../assets/9d/9ddcee129c868c906f1e1a1469c052a910b0dcd8b71405f194b382cacbc0b3d0.txt) — [versions/epsilon/art/previews/round-62-bandana-game/engine-validation-v3/test_snake_motion_path.txt](../../versions/epsilon/art/previews/round-62-bandana-game/engine-validation-v3/test_snake_motion_path.txt)
- [test_snake_rig.txt](../assets/fe/fe35382943ce81a8ee48619a5c5245b501d84761dd26f93f0f6f1494e9f0e313.txt) — [versions/epsilon/art/previews/round-62-bandana-game/engine-validation-v3/test_snake_rig.txt](../../versions/epsilon/art/previews/round-62-bandana-game/engine-validation-v3/test_snake_rig.txt)
- [test_snake_skin_cloth.txt](../assets/34/348a16eb1eb08aa6ec82e5ba3d6d5245395e355ca4abf3461747d802c64fdb6a.txt) — [versions/epsilon/art/previews/round-62-bandana-game/engine-validation-v3/test_snake_skin_cloth.txt](../../versions/epsilon/art/previews/round-62-bandana-game/engine-validation-v3/test_snake_skin_cloth.txt)
- [test_sprite_lab.txt](../assets/c1/c15a708105d1c3e01b590ed5bec68a09cd065c07b7efa6319dc4ae442b4c4771.txt) — [versions/epsilon/art/previews/round-62-bandana-game/engine-validation-v3/test_sprite_lab.txt](../../versions/epsilon/art/previews/round-62-bandana-game/engine-validation-v3/test_sprite_lab.txt)
- [test_web_review.txt](../assets/6c/6c9a6b41f9e1b45b8bf2f9dfa654c1095477e1b2f6dbbef5dfc87978a71a2d2a.txt) — [versions/epsilon/art/previews/round-62-bandana-game/engine-validation-v3/test_web_review.txt](../../versions/epsilon/art/previews/round-62-bandana-game/engine-validation-v3/test_web_review.txt)
- [test_arena_motion_path.txt](../assets/4a/4afd360c27f2f1bd874199867fd045e564e5839eb6425bf97a52d0f88d6133f4.txt) — [versions/epsilon/art/previews/round-62-bandana-game/engine-validation/test_arena_motion_path.txt](../../versions/epsilon/art/previews/round-62-bandana-game/engine-validation/test_arena_motion_path.txt)
- [test_arena_motion_review.txt](../assets/48/48f451629f6ab07ca0387c36ea3ba9589b07e2256fb07da0f5aaea851cad9f79.txt) — [versions/epsilon/art/previews/round-62-bandana-game/engine-validation/test_arena_motion_review.txt](../../versions/epsilon/art/previews/round-62-bandana-game/engine-validation/test_arena_motion_review.txt)
- [test_arena_review.txt](../assets/f0/f08825052e7eadb6c7cc9840da51f4a0ff4f16848eff600aa1e1a991a748b739.txt) — [versions/epsilon/art/previews/round-62-bandana-game/engine-validation/test_arena_review.txt](../../versions/epsilon/art/previews/round-62-bandana-game/engine-validation/test_arena_review.txt)
- [test_arena_review_v2.txt](../assets/7b/7b04362c3825c5eac6fceb472d2a7de4cca7735e54a3ae188a3f00ca1bc1fff3.txt) — [versions/epsilon/art/previews/round-62-bandana-game/engine-validation/test_arena_review_v2.txt](../../versions/epsilon/art/previews/round-62-bandana-game/engine-validation/test_arena_review_v2.txt)
- [test_arena_review_v3.txt](../assets/9e/9e616812b2052e177b9becf4300f4710f3fdb90bcca15b076ce403c1ec68e0eb.txt) — [versions/epsilon/art/previews/round-62-bandana-game/engine-validation/test_arena_review_v3.txt](../../versions/epsilon/art/previews/round-62-bandana-game/engine-validation/test_arena_review_v3.txt)
- [test_arena_review_v4.txt](../assets/43/435f0d537c21214dc74a0996a60a66fca450d8d0fbcefc3665150979175e0c10.txt) — [versions/epsilon/art/previews/round-62-bandana-game/engine-validation/test_arena_review_v4.txt](../../versions/epsilon/art/previews/round-62-bandana-game/engine-validation/test_arena_review_v4.txt)
- [test_coordinated_head.txt](../assets/a6/a6803aced8e03775a73dc2966776a05af576df39bc400c1aeb95e56934b6e637.txt) — [versions/epsilon/art/previews/round-62-bandana-game/engine-validation/test_coordinated_head.txt](../../versions/epsilon/art/previews/round-62-bandana-game/engine-validation/test_coordinated_head.txt)
- [test_coordination.txt](../assets/e0/e0dc452f5a85872e36056e16347e2d9355450697f205311d86235a0a6dfb544b.txt) — [versions/epsilon/art/previews/round-62-bandana-game/engine-validation/test_coordination.txt](../../versions/epsilon/art/previews/round-62-bandana-game/engine-validation/test_coordination.txt)
- [test_directional_review.txt](../assets/b8/b8ba267073246a36e5f185827f078863fefbc72f6d95afe2f89e2d45708b2620.txt) — [versions/epsilon/art/previews/round-62-bandana-game/engine-validation/test_directional_review.txt](../../versions/epsilon/art/previews/round-62-bandana-game/engine-validation/test_directional_review.txt)
- [test_food_library.txt](../assets/6c/6cc218e1e1d3e0018e2fb3c57befbe3a28b533c8f98d17da44b7f37fb22951a6.txt) — [versions/epsilon/art/previews/round-62-bandana-game/engine-validation/test_food_library.txt](../../versions/epsilon/art/previews/round-62-bandana-game/engine-validation/test_food_library.txt)
- [test_neck_shoulder.txt](../assets/31/316dcdea9880e2bb5854b1c07aeeb281ef27bf6d03941cd196fcb4a55e26ae3c.txt) — [versions/epsilon/art/previews/round-62-bandana-game/engine-validation/test_neck_shoulder.txt](../../versions/epsilon/art/previews/round-62-bandana-game/engine-validation/test_neck_shoulder.txt)
- [test_reference_scene.txt](../assets/e2/e23e133f69263b9e357a4b929ad09525331117b65ecd0c5c39fed73454245ba6.txt) — [versions/epsilon/art/previews/round-62-bandana-game/engine-validation/test_reference_scene.txt](../../versions/epsilon/art/previews/round-62-bandana-game/engine-validation/test_reference_scene.txt)
- [test_snake_approved_head.txt](../assets/c8/c810cc41f5bf23e17b1bae5d760e28d07d50d6361906ee7cf3b838e8749c1d10.txt) — [versions/epsilon/art/previews/round-62-bandana-game/engine-validation/test_snake_approved_head.txt](../../versions/epsilon/art/previews/round-62-bandana-game/engine-validation/test_snake_approved_head.txt)
- [test_snake_motion_path.txt](../assets/3f/3fbf165fa0b4443b999e06b445fe5cf667b890a28e8eb8f6db7494d637ed5931.txt) — [versions/epsilon/art/previews/round-62-bandana-game/engine-validation/test_snake_motion_path.txt](../../versions/epsilon/art/previews/round-62-bandana-game/engine-validation/test_snake_motion_path.txt)
- [test_snake_rig.txt](../assets/b3/b3552c1ef6c96b758331a3b419ad301cc020f9c6b56f671ab51c1e7b7eb916e1.txt) — [versions/epsilon/art/previews/round-62-bandana-game/engine-validation/test_snake_rig.txt](../../versions/epsilon/art/previews/round-62-bandana-game/engine-validation/test_snake_rig.txt)
- [test_snake_skin_cloth.txt](../assets/a6/a6669a30da9a7b65eedc20887047d4a0d0286d90094994e0628402e822ec4183.txt) — [versions/epsilon/art/previews/round-62-bandana-game/engine-validation/test_snake_skin_cloth.txt](../../versions/epsilon/art/previews/round-62-bandana-game/engine-validation/test_snake_skin_cloth.txt)
- [test_sprite_lab.txt](../assets/9b/9b2c4ebf94eadb7f2e5f55e0782b854c0f48dfe99a413e3389db3585306273b8.txt) — [versions/epsilon/art/previews/round-62-bandana-game/engine-validation/test_sprite_lab.txt](../../versions/epsilon/art/previews/round-62-bandana-game/engine-validation/test_sprite_lab.txt)
- [test_web_review.txt](../assets/92/92d825f04149c36a8aa62137a197ed5becfba0a6ef9849f1f56d5f922f48c028.txt) — [versions/epsilon/art/previews/round-62-bandana-game/engine-validation/test_web_review.txt](../../versions/epsilon/art/previews/round-62-bandana-game/engine-validation/test_web_review.txt)
- [export-pack-v1.log](../assets/d3/d320215b050ef4907a8f92a6009a9832bd794431b7821dbf84a7a7fcc36e544a.log) — [versions/epsilon/art/previews/round-62-bandana-game/export-pack-v1.log](../../versions/epsilon/art/previews/round-62-bandana-game/export-pack-v1.log)
- [export-pack-v2.log](../assets/6a/6a2832713663a4063e40b0d96f8adf4d796aa6f3dda252e9da921cfed7f88eb3.log) — [versions/epsilon/art/previews/round-62-bandana-game/export-pack-v2.log](../../versions/epsilon/art/previews/round-62-bandana-game/export-pack-v2.log)
- [frame-archives-v1.json](../assets/92/9262635e8021cb6d1fd29d877cd1f57787ac04fa035af34137426a2e4953e9ac.json) — [versions/epsilon/art/previews/round-62-bandana-game/frame-archives-v1.json](../../versions/epsilon/art/previews/round-62-bandana-game/frame-archives-v1.json)
- [frame-archives-v2.json](../assets/37/376d6ca1124d4f64b51ae7c962a7d08cd07f3056c2a4a1100d904352a41ac55b.json) — [versions/epsilon/art/previews/round-62-bandana-game/frame-archives-v2.json](../../versions/epsilon/art/previews/round-62-bandana-game/frame-archives-v2.json)
- [interactive-startup-v1.txt](../assets/54/542e4fb8f7fa12853ab7c81c93f538bf1ed36d199d134424a49d3682ddf29bd2.txt) — [versions/epsilon/art/previews/round-62-bandana-game/interactive-startup-v1.txt](../../versions/epsilon/art/previews/round-62-bandana-game/interactive-startup-v1.txt)
- [native-frames-v1.zip](../assets/00/00b7471b2997731e721f5d7a4059102b6c075b2e6941888c5cf476a2592a4f90.zip) — [versions/epsilon/art/previews/round-62-bandana-game/native-frames-v1.zip](../../versions/epsilon/art/previews/round-62-bandana-game/native-frames-v1.zip)
- [native-frames-v2.zip](../assets/f9/f9b9ff281a8f4656c4c7ba1e125beba224af104d897516f3162f3e61c71fa4d3.zip) — [versions/epsilon/art/previews/round-62-bandana-game/native-frames-v2.zip](../../versions/epsilon/art/previews/round-62-bandana-game/native-frames-v2.zip)
- [pack-checks-v1.json](../assets/ec/ecd7cccc51499d1fb6b5cc36ee1e9edcc360d4a83092b6a784c5b7a7660ad35f.json) — [versions/epsilon/art/previews/round-62-bandana-game/pack-checks-v1.json](../../versions/epsilon/art/previews/round-62-bandana-game/pack-checks-v1.json) · [versions/epsilon/art/previews/round-62-bandana-game/pack-checks-v2.json](../../versions/epsilon/art/previews/round-62-bandana-game/pack-checks-v2.json)
- [pack-load-v1.log](../assets/96/9618dc8b1c44a5763615986e6f257725f2b1aa078d741c35ac05603834fc40db.log) — [versions/epsilon/art/previews/round-62-bandana-game/pack-load-v1.log](../../versions/epsilon/art/previews/round-62-bandana-game/pack-load-v1.log)
- [pack-load-v2.log](../assets/48/4894e73897db72abf5e6f875568a945aae908e3f7bd4f32d22018fc2745a21a5.log) — [versions/epsilon/art/previews/round-62-bandana-game/pack-load-v2.log](../../versions/epsilon/art/previews/round-62-bandana-game/pack-load-v2.log)
- [pack-probe-v2.gd](../assets/9a/9a7bff509c8bbe8d4eb74395d2a5aaaf45bcfd8a7d350b115e3eea78d7fd7fff.gd) — [versions/epsilon/art/previews/round-62-bandana-game/pack-probe-v2.gd](../../versions/epsilon/art/previews/round-62-bandana-game/pack-probe-v2.gd)
- [pack-probe.gd](../assets/e5/e5c1e3230b1e639e8e9feb99a4de84614f79c56e73e3518a722bcfc4e9b157f4.gd) — [versions/epsilon/art/previews/round-62-bandana-game/pack-probe.gd](../../versions/epsilon/art/previews/round-62-bandana-game/pack-probe.gd)
- [pack-reference-v1.log](../assets/77/775ea057e27082cd66d852490645196cb4c0a0a5367d898e0bbd75be77772467.log) — [versions/epsilon/art/previews/round-62-bandana-game/pack-reference-v1.log](../../versions/epsilon/art/previews/round-62-bandana-game/pack-reference-v1.log)
- [pack-reference-v2.log](../assets/cf/cfbdd46ae45245ddccf52ea95e37e15655c62bab4bb906b9152e478d1ba04d16.log) — [versions/epsilon/art/previews/round-62-bandana-game/pack-reference-v2.log](../../versions/epsilon/art/previews/round-62-bandana-game/pack-reference-v2.log)
- [pack-texture-reference-v1.json](../assets/40/40b2eaa1b2351ac84c780ec5a8d6a318df837bf01e1094ead8265148cc2e4d9d.json) — [versions/epsilon/art/previews/round-62-bandana-game/pack-texture-reference-v1.json](../../versions/epsilon/art/previews/round-62-bandana-game/pack-texture-reference-v1.json) · [versions/epsilon/art/previews/round-62-bandana-game/pack-texture-reference-v2.json](../../versions/epsilon/art/previews/round-62-bandana-game/pack-texture-reference-v2.json)
- [protected-charlie-v1.json](../assets/2e/2efb66adfa1a898071c60d81a98f2d841d09b14b915d3e849c7d66905a54caa0.json) — [versions/epsilon/art/previews/round-62-bandana-game/protected-charlie-v1.json](../../versions/epsilon/art/previews/round-62-bandana-game/protected-charlie-v1.json)
- [protected-charlie-v2.json](../assets/66/6637c7f7edb30e7751627081a772f4e623279458ffb14a87cee4c2bc5e7a47ba.json) — [versions/epsilon/art/previews/round-62-bandana-game/protected-charlie-v2.json](../../versions/epsilon/art/previews/round-62-bandana-game/protected-charlie-v2.json)
- [protected-charlie-v3.json](../assets/b8/b801c34d55831444355592e2fd902944063b3524bb7afae11d60d151d02895eb.json) — [versions/epsilon/art/previews/round-62-bandana-game/protected-charlie-v3.json](../../versions/epsilon/art/previews/round-62-bandana-game/protected-charlie-v3.json)
- [worker-capture-parse-v1.log](../assets/dd/dd48b2ec3ace7bcdb367a305782bc6912860c36ca1de33d7ade338754d0cbc92.log) — [versions/epsilon/art/previews/round-62-bandana-game/worker-capture-parse-v1.log](../../versions/epsilon/art/previews/round-62-bandana-game/worker-capture-parse-v1.log)
- [worker-film-raster-v1.json](../assets/2c/2cf4fe6703011755e66cdffe24846e74fb5231336a4f9412db390623a59749b4.json) — [versions/epsilon/art/previews/round-62-bandana-game/worker-film-raster-v1.json](../../versions/epsilon/art/previews/round-62-bandana-game/worker-film-raster-v1.json)
- [worker-film-raster-v2.json](../assets/e4/e451369f207768a784511d46baea88835639d620e3cd1f7b98d6b414dfe8c9e7.json) — [versions/epsilon/art/previews/round-62-bandana-game/worker-film-raster-v2.json](../../versions/epsilon/art/previews/round-62-bandana-game/worker-film-raster-v2.json)
- [worker-geometry-v1.json](../assets/6a/6a221c20f699d3a1d35a27a47d7261fab22f40a181822ab703e06f2551045312.json) — [versions/epsilon/art/previews/round-62-bandana-game/worker-geometry-v1.json](../../versions/epsilon/art/previews/round-62-bandana-game/worker-geometry-v1.json)
- [worker-geometry-v1.log](../assets/b6/b6ad720b5d575e11032613abd8f7784d89e182f9028a561b17a6e9b301a3cff2.log) — [versions/epsilon/art/previews/round-62-bandana-game/worker-geometry-v1.log](../../versions/epsilon/art/previews/round-62-bandana-game/worker-geometry-v1.log)
- [worker-geometry-v2.json](../assets/19/190aee5898412065836133aa4c28cc312fc2ab7958258dc238da3bb6f2e0a700.json) — [versions/epsilon/art/previews/round-62-bandana-game/worker-geometry-v2.json](../../versions/epsilon/art/previews/round-62-bandana-game/worker-geometry-v2.json)
- [worker-geometry-v2.log](../assets/78/7890c144347653535dea1d5044699333b921055db98552f368de90bca5b6a141.log) — [versions/epsilon/art/previews/round-62-bandana-game/worker-geometry-v2.log](../../versions/epsilon/art/previews/round-62-bandana-game/worker-geometry-v2.log) · [versions/epsilon/art/previews/round-62-bandana-game/worker-geometry-v3.log](../../versions/epsilon/art/previews/round-62-bandana-game/worker-geometry-v3.log)
- [worker-geometry-v3.json](../assets/75/753ad1595b24c467a5814a5175154c5804bf6486441d0e80ee2609eca92821a0.json) — [versions/epsilon/art/previews/round-62-bandana-game/worker-geometry-v3.json](../../versions/epsilon/art/previews/round-62-bandana-game/worker-geometry-v3.json)
- [worker-independent-review-v1.txt](../assets/22/2298fe753b30fb5b862bd91c4eba9a44feb8018a1e25c39bb78e9ff9c427e21a.txt) — [versions/epsilon/art/previews/round-62-bandana-game/worker-independent-review-v1.txt](../../versions/epsilon/art/previews/round-62-bandana-game/worker-independent-review-v1.txt)
- [worker-native-v1.json](../assets/92/92b05ef54e43f98e845cdf2e9f6b5acdad8d5b9d2c2c593b5a9bb34103d3e647.json) — [versions/epsilon/art/previews/round-62-bandana-game/worker-native-v1.json](../../versions/epsilon/art/previews/round-62-bandana-game/worker-native-v1.json)
- [worker-native-v1.log](../assets/f8/f8ba5f1566cb2a4248811089e48dd7eacb38ce2fa876555c8ac9ed17a90acccd.log) — [versions/epsilon/art/previews/round-62-bandana-game/worker-native-v1.log](../../versions/epsilon/art/previews/round-62-bandana-game/worker-native-v1.log)
- [worker-native-v2.json](../assets/5b/5b1387207f098e951f4ba814eb80aadf06e41e62978ad04e44e26083cdd3d8a2.json) — [versions/epsilon/art/previews/round-62-bandana-game/worker-native-v2.json](../../versions/epsilon/art/previews/round-62-bandana-game/worker-native-v2.json)
- [worker-native-v2.log](../assets/23/23cab66cddc5a9cc84d795005fa7f127f6272f85fd60fc0f31b43f77d05a9ae4.log) — [versions/epsilon/art/previews/round-62-bandana-game/worker-native-v2.log](../../versions/epsilon/art/previews/round-62-bandana-game/worker-native-v2.log)
- [worker-source-fingerprints-v1.json](../assets/40/402ec199978cf3a4e7b9873425a5fde7183738d60fc06afd41388f0fe4ff4ff0.json) — [versions/epsilon/art/previews/round-62-bandana-game/worker-source-fingerprints-v1.json](../../versions/epsilon/art/previews/round-62-bandana-game/worker-source-fingerprints-v1.json)
- [prompt-assembled-v1.txt](../assets/21/21d0c0d001bf6d504a0307ffe80f429e9bbd3f53c9619a9d0a2582cfd89734c3.txt) — [versions/epsilon/art/source/round-61-bandana-study/prompt-assembled-v1.txt](../../versions/epsilon/art/source/round-61-bandana-study/prompt-assembled-v1.txt)
- [prompt-assembled-v2.txt](../assets/f1/f1b8ffd0af500a05a8535d5e51c14d3ecec6caeffe00df00a84998148d7a5013.txt) — [versions/epsilon/art/source/round-61-bandana-study/prompt-assembled-v2.txt](../../versions/epsilon/art/source/round-61-bandana-study/prompt-assembled-v2.txt)
- [source-art-v1.json](../assets/3e/3e806bd88cfe56b097b8f6db82eb37105c7fccc37c8c6beca9d0f4e1b2a0b08d.json) — [versions/epsilon/art/source/round-62-bandana-game/source-art-v1.json](../../versions/epsilon/art/source/round-62-bandana-game/source-art-v1.json)
- [export_presets.cfg](../assets/14/141419ca9b5fbf4d84691615018cc37d14a377f55d01b00a2bcdc5669030350c.cfg) — [versions/epsilon/export_presets.cfg](../../versions/epsilon/export_presets.cfg)
- [head_led_bandana.gd](../assets/42/426091205d14186de62af98fede3c4ebfeaec5e4dc2a2ce6cce93ceaf25a67ca.gd) — [versions/epsilon/presentation/charlie2d/head_led_bandana.gd](../../versions/epsilon/presentation/charlie2d/head_led_bandana.gd)
- [head_led_bandana_assembled_layout.gd](../assets/a4/a4a3cbb9658b60332eea1baf8b06857af48f9d73ce6b132201051f0c1c891e1c.gd) — [versions/epsilon/presentation/charlie2d/head_led_bandana_assembled_layout.gd](../../versions/epsilon/presentation/charlie2d/head_led_bandana_assembled_layout.gd)
- [head_led_palette.gdshader](../assets/0e/0e45a5ced252ce64ce5801867f789f407853ec24e0651baa68e94444097157e4.gdshader) — [versions/epsilon/presentation/charlie2d/head_led_palette.gdshader](../../versions/epsilon/presentation/charlie2d/head_led_palette.gdshader)
- [head_led_rig.gd](../assets/48/48995e5b85cd7832a4db68f91c519690ff4cee84e557a8f3d057f9d6fa2b6d9a.gd) — [versions/epsilon/presentation/charlie2d/head_led_rig.gd](../../versions/epsilon/presentation/charlie2d/head_led_rig.gd)
- [head_led_skin.gdshader](../assets/1f/1f2841ac9aaf9081b7356b8a9261a09bd73be10ceb91accf6461c0f34970d56c.gdshader) — [versions/epsilon/presentation/charlie2d/head_led_skin.gdshader](../../versions/epsilon/presentation/charlie2d/head_led_skin.gdshader)
- [map_shadow.gd](../assets/9e/9e18eba44e036e2d654bddd1d0ad7fae08e4b02c7458d6e1c19b5d32d1563b8d.gd) — [versions/epsilon/presentation/charlie2d/map_shadow.gd](../../versions/epsilon/presentation/charlie2d/map_shadow.gd)
- [whole_snake_outline.gdshader](../assets/55/55f84ab0570ffc275a74e88a9dbe3a4f0cc6e1df445aaf2a159848d747d09e2d.gdshader) — [versions/epsilon/presentation/charlie2d/whole_snake_outline.gdshader](../../versions/epsilon/presentation/charlie2d/whole_snake_outline.gdshader)
- [charlie_map_arena.gd](../assets/ff/ffad5f5339db4c0ce704b329dc4bb6a7803a3925f6d5773cbf33a2220976a0d2.gd) — [versions/epsilon/presentation/charlie_map_arena.gd](../../versions/epsilon/presentation/charlie_map_arena.gd)
- [charlie_map_review.gd](../assets/5d/5de05d11d4cd0458ddc13916ddf2d22e85e80e9c8b628335e68d7baa95fd705a.gd) — [versions/epsilon/presentation/charlie_map_review.gd](../../versions/epsilon/presentation/charlie_map_review.gd)
- [capture_bandana_assembled.gd](../assets/42/426cc8cb35d7d5c05cba7ec1f1925c7459965c281e4c339dde7cc9c81ded3c31.gd) — [versions/epsilon/tests/capture_bandana_assembled.gd](../../versions/epsilon/tests/capture_bandana_assembled.gd)
- [capture_bandana_directional.gd](../assets/c0/c0a08e755bd79628d2ce3d97f0d2062b8a2f9d6a21f7058d8cd0f02f4e5135f1.gd) — [versions/epsilon/tests/capture_bandana_directional.gd](../../versions/epsilon/tests/capture_bandana_directional.gd)
- [test_bandana_assembled.gd](../assets/d1/d145a67daf8e7a87fd32b642336e6220beb3196c34e3a3e7dfc43b83c45bcdc5.gd) — [versions/epsilon/tests/test_bandana_assembled.gd](../../versions/epsilon/tests/test_bandana_assembled.gd)
- [test_bandana_directional.gd](../assets/1d/1dde6a51e29e93d60ee6f286bbb0a0dd94ef4b4e81be685bfd7403c45887da24.gd) — [versions/epsilon/tests/test_bandana_directional.gd](../../versions/epsilon/tests/test_bandana_directional.gd)
- [pack_bandana_assembled.gd](../assets/5f/5f7d521fa18dc631f1bdf71627981fc9fe98dd249f6f914d92669ce4d309a47f.gd) — [versions/epsilon/tools/pack_bandana_assembled.gd](../../versions/epsilon/tools/pack_bandana_assembled.gd)

## Related documentation

- [Actual in-game opposite-turn clip](../../versions/epsilon/art/previews/round-62-bandana-game/bandana-in-game-turns-v2.mp4)
- [Current map with detail view](../../versions/epsilon/art/previews/round-62-bandana-game/current-map-detail-v3.png)
- [Native evidence, sources and limits](../../versions/epsilon/art/previews/round-62-bandana-game/README.md)

## Archive record

156 source files, 152 distinct file contents. [Entry metadata](../entries/r24-38-bandana-in-game-v6.json) · [Snapshot hashes and provenance](../index.json)
