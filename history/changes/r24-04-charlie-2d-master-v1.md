# Charlie 2D assembled turn: bare neck, dorsal visibility and native pose playback

[Main changelog](../../CHANGELOG.md) · [History guide](../README.md) · [Previous change](r24-03-charlie-artwork-v3.md) · [Next change](r24-05-charlie-2d-prototype-guide.md)

Start an art-first 2D prototype with complete East-to-North poses, correct the hidden belly on upward sections, and review one bounded movement at normal and quarter speed.

Status: review pending. Change date: 2026-11-29.

Files first archived on 2026-11-29. This page displays immutable snapshots; source links open working files.

## What changed

Alexandre requested a new 2D prototype after reviewing Octopath walking gameplay, asked for a goal and regular visual updates, and retained the requirements for the original head/scales/cream belly with no bandana. The new isolated workshop displays complete painted frames instead of fitting separate runtime skull/neck layers or projecting the profile onto a 3D surface. The approved arena, exact source artwork, original directional rig, 3D experiments and immutable history remain preserved.

The built-in ImageGen workflow produced three separately preserved sheets with exact prompts and reference roles. V1 supplied 16 full movement poses but failed travel/length and crown consistency. Its 1254-square output also crossed nominal cell boundaries; the rejected partial grid extraction is retained. Connected-component packing fixes the clipping but cannot fix the movement. V2 reduced the target to eight local turn keys, with improved complete head/neck/bend drawings, but approximate path registration and an incorrectly exposed cream stripe on the upward-facing body.

Alexandre identified that the vertical body should show its back. V3 edits this in the artwork: the belly tapers out around the bend and is occluded under the North-facing vertical neck/body, while the side-facing jaw and horizontal underside remain cream. Raw generations retain low-alpha background artifacts. The exporter extracts eight alpha-at-least-220 foreground components and applies one common nearest scale, preserving originals and all generated candidates. It registers complete fronts from visually estimated landmarks, about three native pixels of uncertainty, and attaches a common tapered posterior far behind the skull. Static straight-body cuts are selected by contour/color agreement; the full painted head, bare neck and bend remain unchanged and are exported into complete frames.

Runtime contains one whole-frame sprite with no face crossfade, anatomy warp, separately fitted neck or garment. A shared travel parameter selects one of eight 320x176 frames at 12 keys per second at normal speed. Native-size and 2x views, original reference, pause, step, scrub, speed, restart and optional nonseamless repeat make the turn reviewable. The six-second native recording includes normal and quarter-speed passes with controls visible at 1040x720. Regular guide/artwork/native images and clips were shared during development.

An independent worker owned playback and its component/native checks; a separate read-only worker reviewed the source and assembled art. Their findings informed the shorter local sequence, explicit distinction between guide intentions and actual drawings, preservation of the whole front, and the need to review the final eye-to-crown change. The final v3 sheet has a substantial connected neck and green North back with no pale side stripe. Likeness, last eye occlusion, changing scale patterns and the posterior seam remain artistic review items.

All 18 existing Epsilon suites pass and the new component check passes 64 assertions. Final native readback preserves 51889 high-alpha source samples within 2/255 over the plum matte, with zero failures and maximum RGB error 0.001953125; the separate 73 opaque samples are exact. Paused pixels are identical. H.264 verification passes 144 PNGs, 24fps, six seconds, 1040x720 and a decoded proof. ZIP CRC and every source-frame SHA256 pass for all 240 native PNGs across the first and final recordings. The current native macOS Godot4.6.3 Compatibility/M1Pro workshop startup/process was verified.

This delivers the first bounded local-turn prototype, not the entire planned production snake system. The generated front does not exactly conform to the guide's 48px corner; nominal travel and intended anchors are not measured simulation occupancy. The shared posterior improves tail progression without proving exact full centerline length or continuous scale advection. Exact source-pixel likeness, artistic approval, extra occlusion inbetweens, a reusable all-direction shape library, S bends, short/long bodies, steering/collisions, growth, feeding, arena lighting and Web/phone validation remain separate milestones. No commit, push, deployment or external message was performed.

## Verification

All 18 existing Godot suites and 64 new component assertions pass. Final native high-alpha compositing, exact opaque pixels and pause checks pass. Six-second normal/slow native movie passes decoded duration/dimension/frame-rate proof; all 240 recorded PNGs pass archive CRC and source SHA256 checks. Native workshop startup and process verified on macOS Godot4.6.3/M1Pro. Independent visual review confirms the corrected North dorsal visibility and integrated bare neck; final likeness, eye occlusion, scale flow, exact rail and production/gameplay/platform acceptance remain unverified. The first archive build freezes the prototype source/media states. Factory verification identified the omitted new-study README snapshot; because existing artifact bindings are immutable, the guide is recorded in a separate new delivery entry rather than changing this frozen artifact list. Final history and factory verification follow that guide entry. Final delivery passes:119 generated pages,3526 immutable files,all135 changed maintained states covered; existing artifact bindings preserved.

```sh
python3 tools/factory.py start charlie-2d-master-v1 --scope 'epsilon/presentation/charlie2d/**' --scope 'epsilon/art/previews/round-40-charlie-2d-master/**' --scope 'epsilon/art/sources/charlie-2d-master-v1/**' --scope 'epsilon/art/exports/charlie-2d-master-v1/**' --scope 'epsilon/tools/charlie_2d_*' --scope 'epsilon/tools/launchers/Launch-charlie-2d.command' --scope 'epsilon/tests/*charlie2d*' --scope 'epsilon/PLAN.md' --scope 'epsilon/ART-DIRECTION.md' --scope 'epsilon/COORDINATION.md' --scope 'epsilon/PRODUCTION.md' --scope 'history/entries/r24-04-charlie-2d-master-v1.json' --scope 'history/changes/r24-04-charlie-2d-master-v1.md' --scope 'CHANGELOG.md'
swift -module-cache-path /tmp/sinaps-2d-swift-cache epsilon/tools/charlie_2d_guide.swift
swift -module-cache-path /tmp/sinaps-2d-swift-cache epsilon/tools/charlie_2d_guide.swift --v2
swift -module-cache-path /tmp/sinaps-2d-swift-cache epsilon/tools/charlie_2d_pack.swift > epsilon/art/previews/round-40-charlie-2d-master/export-components-v1.txt 2>&1
swift -module-cache-path /tmp/sinaps-2d-swift-cache epsilon/tools/charlie_2d_probe.swift epsilon/art/sources/charlie-2d-master-v1/master-sheet-v2.png epsilon/art/previews/round-40-charlie-2d-master/raw-on-matte-v2.png
swift -module-cache-path /tmp/sinaps-2d-swift-cache epsilon/tools/charlie_2d_probe.swift epsilon/art/sources/charlie-2d-master-v1/master-sheet-v3.png epsilon/art/previews/round-40-charlie-2d-master/raw-on-matte-v3.png
swift -module-cache-path /tmp/sinaps-2d-swift-cache epsilon/tools/charlie_2d_register.swift > epsilon/art/previews/round-40-charlie-2d-master/register-v3.txt 2>&1
epsilon/tools/godot.sh --headless --path epsilon --editor --import --quit
epsilon/tools/godot.sh --headless --path epsilon --script res://tests/test_charlie2d.gd > epsilon/art/previews/round-40-charlie-2d-master/component-v3.txt 2>&1
epsilon/tools/godot.sh --path epsilon --script res://tests/capture_charlie2d.gd --audio-driver Dummy -- --record --revision=final-master-v3 > epsilon/art/previews/round-40-charlie-2d-master/native-final-master-v3.txt 2>&1
SINAPS_CHECK_REPORT_DIR=epsilon/art/previews/round-40-charlie-2d-master/engine-checks-v3 epsilon/tools/check_godot.sh > epsilon/art/previews/round-40-charlie-2d-master/suites-v3.txt 2>&1
swift -module-cache-path /tmp/sinaps-2d-swift-cache epsilon/tools/encode_coordination_video.swift /tmp/sinaps-charlie2d-final-master-v3 epsilon/art/previews/round-40-charlie-2d-master/turn-final-master-v3.mp4 24 > epsilon/art/previews/round-40-charlie-2d-master/encode-final-master-v3.txt 2>&1
python3 epsilon/tools/charlie_2d_archive.py > epsilon/art/previews/round-40-charlie-2d-master/archive-v3.txt
epsilon/tools/godot.sh --path epsilon --resolution 1200x1040 presentation/charlie2d/charlie_2d.tscn > epsilon/art/previews/round-40-charlie-2d-master/interactive-v3.txt 2>&1
ps -axo pid,etime,args | rg '[G]odot.*presentation/charlie2d/charlie_2d.tscn'
python3 history/tools/history.py build
python3 tools/factory.py verify --session charlie-2d-master-v1
```

## Videos

### turn-final-master-v3.mp4

<video controls preload="metadata" src="../assets/35/356d86ec0a2dddafe1cd3db8fa5d7b03e26ed7f3d5c12b64f2dfafbe647ba305.mp4" poster="../assets/ff/ff8cf37a2ba665e6c660726711400c09d1fc02a2c5cf9e416b478d03d9652fcd.png"></video>

[Open video](../assets/35/356d86ec0a2dddafe1cd3db8fa5d7b03e26ed7f3d5c12b64f2dfafbe647ba305.mp4)

Live source: [versions/epsilon/art/previews/round-40-charlie-2d-master/turn-final-master-v3.mp4](../../versions/epsilon/art/previews/round-40-charlie-2d-master/turn-final-master-v3.mp4)

### turn-master-v1.mp4

<video controls preload="metadata" src="../assets/6f/6f93143f37ed1a21182d8ee65d3f841073f2821607c71567dcbac10a3ae426e4.mp4" poster="../assets/88/88ed44478fce611732f68acbd7084f6c15b4abbf37995de303b2fa2a0050e995.png"></video>

[Open video](../assets/6f/6f93143f37ed1a21182d8ee65d3f841073f2821607c71567dcbac10a3ae426e4.mp4)

Live source: [versions/epsilon/art/previews/round-40-charlie-2d-master/turn-master-v1.mp4](../../versions/epsilon/art/previews/round-40-charlie-2d-master/turn-master-v1.mp4)

## Images and artwork

### charlie-east-finish-v1.png

![charlie-east-finish-v1.png](../assets/4b/4b77a23aee972aad109d8777123b31e840c363747df6acb647198c861cae45e1.png)

Live source: [versions/epsilon/art/exports/arena-review-v4/charlie-east-finish-v1.png](../../versions/epsilon/art/exports/arena-review-v4/charlie-east-finish-v1.png)

### assembled-v3-000.png

![assembled-v3-000.png](../assets/cc/cc44f02d2ee048885a34d62c6db72150e441d609b75a16eaa643608f49e02c1b.png)

Live source: [versions/epsilon/art/exports/charlie-2d-master-v1/assembled-v3-000.png](../../versions/epsilon/art/exports/charlie-2d-master-v1/assembled-v3-000.png)

### assembled-v3-001.png

![assembled-v3-001.png](../assets/ef/efb4f949f8d0b36779a8d5b29d5a803ad877a21d3962aaf057fcce1f5647f5ac.png)

Live source: [versions/epsilon/art/exports/charlie-2d-master-v1/assembled-v3-001.png](../../versions/epsilon/art/exports/charlie-2d-master-v1/assembled-v3-001.png)

### assembled-v3-002.png

![assembled-v3-002.png](../assets/1d/1dd815ffc65f7d0875e1057bb8830e0c0a979966ade04a0104533f30b58f30c8.png)

Live source: [versions/epsilon/art/exports/charlie-2d-master-v1/assembled-v3-002.png](../../versions/epsilon/art/exports/charlie-2d-master-v1/assembled-v3-002.png)

### assembled-v3-003.png

![assembled-v3-003.png](../assets/95/952b07e0e196ce66c7c68d7fc8b99fbffcb8a43f32532d988cefd231b9e2c90a.png)

Live source: [versions/epsilon/art/exports/charlie-2d-master-v1/assembled-v3-003.png](../../versions/epsilon/art/exports/charlie-2d-master-v1/assembled-v3-003.png)

### assembled-v3-004.png

![assembled-v3-004.png](../assets/e0/e0f1a8d8537aecd54f0f9fb9091973b1c3b4032bac02f2a18053e9b2ec428b89.png)

Live source: [versions/epsilon/art/exports/charlie-2d-master-v1/assembled-v3-004.png](../../versions/epsilon/art/exports/charlie-2d-master-v1/assembled-v3-004.png)

### assembled-v3-005.png

![assembled-v3-005.png](../assets/27/276872bf3d558beac050baac736ef7163f5f9a439e1e563786debd335b9990e6.png)

Live source: [versions/epsilon/art/exports/charlie-2d-master-v1/assembled-v3-005.png](../../versions/epsilon/art/exports/charlie-2d-master-v1/assembled-v3-005.png)

### assembled-v3-006.png

![assembled-v3-006.png](../assets/18/1801f3a525e68d68dd4143a0b0a0e8a01cf2dbef8a6e364c9669fe8f08603ecb.png)

Live source: [versions/epsilon/art/exports/charlie-2d-master-v1/assembled-v3-006.png](../../versions/epsilon/art/exports/charlie-2d-master-v1/assembled-v3-006.png)

### assembled-v3-007.png

![assembled-v3-007.png](../assets/24/2485cfc40eeea6145f7b5de39a967bb6870bcf76b2a06c1c8e494a8cc578edb7.png)

Live source: [versions/epsilon/art/exports/charlie-2d-master-v1/assembled-v3-007.png](../../versions/epsilon/art/exports/charlie-2d-master-v1/assembled-v3-007.png)

### frame-000.png

![frame-000.png](../assets/94/944e63843cf82b306d8c9feeaab0ff55a01831e37fcbb0073344b0b123d1b699.png)

Live source: [versions/epsilon/art/exports/charlie-2d-master-v1/frame-000.png](../../versions/epsilon/art/exports/charlie-2d-master-v1/frame-000.png)

### frame-001.png

![frame-001.png](../assets/f8/f819855d29e965f5dd30c0846f4768c3327146245096b991454cf7f1fdddd443.png)

Live source: [versions/epsilon/art/exports/charlie-2d-master-v1/frame-001.png](../../versions/epsilon/art/exports/charlie-2d-master-v1/frame-001.png)

### frame-002.png

![frame-002.png](../assets/d6/d6a0224f43f2b86915e3c33b17957416dd349814257b937b0eab588daaec85e1.png)

Live source: [versions/epsilon/art/exports/charlie-2d-master-v1/frame-002.png](../../versions/epsilon/art/exports/charlie-2d-master-v1/frame-002.png)

### frame-003.png

![frame-003.png](../assets/16/16fc5a7e69336beb8ba557e0a908be7a2230a6c12b484062ec6e4d50f07854b8.png)

Live source: [versions/epsilon/art/exports/charlie-2d-master-v1/frame-003.png](../../versions/epsilon/art/exports/charlie-2d-master-v1/frame-003.png)

### frame-004.png

![frame-004.png](../assets/96/968cdeec14460a8c1a084f81414e94360d63db9fef7784c8e591bb559eb3a1d6.png)

Live source: [versions/epsilon/art/exports/charlie-2d-master-v1/frame-004.png](../../versions/epsilon/art/exports/charlie-2d-master-v1/frame-004.png)

### frame-005.png

![frame-005.png](../assets/ee/eeffbbfeb0ae50c8eab58555c70039303affc3b9eed695e8f3a6e31d99f65975.png)

Live source: [versions/epsilon/art/exports/charlie-2d-master-v1/frame-005.png](../../versions/epsilon/art/exports/charlie-2d-master-v1/frame-005.png)

### frame-006.png

![frame-006.png](../assets/18/181069495a39d8d50812b01b48ca3a6e4ccc2fd83ecf8b05b81957570294fc3c.png)

Live source: [versions/epsilon/art/exports/charlie-2d-master-v1/frame-006.png](../../versions/epsilon/art/exports/charlie-2d-master-v1/frame-006.png)

### frame-007.png

![frame-007.png](../assets/89/893a6a434f8b23966388c5eadbd157f231a9c1b8d2682c253f7e34adf44ae632.png)

Live source: [versions/epsilon/art/exports/charlie-2d-master-v1/frame-007.png](../../versions/epsilon/art/exports/charlie-2d-master-v1/frame-007.png)

### frame-008.png

![frame-008.png](../assets/8f/8f965f8a99fd8d494638318639c6c0f8885398f64801fd48a20fc74133bd9dd0.png)

Live source: [versions/epsilon/art/exports/charlie-2d-master-v1/frame-008.png](../../versions/epsilon/art/exports/charlie-2d-master-v1/frame-008.png)

### frame-009.png

![frame-009.png](../assets/10/107fb68a075bf7435641850fd42ef73875a54dd095c3b810e56a416251665a82.png)

Live source: [versions/epsilon/art/exports/charlie-2d-master-v1/frame-009.png](../../versions/epsilon/art/exports/charlie-2d-master-v1/frame-009.png)

### frame-010.png

![frame-010.png](../assets/89/897544b469fc1858685c0f7b911098bb3438d4b7a3c7c2ade63bcccaa568a918.png)

Live source: [versions/epsilon/art/exports/charlie-2d-master-v1/frame-010.png](../../versions/epsilon/art/exports/charlie-2d-master-v1/frame-010.png)

### frame-011.png

![frame-011.png](../assets/9a/9a09b255c6f0ac9e4928d9fba1350ac7f17d4e5ccad25431ad2b898f07179c54.png)

Live source: [versions/epsilon/art/exports/charlie-2d-master-v1/frame-011.png](../../versions/epsilon/art/exports/charlie-2d-master-v1/frame-011.png)

### frame-012.png

![frame-012.png](../assets/ac/ac34eb7c1a29c734e43033f7a33ed7c4e2531c83ce2267a732d1c4bbdca482ed.png)

Live source: [versions/epsilon/art/exports/charlie-2d-master-v1/frame-012.png](../../versions/epsilon/art/exports/charlie-2d-master-v1/frame-012.png)

### frame-013.png

![frame-013.png](../assets/bd/bdfb0d5f9cf01958753b20dd541048779a34a74d4c8531a9b15867ca72f2cfe8.png)

Live source: [versions/epsilon/art/exports/charlie-2d-master-v1/frame-013.png](../../versions/epsilon/art/exports/charlie-2d-master-v1/frame-013.png)

### frame-014.png

![frame-014.png](../assets/65/65aca37c0a10c2c6a1bd8e4287656d250461d6c31b7414a7d7e504bc6e513654.png)

Live source: [versions/epsilon/art/exports/charlie-2d-master-v1/frame-014.png](../../versions/epsilon/art/exports/charlie-2d-master-v1/frame-014.png)

### frame-015.png

![frame-015.png](../assets/47/4704b4aabbbd65ce9087fc9344f1d4f45fd8ec5445baefb26d08c0ae0774c71b.png)

Live source: [versions/epsilon/art/exports/charlie-2d-master-v1/frame-015.png](../../versions/epsilon/art/exports/charlie-2d-master-v1/frame-015.png)

### registered-front-v3-000.png

![registered-front-v3-000.png](../assets/d5/d5eea8ab271dcee205d6007bc6bad5241b4fd9ea7a321fd1b391715d76f23cd9.png)

Live source: [versions/epsilon/art/exports/charlie-2d-master-v1/registered-front-v3-000.png](../../versions/epsilon/art/exports/charlie-2d-master-v1/registered-front-v3-000.png)

### registered-front-v3-001.png

![registered-front-v3-001.png](../assets/1d/1d9c6d2ccc35b236ffa99cf968508634ffc699c72d33c0bc8d27fa3b384cbe4b.png)

Live source: [versions/epsilon/art/exports/charlie-2d-master-v1/registered-front-v3-001.png](../../versions/epsilon/art/exports/charlie-2d-master-v1/registered-front-v3-001.png)

### registered-front-v3-002.png

![registered-front-v3-002.png](../assets/d9/d91cda67a0c26811833542c3c7df13a193f232fcbedf63ec4424ee1c36a917c7.png)

Live source: [versions/epsilon/art/exports/charlie-2d-master-v1/registered-front-v3-002.png](../../versions/epsilon/art/exports/charlie-2d-master-v1/registered-front-v3-002.png)

### registered-front-v3-003.png

![registered-front-v3-003.png](../assets/1b/1b31135399955c85e76c1e7a86d13081594d5d6d6342313c5831bd13e36745ee.png)

Live source: [versions/epsilon/art/exports/charlie-2d-master-v1/registered-front-v3-003.png](../../versions/epsilon/art/exports/charlie-2d-master-v1/registered-front-v3-003.png)

### registered-front-v3-004.png

![registered-front-v3-004.png](../assets/4b/4b371bba5d21aa4cb211a68b8a3dbbc14b894762f8d21b8fb2da47e4f17d8d05.png)

Live source: [versions/epsilon/art/exports/charlie-2d-master-v1/registered-front-v3-004.png](../../versions/epsilon/art/exports/charlie-2d-master-v1/registered-front-v3-004.png)

### registered-front-v3-005.png

![registered-front-v3-005.png](../assets/57/57988b454722313bd1e96b58c42551a9dd1be60fc7a323c3c2c042b6dc63c0b7.png)

Live source: [versions/epsilon/art/exports/charlie-2d-master-v1/registered-front-v3-005.png](../../versions/epsilon/art/exports/charlie-2d-master-v1/registered-front-v3-005.png)

### registered-front-v3-006.png

![registered-front-v3-006.png](../assets/db/db438eb6c19c82e052e61291211fd258032b0121eafdd286675f1fbe9b3e2412.png)

Live source: [versions/epsilon/art/exports/charlie-2d-master-v1/registered-front-v3-006.png](../../versions/epsilon/art/exports/charlie-2d-master-v1/registered-front-v3-006.png)

### registered-front-v3-007.png

![registered-front-v3-007.png](../assets/d6/d6f7ec1cce37d166d305b6fa6b6c21d04dc63c076a66ca48f6fd6dc99fbe99db.png)

Live source: [versions/epsilon/art/exports/charlie-2d-master-v1/registered-front-v3-007.png](../../versions/epsilon/art/exports/charlie-2d-master-v1/registered-front-v3-007.png)

### assembled-poses-v1.png

![assembled-poses-v1.png](../assets/22/22912529df2f68ad9ef58c2d122f43935d6c50fb6c5248d332b0dfc566b9dfec.png)

Live source: [versions/epsilon/art/previews/round-40-charlie-2d-master/assembled-poses-v1.png](../../versions/epsilon/art/previews/round-40-charlie-2d-master/assembled-poses-v1.png)

### assembled-poses-v3.png

![assembled-poses-v3.png](../assets/23/23693cae7638e4d523474e96098b8b00e88db3d6ae764877b11893229de2f6bf.png)

Live source: [versions/epsilon/art/previews/round-40-charlie-2d-master/assembled-poses-v3.png](../../versions/epsilon/art/previews/round-40-charlie-2d-master/assembled-poses-v3.png)

### frame-000.png

![frame-000.png](../assets/27/27fc9624431fa236bc55cd5faa32cea4b50ae5f77be9cdf4403cb3fefd259fab.png)

Live source: [versions/epsilon/art/previews/round-40-charlie-2d-master/grid-crop-trial-v1/frame-000.png](../../versions/epsilon/art/previews/round-40-charlie-2d-master/grid-crop-trial-v1/frame-000.png)

### frame-001.png

![frame-001.png](../assets/77/77b00d5773e3ef69c055a95040452b0eaf41ad4f2132cdf2ec4ee5b9fa18cbab.png)

Live source: [versions/epsilon/art/previews/round-40-charlie-2d-master/grid-crop-trial-v1/frame-001.png](../../versions/epsilon/art/previews/round-40-charlie-2d-master/grid-crop-trial-v1/frame-001.png)

### frame-002.png

![frame-002.png](../assets/ae/aee84ea1c7f89a4373889267b5f7caf1c6636d87fb7bde2f9dd6e673be33f375.png)

Live source: [versions/epsilon/art/previews/round-40-charlie-2d-master/grid-crop-trial-v1/frame-002.png](../../versions/epsilon/art/previews/round-40-charlie-2d-master/grid-crop-trial-v1/frame-002.png)

### frame-003.png

![frame-003.png](../assets/21/21cb3339b3b88700c6f5aa8c5e19f5ac76df23158a5b40d096f01b88597a3f3d.png)

Live source: [versions/epsilon/art/previews/round-40-charlie-2d-master/grid-crop-trial-v1/frame-003.png](../../versions/epsilon/art/previews/round-40-charlie-2d-master/grid-crop-trial-v1/frame-003.png)

### frame-004.png

![frame-004.png](../assets/a6/a696054395a7ff60cf2558b072cb50425a3cd0427ea9cd3528c3e4d2ba327e2a.png)

Live source: [versions/epsilon/art/previews/round-40-charlie-2d-master/grid-crop-trial-v1/frame-004.png](../../versions/epsilon/art/previews/round-40-charlie-2d-master/grid-crop-trial-v1/frame-004.png)

### frame-005.png

![frame-005.png](../assets/38/38e625767677b7f85de1215f9bee12704a3b0067f01896ef8300739a362851e8.png)

Live source: [versions/epsilon/art/previews/round-40-charlie-2d-master/grid-crop-trial-v1/frame-005.png](../../versions/epsilon/art/previews/round-40-charlie-2d-master/grid-crop-trial-v1/frame-005.png)

### frame-006.png

![frame-006.png](../assets/53/53e74a66cf12463f40078d9976ae745ec34f94034565f1f7e8751d3de180ec07.png)

Live source: [versions/epsilon/art/previews/round-40-charlie-2d-master/grid-crop-trial-v1/frame-006.png](../../versions/epsilon/art/previews/round-40-charlie-2d-master/grid-crop-trial-v1/frame-006.png)

### frame-007.png

![frame-007.png](../assets/4e/4ec371e19be030635b2390a35f62ecbb63c07925ec77e25ec1c9bd72c6bc1a42.png)

Live source: [versions/epsilon/art/previews/round-40-charlie-2d-master/grid-crop-trial-v1/frame-007.png](../../versions/epsilon/art/previews/round-40-charlie-2d-master/grid-crop-trial-v1/frame-007.png)

### frame-008.png

![frame-008.png](../assets/ba/ba15df0429f9e3fc062795f21bb4d7e5e4c6acee18f7782cf57aa24f442a19d8.png)

Live source: [versions/epsilon/art/previews/round-40-charlie-2d-master/grid-crop-trial-v1/frame-008.png](../../versions/epsilon/art/previews/round-40-charlie-2d-master/grid-crop-trial-v1/frame-008.png)

### frame-009.png

![frame-009.png](../assets/f6/f692731f1da2ef44b82e577a8c34b71a6a8c8e0e61e24ce98e8c1524ecae9bda.png)

Live source: [versions/epsilon/art/previews/round-40-charlie-2d-master/grid-crop-trial-v1/frame-009.png](../../versions/epsilon/art/previews/round-40-charlie-2d-master/grid-crop-trial-v1/frame-009.png)

### frame-010.png

![frame-010.png](../assets/46/467799b11c18b48c508d336f6194e2c366c2058d61326b61cd2602d568e2bd40.png)

Live source: [versions/epsilon/art/previews/round-40-charlie-2d-master/grid-crop-trial-v1/frame-010.png](../../versions/epsilon/art/previews/round-40-charlie-2d-master/grid-crop-trial-v1/frame-010.png)

### frame-011.png

![frame-011.png](../assets/e5/e5fc4fdab9d77ed8197dd2a047bd9ea665ec78c62f947682ac3c50b7e6e18c98.png)

Live source: [versions/epsilon/art/previews/round-40-charlie-2d-master/grid-crop-trial-v1/frame-011.png](../../versions/epsilon/art/previews/round-40-charlie-2d-master/grid-crop-trial-v1/frame-011.png)

### native-frames-final-master-v3.png

![native-frames-final-master-v3.png](../assets/ce/ce2f9f2e9d4647799a9cfe5b405358ab07c2128ac35bec94305f3c11b2354d65.png)

Live source: [versions/epsilon/art/previews/round-40-charlie-2d-master/native-frames-final-master-v3.png](../../versions/epsilon/art/previews/round-40-charlie-2d-master/native-frames-final-master-v3.png)

### native-frames-master-v1-composite.png

![native-frames-master-v1-composite.png](../assets/df/df1288b228705336151b4ce705a9926909fd9b51df357bab2d4314dc924241bf.png)

Live source: [versions/epsilon/art/previews/round-40-charlie-2d-master/native-frames-master-v1-composite.png](../../versions/epsilon/art/previews/round-40-charlie-2d-master/native-frames-master-v1-composite.png) · [versions/epsilon/art/previews/round-40-charlie-2d-master/native-frames-master-v1.png](../../versions/epsilon/art/previews/round-40-charlie-2d-master/native-frames-master-v1.png)

### raw-on-matte-v2.png

![raw-on-matte-v2.png](../assets/95/9573077c46e83d47b407af9b1c4da6e65cb0b39068dbab648150c33b9f7159c8.png)

Live source: [versions/epsilon/art/previews/round-40-charlie-2d-master/raw-on-matte-v2.png](../../versions/epsilon/art/previews/round-40-charlie-2d-master/raw-on-matte-v2.png)

### raw-on-matte-v3.png

![raw-on-matte-v3.png](../assets/38/38889810b48c578e8eb7b9a2db6c55d26bbf2a65021eadec7ec1f4fac7ac1ae8.png)

Live source: [versions/epsilon/art/previews/round-40-charlie-2d-master/raw-on-matte-v3.png](../../versions/epsilon/art/previews/round-40-charlie-2d-master/raw-on-matte-v3.png)

### registered-fronts-v3.png

![registered-fronts-v3.png](../assets/8e/8eaedc59143f4b081a821173d6947b1b5126d543af6af7b5dba25c7e1352bcb4.png)

Live source: [versions/epsilon/art/previews/round-40-charlie-2d-master/registered-fronts-v3.png](../../versions/epsilon/art/previews/round-40-charlie-2d-master/registered-fronts-v3.png)

### turn-final-master-v3.proof.png

![turn-final-master-v3.proof.png](../assets/ff/ff8cf37a2ba665e6c660726711400c09d1fc02a2c5cf9e416b478d03d9652fcd.png)

Live source: [versions/epsilon/art/previews/round-40-charlie-2d-master/turn-final-master-v3.proof.png](../../versions/epsilon/art/previews/round-40-charlie-2d-master/turn-final-master-v3.proof.png)

### turn-master-v1.proof.png

![turn-master-v1.proof.png](../assets/88/88ed44478fce611732f68acbd7084f6c15b4abbf37995de303b2fa2a0050e995.png)

Live source: [versions/epsilon/art/previews/round-40-charlie-2d-master/turn-master-v1.proof.png](../../versions/epsilon/art/previews/round-40-charlie-2d-master/turn-master-v1.proof.png)

### workshop-final-master-v3.png

![workshop-final-master-v3.png](../assets/d2/d227b616d261378bda415df7e998bcc2acd5fb1c00f4a93fc09aa61700a393b3.png)

Live source: [versions/epsilon/art/previews/round-40-charlie-2d-master/workshop-final-master-v3.png](../../versions/epsilon/art/previews/round-40-charlie-2d-master/workshop-final-master-v3.png)

### workshop-master-v1-composite.png

![workshop-master-v1-composite.png](../assets/66/6684e4d690594a3e1785dfdbcc2730c9c3837b3c135986da8d00e1266b95f17c.png)

Live source: [versions/epsilon/art/previews/round-40-charlie-2d-master/workshop-master-v1-composite.png](../../versions/epsilon/art/previews/round-40-charlie-2d-master/workshop-master-v1-composite.png) · [versions/epsilon/art/previews/round-40-charlie-2d-master/workshop-master-v1.png](../../versions/epsilon/art/previews/round-40-charlie-2d-master/workshop-master-v1.png)

### painted-target-v17.png

![painted-target-v17.png](../assets/c2/c21f11ea3469f6722bb09d4a169f9de8c4ab4a5cdb8cee06e7b968d6fbf16887.png)

Live source: [versions/epsilon/art/source/round-36-belly-jaw-study/painted-target-v17.png](../../versions/epsilon/art/source/round-36-belly-jaw-study/painted-target-v17.png)

### layout-guide-v1.png

![layout-guide-v1.png](../assets/b5/b5f1920c01d7570f3aa84bff03363ca0fbac149c119a4ddf5a9a3812aa2911bf.png)

Live source: [versions/epsilon/art/sources/charlie-2d-master-v1/layout-guide-v1.png](../../versions/epsilon/art/sources/charlie-2d-master-v1/layout-guide-v1.png)

### layout-guide-v2.png

![layout-guide-v2.png](../assets/cd/cd287f03701fae805b663ffc3527f174e09c91fdc0f68aa279895be4c97a246e.png)

Live source: [versions/epsilon/art/sources/charlie-2d-master-v1/layout-guide-v2.png](../../versions/epsilon/art/sources/charlie-2d-master-v1/layout-guide-v2.png)

### master-sheet-v1.png

![master-sheet-v1.png](../assets/c8/c8381d541af529a9c177aece7f735ea90e8790661ec97af68660e6ead1ed2d15.png)

Live source: [versions/epsilon/art/sources/charlie-2d-master-v1/master-sheet-v1.png](../../versions/epsilon/art/sources/charlie-2d-master-v1/master-sheet-v1.png)

### master-sheet-v2.png

![master-sheet-v2.png](../assets/eb/ebb201270db8859e5decb75cf85ad1de099747dd061a357eb88408ce53f5f6d3.png)

Live source: [versions/epsilon/art/sources/charlie-2d-master-v1/master-sheet-v2.png](../../versions/epsilon/art/sources/charlie-2d-master-v1/master-sheet-v2.png)

### master-sheet-v3.png

![master-sheet-v3.png](../assets/a5/a5d6e16a766debe86c65287c463d73b5e1ff9ed51f25d6c13d4a59ca5a136a5e.png)

Live source: [versions/epsilon/art/sources/charlie-2d-master-v1/master-sheet-v3.png](../../versions/epsilon/art/sources/charlie-2d-master-v1/master-sheet-v3.png)

## Sources, prompts and reports

- [ART-DIRECTION.md](../assets/3a/3a44002012c19cbad44cee0b25e9ebb7c60d84be186140fca8c5e2d3721d6c48.md.txt) — [versions/epsilon/ART-DIRECTION.md](../../versions/epsilon/ART-DIRECTION.md)
- [COORDINATION.md](../assets/05/056a6863208cbc6fa24ecc8f710cd2fdf3295e08b8450ff07091a4e3a66b9f23.md.txt) — [versions/epsilon/COORDINATION.md](../../versions/epsilon/COORDINATION.md)
- [PLAN.md](../assets/38/38a8c93ccab89b41e72549664cc346453fa7d13e9e2721e9a9aecb5808e96b71.md.txt) — [versions/epsilon/PLAN.md](../../versions/epsilon/PLAN.md)
- [PRODUCTION.md](../assets/4c/4c64d8ab48989e26e35b21d75e9ce5fbaa939b3dee0a116bda72a173348b693d.md.txt) — [versions/epsilon/PRODUCTION.md](../../versions/epsilon/PRODUCTION.md)
- [manifest-v1.json](../assets/0c/0c392444c5e9a4130a5954bf248e6ca8471626a74dc50f676adc4ec719ca34ce.json) — [versions/epsilon/art/exports/charlie-2d-master-v1/manifest-v1.json](../../versions/epsilon/art/exports/charlie-2d-master-v1/manifest-v1.json)
- [manifest-v3.json](../assets/a4/a4b9d0535213208bf8ef21c985152de7dc063f34bd3085042bb7e216ff020162.json) — [versions/epsilon/art/exports/charlie-2d-master-v1/manifest-v3.json](../../versions/epsilon/art/exports/charlie-2d-master-v1/manifest-v3.json) · [versions/epsilon/art/exports/charlie-2d-master-v1/manifest.json](../../versions/epsilon/art/exports/charlie-2d-master-v1/manifest.json)
- [archive-v3.txt](../assets/cb/cb1a0976ff26cd853c0e576fa63504afd44b5e7e7316f6322047b5a4359f456d.txt) — [versions/epsilon/art/previews/round-40-charlie-2d-master/archive-v3.txt](../../versions/epsilon/art/previews/round-40-charlie-2d-master/archive-v3.txt)
- [component-v1-final.txt](../assets/9c/9c1d6a199f2847855c449545ec043aaf76bca4aa119d16578184a828513f489a.txt) — [versions/epsilon/art/previews/round-40-charlie-2d-master/component-v1-final.txt](../../versions/epsilon/art/previews/round-40-charlie-2d-master/component-v1-final.txt)
- [component-v1.txt](../assets/e9/e9540fa40b70da2251c7da5db2bf2278c3a01bf4a658429126ae84044884cf88.txt) — [versions/epsilon/art/previews/round-40-charlie-2d-master/component-v1.txt](../../versions/epsilon/art/previews/round-40-charlie-2d-master/component-v1.txt)
- [component-v3.txt](../assets/cd/cdd431458d99fab8c4a593953d55e34117892de862b1a98aa3a42a3404da70b6.txt) — [versions/epsilon/art/previews/round-40-charlie-2d-master/component-v3.txt](../../versions/epsilon/art/previews/round-40-charlie-2d-master/component-v3.txt)
- [delivery-source-sha256-v3.json](../assets/1b/1b52089262ea8cafa3ef75ee1f1012c91860047fd81a30e73fe8c2d0751812b1.json) — [versions/epsilon/art/previews/round-40-charlie-2d-master/delivery-source-sha256-v3.json](../../versions/epsilon/art/previews/round-40-charlie-2d-master/delivery-source-sha256-v3.json)
- [encode-final-master-v3.txt](../assets/b7/b7c916da3c04599fa1cbf2d9a5bde3a753afe8f73c79bbae212b887907d971a1.txt) — [versions/epsilon/art/previews/round-40-charlie-2d-master/encode-final-master-v3.txt](../../versions/epsilon/art/previews/round-40-charlie-2d-master/encode-final-master-v3.txt)
- [encode-master-v1-native.txt](../assets/e4/e46ed2bd9dbefe52ecc6a4be39fbf5b7beefed9f3a4a0900a069391267c6ae83.txt) — [versions/epsilon/art/previews/round-40-charlie-2d-master/encode-master-v1-native.txt](../../versions/epsilon/art/previews/round-40-charlie-2d-master/encode-master-v1-native.txt)
- [encode-master-v1.txt](../assets/dd/ddaaeca352fa1e0beb3c36f61b61a1ad16c41ed68e318860db5e28b79c1bf741.txt) — [versions/epsilon/art/previews/round-40-charlie-2d-master/encode-master-v1.txt](../../versions/epsilon/art/previews/round-40-charlie-2d-master/encode-master-v1.txt)
- [test_arena_motion_path.txt](../assets/a2/a2aecef5238e6fcc211d2440334b1698af8b103f33cd7c028e7c3cfce4b039da.txt) — [versions/epsilon/art/previews/round-40-charlie-2d-master/engine-checks-v3/test_arena_motion_path.txt](../../versions/epsilon/art/previews/round-40-charlie-2d-master/engine-checks-v3/test_arena_motion_path.txt)
- [test_arena_motion_review.txt](../assets/1b/1bc4bf501819df3c855eaba648ea6f3d7d7b623972592af9961c99e25c1349bf.txt) — [versions/epsilon/art/previews/round-40-charlie-2d-master/engine-checks-v3/test_arena_motion_review.txt](../../versions/epsilon/art/previews/round-40-charlie-2d-master/engine-checks-v3/test_arena_motion_review.txt)
- [test_arena_review.txt](../assets/a1/a16a5576be5bbcdf80e36ea30b8d23bd1e10b26e187dcc226daad18f0d5ff3bd.txt) — [versions/epsilon/art/previews/round-40-charlie-2d-master/engine-checks-v3/test_arena_review.txt](../../versions/epsilon/art/previews/round-40-charlie-2d-master/engine-checks-v3/test_arena_review.txt)
- [test_arena_review_v2.txt](../assets/ae/ae0908b0a23373650ad1e62155c4ab40f596f71ce18bea401f2af3e4ffc95777.txt) — [versions/epsilon/art/previews/round-40-charlie-2d-master/engine-checks-v3/test_arena_review_v2.txt](../../versions/epsilon/art/previews/round-40-charlie-2d-master/engine-checks-v3/test_arena_review_v2.txt)
- [test_arena_review_v3.txt](../assets/a2/a2c218e0198d03f0cc8fbf67828b6bedaec6d2ef3c8f0552eb66decd130f8848.txt) — [versions/epsilon/art/previews/round-40-charlie-2d-master/engine-checks-v3/test_arena_review_v3.txt](../../versions/epsilon/art/previews/round-40-charlie-2d-master/engine-checks-v3/test_arena_review_v3.txt)
- [test_arena_review_v4.txt](../assets/94/9440906c35673560212bf8197d976a73846197a246938b437be8520dc28c923d.txt) — [versions/epsilon/art/previews/round-40-charlie-2d-master/engine-checks-v3/test_arena_review_v4.txt](../../versions/epsilon/art/previews/round-40-charlie-2d-master/engine-checks-v3/test_arena_review_v4.txt)
- [test_coordinated_head.txt](../assets/c2/c20d05ecd334e86257660712596941d731fd6f1c7445bcfaf67efbbacb1256f9.txt) — [versions/epsilon/art/previews/round-40-charlie-2d-master/engine-checks-v3/test_coordinated_head.txt](../../versions/epsilon/art/previews/round-40-charlie-2d-master/engine-checks-v3/test_coordinated_head.txt)
- [test_coordination.txt](../assets/a6/a6098634c26da38a9a2b42e3f69e8590253c6bac01ee3b2671d0efdc81fa85fc.txt) — [versions/epsilon/art/previews/round-40-charlie-2d-master/engine-checks-v3/test_coordination.txt](../../versions/epsilon/art/previews/round-40-charlie-2d-master/engine-checks-v3/test_coordination.txt)
- [test_directional_review.txt](../assets/13/131381c9d8246d8a285fb60da91ea4235f75e8319651230442a42c1304248444.txt) — [versions/epsilon/art/previews/round-40-charlie-2d-master/engine-checks-v3/test_directional_review.txt](../../versions/epsilon/art/previews/round-40-charlie-2d-master/engine-checks-v3/test_directional_review.txt)
- [test_food_library.txt](../assets/bb/bbf191b4d3f46d3a460b22794783d955fefced3b9dbf59d65a0596e586e57fb2.txt) — [versions/epsilon/art/previews/round-40-charlie-2d-master/engine-checks-v3/test_food_library.txt](../../versions/epsilon/art/previews/round-40-charlie-2d-master/engine-checks-v3/test_food_library.txt)
- [test_neck_shoulder.txt](../assets/42/429cce7c7f0f8d5b58eee7a81cbde455b6ee9a1822b63634e9d3422ab97652ca.txt) — [versions/epsilon/art/previews/round-40-charlie-2d-master/engine-checks-v3/test_neck_shoulder.txt](../../versions/epsilon/art/previews/round-40-charlie-2d-master/engine-checks-v3/test_neck_shoulder.txt)
- [test_reference_scene.txt](../assets/17/176e1491675856abfb61cae9d24740565175036947c0130b62253eea3c84c1ea.txt) — [versions/epsilon/art/previews/round-40-charlie-2d-master/engine-checks-v3/test_reference_scene.txt](../../versions/epsilon/art/previews/round-40-charlie-2d-master/engine-checks-v3/test_reference_scene.txt)
- [test_snake_approved_head.txt](../assets/ef/ef3b7d31ba77c5ac830aeb882699177f8dc4a386aa92548512d3782a0781ac7a.txt) — [versions/epsilon/art/previews/round-40-charlie-2d-master/engine-checks-v3/test_snake_approved_head.txt](../../versions/epsilon/art/previews/round-40-charlie-2d-master/engine-checks-v3/test_snake_approved_head.txt)
- [test_snake_motion_path.txt](../assets/e7/e7a7a62ed1d58778fc9d72fdcb8f7ebdf40d17954a16579e4f5921b91653932d.txt) — [versions/epsilon/art/previews/round-40-charlie-2d-master/engine-checks-v3/test_snake_motion_path.txt](../../versions/epsilon/art/previews/round-40-charlie-2d-master/engine-checks-v3/test_snake_motion_path.txt)
- [test_snake_rig.txt](../assets/5e/5ea2459ae0adc66a6aa804b6da04ff8868a5720aff6e95ff3c0ea0b74df49bce.txt) — [versions/epsilon/art/previews/round-40-charlie-2d-master/engine-checks-v3/test_snake_rig.txt](../../versions/epsilon/art/previews/round-40-charlie-2d-master/engine-checks-v3/test_snake_rig.txt)
- [test_snake_skin_cloth.txt](../assets/14/14de5e28ade1422d5df3f2810f1ce9b82b9e2fbe7298054add57dc9a7f13bea6.txt) — [versions/epsilon/art/previews/round-40-charlie-2d-master/engine-checks-v3/test_snake_skin_cloth.txt](../../versions/epsilon/art/previews/round-40-charlie-2d-master/engine-checks-v3/test_snake_skin_cloth.txt)
- [test_sprite_lab.txt](../assets/26/2659508f7c793a20be92ef5df4d1527a3dcc360389884aae07eadea3424b0ea1.txt) — [versions/epsilon/art/previews/round-40-charlie-2d-master/engine-checks-v3/test_sprite_lab.txt](../../versions/epsilon/art/previews/round-40-charlie-2d-master/engine-checks-v3/test_sprite_lab.txt)
- [test_web_review.txt](../assets/b6/b608f67970a31ff6d70385b06833d6f493674ecc5a2bd06aef6878cac4a3e1b4.txt) — [versions/epsilon/art/previews/round-40-charlie-2d-master/engine-checks-v3/test_web_review.txt](../../versions/epsilon/art/previews/round-40-charlie-2d-master/engine-checks-v3/test_web_review.txt)
- [export-checks-v1.json](../assets/89/896d08b15e91a8f50b729952fb6ef0ae84fcac522c67d3d1a01e40264529dc4f.json) — [versions/epsilon/art/previews/round-40-charlie-2d-master/export-checks-v1.json](../../versions/epsilon/art/previews/round-40-charlie-2d-master/export-checks-v1.json)
- [export-components-v1.txt](../assets/72/72cba56fa772f76ff5a4ff4703d62be04667f6bcf167e97d1fe10e651ad9a320.txt) — [versions/epsilon/art/previews/round-40-charlie-2d-master/export-components-v1.txt](../../versions/epsilon/art/previews/round-40-charlie-2d-master/export-components-v1.txt)
- [export-v1.txt](../assets/86/863693a630035b1a8f7aa2973ef3c58bc55a58e99456d28669fbe6c05704e128.txt) — [versions/epsilon/art/previews/round-40-charlie-2d-master/export-v1.txt](../../versions/epsilon/art/previews/round-40-charlie-2d-master/export-v1.txt)
- [frame-archives-v3.json](../assets/57/57aa8b217531c573accb73c0c6e7e3ccc618742ad41c088c636e42fd4f18ea82.json) — [versions/epsilon/art/previews/round-40-charlie-2d-master/frame-archives-v3.json](../../versions/epsilon/art/previews/round-40-charlie-2d-master/frame-archives-v3.json)
- [import-component-v3.txt](../assets/8e/8e8a66ecc8d72dcfb81f8032bdb4d49376ad0a899e80eaf4222add48dc4e2f05.txt) — [versions/epsilon/art/previews/round-40-charlie-2d-master/import-component-v3.txt](../../versions/epsilon/art/previews/round-40-charlie-2d-master/import-component-v3.txt)
- [import-v1.txt](../assets/e5/e5073bb1f8e4153aeeedf993369ce0336f11580f9dea12b1f29c368923b1a7b5.txt) — [versions/epsilon/art/previews/round-40-charlie-2d-master/import-v1.txt](../../versions/epsilon/art/previews/round-40-charlie-2d-master/import-v1.txt)
- [interactive-v3.txt](../assets/89/89074bfde304c17a7e8a9bef726f5852067d4bbd8721896f83a4b9df3f16e949.txt) — [versions/epsilon/art/previews/round-40-charlie-2d-master/interactive-v3.txt](../../versions/epsilon/art/previews/round-40-charlie-2d-master/interactive-v3.txt)
- [native-checks-final-master-v3.json](../assets/07/074cc72cbd42d64fcc66dc1e50b8107cb3622b9ef050083b220010ded4960bd6.json) — [versions/epsilon/art/previews/round-40-charlie-2d-master/native-checks-final-master-v3.json](../../versions/epsilon/art/previews/round-40-charlie-2d-master/native-checks-final-master-v3.json)
- [native-checks-master-v1-composite.json](../assets/e5/e58f2f9956162961d964a4bb071885052e4e698c65cf1d06eb250a31be1d2cac.json) — [versions/epsilon/art/previews/round-40-charlie-2d-master/native-checks-master-v1-composite.json](../../versions/epsilon/art/previews/round-40-charlie-2d-master/native-checks-master-v1-composite.json)
- [native-checks-master-v1.json](../assets/d2/d2e77e391e038840eac9022431b7c9f2702f0e2dc1dc8d17da531931eea1162a.json) — [versions/epsilon/art/previews/round-40-charlie-2d-master/native-checks-master-v1.json](../../versions/epsilon/art/previews/round-40-charlie-2d-master/native-checks-master-v1.json)
- [native-final-master-v3.txt](../assets/45/45df9cf8e98ac87360713ddfc5624d4ed8a5b35876640ac7660bc9bf20c59a4e.txt) — [versions/epsilon/art/previews/round-40-charlie-2d-master/native-final-master-v3.txt](../../versions/epsilon/art/previews/round-40-charlie-2d-master/native-final-master-v3.txt)
- [native-frames-final-master-v3.zip](../assets/4a/4a954ff0d3590266f0c9320ad00f1fa9a7ed919f7dd0aab9fd10b0396b75a61e.zip) — [versions/epsilon/art/previews/round-40-charlie-2d-master/native-frames-final-master-v3.zip](../../versions/epsilon/art/previews/round-40-charlie-2d-master/native-frames-final-master-v3.zip)
- [native-frames-master-v1.zip](../assets/29/2901635dc31678e57ea9da5e2b2466e53c31597eb04ef868af3c28c8c6b49ff5.zip) — [versions/epsilon/art/previews/round-40-charlie-2d-master/native-frames-master-v1.zip](../../versions/epsilon/art/previews/round-40-charlie-2d-master/native-frames-master-v1.zip)
- [native-master-v1-composite.txt](../assets/22/220ba7e8bebe6bc9de5bfee729048f45bc776907a9cd1d20407bab8197428fe5.txt) — [versions/epsilon/art/previews/round-40-charlie-2d-master/native-master-v1-composite.txt](../../versions/epsilon/art/previews/round-40-charlie-2d-master/native-master-v1-composite.txt)
- [native-master-v1.txt](../assets/4e/4e5eb400d55c8e9cf4ac3acc860f381bec169fc796033c4d812f265173fdec69.txt) — [versions/epsilon/art/previews/round-40-charlie-2d-master/native-master-v1.txt](../../versions/epsilon/art/previews/round-40-charlie-2d-master/native-master-v1.txt)
- [raw-probe-v2.txt](../assets/e9/e9b67b6686ac9cbc94bbbe2de7f42ad9db315b9d01cf90df0bc5b40752edd784.txt) — [versions/epsilon/art/previews/round-40-charlie-2d-master/raw-probe-v2.txt](../../versions/epsilon/art/previews/round-40-charlie-2d-master/raw-probe-v2.txt)
- [raw-probe-v3.txt](../assets/33/337e94bba9c92dddaecf7a13fcdc92e68c8d7774c1f05aedaab829c74291937a.txt) — [versions/epsilon/art/previews/round-40-charlie-2d-master/raw-probe-v3.txt](../../versions/epsilon/art/previews/round-40-charlie-2d-master/raw-probe-v3.txt)
- [register-v3.txt](../assets/b2/b2479fb88c056f5585b5ae9a89f3271c786c30d8748ce4093fc9914449dc5a1f.txt) — [versions/epsilon/art/previews/round-40-charlie-2d-master/register-v3.txt](../../versions/epsilon/art/previews/round-40-charlie-2d-master/register-v3.txt)
- [registration-checks-v3.json](../assets/65/65fe475040c6170dc8489e75c2face412f1b42904495ea4f689c14130388598c.json) — [versions/epsilon/art/previews/round-40-charlie-2d-master/registration-checks-v3.json](../../versions/epsilon/art/previews/round-40-charlie-2d-master/registration-checks-v3.json)
- [suites-v3.txt](../assets/fa/fa49859f1a33181a9c36d56b0e426c631cfd1bfe35b2042dbc90f1a9c5c5ac80.txt) — [versions/epsilon/art/previews/round-40-charlie-2d-master/suites-v3.txt](../../versions/epsilon/art/previews/round-40-charlie-2d-master/suites-v3.txt)
- [turn-final-master-v3.json](../assets/0a/0a23e708f53253685e6dda9f0ce06d0221f1331f29110414823f5c5566db65c1.json) — [versions/epsilon/art/previews/round-40-charlie-2d-master/turn-final-master-v3.json](../../versions/epsilon/art/previews/round-40-charlie-2d-master/turn-final-master-v3.json)
- [turn-master-v1.json](../assets/96/96664c158cb194a7a59e1ddd3b5c1370b5e2d267bd08ed30d21c0d8c90bd9caf.json) — [versions/epsilon/art/previews/round-40-charlie-2d-master/turn-master-v1.json](../../versions/epsilon/art/previews/round-40-charlie-2d-master/turn-master-v1.json)
- [layout-guide-v1.json](../assets/b2/b262d2e52b7468670aa273a409ff7c3f2da7680306cbf150015a6f00c51d3bf9.json) — [versions/epsilon/art/sources/charlie-2d-master-v1/layout-guide-v1.json](../../versions/epsilon/art/sources/charlie-2d-master-v1/layout-guide-v1.json)
- [layout-guide-v2.json](../assets/7c/7c6f49eefa66446ec46ea5aaa49e48d96a0593b9d14dd7506d9961ff5dbfedd8.json) — [versions/epsilon/art/sources/charlie-2d-master-v1/layout-guide-v2.json](../../versions/epsilon/art/sources/charlie-2d-master-v1/layout-guide-v2.json)
- [master-sheet-v1.prompt.txt](../assets/2b/2bb3456bf3ad8075f8416a1cc021a6ad074e95f6cc68c807afadc02587b3df0e.txt) — [versions/epsilon/art/sources/charlie-2d-master-v1/master-sheet-v1.prompt.txt](../../versions/epsilon/art/sources/charlie-2d-master-v1/master-sheet-v1.prompt.txt)
- [master-sheet-v2.prompt.txt](../assets/a2/a24e8d0a9abe25b85560736a086ea3e3ccecac5cfdbf034a4571a0889c71d2ee.txt) — [versions/epsilon/art/sources/charlie-2d-master-v1/master-sheet-v2.prompt.txt](../../versions/epsilon/art/sources/charlie-2d-master-v1/master-sheet-v2.prompt.txt)
- [master-sheet-v3.prompt.txt](../assets/16/1605cef6d42f9afd4f054b534b3b10b5b1ac6041f7824ef6c6287867f7252b0d.txt) — [versions/epsilon/art/sources/charlie-2d-master-v1/master-sheet-v3.prompt.txt](../../versions/epsilon/art/sources/charlie-2d-master-v1/master-sheet-v3.prompt.txt)
- [charlie_2d.gd](../assets/79/79d4b625c08bf2a440aba276bddf134ff2a4d491eac546edcabf4a6e6573dd5e.gd) — [versions/epsilon/presentation/charlie2d/charlie_2d.gd](../../versions/epsilon/presentation/charlie2d/charlie_2d.gd)
- [charlie_2d.tscn](../assets/e4/e4ad01c645c2bedb30647b51a7772cfa69410b0903fe1bd3294c4fcef8ecb8cb.tscn) — [versions/epsilon/presentation/charlie2d/charlie_2d.tscn](../../versions/epsilon/presentation/charlie2d/charlie_2d.tscn)
- [capture_charlie2d.gd](../assets/c8/c8c36838191f4c761f43ed2e138a6f56c8638fe16790bc0cf6ae7e85718ada1f.gd) — [versions/epsilon/tests/capture_charlie2d.gd](../../versions/epsilon/tests/capture_charlie2d.gd)
- [test_charlie2d.gd](../assets/fb/fbcf7134d9f4d4b54218c647a4fcd9049d8e57c34da5f48cdd57bc432a821b90.gd) — [versions/epsilon/tests/test_charlie2d.gd](../../versions/epsilon/tests/test_charlie2d.gd)
- [charlie_2d_archive.py](../assets/79/79722f3d33abc6e0ad2f1035e9b4046f921034070616e64282f7d0e3e878dc27.py) — [versions/epsilon/tools/charlie_2d_archive.py](../../versions/epsilon/tools/charlie_2d_archive.py)
- [charlie_2d_guide.swift](../assets/ef/ef502af065f7aec629dfe3163fb378a5ed29706306267a129c88ecfec643805b.swift) — [versions/epsilon/tools/charlie_2d_guide.swift](../../versions/epsilon/tools/charlie_2d_guide.swift)
- [charlie_2d_pack.swift](../assets/43/43ff67c16049b21718dc66601ab3256da3860a4fb64f867030ce64c3c304ef83.swift) — [versions/epsilon/tools/charlie_2d_pack.swift](../../versions/epsilon/tools/charlie_2d_pack.swift)
- [charlie_2d_probe.swift](../assets/79/790913d9bb6dc8c47c05a2590bd77c6f5f423880595c2be7451b96204afe9a72.swift) — [versions/epsilon/tools/charlie_2d_probe.swift](../../versions/epsilon/tools/charlie_2d_probe.swift)
- [charlie_2d_register.swift](../assets/06/06010130a5060ab736fe2b51781a43d54758aabe31bfa2fc1e370210ba34c7ae.swift) — [versions/epsilon/tools/charlie_2d_register.swift](../../versions/epsilon/tools/charlie_2d_register.swift)
- [Launch-charlie-2d.command](../assets/6e/6eb7452b80a93a448430c416229eccd3ebf1e2731997384510ad6513a280f1a9.command) — [versions/epsilon/tools/launchers/Launch-charlie-2d.command](../../versions/epsilon/tools/launchers/Launch-charlie-2d.command)

## Related documentation

- [Prototype, visual updates, checks and remaining limits](../../versions/epsilon/art/previews/round-40-charlie-2d-master/README.md)
- [Normal and quarter-speed native replay](../../versions/epsilon/art/previews/round-40-charlie-2d-master/turn-final-master-v3.mp4)
- [Open the 2D workshop](../../versions/epsilon/tools/launchers/Launch-charlie-2d.command)

## Archive record

136 source files, 133 distinct file contents. [Entry metadata](../entries/r24-04-charlie-2d-master-v1.json) · [Snapshot hashes and provenance](../index.json)
