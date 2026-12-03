# Charlie southwest head-order fix and restrained organic surface motion

[Main changelog](../../CHANGELOG.md) · [History guide](../README.md) · [Previous change](r24-12-charlie-raised-head-tail-v1.md) · [Next change](r24-14-charlie-higher-posture-v1.md)

Remove a misoriented inserted southwest head pose and add a separately toggleable, subpixel crown/body/tail motion pass while preserving the ground path and original artwork.

Status: review pending. Change date: 2026-11-29.

Files first archived on 2026-11-29. This page displays immutable snapshots; source links open working files.

## What changed

Alexandre supplied a screenshot of a southwest-facing head glitch: the drawing turns too far, returns toward a less-turned direction, then turns farther again. He also proposed a very subtle top-of-head texture stretch and body/tail wobble. The screenshot is retained byte-for-byte in the new evidence directory. Independent agents diagnosed the authored pose order, implemented bounded organic motion and reviewed native output/geometry; the coordinator integrated runtime, shader, controls, documentation and recorded delivery. No bandana is present.

The cause is the extra v7 view-255 at nominal 127.5°. Its painting points less left/more frontward than the preceding 120° image, then 135° turns farther again. Native labeled before/after strips expose the exact sequence. Alpha-silhouette principal-axis estimates support the local reversal: 133.88° → 129.82° → 146.40°, a 4.06° backward step; this is a silhouette proxy, not an anatomical facing certificate. The new presentation selector skips only that one drawing. All 32 PNGs and original manifest remain unchanged, 31 drawings remain selectable and cardinal views stay exact. No face rotation, crossfade, steering lag or ground-clock change is used to hide the error. A comparison-only legacy selector reproduces it.

The default-on Subtle motion control adds one broad 168 px travelled-distance wave with a smooth 24 px start envelope. Body/tail displacement stays below half a native pixel, with measured maximum 0.420014 px; width modulation is bounded at 0.4%. The tail tip and final 24 px under the skull remain fixed. Smoothed ground curvature over ±12 px attenuates bends. Mesh normals use finite differences of the entire height-plus-organic display curve, including curvature-dependent gain, while ground samples and belly yaw remain authoritative. Head position, cell-exit direction timing, ground occupancy, six-pixel lift cap, adaptive tail length and original UV phase remain unchanged.

The crown shader adds only an eligible-green source-sampling shift, bounded at 0.35 source px / 0.2625 native px and driven by smoothed turn curvature plus the travelled-distance phase. Original alpha, amber eyes, cream jaw and dark facial ink stay anchored; shifted samples must also be eligible green, preventing protected colors from being pulled into the crown. Nearest filtering and original color detail remain, with no coarse pigment blocks or palette snapping. It is surface elasticity, not head/eye steering or a rigid neck. Disabling Subtle motion disables both crown and body effects. Pause, seek and restart remain deterministic because no independent free-running clock is introduced.

Direction checks pass 14,439 assertions across 7,201 headings, with 31 selectable views and unchanged cardinal/source hashes. Organic math checks pass 206,751 assertions for bounds, endpoints, derivative and deterministic samples; the initial restricted run retains its macOS CA warning and the clean outside-sandbox V2 is the final component evidence. Independent integration passes 980,023 assertions across 2,272 poses and 959,944 actual triangles, with zero reversed/degenerate triangles, exact 0 px ground/attachment/tail-end errors and measured maximum body shift 0.420014 px. All eight ordered turn types, the 12-route/five-length configured matrix and a 720-heading sweep are covered.

Native capture verifies the southwest sequence, 180°/360° wraps in both senses, zero head alpha differences, 1,050 exact protected opaque eye/jaw/ink samples, exact paused pixels and stable runtime/source hashes. The full 1360×920 workshop fits the new toggle. The eight-second 768×384 / 24 fps H264 movie compares previous/no-organic left with corrected/subtle right, native views above and 4× detail below. Two opposite corner passages are slowed to about 0.161 simulation seconds per video second. Dimensions/duration/decoded proof pass; all 192 authoritative PNG frames are archived with ZIP CRC and every source SHA256 verified. 70 protected source/art/path/body-shader/tail states match the task baseline. All 18 required Epsilon suites pass. Native macOS Godot 4.6.3 Compatibility / M1 Pro startup and process 74860 are verified.

The targeted native strips support removal of the reported facing reversal; passing angle metadata alone would not establish the painted-facing correction. This remains a presentation revision pending moving artistic approval. Other source views retain their original volume/scale variation and discrete transitions. Tiny nearest-filtered subpixel texture shifts can produce occasional single-pixel shimmer. Full skin advection, exact all-view likeness, live steering/collision/feeding, arena lighting and Web/phone behavior remain open. No new bitmap generation, commit, push, deployment or external message was performed.

## Verification

PASS: 14,439 direction assertions / 7,201 headings; 206,751 organic math assertions; independent 980,023 checks / 2,272 poses / 959,944 triangles, zero folds and exact ground/attachment/tail endpoints, maximum body shift 0.420014 px; native zero head-alpha differences and 1,050 exact protected feature samples, exact pause and stable hashes; all 18 existing Epsilon suites; 70 protected earlier source states unchanged; 8-second H264 duration/dimensions/decoded proof and all 192 native-frame CRC/SHA256 checks. Native macOS Godot 4.6.3 Compatibility/M1Pro startup and process 74860 verified. History build and scoped factory pass: 127 pages, 4,310 immutable files and all 67 changed maintained states covered, preserving original baseline and immutable bindings. Native source/corrected strips support removing the demonstrated southwest facing reversal. Other discrete pose changes, possible nearest-pixel shimmer, moving artistic approval, gameplay/collision/feeding and Web/phone acceptance remain open.

```sh
python3 tools/factory.py start charlie-organic-turn-v1 --scope 'epsilon/presentation/charlie2d/head_led*' --scope 'epsilon/tests/*organic_turn*' --scope 'epsilon/tools/charlie_organic_turn*' --scope 'epsilon/art/previews/round-46-charlie-organic-turn/**' --scope 'epsilon/README.md' --scope 'epsilon/PLAN.md' --scope 'epsilon/ART-DIRECTION.md' --scope 'epsilon/COORDINATION.md' --scope 'epsilon/PRODUCTION.md' --scope 'history/entries/r24-13-charlie-organic-turn-v1.json'
epsilon/tools/godot.sh --headless --path epsilon --script res://tools/charlie_organic_turn_direction_check.gd
epsilon/tools/godot.sh --path epsilon --script res://tools/charlie_organic_turn_direction_capture.gd -- --revision=v2
epsilon/tools/godot.sh --headless --path epsilon --script res://art/previews/round-46-charlie-organic-turn/organic-math-check-v2.gd
epsilon/tools/godot.sh --headless --path epsilon --script res://tests/test_organic_turn.gd -- --revision=v1
epsilon/tools/godot.sh --path epsilon --script res://tests/capture_organic_turn.gd -- --revision=v1
SINAPS_CHECK_REPORT_DIR=epsilon/art/previews/round-46-charlie-organic-turn/engine-checks-v1 epsilon/tools/check_godot.sh > epsilon/art/previews/round-46-charlie-organic-turn/suites-v1.txt 2>&1
swift -module-cache-path /tmp/sinaps-2d-swift-cache epsilon/tools/encode_coordination_video.swift /tmp/sinaps-organic-turn-v1 epsilon/art/previews/round-46-charlie-organic-turn/organic-turn-v1.mp4 24
python3 epsilon/tools/charlie_organic_turn_archive.py
epsilon/tools/launchers/Launch-charlie-2d.command > epsilon/art/previews/round-46-charlie-organic-turn/interactive-v1.txt 2>&1
ps -axo pid,etime,args | rg head_led_workshop.tscn; process74860 and clean native log verified
python3 history/tools/history.py build
python3 tools/factory.py verify --session charlie-organic-turn-v1
```

## Videos

### organic-turn-v1.mp4

<video controls preload="metadata" src="../assets/d7/d7f70b06ce96ba639bb0006c8ff80741e074418d2a67dca5364bddc0d451b788.mp4" poster="../assets/14/14806e776cfa87e7edee847b9db7d62d2776a4ffe237789c76e2d973dcaa8994.png"></video>

[Open video](../assets/d7/d7f70b06ce96ba639bb0006c8ff80741e074418d2a67dca5364bddc0d451b788.mp4)

Live source: [versions/epsilon/art/previews/round-46-charlie-organic-turn/organic-turn-v1.mp4](../../versions/epsilon/art/previews/round-46-charlie-organic-turn/organic-turn-v1.mp4)

## Images and artwork

### charlie-east-finish-v1.png

![charlie-east-finish-v1.png](../assets/4b/4b77a23aee972aad109d8777123b31e840c363747df6acb647198c861cae45e1.png)

Live source: [versions/epsilon/art/exports/arena-review-v4/charlie-east-finish-v1.png](../../versions/epsilon/art/exports/arena-review-v4/charlie-east-finish-v1.png)

### e-closed.png

![e-closed.png](../assets/f4/f428ef2a66f6fdee21fb70a0507ad4e3fc8097480f0dda378727fedbb8f12dce.png)

Live source: [versions/epsilon/art/exports/snake-rig-v7/e-closed.png](../../versions/epsilon/art/exports/snake-rig-v7/e-closed.png)

### view-030-closed.png

![view-030-closed.png](../assets/08/08960069a82e79150914d45d311279bbab0805363f692598cba3a700da0687ca.png)

Live source: [versions/epsilon/art/exports/snake-rig-v7/view-030-closed.png](../../versions/epsilon/art/exports/snake-rig-v7/view-030-closed.png)

### view-060-closed.png

![view-060-closed.png](../assets/90/9065217db1f969c18b5291e74bf9ca703bc2a290a7ab1ea10466df1a6cae3617.png)

Live source: [versions/epsilon/art/exports/snake-rig-v7/view-060-closed.png](../../versions/epsilon/art/exports/snake-rig-v7/view-060-closed.png)

### view-090-closed.png

![view-090-closed.png](../assets/cb/cb5cdbae5304991e55cf9e7ea495db604501d4864e57e3c972e3ef3459136e39.png)

Live source: [versions/epsilon/art/exports/snake-rig-v7/view-090-closed.png](../../versions/epsilon/art/exports/snake-rig-v7/view-090-closed.png)

### view-105-closed.png

![view-105-closed.png](../assets/24/2475c682ee046c274b529340ff97fd181b8c8d51a1780b432cf526d483e17494.png)

Live source: [versions/epsilon/art/exports/snake-rig-v7/view-105-closed.png](../../versions/epsilon/art/exports/snake-rig-v7/view-105-closed.png)

### view-120-closed.png

![view-120-closed.png](../assets/d6/d6d6d6374081b863103dd5417af8d1042ecd06e0799e18461acc039b5eebe259.png)

Live source: [versions/epsilon/art/exports/snake-rig-v7/view-120-closed.png](../../versions/epsilon/art/exports/snake-rig-v7/view-120-closed.png)

### view-135-closed.png

![view-135-closed.png](../assets/8a/8ade181770b6ef1d9f330fbfb836f953077b04e14fb6caacc4e039f9d2a502e8.png)

Live source: [versions/epsilon/art/exports/snake-rig-v7/view-135-closed.png](../../versions/epsilon/art/exports/snake-rig-v7/view-135-closed.png)

### view-150-closed.png

![view-150-closed.png](../assets/4f/4ff8d2bad733aba470777b4cea67720fe0e5316a270ae3740d6265eec0feb07f.png)

Live source: [versions/epsilon/art/exports/snake-rig-v7/view-150-closed.png](../../versions/epsilon/art/exports/snake-rig-v7/view-150-closed.png)

### view-180-closed.png

![view-180-closed.png](../assets/a8/a800db5cc035672ca60af1c1ed5d3466211d4bfddc4de26d3c42435bbf69a177.png)

Live source: [versions/epsilon/art/exports/snake-rig-v7/view-180-closed.png](../../versions/epsilon/art/exports/snake-rig-v7/view-180-closed.png)

### view-195-closed.png

![view-195-closed.png](../assets/47/4728e42e2c408158f290431c1c2ecc0373476b1280164ae4ac16fe9b022bea49.png)

Live source: [versions/epsilon/art/exports/snake-rig-v7/view-195-closed.png](../../versions/epsilon/art/exports/snake-rig-v7/view-195-closed.png)

### view-210-closed.png

![view-210-closed.png](../assets/64/649b5b76a53230dee162a0dbf57e66f6d721f26afd214cdaa54a8d50ecb055dd.png)

Live source: [versions/epsilon/art/exports/snake-rig-v7/view-210-closed.png](../../versions/epsilon/art/exports/snake-rig-v7/view-210-closed.png)

### view-240-closed.png

![view-240-closed.png](../assets/54/54aeb075c5d890401be7074f93c79cd4e6c6054fc8bf2a33479f641fa068e812.png)

Live source: [versions/epsilon/art/exports/snake-rig-v7/view-240-closed.png](../../versions/epsilon/art/exports/snake-rig-v7/view-240-closed.png)

### view-255-closed.png

![view-255-closed.png](../assets/88/8873b4d17562b07a0b5e3c4da2d8113f868c0b3ac376ec3a3e4787dd0885f448.png)

Live source: [versions/epsilon/art/exports/snake-rig-v7/view-255-closed.png](../../versions/epsilon/art/exports/snake-rig-v7/view-255-closed.png)

### view-270-closed.png

![view-270-closed.png](../assets/26/264bf6c9f90d547642d3d2b02d4fed7d835aa03043a79bc6284ae2f5c4d4f068.png)

Live source: [versions/epsilon/art/exports/snake-rig-v7/view-270-closed.png](../../versions/epsilon/art/exports/snake-rig-v7/view-270-closed.png)

### view-300-closed.png

![view-300-closed.png](../assets/09/09bcb605b70fe595707eab463a397a8d72489e210a1ac710c46970ab68f071ca.png)

Live source: [versions/epsilon/art/exports/snake-rig-v7/view-300-closed.png](../../versions/epsilon/art/exports/snake-rig-v7/view-300-closed.png)

### view-330-closed.png

![view-330-closed.png](../assets/c0/c0f552d189356f79f3ddd6fe94c84002135fa65f3b0d83306cb8dac08878763d.png)

Live source: [versions/epsilon/art/exports/snake-rig-v7/view-330-closed.png](../../versions/epsilon/art/exports/snake-rig-v7/view-330-closed.png)

### view-360-closed.png

![view-360-closed.png](../assets/13/136c120c09e2342229aa063837202fb38de462e1a43c8199b9aafc0c3359e8c2.png)

Live source: [versions/epsilon/art/exports/snake-rig-v7/view-360-closed.png](../../versions/epsilon/art/exports/snake-rig-v7/view-360-closed.png)

### view-390-closed.png

![view-390-closed.png](../assets/be/bee4e16ff105d94c705b1c9b328e4f4e6e8040b37cf936372cec10c7625b2c6b.png)

Live source: [versions/epsilon/art/exports/snake-rig-v7/view-390-closed.png](../../versions/epsilon/art/exports/snake-rig-v7/view-390-closed.png)

### view-420-closed.png

![view-420-closed.png](../assets/c0/c0fc0f42af16343eaf1c1408e89435c6c28e75db0e67eb280e0a6eb576501bb3.png)

Live source: [versions/epsilon/art/exports/snake-rig-v7/view-420-closed.png](../../versions/epsilon/art/exports/snake-rig-v7/view-420-closed.png)

### view-450-closed.png

![view-450-closed.png](../assets/91/916bb5d422cf992fdc5d3f727f435793ba8bbcba08b0d45ba283dc5cc7abf0ee.png)

Live source: [versions/epsilon/art/exports/snake-rig-v7/view-450-closed.png](../../versions/epsilon/art/exports/snake-rig-v7/view-450-closed.png)

### view-465-closed.png

![view-465-closed.png](../assets/5f/5f0eaebb44505e40692f5749abd3d9fafb32a70f982d8d5688b4865e7d49edb8.png)

Live source: [versions/epsilon/art/exports/snake-rig-v7/view-465-closed.png](../../versions/epsilon/art/exports/snake-rig-v7/view-465-closed.png)

### view-480-closed.png

![view-480-closed.png](../assets/ef/efd5bc1c010f933a8ad602898968f077a87838ac153f1dd4a0ccfe400819084e.png)

Live source: [versions/epsilon/art/exports/snake-rig-v7/view-480-closed.png](../../versions/epsilon/art/exports/snake-rig-v7/view-480-closed.png)

### view-495-closed.png

![view-495-closed.png](../assets/57/57d027f2d58cf3df88c3f86c213193a15e656ed128836d97fe4bf8c5cfc28dcb.png)

Live source: [versions/epsilon/art/exports/snake-rig-v7/view-495-closed.png](../../versions/epsilon/art/exports/snake-rig-v7/view-495-closed.png)

### view-510-closed.png

![view-510-closed.png](../assets/d7/d75ddad1ce84919c5cd40b705583e4ba3e7b6aefd32f0fa885c895c58903a55e.png)

Live source: [versions/epsilon/art/exports/snake-rig-v7/view-510-closed.png](../../versions/epsilon/art/exports/snake-rig-v7/view-510-closed.png)

### view-540-closed.png

![view-540-closed.png](../assets/9a/9ae0e425510155c514fb91fa6e3ff7b158f180d1d5507367046d89b7b73d14db.png)

Live source: [versions/epsilon/art/exports/snake-rig-v7/view-540-closed.png](../../versions/epsilon/art/exports/snake-rig-v7/view-540-closed.png)

### view-570-closed.png

![view-570-closed.png](../assets/26/26da70f309585395eedf01270129159a10884c80702180e0d4ab0daccfd381cd.png)

Live source: [versions/epsilon/art/exports/snake-rig-v7/view-570-closed.png](../../versions/epsilon/art/exports/snake-rig-v7/view-570-closed.png)

### view-585-closed.png

![view-585-closed.png](../assets/f1/f157fdfac1c3ed9e5413a462cf486de867179017626291944b6c07cbd27c46f4.png)

Live source: [versions/epsilon/art/exports/snake-rig-v7/view-585-closed.png](../../versions/epsilon/art/exports/snake-rig-v7/view-585-closed.png)

### view-600-closed.png

![view-600-closed.png](../assets/59/59eec3ecdf71df7dc297320056106085ba3e1bdbc09efd164172072e9833e0d6.png)

Live source: [versions/epsilon/art/exports/snake-rig-v7/view-600-closed.png](../../versions/epsilon/art/exports/snake-rig-v7/view-600-closed.png)

### view-615-closed.png

![view-615-closed.png](../assets/f8/f85a19629cdc9b63530091cb5ab782806c45fcf34083021d918f232b70f9a46b.png)

Live source: [versions/epsilon/art/exports/snake-rig-v7/view-615-closed.png](../../versions/epsilon/art/exports/snake-rig-v7/view-615-closed.png)

### view-630-closed.png

![view-630-closed.png](../assets/20/20c476b731b384a783d3934b42493dcaea56819118e3ad31ddf2213a68a45dae.png)

Live source: [versions/epsilon/art/exports/snake-rig-v7/view-630-closed.png](../../versions/epsilon/art/exports/snake-rig-v7/view-630-closed.png)

### view-660-closed.png

![view-660-closed.png](../assets/f2/f21dcd2f128549e9cb545b8ceaca218cf465ac5651a716a5f6faa57ee124c968.png)

Live source: [versions/epsilon/art/exports/snake-rig-v7/view-660-closed.png](../../versions/epsilon/art/exports/snake-rig-v7/view-660-closed.png)

### view-690-closed.png

![view-690-closed.png](../assets/12/126369cc04d9b9c4f4e0a4b4183bbdfd78790c2be5db02ffcaf7276b91970a3c.png)

Live source: [versions/epsilon/art/exports/snake-rig-v7/view-690-closed.png](../../versions/epsilon/art/exports/snake-rig-v7/view-690-closed.png)

### direction-order-before-after-v1.png

![direction-order-before-after-v1.png](../assets/2e/2ea8fa19e353bd016d2c2c410f941f12c66e5f812d40d7761d32204c619de646.png)

Live source: [versions/epsilon/art/previews/round-46-charlie-organic-turn/direction-order-before-after-v1.png](../../versions/epsilon/art/previews/round-46-charlie-organic-turn/direction-order-before-after-v1.png)

### direction-order-before-after-v2.png

![direction-order-before-after-v2.png](../assets/42/4263d209ea3f54d1ef95f429a8e06fc0fc173763e1dba2e4a64e41b6951782b0.png)

Live source: [versions/epsilon/art/previews/round-46-charlie-organic-turn/direction-order-before-after-v2.png](../../versions/epsilon/art/previews/round-46-charlie-organic-turn/direction-order-before-after-v2.png)

### organic-turn-v1.proof.png

![organic-turn-v1.proof.png](../assets/14/14806e776cfa87e7edee847b9db7d62d2776a4ffe237789c76e2d973dcaa8994.png)

Live source: [versions/epsilon/art/previews/round-46-charlie-organic-turn/organic-turn-v1.proof.png](../../versions/epsilon/art/previews/round-46-charlie-organic-turn/organic-turn-v1.proof.png)

### review-southwest-sequence-v1.png

![review-southwest-sequence-v1.png](../assets/21/2157e0b323619b8f75ab03e7c13b071b8cf1598d05a1cb49a51a6e302c005df5.png)

Live source: [versions/epsilon/art/previews/round-46-charlie-organic-turn/review-southwest-sequence-v1.png](../../versions/epsilon/art/previews/round-46-charlie-organic-turn/review-southwest-sequence-v1.png)

### review-workshop-v1.png

![review-workshop-v1.png](../assets/5b/5b4136a6c45b3c0eaef610f40468c20fee19ac656fbec2a22cf43296dde0b152.png)

Live source: [versions/epsilon/art/previews/round-46-charlie-organic-turn/review-workshop-v1.png](../../versions/epsilon/art/previews/round-46-charlie-organic-turn/review-workshop-v1.png)

### review-wrap-both-senses-v1.png

![review-wrap-both-senses-v1.png](../assets/c7/c7050c0764f61042a5c08d9d29dce01f55dc4337083ff3cb7d5f52ed68027a9e.png)

Live source: [versions/epsilon/art/previews/round-46-charlie-organic-turn/review-wrap-both-senses-v1.png](../../versions/epsilon/art/previews/round-46-charlie-organic-turn/review-wrap-both-senses-v1.png)

### user-turn-glitch-reference.png

![user-turn-glitch-reference.png](../assets/71/7150535eeaa859299e9cb84c3a99e3179da0fbd5d5a6d6efaaefb9ad7ef23392.png)

Live source: [versions/epsilon/art/previews/round-46-charlie-organic-turn/user-turn-glitch-reference.png](../../versions/epsilon/art/previews/round-46-charlie-organic-turn/user-turn-glitch-reference.png)

## Sources, prompts and reports

- [ART-DIRECTION.md](../assets/d2/d24c4f47dee553c14085d6de6b29995a1555f6f8eb4941bee9ca60b17435301b.md.txt) — [versions/epsilon/ART-DIRECTION.md](../../versions/epsilon/ART-DIRECTION.md)
- [COORDINATION.md](../assets/8d/8d25cbb6e99941c96be0e21d21f0d914e75b6b5b1c75e586c3aecc7df8fa4c17.md.txt) — [versions/epsilon/COORDINATION.md](../../versions/epsilon/COORDINATION.md)
- [PLAN.md](../assets/bb/bb777103ff15253c455466142711c01fb92d7a78569ec6a65e45bc65b1352b91.md.txt) — [versions/epsilon/PLAN.md](../../versions/epsilon/PLAN.md)
- [PRODUCTION.md](../assets/5f/5fa9ee2b55056b37c99a46ba0aeb887ee5f1ecbaed8cca464c403987c0ece96b.md.txt) — [versions/epsilon/PRODUCTION.md](../../versions/epsilon/PRODUCTION.md)
- [README.md](../assets/5b/5bdb872aad50ccd24f0a09f9efd9a3ede7138641f6c82a0d16a92e9ce1e4159d.md.txt) — [versions/epsilon/README.md](../../versions/epsilon/README.md)
- [manifest.json](../assets/67/67bc46c1502515398aa3dc4546178ce486a3d95962d657fa0a65cb73bb96b7c1.json) — [versions/epsilon/art/exports/snake-rig-v7/manifest.json](../../versions/epsilon/art/exports/snake-rig-v7/manifest.json)
- [README.md](../assets/49/499f5af82951ff4f6d5a9907754fe1868867769f78f92e95baed2525eb206424.md.txt) — [versions/epsilon/art/previews/round-46-charlie-organic-turn/README.md](../../versions/epsilon/art/previews/round-46-charlie-organic-turn/README.md)
- [direction-check-v1.txt](../assets/48/48ebc3dd91874aba134516ccf071d874bb9b35c5169e015ba92188ce480737f7.txt) — [versions/epsilon/art/previews/round-46-charlie-organic-turn/direction-check-v1.txt](../../versions/epsilon/art/previews/round-46-charlie-organic-turn/direction-check-v1.txt)
- [direction-diagnosis-v1.json](../assets/2b/2bfb52cc9ff79afae6e62d3bc4edd437860d2493c34c5e71cc2053f8415de698.json) — [versions/epsilon/art/previews/round-46-charlie-organic-turn/direction-diagnosis-v1.json](../../versions/epsilon/art/previews/round-46-charlie-organic-turn/direction-diagnosis-v1.json)
- [direction-native-v1.txt](../assets/59/595ad76732b62403837b7fab67ddda9a3ceedb3a078b3333db05afc14ac1e316.txt) — [versions/epsilon/art/previews/round-46-charlie-organic-turn/direction-native-v1.txt](../../versions/epsilon/art/previews/round-46-charlie-organic-turn/direction-native-v1.txt)
- [direction-native-v2.txt](../assets/d8/d830586935842d9817247b827d91865d15ec16e08cb45f5e46c4d3ae3c92f2cb.txt) — [versions/epsilon/art/previews/round-46-charlie-organic-turn/direction-native-v2.txt](../../versions/epsilon/art/previews/round-46-charlie-organic-turn/direction-native-v2.txt)
- [direction-order-capture-v1.json](../assets/a7/a78191bce69568cce361b9f40df21dcbedf2a3f7aaad86348a498ddf78f635f2.json) — [versions/epsilon/art/previews/round-46-charlie-organic-turn/direction-order-capture-v1.json](../../versions/epsilon/art/previews/round-46-charlie-organic-turn/direction-order-capture-v1.json)
- [direction-order-capture-v2.json](../assets/a4/a40f7d851813bcbcd161fd2725568e1b39ae090832a748c22553210eb303e179.json) — [versions/epsilon/art/previews/round-46-charlie-organic-turn/direction-order-capture-v2.json](../../versions/epsilon/art/previews/round-46-charlie-organic-turn/direction-order-capture-v2.json)
- [direction-selection-checks-v1.json](../assets/e9/e9b032154875e6123b30e1b6ce8f53dabf42a165152689fdc1170f9eab3b9432.json) — [versions/epsilon/art/previews/round-46-charlie-organic-turn/direction-selection-checks-v1.json](../../versions/epsilon/art/previews/round-46-charlie-organic-turn/direction-selection-checks-v1.json)
- [test_arena_motion_path.txt](../assets/6f/6fe8708a4cd900b28c2a14fc14c73345195bd96198fcec4b05f68dca75b13ba8.txt) — [versions/epsilon/art/previews/round-46-charlie-organic-turn/engine-checks-v1/test_arena_motion_path.txt](../../versions/epsilon/art/previews/round-46-charlie-organic-turn/engine-checks-v1/test_arena_motion_path.txt)
- [test_arena_motion_review.txt](../assets/af/afc4a9c22abda8d2b5b34ab3ef79cc4376767051d51cce6d9835c69525dd95eb.txt) — [versions/epsilon/art/previews/round-46-charlie-organic-turn/engine-checks-v1/test_arena_motion_review.txt](../../versions/epsilon/art/previews/round-46-charlie-organic-turn/engine-checks-v1/test_arena_motion_review.txt)
- [test_arena_review.txt](../assets/15/152fd2c490c77308c4cfc768b9c80c633f43b3d1ef74e3cca80b806e1f9d2747.txt) — [versions/epsilon/art/previews/round-46-charlie-organic-turn/engine-checks-v1/test_arena_review.txt](../../versions/epsilon/art/previews/round-46-charlie-organic-turn/engine-checks-v1/test_arena_review.txt)
- [test_arena_review_v2.txt](../assets/9c/9c99259932463214ad30a36d9801c550ef5f052ef5f4aa955c3c7a2f87b6c399.txt) — [versions/epsilon/art/previews/round-46-charlie-organic-turn/engine-checks-v1/test_arena_review_v2.txt](../../versions/epsilon/art/previews/round-46-charlie-organic-turn/engine-checks-v1/test_arena_review_v2.txt)
- [test_arena_review_v3.txt](../assets/99/99ddbf05838c93e74fc4c25401f1684f50ad6f8bb938d8cc2641f0d09a9d252f.txt) — [versions/epsilon/art/previews/round-46-charlie-organic-turn/engine-checks-v1/test_arena_review_v3.txt](../../versions/epsilon/art/previews/round-46-charlie-organic-turn/engine-checks-v1/test_arena_review_v3.txt)
- [test_arena_review_v4.txt](../assets/7e/7e6abbdbbb512071e5bd030b1a8fd8a50e4609509fb2cce276d07e45ffb75134.txt) — [versions/epsilon/art/previews/round-46-charlie-organic-turn/engine-checks-v1/test_arena_review_v4.txt](../../versions/epsilon/art/previews/round-46-charlie-organic-turn/engine-checks-v1/test_arena_review_v4.txt)
- [test_coordinated_head.txt](../assets/04/04f66ef91eab0d0636098f87be7576f89c658ae4e92e208f3d59b26edf008009.txt) — [versions/epsilon/art/previews/round-46-charlie-organic-turn/engine-checks-v1/test_coordinated_head.txt](../../versions/epsilon/art/previews/round-46-charlie-organic-turn/engine-checks-v1/test_coordinated_head.txt)
- [test_coordination.txt](../assets/24/24e94441d9a8667666766bbfab6f2543089fc96ba1f2994091da56ca16b67030.txt) — [versions/epsilon/art/previews/round-46-charlie-organic-turn/engine-checks-v1/test_coordination.txt](../../versions/epsilon/art/previews/round-46-charlie-organic-turn/engine-checks-v1/test_coordination.txt)
- [test_directional_review.txt](../assets/f9/f964e1b654d71b0b796094c7256774a8f1f98ca8887e0129eaa57d004da528a9.txt) — [versions/epsilon/art/previews/round-46-charlie-organic-turn/engine-checks-v1/test_directional_review.txt](../../versions/epsilon/art/previews/round-46-charlie-organic-turn/engine-checks-v1/test_directional_review.txt)
- [test_food_library.txt](../assets/94/94a772c19ff4226634b0b229bb29ec688dbf3f0aa3acb14fa8e781070ddff6f2.txt) — [versions/epsilon/art/previews/round-46-charlie-organic-turn/engine-checks-v1/test_food_library.txt](../../versions/epsilon/art/previews/round-46-charlie-organic-turn/engine-checks-v1/test_food_library.txt)
- [test_neck_shoulder.txt](../assets/c3/c3f4a208fc1eafa35768c76e359eebcbbec9f8d4c7ceb7d9a8f5eaef37f0046a.txt) — [versions/epsilon/art/previews/round-46-charlie-organic-turn/engine-checks-v1/test_neck_shoulder.txt](../../versions/epsilon/art/previews/round-46-charlie-organic-turn/engine-checks-v1/test_neck_shoulder.txt)
- [test_reference_scene.txt](../assets/cf/cf01ceaf0116100009e0e3c12161b469dd5a19dd0b0355758d31f0ae97df4799.txt) — [versions/epsilon/art/previews/round-46-charlie-organic-turn/engine-checks-v1/test_reference_scene.txt](../../versions/epsilon/art/previews/round-46-charlie-organic-turn/engine-checks-v1/test_reference_scene.txt)
- [test_snake_approved_head.txt](../assets/b4/b4c32fa9179efd45c2697b0e644dcf3ff15ba7a68d2c2994aab83d39eb417c3e.txt) — [versions/epsilon/art/previews/round-46-charlie-organic-turn/engine-checks-v1/test_snake_approved_head.txt](../../versions/epsilon/art/previews/round-46-charlie-organic-turn/engine-checks-v1/test_snake_approved_head.txt)
- [test_snake_motion_path.txt](../assets/ab/abf5293bf64559b8d61b9b4fb0a0ce9ec2f98fc1d6230657a4a44826226d0199.txt) — [versions/epsilon/art/previews/round-46-charlie-organic-turn/engine-checks-v1/test_snake_motion_path.txt](../../versions/epsilon/art/previews/round-46-charlie-organic-turn/engine-checks-v1/test_snake_motion_path.txt)
- [test_snake_rig.txt](../assets/0e/0eb0871fcfc21809b9595a920de5e6d486c1b60cd20eac68f56645528080f5d6.txt) — [versions/epsilon/art/previews/round-46-charlie-organic-turn/engine-checks-v1/test_snake_rig.txt](../../versions/epsilon/art/previews/round-46-charlie-organic-turn/engine-checks-v1/test_snake_rig.txt)
- [test_snake_skin_cloth.txt](../assets/dc/dc7cc11e5e65eb42fc10251689b92f121275e30c27f01d31a0925dc9941d6d41.txt) — [versions/epsilon/art/previews/round-46-charlie-organic-turn/engine-checks-v1/test_snake_skin_cloth.txt](../../versions/epsilon/art/previews/round-46-charlie-organic-turn/engine-checks-v1/test_snake_skin_cloth.txt)
- [test_sprite_lab.txt](../assets/ae/ae09c612e9f25275f9b988a6104d9cef314f61b311a2fc01059c3338b9d05444.txt) — [versions/epsilon/art/previews/round-46-charlie-organic-turn/engine-checks-v1/test_sprite_lab.txt](../../versions/epsilon/art/previews/round-46-charlie-organic-turn/engine-checks-v1/test_sprite_lab.txt)
- [test_web_review.txt](../assets/0d/0d4606028ee8a2daa93b16cab15a871ba8c8fb246176e983e876d61ca1d189d8.txt) — [versions/epsilon/art/previews/round-46-charlie-organic-turn/engine-checks-v1/test_web_review.txt](../../versions/epsilon/art/previews/round-46-charlie-organic-turn/engine-checks-v1/test_web_review.txt)
- [frame-archive-v1.json](../assets/90/90b114006c80409885e82a609dde73a010af0b7394e7f8a4b831076e085772c5.json) — [versions/epsilon/art/previews/round-46-charlie-organic-turn/frame-archive-v1.json](../../versions/epsilon/art/previews/round-46-charlie-organic-turn/frame-archive-v1.json)
- [interactive-process-v1.txt](../assets/3b/3ba9a94d6e05859f31ace4383a9c2bfde3a20441f2224854bfaa5ebe94ef0ac4.txt) — [versions/epsilon/art/previews/round-46-charlie-organic-turn/interactive-process-v1.txt](../../versions/epsilon/art/previews/round-46-charlie-organic-turn/interactive-process-v1.txt)
- [interactive-v1.txt](../assets/e1/e1af74939cfc390c657d609317b5019ff7fe2a332c28cca7698dcd595f16a1ed.txt) — [versions/epsilon/art/previews/round-46-charlie-organic-turn/interactive-v1.txt](../../versions/epsilon/art/previews/round-46-charlie-organic-turn/interactive-v1.txt)
- [native-frames-v1.zip](../assets/98/984ea59f7df9ac14aac966c65b720e10da8b3df3647a09d2ad7c3b292d12ab1d.zip) — [versions/epsilon/art/previews/round-46-charlie-organic-turn/native-frames-v1.zip](../../versions/epsilon/art/previews/round-46-charlie-organic-turn/native-frames-v1.zip)
- [organic-math-check-v1.gd](../assets/0c/0cc1f353f1298878fe78e21aae05ca68d42f74eca9fb0c384dfe5249e98f3b5b.gd) — [versions/epsilon/art/previews/round-46-charlie-organic-turn/organic-math-check-v1.gd](../../versions/epsilon/art/previews/round-46-charlie-organic-turn/organic-math-check-v1.gd)
- [organic-math-check-v1.json](../assets/a2/a2a44e00af42650f2cad741c00281ca57477bef772146fb561522cfdc0e23141.json) — [versions/epsilon/art/previews/round-46-charlie-organic-turn/organic-math-check-v1.json](../../versions/epsilon/art/previews/round-46-charlie-organic-turn/organic-math-check-v1.json) · [versions/epsilon/art/previews/round-46-charlie-organic-turn/organic-math-check-v2.json](../../versions/epsilon/art/previews/round-46-charlie-organic-turn/organic-math-check-v2.json)
- [organic-math-check-v1.txt](../assets/a1/a108ff918101bcd1b940f7cc88d75a8b73e7a14d11346e2cc72952ea6274e9f8.txt) — [versions/epsilon/art/previews/round-46-charlie-organic-turn/organic-math-check-v1.txt](../../versions/epsilon/art/previews/round-46-charlie-organic-turn/organic-math-check-v1.txt)
- [organic-math-check-v2.gd](../assets/6e/6e8dfdd4944059233e71df667ddf040bf2be48da3d608a1577b1aa0ffd6b2025.gd) — [versions/epsilon/art/previews/round-46-charlie-organic-turn/organic-math-check-v2.gd](../../versions/epsilon/art/previews/round-46-charlie-organic-turn/organic-math-check-v2.gd)
- [organic-math-check-v2.txt](../assets/a9/a9bf15eb73be7f203e7f5a6e288bf3fa6f854cf19749e5e77799e3d880885de3.txt) — [versions/epsilon/art/previews/round-46-charlie-organic-turn/organic-math-check-v2.txt](../../versions/epsilon/art/previews/round-46-charlie-organic-turn/organic-math-check-v2.txt)
- [organic-turn-v1.json](../assets/59/599bedd80ed1796faae3bea7280dee4a8fb4c6c8e7f9d6c91ef83b9696781e52.json) — [versions/epsilon/art/previews/round-46-charlie-organic-turn/organic-turn-v1.json](../../versions/epsilon/art/previews/round-46-charlie-organic-turn/organic-turn-v1.json)
- [review-checks-v1.json](../assets/9d/9d93d2ae81ec499b224eea252cc84e290a1efcef23ea67653e18dbafdd4fc0ff.json) — [versions/epsilon/art/previews/round-46-charlie-organic-turn/review-checks-v1.json](../../versions/epsilon/art/previews/round-46-charlie-organic-turn/review-checks-v1.json)
- [review-native-run-v1.txt](../assets/4d/4d82355278843eabea530583cd3f74d2d3b4d82ab80d2210fbaa89e629e947ea.txt) — [versions/epsilon/art/previews/round-46-charlie-organic-turn/review-native-run-v1.txt](../../versions/epsilon/art/previews/round-46-charlie-organic-turn/review-native-run-v1.txt)
- [review-native-v1.json](../assets/da/dab41f4a80017a9bd2e92a430f7481f0d0affb4443a9a16ed8df24f447c13279.json) — [versions/epsilon/art/previews/round-46-charlie-organic-turn/review-native-v1.json](../../versions/epsilon/art/previews/round-46-charlie-organic-turn/review-native-v1.json)
- [review-preservation-v1.json](../assets/71/716ad4d43ad47ac1fe5097e09c7536f328b6af79894705ca0e62835777c3bb8f.json) — [versions/epsilon/art/previews/round-46-charlie-organic-turn/review-preservation-v1.json](../../versions/epsilon/art/previews/round-46-charlie-organic-turn/review-preservation-v1.json)
- [review-run-v1.txt](../assets/17/1789624889cdbbd25aa92b1aaa1c694e105f7ef237f719d591a84ef7c075b2a0.txt) — [versions/epsilon/art/previews/round-46-charlie-organic-turn/review-run-v1.txt](../../versions/epsilon/art/previews/round-46-charlie-organic-turn/review-run-v1.txt)
- [review-visual-v1.json](../assets/38/38543b024d008e76ccf9f179755481098f9d63e6b42969eeadc66fd46e924e7c.json) — [versions/epsilon/art/previews/round-46-charlie-organic-turn/review-visual-v1.json](../../versions/epsilon/art/previews/round-46-charlie-organic-turn/review-visual-v1.json)
- [suites-v1.txt](../assets/27/27edbdcfbc7b09b05382da236de5b38075cfd4f489da8887da4104a1159f1769.txt) — [versions/epsilon/art/previews/round-46-charlie-organic-turn/suites-v1.txt](../../versions/epsilon/art/previews/round-46-charlie-organic-turn/suites-v1.txt)
- [head_led_heading_views.gd](../assets/56/5692433145e995df566492e854d3b06638caa0d449b432148989661fa1020486.gd) — [versions/epsilon/presentation/charlie2d/head_led_heading_views.gd](../../versions/epsilon/presentation/charlie2d/head_led_heading_views.gd)
- [head_led_organic_motion.gd](../assets/47/470d72f09bf50ba2ad7aa0eb971c80046c428fd3e4af34ea4cf7f585e4302ca7.gd) — [versions/epsilon/presentation/charlie2d/head_led_organic_motion.gd](../../versions/epsilon/presentation/charlie2d/head_led_organic_motion.gd)
- [head_led_palette.gdshader](../assets/b3/b3129c38e1d320f0be90dcc7800419f140ff77afa50cf81655eed60c7eb3bd8f.gdshader) — [versions/epsilon/presentation/charlie2d/head_led_palette.gdshader](../../versions/epsilon/presentation/charlie2d/head_led_palette.gdshader)
- [head_led_path.gd](../assets/b7/b7fdfd332cd41cbad28d72f789c0c12ef8dd65f50c2097a7793a38875d988d5e.gd) — [versions/epsilon/presentation/charlie2d/head_led_path.gd](../../versions/epsilon/presentation/charlie2d/head_led_path.gd)
- [head_led_rig.gd](../assets/67/67cea6eee5bff1a9b5d67a20c440c157ecb2682e051a92280c8335dadc40a9f1.gd) — [versions/epsilon/presentation/charlie2d/head_led_rig.gd](../../versions/epsilon/presentation/charlie2d/head_led_rig.gd)
- [head_led_tail_profile.gd](../assets/0f/0fe6881c1fe5465e04e3f8d21abad5950493a6bcfaed716e4dff54de354fe502.gd) — [versions/epsilon/presentation/charlie2d/head_led_tail_profile.gd](../../versions/epsilon/presentation/charlie2d/head_led_tail_profile.gd)
- [head_led_workshop.gd](../assets/ab/abec7c12e3ab2edb17fd820cea524db620513dc9b0afb1d5d25cc792f769cca7.gd) — [versions/epsilon/presentation/charlie2d/head_led_workshop.gd](../../versions/epsilon/presentation/charlie2d/head_led_workshop.gd)
- [perspective_skin.gdshader](../assets/e5/e599ae82afe940918c6eedfdcc02af793949273a651bafb9e0307ada3da9864b.gdshader) — [versions/epsilon/presentation/charlie2d/perspective_skin.gdshader](../../versions/epsilon/presentation/charlie2d/perspective_skin.gdshader)
- [capture_organic_turn.gd](../assets/e9/e935f6a5ff77a67ad0277eaaeb59f2e894bbe2fbe68c8128cae400a094ad1822.gd) — [versions/epsilon/tests/capture_organic_turn.gd](../../versions/epsilon/tests/capture_organic_turn.gd)
- [test_organic_turn.gd](../assets/c4/c4aeeb03ffbf4606fd5ab48139b75c4b0ce8284fc1ea65c71ab9ebc28285ede2.gd) — [versions/epsilon/tests/test_organic_turn.gd](../../versions/epsilon/tests/test_organic_turn.gd)
- [charlie_organic_turn_archive.py](../assets/22/22fecd10b9a766bcba7b0b4301360e26b27067e6abfa4aa0352f7489d9e6fa36.py) — [versions/epsilon/tools/charlie_organic_turn_archive.py](../../versions/epsilon/tools/charlie_organic_turn_archive.py)
- [charlie_organic_turn_direction_capture.gd](../assets/1c/1caaf3f387c82059bc3bbf906e77df137ba634c22b6e4ab8bdc9b3f06df2ee99.gd) — [versions/epsilon/tools/charlie_organic_turn_direction_capture.gd](../../versions/epsilon/tools/charlie_organic_turn_direction_capture.gd)
- [charlie_organic_turn_direction_check.gd](../assets/a2/a2481b6a3aeae3df178b5007df2c74ad409e7d18ced79c6c7123da5d5e77384a.gd) — [versions/epsilon/tools/charlie_organic_turn_direction_check.gd](../../versions/epsilon/tools/charlie_organic_turn_direction_check.gd)
- [encode_coordination_video.swift](../assets/7e/7e2eee6058dfde2bd698382e8e92db60d3dfec93036bf1568685a28e257a1d5a.swift) — [versions/epsilon/tools/encode_coordination_video.swift](../../versions/epsilon/tools/encode_coordination_video.swift)

## Related documentation

- [Open corrected prototype](../../versions/epsilon/tools/launchers/Launch-charlie-2d.command)
- [Before/after replay and 4x detail](../../versions/epsilon/art/previews/round-46-charlie-organic-turn/organic-turn-v1.mp4)
- [Labeled source-pose diagnosis](../../versions/epsilon/art/previews/round-46-charlie-organic-turn/direction-order-before-after-v2.png)
- [Controls, mechanism, verification and limits](../../versions/epsilon/art/previews/round-46-charlie-organic-turn/README.md)
- [User screenshot](../../versions/epsilon/art/previews/round-46-charlie-organic-turn/user-turn-glitch-reference.png)

## Archive record

105 source files, 104 distinct file contents. [Entry metadata](../entries/r24-13-charlie-organic-turn-v1.json) · [Snapshot hashes and provenance](../index.json)
