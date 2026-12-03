# Charlie unified body contact and raised-head floor shadow

[Main changelog](../../CHANGELOG.md) · [History guide](../README.md) · [Previous change](r24-21-charlie-grounded-tail-v1.md) · [Next change](r24-21-charlie-grounded-tail-review-notes.md)

Replace stacked dark sprite casts with one lighter, height-aware floor field and a continuous head footprint.

Status: review pending. Change date: 2026-11-29.

Files first archived on 2026-11-29. This page displays immutable snapshots; source links open working files.

## What changed

The user requested a rework of Charlie’s head/body shadow on the integrated map. The previous three body and three head layers accumulate opacity, producing a heavy strip and a detached face-shaped slab. The new effect combines coverage first and applies floor darkness once.

One native672×576mask stores near-floor contact and combined cast coverage. Final opacity is max(contact×0.32,cast×0.23), capped at0.32; RGBA8 renders a maximum82/255. A tight contact kernel holds the body to the floor while a broader, lift-aware cast kernel softens the raised-head area. Existing plum tint and environment/food/wall/canopy shadows remain unchanged.

Body footprint follows exact ground samples, organic motion and optional floor_offset_px once, at90%width. Cast offset is screen-south2+0.45×height; the normal6pxraised head is displaced4.7px from its ground anchor instead of13px. Near-floor contact fades with height. A32point ground-heading ellipse, radii21/12px with screen-Yprojection0.65, avoids authored face-view silhouette pops. No CPU readback or extra motion clock is used.

Final independent review passes77,959checks/384poses over32headings/fourlengths/threelifts; projection error≤0.00003052px. Native32headings/80,994nonzeroalpha samples verify cap0.321568638, fixed-yawface-textureindependence, unchangedshadow-offactor/map, exactpause/toggle restoration and stable runtime hashes. Both turn senses, cardinal/diagonal views, compact/long bodies and0/12lift are captured. All18required Godot suites pass.

The eight-second768×384/24fpsmovie compares the previous shadow left/new right on the same current Charlie, native above/3×below. Dimensions,duration and decodedproof pass.576authoritativePNGframes from v2/v3/v4 are CRC/source-SHA archived. Trial1 native helper compilation failed and its fallback-maskpictures are invalid; trial2 native passes but headless builtin-sampler compilation fails. A uniform sampler resolves both. v3render checks pass but source-stability fails when concurrent tail work changes mid-capture; finalv4 is source-stable and clean.

The separate grounded-tail task changes rig/tail-profile sources while this task owns shadows. Those edits are preserved. Both tasks added floor-offset compatibility, briefly duplicating that term; integration removes the duplicate and independently verifies exactly-once projection.83protected artwork/material/path/map/default-launch states remain unchanged. Frozen context sources retain the actual common Charlie used for final comparisons. No unchanged-geometry claim is made against this task’s initial rig baseline.

Native macOSGodot4.6.3Compatibility/M1Pro map refreshed with a cleanstartup. Artistic approval, exact physical lighting and browser/phone rendering remain separate. The continuous cream jaw/belly surface remains an explicitly deferred defect. No commit,push,deployment or external messages.

## Verification

PASS finalv4:77,959checks/384poses; groundprojectionerror≤0.00003052px; native32headings/80,994nonzeroalpha samples/max82/255; authoredfaceviewindependence, shadowoffactor/mapunchanged, exactpause/toggle/sourcehashstable.18requiredsuitespass.83protectedstatesunchanged;2concurrenttailstatespreserved.576CRC/SHAarchivedPNGs and8secondH264duration/dimensions/decodedproofpass. Native macOSGodot4.6.3Compatibility/M1Pro mapprocess21705/cleanstartupverified. History/factory PASS:136pages,5254immutablefiles,all185changedmaintainedstatescovered. Artisticapproval,continuouscreamandbrowser/phoneacceptance remain open.

```sh
python3 tools/factory.py start charlie-map-shadow-v2 --scope (owned shadow/tests/tools/media/docs/newhistory paths; entry path moved to24.21without changing baseline hashes)
epsilon/tools/godot.sh --headless --path epsilon --script res://tests/test_map_shadow.gd -- --revision=v4
epsilon/tools/godot.sh --path epsilon --script res://tests/capture_map_shadow.gd -- --revision=v4
SINAPS_CHECK_REPORT_DIR=epsilon/art/previews/round-53-charlie-map-shadow/engine-checks-v4 epsilon/tools/check_godot.sh
swift -module-cache-path /tmp/sinaps-2d-swift-cache epsilon/tools/encode_coordination_video.swift /tmp/sinaps-map-shadow-v4 epsilon/art/previews/round-53-charlie-map-shadow/map-shadow-v4.mp4 24
python3 epsilon/tools/charlie_map_shadow_archive.py v2/v3/v4 (separate invocations)
83protected baseline SHA256 states; separateconcurrenttailstates and finalnativehash/current comparison
epsilon/Launch-arena.command; liveprocess and cleanstartup verified
python3 history/tools/history.py build
python3 tools/factory.py verify --session charlie-map-shadow-v2
```

## Videos

### map-shadow-v4.mp4

<video controls preload="metadata" src="../assets/b7/b7febe3ec7f68683d9cb5645baf994227b41cb804a369450970260d563d66097.mp4" poster="../assets/2b/2b4e908afa83b91d60437c6746daa3df3aa9155192f22c66c5e070ac22e04def.png"></video>

[Open video](../assets/b7/b7febe3ec7f68683d9cb5645baf994227b41cb804a369450970260d563d66097.mp4)

Live source: [versions/epsilon/art/previews/round-53-charlie-map-shadow/map-shadow-v4.mp4](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/map-shadow-v4.mp4)

## Images and artwork

### map-shadow-v4.proof.png

![map-shadow-v4.proof.png](../assets/2b/2b4e908afa83b91d60437c6746daa3df3aa9155192f22c66c5e070ac22e04def.png)

Live source: [versions/epsilon/art/previews/round-53-charlie-map-shadow/map-shadow-v4.proof.png](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/map-shadow-v4.proof.png)

### review-angle--45-4x-trial1.png

![review-angle--45-4x-trial1.png](../assets/a7/a7026c32d0b441580c271d9f0712c677b98bb45f4e53d4fcd9b8ffb9e417ff49.png)

Live source: [versions/epsilon/art/previews/round-53-charlie-map-shadow/review-angle--45-4x-trial1.png](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/review-angle--45-4x-trial1.png)

### review-angle--45-4x-trial2.png

![review-angle--45-4x-trial2.png](../assets/3d/3d44bdf96460746a917e053539c0b8a6176a2d98f4e5fd1ec490dfcecadd84dd.png)

Live source: [versions/epsilon/art/previews/round-53-charlie-map-shadow/review-angle--45-4x-trial2.png](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/review-angle--45-4x-trial2.png) · [versions/epsilon/art/previews/round-53-charlie-map-shadow/review-angle--45-4x-v2.png](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/review-angle--45-4x-v2.png) · [versions/epsilon/art/previews/round-53-charlie-map-shadow/review-angle--45-4x-v3.png](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/review-angle--45-4x-v3.png) · [versions/epsilon/art/previews/round-53-charlie-map-shadow/review-angle--45-4x-v4.png](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/review-angle--45-4x-v4.png)

### review-angle--90-4x-trial1.png

![review-angle--90-4x-trial1.png](../assets/9d/9dacc44f29b04dc369829c5de44cb1e875d9e94338b2b89bc6bf1f4a006cf5b8.png)

Live source: [versions/epsilon/art/previews/round-53-charlie-map-shadow/review-angle--90-4x-trial1.png](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/review-angle--90-4x-trial1.png)

### review-angle--90-4x-trial2.png

![review-angle--90-4x-trial2.png](../assets/18/184438458bdf0707795df38370b897a2f43790156a59fa0afdac85a811059cda.png)

Live source: [versions/epsilon/art/previews/round-53-charlie-map-shadow/review-angle--90-4x-trial2.png](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/review-angle--90-4x-trial2.png) · [versions/epsilon/art/previews/round-53-charlie-map-shadow/review-angle--90-4x-v2.png](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/review-angle--90-4x-v2.png) · [versions/epsilon/art/previews/round-53-charlie-map-shadow/review-angle--90-4x-v3.png](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/review-angle--90-4x-v3.png) · [versions/epsilon/art/previews/round-53-charlie-map-shadow/review-angle--90-4x-v4.png](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/review-angle--90-4x-v4.png)

### review-angle-180-4x-trial1.png

![review-angle-180-4x-trial1.png](../assets/85/85ae23e179fd60939e8dbefa538f56bb7b7b4450d3bb4234ade6a37f3bab08e1.png)

Live source: [versions/epsilon/art/previews/round-53-charlie-map-shadow/review-angle-180-4x-trial1.png](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/review-angle-180-4x-trial1.png)

### review-angle-180-4x-trial2.png

![review-angle-180-4x-trial2.png](../assets/43/437565fb4ef7d5cac535ceaf37c4df49490bb6360129024a995f28c88f12a151.png)

Live source: [versions/epsilon/art/previews/round-53-charlie-map-shadow/review-angle-180-4x-trial2.png](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/review-angle-180-4x-trial2.png) · [versions/epsilon/art/previews/round-53-charlie-map-shadow/review-angle-180-4x-v2.png](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/review-angle-180-4x-v2.png) · [versions/epsilon/art/previews/round-53-charlie-map-shadow/review-angle-180-4x-v3.png](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/review-angle-180-4x-v3.png) · [versions/epsilon/art/previews/round-53-charlie-map-shadow/review-angle-180-4x-v4.png](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/review-angle-180-4x-v4.png)

### review-angle-45-4x-trial1.png

![review-angle-45-4x-trial1.png](../assets/99/99c755edcc8fb827e5edb04bf0480e96b65172f3e1c4afbb30e13c0ccab13923.png)

Live source: [versions/epsilon/art/previews/round-53-charlie-map-shadow/review-angle-45-4x-trial1.png](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/review-angle-45-4x-trial1.png)

### review-angle-45-4x-trial2.png

![review-angle-45-4x-trial2.png](../assets/89/89211036f1d448a9be8316fcb45b3570b975b13411e47d3c1b431b79b0c73167.png)

Live source: [versions/epsilon/art/previews/round-53-charlie-map-shadow/review-angle-45-4x-trial2.png](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/review-angle-45-4x-trial2.png)

### review-angle-45-4x-v2.png

![review-angle-45-4x-v2.png](../assets/59/59cd11c336cf11237351784b8d4a197da7cc8d57cedb032768f2b9ab59c575bb.png)

Live source: [versions/epsilon/art/previews/round-53-charlie-map-shadow/review-angle-45-4x-v2.png](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/review-angle-45-4x-v2.png)

### review-angle-45-4x-v3.png

![review-angle-45-4x-v3.png](../assets/6f/6fa20a2b8d3130905accea628fda2b4679bf5804488c086ba1b65200f06476ae.png)

Live source: [versions/epsilon/art/previews/round-53-charlie-map-shadow/review-angle-45-4x-v3.png](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/review-angle-45-4x-v3.png)

### review-angle-45-4x-v4.png

![review-angle-45-4x-v4.png](../assets/1b/1bb057110014a1fcfde0b0ce9a3fac24483afe532ada974ee70d060ad37b0986.png)

Live source: [versions/epsilon/art/previews/round-53-charlie-map-shadow/review-angle-45-4x-v4.png](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/review-angle-45-4x-v4.png)

### review-angle-90-4x-trial1.png

![review-angle-90-4x-trial1.png](../assets/8f/8fd14dd7a8f70cc654035695c7fe066c1dbb6e4aa0f4dba4f31b5ddc433fbe4e.png)

Live source: [versions/epsilon/art/previews/round-53-charlie-map-shadow/review-angle-90-4x-trial1.png](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/review-angle-90-4x-trial1.png)

### review-angle-90-4x-trial2.png

![review-angle-90-4x-trial2.png](../assets/96/9601dc357a99a512f38745118b92da7a1249b272f339b45b3555a4f7bc57c85b.png)

Live source: [versions/epsilon/art/previews/round-53-charlie-map-shadow/review-angle-90-4x-trial2.png](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/review-angle-90-4x-trial2.png) · [versions/epsilon/art/previews/round-53-charlie-map-shadow/review-angle-90-4x-v2.png](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/review-angle-90-4x-v2.png) · [versions/epsilon/art/previews/round-53-charlie-map-shadow/review-angle-90-4x-v3.png](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/review-angle-90-4x-v3.png) · [versions/epsilon/art/previews/round-53-charlie-map-shadow/review-angle-90-4x-v4.png](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/review-angle-90-4x-v4.png)

### review-east-before-after-4x-trial1.png

![review-east-before-after-4x-trial1.png](../assets/25/2541b1a107875f4e578d3fc2eeb7aa1351279ea739bf67333215fb32dd1e8157.png)

Live source: [versions/epsilon/art/previews/round-53-charlie-map-shadow/review-east-before-after-4x-trial1.png](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/review-east-before-after-4x-trial1.png)

### review-east-before-after-4x-trial2.png

![review-east-before-after-4x-trial2.png](../assets/fa/fae20008f253114fac87030278625439ff11bbee434f8e6050c84cc0c72f71ba.png)

Live source: [versions/epsilon/art/previews/round-53-charlie-map-shadow/review-east-before-after-4x-trial2.png](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/review-east-before-after-4x-trial2.png)

### review-east-before-after-4x-v2.png

![review-east-before-after-4x-v2.png](../assets/a3/a30571ce7d1cbd377207dd85eefe5f94fd31ea93ff9717a62eff679bb2c5ee99.png)

Live source: [versions/epsilon/art/previews/round-53-charlie-map-shadow/review-east-before-after-4x-v2.png](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/review-east-before-after-4x-v2.png) · [versions/epsilon/art/previews/round-53-charlie-map-shadow/review-east-before-after-4x-v4.png](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/review-east-before-after-4x-v4.png)

### review-east-before-after-4x-v3.png

![review-east-before-after-4x-v3.png](../assets/2b/2b75dec4d2457e4ffb55434a9f09a1fbcc66be6416df29b75c2468efb99a8992.png)

Live source: [versions/epsilon/art/previews/round-53-charlie-map-shadow/review-east-before-after-4x-v3.png](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/review-east-before-after-4x-v3.png)

### review-length-1-4x-trial1.png

![review-length-1-4x-trial1.png](../assets/3c/3ce13ff729a5ea7bc6fd075819b1b84994a6f9c00e7cfa7dec68b76af275966b.png)

Live source: [versions/epsilon/art/previews/round-53-charlie-map-shadow/review-length-1-4x-trial1.png](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/review-length-1-4x-trial1.png)

### review-length-1-4x-trial2.png

![review-length-1-4x-trial2.png](../assets/52/52c240b60d23d16aa33f50f68155a15d04ff7603e11c939421fe805b909fcfae.png)

Live source: [versions/epsilon/art/previews/round-53-charlie-map-shadow/review-length-1-4x-trial2.png](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/review-length-1-4x-trial2.png)

### review-length-1-4x-v2.png

![review-length-1-4x-v2.png](../assets/e2/e2e5a072cd803e1b3ecc4230fa1ee8305d8ad1325c99cd309b924c3ce7d657a6.png)

Live source: [versions/epsilon/art/previews/round-53-charlie-map-shadow/review-length-1-4x-v2.png](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/review-length-1-4x-v2.png) · [versions/epsilon/art/previews/round-53-charlie-map-shadow/review-length-1-4x-v4.png](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/review-length-1-4x-v4.png)

### review-length-1-4x-v3.png

![review-length-1-4x-v3.png](../assets/ef/efaace700b146c8f9ac179e378cd7bcb8df5a180a5b070c8996a5b525042be4f.png)

Live source: [versions/epsilon/art/previews/round-53-charlie-map-shadow/review-length-1-4x-v3.png](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/review-length-1-4x-v3.png)

### review-length-10-4x-trial1.png

![review-length-10-4x-trial1.png](../assets/03/03cf51aebb591182def324cb65f21b084ca05e2b774de4d5cde2aabea0f86dda.png)

Live source: [versions/epsilon/art/previews/round-53-charlie-map-shadow/review-length-10-4x-trial1.png](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/review-length-10-4x-trial1.png)

### review-length-10-4x-trial2.png

![review-length-10-4x-trial2.png](../assets/a7/a700e46602831b8c94ef7dcfd262b276e6f2db0ffe55892b03de5a1da9e75bf8.png)

Live source: [versions/epsilon/art/previews/round-53-charlie-map-shadow/review-length-10-4x-trial2.png](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/review-length-10-4x-trial2.png) · [versions/epsilon/art/previews/round-53-charlie-map-shadow/review-length-10-4x-v2.png](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/review-length-10-4x-v2.png) · [versions/epsilon/art/previews/round-53-charlie-map-shadow/review-length-10-4x-v3.png](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/review-length-10-4x-v3.png) · [versions/epsilon/art/previews/round-53-charlie-map-shadow/review-length-10-4x-v4.png](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/review-length-10-4x-v4.png)

### review-length-2-4x-trial1.png

![review-length-2-4x-trial1.png](../assets/34/34e83deab31c77cb7dd6b21e8086c56ee4ba5b0de9299ee554192e6b4f45ead3.png)

Live source: [versions/epsilon/art/previews/round-53-charlie-map-shadow/review-length-2-4x-trial1.png](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/review-length-2-4x-trial1.png)

### review-length-2-4x-trial2.png

![review-length-2-4x-trial2.png](../assets/f5/f5ccff0bf764647991c3bea16928360e1de04aa3d73d903ba9ad5912edd4f1e5.png)

Live source: [versions/epsilon/art/previews/round-53-charlie-map-shadow/review-length-2-4x-trial2.png](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/review-length-2-4x-trial2.png)

### review-length-2-4x-v2.png

![review-length-2-4x-v2.png](../assets/e7/e7346ba9228ba3f8852b47979fdb475af31a7f2c6547c72eee7bb038324b9505.png)

Live source: [versions/epsilon/art/previews/round-53-charlie-map-shadow/review-length-2-4x-v2.png](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/review-length-2-4x-v2.png) · [versions/epsilon/art/previews/round-53-charlie-map-shadow/review-length-2-4x-v4.png](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/review-length-2-4x-v4.png)

### review-length-2-4x-v3.png

![review-length-2-4x-v3.png](../assets/32/32b55dcba6c60cd2ffa74a0dd3439b818f22213c9c08051b4cff5b16c7beb499.png)

Live source: [versions/epsilon/art/previews/round-53-charlie-map-shadow/review-length-2-4x-v3.png](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/review-length-2-4x-v3.png)

### review-lift-0-4x-trial1.png

![review-lift-0-4x-trial1.png](../assets/49/49b0cad7e23bae65d920f4fb6842825a24aed74a78a5f76a8a0974d0c98d0899.png)

Live source: [versions/epsilon/art/previews/round-53-charlie-map-shadow/review-lift-0-4x-trial1.png](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/review-lift-0-4x-trial1.png)

### review-lift-0-4x-trial2.png

![review-lift-0-4x-trial2.png](../assets/f4/f45e100fc9ba9921756892013d655e4cf809c084553abad55bc0ea32d91630ec.png)

Live source: [versions/epsilon/art/previews/round-53-charlie-map-shadow/review-lift-0-4x-trial2.png](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/review-lift-0-4x-trial2.png)

### review-lift-0-4x-v2.png

![review-lift-0-4x-v2.png](../assets/4c/4cead528eb75322e6ea03a3cf3008291c903334841912dd130bf02ca20be350e.png)

Live source: [versions/epsilon/art/previews/round-53-charlie-map-shadow/review-lift-0-4x-v2.png](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/review-lift-0-4x-v2.png) · [versions/epsilon/art/previews/round-53-charlie-map-shadow/review-lift-0-4x-v4.png](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/review-lift-0-4x-v4.png)

### review-lift-0-4x-v3.png

![review-lift-0-4x-v3.png](../assets/ad/ad951fbd0b47ab939173731f168dc4ecef2f78a9a42095458075dacbc7736c41.png)

Live source: [versions/epsilon/art/previews/round-53-charlie-map-shadow/review-lift-0-4x-v3.png](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/review-lift-0-4x-v3.png)

### review-lift-12-4x-trial1.png

![review-lift-12-4x-trial1.png](../assets/09/09af64053478e6a736a214f6551d8509f506b896cfa4b58e8d7d95be02c48910.png)

Live source: [versions/epsilon/art/previews/round-53-charlie-map-shadow/review-lift-12-4x-trial1.png](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/review-lift-12-4x-trial1.png)

### review-lift-12-4x-trial2.png

![review-lift-12-4x-trial2.png](../assets/f7/f7473486335fe65ce92b2470b658da53a4765bb9050a898e3cd82199f9f4031f.png)

Live source: [versions/epsilon/art/previews/round-53-charlie-map-shadow/review-lift-12-4x-trial2.png](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/review-lift-12-4x-trial2.png)

### review-lift-12-4x-v2.png

![review-lift-12-4x-v2.png](../assets/16/16dc40797c80ce2da9311d1e972b327559dab2e4d3beea9786acd35c0b63639f.png)

Live source: [versions/epsilon/art/previews/round-53-charlie-map-shadow/review-lift-12-4x-v2.png](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/review-lift-12-4x-v2.png) · [versions/epsilon/art/previews/round-53-charlie-map-shadow/review-lift-12-4x-v4.png](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/review-lift-12-4x-v4.png)

### review-lift-12-4x-v3.png

![review-lift-12-4x-v3.png](../assets/57/57ec352ec1be5dd06059da8efcc1709a9e32fb3e0b2ad5d4314a84f4c6ed73b4.png)

Live source: [versions/epsilon/art/previews/round-53-charlie-map-shadow/review-lift-12-4x-v3.png](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/review-lift-12-4x-v3.png)

### review-map-after-trial1.png

![review-map-after-trial1.png](../assets/58/5847185df4f9dd0465087a1fbfc9bfa34c6e85e7b5739c2f3cee7382fea6b452.png)

Live source: [versions/epsilon/art/previews/round-53-charlie-map-shadow/review-map-after-trial1.png](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/review-map-after-trial1.png)

### review-map-after-trial2.png

![review-map-after-trial2.png](../assets/60/606fb542292dedcf50b93c1996824ec193818c924500c70ed1fe5a6b547635f7.png)

Live source: [versions/epsilon/art/previews/round-53-charlie-map-shadow/review-map-after-trial2.png](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/review-map-after-trial2.png)

### review-map-after-v2.png

![review-map-after-v2.png](../assets/e4/e4002e2e937b693ebb584d70fe28c4885d18d4bd2d081eb484293e983f7f4aae.png)

Live source: [versions/epsilon/art/previews/round-53-charlie-map-shadow/review-map-after-v2.png](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/review-map-after-v2.png) · [versions/epsilon/art/previews/round-53-charlie-map-shadow/review-map-after-v4.png](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/review-map-after-v4.png)

### review-map-after-v3.png

![review-map-after-v3.png](../assets/6f/6fd643303a0d959794f00c3746b9ce9fdbe202b5c3c069e6561ce7b951489372.png)

Live source: [versions/epsilon/art/previews/round-53-charlie-map-shadow/review-map-after-v3.png](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/review-map-after-v3.png)

### review-map-before-trial1.png

![review-map-before-trial1.png](../assets/06/06c684dfd7ed0d0644e6dd41da8fd322a01794e24be5ff3ec5f7461f2cb02eac.png)

Live source: [versions/epsilon/art/previews/round-53-charlie-map-shadow/review-map-before-trial1.png](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/review-map-before-trial1.png) · [versions/epsilon/art/previews/round-53-charlie-map-shadow/review-map-before-trial2.png](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/review-map-before-trial2.png)

### review-map-before-v2.png

![review-map-before-v2.png](../assets/3a/3aea480a85d21f9fe25150c11867ac6751e74db9683f18bab7fce01912b40069.png)

Live source: [versions/epsilon/art/previews/round-53-charlie-map-shadow/review-map-before-v2.png](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/review-map-before-v2.png) · [versions/epsilon/art/previews/round-53-charlie-map-shadow/review-map-before-v3.png](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/review-map-before-v3.png) · [versions/epsilon/art/previews/round-53-charlie-map-shadow/review-map-before-v4.png](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/review-map-before-v4.png)

### review-turn-left-4x-trial1.png

![review-turn-left-4x-trial1.png](../assets/0b/0b7459b22b7b2953561859596610cb6a6400a1e5ee5107f60469a81410cae342.png)

Live source: [versions/epsilon/art/previews/round-53-charlie-map-shadow/review-turn-left-4x-trial1.png](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/review-turn-left-4x-trial1.png)

### review-turn-left-4x-trial2.png

![review-turn-left-4x-trial2.png](../assets/e3/e3ec348cdd5aeb87757eb00e026c7de48a6d8b17d7f0477d3aa6dd396941023a.png)

Live source: [versions/epsilon/art/previews/round-53-charlie-map-shadow/review-turn-left-4x-trial2.png](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/review-turn-left-4x-trial2.png)

### review-turn-left-4x-v2.png

![review-turn-left-4x-v2.png](../assets/e1/e132a3e8b3b8987779fdf2de455b06c440b7ac2dc3fc23b28518a2b21f0a40ed.png)

Live source: [versions/epsilon/art/previews/round-53-charlie-map-shadow/review-turn-left-4x-v2.png](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/review-turn-left-4x-v2.png) · [versions/epsilon/art/previews/round-53-charlie-map-shadow/review-turn-left-4x-v4.png](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/review-turn-left-4x-v4.png)

### review-turn-left-4x-v3.png

![review-turn-left-4x-v3.png](../assets/ce/ce19afdcd7ba839d8d4787ffdf0d1c927955324d321670420e028fc21b6eddde.png)

Live source: [versions/epsilon/art/previews/round-53-charlie-map-shadow/review-turn-left-4x-v3.png](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/review-turn-left-4x-v3.png)

### review-turn-right-4x-trial1.png

![review-turn-right-4x-trial1.png](../assets/64/64e166c0b9b615685b5e40c59d5b1952977e1a98563a3113948c99083b363f0a.png)

Live source: [versions/epsilon/art/previews/round-53-charlie-map-shadow/review-turn-right-4x-trial1.png](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/review-turn-right-4x-trial1.png)

### review-turn-right-4x-trial2.png

![review-turn-right-4x-trial2.png](../assets/d7/d7d71f17ab8a3667f4d0b06a80ac43d4e8591e580d0c8cac643d539e0a793838.png)

Live source: [versions/epsilon/art/previews/round-53-charlie-map-shadow/review-turn-right-4x-trial2.png](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/review-turn-right-4x-trial2.png) · [versions/epsilon/art/previews/round-53-charlie-map-shadow/review-turn-right-4x-v2.png](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/review-turn-right-4x-v2.png) · [versions/epsilon/art/previews/round-53-charlie-map-shadow/review-turn-right-4x-v3.png](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/review-turn-right-4x-v3.png) · [versions/epsilon/art/previews/round-53-charlie-map-shadow/review-turn-right-4x-v4.png](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/review-turn-right-4x-v4.png)

## Sources, prompts and reports

- [ART-DIRECTION.md](../assets/b6/b6bf33a2f6a29b170fe5a5d470ab3584e4c39901ece49d1aced6351c59c82d74.md.txt) — [versions/epsilon/ART-DIRECTION.md](../../versions/epsilon/ART-DIRECTION.md)
- [COORDINATION.md](../assets/e4/e4a1f62026d614d0bde9ed7a108ef64f83a08d78d1b29b35b56ce2263a37e2e6.md.txt) — [versions/epsilon/COORDINATION.md](../../versions/epsilon/COORDINATION.md)
- [PLAN.md](../assets/1c/1c5d2ecb4a8d5d77214545fcef4b3a85226c37a76baaecb03793e26a6ee1984c.md.txt) — [versions/epsilon/PLAN.md](../../versions/epsilon/PLAN.md)
- [PRODUCTION.md](../assets/ce/cead1a2d30c12bb1d8bb036d992bb3beaef334aef5df72901cba8efd92969c3c.md.txt) — [versions/epsilon/PRODUCTION.md](../../versions/epsilon/PRODUCTION.md)
- [README.md](../assets/c9/c9c1a6201371285c6cd18c03b184db74f1f5b241b153ca8dccc29453bbc58733.md.txt) — [versions/epsilon/README.md](../../versions/epsilon/README.md)
- [README.md](../assets/34/3484f9787b9a30b6e927e89e5455a1f7f250e97ff38eb78483192c02e5d9913e.md.txt) — [versions/epsilon/art/previews/round-53-charlie-map-shadow/README.md](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/README.md)
- [baseline-map_shadow.gd](../assets/c8/c8ab4c8048e8a956049949fcefa17503f2f552b19618c8e67b30827776184fc3.gd) — [versions/epsilon/art/previews/round-53-charlie-map-shadow/baseline-map_shadow.gd](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/baseline-map_shadow.gd)
- [baseline-map_shadow.gdshader](../assets/16/1658b77923aa3ea59458529dbb91e3bcf9b569e7d5a329999a357a9d09cc7d73.gdshader) — [versions/epsilon/art/previews/round-53-charlie-map-shadow/baseline-map_shadow.gdshader](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/baseline-map_shadow.gdshader)
- [context-v4-head_led_rig.gd](../assets/3c/3c13bbee88d73daf8a8ce4f63d856165d1d8a018b19681838bf97e0132ba3a9f.gd) — [versions/epsilon/art/previews/round-53-charlie-map-shadow/context-v4-head_led_rig.gd](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/context-v4-head_led_rig.gd)
- [context-v4-head_led_tail_profile.gd](../assets/a2/a27dfccbc94a32602fb3c2e1ea6cd39430caa937e11eaa844d01ad4662a8c008.gd) — [versions/epsilon/art/previews/round-53-charlie-map-shadow/context-v4-head_led_tail_profile.gd](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/context-v4-head_led_tail_profile.gd)
- [test_arena_motion_path.txt](../assets/11/1196d09e9010b8db8d67b1101d373835cb18ea9d62b072608fa7660f2f21474a.txt) — [versions/epsilon/art/previews/round-53-charlie-map-shadow/engine-checks-v2/test_arena_motion_path.txt](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/engine-checks-v2/test_arena_motion_path.txt)
- [test_arena_motion_review.txt](../assets/15/156e74028d3c9dfead2a07083d78ef3335d5ab6ba75ec3afbf5c0e835bfbcae7.txt) — [versions/epsilon/art/previews/round-53-charlie-map-shadow/engine-checks-v2/test_arena_motion_review.txt](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/engine-checks-v2/test_arena_motion_review.txt)
- [test_arena_review.txt](../assets/b3/b36f0626b03f550a81cded1fb32735316ee2961209045c8d1375a59ef423967a.txt) — [versions/epsilon/art/previews/round-53-charlie-map-shadow/engine-checks-v2/test_arena_review.txt](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/engine-checks-v2/test_arena_review.txt)
- [test_arena_review_v2.txt](../assets/20/206ed75652c61d94b932388672a474bf7b90daf62e93806d97928e7109b295f6.txt) — [versions/epsilon/art/previews/round-53-charlie-map-shadow/engine-checks-v2/test_arena_review_v2.txt](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/engine-checks-v2/test_arena_review_v2.txt)
- [test_arena_review_v3.txt](../assets/5a/5aec2c3f66212ba6d06fbd89facd6b5fb03513bd8bfb11c8a919e82b48db3cb8.txt) — [versions/epsilon/art/previews/round-53-charlie-map-shadow/engine-checks-v2/test_arena_review_v3.txt](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/engine-checks-v2/test_arena_review_v3.txt)
- [test_arena_review_v4.txt](../assets/40/40a90757a555e2a7b404a3f3285f644b5e25349786d896470a73b774e03dccd5.txt) — [versions/epsilon/art/previews/round-53-charlie-map-shadow/engine-checks-v2/test_arena_review_v4.txt](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/engine-checks-v2/test_arena_review_v4.txt)
- [test_coordinated_head.txt](../assets/b9/b932d436529f0fed1eb9e574f9e5b2f6c68adf17d3689ebf1bb0c2a2f16d649f.txt) — [versions/epsilon/art/previews/round-53-charlie-map-shadow/engine-checks-v2/test_coordinated_head.txt](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/engine-checks-v2/test_coordinated_head.txt)
- [test_coordination.txt](../assets/61/61dff08d590369c3f0abfd3e9b441be11837a2f182f3e065e7b2eecfdb22b2f3.txt) — [versions/epsilon/art/previews/round-53-charlie-map-shadow/engine-checks-v2/test_coordination.txt](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/engine-checks-v2/test_coordination.txt)
- [test_directional_review.txt](../assets/9c/9c93f634d462c962c70a0de289361edac17a8cbbf5bd0b4e859b1a1250ae3ebb.txt) — [versions/epsilon/art/previews/round-53-charlie-map-shadow/engine-checks-v2/test_directional_review.txt](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/engine-checks-v2/test_directional_review.txt)
- [test_food_library.txt](../assets/e0/e09a36a746b53ee51baa6500c745c04999e96e46a41c294a94f05c11537c88c5.txt) — [versions/epsilon/art/previews/round-53-charlie-map-shadow/engine-checks-v2/test_food_library.txt](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/engine-checks-v2/test_food_library.txt)
- [test_neck_shoulder.txt](../assets/ff/ffac4692b82da3c4821b6e6c5582d8047ca5dd9efa2cdd7c5589eb6abf30346a.txt) — [versions/epsilon/art/previews/round-53-charlie-map-shadow/engine-checks-v2/test_neck_shoulder.txt](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/engine-checks-v2/test_neck_shoulder.txt)
- [test_reference_scene.txt](../assets/aa/aa2215476d35d52216f9ff34b3a055203d9c0eb6ba8c5f254f2e27836f31e96a.txt) — [versions/epsilon/art/previews/round-53-charlie-map-shadow/engine-checks-v2/test_reference_scene.txt](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/engine-checks-v2/test_reference_scene.txt)
- [test_snake_approved_head.txt](../assets/09/0959563d1dbe23f0c5b8695a33ef3830fd251d3e7ba7f5aff318b7cc2e197a26.txt) — [versions/epsilon/art/previews/round-53-charlie-map-shadow/engine-checks-v2/test_snake_approved_head.txt](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/engine-checks-v2/test_snake_approved_head.txt)
- [test_snake_motion_path.txt](../assets/7c/7c93ee1e67b31fd1b9a2ab2cc43ec863946d14c79fb62d61a575b27c77b1324f.txt) — [versions/epsilon/art/previews/round-53-charlie-map-shadow/engine-checks-v2/test_snake_motion_path.txt](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/engine-checks-v2/test_snake_motion_path.txt)
- [test_snake_rig.txt](../assets/d7/d78481be2cec45a9ca593ad4c792fe9b692e413fab7641feaf409a60f4cfe77f.txt) — [versions/epsilon/art/previews/round-53-charlie-map-shadow/engine-checks-v2/test_snake_rig.txt](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/engine-checks-v2/test_snake_rig.txt)
- [test_snake_skin_cloth.txt](../assets/da/da79864a37850e7fa0ac5d406d240d1c4fe53da6e4acf1e610a721a8d6f888d8.txt) — [versions/epsilon/art/previews/round-53-charlie-map-shadow/engine-checks-v2/test_snake_skin_cloth.txt](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/engine-checks-v2/test_snake_skin_cloth.txt)
- [test_sprite_lab.txt](../assets/79/7983bc79fe3acae6c90c9fec19f8b6bd048959dbb60075ebf5f1249bf8c1dc39.txt) — [versions/epsilon/art/previews/round-53-charlie-map-shadow/engine-checks-v2/test_sprite_lab.txt](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/engine-checks-v2/test_sprite_lab.txt)
- [test_web_review.txt](../assets/d8/d84938884d3038dd5ea9adbc6355ec0643d591f4faf4361345c0ee956487711c.txt) — [versions/epsilon/art/previews/round-53-charlie-map-shadow/engine-checks-v2/test_web_review.txt](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/engine-checks-v2/test_web_review.txt)
- [test_arena_motion_path.txt](../assets/dd/dd98272b6ea44fe63a04b6e8cb28ccafcfc699cbf6ec27683c1a7f87975ac824.txt) — [versions/epsilon/art/previews/round-53-charlie-map-shadow/engine-checks-v3/test_arena_motion_path.txt](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/engine-checks-v3/test_arena_motion_path.txt)
- [test_arena_motion_review.txt](../assets/1e/1ec0474126a7a463c0bcd6a57d4945e10ecbf9ba82f28d055f1a2061c6bb9d5f.txt) — [versions/epsilon/art/previews/round-53-charlie-map-shadow/engine-checks-v3/test_arena_motion_review.txt](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/engine-checks-v3/test_arena_motion_review.txt)
- [test_arena_review.txt](../assets/1f/1f4dd80eed6c31aea2bcec821bb0a34ff7770039766695a583c4210bc013f72c.txt) — [versions/epsilon/art/previews/round-53-charlie-map-shadow/engine-checks-v3/test_arena_review.txt](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/engine-checks-v3/test_arena_review.txt)
- [test_arena_review_v2.txt](../assets/8b/8b1b2fc664ebdd74dc7fe3526be1bb41430ab263e400ff882a32efc997c8f3e5.txt) — [versions/epsilon/art/previews/round-53-charlie-map-shadow/engine-checks-v3/test_arena_review_v2.txt](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/engine-checks-v3/test_arena_review_v2.txt)
- [test_arena_review_v3.txt](../assets/9b/9bb6ae40dadc8b25e618e3126fb2174c68e46ae133e34f5af818baacaec3fd3e.txt) — [versions/epsilon/art/previews/round-53-charlie-map-shadow/engine-checks-v3/test_arena_review_v3.txt](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/engine-checks-v3/test_arena_review_v3.txt)
- [test_arena_review_v4.txt](../assets/c3/c315a93089e8f0bf8667c182fa49cd276ea4e80cb26086555d283b9a6b16baec.txt) — [versions/epsilon/art/previews/round-53-charlie-map-shadow/engine-checks-v3/test_arena_review_v4.txt](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/engine-checks-v3/test_arena_review_v4.txt)
- [test_coordinated_head.txt](../assets/2a/2aba91b2c359a6adc3c647a3b63571a4004cee150732ea1df295eeb2fd05b107.txt) — [versions/epsilon/art/previews/round-53-charlie-map-shadow/engine-checks-v3/test_coordinated_head.txt](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/engine-checks-v3/test_coordinated_head.txt)
- [test_coordination.txt](../assets/ab/ab69fe8e058c4205f12c0d1d8b3f47c7369f92485473893ef264af8ca8543b52.txt) — [versions/epsilon/art/previews/round-53-charlie-map-shadow/engine-checks-v3/test_coordination.txt](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/engine-checks-v3/test_coordination.txt)
- [test_directional_review.txt](../assets/cc/cc328eded9e7e6d0d1a84a745962254e966be0ecf1261c21be3605289f6b9618.txt) — [versions/epsilon/art/previews/round-53-charlie-map-shadow/engine-checks-v3/test_directional_review.txt](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/engine-checks-v3/test_directional_review.txt)
- [test_food_library.txt](../assets/7b/7b8b9ad65b136d9c6aab86e78e99b80f43dad6f14b85f6fa1878e008d7dee334.txt) — [versions/epsilon/art/previews/round-53-charlie-map-shadow/engine-checks-v3/test_food_library.txt](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/engine-checks-v3/test_food_library.txt)
- [test_neck_shoulder.txt](../assets/4e/4e30f0998158f4a9f00a730480a6ac5d90f157474d465552b4763cdcbc60dba1.txt) — [versions/epsilon/art/previews/round-53-charlie-map-shadow/engine-checks-v3/test_neck_shoulder.txt](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/engine-checks-v3/test_neck_shoulder.txt)
- [test_reference_scene.txt](../assets/c0/c0fa7bb53defb3f16588957e30f60f5e625f6d6242776b4cb13fc593b915dde4.txt) — [versions/epsilon/art/previews/round-53-charlie-map-shadow/engine-checks-v3/test_reference_scene.txt](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/engine-checks-v3/test_reference_scene.txt)
- [test_snake_approved_head.txt](../assets/c2/c2aaa2b96596f2bc2d32d4f572bd2797c5e56d78119293f5c7b932e7a0fe6ad7.txt) — [versions/epsilon/art/previews/round-53-charlie-map-shadow/engine-checks-v3/test_snake_approved_head.txt](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/engine-checks-v3/test_snake_approved_head.txt)
- [test_snake_motion_path.txt](../assets/29/293506c8d37dcfd293a818360ce74cc40bd3c3d6383780ccaf6f4de2ccb9517a.txt) — [versions/epsilon/art/previews/round-53-charlie-map-shadow/engine-checks-v3/test_snake_motion_path.txt](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/engine-checks-v3/test_snake_motion_path.txt)
- [test_snake_rig.txt](../assets/22/22abcd81df6cd54f304b6251d7214acf9885fd3b8c5c13e38f7dbc6adb8c5f77.txt) — [versions/epsilon/art/previews/round-53-charlie-map-shadow/engine-checks-v3/test_snake_rig.txt](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/engine-checks-v3/test_snake_rig.txt)
- [test_snake_skin_cloth.txt](../assets/fe/fedde27b6fb879c6b495c40af8604460e6dd69f35eca4d46bf355039d2f4b812.txt) — [versions/epsilon/art/previews/round-53-charlie-map-shadow/engine-checks-v3/test_snake_skin_cloth.txt](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/engine-checks-v3/test_snake_skin_cloth.txt)
- [test_sprite_lab.txt](../assets/98/98dd4f0c4d61ba352949306e0a0b1d86f23b0e48b99dfad0a1cd25ea17edd7bf.txt) — [versions/epsilon/art/previews/round-53-charlie-map-shadow/engine-checks-v3/test_sprite_lab.txt](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/engine-checks-v3/test_sprite_lab.txt)
- [test_web_review.txt](../assets/1e/1eff5191bddc16bec4b11694c1a2c5f5b60daa408206e8ffe1e8231b54fa31ac.txt) — [versions/epsilon/art/previews/round-53-charlie-map-shadow/engine-checks-v3/test_web_review.txt](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/engine-checks-v3/test_web_review.txt)
- [test_arena_motion_path.txt](../assets/56/56b38d80ef1ff63352c03b689414a9f56ef34aadfc2d39a4f88fc4e7f88e0737.txt) — [versions/epsilon/art/previews/round-53-charlie-map-shadow/engine-checks-v4/test_arena_motion_path.txt](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/engine-checks-v4/test_arena_motion_path.txt)
- [test_arena_motion_review.txt](../assets/ec/ecc9c3028c21094d08e298956b50cdf46d1893c5f44272d456040904faf69e4c.txt) — [versions/epsilon/art/previews/round-53-charlie-map-shadow/engine-checks-v4/test_arena_motion_review.txt](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/engine-checks-v4/test_arena_motion_review.txt)
- [test_arena_review.txt](../assets/7b/7b82a9824e5845b45e78f20a58732c9c7e312723cccb6b4891b7023ce06060fe.txt) — [versions/epsilon/art/previews/round-53-charlie-map-shadow/engine-checks-v4/test_arena_review.txt](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/engine-checks-v4/test_arena_review.txt)
- [test_arena_review_v2.txt](../assets/1a/1a1bf8d0e833db04453b60d6d86a66e9fbe9450c425c26cd23bdccd294495fd4.txt) — [versions/epsilon/art/previews/round-53-charlie-map-shadow/engine-checks-v4/test_arena_review_v2.txt](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/engine-checks-v4/test_arena_review_v2.txt)
- [test_arena_review_v3.txt](../assets/38/38ba265018c97c54ded85cc4fafbc231b2d171512a0c4e693b1cda89aa8247d4.txt) — [versions/epsilon/art/previews/round-53-charlie-map-shadow/engine-checks-v4/test_arena_review_v3.txt](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/engine-checks-v4/test_arena_review_v3.txt)
- [test_arena_review_v4.txt](../assets/ba/ba4d93f81cde498349784f9e1789dc061a6b35128be294e708f6b720483628eb.txt) — [versions/epsilon/art/previews/round-53-charlie-map-shadow/engine-checks-v4/test_arena_review_v4.txt](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/engine-checks-v4/test_arena_review_v4.txt)
- [test_coordinated_head.txt](../assets/fd/fdcd19ed72575e42d8217a80c24fa6b2791795bd63e0d4205d0c647216b1d443.txt) — [versions/epsilon/art/previews/round-53-charlie-map-shadow/engine-checks-v4/test_coordinated_head.txt](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/engine-checks-v4/test_coordinated_head.txt)
- [test_coordination.txt](../assets/63/633ff54de6e852f856e41763d38116315ce789cbd9d98b122fd026915512a48a.txt) — [versions/epsilon/art/previews/round-53-charlie-map-shadow/engine-checks-v4/test_coordination.txt](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/engine-checks-v4/test_coordination.txt)
- [test_directional_review.txt](../assets/22/2239781b45bd478bf68533e68f08bae248b27ee485a3cf771c78ec48ade4142c.txt) — [versions/epsilon/art/previews/round-53-charlie-map-shadow/engine-checks-v4/test_directional_review.txt](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/engine-checks-v4/test_directional_review.txt)
- [test_food_library.txt](../assets/a7/a781d4c159c130466ce0703971fbae2cfa9926c5ca1c5d75f6947ade298b9a6d.txt) — [versions/epsilon/art/previews/round-53-charlie-map-shadow/engine-checks-v4/test_food_library.txt](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/engine-checks-v4/test_food_library.txt)
- [test_neck_shoulder.txt](../assets/d1/d17bc2066f93b5a669c8967952c8424c712d07b3c977724655bcd3e584bf83b2.txt) — [versions/epsilon/art/previews/round-53-charlie-map-shadow/engine-checks-v4/test_neck_shoulder.txt](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/engine-checks-v4/test_neck_shoulder.txt)
- [test_reference_scene.txt](../assets/c6/c6ccfae3924210824e1b569b35408a52b96f1d31734f0c6f11816c823f853e7a.txt) — [versions/epsilon/art/previews/round-53-charlie-map-shadow/engine-checks-v4/test_reference_scene.txt](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/engine-checks-v4/test_reference_scene.txt)
- [test_snake_approved_head.txt](../assets/5a/5a83be3ac2b0c140ca5896105b2d12f9511715aa52d68679a4bf48df170fc791.txt) — [versions/epsilon/art/previews/round-53-charlie-map-shadow/engine-checks-v4/test_snake_approved_head.txt](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/engine-checks-v4/test_snake_approved_head.txt)
- [test_snake_motion_path.txt](../assets/59/59a3fffe2e248e7a8687cdcfff639e0fba9f3fbbd2ca126d0393b2205c49af9b.txt) — [versions/epsilon/art/previews/round-53-charlie-map-shadow/engine-checks-v4/test_snake_motion_path.txt](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/engine-checks-v4/test_snake_motion_path.txt)
- [test_snake_rig.txt](../assets/61/61aeb6c1af61a3fb424642b65d4be881f1d84205255df8abd836c69085e5fca9.txt) — [versions/epsilon/art/previews/round-53-charlie-map-shadow/engine-checks-v4/test_snake_rig.txt](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/engine-checks-v4/test_snake_rig.txt)
- [test_snake_skin_cloth.txt](../assets/9b/9b2e32da750985f0726b7e10e3ff53ae7bb8c8034ad9d5520c2f12ac89a79547.txt) — [versions/epsilon/art/previews/round-53-charlie-map-shadow/engine-checks-v4/test_snake_skin_cloth.txt](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/engine-checks-v4/test_snake_skin_cloth.txt)
- [test_sprite_lab.txt](../assets/a9/a9847cb917ee1bfa4fa28367ca44a1d04e450d0f1810795c7e4e4a35fbd2d250.txt) — [versions/epsilon/art/previews/round-53-charlie-map-shadow/engine-checks-v4/test_sprite_lab.txt](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/engine-checks-v4/test_sprite_lab.txt)
- [test_web_review.txt](../assets/02/02ed468bf3fbfe2caa3f74f09f82eed14f9382cbe8c45187ba28eb6b6d164f90.txt) — [versions/epsilon/art/previews/round-53-charlie-map-shadow/engine-checks-v4/test_web_review.txt](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/engine-checks-v4/test_web_review.txt)
- [frame-archive-v2.json](../assets/8e/8e6825a60cfcc7ffa1fdb97922b106617614be25ce897bb8e762948d2a7a6518.json) — [versions/epsilon/art/previews/round-53-charlie-map-shadow/frame-archive-v2.json](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/frame-archive-v2.json)
- [frame-archive-v3.json](../assets/b9/b9e1e95773db46aa8b22521a072113daf489b86c3d5716b77be2ea3b2f8c8c0a.json) — [versions/epsilon/art/previews/round-53-charlie-map-shadow/frame-archive-v3.json](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/frame-archive-v3.json)
- [frame-archive-v4.json](../assets/75/7588c939dc5db2946457b861e2a442df32b81867c65f1ed018b20e17da9d9e2c.json) — [versions/epsilon/art/previews/round-53-charlie-map-shadow/frame-archive-v4.json](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/frame-archive-v4.json)
- [map-shadow-v4.json](../assets/d8/d8e1cd3c0a18d56ff4127201ce8af3e0bb0d5480318ca679ddd044d92588cd9f.json) — [versions/epsilon/art/previews/round-53-charlie-map-shadow/map-shadow-v4.json](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/map-shadow-v4.json)
- [native-frames-v2.zip](../assets/8e/8e52f6dcb161789c049688a715c1ddeeff684386291d1da2cd420aef906671a7.zip) — [versions/epsilon/art/previews/round-53-charlie-map-shadow/native-frames-v2.zip](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/native-frames-v2.zip)
- [native-frames-v3.zip](../assets/fc/fc49c3e63d5631db601298e335f81d067540151b60a0cab3ff3f3f6ece2eedbc.zip) — [versions/epsilon/art/previews/round-53-charlie-map-shadow/native-frames-v3.zip](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/native-frames-v3.zip)
- [native-frames-v4.zip](../assets/16/1630678e458ab6f5fd1cc28258a2aa128785d647aaa8a8d951ce11f15344221b.zip) — [versions/epsilon/art/previews/round-53-charlie-map-shadow/native-frames-v4.zip](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/native-frames-v4.zip)
- [parse-v1.txt](../assets/26/2654379e11c706a2e8e8568f0fd63168ccfa71f27b3dd1afad1c9b42797f161d.txt) — [versions/epsilon/art/previews/round-53-charlie-map-shadow/parse-v1.txt](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/parse-v1.txt)
- [preservation-v3.json](../assets/57/57b77b5f1a90105266561981ca513cf19f7d79d2e5f8d707cfddc7cb622452cc.json) — [versions/epsilon/art/previews/round-53-charlie-map-shadow/preservation-v3.json](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/preservation-v3.json)
- [preservation-v4.json](../assets/58/581bfb6cc42030635ce74ac539512bddbee2a3c2798aeddb8c3eb3731a8896ca.json) — [versions/epsilon/art/previews/round-53-charlie-map-shadow/preservation-v4.json](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/preservation-v4.json)
- [review-checks-v2.json](../assets/f9/f9f80420a5ff472ece2cd0e2984d767dffb93abf7d2c368305be2b499f804351.json) — [versions/epsilon/art/previews/round-53-charlie-map-shadow/review-checks-v2.json](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/review-checks-v2.json) · [versions/epsilon/art/previews/round-53-charlie-map-shadow/review-checks-v3.json](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/review-checks-v3.json)
- [review-checks-v2.txt](../assets/ee/eed0a89eeb5fb921c75423de12c1cdd327b1e77647e94d36158fcd1b3fead5d8.txt) — [versions/epsilon/art/previews/round-53-charlie-map-shadow/review-checks-v2.txt](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/review-checks-v2.txt)
- [review-checks-v3.txt](../assets/38/3803ab84a2b7c256169895b3fdb24c775a07f922da1965d7c04b07c539e32778.txt) — [versions/epsilon/art/previews/round-53-charlie-map-shadow/review-checks-v3.txt](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/review-checks-v3.txt)
- [review-checks-v4.json](../assets/f9/f93d26e8c4f386184d65e4faea7a2f026bbf520da4d9193ce4580f2e61d72e4f.json) — [versions/epsilon/art/previews/round-53-charlie-map-shadow/review-checks-v4.json](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/review-checks-v4.json)
- [review-checks-v4.txt](../assets/01/01bc829ac8d1c8817f6e0cff02f5fb7e24d8501c14f129b60e4c583b7fbaf3aa.txt) — [versions/epsilon/art/previews/round-53-charlie-map-shadow/review-checks-v4.txt](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/review-checks-v4.txt)
- [review-component-v2-compiler-limit.json](../assets/6a/6afd2d92ee97c132b54068ec4659fabc8e3d81729cacc434cf7fd6760a13fc19.json) — [versions/epsilon/art/previews/round-53-charlie-map-shadow/review-component-v2-compiler-limit.json](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/review-component-v2-compiler-limit.json)
- [review-native-v2.json](../assets/48/487cee88057a31dc29eb0c52eaa4345ccb48367b3db08fbbb95e244a18f99207.json) — [versions/epsilon/art/previews/round-53-charlie-map-shadow/review-native-v2.json](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/review-native-v2.json)
- [review-native-v2.txt](../assets/2d/2d0bb95665bab2d2fbf99ef8b1e5d6f718bf57851f198c40140c56b65f0d37cd.txt) — [versions/epsilon/art/previews/round-53-charlie-map-shadow/review-native-v2.txt](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/review-native-v2.txt)
- [review-native-v3.json](../assets/75/751edd34caa93ef3d0540e2afe16c0279c9b8a87419895b5c64fa0d99437b362.json) — [versions/epsilon/art/previews/round-53-charlie-map-shadow/review-native-v3.json](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/review-native-v3.json)
- [review-native-v3.txt](../assets/d7/d7363674c2d41ed1ac2b4be91635fdd016e6d60dd210173ba87d68a6cf445cd9.txt) — [versions/epsilon/art/previews/round-53-charlie-map-shadow/review-native-v3.txt](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/review-native-v3.txt)
- [review-native-v4.json](../assets/af/af53b7bcdac4de892e0a931d8fd6a63e06d908ce0f41e5be61601177cb28e485.json) — [versions/epsilon/art/previews/round-53-charlie-map-shadow/review-native-v4.json](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/review-native-v4.json)
- [review-native-v4.txt](../assets/3f/3f9a9cd09461b61fb7f7b509fd940cb8688f5a88a2e180b689821ae638480c68.txt) — [versions/epsilon/art/previews/round-53-charlie-map-shadow/review-native-v4.txt](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/review-native-v4.txt)
- [review-quick-trial1-shader-failure.json](../assets/8d/8d1b66323b5671207048a8fad655beabc40bbc13f4965f7134e3a1e9dcea777c.json) — [versions/epsilon/art/previews/round-53-charlie-map-shadow/review-quick-trial1-shader-failure.json](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/review-quick-trial1-shader-failure.json)
- [review-quick-trial1.json](../assets/ce/cebd2710ae3043d1e003c012579bbe6fed6f9611c32157b53c376b0464d35512.json) — [versions/epsilon/art/previews/round-53-charlie-map-shadow/review-quick-trial1.json](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/review-quick-trial1.json)
- [review-quick-trial1.txt](../assets/b9/b965c1321167b4b74f6c665ae4b963469bdc76e07687968c8f80e6e569fc7eec.txt) — [versions/epsilon/art/previews/round-53-charlie-map-shadow/review-quick-trial1.txt](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/review-quick-trial1.txt)
- [review-quick-trial2.json](../assets/65/65ae36a13c3a9c145e600bae58397fb9a00c56b704caab1034dda1a4d3bd76b3.json) — [versions/epsilon/art/previews/round-53-charlie-map-shadow/review-quick-trial2.json](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/review-quick-trial2.json)
- [review-quick-trial2.txt](../assets/b0/b0a4bbcacee63eb0df4c5e541f2c196e0b508a948da26b71fa3794406d6ce133.txt) — [versions/epsilon/art/previews/round-53-charlie-map-shadow/review-quick-trial2.txt](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/review-quick-trial2.txt)
- [review-source-race-v3.json](../assets/46/4650dec3fe8dbf6e642f61b7834179518d6013c13ddb5424b9bc9c54331867e7.json) — [versions/epsilon/art/previews/round-53-charlie-map-shadow/review-source-race-v3.json](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/review-source-race-v3.json)
- [review-visual-v4.json](../assets/8e/8e9bfc83e5fc81e61de8aa5c66a95eb371c63da4a16f3043787d9a1f44e5c935.json) — [versions/epsilon/art/previews/round-53-charlie-map-shadow/review-visual-v4.json](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/review-visual-v4.json)
- [suites-v2.txt](../assets/6a/6aa1257e2e1519e9c4176943ba44934e22c130efd73f6b1d031ab3ae19ff893b.txt) — [versions/epsilon/art/previews/round-53-charlie-map-shadow/suites-v2.txt](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/suites-v2.txt)
- [suites-v3.txt](../assets/8f/8f738342b0c6bb7f2d706a78a6e7aa0773b622ffddb7cb42467555299b4a2f66.txt) — [versions/epsilon/art/previews/round-53-charlie-map-shadow/suites-v3.txt](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/suites-v3.txt)
- [suites-v4.txt](../assets/26/26aff464bd6bbda677db77de365b31892cca5e57b2af03d40fcecd74e32fe427.txt) — [versions/epsilon/art/previews/round-53-charlie-map-shadow/suites-v4.txt](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/suites-v4.txt)
- [trial1-map_shadow.gd](../assets/1a/1acbd44071dfb6e3b5340b3e974865827fcb1c098a5b819ea286a85d20202a4e.gd) — [versions/epsilon/art/previews/round-53-charlie-map-shadow/trial1-map_shadow.gd](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/trial1-map_shadow.gd)
- [trial1-map_shadow.gdshader](../assets/5c/5c9a7cf63c68a71ee26cc346c46cd6099cfb8cec040fa8a7f07d8e544c86ea3e.gdshader) — [versions/epsilon/art/previews/round-53-charlie-map-shadow/trial1-map_shadow.gdshader](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/trial1-map_shadow.gdshader)
- [trial2-map_shadow.gd](../assets/06/06a70130c90a82822330014f6bac643931f17e16303038e613eea65ccb8f8be2.gd) — [versions/epsilon/art/previews/round-53-charlie-map-shadow/trial2-map_shadow.gd](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/trial2-map_shadow.gd)
- [trial2-map_shadow.gdshader](../assets/b9/b9c76d5ded0d9a1b916181b14ed11bd7f3b634b359e9ac9fd9a5c0e53aa041c1.gdshader) — [versions/epsilon/art/previews/round-53-charlie-map-shadow/trial2-map_shadow.gdshader](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/trial2-map_shadow.gdshader)
- [trial3-map_shadow.gd](../assets/dd/dd2ea559c9e78169ff2ddd22c9c6a6b90248c34d0d6663f466d25dd14e0c7066.gd) — [versions/epsilon/art/previews/round-53-charlie-map-shadow/trial3-map_shadow.gd](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/trial3-map_shadow.gd)
- [trial3-map_shadow.gdshader](../assets/c7/c70be8ca5253d6aba7acbf210246781d0bef08ca38592c1d9f99bda9056c521a.gdshader) — [versions/epsilon/art/previews/round-53-charlie-map-shadow/trial3-map_shadow.gdshader](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/trial3-map_shadow.gdshader) · [versions/epsilon/presentation/charlie2d/map_shadow.gdshader](../../versions/epsilon/presentation/charlie2d/map_shadow.gdshader)
- [map_shadow.gd](../assets/13/137ba527d51bcb858477aca5c463338c8dfedee644d94379b9be78390ccf5df3.gd) — [versions/epsilon/presentation/charlie2d/map_shadow.gd](../../versions/epsilon/presentation/charlie2d/map_shadow.gd)
- [capture_map_shadow.gd](../assets/09/09417b8f1cb572e05fd2da97a3ef50d29e8ee0fec6ddb40084bdcbb5f06a6acb.gd) — [versions/epsilon/tests/capture_map_shadow.gd](../../versions/epsilon/tests/capture_map_shadow.gd)
- [test_map_shadow.gd](../assets/38/3848d2b745b3c6fd1676cee36e26d9be4740f8893bc76ec581647fc563eb8640.gd) — [versions/epsilon/tests/test_map_shadow.gd](../../versions/epsilon/tests/test_map_shadow.gd)
- [charlie_map_shadow_archive.py](../assets/46/461450c2759739ce021c8ab1d5fab62f07e0375595ebd031cdb1912e51726336.py) — [versions/epsilon/tools/charlie_map_shadow_archive.py](../../versions/epsilon/tools/charlie_map_shadow_archive.py)

## Related documentation

- [Previous/new floor shadows through turns](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/map-shadow-v4.mp4)
- [Native head/body contact detail](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/review-east-before-after-4x-v4.png)
- [Independent final visual review](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/review-visual-v4.json)
- [Mechanism, intermediate limits and controls](../../versions/epsilon/art/previews/round-53-charlie-map-shadow/README.md)

## Archive record

185 source files, 155 distinct file contents. [Entry metadata](../entries/r24-21-charlie-map-shadow-v2.json) · [Snapshot hashes and provenance](../index.json)
