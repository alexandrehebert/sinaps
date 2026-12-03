# Fit the flank triangle and single opposite knot to every head direction

[Main changelog](../../CHANGELOG.md) · [History guide](../README.md) · [Previous change](r24-30-bandana-assembled-concepts-v3.md) · [Next change](r24-32-bandana-assembled-cloth-study-v5.md)

Integrate 32 registered cloth sprite sets on continuous opposite neck attachments, with actual native raster and recorded-turn checks against visible jumps, duplicate knots and disappearing parts.

Status: rejected. Change date: 2026-11-30.

Files first archived on 2026-11-30. This page displays immutable snapshots; source links open working files.

## What changed

Alexandre rejected the mixed generated concepts and selected one triangular side panel, usually covering the cream neck, with exactly one knot on the opposite side. The current map now uses the implemented result and keeps Bandana · B. Earlier strips, hanging bibs and generated back/flank comparisons remain archived; concept v3 is marked rejected without changing its snapshot bytes.

The exporter reuses retained coral/gold cloth paint and produces separate wrap, triangle and knot images for all 32 retained head IDs, including inspection assets for the omitted 127.5-degree study. No new generated artwork or prompt was used. Cropped templates and exact source hashes are preserved. The current selector continues to omit view-255; original head, body, slither, path and source artwork bytes are unchanged. A native plum hem delineates the narrow wrap, and the existing whole-snake outline remains in use.

At the actual flexible neck 30 native pixels behind the skull, one projected ventrolateral offset d supplies triangle root C+d and single knot root C-d. Its lateral material sign is fixed and its ventral contribution stays positive. This is an explicit 2D projection, not a new 3D simulation. There is no heading-conditioned side branch, full-garment mirror, layer swap or opacity fade. Triangle/knot planes use the continuous local neck frame, even when the head’s selected drawing faces a different direction during a turn. The wrap follows actual curved body cross sections.

Each registered sprite records its reference matrix, crop and material root. Runtime vertices remain in continuous canonical material coordinates; the selected head ID changes the fitted texture and its registered UVs. Actual geometry and paired roots therefore remain continuous across a discrete painted-head switch. A short architecture decision records why geometry/source checks alone were insufficient and why actual raster/occlusion and motion evidence are required.

Independent source/geometry verification passes 993,414 checks over 11,610 poses, with 563 full-rig and 11,052 direct garment updates across three routes, five lengths and 0/6/12px lift. All 417,960 actual triangles are finite with zero folds or degeneracy. Center/root errors are 0 px. Across 31 actual head-frame boundaries, maximum actual mesh vertex movement is 0.00013648px and root movement 0.00009651px. All 32 source sets contain actual paint near registered roots and one substantial connected knot assembly.

Native macOS Godot 4.6.3 Compatibility / Apple M1 Pro checks 32 retained head views, 31 actual painted-frame boundary pairs and 18 curved short/normal/long states. Actual painted root patches remain on opposite sides. Each knot has one substantial connected assembly; independent final part toggles change at least 96 triangle and 95 knot native pixels after head/body occlusion. The triangle covers 62 cream pixels in East and 87 in West. All 34,589 protected front-face/iris/muzzle comparisons remain exact, and pause is pixel-exact. Maximum actual painted centroid change at a frame boundary is 0.27344 native px and nearest root-paint distance 0.68299px.

A six-second 24fps close-up compares dressed left with bare right at nearest 3× from the same 192×128 native crop. It records opposite turn senses at 0.7 simulation speed. The CPU postcheck inspects all 144 original native PNG frames and 288 actual coral/gold root neighborhoods: all remain opposite; maximum root-paint distance 0.67334px and consecutive pixel-grid residual change 1.01388px. Independent visual review of the atlas, isolated parts, turn strip and representative original frames finds no duplicate knot, disappearing garment, side flip or facial crossing in these fixtures.

All 18 required Godot suites pass. The isolated exported map loads all 32 sets; all 96 decoded cloth image pixels exactly match checkout. Movement, opposed roots and the B preference persist across mode recreation. All 288 native/comparison PNG frames are CRC/SHA256 archived; H264 dimensions, six-second duration and independent decoded proof pass. Seventy-two protected source/rig/path/motion/profile states match the task baseline. The current map review is opened with a verified ready log. Artistic approval, arbitrary gameplay steering/collision/feeding and Web/phone behavior remain separate. No commit, push, deployment or external message was performed.

Alexandre subsequently rejected the v4 appearance using straight and bent North screenshots: the wrap reads as a flat strap, the triangle as a detached tab, and the knot as bulky. Its continuity, connected-knot and root-paint checks remain recorded engineering evidence; they do not establish a continuous assembled cloth surface or artistic acceptance. The subsequent assembled-cloth study v5 investigates an authored garment without changing the live renderer.

## Verification

PASS: 32 registered wrap/triangle/knot sets; 11,610 geometry/source poses, 417,960 valid triangles and 31 head-frame boundaries; native isolated roots, one knot, final visibility, cream overlap, protected face and pause; all 144 recorded frames and 288 painted roots; all 18 required suites; 96 packaged images match checkout pixels; 288 archived frames and verified movie; 72 protected source states. Independent visual review finds no blocking attachment defect in these fixtures. Final art, arbitrary gameplay and Web/phone acceptance remain open. History/factory gate reported in final delivery.

```sh
epsilon/tools/godot.sh --headless --path epsilon --script res://tools/pack_bandana_directional.gd
epsilon/tools/godot.sh --headless --path epsilon --quit-after 3 presentation/charlie_map_review.tscn
epsilon/tools/godot.sh --headless --path epsilon --script res://tests/test_bandana_directional.gd --log-file /Users/axoune/Projects/axoon/sinaps/epsilon/art/previews/round-60-bandana-directional/geometry-worker-v2.log -- --revision=worker-v2
epsilon/tools/godot.sh --path epsilon --script res://art/previews/round-60-bandana-directional/capture-trial-v1.gd
epsilon/tools/godot.sh --path epsilon --script res://tests/capture_bandana_directional.gd -- --revision=v1 --record
epsilon/tools/godot.sh --headless --path epsilon --script res://tests/capture_bandana_directional.gd -- --revision=v1 --verify-film-only
SINAPS_CHECK_REPORT_DIR=epsilon/art/previews/round-60-bandana-directional/engine-validation epsilon/tools/check_godot.sh
epsilon/tools/godot.sh --headless --path epsilon --export-pack "Web proof" /tmp/sinaps-bandana-directional-v4.pck
epsilon/tools/godot.sh --headless --path epsilon --script res://art/previews/round-60-bandana-directional/pack-probe.gd -- --reference
epsilon/tools/godot.sh --headless --path /tmp/sinaps-directional-bandana-pack-probe --quit-after 300 --script res://probe.gd
epsilon/tools/godot.sh --headless --path epsilon --script res://art/previews/round-60-bandana-directional/assemble-review.gd
python3 epsilon/art/previews/round-60-bandana-directional/archive-frames.py
swift -module-cache-path /tmp/sinaps-bandana-v1-swift-cache epsilon/tools/encode_coordination_video.swift /tmp/sinaps-bandana-directional-v1/comparison epsilon/art/previews/round-60-bandana-directional/opposed-bandana-turns-v1.mp4 24
Python SHA256 comparison of72protected head/source/rig/path/motion/profile states against original baseline
epsilon/tools/godot.sh --path epsilon --resolution 1360x920 presentation/charlie_map_review.tscn
python3 history/tools/history.py build
python3 tools/factory.py verify --session charlie-bandana-directional-v4
```

## Videos

### opposed-bandana-turns-v1.mp4

<video controls preload="metadata" src="../assets/8e/8ebaf135084c2fa696b7c2385c300d6c022b3b66fe59f9008e95cef660cdfc49.mp4" poster="../assets/97/9764c30c4c1fb06c535ce83a06dca53b4b9eb8a7a571b102c681c98e0921311b.png"></video>

[Open video](../assets/8e/8ebaf135084c2fa696b7c2385c300d6c022b3b66fe59f9008e95cef660cdfc49.mp4)

Live source: [versions/epsilon/art/previews/round-60-bandana-directional/opposed-bandana-turns-v1.mp4](../../versions/epsilon/art/previews/round-60-bandana-directional/opposed-bandana-turns-v1.mp4)

## Images and artwork

### knot-e.png

![knot-e.png](../assets/27/27e6c2d710b7293c516d5de07e2b177e516a2f84e47916405bcf38ad2be1aef4.png)

Live source: [versions/epsilon/art/exports/charlie-bandana-directional-v4/knot-e.png](../../versions/epsilon/art/exports/charlie-bandana-directional-v4/knot-e.png)

### knot-view-030.png

![knot-view-030.png](../assets/83/83bae0951008a977ae39bff6c6d0c0b90cf53e7b4d9ef798e64b0a2f56d345fe.png)

Live source: [versions/epsilon/art/exports/charlie-bandana-directional-v4/knot-view-030.png](../../versions/epsilon/art/exports/charlie-bandana-directional-v4/knot-view-030.png)

### knot-view-060.png

![knot-view-060.png](../assets/f4/f446c70d95a8dab781befd01cd41c855f6b0aec5910f9870ce558a564ea3410b.png)

Live source: [versions/epsilon/art/exports/charlie-bandana-directional-v4/knot-view-060.png](../../versions/epsilon/art/exports/charlie-bandana-directional-v4/knot-view-060.png)

### knot-view-090.png

![knot-view-090.png](../assets/c9/c9b26ed264fe0633be9a97f193c01da50c2a43e04fab694761d52a0c2d1b014e.png)

Live source: [versions/epsilon/art/exports/charlie-bandana-directional-v4/knot-view-090.png](../../versions/epsilon/art/exports/charlie-bandana-directional-v4/knot-view-090.png)

### knot-view-105.png

![knot-view-105.png](../assets/8f/8fd01b9445ecd9b1dcfd82fa95110104cb4718567b76d42a9102250609fb3c92.png)

Live source: [versions/epsilon/art/exports/charlie-bandana-directional-v4/knot-view-105.png](../../versions/epsilon/art/exports/charlie-bandana-directional-v4/knot-view-105.png)

### knot-view-120.png

![knot-view-120.png](../assets/49/49697ab8438bc51f41c4993529f4e4a856465f8945c5f9306c5b9b126cb8adde.png)

Live source: [versions/epsilon/art/exports/charlie-bandana-directional-v4/knot-view-120.png](../../versions/epsilon/art/exports/charlie-bandana-directional-v4/knot-view-120.png)

### knot-view-135.png

![knot-view-135.png](../assets/0e/0e2f961883585ffbb09bdd95868ad64dca6ff656cb06ca385b996554d0f4ae83.png)

Live source: [versions/epsilon/art/exports/charlie-bandana-directional-v4/knot-view-135.png](../../versions/epsilon/art/exports/charlie-bandana-directional-v4/knot-view-135.png)

### knot-view-150.png

![knot-view-150.png](../assets/4c/4c6688ac68c36a4236ec702f4cd047d2c649728c2362465a038a5098eb60c4ef.png)

Live source: [versions/epsilon/art/exports/charlie-bandana-directional-v4/knot-view-150.png](../../versions/epsilon/art/exports/charlie-bandana-directional-v4/knot-view-150.png)

### knot-view-180.png

![knot-view-180.png](../assets/64/645d54c725079ee8ad325faedd6c78a2cd6e01875e123a10c8876c67d1509614.png)

Live source: [versions/epsilon/art/exports/charlie-bandana-directional-v4/knot-view-180.png](../../versions/epsilon/art/exports/charlie-bandana-directional-v4/knot-view-180.png)

### knot-view-195.png

![knot-view-195.png](../assets/8e/8e7f70e601e797db2123a26942dabbb0ab291d119cf471100483389a248b0abc.png)

Live source: [versions/epsilon/art/exports/charlie-bandana-directional-v4/knot-view-195.png](../../versions/epsilon/art/exports/charlie-bandana-directional-v4/knot-view-195.png)

### knot-view-210.png

![knot-view-210.png](../assets/c5/c5734fbab988c16154dc6994f0ad81e94d1b6370c186e64f7291b09b62ea4779.png)

Live source: [versions/epsilon/art/exports/charlie-bandana-directional-v4/knot-view-210.png](../../versions/epsilon/art/exports/charlie-bandana-directional-v4/knot-view-210.png)

### knot-view-240.png

![knot-view-240.png](../assets/8d/8d4029b58e24d770d38c246b1182b0c5cece326a4cf5f312d3fdf4a99484da7f.png)

Live source: [versions/epsilon/art/exports/charlie-bandana-directional-v4/knot-view-240.png](../../versions/epsilon/art/exports/charlie-bandana-directional-v4/knot-view-240.png)

### knot-view-255.png

![knot-view-255.png](../assets/1c/1c6badba1947261766ada4f05f7ae58da3f0f87916f9235c9c960d9b42050d59.png)

Live source: [versions/epsilon/art/exports/charlie-bandana-directional-v4/knot-view-255.png](../../versions/epsilon/art/exports/charlie-bandana-directional-v4/knot-view-255.png)

### knot-view-270.png

![knot-view-270.png](../assets/46/46c8c60b25ed97650f92b103452f9ecc5ab28c6b5826e7f0ff45c7cbbbc0e11a.png)

Live source: [versions/epsilon/art/exports/charlie-bandana-directional-v4/knot-view-270.png](../../versions/epsilon/art/exports/charlie-bandana-directional-v4/knot-view-270.png)

### knot-view-300.png

![knot-view-300.png](../assets/75/7578648cca0c2dcaae4bf8ae06d9cb9a1793daba89fa4487818cd4429d23d45d.png)

Live source: [versions/epsilon/art/exports/charlie-bandana-directional-v4/knot-view-300.png](../../versions/epsilon/art/exports/charlie-bandana-directional-v4/knot-view-300.png)

### knot-view-330.png

![knot-view-330.png](../assets/94/945e2baa655bf420adc85a69841628d7ff174e9295f4e459c91a1798dcf97374.png)

Live source: [versions/epsilon/art/exports/charlie-bandana-directional-v4/knot-view-330.png](../../versions/epsilon/art/exports/charlie-bandana-directional-v4/knot-view-330.png)

### knot-view-360.png

![knot-view-360.png](../assets/93/93efbf95cfa903c17387374d905a51204d50d24ba34c2ec8dbecb3bbeda5f55b.png)

Live source: [versions/epsilon/art/exports/charlie-bandana-directional-v4/knot-view-360.png](../../versions/epsilon/art/exports/charlie-bandana-directional-v4/knot-view-360.png)

### knot-view-390.png

![knot-view-390.png](../assets/05/05d7c7fceb5e0d3b77ecef61322bd7e194d3f94a737f6ac0a35038f017b31b53.png)

Live source: [versions/epsilon/art/exports/charlie-bandana-directional-v4/knot-view-390.png](../../versions/epsilon/art/exports/charlie-bandana-directional-v4/knot-view-390.png)

### knot-view-420.png

![knot-view-420.png](../assets/ab/ab420eb9056f561179726d97d477258522b260933dad403c6162d15db48665a9.png)

Live source: [versions/epsilon/art/exports/charlie-bandana-directional-v4/knot-view-420.png](../../versions/epsilon/art/exports/charlie-bandana-directional-v4/knot-view-420.png)

### knot-view-450.png

![knot-view-450.png](../assets/01/0130b807e6276998bc2c6e5974f91a8692df854bbffc5164ecdd3a333a52f02a.png)

Live source: [versions/epsilon/art/exports/charlie-bandana-directional-v4/knot-view-450.png](../../versions/epsilon/art/exports/charlie-bandana-directional-v4/knot-view-450.png)

### knot-view-465.png

![knot-view-465.png](../assets/3f/3ff870fea9cc8402cd612475e6fef0228c452386b6f31cb90117cc1f1cc073d7.png)

Live source: [versions/epsilon/art/exports/charlie-bandana-directional-v4/knot-view-465.png](../../versions/epsilon/art/exports/charlie-bandana-directional-v4/knot-view-465.png)

### knot-view-480.png

![knot-view-480.png](../assets/19/191bb32f80f246e241f92a2dd51195c6df3615300d5bf8dbe2e263992e3d1930.png)

Live source: [versions/epsilon/art/exports/charlie-bandana-directional-v4/knot-view-480.png](../../versions/epsilon/art/exports/charlie-bandana-directional-v4/knot-view-480.png)

### knot-view-495.png

![knot-view-495.png](../assets/84/8469277a0c3e14f5866a668b58793a7be2c95cb1043275270573eb973ab2a101.png)

Live source: [versions/epsilon/art/exports/charlie-bandana-directional-v4/knot-view-495.png](../../versions/epsilon/art/exports/charlie-bandana-directional-v4/knot-view-495.png)

### knot-view-510.png

![knot-view-510.png](../assets/b6/b658e39201d5fd7643d9ca359baf4a3b208788115d0cb68483cc95402a22554e.png)

Live source: [versions/epsilon/art/exports/charlie-bandana-directional-v4/knot-view-510.png](../../versions/epsilon/art/exports/charlie-bandana-directional-v4/knot-view-510.png)

### knot-view-540.png

![knot-view-540.png](../assets/20/206156140f7e3c6bb22873cf48f684852c139b7eaa541d8963e9d83462b4bcd3.png)

Live source: [versions/epsilon/art/exports/charlie-bandana-directional-v4/knot-view-540.png](../../versions/epsilon/art/exports/charlie-bandana-directional-v4/knot-view-540.png)

### knot-view-570.png

![knot-view-570.png](../assets/f6/f6ef0e47cd1bd93b8b46807e39caffb0d21ef95b771be820ab265c288fa3b31f.png)

Live source: [versions/epsilon/art/exports/charlie-bandana-directional-v4/knot-view-570.png](../../versions/epsilon/art/exports/charlie-bandana-directional-v4/knot-view-570.png)

### knot-view-585.png

![knot-view-585.png](../assets/77/774ad88b5615ad40849806ce0cb67038d56b87e568c2c9faacb6172872a5e130.png)

Live source: [versions/epsilon/art/exports/charlie-bandana-directional-v4/knot-view-585.png](../../versions/epsilon/art/exports/charlie-bandana-directional-v4/knot-view-585.png)

### knot-view-600.png

![knot-view-600.png](../assets/90/9002b91651bc475064a65a38b967425bd147dc0c43248e10cba2b189b06996b9.png)

Live source: [versions/epsilon/art/exports/charlie-bandana-directional-v4/knot-view-600.png](../../versions/epsilon/art/exports/charlie-bandana-directional-v4/knot-view-600.png)

### knot-view-615.png

![knot-view-615.png](../assets/4b/4bcde6e622ea1bcf4099b8a4352cd14e22b489fbd983a0a9e368c78e50005cd0.png)

Live source: [versions/epsilon/art/exports/charlie-bandana-directional-v4/knot-view-615.png](../../versions/epsilon/art/exports/charlie-bandana-directional-v4/knot-view-615.png)

### knot-view-630.png

![knot-view-630.png](../assets/31/31c42b2d0f25965eac68715318d391e18a013adc4b22edc3ee61c058ca081f8a.png)

Live source: [versions/epsilon/art/exports/charlie-bandana-directional-v4/knot-view-630.png](../../versions/epsilon/art/exports/charlie-bandana-directional-v4/knot-view-630.png)

### knot-view-660.png

![knot-view-660.png](../assets/46/46d1b2fdf5ecd5a0ea1599eabc0ed00b5fc61e2bebd367f190ef186f76d23219.png)

Live source: [versions/epsilon/art/exports/charlie-bandana-directional-v4/knot-view-660.png](../../versions/epsilon/art/exports/charlie-bandana-directional-v4/knot-view-660.png)

### knot-view-690.png

![knot-view-690.png](../assets/4a/4a80486accf9b6b4d3c213b48c1ea1e804595cb485197a8f8feacf7812af7e0b.png)

Live source: [versions/epsilon/art/exports/charlie-bandana-directional-v4/knot-view-690.png](../../versions/epsilon/art/exports/charlie-bandana-directional-v4/knot-view-690.png)

### triangle-e.png

![triangle-e.png](../assets/37/3781692626f7abea0b403674616060313201f59bf238cca60f642da5e820dc6a.png)

Live source: [versions/epsilon/art/exports/charlie-bandana-directional-v4/triangle-e.png](../../versions/epsilon/art/exports/charlie-bandana-directional-v4/triangle-e.png)

### triangle-view-030.png

![triangle-view-030.png](../assets/15/15c2dea41bcb0d9512e3bf7f7c118c03196385eaeeb4dbe3cb1c9ca68a5ba6c4.png)

Live source: [versions/epsilon/art/exports/charlie-bandana-directional-v4/triangle-view-030.png](../../versions/epsilon/art/exports/charlie-bandana-directional-v4/triangle-view-030.png)

### triangle-view-060.png

![triangle-view-060.png](../assets/46/4638ae1aa2ab8d5efd83b05524eb762299eb3ffe4f3fbd237b128ce84a7aaf26.png)

Live source: [versions/epsilon/art/exports/charlie-bandana-directional-v4/triangle-view-060.png](../../versions/epsilon/art/exports/charlie-bandana-directional-v4/triangle-view-060.png)

### triangle-view-090.png

![triangle-view-090.png](../assets/31/31a0ab965302760c1616152d63b77104d898a1429ea86256ca539815a11fadeb.png)

Live source: [versions/epsilon/art/exports/charlie-bandana-directional-v4/triangle-view-090.png](../../versions/epsilon/art/exports/charlie-bandana-directional-v4/triangle-view-090.png)

### triangle-view-105.png

![triangle-view-105.png](../assets/0a/0a3f273f0f8d26dfa0b8dd5b1e9ede491d4004e3a4335e73bb9b78b3be570f2a.png)

Live source: [versions/epsilon/art/exports/charlie-bandana-directional-v4/triangle-view-105.png](../../versions/epsilon/art/exports/charlie-bandana-directional-v4/triangle-view-105.png)

### triangle-view-120.png

![triangle-view-120.png](../assets/b7/b747b1bf0eda05e5cb2b720bfcfc0b68fa50b00c023780876da48e122e570785.png)

Live source: [versions/epsilon/art/exports/charlie-bandana-directional-v4/triangle-view-120.png](../../versions/epsilon/art/exports/charlie-bandana-directional-v4/triangle-view-120.png)

### triangle-view-135.png

![triangle-view-135.png](../assets/bd/bde16eec308d525c812d280c6df6c364062b0511feb40181d0faac5857355942.png)

Live source: [versions/epsilon/art/exports/charlie-bandana-directional-v4/triangle-view-135.png](../../versions/epsilon/art/exports/charlie-bandana-directional-v4/triangle-view-135.png)

### triangle-view-150.png

![triangle-view-150.png](../assets/29/291084e1418a7f18dc97c1651b8496d44dbe6c6608d3a1fe6612f1af18efb80d.png)

Live source: [versions/epsilon/art/exports/charlie-bandana-directional-v4/triangle-view-150.png](../../versions/epsilon/art/exports/charlie-bandana-directional-v4/triangle-view-150.png)

### triangle-view-180.png

![triangle-view-180.png](../assets/80/80e09436b1b6925930140e441c6148249bf82f674441ff469500da0fc9d13208.png)

Live source: [versions/epsilon/art/exports/charlie-bandana-directional-v4/triangle-view-180.png](../../versions/epsilon/art/exports/charlie-bandana-directional-v4/triangle-view-180.png)

### triangle-view-195.png

![triangle-view-195.png](../assets/e8/e83378b28cfc9b7dd3fa6164a5b23b4a27e798d0f013f6e5226c5291894068a0.png)

Live source: [versions/epsilon/art/exports/charlie-bandana-directional-v4/triangle-view-195.png](../../versions/epsilon/art/exports/charlie-bandana-directional-v4/triangle-view-195.png)

### triangle-view-210.png

![triangle-view-210.png](../assets/b7/b7e195aa39533f97041e79ef30da04f0754c2eef54f112185d471fc99c237a93.png)

Live source: [versions/epsilon/art/exports/charlie-bandana-directional-v4/triangle-view-210.png](../../versions/epsilon/art/exports/charlie-bandana-directional-v4/triangle-view-210.png)

### triangle-view-240.png

![triangle-view-240.png](../assets/7c/7cf254d827cd7bff33e14ba6bc8f4fe4f1055717ee1fe8c58d5b63108d461be6.png)

Live source: [versions/epsilon/art/exports/charlie-bandana-directional-v4/triangle-view-240.png](../../versions/epsilon/art/exports/charlie-bandana-directional-v4/triangle-view-240.png)

### triangle-view-255.png

![triangle-view-255.png](../assets/bb/bbe482e5579d173e73849fb831cdba1a411aa2c99fbf0a9d6d006f26af85a241.png)

Live source: [versions/epsilon/art/exports/charlie-bandana-directional-v4/triangle-view-255.png](../../versions/epsilon/art/exports/charlie-bandana-directional-v4/triangle-view-255.png)

### triangle-view-270.png

![triangle-view-270.png](../assets/ec/ec6e853b5a83e4ddef6a7d4c85bd7d023bf13ff42a5a5d1c5ead916b0f40d9bc.png)

Live source: [versions/epsilon/art/exports/charlie-bandana-directional-v4/triangle-view-270.png](../../versions/epsilon/art/exports/charlie-bandana-directional-v4/triangle-view-270.png)

### triangle-view-300.png

![triangle-view-300.png](../assets/46/464777dc01e87c49ccb25a9ca7c4e7b1147dd406db881e2e43d0cf75800ccef8.png)

Live source: [versions/epsilon/art/exports/charlie-bandana-directional-v4/triangle-view-300.png](../../versions/epsilon/art/exports/charlie-bandana-directional-v4/triangle-view-300.png)

### triangle-view-330.png

![triangle-view-330.png](../assets/72/72fe3e8fdb8e72f35c8f16fc7aea6a8955c503d4a71d8a8d7d3b5610990cbd33.png)

Live source: [versions/epsilon/art/exports/charlie-bandana-directional-v4/triangle-view-330.png](../../versions/epsilon/art/exports/charlie-bandana-directional-v4/triangle-view-330.png)

### triangle-view-360.png

![triangle-view-360.png](../assets/08/0846ca75273c2bb8f4ab412593f257ec8e3f94ebb3cb58fd82d3a4c6cef66d7c.png)

Live source: [versions/epsilon/art/exports/charlie-bandana-directional-v4/triangle-view-360.png](../../versions/epsilon/art/exports/charlie-bandana-directional-v4/triangle-view-360.png)

### triangle-view-390.png

![triangle-view-390.png](../assets/e3/e3aedc4c92f42725b7cc997009135d723bb2bd648ef76b0b1e46b40ca5302c8e.png)

Live source: [versions/epsilon/art/exports/charlie-bandana-directional-v4/triangle-view-390.png](../../versions/epsilon/art/exports/charlie-bandana-directional-v4/triangle-view-390.png)

### triangle-view-420.png

![triangle-view-420.png](../assets/2c/2c561d159f6765c5782cea0431cf4e826fbed4f1033d9c894f4369fed4e02824.png)

Live source: [versions/epsilon/art/exports/charlie-bandana-directional-v4/triangle-view-420.png](../../versions/epsilon/art/exports/charlie-bandana-directional-v4/triangle-view-420.png)

### triangle-view-450.png

![triangle-view-450.png](../assets/23/2348060c91c109985dae2d1795a90864df0c93b3b67cdd14d1696f8b82628ecf.png)

Live source: [versions/epsilon/art/exports/charlie-bandana-directional-v4/triangle-view-450.png](../../versions/epsilon/art/exports/charlie-bandana-directional-v4/triangle-view-450.png)

### triangle-view-465.png

![triangle-view-465.png](../assets/3b/3baa8df130e7a2506155114ed539cd239e862f1b75bda7ca207982c606172fe6.png)

Live source: [versions/epsilon/art/exports/charlie-bandana-directional-v4/triangle-view-465.png](../../versions/epsilon/art/exports/charlie-bandana-directional-v4/triangle-view-465.png)

### triangle-view-480.png

![triangle-view-480.png](../assets/56/566e2fd460825d2bec203a6af18714cc3af1ecb48d153db672acc4e9b9652691.png)

Live source: [versions/epsilon/art/exports/charlie-bandana-directional-v4/triangle-view-480.png](../../versions/epsilon/art/exports/charlie-bandana-directional-v4/triangle-view-480.png)

### triangle-view-495.png

![triangle-view-495.png](../assets/f5/f53752e5be3787d2a623a2f36d7f42d42fcb8d9619ed24d5e9e10d4b20ebb02e.png)

Live source: [versions/epsilon/art/exports/charlie-bandana-directional-v4/triangle-view-495.png](../../versions/epsilon/art/exports/charlie-bandana-directional-v4/triangle-view-495.png)

### triangle-view-510.png

![triangle-view-510.png](../assets/26/26f365b9312c22fd19498634c733ec15e39fbf4084e981f85bbe930fbe9017fb.png)

Live source: [versions/epsilon/art/exports/charlie-bandana-directional-v4/triangle-view-510.png](../../versions/epsilon/art/exports/charlie-bandana-directional-v4/triangle-view-510.png)

### triangle-view-540.png

![triangle-view-540.png](../assets/8c/8c8c10e5e49dff34cd5955533a7c9f16f272784018f828462fc646fb7c93da65.png)

Live source: [versions/epsilon/art/exports/charlie-bandana-directional-v4/triangle-view-540.png](../../versions/epsilon/art/exports/charlie-bandana-directional-v4/triangle-view-540.png)

### triangle-view-570.png

![triangle-view-570.png](../assets/db/dbbe775937baf8f5c08e03bafc7e7116ffa9c2f05b656782e699014ecca48e49.png)

Live source: [versions/epsilon/art/exports/charlie-bandana-directional-v4/triangle-view-570.png](../../versions/epsilon/art/exports/charlie-bandana-directional-v4/triangle-view-570.png)

### triangle-view-585.png

![triangle-view-585.png](../assets/fb/fb7fcdf2fea04a809e4712fb121e322cedd678fd8a739811673924a692a5a34f.png)

Live source: [versions/epsilon/art/exports/charlie-bandana-directional-v4/triangle-view-585.png](../../versions/epsilon/art/exports/charlie-bandana-directional-v4/triangle-view-585.png)

### triangle-view-600.png

![triangle-view-600.png](../assets/9a/9ad6ea72c98ab6fa3a85200c931e78d964f02bb3355e53f840b8bbc740ce9cb9.png)

Live source: [versions/epsilon/art/exports/charlie-bandana-directional-v4/triangle-view-600.png](../../versions/epsilon/art/exports/charlie-bandana-directional-v4/triangle-view-600.png)

### triangle-view-615.png

![triangle-view-615.png](../assets/99/99b04b2d83ef564a3df7abfb35c85f1eabf3473a1080892bb91ce35f2eaa13c6.png)

Live source: [versions/epsilon/art/exports/charlie-bandana-directional-v4/triangle-view-615.png](../../versions/epsilon/art/exports/charlie-bandana-directional-v4/triangle-view-615.png)

### triangle-view-630.png

![triangle-view-630.png](../assets/84/84e122befbeb50a5b8076ad7bd1e9205235bf37c14be72fa9dd060be8111d3ae.png)

Live source: [versions/epsilon/art/exports/charlie-bandana-directional-v4/triangle-view-630.png](../../versions/epsilon/art/exports/charlie-bandana-directional-v4/triangle-view-630.png)

### triangle-view-660.png

![triangle-view-660.png](../assets/a0/a0f1e4ea8e131cf3b3c465e929c0fd3c53e6eb921a190792eb596d5d35d4232d.png)

Live source: [versions/epsilon/art/exports/charlie-bandana-directional-v4/triangle-view-660.png](../../versions/epsilon/art/exports/charlie-bandana-directional-v4/triangle-view-660.png)

### triangle-view-690.png

![triangle-view-690.png](../assets/f7/f7a39b4434ef5e74f1a0780f556130691bb853a638f11ad9ee6e63da48985d8b.png)

Live source: [versions/epsilon/art/exports/charlie-bandana-directional-v4/triangle-view-690.png](../../versions/epsilon/art/exports/charlie-bandana-directional-v4/triangle-view-690.png)

### wrap-e.png

![wrap-e.png](../assets/56/5604039efe8348b2dfaddb9ac473486ba96a51c82b25a37c38b679d676a2267b.png)

Live source: [versions/epsilon/art/exports/charlie-bandana-directional-v4/wrap-e.png](../../versions/epsilon/art/exports/charlie-bandana-directional-v4/wrap-e.png)

### wrap-view-030.png

![wrap-view-030.png](../assets/cc/cc3b31e6cd0733bb399553ea10dbcc802013739884ad83433ad4b762335a71dd.png)

Live source: [versions/epsilon/art/exports/charlie-bandana-directional-v4/wrap-view-030.png](../../versions/epsilon/art/exports/charlie-bandana-directional-v4/wrap-view-030.png)

### wrap-view-060.png

![wrap-view-060.png](../assets/56/565bb427325b898171e68ab59485efc161498ce8c9414d886c4dc8d5950044a3.png)

Live source: [versions/epsilon/art/exports/charlie-bandana-directional-v4/wrap-view-060.png](../../versions/epsilon/art/exports/charlie-bandana-directional-v4/wrap-view-060.png)

### wrap-view-090.png

![wrap-view-090.png](../assets/20/20d895a2cd4c510facf3d0b08581cbb8b2589a59528127862a53f227a6a98c32.png)

Live source: [versions/epsilon/art/exports/charlie-bandana-directional-v4/wrap-view-090.png](../../versions/epsilon/art/exports/charlie-bandana-directional-v4/wrap-view-090.png)

### wrap-view-105.png

![wrap-view-105.png](../assets/9a/9a623e8c2c731436baa65691cbc30c7cb378c96eecc3acff4aa0210be20dc948.png)

Live source: [versions/epsilon/art/exports/charlie-bandana-directional-v4/wrap-view-105.png](../../versions/epsilon/art/exports/charlie-bandana-directional-v4/wrap-view-105.png)

### wrap-view-120.png

![wrap-view-120.png](../assets/b1/b130ca8cc42cd36a18c4e119da640574fdb7da45210bdb6adf1dfbb740ebb9e7.png)

Live source: [versions/epsilon/art/exports/charlie-bandana-directional-v4/wrap-view-120.png](../../versions/epsilon/art/exports/charlie-bandana-directional-v4/wrap-view-120.png)

### wrap-view-135.png

![wrap-view-135.png](../assets/ab/ab0febd980c382b03a54fcd30a521a1cc4e85af1b1ee94599edd524f2da847d5.png)

Live source: [versions/epsilon/art/exports/charlie-bandana-directional-v4/wrap-view-135.png](../../versions/epsilon/art/exports/charlie-bandana-directional-v4/wrap-view-135.png)

### wrap-view-150.png

![wrap-view-150.png](../assets/83/83cfb9dcee4b7c960745e156d9da942eebfc1103188ccb63423a350276909a68.png)

Live source: [versions/epsilon/art/exports/charlie-bandana-directional-v4/wrap-view-150.png](../../versions/epsilon/art/exports/charlie-bandana-directional-v4/wrap-view-150.png)

### wrap-view-180.png

![wrap-view-180.png](../assets/fe/fea57022626ec168bd8e7ac426b3944ac0d3c54a2209380c94678f834ebaa388.png)

Live source: [versions/epsilon/art/exports/charlie-bandana-directional-v4/wrap-view-180.png](../../versions/epsilon/art/exports/charlie-bandana-directional-v4/wrap-view-180.png)

### wrap-view-195.png

![wrap-view-195.png](../assets/32/32c8a824bb82e826f366b4c8007bac734f22019499de1f7c7b26b5455ed5d385.png)

Live source: [versions/epsilon/art/exports/charlie-bandana-directional-v4/wrap-view-195.png](../../versions/epsilon/art/exports/charlie-bandana-directional-v4/wrap-view-195.png)

### wrap-view-210.png

![wrap-view-210.png](../assets/09/09ebfee00e41fa0f4d856afec3ae9971023e654a2d762e6910f55ac658baa00c.png)

Live source: [versions/epsilon/art/exports/charlie-bandana-directional-v4/wrap-view-210.png](../../versions/epsilon/art/exports/charlie-bandana-directional-v4/wrap-view-210.png)

### wrap-view-240.png

![wrap-view-240.png](../assets/00/001888971bd6ea55782aec5b5d0387988eff8ba8130f49c8a830753ac9c82457.png)

Live source: [versions/epsilon/art/exports/charlie-bandana-directional-v4/wrap-view-240.png](../../versions/epsilon/art/exports/charlie-bandana-directional-v4/wrap-view-240.png)

### wrap-view-255.png

![wrap-view-255.png](../assets/0f/0ff21e784bbbd29e264eda2edef7ec0cac54cdda1777ff3853de35b7166a5626.png)

Live source: [versions/epsilon/art/exports/charlie-bandana-directional-v4/wrap-view-255.png](../../versions/epsilon/art/exports/charlie-bandana-directional-v4/wrap-view-255.png)

### wrap-view-270.png

![wrap-view-270.png](../assets/0e/0e0b6f45281752da3b0b7c3fc097e6a70bf482f66808d406d824410a48d37c2a.png)

Live source: [versions/epsilon/art/exports/charlie-bandana-directional-v4/wrap-view-270.png](../../versions/epsilon/art/exports/charlie-bandana-directional-v4/wrap-view-270.png)

### wrap-view-300.png

![wrap-view-300.png](../assets/ba/ba3b14dc01c9197355c7c2074614319a3ce8ff7a4dd4f835a652f0e4343c21d9.png)

Live source: [versions/epsilon/art/exports/charlie-bandana-directional-v4/wrap-view-300.png](../../versions/epsilon/art/exports/charlie-bandana-directional-v4/wrap-view-300.png)

### wrap-view-330.png

![wrap-view-330.png](../assets/2a/2a38d379e310a54cd23b96d853345cadf05846e42b6c098399f7da150eb2f4c1.png)

Live source: [versions/epsilon/art/exports/charlie-bandana-directional-v4/wrap-view-330.png](../../versions/epsilon/art/exports/charlie-bandana-directional-v4/wrap-view-330.png)

### wrap-view-360.png

![wrap-view-360.png](../assets/f0/f0c65adeec9d4029e465683c4acf3694d237c2cedeb6ff04f3f3a34e69bc50b6.png)

Live source: [versions/epsilon/art/exports/charlie-bandana-directional-v4/wrap-view-360.png](../../versions/epsilon/art/exports/charlie-bandana-directional-v4/wrap-view-360.png)

### wrap-view-390.png

![wrap-view-390.png](../assets/57/579cd7ad6e4451620201161450dcc12057fdfd56443fbaf5d756c3930c423445.png)

Live source: [versions/epsilon/art/exports/charlie-bandana-directional-v4/wrap-view-390.png](../../versions/epsilon/art/exports/charlie-bandana-directional-v4/wrap-view-390.png)

### wrap-view-420.png

![wrap-view-420.png](../assets/78/788328f57e9a48d1e1465333dc8e34d24a1ce0470d5cc3c54d829b2b8879321c.png)

Live source: [versions/epsilon/art/exports/charlie-bandana-directional-v4/wrap-view-420.png](../../versions/epsilon/art/exports/charlie-bandana-directional-v4/wrap-view-420.png)

### wrap-view-450.png

![wrap-view-450.png](../assets/ea/ea09b89e9772d7b622ca9a2ef77ae5bc5f861ccd84c7c804fdcfae9f73de618a.png)

Live source: [versions/epsilon/art/exports/charlie-bandana-directional-v4/wrap-view-450.png](../../versions/epsilon/art/exports/charlie-bandana-directional-v4/wrap-view-450.png)

### wrap-view-465.png

![wrap-view-465.png](../assets/e8/e8d4e7561bcb2a4b455f224b46168e5ae4d321857cb68202d1a6c4eca73f485b.png)

Live source: [versions/epsilon/art/exports/charlie-bandana-directional-v4/wrap-view-465.png](../../versions/epsilon/art/exports/charlie-bandana-directional-v4/wrap-view-465.png)

### wrap-view-480.png

![wrap-view-480.png](../assets/42/424ec96dc2f0b4f136f8f67ea7a91981af2d84b6193ba1ad5d4669d2e495a548.png)

Live source: [versions/epsilon/art/exports/charlie-bandana-directional-v4/wrap-view-480.png](../../versions/epsilon/art/exports/charlie-bandana-directional-v4/wrap-view-480.png)

### wrap-view-495.png

![wrap-view-495.png](../assets/64/641214e64bec6e667d530cd56a794268e6b289394816436f7536b42dae902a82.png)

Live source: [versions/epsilon/art/exports/charlie-bandana-directional-v4/wrap-view-495.png](../../versions/epsilon/art/exports/charlie-bandana-directional-v4/wrap-view-495.png)

### wrap-view-510.png

![wrap-view-510.png](../assets/b2/b289954de31f116cac1bf12086b7a87ad8070fd881b8ccd9e6a1eb49a29dd38e.png)

Live source: [versions/epsilon/art/exports/charlie-bandana-directional-v4/wrap-view-510.png](../../versions/epsilon/art/exports/charlie-bandana-directional-v4/wrap-view-510.png)

### wrap-view-540.png

![wrap-view-540.png](../assets/72/72babb123c215070cdf64d42f481b345b1309a1ab592292a788ef52e701f2fc4.png)

Live source: [versions/epsilon/art/exports/charlie-bandana-directional-v4/wrap-view-540.png](../../versions/epsilon/art/exports/charlie-bandana-directional-v4/wrap-view-540.png)

### wrap-view-570.png

![wrap-view-570.png](../assets/36/3629171c3bcb21d5465edc502763c5cd1ad0cbfcf67504886bc91058472b0184.png)

Live source: [versions/epsilon/art/exports/charlie-bandana-directional-v4/wrap-view-570.png](../../versions/epsilon/art/exports/charlie-bandana-directional-v4/wrap-view-570.png)

### wrap-view-585.png

![wrap-view-585.png](../assets/ad/adcb18fcb61047046e9ab1a1f0cd4a6d7d5cd21a3178bf0d2009a8ec87c44f78.png)

Live source: [versions/epsilon/art/exports/charlie-bandana-directional-v4/wrap-view-585.png](../../versions/epsilon/art/exports/charlie-bandana-directional-v4/wrap-view-585.png)

### wrap-view-600.png

![wrap-view-600.png](../assets/5d/5d8e1c27771c0cf30c092162c49dc898e6baa9a0442d3d932d7fa319c0bc1ac9.png)

Live source: [versions/epsilon/art/exports/charlie-bandana-directional-v4/wrap-view-600.png](../../versions/epsilon/art/exports/charlie-bandana-directional-v4/wrap-view-600.png)

### wrap-view-615.png

![wrap-view-615.png](../assets/54/54477b305baae13e3b9af37e93e754dfc1e8f74999cd5758704dcbd0ade8207a.png)

Live source: [versions/epsilon/art/exports/charlie-bandana-directional-v4/wrap-view-615.png](../../versions/epsilon/art/exports/charlie-bandana-directional-v4/wrap-view-615.png)

### wrap-view-630.png

![wrap-view-630.png](../assets/e3/e39ba1e26f2958407809f55a9a848193a78f03ac2cbe6044c7eaf21e01cbaf16.png)

Live source: [versions/epsilon/art/exports/charlie-bandana-directional-v4/wrap-view-630.png](../../versions/epsilon/art/exports/charlie-bandana-directional-v4/wrap-view-630.png)

### wrap-view-660.png

![wrap-view-660.png](../assets/ac/ac52d2b09fd15e87faa3793ebd30b68b7bbd6fb897c85e6ec19eeb345f1ebba9.png)

Live source: [versions/epsilon/art/exports/charlie-bandana-directional-v4/wrap-view-660.png](../../versions/epsilon/art/exports/charlie-bandana-directional-v4/wrap-view-660.png)

### wrap-view-690.png

![wrap-view-690.png](../assets/38/38d87787c4e3a507b65031d815a7566c5fdc0ff8a596b92c51fa71d4eef82395.png)

Live source: [versions/epsilon/art/exports/charlie-bandana-directional-v4/wrap-view-690.png](../../versions/epsilon/art/exports/charlie-bandana-directional-v4/wrap-view-690.png)

### bandana-collar.png

![bandana-collar.png](../assets/c0/c0d787d03f395a2dd64f9df65ec8c2e2b3ed52814c861a5906a34ed2dfd363cc.png)

Live source: [versions/epsilon/art/exports/snake-rig-v2/bandana-collar.png](../../versions/epsilon/art/exports/snake-rig-v2/bandana-collar.png)

### bandana-master.png

![bandana-master.png](../assets/fa/faf81df6cef17eebb9a523922affd9e540b44fda5c3b6e80a629610b029c3ff0.png)

Live source: [versions/epsilon/art/exports/snake-rig-v2/bandana-master.png](../../versions/epsilon/art/exports/snake-rig-v2/bandana-master.png)

### bandana-tip-1.png

![bandana-tip-1.png](../assets/4b/4b255ee0f66da4e409752db56f50eccad55266cfcd9c0421de6f6d476fe72db4.png)

Live source: [versions/epsilon/art/exports/snake-rig-v2/bandana-tip-1.png](../../versions/epsilon/art/exports/snake-rig-v2/bandana-tip-1.png)

### desktop-bandana-v1.png

![desktop-bandana-v1.png](../assets/db/db12a4a124256e50ec7203ae31b0397956914ca97504c72482f442aacb048a0c.png)

Live source: [versions/epsilon/art/previews/round-60-bandana-directional/desktop-bandana-v1.png](../../versions/epsilon/art/previews/round-60-bandana-directional/desktop-bandana-v1.png)

### directions-trial-v1.png

![directions-trial-v1.png](../assets/2d/2d2ca303495656dbcf91db1fa7cadc5ee76760be167aac1722fbd4eb131c8044.png)

Live source: [versions/epsilon/art/previews/round-60-bandana-directional/directions-trial-v1.png](../../versions/epsilon/art/previews/round-60-bandana-directional/directions-trial-v1.png)

### east-detail-nearest4x-v1.png

![east-detail-nearest4x-v1.png](../assets/e0/e054f7c42dfaf1cc08defc85d46284eb01fdd415496b498f7a7e1bf9a698616c.png)

Live source: [versions/epsilon/art/previews/round-60-bandana-directional/east-detail-nearest4x-v1.png](../../versions/epsilon/art/previews/round-60-bandana-directional/east-detail-nearest4x-v1.png)

### map-route-0-v1.png

![map-route-0-v1.png](../assets/b5/b5f4f06cb667c25c6cd5a5ae5d9f538c792546bcfd1bf98065a4e4b9cb4d135e.png)

Live source: [versions/epsilon/art/previews/round-60-bandana-directional/map-route-0-v1.png](../../versions/epsilon/art/previews/round-60-bandana-directional/map-route-0-v1.png)

### map-route-1-v1.png

![map-route-1-v1.png](../assets/a3/a385c43e8286a9d05081a2029ca80163b64f3533298238925f42388afa3132e8.png)

Live source: [versions/epsilon/art/previews/round-60-bandana-directional/map-route-1-v1.png](../../versions/epsilon/art/previews/round-60-bandana-directional/map-route-1-v1.png)

### map-route-2-v1.png

![map-route-2-v1.png](../assets/a0/a0a08c6cc2728c6137828efd8830282fdcdca7d40192999d72d83271ce7dc632.png)

Live source: [versions/epsilon/art/previews/round-60-bandana-directional/map-route-2-v1.png](../../versions/epsilon/art/previews/round-60-bandana-directional/map-route-2-v1.png)

### native32-dressed-above-bare-v1.png

![native32-dressed-above-bare-v1.png](../assets/8b/8bc36303eb6244c42374a695276dc3d2b2c31e4b9a65343e9590e06432b8e0bc.png)

Live source: [versions/epsilon/art/previews/round-60-bandana-directional/native32-dressed-above-bare-v1.png](../../versions/epsilon/art/previews/round-60-bandana-directional/native32-dressed-above-bare-v1.png)

### native32-triangle-above-single-knot-v1.png

![native32-triangle-above-single-knot-v1.png](../assets/f4/f4d7e553a801bb1bab1301b22030dba1ea628e6670b2d4f56340446a2e88a9b9.png)

Live source: [versions/epsilon/art/previews/round-60-bandana-directional/native32-triangle-above-single-knot-v1.png](../../versions/epsilon/art/previews/round-60-bandana-directional/native32-triangle-above-single-knot-v1.png)

### opposed-bandana-turns-v1.proof.png

![opposed-bandana-turns-v1.proof.png](../assets/97/9764c30c4c1fb06c535ce83a06dca53b4b9eb8a7a571b102c681c98e0921311b.png)

Live source: [versions/epsilon/art/previews/round-60-bandana-directional/opposed-bandana-turns-v1.proof.png](../../versions/epsilon/art/previews/round-60-bandana-directional/opposed-bandana-turns-v1.proof.png)

### opposite-turns-strip-nearest2x-v1.png

![opposite-turns-strip-nearest2x-v1.png](../assets/b6/b612a2092136450cf1ba9c435bf22a0f8a410f319679aa17043b224446063aa5.png)

Live source: [versions/epsilon/art/previews/round-60-bandana-directional/opposite-turns-strip-nearest2x-v1.png](../../versions/epsilon/art/previews/round-60-bandana-directional/opposite-turns-strip-nearest2x-v1.png)

### knot-template-v1.png

![knot-template-v1.png](../assets/93/93d284e93cfb131ded2b35ad4ad67d40ac1a726db46ebe515f523064b59d24dc.png)

Live source: [versions/epsilon/art/source/round-60-bandana-directional/knot-template-v1.png](../../versions/epsilon/art/source/round-60-bandana-directional/knot-template-v1.png)

### triangle-template-v1.png

![triangle-template-v1.png](../assets/ea/ea0004ff3ac3e7c7f1e8b563c33305dafbfedab706693ae463a041d5bdef308b.png)

Live source: [versions/epsilon/art/source/round-60-bandana-directional/triangle-template-v1.png](../../versions/epsilon/art/source/round-60-bandana-directional/triangle-template-v1.png)

### wrap-template-v1.png

![wrap-template-v1.png](../assets/af/af46c7d697a90a5099c116018e10b6d162e36aba5c3fa5597c898a8ab6dfa568.png)

Live source: [versions/epsilon/art/source/round-60-bandana-directional/wrap-template-v1.png](../../versions/epsilon/art/source/round-60-bandana-directional/wrap-template-v1.png)

## Sources, prompts and reports

- [0004-directional-bandana.md](../assets/32/3216fdb4fd85cca0ad0e28de2d44a22289911315b89b25570e971fd630740600.md.txt) — [docs/decisions/0004-directional-bandana.md](../../docs/decisions/0004-directional-bandana.md)
- [ART-DIRECTION.md](../assets/7d/7d8453aa0ea3e69b5b65e4f3e00e803d919f8ea1c1bc71dbab42c729ffe6734a.md.txt) — [versions/epsilon/ART-DIRECTION.md](../../versions/epsilon/ART-DIRECTION.md)
- [COORDINATION.md](../assets/04/045aaa2941159f854de2b722c86de8a18a5d8daf5b224971044c0405a68639c8.md.txt) — [versions/epsilon/COORDINATION.md](../../versions/epsilon/COORDINATION.md)
- [PLAN.md](../assets/3a/3ab971351e06afb39deddd09f1585e3eff0c36da502900256c8410d97c8a4de8.md.txt) — [versions/epsilon/PLAN.md](../../versions/epsilon/PLAN.md)
- [PRODUCTION.md](../assets/fb/fbe1fce15d29edaa525b719e85e6517a1b4adabbc0f46570e63d3405b2a6cecb.md.txt) — [versions/epsilon/PRODUCTION.md](../../versions/epsilon/PRODUCTION.md)
- [README.md](../assets/78/7801cd751e813cab0e3569b02b4ba418b677b89704df3d511652f8df4af033df.md.txt) — [versions/epsilon/README.md](../../versions/epsilon/README.md)
- [manifest.json](../assets/de/deff59dcef993140a39eb3cea246993a0a845fbfd48d6cd0df6bfa5146e7e294.json) — [versions/epsilon/art/exports/charlie-bandana-directional-v4/manifest.json](../../versions/epsilon/art/exports/charlie-bandana-directional-v4/manifest.json)
- [README.md](../assets/a6/a6474b84d47611129fcde23eb82d0b7644f0fca81d8a62dc0dbd239a634f6ba9.md.txt) — [versions/epsilon/art/previews/round-60-bandana-directional/README.md](../../versions/epsilon/art/previews/round-60-bandana-directional/README.md)
- [archive-frames.py](../assets/cb/cbeac0901801c981b06e50b3ef2564bafa4f7d47c71daffbc8323ef113f90d5e.py) — [versions/epsilon/art/previews/round-60-bandana-directional/archive-frames.py](../../versions/epsilon/art/previews/round-60-bandana-directional/archive-frames.py)
- [assemble-review.gd](../assets/e5/e5070bc6b376abfd301365de6a3baf94b426e4a18420eb3ac1b0baed6a228881.gd) — [versions/epsilon/art/previews/round-60-bandana-directional/assemble-review.gd](../../versions/epsilon/art/previews/round-60-bandana-directional/assemble-review.gd)
- [assembly-v1.log](../assets/a7/a706443bc4dcd87911ee456b389a9d9bf7b7794b9b092cf16d8f6f6b72a34cff.log) — [versions/epsilon/art/previews/round-60-bandana-directional/assembly-v1.log](../../versions/epsilon/art/previews/round-60-bandana-directional/assembly-v1.log)
- [capture-trial-v1.gd](../assets/9e/9e22d737ee64d1998caf8cb130cc3b49c2885c852156eb7490fa4a4ad669acea.gd) — [versions/epsilon/art/previews/round-60-bandana-directional/capture-trial-v1.gd](../../versions/epsilon/art/previews/round-60-bandana-directional/capture-trial-v1.gd)
- [comparison-frames-v1.zip](../assets/05/05c824b8f9db65dafa9c53fa09ce7787f363dadd8f57d38522ae6ae2c11e79ea.zip) — [versions/epsilon/art/previews/round-60-bandana-directional/comparison-frames-v1.zip](../../versions/epsilon/art/previews/round-60-bandana-directional/comparison-frames-v1.zip)
- [encode-v1.log](../assets/d7/d7b3477fc707afbb71a48688b54ac84c34bad24a17dfae72a172181e8d6036b9.log) — [versions/epsilon/art/previews/round-60-bandana-directional/encode-v1.log](../../versions/epsilon/art/previews/round-60-bandana-directional/encode-v1.log)
- [engine-suite-v1.log](../assets/18/18865c43aa63eacd3c381b350d5ec3d5c58475296a01453815ca454b0541eeea.log) — [versions/epsilon/art/previews/round-60-bandana-directional/engine-suite-v1.log](../../versions/epsilon/art/previews/round-60-bandana-directional/engine-suite-v1.log)
- [test_arena_motion_path.txt](../assets/a3/a3cf997f84f4f3aceb34d4401f17e343b4659f7319410d57cfe72d38d2126623.txt) — [versions/epsilon/art/previews/round-60-bandana-directional/engine-validation/test_arena_motion_path.txt](../../versions/epsilon/art/previews/round-60-bandana-directional/engine-validation/test_arena_motion_path.txt)
- [test_arena_motion_review.txt](../assets/b8/b8b545a7b5b2865e0475da64d63b7073749c47c77977446f04b9c009e651e601.txt) — [versions/epsilon/art/previews/round-60-bandana-directional/engine-validation/test_arena_motion_review.txt](../../versions/epsilon/art/previews/round-60-bandana-directional/engine-validation/test_arena_motion_review.txt)
- [test_arena_review.txt](../assets/1c/1c3ed8352d34a247bc6b9a4da50e80681acbb9998c70365ff734d723d0626503.txt) — [versions/epsilon/art/previews/round-60-bandana-directional/engine-validation/test_arena_review.txt](../../versions/epsilon/art/previews/round-60-bandana-directional/engine-validation/test_arena_review.txt)
- [test_arena_review_v2.txt](../assets/de/de5c579d9b78e8c9481400f54e36b9efb08cbd1734866de743c91b1617cd8d51.txt) — [versions/epsilon/art/previews/round-60-bandana-directional/engine-validation/test_arena_review_v2.txt](../../versions/epsilon/art/previews/round-60-bandana-directional/engine-validation/test_arena_review_v2.txt)
- [test_arena_review_v3.txt](../assets/d5/d5d28e04a181279a97b1af6ebbaeb8909d8db3729272087b03450df63b227635.txt) — [versions/epsilon/art/previews/round-60-bandana-directional/engine-validation/test_arena_review_v3.txt](../../versions/epsilon/art/previews/round-60-bandana-directional/engine-validation/test_arena_review_v3.txt)
- [test_arena_review_v4.txt](../assets/ad/ad31f59c539f5dfddce7fc4c0aebf25e588f9d16395c51c245a16a2b27a5770d.txt) — [versions/epsilon/art/previews/round-60-bandana-directional/engine-validation/test_arena_review_v4.txt](../../versions/epsilon/art/previews/round-60-bandana-directional/engine-validation/test_arena_review_v4.txt)
- [test_coordinated_head.txt](../assets/cf/cf6489aab4c6fbef76cbaf74207f9c70c44ff850b1786540ec3b4e1c801d4f18.txt) — [versions/epsilon/art/previews/round-60-bandana-directional/engine-validation/test_coordinated_head.txt](../../versions/epsilon/art/previews/round-60-bandana-directional/engine-validation/test_coordinated_head.txt)
- [test_coordination.txt](../assets/ad/ad4dfaf6e307dd7c877bb1dd9e32b1610de572f0f0f3882332b8b4f4d8e73e09.txt) — [versions/epsilon/art/previews/round-60-bandana-directional/engine-validation/test_coordination.txt](../../versions/epsilon/art/previews/round-60-bandana-directional/engine-validation/test_coordination.txt)
- [test_directional_review.txt](../assets/16/163ec6968214602741d1fd355d78851cb42530f4cd2fe1c5324d80a39cbb0b4e.txt) — [versions/epsilon/art/previews/round-60-bandana-directional/engine-validation/test_directional_review.txt](../../versions/epsilon/art/previews/round-60-bandana-directional/engine-validation/test_directional_review.txt)
- [test_food_library.txt](../assets/59/597b29ee8511dad4e64fa5297a3298ff29a98ef4d922e78dd7020259b911b58f.txt) — [versions/epsilon/art/previews/round-60-bandana-directional/engine-validation/test_food_library.txt](../../versions/epsilon/art/previews/round-60-bandana-directional/engine-validation/test_food_library.txt)
- [test_neck_shoulder.txt](../assets/5b/5b9c800fb0af82bbdf8d2168073bbfa954c19da8a35e3c4c40e3700df0a0f283.txt) — [versions/epsilon/art/previews/round-60-bandana-directional/engine-validation/test_neck_shoulder.txt](../../versions/epsilon/art/previews/round-60-bandana-directional/engine-validation/test_neck_shoulder.txt)
- [test_reference_scene.txt](../assets/63/630be0ff7e1c8e35b02aa2c0872470449283ee01e92158c005108f60df8415ae.txt) — [versions/epsilon/art/previews/round-60-bandana-directional/engine-validation/test_reference_scene.txt](../../versions/epsilon/art/previews/round-60-bandana-directional/engine-validation/test_reference_scene.txt)
- [test_snake_approved_head.txt](../assets/f5/f51bb9b14fb5e86f6990a4dd7df2f168d98b819273f6b612e4c38038eea57880.txt) — [versions/epsilon/art/previews/round-60-bandana-directional/engine-validation/test_snake_approved_head.txt](../../versions/epsilon/art/previews/round-60-bandana-directional/engine-validation/test_snake_approved_head.txt)
- [test_snake_motion_path.txt](../assets/14/148508762bb7d3ba6fa8e2ecbef715636ce725ddc00701b589b4a7e7330ca1c2.txt) — [versions/epsilon/art/previews/round-60-bandana-directional/engine-validation/test_snake_motion_path.txt](../../versions/epsilon/art/previews/round-60-bandana-directional/engine-validation/test_snake_motion_path.txt)
- [test_snake_rig.txt](../assets/b3/b3b6275a6ddff3d21b9d380158a8b98d0f843cd0fc42822003a6d8b7076a219f.txt) — [versions/epsilon/art/previews/round-60-bandana-directional/engine-validation/test_snake_rig.txt](../../versions/epsilon/art/previews/round-60-bandana-directional/engine-validation/test_snake_rig.txt)
- [test_snake_skin_cloth.txt](../assets/ce/ce7fd4792db64235aeadf6168ca8e263c3ce934d687bcfd31004940ae49c797a.txt) — [versions/epsilon/art/previews/round-60-bandana-directional/engine-validation/test_snake_skin_cloth.txt](../../versions/epsilon/art/previews/round-60-bandana-directional/engine-validation/test_snake_skin_cloth.txt)
- [test_sprite_lab.txt](../assets/d0/d0481d888803b775452aca71a53ccdac1c9ebcd5f604bd0aa25e874feab75274.txt) — [versions/epsilon/art/previews/round-60-bandana-directional/engine-validation/test_sprite_lab.txt](../../versions/epsilon/art/previews/round-60-bandana-directional/engine-validation/test_sprite_lab.txt)
- [test_web_review.txt](../assets/ca/ca7edee61d098f8d4f38102e7c545c931f2109d89768e1c782ecd475cfd1ea25.txt) — [versions/epsilon/art/previews/round-60-bandana-directional/engine-validation/test_web_review.txt](../../versions/epsilon/art/previews/round-60-bandana-directional/engine-validation/test_web_review.txt)
- [film-raster-checks-v1.json](../assets/65/6538a6050cf7e1605659777ae62fae99176be4d3145bf19dca16425782512c7c.json) — [versions/epsilon/art/previews/round-60-bandana-directional/film-raster-checks-v1.json](../../versions/epsilon/art/previews/round-60-bandana-directional/film-raster-checks-v1.json)
- [film-raster-checks-v1.log](../assets/0e/0e72946e0e8c1d889fe97ddf731e613bea691066d2132952611f4270b5a2fcd4.log) — [versions/epsilon/art/previews/round-60-bandana-directional/film-raster-checks-v1.log](../../versions/epsilon/art/previews/round-60-bandana-directional/film-raster-checks-v1.log)
- [frame-archives-v1.json](../assets/af/af814c9a3c35e96d6354324ba4aa81edaa84a4a61a764534ce06e9a837c5a288.json) — [versions/epsilon/art/previews/round-60-bandana-directional/frame-archives-v1.json](../../versions/epsilon/art/previews/round-60-bandana-directional/frame-archives-v1.json)
- [geometry-checks-worker-v1.json](../assets/7a/7aa8b9a4542552922a5eb9b55e69c55845b89e863b0a72dc5b86390fa514deb9.json) — [versions/epsilon/art/previews/round-60-bandana-directional/geometry-checks-worker-v1.json](../../versions/epsilon/art/previews/round-60-bandana-directional/geometry-checks-worker-v1.json)
- [geometry-checks-worker-v2.json](../assets/2d/2dd4bde5c571def75a265b58dd534d89b8a70c0e31c5a446c37488236e3daf3f.json) — [versions/epsilon/art/previews/round-60-bandana-directional/geometry-checks-worker-v2.json](../../versions/epsilon/art/previews/round-60-bandana-directional/geometry-checks-worker-v2.json)
- [geometry-worker-v2.log](../assets/3b/3b5a42624faab8918790eb30c4f3c882b8903de609350153a3e1ee4f5e59081d.log) — [versions/epsilon/art/previews/round-60-bandana-directional/geometry-worker-v2.log](../../versions/epsilon/art/previews/round-60-bandana-directional/geometry-worker-v2.log)
- [independent-review-v1.txt](../assets/ef/efcd0c63199f90d5f610b3762fec9aacb36990567d5574d1f819d02838766712.txt) — [versions/epsilon/art/previews/round-60-bandana-directional/independent-review-v1.txt](../../versions/epsilon/art/previews/round-60-bandana-directional/independent-review-v1.txt)
- [interactive-startup-v1.txt](../assets/54/542e4fb8f7fa12853ab7c81c93f538bf1ed36d199d134424a49d3682ddf29bd2.txt) — [versions/epsilon/art/previews/round-60-bandana-directional/interactive-startup-v1.txt](../../versions/epsilon/art/previews/round-60-bandana-directional/interactive-startup-v1.txt)
- [native-checks-v1.json](../assets/ed/edd14f09f8fbd0dc041e4281b4554631e1727480a01f94e002f68c491afa4452.json) — [versions/epsilon/art/previews/round-60-bandana-directional/native-checks-v1.json](../../versions/epsilon/art/previews/round-60-bandana-directional/native-checks-v1.json)
- [native-frames-v1.zip](../assets/86/86a98be891ecb97e82043b4b1fb6a2093a8b0cf10ae7b9a205bf3ca7973647d0.zip) — [versions/epsilon/art/previews/round-60-bandana-directional/native-frames-v1.zip](../../versions/epsilon/art/previews/round-60-bandana-directional/native-frames-v1.zip)
- [native-trial-v1.log](../assets/97/9758729182de17eb90132c681a5476bb3ae6c52de091c0ba0727c13f4251757c.log) — [versions/epsilon/art/previews/round-60-bandana-directional/native-trial-v1.log](../../versions/epsilon/art/previews/round-60-bandana-directional/native-trial-v1.log)
- [native-v1.log](../assets/21/2150ce835e2b16fe6b3cb8488502c4dfcfef2e5b674cef4e4f32dcd8c4a4124d.log) — [versions/epsilon/art/previews/round-60-bandana-directional/native-v1.log](../../versions/epsilon/art/previews/round-60-bandana-directional/native-v1.log)
- [opposed-bandana-turns-v1.json](../assets/22/22c38b2e48bc44e36a0391f195fc5b9597016b7e7fb1eb274dd9bce7ea6e9811.json) — [versions/epsilon/art/previews/round-60-bandana-directional/opposed-bandana-turns-v1.json](../../versions/epsilon/art/previews/round-60-bandana-directional/opposed-bandana-turns-v1.json)
- [pack-checks-v1.json](../assets/a0/a0b817ba17fcb1a9c4810f0888c04e9de37fdf4da276393205a2539663b4e051.json) — [versions/epsilon/art/previews/round-60-bandana-directional/pack-checks-v1.json](../../versions/epsilon/art/previews/round-60-bandana-directional/pack-checks-v1.json)
- [pack-export-v1.log](../assets/e9/e945a5aa524cf99d9e8f380ac13b256b96af7292a1b46f1ce374de9ce993eeaf.log) — [versions/epsilon/art/previews/round-60-bandana-directional/pack-export-v1.log](../../versions/epsilon/art/previews/round-60-bandana-directional/pack-export-v1.log)
- [pack-probe-v1.log](../assets/0e/0e4ad5f23ea2f3a3d85badc5c31b46a4440f68c919e5cdf14d086c747fdaf714.log) — [versions/epsilon/art/previews/round-60-bandana-directional/pack-probe-v1.log](../../versions/epsilon/art/previews/round-60-bandana-directional/pack-probe-v1.log)
- [pack-probe.gd](../assets/67/678092cafec68aa3b8a70f60a3b9e1a837e9b292fab293b4bd51d06463e13740.gd) — [versions/epsilon/art/previews/round-60-bandana-directional/pack-probe.gd](../../versions/epsilon/art/previews/round-60-bandana-directional/pack-probe.gd)
- [pack-reference-v1.log](../assets/23/23b6ae37277d56b34a10ab3bc0ca88531dae62bd736898674bc4f140ceecd181.log) — [versions/epsilon/art/previews/round-60-bandana-directional/pack-reference-v1.log](../../versions/epsilon/art/previews/round-60-bandana-directional/pack-reference-v1.log)
- [pack-texture-reference-v1.json](../assets/1d/1d50496c1745904d3a2574bcb5b898241fa5f0a34ca3b17fcce31fd316dcf24c.json) — [versions/epsilon/art/previews/round-60-bandana-directional/pack-texture-reference-v1.json](../../versions/epsilon/art/previews/round-60-bandana-directional/pack-texture-reference-v1.json)
- [protected-sources-v1.json](../assets/40/400279f75eed2f80bfc53b451af073c7d4f91619e6b99d57735565d6b41c93e5.json) — [versions/epsilon/art/previews/round-60-bandana-directional/protected-sources-v1.json](../../versions/epsilon/art/previews/round-60-bandana-directional/protected-sources-v1.json)
- [source-art-v1.json](../assets/cb/cb1f2e788d971145a0b8fb6c7214edaf5bf1a88aec84e459f6916e69da95954d.json) — [versions/epsilon/art/source/round-60-bandana-directional/source-art-v1.json](../../versions/epsilon/art/source/round-60-bandana-directional/source-art-v1.json)
- [export_presets.cfg](../assets/c0/c000db7c57a5c211cf58ff6a47dd72b210bebd6c6d09e3d9a52811c9f64cae87.cfg) — [versions/epsilon/export_presets.cfg](../../versions/epsilon/export_presets.cfg)
- [head_led_bandana.gd](../assets/cc/ccfd9850287e2aa05b7ec53d42fd52db7ccc7ae7fd6bed9ce25ea7b715de7abe.gd) — [versions/epsilon/presentation/charlie2d/head_led_bandana.gd](../../versions/epsilon/presentation/charlie2d/head_led_bandana.gd)
- [head_led_bandana_layout.gd](../assets/f0/f003c57717cf035387f7b8841ff3c2769f7277ea58a25d677b639b601c313043.gd) — [versions/epsilon/presentation/charlie2d/head_led_bandana_layout.gd](../../versions/epsilon/presentation/charlie2d/head_led_bandana_layout.gd)
- [head_led_rig.gd](../assets/af/afcbfc5ea93339350090e44b44d6f2f7c193047dae3d50d12026b0677ccaf89d.gd) — [versions/epsilon/presentation/charlie2d/head_led_rig.gd](../../versions/epsilon/presentation/charlie2d/head_led_rig.gd)
- [capture_bandana_directional.gd](../assets/c0/c0a08e755bd79628d2ce3d97f0d2062b8a2f9d6a21f7058d8cd0f02f4e5135f1.gd) — [versions/epsilon/tests/capture_bandana_directional.gd](../../versions/epsilon/tests/capture_bandana_directional.gd)
- [test_bandana_directional.gd](../assets/1d/1dde6a51e29e93d60ee6f286bbb0a0dd94ef4b4e81be685bfd7403c45887da24.gd) — [versions/epsilon/tests/test_bandana_directional.gd](../../versions/epsilon/tests/test_bandana_directional.gd)
- [pack_bandana_directional.gd](../assets/da/dac6b7e9c8c433d510455c867318263d8c4ea19d68f2e2d9fd0528489e18bdf6.gd) — [versions/epsilon/tools/pack_bandana_directional.gd](../../versions/epsilon/tools/pack_bandana_directional.gd)

## Related documentation

- [Actual dressed/bare opposite-turn movie](../../versions/epsilon/art/previews/round-60-bandana-directional/opposed-bandana-turns-v1.mp4)
- [32 fitted head views, dressed above bare](../../versions/epsilon/art/previews/round-60-bandana-directional/native32-dressed-above-bare-v1.png)
- [Fit, motion checks and limits](../../versions/epsilon/art/previews/round-60-bandana-directional/README.md)
- [Continuous opposed-attachment decision](../../docs/decisions/0004-directional-bandana.md)

## Archive record

174 source files, 174 distinct file contents. [Entry metadata](../entries/r24-31-bandana-opposed-directional-v4.json) · [Snapshot hashes and provenance](../index.json)
