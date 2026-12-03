# Charlie fixed-camera 2D prototype: true yaw, disappearing underside and multi-turn case review

[Main changelog](../../CHANGELOG.md) · [History guide](../README.md) · [Previous change](r24-06-charlie-head-attitude-v1.md) · [Next change](r24-08-animation-retrospective.md)

Replace the pitched side-profile study with authored board-facing directions and update the prototype to exercise both turn senses, consecutive corners, short/long bodies and growth.

Status: review pending. Change date: 2026-11-29.

Files first archived on 2026-11-29. This page displays immutable snapshots; source links open working files.

## What changed

Alexandre clarified that Charlie should actually turn toward the top of the board, not keep facing right while lifting its chin. The white jaw and belly should become occluded progressively with that change in perspective. He requested a goal, an updated runnable prototype, regular visual updates and broad directional/position/multiple-turn edge-case coverage. The new primary 2D launcher opens a configurable fixed-camera workshop rather than the earlier single baked movement. The previous master launcher, original artwork, approved arena and earlier renderers remain preserved. No bandana is drawn.

Three separately preserved built-in ImageGen sheets use the old correctly oriented v7 yaw drawings as perspective reference, the approved East face and only the horizontal C expression reference. The first gives 24 complete head/short-neck yaw views; the second restores visible pale neck-to-jaw continuity; the third brings the posterior neck scales closer to the approved body palette and removes the dark collar-like cap. Every original output, exact prompt, guide and reference crop is retained. North shows green crown/back with no eye or pale jaw/neck stripe, South is frontal, and away-facing intermediate views hide the face and underside. Runtime does not rotate a side profile, fade white head pixels, warp facial features or crossfade views.

One shared rail and clock drives a continuous painted body/tail and the posterior port of a whole authored head/neck image. The image stays unrotated at scale1, selected from 24 fifteen-degree views. Its port is positioned at the actual front rail sample and tangent. A fixed3px overlap and a source-calibrated12–18px half-width reached over the last8px connect the tube to that whole front without a fitted neck curve. Body scales use the retained approved painting with tail-relative coordinates; the visible belly narrows with local view and vanishes on vertical runs. The rail endpoint is a presentation port; production collision-head occupancy is not established by this fixture.

The workshop exposes12 route fixtures and lengths1,2,3,6,10: clockwise/counterclockwise all corners, double-left/double-right, one-cell alternatingS, compactU, serpentine, long East/West straights, North/South approaches and queued growth. Route, length and all-heading modes combine native-size and2x detail, pause, step, scrub, speed, repeat, plain silhouette and path guides. Source/guide images, intermediate native views and movies were shared throughout work. The main20second film shows actual-speed double turns and tightS plus a slow East-to-North view comparison. A separate28second overview includes all12 fixtures and both complete heading sweeps, with its compressed route-clock factors explicitly recorded.

Independent workers owned the renderer, workshop/capture and validation contracts with distinct file ownership. Validation found real defects rather than treating geometry success as art approval: mirrored dorsal sampling made a fern pattern; replacing it with unmirrored green rows fixes that appearance. A native480px-body probe then showed texture clamping after the first249px repeat; explicitfract(UV.x) at all body lookups fixes it on Godot Compatibility. The North ten-cell route also hit a floating-point exact-length boundary; an in-board lead-in fixes the fixture without changing shared motion rules. The early headless capture is invalid and retained as rejected evidence.

Source-port validation remains strict. Initial single-line widths miss a few actual overlap-end pixels. A failed v3 export overconstrains every interior overlap line and aborts; its partial output/log is retained. V4/V5 producer checks use a10percent inset instead of the independent absolute1px inset, so guard changes alone cannot resolve actual edge misses. V6 corrects that producer contract and checks both sides of pixel-boundary rounding with a0.01px guard. It reuses the exact v4 PNG artwork and adjusts declared single-port widths only. No independent assertions or coverage thresholds were relaxed. All intermediate manifests, failed reports and previous shader states remain separately named.

Final independent checks pass10,249,253 assertions,5820 route/length poses and1,705,870 actual triangle examinations, with zero reversed/degenerate triangles and exact0px port/rail and section-center/rail error. All24 source views and eight ordered cardinal turns are exercised. Every one of720 half-degree headings passes all55 actual terminal source-coverage samples; all24 exact angles also pass. Pause/reset and held-growth body UV checks pass. Native expected-coordinate body readback is417/417 exactRGB matches, including228 beyond the first repeat, and all33 selected runtime/art hashes remain unchanged during validation.

All18 existing Epsilon suites pass. Final native capture passes32 headings and180 route/length states, identical paused pixels, growth-tail hold and source hash stability. Tail distance stays96px while growth advances7.2to28.8px. Encoded movies verify744x640,24fps,20/28seconds and decoded proof. All1152 authoritative native PNG frames are retained in CRC/source-SHA256-verified ZIPs. A separate preservation check confirms113 earlier artwork/master/runtime states match the factory start. Native macOS Godot4.6.3 Compatibility/M1Pro workshop startup and live process were verified. The README scope was declared before its edit while retaining the original factory starting hashes and prior artifact inventory.

This is an expanded presentation prototype with tested configured cases, not proof of every possible snake or gameplay situation. Body/front scale density and phase differ; a thin cream/source-pattern transition remains at the posterior cut and needs artistic refinement. The generated poses have some volume/pattern variation and exact original-pixel likeness is not established. The head projects ahead of its presentation port; real steering, collision/wall/self-clearance, feeding, arena lighting, production material advection, Web/phone performance and artistic approval remain separate milestones. No commit, push, deployment or external message was performed.

## Verification

All18 existing suites pass. Independent finalv6 passes10,249,253 assertions,5820 poses/1,705,870 triangles with no folds and exact rail/port errors; all24 views/eight turn orders/720 angular samples and terminal source coverage pass. Native body417/417 exact expectedRGB samples pass including repeat wrapping; pause/reset/heldgrowth and hash stability pass. Native final32headings/180route-length states and both movies pass, with1152 archived PNGs fully CRC/SHA256 verified. Native workshop process48682 and clean macOS4.6.3/M1Pro startup verified. True yaw is improved; posterior cream/pattern transition, exact likeness/material continuity, production collision/steering and platform acceptance remain separate. History build and scoped factory delivery pass:121 generated pages,3782 immutable files and all255 changed maintained file states verified; original starting hashes and all prior immutable artifact bindings are preserved. A subsequent concurrent shared-guide update is preserved in new integration entry r24-09 rather than modifying these frozen source snapshots; final combined verification passes123 pages,3786 immutable files and all255 owned changed states.

```sh
python3 tools/factory.py start charlie-2d-perspective-v2 --scope 'epsilon/presentation/charlie2d/**' --scope 'epsilon/art/sources/charlie-2d-perspective-v2/**' --scope 'epsilon/art/exports/charlie-2d-perspective-v2/**' --scope 'epsilon/art/previews/round-42-charlie-2d-perspective/**' --scope 'epsilon/tools/charlie_2d_perspective*' --scope 'epsilon/tools/launchers/Launch-charlie-2d.command' --scope 'epsilon/tools/launchers/Launch-charlie-2d-master-v1.command' --scope 'epsilon/tests/*charlie2d*' --scope 'epsilon/PLAN.md' --scope 'epsilon/ART-DIRECTION.md' --scope 'epsilon/COORDINATION.md' --scope 'epsilon/PRODUCTION.md' --scope 'history/entries/r24-07-charlie-2d-perspective-v2.json'
swift -module-cache-path /tmp/sinaps-2d-swift-cache epsilon/tools/charlie_2d_perspective_reference.swift
swift -module-cache-path /tmp/sinaps-2d-swift-cache epsilon/tools/charlie_2d_perspective_body_reference.swift
swift -module-cache-path /tmp/sinaps-2d-swift-cache epsilon/tools/charlie_2d_perspective_pack.swift --v4 > epsilon/art/previews/round-42-charlie-2d-perspective/pack-v4.txt 2>&1
swift -module-cache-path /tmp/sinaps-2d-swift-cache epsilon/tools/charlie_2d_perspective_pack.swift --v6 > epsilon/art/previews/round-42-charlie-2d-perspective/pack-v6.txt 2>&1
epsilon/tools/godot.sh --headless --path epsilon --script res://tests/test_charlie2d_perspective.gd -- --revision=v6
epsilon/tools/godot.sh --path epsilon --script res://art/previews/round-42-charlie-2d-perspective/independent-body-readback.gd -- --revision=v6
epsilon/tools/godot.sh --path epsilon --script res://tests/capture_charlie2d_perspective.gd --audio-driver Dummy -- --record --record-overview --revision=final-v6 > epsilon/art/previews/round-42-charlie-2d-perspective/native-final-v6.txt 2>&1
SINAPS_CHECK_REPORT_DIR=epsilon/art/previews/round-42-charlie-2d-perspective/engine-checks-final-v6 epsilon/tools/check_godot.sh > epsilon/art/previews/round-42-charlie-2d-perspective/suites-final-v6.txt 2>&1
swift -module-cache-path /tmp/sinaps-2d-swift-cache epsilon/tools/encode_coordination_video.swift /tmp/sinaps-charlie2d-perspective-final-v6 epsilon/art/previews/round-42-charlie-2d-perspective/turns-final-v6.mp4 24
swift -module-cache-path /tmp/sinaps-2d-swift-cache epsilon/tools/encode_coordination_video.swift /tmp/sinaps-charlie2d-perspective-final-v6-overview epsilon/art/previews/round-42-charlie-2d-perspective/case-overview-final-v6.mp4 24
python3 epsilon/tools/charlie_2d_perspective_archive.py > epsilon/art/previews/round-42-charlie-2d-perspective/archive-final-v6.txt
epsilon/tools/godot.sh --path epsilon --resolution 1360x920 presentation/charlie2d/perspective_workshop.tscn > epsilon/art/previews/round-42-charlie-2d-perspective/interactive-final-v6.txt 2>&1
ps -axo pid,etime,args | rg '[G]odot.*presentation/charlie2d/perspective_workshop.tscn'
Compare original factory starting hashes for113 earlier source/master states; preserved-sources-final-v6.json
Declare epsilon/README.md scope before its edit, preserving the starting files and history_artifacts inventories
python3 history/tools/history.py build
python3 tools/factory.py verify --session charlie-2d-perspective-v2
```

## Videos

### case-overview-final-v6.mp4

<video controls preload="metadata" src="../assets/ef/ef1426b7c2c2dbd4f45842fe12bfc672d63c7a44d0a89bc2adfff80bb5b15ed7.mp4" poster="../assets/00/00ed2b43483d2df6de018a1a1ed995c29830d860c25da2ed51220cf3d4ad38fa.png"></video>

[Open video](../assets/ef/ef1426b7c2c2dbd4f45842fe12bfc672d63c7a44d0a89bc2adfff80bb5b15ed7.mp4)

Live source: [versions/epsilon/art/previews/round-42-charlie-2d-perspective/case-overview-final-v6.mp4](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/case-overview-final-v6.mp4)

### turns-final-v6.mp4

<video controls preload="metadata" src="../assets/91/913798448b301a7959731b19aa8ea528574a574452ae96c90fec863e905b7f69.mp4" poster="../assets/bd/bd3e41cbe198d598d410c384d984cfae43d9bc14117da0c3d0bd1295dba354dc.png"></video>

[Open video](../assets/91/913798448b301a7959731b19aa8ea528574a574452ae96c90fec863e905b7f69.mp4)

Live source: [versions/epsilon/art/previews/round-42-charlie-2d-perspective/turns-final-v6.mp4](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/turns-final-v6.mp4)

## Images and artwork

### charlie-east-finish-v1.png

![charlie-east-finish-v1.png](../assets/4b/4b77a23aee972aad109d8777123b31e840c363747df6acb647198c861cae45e1.png)

Live source: [versions/epsilon/art/exports/arena-review-v4/charlie-east-finish-v1.png](../../versions/epsilon/art/exports/arena-review-v4/charlie-east-finish-v1.png)

### front-v1-000.png

![front-v1-000.png](../assets/1d/1da804b5c468e692a77e4b19978173c631ae7634f219daf0e3fc5baa17f1634a.png)

Live source: [versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v1-000.png](../../versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v1-000.png)

### front-v1-015.png

![front-v1-015.png](../assets/3b/3b255782091d30d7d7b851a56674d42a4364c642890320de2c7e6d032877847f.png)

Live source: [versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v1-015.png](../../versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v1-015.png)

### front-v1-030.png

![front-v1-030.png](../assets/03/0314fbb4c94755974eed756a85064e37f969a21849944ea9b04876dd0783db9c.png)

Live source: [versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v1-030.png](../../versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v1-030.png)

### front-v1-045.png

![front-v1-045.png](../assets/b5/b568f68b3dd33619cb7b9bd455997cbb9bc514f3e732891ae26757e5437edae6.png)

Live source: [versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v1-045.png](../../versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v1-045.png)

### front-v1-060.png

![front-v1-060.png](../assets/b6/b62bb40340280d427f701e6d49c890450681cf55565749cfab0b47be177ad072.png)

Live source: [versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v1-060.png](../../versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v1-060.png)

### front-v1-075.png

![front-v1-075.png](../assets/af/aff5defa36a6c30e636a7efa902959fca2d7e6ef1ee7cab9a802706ac6f32003.png)

Live source: [versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v1-075.png](../../versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v1-075.png)

### front-v1-090.png

![front-v1-090.png](../assets/dd/dd34195bcfc024bc983f4b2d9b0521b808afee188397a2d7d60df00aa84c67d4.png)

Live source: [versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v1-090.png](../../versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v1-090.png)

### front-v1-105.png

![front-v1-105.png](../assets/95/954defb4161d07684d95a63a05204e153d779b225fcf9117de61d5dd00213520.png)

Live source: [versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v1-105.png](../../versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v1-105.png)

### front-v1-120.png

![front-v1-120.png](../assets/8f/8f241f42dcf03a4d5036151e429aa5f42616f3df22294da6ef2ec432aa32d7fe.png)

Live source: [versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v1-120.png](../../versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v1-120.png)

### front-v1-135.png

![front-v1-135.png](../assets/b3/b350861a7bccea3fc635ca9317dae500277a52b6cff2b1e25a0ae6cd9955190c.png)

Live source: [versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v1-135.png](../../versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v1-135.png)

### front-v1-150.png

![front-v1-150.png](../assets/04/04fe5fe982f1534a49d21f5618c9934742918f8cbaaff6dc196bba3f8e51812e.png)

Live source: [versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v1-150.png](../../versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v1-150.png)

### front-v1-165.png

![front-v1-165.png](../assets/87/87e153f2747d70da7673f2a8f5af70832ca9d216632eb6edaa092372eb16bf24.png)

Live source: [versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v1-165.png](../../versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v1-165.png)

### front-v1-180.png

![front-v1-180.png](../assets/01/01c575ab0015f6be427c75441bd2dd9763f767534e174b809c5268d4911e6a42.png)

Live source: [versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v1-180.png](../../versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v1-180.png)

### front-v1-195.png

![front-v1-195.png](../assets/8f/8fe92701febc83b73aa768c47200bf832722ea198fbc10283470af627adba50a.png)

Live source: [versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v1-195.png](../../versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v1-195.png)

### front-v1-210.png

![front-v1-210.png](../assets/48/489bb4775b014f1a7eff6692d98530c2e3306d2b461a51fe888991aab539afdc.png)

Live source: [versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v1-210.png](../../versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v1-210.png)

### front-v1-225.png

![front-v1-225.png](../assets/ec/ec28d7bcb11211c8f8d5178648e65e22e743d996dd5811f6645fe95fdc227e1b.png)

Live source: [versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v1-225.png](../../versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v1-225.png)

### front-v1-240.png

![front-v1-240.png](../assets/62/62a8d90d860ff29e42936efc74ab9497d0bb44c885706c4a6ecfd40936448c26.png)

Live source: [versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v1-240.png](../../versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v1-240.png)

### front-v1-255.png

![front-v1-255.png](../assets/af/afa53682f3476546d69adf8be64a5bffdb2c40499834d8ac42303796ca67c300.png)

Live source: [versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v1-255.png](../../versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v1-255.png)

### front-v1-270.png

![front-v1-270.png](../assets/24/24453d707d5955c15ce4d22664c80b056014a11334a6937ac14d341d2b531a9e.png)

Live source: [versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v1-270.png](../../versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v1-270.png)

### front-v1-285.png

![front-v1-285.png](../assets/f8/f8fc0ed1f1359a756f7849a18454e730b9a1dd627535c3ac5139cd2c28d20584.png)

Live source: [versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v1-285.png](../../versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v1-285.png)

### front-v1-300.png

![front-v1-300.png](../assets/ee/ee4a8c70c21c6e077a7bbe56a54551e3d9665f1d14f0e91c4d4f5bc5a4e2b2c3.png)

Live source: [versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v1-300.png](../../versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v1-300.png)

### front-v1-315.png

![front-v1-315.png](../assets/b2/b2dbd5841451d0fd76719bc7f821a38821af8121465c1110a5da2f1d3cd6607d.png)

Live source: [versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v1-315.png](../../versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v1-315.png)

### front-v1-330.png

![front-v1-330.png](../assets/53/536e9c401834552577865c5f2f3cb0523dbddd6ee71b128f8ab1630c92190470.png)

Live source: [versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v1-330.png](../../versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v1-330.png)

### front-v1-345.png

![front-v1-345.png](../assets/59/59ca17b672c9f15548d4bab8b0f13bc6579cd2d490b89e092279c9a3def48536.png)

Live source: [versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v1-345.png](../../versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v1-345.png)

### front-v2-000.png

![front-v2-000.png](../assets/ef/ef080d1c0c8bab58ac11bb7b4305d2e4df603bc206cc320a370c3ab5dda13324.png)

Live source: [versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v2-000.png](../../versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v2-000.png)

### front-v2-015.png

![front-v2-015.png](../assets/5a/5aad9cc71d9d729d85cc48f05114a0eeb17f9ad3c3b953612207483af25bc4c0.png)

Live source: [versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v2-015.png](../../versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v2-015.png)

### front-v2-030.png

![front-v2-030.png](../assets/b8/b8b62350c51e43800f2b94a7838e1c6c32c782d7d1a32fa7b19a74fa3e032c89.png)

Live source: [versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v2-030.png](../../versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v2-030.png)

### front-v2-045.png

![front-v2-045.png](../assets/be/be5c8928be0ada249bb7ae411bf23eb59ff97ca3a45cd7705c7bc9e74d6d68a2.png)

Live source: [versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v2-045.png](../../versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v2-045.png)

### front-v2-060.png

![front-v2-060.png](../assets/42/42c2a40f208d4e269a320ed8d56c8aacec68aa6e7a5fe345d3d225fbf8deee2d.png)

Live source: [versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v2-060.png](../../versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v2-060.png)

### front-v2-075.png

![front-v2-075.png](../assets/db/db708e9c1f5890acdb74aa5635abfd4b1ae65cf49876edb6330538859dd59bdc.png)

Live source: [versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v2-075.png](../../versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v2-075.png)

### front-v2-090.png

![front-v2-090.png](../assets/3a/3aa117e31703b1f14e5bf1b98ff6b373e62f4d60ade1afc2ede0a059aa570669.png)

Live source: [versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v2-090.png](../../versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v2-090.png)

### front-v2-105.png

![front-v2-105.png](../assets/6b/6b307421e9eb57e5964e72ff87cb481732e7d3ea1ed1b40617456c11f05c453e.png)

Live source: [versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v2-105.png](../../versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v2-105.png)

### front-v2-120.png

![front-v2-120.png](../assets/71/715ac4616289e79460cc56382cd1720227576d6a4bc9562ee59b949dd3e05d24.png)

Live source: [versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v2-120.png](../../versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v2-120.png)

### front-v2-135.png

![front-v2-135.png](../assets/38/3882ec5535ee45fe5b1bcead4ed56f9a95d9d48d939edd793b99ed0c38cb3d49.png)

Live source: [versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v2-135.png](../../versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v2-135.png)

### front-v2-150.png

![front-v2-150.png](../assets/cd/cda7080ce5f0d83f17de15af1411ba33a7326e068b2fc879a2399054bfd3cc24.png)

Live source: [versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v2-150.png](../../versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v2-150.png)

### front-v2-165.png

![front-v2-165.png](../assets/aa/aaed0fbe967d27b6b851dd977feb30346c12a6ecbdf727922446e6fa46781350.png)

Live source: [versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v2-165.png](../../versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v2-165.png)

### front-v2-180.png

![front-v2-180.png](../assets/c7/c742e218b84194ec7eda66e5fd22d495db9fc35c363935be735685fd238c449b.png)

Live source: [versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v2-180.png](../../versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v2-180.png)

### front-v2-195.png

![front-v2-195.png](../assets/02/02cb22801e5e26ddb70c953243062fdbecec22cd1194f5ad85ec23c32c970365.png)

Live source: [versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v2-195.png](../../versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v2-195.png)

### front-v2-210.png

![front-v2-210.png](../assets/01/01133f6d2957f1f6b5f09817d88f2aae9e4a5242a55b1d20e42f5510e9b4590c.png)

Live source: [versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v2-210.png](../../versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v2-210.png)

### front-v2-225.png

![front-v2-225.png](../assets/01/01eece047921b0e7159499a14565cd2314db0fc67be42f8454784bb5869cd94c.png)

Live source: [versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v2-225.png](../../versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v2-225.png)

### front-v2-240.png

![front-v2-240.png](../assets/c7/c756834e52701e32df0879c6e00ff99411cd43b02ab862f3bba60102c55b49ff.png)

Live source: [versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v2-240.png](../../versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v2-240.png)

### front-v2-255.png

![front-v2-255.png](../assets/db/dbdb4515e151a8e22af94cee8c4abcad63b48b543ebcd3160897e2941416e29a.png)

Live source: [versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v2-255.png](../../versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v2-255.png)

### front-v2-270.png

![front-v2-270.png](../assets/d7/d767b366ace0d4eeee949d908875a9e1ea1fd793ae867fd1e857e137e46f75ac.png)

Live source: [versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v2-270.png](../../versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v2-270.png)

### front-v2-285.png

![front-v2-285.png](../assets/a8/a89c45b789e6efdffd5c8c465e22279d482da41e5d5ed1a29bcf778ef38c577c.png)

Live source: [versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v2-285.png](../../versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v2-285.png)

### front-v2-300.png

![front-v2-300.png](../assets/60/60aa416b1b44e4fbc88e02e3d90321e65e281d3118b0713c17f31f8edf407e02.png)

Live source: [versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v2-300.png](../../versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v2-300.png)

### front-v2-315.png

![front-v2-315.png](../assets/9d/9dd0fe855046c29ea54eed38aeed6f9a76d45d9a1f4db8ef12573c8deb1ef62e.png)

Live source: [versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v2-315.png](../../versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v2-315.png)

### front-v2-330.png

![front-v2-330.png](../assets/1f/1f315a0afeb4aba5aaaca12268f4ab7dc102ccda00d39f1221fb24d2ac995b14.png)

Live source: [versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v2-330.png](../../versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v2-330.png)

### front-v2-345.png

![front-v2-345.png](../assets/7a/7aef8f3d17cbb13fc92a1146a7151b9224e05cfe1179ab6cce7507ce5997baa6.png)

Live source: [versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v2-345.png](../../versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v2-345.png)

### front-v3-000.png

![front-v3-000.png](../assets/1e/1ea5a71541400b099fbd8460748a80e48867b776551b6b2b433c70ec21098dcf.png)

Live source: [versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v3-000.png](../../versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v3-000.png)

### front-v4-000.png

![front-v4-000.png](../assets/c9/c9507f3f062e25d20639314035f3dc60420b643dc62b7b03b9576033bbe21011.png)

Live source: [versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v4-000.png](../../versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v4-000.png)

### front-v4-015.png

![front-v4-015.png](../assets/b9/b94b56cae0111d557c84f27eb6cd31092fa73ba844b5f35189387a36aed0f169.png)

Live source: [versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v4-015.png](../../versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v4-015.png)

### front-v4-030.png

![front-v4-030.png](../assets/ec/eca65c2be2d5a77a6adc14a799c6efb10bdfb58d9f62ce1b9c88e93d15cd396a.png)

Live source: [versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v4-030.png](../../versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v4-030.png)

### front-v4-045.png

![front-v4-045.png](../assets/b0/b0c9aa40448bc919a0f07ca95751a7d730301e5a8005d3e5b9d19787308ea2cb.png)

Live source: [versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v4-045.png](../../versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v4-045.png)

### front-v4-060.png

![front-v4-060.png](../assets/2f/2fa15cf5addf697da914ab65bc7ce4031f6141ee37d061c5361b035fa9f0325d.png)

Live source: [versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v4-060.png](../../versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v4-060.png)

### front-v4-075.png

![front-v4-075.png](../assets/45/456b261102bef61d8af3b04bf99fd071f9003434cb25efbadc01eb493e2340e4.png)

Live source: [versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v4-075.png](../../versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v4-075.png)

### front-v4-090.png

![front-v4-090.png](../assets/f6/f6cbf9df3f441346da44084e8b8cc12250afb4ebc9a61e91b80650400ee51d94.png)

Live source: [versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v4-090.png](../../versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v4-090.png)

### front-v4-105.png

![front-v4-105.png](../assets/a0/a099183af50150d8813c97110e0dafc96ebe529e86aee637fb52cf886bddfd21.png)

Live source: [versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v4-105.png](../../versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v4-105.png)

### front-v4-120.png

![front-v4-120.png](../assets/e7/e758d07c85abcfce2f64cef7753e62357a154eff3c71b22fcd75ea5805037567.png)

Live source: [versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v4-120.png](../../versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v4-120.png)

### front-v4-135.png

![front-v4-135.png](../assets/17/170141b6eb60c58d74e92fe86504a56d4ad390d86291b3e7d65926d230227eee.png)

Live source: [versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v4-135.png](../../versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v4-135.png)

### front-v4-150.png

![front-v4-150.png](../assets/8f/8fa21ab6b84681d8c203868f1e7df7fab59352244c72d7758a77085fb698357b.png)

Live source: [versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v4-150.png](../../versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v4-150.png)

### front-v4-165.png

![front-v4-165.png](../assets/66/665a10d67510f8bf4d332d8ab0b2f4ba5bd7efc294d8d337468bd31c27b80281.png)

Live source: [versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v4-165.png](../../versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v4-165.png)

### front-v4-180.png

![front-v4-180.png](../assets/54/545cf1d099f6a7e228dfd927e17d254a91c11225740f0da5457439995cbde34a.png)

Live source: [versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v4-180.png](../../versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v4-180.png)

### front-v4-195.png

![front-v4-195.png](../assets/f1/f1900c30147315d4fe01833b713399997ff15b703032ff31f8fc256171bbee17.png)

Live source: [versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v4-195.png](../../versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v4-195.png)

### front-v4-210.png

![front-v4-210.png](../assets/2a/2a5e9a6b4ca63bc3e3a6ff8d789f3651304b085f2dffb2ead3484b57edcfe4ad.png)

Live source: [versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v4-210.png](../../versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v4-210.png)

### front-v4-225.png

![front-v4-225.png](../assets/e4/e46a8cd4719eff238d48835fffe3a2580cf6363b5015ec1f5e5b156816324faf.png)

Live source: [versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v4-225.png](../../versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v4-225.png)

### front-v4-240.png

![front-v4-240.png](../assets/07/07b0893cafac1e5a78f0e9299e4c6772e6908556371f2b088ccfd50ef3d9953a.png)

Live source: [versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v4-240.png](../../versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v4-240.png)

### front-v4-255.png

![front-v4-255.png](../assets/f3/f34dae26b8b517777725c5e799316050a59dd76e069c5b2af910363bd3628524.png)

Live source: [versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v4-255.png](../../versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v4-255.png)

### front-v4-270.png

![front-v4-270.png](../assets/00/00b9688b7c374600ca726a1885de1a9b55e55158b9fcd74d96934b41be880f75.png)

Live source: [versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v4-270.png](../../versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v4-270.png)

### front-v4-285.png

![front-v4-285.png](../assets/45/45e2d08f229a184bf0879141d9c83f2bbb918760b6a59f83b1045b2816158b0b.png)

Live source: [versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v4-285.png](../../versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v4-285.png)

### front-v4-300.png

![front-v4-300.png](../assets/3d/3d665f7a010f9027a9bebca4217671be2a26cc3bcafc1ee24543fe56f7d2873e.png)

Live source: [versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v4-300.png](../../versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v4-300.png)

### front-v4-315.png

![front-v4-315.png](../assets/21/21458774e39ac405a079c1dd6597982541b8517d2fac4bdca10af21cc86e52ed.png)

Live source: [versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v4-315.png](../../versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v4-315.png)

### front-v4-330.png

![front-v4-330.png](../assets/f7/f74a0d41c0772ff5ad5c8fd3344c57fe080ece6bb460ef0e5a4c0d175a9d43e0.png)

Live source: [versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v4-330.png](../../versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v4-330.png)

### front-v4-345.png

![front-v4-345.png](../assets/4c/4cf4f8cbac17610171267e7c9191f224251ebceb2e38033724762b4e708fff7d.png)

Live source: [versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v4-345.png](../../versions/epsilon/art/exports/charlie-2d-perspective-v2/front-v4-345.png)

### e-closed.png

![e-closed.png](../assets/f4/f428ef2a66f6fdee21fb70a0507ad4e3fc8097480f0dda378727fedbb8f12dce.png)

Live source: [versions/epsilon/art/exports/snake-rig-v7/e-closed.png](../../versions/epsilon/art/exports/snake-rig-v7/e-closed.png)

### board-final-v6.png

![board-final-v6.png](../assets/3a/3a5aad36822da9020237005db1f02a31a7612d1d408a0da6aad0c805e6cb6acd.png)

Live source: [versions/epsilon/art/previews/round-42-charlie-2d-perspective/board-final-v6.png](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/board-final-v6.png) · [versions/epsilon/art/previews/round-42-charlie-2d-perspective/board-review-v4.png](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/board-review-v4.png)

### board-first-native-v2.png

![board-first-native-v2.png](../assets/ae/ae4fa83da5a60c06ae0bca3b3e6a3bb4bba8926fe4cbcec654c119b9dd30fd5c.png)

Live source: [versions/epsilon/art/previews/round-42-charlie-2d-perspective/board-first-native-v2.png](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/board-first-native-v2.png)

### body-paint-v3-directions.png

![body-paint-v3-directions.png](../assets/78/78e33bd0fa84cee6ca0469b2e283d932bfadbc1724250e59dd73325679ceab8c.png)

Live source: [versions/epsilon/art/previews/round-42-charlie-2d-perspective/body-paint-v3-directions.png](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/body-paint-v3-directions.png)

### case-overview-final-v6.proof.png

![case-overview-final-v6.proof.png](../assets/00/00ed2b43483d2df6de018a1a1ed995c29830d860c25da2ed51220cf3d4ad38fa.png)

Live source: [versions/epsilon/art/previews/round-42-charlie-2d-perspective/case-overview-final-v6.proof.png](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/case-overview-final-v6.proof.png)

### directions-final-v6.png

![directions-final-v6.png](../assets/2c/2c1beaf67c4ca18899c994b78a3bd370692aa665979c490285326801a1bf55cc.png)

Live source: [versions/epsilon/art/previews/round-42-charlie-2d-perspective/directions-final-v6.png](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/directions-final-v6.png)

### directions-first-native-v2.png

![directions-first-native-v2.png](../assets/ff/ff0a4cbe4ce4d80e591de33b6846a4dbc7864f724102c76d6d7779baec8caff3.png)

Live source: [versions/epsilon/art/previews/round-42-charlie-2d-perspective/directions-first-native-v2.png](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/directions-first-native-v2.png)

### directions-review-v4.png

![directions-review-v4.png](../assets/1c/1caae09b1582d05380cce2c5ee120a8f8f7089228bdfed3771aee621c6a3b728.png)

Live source: [versions/epsilon/art/previews/round-42-charlie-2d-perspective/directions-review-v4.png](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/directions-review-v4.png)

### directions-v1.png

![directions-v1.png](../assets/28/283612be5382b3298eb753db43cdb53d0367166fdfa6e70fb47210d810b15431.png)

Live source: [versions/epsilon/art/previews/round-42-charlie-2d-perspective/directions-v1.png](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/directions-v1.png)

### directions-v2.png

![directions-v2.png](../assets/79/79794f3397af2cd727174d7a0e3c5493b4cf08a3601a869d3cc4e3bbcef4dda0.png)

Live source: [versions/epsilon/art/previews/round-42-charlie-2d-perspective/directions-v2.png](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/directions-v2.png)

### directions-v4.png

![directions-v4.png](../assets/aa/aad60c68bb3855f7c196d9ab27a906d7728dfb62b2cda29dd4debaa28eec962a.png)

Live source: [versions/epsilon/art/previews/round-42-charlie-2d-perspective/directions-v4.png](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/directions-v4.png) · [versions/epsilon/art/previews/round-42-charlie-2d-perspective/directions-v5.png](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/directions-v5.png) · [versions/epsilon/art/previews/round-42-charlie-2d-perspective/directions-v6.png](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/directions-v6.png)

### growth-hold-final-v6.png

![growth-hold-final-v6.png](../assets/cd/cdc308df7e310bc89f0759d8169df7df3d4b7e823cc423f73192a228c0b6b3cb.png)

Live source: [versions/epsilon/art/previews/round-42-charlie-2d-perspective/growth-hold-final-v6.png](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/growth-hold-final-v6.png) · [versions/epsilon/art/previews/round-42-charlie-2d-perspective/growth-hold-review-v4.png](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/growth-hold-review-v4.png)

### growth-hold-first-native-v2.png

![growth-hold-first-native-v2.png](../assets/55/5545d1a63e6bb7de5659f7cb4c82dcbbb81f39836508143a4dc01414b5aff39d.png)

Live source: [versions/epsilon/art/previews/round-42-charlie-2d-perspective/growth-hold-first-native-v2.png](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/growth-hold-first-native-v2.png)

### independent-native-body-v2.png

![independent-native-body-v2.png](../assets/4d/4d44c58f109d5f7f457a2a008d5cdf1eeab275ab995bfdee8f2567a1bb449c7c.png)

Live source: [versions/epsilon/art/previews/round-42-charlie-2d-perspective/independent-native-body-v2.png](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/independent-native-body-v2.png)

### independent-native-body-v3.png

![independent-native-body-v3.png](../assets/53/53e40f8b7fd33644dbe8c9c3f86346a3bb06315940314e1730cb525a7026241f.png)

Live source: [versions/epsilon/art/previews/round-42-charlie-2d-perspective/independent-native-body-v3.png](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/independent-native-body-v3.png)

### independent-native-body-v4.png

![independent-native-body-v4.png](../assets/ef/efa2f3e546135901a8ac3be41debf981cbec916ca6763a1051eebb6c376d02ac.png)

Live source: [versions/epsilon/art/previews/round-42-charlie-2d-perspective/independent-native-body-v4.png](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/independent-native-body-v4.png) · [versions/epsilon/art/previews/round-42-charlie-2d-perspective/independent-native-body-v6.png](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/independent-native-body-v6.png)

### independent-native-front-crop-v4.png

![independent-native-front-crop-v4.png](../assets/55/550307ab9da1230189915f628a61a5f26276ce3a001cc350b25c763011d1f5a8.png)

Live source: [versions/epsilon/art/previews/round-42-charlie-2d-perspective/independent-native-front-crop-v4.png](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/independent-native-front-crop-v4.png)

### joins-1-cells-final-v6.png

![joins-1-cells-final-v6.png](../assets/ae/aeafd9e89df9ba8eb7aa9cbca8090b2d33a26d576da188e6dc7919eebb577423.png)

Live source: [versions/epsilon/art/previews/round-42-charlie-2d-perspective/joins-1-cells-final-v6.png](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/joins-1-cells-final-v6.png)

### joins-1-cells-first-native-v2.png

![joins-1-cells-first-native-v2.png](../assets/2d/2d87bfbc40ec08500db38b9ed2f6f2bb4da376d9ebdc234cab60651ed9209259.png)

Live source: [versions/epsilon/art/previews/round-42-charlie-2d-perspective/joins-1-cells-first-native-v2.png](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/joins-1-cells-first-native-v2.png)

### joins-1-cells-review-v4.png

![joins-1-cells-review-v4.png](../assets/a2/a252b7da95ce6b1fd2fdc438a6735d3e1847fda911ef9096060fbe612a69bd45.png)

Live source: [versions/epsilon/art/previews/round-42-charlie-2d-perspective/joins-1-cells-review-v4.png](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/joins-1-cells-review-v4.png)

### joins-10-cells-final-v6.png

![joins-10-cells-final-v6.png](../assets/04/04bcd6df752f5ad538a1a0eb687af9ff1b2f617106da6dc59e82da537d491618.png)

Live source: [versions/epsilon/art/previews/round-42-charlie-2d-perspective/joins-10-cells-final-v6.png](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/joins-10-cells-final-v6.png)

### joins-10-cells-first-native-v2.png

![joins-10-cells-first-native-v2.png](../assets/1f/1f1e866585875a06d55f165182fa1f08e021373fa1f9d999116c421105917e36.png)

Live source: [versions/epsilon/art/previews/round-42-charlie-2d-perspective/joins-10-cells-first-native-v2.png](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/joins-10-cells-first-native-v2.png)

### joins-10-cells-review-v4.png

![joins-10-cells-review-v4.png](../assets/f6/f612a0e0135d075756bde85563db418c42c564e57a21407d8a5783020af4e036.png)

Live source: [versions/epsilon/art/previews/round-42-charlie-2d-perspective/joins-10-cells-review-v4.png](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/joins-10-cells-review-v4.png)

### joins-2-cells-final-v6.png

![joins-2-cells-final-v6.png](../assets/d2/d22240e1aaf303f2bf3e371d9da5f9286203dddab5b991e7727a91162a69ef2b.png)

Live source: [versions/epsilon/art/previews/round-42-charlie-2d-perspective/joins-2-cells-final-v6.png](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/joins-2-cells-final-v6.png) · [versions/epsilon/art/previews/round-42-charlie-2d-perspective/joins-2-cells-review-v4.png](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/joins-2-cells-review-v4.png)

### joins-2-cells-first-native-v2.png

![joins-2-cells-first-native-v2.png](../assets/99/99afa75c705636774d0d6b03e647d40920ef2c4e86b7a9eda29fba00033620fd.png)

Live source: [versions/epsilon/art/previews/round-42-charlie-2d-perspective/joins-2-cells-first-native-v2.png](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/joins-2-cells-first-native-v2.png)

### joins-3-cells-final-v6.png

![joins-3-cells-final-v6.png](../assets/1f/1f9eea2e685337e330473fb9b7c95e0aaa62f75c094b516307e98754a205ab38.png)

Live source: [versions/epsilon/art/previews/round-42-charlie-2d-perspective/joins-3-cells-final-v6.png](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/joins-3-cells-final-v6.png) · [versions/epsilon/art/previews/round-42-charlie-2d-perspective/joins-3-cells-review-v4.png](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/joins-3-cells-review-v4.png)

### joins-3-cells-first-native-v2.png

![joins-3-cells-first-native-v2.png](../assets/0f/0f09e54377ca4a268da1e0543e61f2152f93f2d8b6208b1de94167936fe3144d.png)

Live source: [versions/epsilon/art/previews/round-42-charlie-2d-perspective/joins-3-cells-first-native-v2.png](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/joins-3-cells-first-native-v2.png)

### joins-6-cells-final-v6.png

![joins-6-cells-final-v6.png](../assets/5d/5dce97041be59ee2f6a27323e5ebdb1f25f28d6fe46e8236819ef273d44ba2a0.png)

Live source: [versions/epsilon/art/previews/round-42-charlie-2d-perspective/joins-6-cells-final-v6.png](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/joins-6-cells-final-v6.png) · [versions/epsilon/art/previews/round-42-charlie-2d-perspective/joins-6-cells-review-v4.png](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/joins-6-cells-review-v4.png)

### joins-6-cells-first-native-v2.png

![joins-6-cells-first-native-v2.png](../assets/6f/6f46dec7ef290e3cf86faf50b37eb74411580f4eb879d4b2fc70c193ada84420.png)

Live source: [versions/epsilon/art/previews/round-42-charlie-2d-perspective/joins-6-cells-first-native-v2.png](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/joins-6-cells-first-native-v2.png)

### matrix-1-cells-final-v6.png

![matrix-1-cells-final-v6.png](../assets/ca/caad7d5af8f18a14262366fa3649bc3739faf45a2e47aa18ab06ad3a5960fef9.png)

Live source: [versions/epsilon/art/previews/round-42-charlie-2d-perspective/matrix-1-cells-final-v6.png](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/matrix-1-cells-final-v6.png)

### matrix-1-cells-first-native-v2.png

![matrix-1-cells-first-native-v2.png](../assets/63/6313994b90a5d05aa5eb6750e350b07ec5f798a931790ba1e3105d3467be0c68.png)

Live source: [versions/epsilon/art/previews/round-42-charlie-2d-perspective/matrix-1-cells-first-native-v2.png](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/matrix-1-cells-first-native-v2.png)

### matrix-1-cells-review-v4.png

![matrix-1-cells-review-v4.png](../assets/32/32778038b8fb43f61118f626c49169a1c1a6e31ebcd48d81e2ef062332f8b7eb.png)

Live source: [versions/epsilon/art/previews/round-42-charlie-2d-perspective/matrix-1-cells-review-v4.png](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/matrix-1-cells-review-v4.png)

### matrix-10-cells-final-v6.png

![matrix-10-cells-final-v6.png](../assets/e1/e188a1b58e1a0fb65faf89abc5351974c3aba598cfad66028b3d90c01d6ed96f.png)

Live source: [versions/epsilon/art/previews/round-42-charlie-2d-perspective/matrix-10-cells-final-v6.png](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/matrix-10-cells-final-v6.png)

### matrix-10-cells-first-native-v2.png

![matrix-10-cells-first-native-v2.png](../assets/fe/fe69564d7dae5a75b389d5192f454d3a7c33a8a4069f59cf4364be00e167d7b9.png)

Live source: [versions/epsilon/art/previews/round-42-charlie-2d-perspective/matrix-10-cells-first-native-v2.png](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/matrix-10-cells-first-native-v2.png)

### matrix-10-cells-review-v4.png

![matrix-10-cells-review-v4.png](../assets/c6/c6a4107f54f17e302ee9ad9fe00b1a138a2cc3caddf0c9d5fa6a141497833396.png)

Live source: [versions/epsilon/art/previews/round-42-charlie-2d-perspective/matrix-10-cells-review-v4.png](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/matrix-10-cells-review-v4.png)

### matrix-2-cells-final-v6.png

![matrix-2-cells-final-v6.png](../assets/d8/d87d188af7a09df145c3e99181014359af928cd43b95ea3bc25ee18bce86f48e.png)

Live source: [versions/epsilon/art/previews/round-42-charlie-2d-perspective/matrix-2-cells-final-v6.png](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/matrix-2-cells-final-v6.png) · [versions/epsilon/art/previews/round-42-charlie-2d-perspective/matrix-2-cells-review-v4.png](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/matrix-2-cells-review-v4.png)

### matrix-2-cells-first-native-v2.png

![matrix-2-cells-first-native-v2.png](../assets/4d/4d2e9f672c5bdf40bfd7eb059ae4fc164799a459dcf69e8d22f9a13a3d926d14.png)

Live source: [versions/epsilon/art/previews/round-42-charlie-2d-perspective/matrix-2-cells-first-native-v2.png](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/matrix-2-cells-first-native-v2.png)

### matrix-3-cells-final-v6.png

![matrix-3-cells-final-v6.png](../assets/2d/2deebe68dda6abe2693e7f4aee515b3848aaeec5371acaa1f6da72881ec98fb7.png)

Live source: [versions/epsilon/art/previews/round-42-charlie-2d-perspective/matrix-3-cells-final-v6.png](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/matrix-3-cells-final-v6.png) · [versions/epsilon/art/previews/round-42-charlie-2d-perspective/matrix-3-cells-review-v4.png](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/matrix-3-cells-review-v4.png)

### matrix-3-cells-first-native-v2.png

![matrix-3-cells-first-native-v2.png](../assets/34/34f319d4f4e8b4767c59dfed75009eb71e1841132d5533dee226d0db6acd253b.png)

Live source: [versions/epsilon/art/previews/round-42-charlie-2d-perspective/matrix-3-cells-first-native-v2.png](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/matrix-3-cells-first-native-v2.png)

### matrix-6-cells-final-v6.png

![matrix-6-cells-final-v6.png](../assets/9b/9b97f83af477db494db3119f8ff062571bc0befb6f3bce28a55126abb0d17a10.png)

Live source: [versions/epsilon/art/previews/round-42-charlie-2d-perspective/matrix-6-cells-final-v6.png](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/matrix-6-cells-final-v6.png) · [versions/epsilon/art/previews/round-42-charlie-2d-perspective/matrix-6-cells-review-v4.png](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/matrix-6-cells-review-v4.png)

### matrix-6-cells-first-native-v2.png

![matrix-6-cells-first-native-v2.png](../assets/47/47e78b30e6d9e1957fd35f333c2e33b83ba92b95927274b8385669b4327d56ae.png)

Live source: [versions/epsilon/art/previews/round-42-charlie-2d-perspective/matrix-6-cells-first-native-v2.png](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/matrix-6-cells-first-native-v2.png)

### rejected-headless-directions-parse-v2.png

![rejected-headless-directions-parse-v2.png](../assets/de/de4cb0da44dce0f12e94a718b795d76e5b51e3a878c2d86c4c2fab701f711e6e.png)

Live source: [versions/epsilon/art/previews/round-42-charlie-2d-perspective/rejected-headless-directions-parse-v2.png](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/rejected-headless-directions-parse-v2.png)

### turns-final-v6.proof.png

![turns-final-v6.proof.png](../assets/bd/bd3e41cbe198d598d410c384d984cfae43d9bc14117da0c3d0bd1295dba354dc.png)

Live source: [versions/epsilon/art/previews/round-42-charlie-2d-perspective/turns-final-v6.proof.png](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/turns-final-v6.proof.png)

### workshop-final-v6.png

![workshop-final-v6.png](../assets/c6/c6ac786144a66bf94cffdfa8566029d34080ff5fae0ded7d6ea2edc58ec87683.png)

Live source: [versions/epsilon/art/previews/round-42-charlie-2d-perspective/workshop-final-v6.png](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/workshop-final-v6.png) · [versions/epsilon/art/previews/round-42-charlie-2d-perspective/workshop-review-v4.png](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/workshop-review-v4.png)

### workshop-first-native-v2.png

![workshop-first-native-v2.png](../assets/dd/dd5ade5165b0587e972c0ac52a40bedc1906fa22c4747864d7e97e0027b9c757.png)

Live source: [versions/epsilon/art/previews/round-42-charlie-2d-perspective/workshop-first-native-v2.png](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/workshop-first-native-v2.png)

### approved-profile-v1.png

![approved-profile-v1.png](../assets/93/9367a009087550ab4dcf6d3ca98874bfbb9765ef460d1d4535afeeefe1fce897.png)

Live source: [versions/epsilon/art/sources/charlie-2d-perspective-v2/approved-profile-v1.png](../../versions/epsilon/art/sources/charlie-2d-perspective-v2/approved-profile-v1.png)

### attitude-profile-only-v1.png

![attitude-profile-only-v1.png](../assets/3e/3e6cc0f02923d5cfb5b2c56227448d3512bbf6f792434ce3bd278eb2abc47a79.png)

Live source: [versions/epsilon/art/sources/charlie-2d-perspective-v2/attitude-profile-only-v1.png](../../versions/epsilon/art/sources/charlie-2d-perspective-v2/attitude-profile-only-v1.png)

### body-style-reference-v1.png

![body-style-reference-v1.png](../assets/81/812fa1587fffa22e99b7613171b24019989690b18639fe0e25aba905ea56673c.png)

Live source: [versions/epsilon/art/sources/charlie-2d-perspective-v2/body-style-reference-v1.png](../../versions/epsilon/art/sources/charlie-2d-perspective-v2/body-style-reference-v1.png)

### fixed-camera-guide-v1.png

![fixed-camera-guide-v1.png](../assets/34/3403ce3a20a4baaf5d419d7d900424abea53b14515ba4276d69cd43299823019.png)

Live source: [versions/epsilon/art/sources/charlie-2d-perspective-v2/fixed-camera-guide-v1.png](../../versions/epsilon/art/sources/charlie-2d-perspective-v2/fixed-camera-guide-v1.png)

### turnaround-v1.png

![turnaround-v1.png](../assets/4a/4ae62f3383238a27012813c8cfd298c9f02076de5de52a3faba828838561b70a.png)

Live source: [versions/epsilon/art/sources/charlie-2d-perspective-v2/turnaround-v1.png](../../versions/epsilon/art/sources/charlie-2d-perspective-v2/turnaround-v1.png)

### turnaround-v2.png

![turnaround-v2.png](../assets/d3/d3d3fedceffd6b4d1a91117873f1076b75068598ff1637d3901037cc6bb7525d.png)

Live source: [versions/epsilon/art/sources/charlie-2d-perspective-v2/turnaround-v2.png](../../versions/epsilon/art/sources/charlie-2d-perspective-v2/turnaround-v2.png)

### turnaround-v3.png

![turnaround-v3.png](../assets/bf/bf278cadd2e9499df109168cfac7a701fc147ebf99d93b4386b0188957fd6bc3.png)

Live source: [versions/epsilon/art/sources/charlie-2d-perspective-v2/turnaround-v3.png](../../versions/epsilon/art/sources/charlie-2d-perspective-v2/turnaround-v3.png)

### attempt-c-v1.png

![attempt-c-v1.png](../assets/c0/c096dded1e212891657c4f3412620ac28f1935c5a94b6ce09dcd2e1187383867.png)

Live source: [versions/epsilon/art/sources/charlie-head-attitude-v1/attempt-c-v1.png](../../versions/epsilon/art/sources/charlie-head-attitude-v1/attempt-c-v1.png)

## Sources, prompts and reports

- [ART-DIRECTION.md](../assets/c9/c92986b8db27883fc707ec62979b67a7410dc8298f18c3dae4a3251fa47018dc.md.txt) — [versions/epsilon/ART-DIRECTION.md](../../versions/epsilon/ART-DIRECTION.md)
- [COORDINATION.md](../assets/f5/f5474eefa4cbdaf993258a6f03fb24419e4b3dabfcfbcb19649bb71dd8eacb3b.md.txt) — [versions/epsilon/COORDINATION.md](../../versions/epsilon/COORDINATION.md)
- [PLAN.md](../assets/19/198b27ad9825db22b81ddd27af3a39616b7d5b077c7d34b382778e830480eebe.md.txt) — [versions/epsilon/PLAN.md](../../versions/epsilon/PLAN.md)
- [PRODUCTION.md](../assets/e0/e001a7916d9ecb059e4385c2e09347c37ab2233aaa9eea03e3c4353590e458dd.md.txt) — [versions/epsilon/PRODUCTION.md](../../versions/epsilon/PRODUCTION.md)
- [README.md](../assets/29/29544964f92e0b8c04d618f1a4a36e887d919084c96fe902be9b7488924a8761.md.txt) — [versions/epsilon/README.md](../../versions/epsilon/README.md)
- [manifest-v1.json](../assets/2d/2d3686365f5eda6d4bf2452c446b4de75c2a4a22d2745d6216e45b67d342da36.json) — [versions/epsilon/art/exports/charlie-2d-perspective-v2/manifest-v1.json](../../versions/epsilon/art/exports/charlie-2d-perspective-v2/manifest-v1.json)
- [manifest-v2.json](../assets/69/69419c0749d14b66a3d7c30d93302d9d21ce24c7c7971f575172edfcefaf6ca5.json) — [versions/epsilon/art/exports/charlie-2d-perspective-v2/manifest-v2.json](../../versions/epsilon/art/exports/charlie-2d-perspective-v2/manifest-v2.json)
- [manifest-v4.json](../assets/7e/7e709898cd59372e44d86074c35a991e3ec810f470fa8a3d48722031ece839f3.json) — [versions/epsilon/art/exports/charlie-2d-perspective-v2/manifest-v4.json](../../versions/epsilon/art/exports/charlie-2d-perspective-v2/manifest-v4.json)
- [manifest-v5.json](../assets/4d/4df70a083b96cadcd1a02e24c28724da6c09d35e302f36153c19c687975398e2.json) — [versions/epsilon/art/exports/charlie-2d-perspective-v2/manifest-v5.json](../../versions/epsilon/art/exports/charlie-2d-perspective-v2/manifest-v5.json)
- [manifest-v6.json](../assets/fc/fc3f48aa2a6ece7b315b25a439cec2c1d0c0197f202f8527c2d0d7a13e16cf6b.json) — [versions/epsilon/art/exports/charlie-2d-perspective-v2/manifest-v6.json](../../versions/epsilon/art/exports/charlie-2d-perspective-v2/manifest-v6.json) · [versions/epsilon/art/exports/charlie-2d-perspective-v2/manifest.json](../../versions/epsilon/art/exports/charlie-2d-perspective-v2/manifest.json)
- [manifest.json](../assets/67/67bc46c1502515398aa3dc4546178ce486a3d95962d657fa0a65cb73bb96b7c1.json) — [versions/epsilon/art/exports/snake-rig-v7/manifest.json](../../versions/epsilon/art/exports/snake-rig-v7/manifest.json)
- [README.md](../assets/81/81bd879867fd14078d93eaae6f967a1690e5c3438e5f4449a50816fc35c53ef0.md.txt) — [versions/epsilon/art/previews/round-42-charlie-2d-perspective/README.md](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/README.md)
- [archive-final-v6.txt](../assets/2f/2f4582f6159b3d8820ed9c1fcae5cd3b779217a42680bc3353d424f8924b9dbb.txt) — [versions/epsilon/art/previews/round-42-charlie-2d-perspective/archive-final-v6.txt](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/archive-final-v6.txt)
- [asset-checks-v1.json](../assets/a0/a0a4216e9c92f131eec9bf52956a86b92f83cd499d735bc287e876b9eae81ecd.json) — [versions/epsilon/art/previews/round-42-charlie-2d-perspective/asset-checks-v1.json](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/asset-checks-v1.json)
- [asset-checks-v2.json](../assets/2a/2a40b7b7f3e58a69be37097452d01a4adb6efd38ec485304aed05fbd3d25db55.json) — [versions/epsilon/art/previews/round-42-charlie-2d-perspective/asset-checks-v2.json](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/asset-checks-v2.json)
- [asset-checks-v4.json](../assets/ca/cac6f72528a0e30a45e2d47a1d2f2bd584022fef034aca458a85aedb5c019e8d.json) — [versions/epsilon/art/previews/round-42-charlie-2d-perspective/asset-checks-v4.json](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/asset-checks-v4.json)
- [asset-checks-v5.json](../assets/e5/e5ac80b61bcd32ec5cf30cb67f518b59278cf677de2bb73f0234d7d844326549.json) — [versions/epsilon/art/previews/round-42-charlie-2d-perspective/asset-checks-v5.json](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/asset-checks-v5.json)
- [asset-checks-v6.json](../assets/4c/4c2236e19a5e551f73f52c0c697f2e37ae096dd89d9f611bc3064d40045a2d1b.json) — [versions/epsilon/art/previews/round-42-charlie-2d-perspective/asset-checks-v6.json](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/asset-checks-v6.json)
- [body-paint-v3-geometry.txt](../assets/b2/b2fe65a9dfbb43109fae9c9431ed727781ef5e83e3640c3ce5e3509a93e73ac5.txt) — [versions/epsilon/art/previews/round-42-charlie-2d-perspective/body-paint-v3-geometry.txt](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/body-paint-v3-geometry.txt)
- [body-paint-v3-native.txt](../assets/b0/b08c65f5bed281a29e72e98ebb65afba492199e14bc5114e816ecc2a8dc16ff4.txt) — [versions/epsilon/art/previews/round-42-charlie-2d-perspective/body-paint-v3-native.txt](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/body-paint-v3-native.txt)
- [case-overview-final-v6-native-frames.zip](../assets/0f/0f28f79a7bdb7a8f451153b172170325be780edd47c8d35f942cb087d81933a0.zip) — [versions/epsilon/art/previews/round-42-charlie-2d-perspective/case-overview-final-v6-native-frames.zip](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/case-overview-final-v6-native-frames.zip)
- [case-overview-final-v6.json](../assets/ff/ffae193a9b8497bab024ce54bb7a56a5821fb276e0004d4fce7e510555689724.json) — [versions/epsilon/art/previews/round-42-charlie-2d-perspective/case-overview-final-v6.json](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/case-overview-final-v6.json)
- [encode-overview-final-v6.txt](../assets/28/28334a6e8ba64cdfe8118b6dd58b3bd02263f389ff064b06a1ce0bdf819d45e4.txt) — [versions/epsilon/art/previews/round-42-charlie-2d-perspective/encode-overview-final-v6.txt](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/encode-overview-final-v6.txt)
- [encode-turns-final-v6.txt](../assets/64/647e58731498d67950b51ba48bf20111c21c7848062896aafe863106889b65c1.txt) — [versions/epsilon/art/previews/round-42-charlie-2d-perspective/encode-turns-final-v6.txt](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/encode-turns-final-v6.txt)
- [test_arena_motion_path.txt](../assets/ad/ad519be1a8c2e71b96612a4a92994b601f7fad018f827ac5f45cd9458e0847ea.txt) — [versions/epsilon/art/previews/round-42-charlie-2d-perspective/engine-checks-final-v6/test_arena_motion_path.txt](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/engine-checks-final-v6/test_arena_motion_path.txt)
- [test_arena_motion_review.txt](../assets/a3/a3ee63a3bf6c94e531e0210161ba89c967d37af3f70b3d44332dd17131adc68f.txt) — [versions/epsilon/art/previews/round-42-charlie-2d-perspective/engine-checks-final-v6/test_arena_motion_review.txt](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/engine-checks-final-v6/test_arena_motion_review.txt)
- [test_arena_review.txt](../assets/3b/3b555cb7cf8e9cc5824511fc21716cd917766c9e64d11593fc04ea11c5bacbe6.txt) — [versions/epsilon/art/previews/round-42-charlie-2d-perspective/engine-checks-final-v6/test_arena_review.txt](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/engine-checks-final-v6/test_arena_review.txt)
- [test_arena_review_v2.txt](../assets/73/7399d305a839e55a9b76b6d667bed9e9b55d03e6b8a43852173530ba89c6186c.txt) — [versions/epsilon/art/previews/round-42-charlie-2d-perspective/engine-checks-final-v6/test_arena_review_v2.txt](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/engine-checks-final-v6/test_arena_review_v2.txt)
- [test_arena_review_v3.txt](../assets/60/6048d3d506e39c595f479dbfdc434dbef6b3b1891d39adb35f07a1c7d4d93878.txt) — [versions/epsilon/art/previews/round-42-charlie-2d-perspective/engine-checks-final-v6/test_arena_review_v3.txt](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/engine-checks-final-v6/test_arena_review_v3.txt)
- [test_arena_review_v4.txt](../assets/b5/b5b1f28628c8300f58cb87392837f4b10d1f8868bb4621e420c8e9bd5709327d.txt) — [versions/epsilon/art/previews/round-42-charlie-2d-perspective/engine-checks-final-v6/test_arena_review_v4.txt](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/engine-checks-final-v6/test_arena_review_v4.txt)
- [test_coordinated_head.txt](../assets/9e/9eba58fc8e222604bca1796d35198e284756594c99a2b2f718c35785631ce305.txt) — [versions/epsilon/art/previews/round-42-charlie-2d-perspective/engine-checks-final-v6/test_coordinated_head.txt](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/engine-checks-final-v6/test_coordinated_head.txt)
- [test_coordination.txt](../assets/cd/cd0eda60f03b4879bb58a20314bc1be9e0c258ac6b85099e80f3a89c58d0ecea.txt) — [versions/epsilon/art/previews/round-42-charlie-2d-perspective/engine-checks-final-v6/test_coordination.txt](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/engine-checks-final-v6/test_coordination.txt)
- [test_directional_review.txt](../assets/97/97c23dcf1014496b05d9e604fb2eee75b78d39647ddf6cde5c7048c472eb9c4c.txt) — [versions/epsilon/art/previews/round-42-charlie-2d-perspective/engine-checks-final-v6/test_directional_review.txt](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/engine-checks-final-v6/test_directional_review.txt)
- [test_food_library.txt](../assets/68/68ba701e85de10cd35bd1cb88e0748368cad8d4e67123bda49c2d7748959d3ef.txt) — [versions/epsilon/art/previews/round-42-charlie-2d-perspective/engine-checks-final-v6/test_food_library.txt](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/engine-checks-final-v6/test_food_library.txt)
- [test_neck_shoulder.txt](../assets/78/783a86f74fc780b8d0f0ed792f71604759bcea1da7f5ecd046985f3eeb8f62ad.txt) — [versions/epsilon/art/previews/round-42-charlie-2d-perspective/engine-checks-final-v6/test_neck_shoulder.txt](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/engine-checks-final-v6/test_neck_shoulder.txt)
- [test_reference_scene.txt](../assets/57/57681526b629394f659894ac23a94456f45fbdcd709f133f5bd5c1e3bd4e660a.txt) — [versions/epsilon/art/previews/round-42-charlie-2d-perspective/engine-checks-final-v6/test_reference_scene.txt](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/engine-checks-final-v6/test_reference_scene.txt)
- [test_snake_approved_head.txt](../assets/c7/c713422370917dffb9dcc11986847abe6720d9d5b421efbceacc830462e86d95.txt) — [versions/epsilon/art/previews/round-42-charlie-2d-perspective/engine-checks-final-v6/test_snake_approved_head.txt](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/engine-checks-final-v6/test_snake_approved_head.txt)
- [test_snake_motion_path.txt](../assets/a1/a1030547bada8f518f47edd3a598f5696a0b4035fc46210aad2b1cbd3ceb934b.txt) — [versions/epsilon/art/previews/round-42-charlie-2d-perspective/engine-checks-final-v6/test_snake_motion_path.txt](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/engine-checks-final-v6/test_snake_motion_path.txt)
- [test_snake_rig.txt](../assets/d9/d907cb2a9527d682b55b0fdee8f747d327206b643b962e90368a55692b421d1f.txt) — [versions/epsilon/art/previews/round-42-charlie-2d-perspective/engine-checks-final-v6/test_snake_rig.txt](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/engine-checks-final-v6/test_snake_rig.txt)
- [test_snake_skin_cloth.txt](../assets/a1/a1a767a4d4a867e5f4a33c65c583f3114ae1d909e2bc365674a61ee3aca74472.txt) — [versions/epsilon/art/previews/round-42-charlie-2d-perspective/engine-checks-final-v6/test_snake_skin_cloth.txt](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/engine-checks-final-v6/test_snake_skin_cloth.txt)
- [test_sprite_lab.txt](../assets/de/de6ee5aa8b623c7e278bed462816d28bb880ab1edccf6bb33dfba475001fce2c.txt) — [versions/epsilon/art/previews/round-42-charlie-2d-perspective/engine-checks-final-v6/test_sprite_lab.txt](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/engine-checks-final-v6/test_sprite_lab.txt)
- [test_web_review.txt](../assets/c1/c1e96b1f04fba71441564c4c2277f3a3e978de64e29cd5af46dde2463b6c1573.txt) — [versions/epsilon/art/previews/round-42-charlie-2d-perspective/engine-checks-final-v6/test_web_review.txt](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/engine-checks-final-v6/test_web_review.txt)
- [frame-archives-final-v6.json](../assets/ae/ae1632640ed3af72f7e89cc980bafc9edce256070edea706531a5f0bca74d324.json) — [versions/epsilon/art/previews/round-42-charlie-2d-perspective/frame-archives-final-v6.json](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/frame-archives-final-v6.json)
- [independent-body-readback.gd](../assets/b3/b351ba4311991440d7d0b29020f7103fe4ad3c36d448fad0ecac4bfad02f9b11.gd) — [versions/epsilon/art/previews/round-42-charlie-2d-perspective/independent-body-readback.gd](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/independent-body-readback.gd)
- [independent-checks-v1-detailed.json](../assets/ea/ea64879422fa8c05edc401c01d4a044ba714fb27f75f1fdb5c4150d93586324b.json) — [versions/epsilon/art/previews/round-42-charlie-2d-perspective/independent-checks-v1-detailed.json](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/independent-checks-v1-detailed.json)
- [independent-checks-v1.json](../assets/c4/c47ed59e2fe5d77b2d250954cec85c2357da6abdccbad7665a865c9db3ceb244.json) — [versions/epsilon/art/previews/round-42-charlie-2d-perspective/independent-checks-v1.json](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/independent-checks-v1.json)
- [independent-checks-v2-ui-fixed.json](../assets/04/04604d86a9bdbff50f65d9a13e9b9fcddc11315568bb6148f83d9fdab3374610.json) — [versions/epsilon/art/previews/round-42-charlie-2d-perspective/independent-checks-v2-ui-fixed.json](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/independent-checks-v2-ui-fixed.json)
- [independent-checks-v2.json](../assets/5f/5fe9a2c84b64ba08ca769919709f78a9a9009e7497134f0efcfaf5c924f3c78e.json) — [versions/epsilon/art/previews/round-42-charlie-2d-perspective/independent-checks-v2.json](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/independent-checks-v2.json)
- [independent-checks-v4.json](../assets/da/da1e5bcc85abdca3785a00979b828812f3885dc009552db6d7f2fefabe35a4b5.json) — [versions/epsilon/art/previews/round-42-charlie-2d-perspective/independent-checks-v4.json](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/independent-checks-v4.json)
- [independent-checks-v6.json](../assets/9c/9cf65b77bb9c1a82d6dcbec7b962816407912a060acd860564ec483650dbb426.json) — [versions/epsilon/art/previews/round-42-charlie-2d-perspective/independent-checks-v6.json](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/independent-checks-v6.json)
- [independent-coverage-coordinates-v4.json](../assets/9c/9c7a989e8c01fc02fd42a1c6dbc50f4013deb9163534d10c8e8de0528bb281f0.json) — [versions/epsilon/art/previews/round-42-charlie-2d-perspective/independent-coverage-coordinates-v4.json](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/independent-coverage-coordinates-v4.json)
- [independent-coverage-coordinates-v4.txt](../assets/6a/6ab58903fb1383c6aa7a4c88ed3c4d79c3035eebff06ea7f5c281300126d8a8b.txt) — [versions/epsilon/art/previews/round-42-charlie-2d-perspective/independent-coverage-coordinates-v4.txt](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/independent-coverage-coordinates-v4.txt)
- [independent-native-body-v2-final.txt](../assets/48/482e2de8f50a10d3b78c5db707fbf57e57a342621ea9b11db5372b55de066c56.txt) — [versions/epsilon/art/previews/round-42-charlie-2d-perspective/independent-native-body-v2-final.txt](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/independent-native-body-v2-final.txt)
- [independent-native-body-v2.json](../assets/7f/7f7ab3cbc940d07bd32021cde75c326ed55d163efb445db5360f58d230c8d0fe.json) — [versions/epsilon/art/previews/round-42-charlie-2d-perspective/independent-native-body-v2.json](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/independent-native-body-v2.json)
- [independent-native-body-v2.txt](../assets/3d/3d6ab74c3cb9a6eb14ea8bb9bcbc12aa754bed831b8d9487897b13171757c53c.txt) — [versions/epsilon/art/previews/round-42-charlie-2d-perspective/independent-native-body-v2.txt](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/independent-native-body-v2.txt)
- [independent-native-body-v3.json](../assets/10/1062a323ad4d80075376d23c7c4df6d5c5fc1a8d2a5395169fa8023fc6404f79.json) — [versions/epsilon/art/previews/round-42-charlie-2d-perspective/independent-native-body-v3.json](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/independent-native-body-v3.json) · [versions/epsilon/art/previews/round-42-charlie-2d-perspective/independent-native-body-v4.json](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/independent-native-body-v4.json) · [versions/epsilon/art/previews/round-42-charlie-2d-perspective/independent-native-body-v6.json](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/independent-native-body-v6.json)
- [independent-native-body-v3.txt](../assets/4a/4a40812d0745d234372d9662e9831fec2304902aee3b7546f3a86b4c60e8e689.txt) — [versions/epsilon/art/previews/round-42-charlie-2d-perspective/independent-native-body-v3.txt](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/independent-native-body-v3.txt)
- [independent-native-body-v4.txt](../assets/4e/4e6e5332d888c8b9fab01182aaf35c789a5b14922c00ef540e3bf1320e73f6a8.txt) — [versions/epsilon/art/previews/round-42-charlie-2d-perspective/independent-native-body-v4.txt](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/independent-native-body-v4.txt)
- [independent-native-body-v6.txt](../assets/65/65a986729470d37ce89b304718cca6e6dbd9d769412fb1ebcfcbde8043a31b68.txt) — [versions/epsilon/art/previews/round-42-charlie-2d-perspective/independent-native-body-v6.txt](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/independent-native-body-v6.txt)
- [independent-parse-v1.txt](../assets/5b/5b8cb7ef61a7f428d56e99858a73670b6e05dc9159a7f80941cae25d695ef033.txt) — [versions/epsilon/art/previews/round-42-charlie-2d-perspective/independent-parse-v1.txt](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/independent-parse-v1.txt)
- [independent-parse-v2.txt](../assets/79/7925a036b224610975b9ed0e57d36c94889a6d065e81237f02ffd6ad64ac4612.txt) — [versions/epsilon/art/previews/round-42-charlie-2d-perspective/independent-parse-v2.txt](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/independent-parse-v2.txt)
- [independent-port-coordinates.gd](../assets/7a/7a6615b1aa0f2411bf4e32f3ddc26338f2216e37b0a1a1ac7bdf78e5643eadc7.gd) — [versions/epsilon/art/previews/round-42-charlie-2d-perspective/independent-port-coordinates.gd](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/independent-port-coordinates.gd)
- [independent-run-v1-detailed.txt](../assets/82/8207d30973aadd6dc344b96b23c20cdaa33820852ea2f8f865e36e56bcf6df69.txt) — [versions/epsilon/art/previews/round-42-charlie-2d-perspective/independent-run-v1-detailed.txt](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/independent-run-v1-detailed.txt)
- [independent-run-v1.txt](../assets/3f/3f51ed4a396e56e229beb1a5be54a6fd21fc70fe32c345aa31fd566f4c82569a.txt) — [versions/epsilon/art/previews/round-42-charlie-2d-perspective/independent-run-v1.txt](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/independent-run-v1.txt)
- [independent-run-v2-ui-fixed.txt](../assets/45/450858ca3b94c10ec8dd5b7f1bf18ea6e37e06af37d338d9d10a6221e4c37cb3.txt) — [versions/epsilon/art/previews/round-42-charlie-2d-perspective/independent-run-v2-ui-fixed.txt](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/independent-run-v2-ui-fixed.txt)
- [independent-run-v2-ui.txt](../assets/29/295789a06f823c1c6d5b00ba0136cb0f9b8c208a3f09b1f2e27af283d42dd57e.txt) — [versions/epsilon/art/previews/round-42-charlie-2d-perspective/independent-run-v2-ui.txt](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/independent-run-v2-ui.txt)
- [independent-run-v2.txt](../assets/e1/e186c10bb8c70407f210ab2b57690f74c0c8b7b3a91e7df3017a2728fff74ba4.txt) — [versions/epsilon/art/previews/round-42-charlie-2d-perspective/independent-run-v2.txt](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/independent-run-v2.txt)
- [independent-run-v4.txt](../assets/99/995c585dee9d1ecf723d72201ef0eb9a0cf522f15f0addae357eae9bfa8186b9.txt) — [versions/epsilon/art/previews/round-42-charlie-2d-perspective/independent-run-v4.txt](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/independent-run-v4.txt)
- [independent-run-v6.txt](../assets/92/92841acfbcb6fc9ab64bcf42625772cf27890f5cff84bdabc941b6f2c4fa4389.txt) — [versions/epsilon/art/previews/round-42-charlie-2d-perspective/independent-run-v6.txt](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/independent-run-v6.txt)
- [independent-source-sha256-v4-after.json](../assets/12/1233c0bdcf1d5979926de5403940a45123092b12b9f5fbcc3d28153656255388.json) — [versions/epsilon/art/previews/round-42-charlie-2d-perspective/independent-source-sha256-v4-after.json](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/independent-source-sha256-v4-after.json)
- [independent-source-sha256-v4-before.json](../assets/39/39c6852f722cb9b2ab221987e9151cdea3dee832de114627f1331d6851e55b2a.json) — [versions/epsilon/art/previews/round-42-charlie-2d-perspective/independent-source-sha256-v4-before.json](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/independent-source-sha256-v4-before.json)
- [independent-source-sha256-v6-after.json](../assets/ac/ac44d4c16d40a001dc917a31da8464dc1e5cac35b5c3e65bf2c4057ac4f12cc0.json) — [versions/epsilon/art/previews/round-42-charlie-2d-perspective/independent-source-sha256-v6-after.json](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/independent-source-sha256-v6-after.json)
- [independent-source-sha256-v6-before.json](../assets/e8/e87da1f9b0a5d1e8ff7af3af71b9354ea3b5c5144cdbb75e6d7d3d047b140690.json) — [versions/epsilon/art/previews/round-42-charlie-2d-perspective/independent-source-sha256-v6-before.json](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/independent-source-sha256-v6-before.json)
- [independent-visual-review-v2.json](../assets/ef/efe67e89da735f6280523c18539a92e08b154b3f57bde781dfa76a98a5480bbc.json) — [versions/epsilon/art/previews/round-42-charlie-2d-perspective/independent-visual-review-v2.json](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/independent-visual-review-v2.json)
- [independent-visual-review-v6.json](../assets/e7/e7f31825a078ab05768ee92346c8b89ab948cccbb53b5ae0b5554ee31f634d6f.json) — [versions/epsilon/art/previews/round-42-charlie-2d-perspective/independent-visual-review-v6.json](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/independent-visual-review-v6.json)
- [interactive-final-v6.txt](../assets/39/39a0740813dcdb6e9aaf642711ae6531d3c8cda9005fc588974b2c38b8ee78d0.txt) — [versions/epsilon/art/previews/round-42-charlie-2d-perspective/interactive-final-v6.txt](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/interactive-final-v6.txt)
- [native-checks-final-v6.json](../assets/6c/6c91c9fc540e5c996f9580a1ca6bccb2bbcea574d01d6e4a1cd9f222a357c3dc.json) — [versions/epsilon/art/previews/round-42-charlie-2d-perspective/native-checks-final-v6.json](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/native-checks-final-v6.json)
- [native-checks-first-native-v2.json](../assets/91/9118f14fa9139a2baf81411e66fe92eb65aa20d3f98568ed82b28dda45e2c97e.json) — [versions/epsilon/art/previews/round-42-charlie-2d-perspective/native-checks-first-native-v2.json](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/native-checks-first-native-v2.json)
- [native-checks-review-v4.json](../assets/59/59035bb943d4ab5eec8289cc45421d3c049624f9cd25146c2b5b70474935e29f.json) — [versions/epsilon/art/previews/round-42-charlie-2d-perspective/native-checks-review-v4.json](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/native-checks-review-v4.json)
- [native-final-v6.txt](../assets/70/70dd70916688383a67aebf7c152739dc8be3b7d9d473d17d87da4ec40dddd063.txt) — [versions/epsilon/art/previews/round-42-charlie-2d-perspective/native-final-v6.txt](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/native-final-v6.txt)
- [pack-v1.txt](../assets/c1/c1a6154e339403a68893825f60f04d7ec90f1c56b5ff102a13b11f0e1b912e91.txt) — [versions/epsilon/art/previews/round-42-charlie-2d-perspective/pack-v1.txt](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/pack-v1.txt)
- [pack-v2.txt](../assets/75/7505b07a75c92f9bba12252efcb2efef8201719f629b6ec3baa549432d035536.txt) — [versions/epsilon/art/previews/round-42-charlie-2d-perspective/pack-v2.txt](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/pack-v2.txt)
- [pack-v3.txt](../assets/2a/2a2085943d7220a3ed25ea4e4f66fdcffa6ecd176c35117718fac417a4237a55.txt) — [versions/epsilon/art/previews/round-42-charlie-2d-perspective/pack-v3.txt](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/pack-v3.txt)
- [pack-v4.txt](../assets/08/08d8b7993055519e3989a758daea4503547423f62d311b67a36f444b407b7b27.txt) — [versions/epsilon/art/previews/round-42-charlie-2d-perspective/pack-v4.txt](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/pack-v4.txt) · [versions/epsilon/art/previews/round-42-charlie-2d-perspective/pack-v5.txt](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/pack-v5.txt) · [versions/epsilon/art/previews/round-42-charlie-2d-perspective/pack-v6.txt](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/pack-v6.txt)
- [preserved-sources-final-v6.json](../assets/63/63b652e4cd6a4c4ba209a55e81a0b60b03f2c90f72cb91db932acfe739260622.json) — [versions/epsilon/art/previews/round-42-charlie-2d-perspective/preserved-sources-final-v6.json](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/preserved-sources-final-v6.json)
- [sinaps-perspective-body-review.gd](../assets/3c/3cd5969a3dc825d119db134bb56e438eacd4c57a94aac4f9444fc0a6f31a9c37.gd) — [versions/epsilon/art/previews/round-42-charlie-2d-perspective/retained-investigation/sinaps-perspective-body-review.gd](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/retained-investigation/sinaps-perspective-body-review.gd)
- [sinaps-perspective-first-native-v2.txt](../assets/0a/0a1e6291115dcd9e8e7ab5d836d639ac9fa7d4d0bf69b23052e4ade11d48328c.txt) — [versions/epsilon/art/previews/round-42-charlie-2d-perspective/retained-investigation/sinaps-perspective-first-native-v2.txt](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/retained-investigation/sinaps-perspective-first-native-v2.txt)
- [sinaps-perspective-review-v4.txt](../assets/37/3793764c9af83b9321df226f7a39cffc80550b68aa8b37610beb0d4abc751ca8.txt) — [versions/epsilon/art/previews/round-42-charlie-2d-perspective/retained-investigation/sinaps-perspective-review-v4.txt](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/retained-investigation/sinaps-perspective-review-v4.txt)
- [sinaps-perspective-rig-check.gd](../assets/57/57aaff14f2766e3a71266fac70b3e43bb94fbb141f062df673fbaf69fd120502.gd) — [versions/epsilon/art/previews/round-42-charlie-2d-perspective/retained-investigation/sinaps-perspective-rig-check.gd](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/retained-investigation/sinaps-perspective-rig-check.gd)
- [sinaps-perspective-rig-check.txt](../assets/5e/5e5397322bd0599da7437eed1eb6bc9ac5fd4ad7faf8efe07221e4dd1b619d09.txt) — [versions/epsilon/art/previews/round-42-charlie-2d-perspective/retained-investigation/sinaps-perspective-rig-check.txt](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/retained-investigation/sinaps-perspective-rig-check.txt)
- [sinaps-perspective-workshop-parse.txt](../assets/43/4325137683bcd03c4bcf95f7829ed477e43ae8249be04ff226ffea63ed544421.txt) — [versions/epsilon/art/previews/round-42-charlie-2d-perspective/retained-investigation/sinaps-perspective-workshop-parse.txt](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/retained-investigation/sinaps-perspective-workshop-parse.txt)
- [shader-trial-v1.gdshader](../assets/c8/c8ba9c7a911949e7d9049635c1ff5943068e75c441292a6c443eb174bdb1b480.gdshader) — [versions/epsilon/art/previews/round-42-charlie-2d-perspective/shader-trial-v1.gdshader](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/shader-trial-v1.gdshader)
- [shader-trial-v3-repeat.gdshader](../assets/42/422506eb521037bd8cc047e913c9915a7386cb85fb892469c036d05112a5bf03.gdshader) — [versions/epsilon/art/previews/round-42-charlie-2d-perspective/shader-trial-v3-repeat.gdshader](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/shader-trial-v3-repeat.gdshader)
- [suites-final-v6.txt](../assets/b2/b255583fb5b647ab8835c56cf9a501962b1f370db514ef2404acbf37a2b954a5.txt) — [versions/epsilon/art/previews/round-42-charlie-2d-perspective/suites-final-v6.txt](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/suites-final-v6.txt)
- [turns-final-v6-native-frames.zip](../assets/27/27ea267595a58eaed8402734294cd4b869b1844044c33a73b7886338af67f05a.zip) — [versions/epsilon/art/previews/round-42-charlie-2d-perspective/turns-final-v6-native-frames.zip](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/turns-final-v6-native-frames.zip)
- [turns-final-v6.json](../assets/7c/7c9470474678c8aad827bd0f0e0150a5aa74e76c24f16a12fdd3d29f62c09dcf.json) — [versions/epsilon/art/previews/round-42-charlie-2d-perspective/turns-final-v6.json](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/turns-final-v6.json)
- [fixed-camera-guide-v1.json](../assets/e0/e0e275575351008fc7fa765fd2c7be07cc8b88253cb27d4cc4cb9b8a462c0d53.json) — [versions/epsilon/art/sources/charlie-2d-perspective-v2/fixed-camera-guide-v1.json](../../versions/epsilon/art/sources/charlie-2d-perspective-v2/fixed-camera-guide-v1.json)
- [turnaround-v1.prompt.txt](../assets/a1/a130919d40d108dd2b8f0419b5ce7b7af5a4b7e68180cdce3423ce5b55e21335.txt) — [versions/epsilon/art/sources/charlie-2d-perspective-v2/turnaround-v1.prompt.txt](../../versions/epsilon/art/sources/charlie-2d-perspective-v2/turnaround-v1.prompt.txt)
- [turnaround-v2.prompt.txt](../assets/07/077b53e3baabc29bfb21fb57a5f275ebcbda3d1e25c8211a3ad061c49c880036.txt) — [versions/epsilon/art/sources/charlie-2d-perspective-v2/turnaround-v2.prompt.txt](../../versions/epsilon/art/sources/charlie-2d-perspective-v2/turnaround-v2.prompt.txt)
- [turnaround-v3.prompt.txt](../assets/28/288726ce46946bd12610db967206e76fd9194c0efcf199579f9568407b65af7b.txt) — [versions/epsilon/art/sources/charlie-2d-perspective-v2/turnaround-v3.prompt.txt](../../versions/epsilon/art/sources/charlie-2d-perspective-v2/turnaround-v3.prompt.txt)
- [perspective_rig_2d.gd](../assets/95/95de27d609c945bae57584e36f32af81082fa88b49d79a01bcf03bccacec0c97.gd) — [versions/epsilon/presentation/charlie2d/perspective_rig_2d.gd](../../versions/epsilon/presentation/charlie2d/perspective_rig_2d.gd)
- [perspective_routes.gd](../assets/da/da92ddc2ac652027b29c60a57bfa7627f80f19f71c2acc92805594ec0c678395.gd) — [versions/epsilon/presentation/charlie2d/perspective_routes.gd](../../versions/epsilon/presentation/charlie2d/perspective_routes.gd)
- [perspective_skin.gdshader](../assets/e5/e599ae82afe940918c6eedfdcc02af793949273a651bafb9e0307ada3da9864b.gdshader) — [versions/epsilon/presentation/charlie2d/perspective_skin.gdshader](../../versions/epsilon/presentation/charlie2d/perspective_skin.gdshader)
- [perspective_workshop.gd](../assets/d7/d7cd5fb6e21da9f86a6c1c14db812668bc635aaa7e8f0dd84c9529b7c7218d6a.gd) — [versions/epsilon/presentation/charlie2d/perspective_workshop.gd](../../versions/epsilon/presentation/charlie2d/perspective_workshop.gd)
- [perspective_workshop.tscn](../assets/c4/c4fb665c7e7712d42b029944be3782b78feb892bf2a3aba02648847b2b517b2b.tscn) — [versions/epsilon/presentation/charlie2d/perspective_workshop.tscn](../../versions/epsilon/presentation/charlie2d/perspective_workshop.tscn)
- [snake_motion_path.gd](../assets/b5/b50e550bba238164a5fcaa30152b875e39bdbea0151986ffb6deb7008d93f096.gd) — [versions/epsilon/presentation/motion/snake_motion_path.gd](../../versions/epsilon/presentation/motion/snake_motion_path.gd)
- [capture_charlie2d_perspective.gd](../assets/0d/0d223b66dc3fa9ca70627cf04ddde161bdacb371b159179920f63c4dc38621d4.gd) — [versions/epsilon/tests/capture_charlie2d_perspective.gd](../../versions/epsilon/tests/capture_charlie2d_perspective.gd)
- [test_charlie2d_perspective.gd](../assets/38/383017b2f45808c4cf84a29d79a9619f8e0b757a46bb59131db2e51dc25b54b2.gd) — [versions/epsilon/tests/test_charlie2d_perspective.gd](../../versions/epsilon/tests/test_charlie2d_perspective.gd)
- [charlie_2d_perspective_archive.py](../assets/c2/c268664e7dde1952faeef085e3e34ca87aa6a79e72f746776089f11926bccf49.py) — [versions/epsilon/tools/charlie_2d_perspective_archive.py](../../versions/epsilon/tools/charlie_2d_perspective_archive.py)
- [charlie_2d_perspective_body_reference.swift](../assets/ec/ec11cab7efc225d1af8e6dee8d51e212c76c443f619e6d40e8755656532cf415.swift) — [versions/epsilon/tools/charlie_2d_perspective_body_reference.swift](../../versions/epsilon/tools/charlie_2d_perspective_body_reference.swift)
- [charlie_2d_perspective_pack.swift](../assets/9a/9a3c454923cb7b685920bece5f5b26ebf4e3dc77d7206ba75c1ee1846115b1db.swift) — [versions/epsilon/tools/charlie_2d_perspective_pack.swift](../../versions/epsilon/tools/charlie_2d_perspective_pack.swift)
- [charlie_2d_perspective_reference.swift](../assets/52/52d92fafa62de75e0d145e1c217247e232a8614c8bc1370a0a3ea956e29c37d1.swift) — [versions/epsilon/tools/charlie_2d_perspective_reference.swift](../../versions/epsilon/tools/charlie_2d_perspective_reference.swift)
- [Launch-charlie-2d-master-v1.command](../assets/6e/6eb7452b80a93a448430c416229eccd3ebf1e2731997384510ad6513a280f1a9.command) — [versions/epsilon/tools/launchers/Launch-charlie-2d-master-v1.command](../../versions/epsilon/tools/launchers/Launch-charlie-2d-master-v1.command)
- [Launch-charlie-2d.command](../assets/bc/bc0f77cd631af0d4900aa58dca789f60229fbee9c6b5619767bc531e929b578d.command) — [versions/epsilon/tools/launchers/Launch-charlie-2d.command](../../versions/epsilon/tools/launchers/Launch-charlie-2d.command)

## Related documentation

- [Prototype controls, all cases, source provenance and limitations](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/README.md)
- [Normal-speed double turns and slow perspective sweep](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/turns-final-v6.mp4)
- [All-case overview](../../versions/epsilon/art/previews/round-42-charlie-2d-perspective/case-overview-final-v6.mp4)
- [Open updated prototype](../../versions/epsilon/tools/launchers/Launch-charlie-2d.command)

## Archive record

260 source files, 243 distinct file contents. [Entry metadata](../entries/r24-07-charlie-2d-perspective-v2.json) · [Snapshot hashes and provenance](../index.json)
