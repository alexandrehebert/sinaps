# Charlie wears a bandana attached to one consistent neck side

[Main changelog](../../CHANGELOG.md) · [History guide](../README.md) · [Previous change](r24-27-charlie-driven-tail-v1.md) · [Next change](r24-29-charlie-bandana-triangle-v2.md)

Add new red cloth artwork and a map toggle; fit the wrap and knot continuously to the flexible neck without switching sides at head-frame changes.

Status: rejected. Change date: 2026-11-29.

Files first archived on 2026-11-29. This page displays immutable snapshots; source links open working files.

## What changed

Alexandre rejected this appearance: the cloth looked unlike the reference pixel style/outline and lacked the broad triangular front flap. The stable attachment was retained for the artwork-based v2 revision; this entry preserves the rejected v1 bytes and evidence.

The map starts with the garment enabled. Bandana · B toggles it and preserves the choice across Arena/replay mode changes. The cloth samples the actual flexible neck 25 native pixels behind the skull, uses the same lift/taper/width modulation and keeps the knot on one negative local normal side. Eleven cross sections fit a 9px wrap; both sewn ends share the knot root. Strong screen-down gravity prevents zero-vector flips, full-angle knot rotation is periodic, and fixed body/cloth/head ordering gives real alpha occlusion. There are no head-frame offsets, mirrors, side switches or cloth clocks.

The built-in image-generation tool produced one transparent four-part cloth sheet. Its exact prompt and original PNG are retained. A Godot exporter crops measured gutters and calibrates the wrap, knot and two ends using nearest sampling. All earlier artwork and directional masters remain intact. The new path-based garment applies to the current head-only flexible-neck renderer; older assembled directional masters remain historical evidence.

Attachment verification passes 1,611,398 checks over 24,052 poses, including all 31 actual selected-head boundaries, three map routes, five lengths, 0/6/12px lift, dense turn-entry/exit neighborhoods, scripted growth, pause/seek/toggle and wrapper signal/mode recreation. Measured center and knot errors are zero. The maximum vertex change across a tiny head-frame boundary pair is 0.00013648px. Native macOS Godot 4.6.3 Compatibility/M1 Pro checks cover 16 paired headings, three paired turns, short/long poses, exact pause and exact toggle restoration. Independent source and native visual review found no attachment or face-occlusion blocker; artistic approval remains open.

Independent actual-surface verification checks 343,200 cloth triangles across 6,600 poses: zero reversed or degenerate triangles, minimum signed double area 0.11071462 px². It covers 16 headings × 5 lengths × 3 lifts and dense collar-turn neighborhoods, inspecting actual mesh vertices/indices after the final loader change.

All 18 required engine suites and the 495-pose map regression pass. The final isolated exported resourcepack loads all four cloth textures, moves the garment and preserves its toggle. Earlier package probes exposed the existing missing whole-snake outline shader; explicit includes now cover it and cloth images, using the established raw/imported texture loader. Final loader changes preserve the atlas PNG byte-for-byte and all three map garment regions exactly. Whole-map image differences come from concurrent tail-motion work, preserved outside this task. Local ownership scopes were narrowed to actual owned rig/bandana paths and extended to the export preset before its edit; original baseline hashes were retained.

The six-second 24fps native turn movie retains the 48px grid and744×764 map crop. All 144 source PNG frames are CRC/SHA256 archived; H264 dimensions, duration and decoded proof pass. Seventy protected original head/source/path/profile states match the starting baseline. Native and packaged-resource checks do not establish artistic approval, arbitrary playable steering/collision, feeding, browser/WebGL or phone acceptance. No commit, push, deployment or external message was performed.

## Verification

PASS component/native/package checks: 24,052 attachment poses and 31 boundaries, zero root error;18 required suites;495 map poses;16 native headings and paired turns, exact pause/toggle; isolated final pack; pixel-identical loader garment;144 archived frames and verified 6-second H264. Earlier package failures retained and fixed. Art approval, gameplay and Web/phone remain open. Final history/factory gate recorded in delivery response.

```sh
epsilon/tools/godot.sh --headless --path epsilon --script res://tools/pack_charlie_bandana.gd
epsilon/tools/godot.sh --headless --path epsilon --editor --import
epsilon/tools/godot.sh --headless --path epsilon --script res://tests/test_charlie_bandana.gd --log-file /Users/axoune/Projects/axoon/sinaps/epsilon/art/previews/round-57-charlie-bandana/attachment-checks-worker-v2.log -- --revision=worker-v2
epsilon/tools/godot.sh --path epsilon --script res://tests/capture_charlie_bandana.gd -- --revision=v1 --record
epsilon/tools/godot.sh --path epsilon --script res://tests/capture_charlie_bandana.gd -- --revision=v2
SINAPS_CHECK_REPORT_DIR=epsilon/art/previews/round-57-charlie-bandana/engine-validation epsilon/tools/check_godot.sh
epsilon/tools/godot.sh --headless --path epsilon --script res://art/previews/round-57-charlie-bandana/map-integration-check.gd -- --revision=bandana-v1
epsilon/tools/godot.sh --headless --path epsilon --export-pack "Web proof" /tmp/sinaps-charlie-bandana-v3.pck (earlier v1/v2 omitted shader; logs retained)
epsilon/tools/godot.sh --headless --path /tmp/sinaps-bandana-pack-probe --quit-after 300 --script res://probe.gd (final pack passes)
epsilon/tools/godot.sh --headless --path epsilon --script res://art/previews/round-57-charlie-bandana/compare-loader.gd
python3 epsilon/art/previews/round-57-charlie-bandana/archive-frames.py
swift -module-cache-path /tmp/sinaps-bandana-v1-swift-cache epsilon/tools/encode_coordination_video.swift /tmp/sinaps-charlie-bandana-v1 epsilon/art/previews/round-57-charlie-bandana/bandana-turns-v1.mp4 24
Python SHA256 comparison of70protected head/source/path/profile states against original baseline
epsilon/tools/godot.sh --headless --path epsilon --script res://art/previews/round-57-charlie-bandana/check-bandana-triangles-v1.gd
python3 history/tools/history.py build
python3 tools/factory.py verify --session charlie-bandana-v1
```

## Videos

### bandana-turns-v1.mp4

<video controls preload="metadata" src="../assets/16/16271f9812852e6e7adcdf3a504183d704db61881fbf1a54136cbcddc1fe2edc.mp4" poster="../assets/72/72e16705c251ed66230fa5ac8d077995bc171c54a74d37fff2630caf0f736eee.png"></video>

[Open video](../assets/16/16271f9812852e6e7adcdf3a504183d704db61881fbf1a54136cbcddc1fe2edc.mp4)

Live source: [versions/epsilon/art/previews/round-57-charlie-bandana/bandana-turns-v1.mp4](../../versions/epsilon/art/previews/round-57-charlie-bandana/bandana-turns-v1.mp4)

## Images and artwork

### end-long.png

![end-long.png](../assets/20/20155a0e9a8fad171228613744dba23f0477a0c148daa4397aaaf8d70f13796e.png)

Live source: [versions/epsilon/art/exports/charlie-bandana-v1/end-long.png](../../versions/epsilon/art/exports/charlie-bandana-v1/end-long.png)

### end-short.png

![end-short.png](../assets/16/16572e4f8e41f88b1273421f2a918a98ab292c163eebfb3d1f3e6605407e35e7.png)

Live source: [versions/epsilon/art/exports/charlie-bandana-v1/end-short.png](../../versions/epsilon/art/exports/charlie-bandana-v1/end-short.png)

### knot.png

![knot.png](../assets/4f/4f398caac136ac4ec2d01b1fd115eec8db5e5e65024afb7a44abed202fa04ac2.png)

Live source: [versions/epsilon/art/exports/charlie-bandana-v1/knot.png](../../versions/epsilon/art/exports/charlie-bandana-v1/knot.png)

### wrap.png

![wrap.png](../assets/a6/a69e2c4a24d105b3525d80980e70282615bd48853bebc0b4bd99847697c51dab.png)

Live source: [versions/epsilon/art/exports/charlie-bandana-v1/wrap.png](../../versions/epsilon/art/exports/charlie-bandana-v1/wrap.png)

### bandana-turns-v1.proof.png

![bandana-turns-v1.proof.png](../assets/72/72e16705c251ed66230fa5ac8d077995bc171c54a74d37fff2630caf0f736eee.png)

Live source: [versions/epsilon/art/previews/round-57-charlie-bandana/bandana-turns-v1.proof.png](../../versions/epsilon/art/previews/round-57-charlie-bandana/bandana-turns-v1.proof.png)

### desktop-bandana-control-v1.png

![desktop-bandana-control-v1.png](../assets/68/68f209be3b43ec51a2d04e6d4990f43c5170666392991cf25facd66f068183c7.png)

Live source: [versions/epsilon/art/previews/round-57-charlie-bandana/desktop-bandana-control-v1.png](../../versions/epsilon/art/previews/round-57-charlie-bandana/desktop-bandana-control-v1.png)

### desktop-bandana-control-v2.png

![desktop-bandana-control-v2.png](../assets/ba/ba495af6de54586b424b196a31bbf90fde0efdf69a35525862da604b48d2402d.png)

Live source: [versions/epsilon/art/previews/round-57-charlie-bandana/desktop-bandana-control-v2.png](../../versions/epsilon/art/previews/round-57-charlie-bandana/desktop-bandana-control-v2.png)

### headings-dressed-above-bare-v1.png

![headings-dressed-above-bare-v1.png](../assets/12/129f3d6ab36ba2dc55e9b22a5c1f584662d928bc4d2019e5c3cacb036879de48.png)

Live source: [versions/epsilon/art/previews/round-57-charlie-bandana/headings-dressed-above-bare-v1.png](../../versions/epsilon/art/previews/round-57-charlie-bandana/headings-dressed-above-bare-v1.png) · [versions/epsilon/art/previews/round-57-charlie-bandana/headings-dressed-above-bare-v2.png](../../versions/epsilon/art/previews/round-57-charlie-bandana/headings-dressed-above-bare-v2.png)

### map-route-0-bare-v1.png

![map-route-0-bare-v1.png](../assets/63/63c1d85328444186937543807f00e1ca908b020dbec269c0a4e03b9b6bdbf298.png)

Live source: [versions/epsilon/art/previews/round-57-charlie-bandana/map-route-0-bare-v1.png](../../versions/epsilon/art/previews/round-57-charlie-bandana/map-route-0-bare-v1.png)

### map-route-0-bare-v2.png

![map-route-0-bare-v2.png](../assets/70/7085298d8de369c025477d15a128694d5290c451f0a41a85073fabe3b745feb1.png)

Live source: [versions/epsilon/art/previews/round-57-charlie-bandana/map-route-0-bare-v2.png](../../versions/epsilon/art/previews/round-57-charlie-bandana/map-route-0-bare-v2.png)

### map-route-0-dressed-v1.png

![map-route-0-dressed-v1.png](../assets/36/368ebc54d798f04605664bd515c19f622a0b048992b8c6b63c49832a8ad9f590.png)

Live source: [versions/epsilon/art/previews/round-57-charlie-bandana/map-route-0-dressed-v1.png](../../versions/epsilon/art/previews/round-57-charlie-bandana/map-route-0-dressed-v1.png)

### map-route-0-dressed-v2.png

![map-route-0-dressed-v2.png](../assets/bd/bd8c41f509308612e91d155a5b35bf619c20e2616ea94d9776d2ffd576147f6d.png)

Live source: [versions/epsilon/art/previews/round-57-charlie-bandana/map-route-0-dressed-v2.png](../../versions/epsilon/art/previews/round-57-charlie-bandana/map-route-0-dressed-v2.png)

### map-route-1-bare-v1.png

![map-route-1-bare-v1.png](../assets/43/4376ea30b29c5c4bc59dd9dcc3124f743403ce3858896441399f004265af47c2.png)

Live source: [versions/epsilon/art/previews/round-57-charlie-bandana/map-route-1-bare-v1.png](../../versions/epsilon/art/previews/round-57-charlie-bandana/map-route-1-bare-v1.png)

### map-route-1-bare-v2.png

![map-route-1-bare-v2.png](../assets/58/586f63a7aaaf03ecb0a4749785fe06642a48d4bfc339f84f3b4b33ff719b15f0.png)

Live source: [versions/epsilon/art/previews/round-57-charlie-bandana/map-route-1-bare-v2.png](../../versions/epsilon/art/previews/round-57-charlie-bandana/map-route-1-bare-v2.png)

### map-route-1-dressed-v1.png

![map-route-1-dressed-v1.png](../assets/b0/b0b445ae2524ceb57df13716a2842914cdd83fc6f127458ef53955c661ec7c1e.png)

Live source: [versions/epsilon/art/previews/round-57-charlie-bandana/map-route-1-dressed-v1.png](../../versions/epsilon/art/previews/round-57-charlie-bandana/map-route-1-dressed-v1.png)

### map-route-1-dressed-v2.png

![map-route-1-dressed-v2.png](../assets/cb/cbef1200d87c9d61fbfc29f3fed53e9c42be397a93dd26e5acfe92baefd3cbb0.png)

Live source: [versions/epsilon/art/previews/round-57-charlie-bandana/map-route-1-dressed-v2.png](../../versions/epsilon/art/previews/round-57-charlie-bandana/map-route-1-dressed-v2.png)

### map-route-2-bare-v1.png

![map-route-2-bare-v1.png](../assets/e5/e5f08331f324f838d1de58bea1ca649cf8a2273b2f1d9b8e4e82fb22a156a35d.png)

Live source: [versions/epsilon/art/previews/round-57-charlie-bandana/map-route-2-bare-v1.png](../../versions/epsilon/art/previews/round-57-charlie-bandana/map-route-2-bare-v1.png)

### map-route-2-bare-v2.png

![map-route-2-bare-v2.png](../assets/c6/c6063f86b3da7d127f1abf92f36622d5742cbdeb2bd07193e8bfacc6c7dff280.png)

Live source: [versions/epsilon/art/previews/round-57-charlie-bandana/map-route-2-bare-v2.png](../../versions/epsilon/art/previews/round-57-charlie-bandana/map-route-2-bare-v2.png)

### map-route-2-dressed-v1.png

![map-route-2-dressed-v1.png](../assets/a8/a8c580bfa768d5c9c488a5719bd78e9eb5bbade150e8d9e2762a70a0d8b8b8d9.png)

Live source: [versions/epsilon/art/previews/round-57-charlie-bandana/map-route-2-dressed-v1.png](../../versions/epsilon/art/previews/round-57-charlie-bandana/map-route-2-dressed-v1.png)

### map-route-2-dressed-v2.png

![map-route-2-dressed-v2.png](../assets/c2/c2293b3b24cf295f1f56b71ae76462991173b3fc18b2d3931fa9a570887d7f22.png)

Live source: [versions/epsilon/art/previews/round-57-charlie-bandana/map-route-2-dressed-v2.png](../../versions/epsilon/art/previews/round-57-charlie-bandana/map-route-2-dressed-v2.png)

### map-tight-length-1-v1.png

![map-tight-length-1-v1.png](../assets/f4/f446782248f080a20c57b0f9a3b84c940245b9847ddd7c0777452e916a0034c0.png)

Live source: [versions/epsilon/art/previews/round-57-charlie-bandana/map-tight-length-1-v1.png](../../versions/epsilon/art/previews/round-57-charlie-bandana/map-tight-length-1-v1.png)

### map-tight-length-1-v2.png

![map-tight-length-1-v2.png](../assets/6f/6f25ec5a1ab85051ad910fdd21acbd70ae315fffbff817bc4c3a1d3e98f1fb16.png)

Live source: [versions/epsilon/art/previews/round-57-charlie-bandana/map-tight-length-1-v2.png](../../versions/epsilon/art/previews/round-57-charlie-bandana/map-tight-length-1-v2.png)

### map-tight-length-10-v1.png

![map-tight-length-10-v1.png](../assets/df/dfd1188936c9394ce8e8d90198ea06e2ed6c6113264d3ff6938014e1a4eb7872.png)

Live source: [versions/epsilon/art/previews/round-57-charlie-bandana/map-tight-length-10-v1.png](../../versions/epsilon/art/previews/round-57-charlie-bandana/map-tight-length-10-v1.png)

### map-tight-length-10-v2.png

![map-tight-length-10-v2.png](../assets/72/721b7f636bfa847fa970c25d1b50db54d4997513c22c7b3ce11ea651bb8a0802.png)

Live source: [versions/epsilon/art/previews/round-57-charlie-bandana/map-tight-length-10-v2.png](../../versions/epsilon/art/previews/round-57-charlie-bandana/map-tight-length-10-v2.png)

### map-tight-length-2-v1.png

![map-tight-length-2-v1.png](../assets/1b/1bc034ed6f998a6c03a233590a37dec60fd9f0b49ff3cbbd591c90d79e4cf61d.png)

Live source: [versions/epsilon/art/previews/round-57-charlie-bandana/map-tight-length-2-v1.png](../../versions/epsilon/art/previews/round-57-charlie-bandana/map-tight-length-2-v1.png)

### map-tight-length-2-v2.png

![map-tight-length-2-v2.png](../assets/96/9679340380950a28edf12346c773e7df02a90dc70304f7e17693ba41f79c1f29.png)

Live source: [versions/epsilon/art/previews/round-57-charlie-bandana/map-tight-length-2-v2.png](../../versions/epsilon/art/previews/round-57-charlie-bandana/map-tight-length-2-v2.png)

### map-tight-length-6-v1.png

![map-tight-length-6-v1.png](../assets/7d/7d3b84e08054fa929a364beadad5c39cb99023612dd039119cefbfe3bc8320e5.png)

Live source: [versions/epsilon/art/previews/round-57-charlie-bandana/map-tight-length-6-v1.png](../../versions/epsilon/art/previews/round-57-charlie-bandana/map-tight-length-6-v1.png)

### map-tight-length-6-v2.png

![map-tight-length-6-v2.png](../assets/67/67f52edd998344f5cd348e4e1eef34e92a1655322520b78ce6aa45b85a22ab71.png)

Live source: [versions/epsilon/art/previews/round-57-charlie-bandana/map-tight-length-6-v2.png](../../versions/epsilon/art/previews/round-57-charlie-bandana/map-tight-length-6-v2.png)

### cloth-components-v1.png

![cloth-components-v1.png](../assets/72/7220ae9728ba86e1abd87f2f27c43bc603c352d125636a796d40f6144d7d095b.png)

Live source: [versions/epsilon/art/source/round-57-bandana/cloth-components-v1.png](../../versions/epsilon/art/source/round-57-bandana/cloth-components-v1.png)

## Sources, prompts and reports

- [ART-DIRECTION.md](../assets/16/162aee2773a5308b6d1cdc6daa2246125775e07350ac8f50b9d473560141426d.md.txt) — [versions/epsilon/ART-DIRECTION.md](../../versions/epsilon/ART-DIRECTION.md)
- [COORDINATION.md](../assets/a8/a8cb143133e6a87dee2829440d3f736a640932c572411496862e9e39b0531fa8.md.txt) — [versions/epsilon/COORDINATION.md](../../versions/epsilon/COORDINATION.md)
- [PLAN.md](../assets/3a/3a9785bbb5fe0023484f4693e015b74e851b25cfa5d0f303a097039f9262a464.md.txt) — [versions/epsilon/PLAN.md](../../versions/epsilon/PLAN.md)
- [PRODUCTION.md](../assets/cc/cc1339e60cd7c84ec8bd6885658c5dd1880ca1f927d57b9412d4f2d244a01ebb.md.txt) — [versions/epsilon/PRODUCTION.md](../../versions/epsilon/PRODUCTION.md)
- [README.md](../assets/61/610ca70c40f65c0cb56e2c6407a6792fce830d5a3c6a0667d49516e71249ad38.md.txt) — [versions/epsilon/README.md](../../versions/epsilon/README.md)
- [manifest.json](../assets/3a/3abac2eeebc9f43ac8c0cd954ac5d14138fc414c814a7a77c0436bdd9f855b9e.json) — [versions/epsilon/art/exports/charlie-bandana-v1/manifest.json](../../versions/epsilon/art/exports/charlie-bandana-v1/manifest.json)
- [README.md](../assets/49/49e42a77c7d2ed09642e394853e2bc16f72b9e119fc9eda6a8588f2ceb9f6883.md.txt) — [versions/epsilon/art/previews/round-57-charlie-bandana/README.md](../../versions/epsilon/art/previews/round-57-charlie-bandana/README.md)
- [actual-mesh-triangles-v1.json](../assets/65/65069d0875d0133c279633b6b5f0b410af675418de586a0bee4497e21739b245.json) — [versions/epsilon/art/previews/round-57-charlie-bandana/actual-mesh-triangles-v1.json](../../versions/epsilon/art/previews/round-57-charlie-bandana/actual-mesh-triangles-v1.json)
- [actual-mesh-triangles-v1.log](../assets/00/00cbfd4f0a2c2963732d5c0fe4c5b201b130e3f8de0223e4183735f4ad138597.log) — [versions/epsilon/art/previews/round-57-charlie-bandana/actual-mesh-triangles-v1.log](../../versions/epsilon/art/previews/round-57-charlie-bandana/actual-mesh-triangles-v1.log)
- [archive-frames.py](../assets/6c/6cb8a5f2c7b24cbd279c799bc177c679108b0f9a9b4c1720e2ef81a9bed03226.py) — [versions/epsilon/art/previews/round-57-charlie-bandana/archive-frames.py](../../versions/epsilon/art/previews/round-57-charlie-bandana/archive-frames.py)
- [attachment-checks-worker-v2.json](../assets/56/56e98a35b6082d85376bf8ed0cecd0ef8020d936db6594c34847efffab5d8375.json) — [versions/epsilon/art/previews/round-57-charlie-bandana/attachment-checks-worker-v2.json](../../versions/epsilon/art/previews/round-57-charlie-bandana/attachment-checks-worker-v2.json)
- [attachment-checks-worker-v2.log](../assets/86/86ae8e081f435b4d7e7c854fda798202f8a53f227ad23efea51c95a3fd82e747.log) — [versions/epsilon/art/previews/round-57-charlie-bandana/attachment-checks-worker-v2.log](../../versions/epsilon/art/previews/round-57-charlie-bandana/attachment-checks-worker-v2.log)
- [bandana-turns-v1.json](../assets/0a/0a32555eb67097207446be3aa948af0e375463c388b11351cdbd73a813063a0b.json) — [versions/epsilon/art/previews/round-57-charlie-bandana/bandana-turns-v1.json](../../versions/epsilon/art/previews/round-57-charlie-bandana/bandana-turns-v1.json)
- [check-bandana-triangles-v1.gd](../assets/21/217553bb13700beddf2e3ca6c90797f3221b52d4465e593a54402dc291ad08cc.gd) — [versions/epsilon/art/previews/round-57-charlie-bandana/check-bandana-triangles-v1.gd](../../versions/epsilon/art/previews/round-57-charlie-bandana/check-bandana-triangles-v1.gd)
- [compare-loader.gd](../assets/54/54d99b69b6728da0e7f1b4672f0cf0e071371cdc4be4bea69d51a29dade1ac3a.gd) — [versions/epsilon/art/previews/round-57-charlie-bandana/compare-loader.gd](../../versions/epsilon/art/previews/round-57-charlie-bandana/compare-loader.gd)
- [encode-v1.log](../assets/ce/ce94d624204d3fa214227359564e40756ad9d6dd9f507b20c80b368477bde064.log) — [versions/epsilon/art/previews/round-57-charlie-bandana/encode-v1.log](../../versions/epsilon/art/previews/round-57-charlie-bandana/encode-v1.log)
- [engine-suite-v1.log](../assets/78/788e2b5c31e6470bcccde741bc7a84087e312e3b5a561c2e6082d71eb3b76fea.log) — [versions/epsilon/art/previews/round-57-charlie-bandana/engine-suite-v1.log](../../versions/epsilon/art/previews/round-57-charlie-bandana/engine-suite-v1.log)
- [test_arena_motion_path.txt](../assets/81/81bde9662590cc293c9d9ae1bf3d371519134d2dd659caf8b51b7e3b7f04cdd9.txt) — [versions/epsilon/art/previews/round-57-charlie-bandana/engine-validation/test_arena_motion_path.txt](../../versions/epsilon/art/previews/round-57-charlie-bandana/engine-validation/test_arena_motion_path.txt)
- [test_arena_motion_review.txt](../assets/42/4210d65c73e6c52000791a0cf03b3fd72ce7cbfca577bed58963399c1408cb51.txt) — [versions/epsilon/art/previews/round-57-charlie-bandana/engine-validation/test_arena_motion_review.txt](../../versions/epsilon/art/previews/round-57-charlie-bandana/engine-validation/test_arena_motion_review.txt)
- [test_arena_review.txt](../assets/89/898ed492d4f700e04ca5f158b6e1ce7f206aaf3b53241cc250cb47eb0f6a3255.txt) — [versions/epsilon/art/previews/round-57-charlie-bandana/engine-validation/test_arena_review.txt](../../versions/epsilon/art/previews/round-57-charlie-bandana/engine-validation/test_arena_review.txt)
- [test_arena_review_v2.txt](../assets/ac/ac21768a1bee3f8180ba353b02ce61d7361a69e7e5fe0aa6aa8cd2c02c0ca196.txt) — [versions/epsilon/art/previews/round-57-charlie-bandana/engine-validation/test_arena_review_v2.txt](../../versions/epsilon/art/previews/round-57-charlie-bandana/engine-validation/test_arena_review_v2.txt)
- [test_arena_review_v3.txt](../assets/55/55cdd6e9d6f22859eaf7dc8883758cc5e794e0b5a91d752c9b2790de46e37067.txt) — [versions/epsilon/art/previews/round-57-charlie-bandana/engine-validation/test_arena_review_v3.txt](../../versions/epsilon/art/previews/round-57-charlie-bandana/engine-validation/test_arena_review_v3.txt)
- [test_arena_review_v4.txt](../assets/00/00b05a827d933287c4478d13144841de28328ffc6da5451a023f08fd4ceff09d.txt) — [versions/epsilon/art/previews/round-57-charlie-bandana/engine-validation/test_arena_review_v4.txt](../../versions/epsilon/art/previews/round-57-charlie-bandana/engine-validation/test_arena_review_v4.txt)
- [test_coordinated_head.txt](../assets/52/5208d4057923ada563f8992f72d099382348cce65fc2471fcc9a1183613a170c.txt) — [versions/epsilon/art/previews/round-57-charlie-bandana/engine-validation/test_coordinated_head.txt](../../versions/epsilon/art/previews/round-57-charlie-bandana/engine-validation/test_coordinated_head.txt)
- [test_coordination.txt](../assets/ce/ce3a34b75f8934e0bca6b58565301b1b2423307446c488f562e82d6e87a002f7.txt) — [versions/epsilon/art/previews/round-57-charlie-bandana/engine-validation/test_coordination.txt](../../versions/epsilon/art/previews/round-57-charlie-bandana/engine-validation/test_coordination.txt)
- [test_directional_review.txt](../assets/72/728506f9d230517f84b2fa972a23e1b4da5f494fd17773491473c2491319bf04.txt) — [versions/epsilon/art/previews/round-57-charlie-bandana/engine-validation/test_directional_review.txt](../../versions/epsilon/art/previews/round-57-charlie-bandana/engine-validation/test_directional_review.txt)
- [test_food_library.txt](../assets/cd/cd7a317f1a8a6ab48440cd2b1cc770a51d8eec7b766cfb07a9aef4d556175d54.txt) — [versions/epsilon/art/previews/round-57-charlie-bandana/engine-validation/test_food_library.txt](../../versions/epsilon/art/previews/round-57-charlie-bandana/engine-validation/test_food_library.txt)
- [test_neck_shoulder.txt](../assets/ed/ed9b26a04fa62d60c02e50c93dc9ddbce15f583313bccffc07f01541dfecdba7.txt) — [versions/epsilon/art/previews/round-57-charlie-bandana/engine-validation/test_neck_shoulder.txt](../../versions/epsilon/art/previews/round-57-charlie-bandana/engine-validation/test_neck_shoulder.txt)
- [test_reference_scene.txt](../assets/f9/f96d296a19f242c4a2a9c4e492e69dd843ff7cdf5155a2b84a44a6bade78c019.txt) — [versions/epsilon/art/previews/round-57-charlie-bandana/engine-validation/test_reference_scene.txt](../../versions/epsilon/art/previews/round-57-charlie-bandana/engine-validation/test_reference_scene.txt)
- [test_snake_approved_head.txt](../assets/e6/e66601abb0b9b56ab4d22a21a8bb21a07319d131e429b652c6eb211c841d910c.txt) — [versions/epsilon/art/previews/round-57-charlie-bandana/engine-validation/test_snake_approved_head.txt](../../versions/epsilon/art/previews/round-57-charlie-bandana/engine-validation/test_snake_approved_head.txt)
- [test_snake_motion_path.txt](../assets/47/470a22681df44195cb50e55ad2ef961882aa7d16f8dc398ed5d01d8abed8d9ca.txt) — [versions/epsilon/art/previews/round-57-charlie-bandana/engine-validation/test_snake_motion_path.txt](../../versions/epsilon/art/previews/round-57-charlie-bandana/engine-validation/test_snake_motion_path.txt)
- [test_snake_rig.txt](../assets/9f/9fd95e94f11fe9d236a56e71667b06a80036e934f3ac8044c845e16ebea2113b.txt) — [versions/epsilon/art/previews/round-57-charlie-bandana/engine-validation/test_snake_rig.txt](../../versions/epsilon/art/previews/round-57-charlie-bandana/engine-validation/test_snake_rig.txt)
- [test_snake_skin_cloth.txt](../assets/a6/a60f2195a307f1641d1362595b265cd6bf39df44108ed14b7b7fd6a01264c10f.txt) — [versions/epsilon/art/previews/round-57-charlie-bandana/engine-validation/test_snake_skin_cloth.txt](../../versions/epsilon/art/previews/round-57-charlie-bandana/engine-validation/test_snake_skin_cloth.txt)
- [test_sprite_lab.txt](../assets/ae/aea51721de615f20ae9545d26e3494b77e07c8dbc17ae324c7f3b167bb7eeb6a.txt) — [versions/epsilon/art/previews/round-57-charlie-bandana/engine-validation/test_sprite_lab.txt](../../versions/epsilon/art/previews/round-57-charlie-bandana/engine-validation/test_sprite_lab.txt)
- [test_web_review.txt](../assets/c9/c91d225b3cefa578df712254046e9abfb90a965ffdd8ccbcf63a09860820bec7.txt) — [versions/epsilon/art/previews/round-57-charlie-bandana/engine-validation/test_web_review.txt](../../versions/epsilon/art/previews/round-57-charlie-bandana/engine-validation/test_web_review.txt)
- [frame-archive-v1.json](../assets/cd/cdf8cc2c5f98334adce46de55466d13ed436d0cd8fd27018f37f842cfc3dcaf0.json) — [versions/epsilon/art/previews/round-57-charlie-bandana/frame-archive-v1.json](../../versions/epsilon/art/previews/round-57-charlie-bandana/frame-archive-v1.json)
- [loader-garment-comparison-v1.json](../assets/67/673fff71912aab042045260e972a9d31ccd7c27de0dafd9c39ddfcbf6dfa3371.json) — [versions/epsilon/art/previews/round-57-charlie-bandana/loader-garment-comparison-v1.json](../../versions/epsilon/art/previews/round-57-charlie-bandana/loader-garment-comparison-v1.json)
- [loader-native-comparison-v1.json](../assets/f3/f35f9d691ea51371634df61c1b05afc731cb58afae288e3df695697697e6c2d6.json) — [versions/epsilon/art/previews/round-57-charlie-bandana/loader-native-comparison-v1.json](../../versions/epsilon/art/previews/round-57-charlie-bandana/loader-native-comparison-v1.json)
- [map-integration-check.gd](../assets/9f/9f0ce0517bcfc82f9b29792801ac10d2ace9c14bc21491f5962773d9b36d77a7.gd) — [versions/epsilon/art/previews/round-57-charlie-bandana/map-integration-check.gd](../../versions/epsilon/art/previews/round-57-charlie-bandana/map-integration-check.gd)
- [map-regression-v1.log](../assets/22/22e2e0ab83c100118d3264358e3048325a4dfae7dfcb3ea0eba04c946135ecbc.log) — [versions/epsilon/art/previews/round-57-charlie-bandana/map-regression-v1.log](../../versions/epsilon/art/previews/round-57-charlie-bandana/map-regression-v1.log)
- [native-checks-v1.json](../assets/1f/1fa95b3a9f7d028591f79c1535b4089679caee461259472afabf52c275657945.json) — [versions/epsilon/art/previews/round-57-charlie-bandana/native-checks-v1.json](../../versions/epsilon/art/previews/round-57-charlie-bandana/native-checks-v1.json)
- [native-checks-v2.json](../assets/5d/5d540c6e486804bf977c4e7544c837f01ff04c7fcf9325e21a4419580e355151.json) — [versions/epsilon/art/previews/round-57-charlie-bandana/native-checks-v2.json](../../versions/epsilon/art/previews/round-57-charlie-bandana/native-checks-v2.json)
- [native-frames-v1.zip](../assets/5e/5ecb90460ab9ca743c4a9dee14f63498b1c33f6f13176d19bbb6d0eb11273db7.zip) — [versions/epsilon/art/previews/round-57-charlie-bandana/native-frames-v1.zip](../../versions/epsilon/art/previews/round-57-charlie-bandana/native-frames-v1.zip)
- [native-v1.log](../assets/d2/d291daf89f31718e1cd0cb91137001417f0ff27b87f2e81ae708316ab484e4d2.log) — [versions/epsilon/art/previews/round-57-charlie-bandana/native-v1.log](../../versions/epsilon/art/previews/round-57-charlie-bandana/native-v1.log)
- [native-v2.log](../assets/73/73bd120d9aa448c54aca6de1295a5863ca6fd5d18169c0d3fc75a118051e34d3.log) — [versions/epsilon/art/previews/round-57-charlie-bandana/native-v2.log](../../versions/epsilon/art/previews/round-57-charlie-bandana/native-v2.log)
- [pack-checks-v3.json](../assets/ee/eeec9c9874d975442096921125229637fdefa006ded668c96051510da22ec84b.json) — [versions/epsilon/art/previews/round-57-charlie-bandana/pack-checks-v3.json](../../versions/epsilon/art/previews/round-57-charlie-bandana/pack-checks-v3.json)
- [pack-export-v1.log](../assets/38/3882bca5e412b693cf0341827e4559c1790e1b840547f70ae814f2c6138d741c.log) — [versions/epsilon/art/previews/round-57-charlie-bandana/pack-export-v1.log](../../versions/epsilon/art/previews/round-57-charlie-bandana/pack-export-v1.log)
- [pack-export-v2.log](../assets/88/88b6b0ef9deee759f2207984ae394160241faacec95af333bd1c6230ef081906.log) — [versions/epsilon/art/previews/round-57-charlie-bandana/pack-export-v2.log](../../versions/epsilon/art/previews/round-57-charlie-bandana/pack-export-v2.log)
- [pack-export-v3.log](../assets/42/42879a2bb9cdd5729f76566d8e3e2beb94a1b17178308ac1dc992054818f0fda.log) — [versions/epsilon/art/previews/round-57-charlie-bandana/pack-export-v3.log](../../versions/epsilon/art/previews/round-57-charlie-bandana/pack-export-v3.log)
- [pack-probe-v1.gd](../assets/23/23a8a032358697b6af84b99f70353701ef1a03ca6755b375c85dadf2da9f4982.gd) — [versions/epsilon/art/previews/round-57-charlie-bandana/pack-probe-v1.gd](../../versions/epsilon/art/previews/round-57-charlie-bandana/pack-probe-v1.gd)
- [pack-probe-v1.log](../assets/90/901814630c1e5586f1518ac16529b50e1a83658f69515786868cb8285eb346d5.log) — [versions/epsilon/art/previews/round-57-charlie-bandana/pack-probe-v1.log](../../versions/epsilon/art/previews/round-57-charlie-bandana/pack-probe-v1.log)
- [pack-probe-v2.log](../assets/60/6013d073e611fb5309cb80c27a8aad57de1ac4fbff1aa39782ffdf4455c85de6.log) — [versions/epsilon/art/previews/round-57-charlie-bandana/pack-probe-v2.log](../../versions/epsilon/art/previews/round-57-charlie-bandana/pack-probe-v2.log)
- [pack-probe-v3.log](../assets/1e/1ed48943ae0eb77600591132599392d7b0c9957745ba530bf4fc5779763df270.log) — [versions/epsilon/art/previews/round-57-charlie-bandana/pack-probe-v3.log](../../versions/epsilon/art/previews/round-57-charlie-bandana/pack-probe-v3.log)
- [pack-probe.gd](../assets/9a/9aaa09866c834efdf5f908583f50e61d150160a4b403899c216d5b8ebba96aa8.gd) — [versions/epsilon/art/previews/round-57-charlie-bandana/pack-probe.gd](../../versions/epsilon/art/previews/round-57-charlie-bandana/pack-probe.gd)
- [protected-sources-v1.json](../assets/16/1628663d40b9c284534a851cdbcdbd4102e6602676bf529b508e0966f78b7e4a.json) — [versions/epsilon/art/previews/round-57-charlie-bandana/protected-sources-v1.json](../../versions/epsilon/art/previews/round-57-charlie-bandana/protected-sources-v1.json)
- [review-checks-bandana-v1.json](../assets/0b/0b51ff111faab43c60b9544ca72124180f97148c3d85e3cf467b4cd71b43df29.json) — [versions/epsilon/art/previews/round-57-charlie-bandana/review-checks-bandana-v1.json](../../versions/epsilon/art/previews/round-57-charlie-bandana/review-checks-bandana-v1.json)
- [prompt-v1.txt](../assets/83/832fefde2377b70e9c4e898849e04dff6e9a2ea6d9e553af4857a78a60d94496.txt) — [versions/epsilon/art/source/round-57-bandana/prompt-v1.txt](../../versions/epsilon/art/source/round-57-bandana/prompt-v1.txt)
- [export_presets.cfg](../assets/28/28d2d6b9862adbff5f8bb38a8e37951e0c2a9018fea0e6c1c0ff02c6a4b7fe7a.cfg) — [versions/epsilon/export_presets.cfg](../../versions/epsilon/export_presets.cfg)
- [head_led_bandana.gd](../assets/ac/ac233978d0e94c1f8746e16c801fbeee8391395bd4302337a850276366fbe92c.gd) — [versions/epsilon/presentation/charlie2d/head_led_bandana.gd](../../versions/epsilon/presentation/charlie2d/head_led_bandana.gd)
- [head_led_rig.gd](../assets/bc/bc7f8357dc08128011d01ab4550a10eef29ef009f42ed06ded629db6df9d3c8e.gd) — [versions/epsilon/presentation/charlie2d/head_led_rig.gd](../../versions/epsilon/presentation/charlie2d/head_led_rig.gd)
- [charlie_map_arena.gd](../assets/ff/ffad5f5339db4c0ce704b329dc4bb6a7803a3925f6d5773cbf33a2220976a0d2.gd) — [versions/epsilon/presentation/charlie_map_arena.gd](../../versions/epsilon/presentation/charlie_map_arena.gd)
- [charlie_map_review.gd](../assets/5d/5de05d11d4cd0458ddc13916ddf2d22e85e80e9c8b628335e68d7baa95fd705a.gd) — [versions/epsilon/presentation/charlie_map_review.gd](../../versions/epsilon/presentation/charlie_map_review.gd)
- [capture_charlie_bandana.gd](../assets/d9/d9808a1f96e31528be685cee8d61607790210ebaaccaaa09cf9987964dc3dcac.gd) — [versions/epsilon/tests/capture_charlie_bandana.gd](../../versions/epsilon/tests/capture_charlie_bandana.gd)
- [test_charlie_bandana.gd](../assets/42/42190a05ac37217f9594a8281f40cd8cc9c7245182745cc020b3ad42ed4b5e0a.gd) — [versions/epsilon/tests/test_charlie_bandana.gd](../../versions/epsilon/tests/test_charlie_bandana.gd)
- [pack_charlie_bandana.gd](../assets/1a/1a44500216484c3a8abc7b83a759ec5dfe2a7c0efc434e4d2c6a84c6f87237ce.gd) — [versions/epsilon/tools/pack_charlie_bandana.gd](../../versions/epsilon/tools/pack_charlie_bandana.gd)

## Related documentation

- [Native bandana turn movie](../../versions/epsilon/art/previews/round-57-charlie-bandana/bandana-turns-v1.mp4)
- [Fit review, controls and verification](../../versions/epsilon/art/previews/round-57-charlie-bandana/README.md)
- [Sixteen dressed/bare headings](../../versions/epsilon/art/previews/round-57-charlie-bandana/headings-dressed-above-bare-v2.png)

## Archive record

96 source files, 95 distinct file contents. [Entry metadata](../entries/r24-28-charlie-bandana-v1.json) · [Snapshot hashes and provenance](../index.json)
