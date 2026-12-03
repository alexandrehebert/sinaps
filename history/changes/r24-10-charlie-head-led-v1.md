# Charlie head-led 2D prototype: skull-centered turns and a fully flexible neck

[Main changelog](../../CHANGELOG.md) · [History guide](../README.md) · [Previous change](r24-09-perspective-shared-guide-integration.md) · [Next change](r24-11-charlie-pixel-cohesion-v1.md)

Replace the rigid head/short-neck front and posterior movement port with a roughly one-cell head-only drawing leading a continuous flexible body along its travelled path.

Status: review pending. Change date: 2026-11-29.

Files first archived on 2026-11-29. This page displays immutable snapshots; source links open working files.

## What changed

Alexandre rejected the preceding prototype because the neck was painted into the head sprite and swung rigidly with it. He clarified that the head and its facing should lead movement, the rest should follow, and the head should be approximately one cell wide and reach the outgoing direction at the turning cell border. The new primary 2D launcher opens a head-led movement workshop; the preceding yaw workshop is preserved through its own new sibling launcher. No bandana is drawn. No new bitmap art was generated.

The skull center is the leading reference. The independent new path uses analytic straight segments and exact 24 px-radius quarter-circles within 48 px turning cells. Entry and exit are the incoming/outgoing border midpoints, with exact corresponding headings; adjacent turns need no inserted straight neck. The Curve2D is a display guide only. Immediate reversals are rejected. Existing shared motion and older renderers are unchanged.

The renderer reuses the retained 32 v7 head-only drawings at one common 0.75 scale, registering their visible bounds centers to the leading skull reference. Maximum skull dimension is42–48 px; East is48 × 32.25 px. It selects an authored yaw view without rotating the profile, crossfading faces or adding a painted neck. One continuous body/tail ribbon includes the whole exposed neck and follows earlier distances on the leading skull trail, ending beneath its center. There is no posterior port driver, head-locked extension, separate rigid neck or fitted terminal neck curve. Source body paint and shader are reused; tail-relative body UV remains held during scripted growth.

The configurable workshop retains 12 route fixtures and five lengths, with all-heading mode, native/2× inspection, pause/restart, step, timeline, speed, repeat and plain silhouette. Default-on guides show skull center, nose, drawn bounds, reference cell, heading arrow, body samples, future route, turn entry/exit and scripted food markers. Those markers and reference boxes are diagnostics, not production food contact or collision occupancy. Native strips explicitly compare entry/middle/exit/after-exit for both double-turn senses, tight S and compact U. The12-second movie records normal-speed double-left/right and quarter-speed tight S; all 288 original native frames are retained in a verified ZIP, alongside 180 original matrix PNGs.

Independent workers owned analytic movement, workshop/native capture and validation with distinct source ownership; the coordinator owned the renderer, guides, launcher, media encoding/archive and history integration. Independent checks pass 1,431,192 assertions across 3,232 poses and 1,379,326 actual triangles, with no reversed or degenerate triangles. Skull/reference error is 0 px, maximum body/trail error 0.000031 px. All eight ordered cardinal turns, exact border tangents,32 source views,720-heading selection sweep,21 terminal samples per view,42–48 px skull size, pause/reset and held-growth material coordinates pass. Near-head body sections deviate up to 11.19 px from a rigid extension, demonstrating that the neck follows the curved trail.

Native macOS Godot 4.6.3 Compatibility / M1 Pro capture passes 180 route-length states,44 turn-boundary states,32 headings, exact paused pixels, held-tail growth and stable source hashes. The12-second744 × 640 / 24 fps H264 encoding passes dimensions/duration/decoded proof. All 288 authoritative movie PNGs pass ZIP CRC and individual source-SHA256 verification. All 18 existing Epsilon suites pass outside the sandbox. First restricted suite/check attempts encountered the known macOS certificate-access warning; clean outside-sandbox evidence supersedes them. An early incorrectly scaled window preview remains labeled investigation; the corrected native-size preview is separately named.167 earlier art/runtime states remain unchanged from the original task baseline. The updated workshop was verified running as process 58591 with clean native startup.

This revision establishes the configured movement and flexible-neck contract, not final likeness or artistic approval. The bolder body scale grain and cream/palette transition differ from the skull artwork; discrete poses may pop or shimmer and require moving visual review. The stronger/cuter expression remains unapproved and this movement pass deliberately uses retained head-only art. Skull overhang, wall/self occupancy, arbitrary live steering, real food contact/feeding, continuous material phase across the skull join, lighting and Web/phone behavior remain open. The primary guides and plan document this superseding contract rather than treating the older posterior-port tests as natural-motion approval. No commit, push, deployment or external message was performed.

## Verification

PASS: all 18 existing Godot suites; independent 1,431,192 assertions / 3,232 poses / 1,379,326 triangles with no folds, exact skull reference and <=0.000031 px body-trail error; native 180 matrix states / 44 turn-boundary states / 32 headings, pause/growth/source stability; 12-second H264 encoding and all 288 source-frame archive hashes; 167 preserved earlier states; clean native macOS Godot startup and live process 58591. History build and scoped factory gate pass: 124 pages, 4,037 immutable files and all 254 changed maintained states covered. Original starting hashes and immutable bindings preserved. Visual review supports the flexible-neck structure but does not approve paint continuity, final expression/likeness, collision/input/food integration or Web/phone behavior.

```sh
python3 tools/factory.py start charlie-head-led-v1 --scope 'epsilon/presentation/charlie2d/head_led*' --scope 'epsilon/tools/charlie_head_led*' --scope 'epsilon/tools/launchers/Launch-charlie-2d.command' --scope 'epsilon/tools/launchers/Launch-charlie-2d-perspective-v2.command' --scope 'epsilon/tests/*head_led*' --scope 'epsilon/art/exports/charlie-head-led-v1/**' --scope 'epsilon/art/previews/round-43-charlie-head-led/**' --scope 'epsilon/README.md' --scope 'epsilon/PLAN.md' --scope 'epsilon/COORDINATION.md' --scope 'epsilon/PRODUCTION.md' --scope 'epsilon/ART-DIRECTION.md' --scope 'history/entries/r24-10-charlie-head-led-v1.json'
epsilon/tools/godot.sh --headless --path epsilon --script /tmp/sinaps-head-led-path-check.gd (retained as round43/path-check-v1.gd)
epsilon/tools/godot.sh --headless --path epsilon --script res://tests/test_head_led.gd -- --revision=v2
epsilon/tools/godot.sh --path epsilon --resolution 1360x920 --script res://tests/capture_head_led.gd > epsilon/art/previews/round-43-charlie-head-led/native-v1.txt 2>&1
swift -module-cache-path /tmp/sinaps-2d-swift-cache epsilon/tools/encode_coordination_video.swift /tmp/sinaps-head-led-v1 epsilon/art/previews/round-43-charlie-head-led/head-led-turns-v1.mp4 24
python3 epsilon/tools/charlie_head_led_archive.py
SINAPS_CHECK_REPORT_DIR=epsilon/art/previews/round-43-charlie-head-led/engine-checks-v2 epsilon/tools/check_godot.sh > epsilon/art/previews/round-43-charlie-head-led/suites-v2.txt 2>&1
Compare167earlier art/runtime SHA256 states against .factory/work/charlie-head-led-v1.json; preserved-sources-v1.json
epsilon/tools/launchers/Launch-charlie-2d.command > epsilon/art/previews/round-43-charlie-head-led/interactive-v1.txt 2>&1
ps -axo pid,etime,args | rg head_led_workshop.tscn; native process58591 and startup log checked
python3 history/tools/history.py build
python3 tools/factory.py verify --session charlie-head-led-v1
```

## Videos

### head-led-turns-v1.mp4

<video controls preload="metadata" src="../assets/e2/e28d3a661757f2ae27c00a4863df6ae69fdc9fafa1b70dce869467f165503b18.mp4" poster="../assets/12/120db49191348b1c13a16a403a6cb9cbb05be569e44c134bd584ded80617b312.png"></video>

[Open video](../assets/e2/e28d3a661757f2ae27c00a4863df6ae69fdc9fafa1b70dce869467f165503b18.mp4)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/head-led-turns-v1.mp4](../../versions/epsilon/art/previews/round-43-charlie-head-led/head-led-turns-v1.mp4)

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

### board-clean-v1.png

![board-clean-v1.png](../assets/67/67dc2971773d0605f748bf46dd6067f6c452c6b5e40b4355c679ac73b6ede9e4.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/board-clean-v1.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/board-clean-v1.png)

### board-guides-v1.png

![board-guides-v1.png](../assets/5b/5b90f00aa608a2d7587d9f615be705eb2c50543a16ddec57c788f3cbfc7d90d8.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/board-guides-v1.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/board-guides-v1.png)

### board-plain-guides-v1.png

![board-plain-guides-v1.png](../assets/26/26bc1b016ce6b9d552c881843f785a8b28c40b96da59c82ee1fcf4b6345bde95.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/board-plain-guides-v1.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/board-plain-guides-v1.png)

### directions-v1.png

![directions-v1.png](../assets/29/29f20406300c03629663909f6b80d2cda58227b8055e974cb9437df2461a2b2b.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/directions-v1.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/directions-v1.png)

### head-led-turns-v1.proof.png

![head-led-turns-v1.proof.png](../assets/12/120db49191348b1c13a16a403a6cb9cbb05be569e44c134bd584ded80617b312.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/head-led-turns-v1.proof.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/head-led-turns-v1.proof.png)

### head-only-first-v1.png

![head-only-first-v1.png](../assets/60/609d2134773518eb43e8e3fadc1c0bb5e7b4a28a2496ecc0fee0d03d88cc1b84.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/head-only-first-v1.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/head-only-first-v1.png)

### head-only-first-v2.png

![head-only-first-v2.png](../assets/1c/1cdec860c09c5145f9a0419e18f844099c00b349d214c72b089820c8444d0007.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/head-only-first-v2.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/head-only-first-v2.png)

### joins-1-cells-v1.png

![joins-1-cells-v1.png](../assets/86/86a2a22095e7faff4ff52b64b3ea81bd0b978b007e4416d1dc785e72c963d51f.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/joins-1-cells-v1.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/joins-1-cells-v1.png)

### joins-10-cells-v1.png

![joins-10-cells-v1.png](../assets/af/afbbfb2f0f67b912290422af2c74b3e0bb3ab7950b2bbe3148d49bdcee9f90c8.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/joins-10-cells-v1.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/joins-10-cells-v1.png)

### joins-2-cells-v1.png

![joins-2-cells-v1.png](../assets/09/093226b21088de18bc4157599377754879dad2d05a9a751b67f794bfaa09940d.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/joins-2-cells-v1.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/joins-2-cells-v1.png)

### joins-3-cells-v1.png

![joins-3-cells-v1.png](../assets/3b/3b36f8baacc5782598abff250d53500608b4e5dd03fc564757846ebb6f797f01.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/joins-3-cells-v1.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/joins-3-cells-v1.png)

### joins-6-cells-v1.png

![joins-6-cells-v1.png](../assets/b6/b6d632327f5cfc3d81443abd7fd505edb23c1d34a60b50e4db7b686767b28178.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/joins-6-cells-v1.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/joins-6-cells-v1.png)

### matrix-1-cells-v1.png

![matrix-1-cells-v1.png](../assets/84/84795386a82fab0173bfb870aaba14865733512ed6f046086a23a958f31e9b9d.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-1-cells-v1.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-1-cells-v1.png)

### matrix-10-cells-v1.png

![matrix-10-cells-v1.png](../assets/38/387537db4f2876e5c4026b777f7f379f45fbffc68580d55de4f5ac236305ddd9.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-10-cells-v1.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-10-cells-v1.png)

### matrix-2-cells-v1.png

![matrix-2-cells-v1.png](../assets/8c/8c6f57f18a1e4e8d7cb2e46ff7a15b02927be9ba3924e2443815f7c02e03b90e.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-2-cells-v1.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-2-cells-v1.png)

### matrix-3-cells-v1.png

![matrix-3-cells-v1.png](../assets/37/374183f11265a7ed846fa8476216eaa008d65aa15db907f8a9728ee49e464368.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-3-cells-v1.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-3-cells-v1.png)

### matrix-6-cells-v1.png

![matrix-6-cells-v1.png](../assets/a5/a5b7d8ff84eb751170c4428e5f284d79e8c13d9840ae2be21c673b113c624317.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-6-cells-v1.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-6-cells-v1.png)

### frame-0000.png

![frame-0000.png](../assets/33/3311a5b2361066e193d6b61e62d75643eed35102ee73a41e1dfd41951f93e51f.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0000.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0000.png)

### frame-0001.png

![frame-0001.png](../assets/fd/fde8a0b853ed33b9e6172b53918fd4584d782000634258a7f152471fa3a9868f.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0001.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0001.png)

### frame-0002.png

![frame-0002.png](../assets/ea/eaa6ccecf2c3d3c5289cca5a688e09334c044e087dfadf483ae25adace55eb77.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0002.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0002.png)

### frame-0003.png

![frame-0003.png](../assets/a1/a1f8b3b6cddc56326a23265c3364131c41d1f48950cd7bb31b3a6299e5839282.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0003.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0003.png)

### frame-0004.png

![frame-0004.png](../assets/03/03b978ea84c03d4baba83e8d9a042bdf6550b2649196f385b36fc5cb6d5ac25a.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0004.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0004.png)

### frame-0005.png

![frame-0005.png](../assets/2c/2cef427459ba3510d0cb66d28b1ec2f4c2a06ac180f6ec3991415959e4327f95.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0005.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0005.png)

### frame-0006.png

![frame-0006.png](../assets/01/01ffd26a9ebc6ec1748dd7005c32ed04b7a0ada59fc6e9dff0755a619d77f047.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0006.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0006.png)

### frame-0007.png

![frame-0007.png](../assets/80/80c23692a0c214012a01c2d1ce8674dc437c572a89ce4a3fe2e49d3e73aea347.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0007.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0007.png)

### frame-0008.png

![frame-0008.png](../assets/7d/7d01b081a87c349aef51a893147a707e8d5963f071d02b117594a88aa828a09e.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0008.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0008.png)

### frame-0009.png

![frame-0009.png](../assets/7d/7d04dc52cc88dabab3662827115f9950acddfb87a6ba6dae2dbe2c0c5efc740e.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0009.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0009.png)

### frame-0010.png

![frame-0010.png](../assets/18/189a755d684e55ac512c46cf0d0864dddbc89c913de16269c9f2d251d7872dd2.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0010.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0010.png)

### frame-0011.png

![frame-0011.png](../assets/89/89c011e81b58bd875d34b730be35346e7cae7cd3c4e9e6b38e8b67b1b46ff97b.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0011.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0011.png)

### frame-0012.png

![frame-0012.png](../assets/99/995d763ca1fca9de298cb42a4600f4c5e6f87dc0cafce2338c50b81eef0fd704.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0012.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0012.png)

### frame-0013.png

![frame-0013.png](../assets/1d/1d05b0c538c8364dc1f1815d67d3d37acf69c93f932ac81f2bd302bda801e2f0.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0013.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0013.png)

### frame-0014.png

![frame-0014.png](../assets/7b/7b36afe912f74acacc8f8dffcdf58411aa67a7bfba1e2896dfdc9487e9d71c9d.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0014.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0014.png)

### frame-0015.png

![frame-0015.png](../assets/b8/b89586c7881e6cc3cc0641c979a2541fa79d7a54a9e5dc7702ee56280807bf41.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0015.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0015.png)

### frame-0016.png

![frame-0016.png](../assets/ef/ef1db22db175196523ae88057e55a45609f832810398d6dc15cc9a7b03797624.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0016.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0016.png)

### frame-0017.png

![frame-0017.png](../assets/0d/0d1ffb9224f4052ebe01ef3b87449e31da10b8d7db86cb0157ba33241d712920.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0017.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0017.png)

### frame-0018.png

![frame-0018.png](../assets/43/43470edc05016efc07182b9fa768466bdc86d754ce95b9546544d9842db92509.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0018.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0018.png)

### frame-0019.png

![frame-0019.png](../assets/c6/c602d145fde3f206f3042ef305eec9bc10dfb31dcb677b67f03c036c530421e9.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0019.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0019.png)

### frame-0020.png

![frame-0020.png](../assets/fe/fe47593b26d2c60e364924e22f202cd7b7efe6c3e20777c25a36e208491fc87e.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0020.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0020.png)

### frame-0021.png

![frame-0021.png](../assets/8e/8e5091684a21d5d9b19c14124ddd2c1877c8d996eedbe34e2735a16113432055.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0021.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0021.png)

### frame-0022.png

![frame-0022.png](../assets/72/72f2841439d81cfb528d611ad689e52728ddea38ee15fbb78451e9872ef34b5c.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0022.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0022.png)

### frame-0023.png

![frame-0023.png](../assets/2c/2cbb1766d207d4ce34e4bd244cd65408b67997ec43d0d60435071cffc64a3b9b.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0023.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0023.png)

### frame-0024.png

![frame-0024.png](../assets/77/77668a519a8b6e876180cee6c1a379c40803092f511c873adc0010d68467aaf1.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0024.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0024.png)

### frame-0025.png

![frame-0025.png](../assets/18/18c9f881d3b007941d1169815c3248bd2315eceaea67981f0c3c8a75b63c4236.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0025.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0025.png)

### frame-0026.png

![frame-0026.png](../assets/a6/a61da25a09306d4a7b0d67248317836143201de859344e6181094d7224675578.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0026.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0026.png)

### frame-0027.png

![frame-0027.png](../assets/e3/e334d01d2bbc3af3bcebde181bee4b29b1fc2b9d2ded08ca13a403468deaced2.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0027.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0027.png)

### frame-0028.png

![frame-0028.png](../assets/58/5830e96a7adc3937f4dc207345549a9d1fb0730ae50907ada3597d96ee798867.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0028.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0028.png)

### frame-0029.png

![frame-0029.png](../assets/dc/dcd6028c0991be608e7bede90ef14e8fd1d274c0513f24af4e78d79e45dd692f.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0029.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0029.png)

### frame-0030.png

![frame-0030.png](../assets/36/36dd81ed843b00e85a05941ce9daafe822b1c127fa3af5350f57583bcdd2dd83.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0030.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0030.png)

### frame-0031.png

![frame-0031.png](../assets/25/25aa91060566ac60415e9b018a27b694b5aad0d650c94fa90eacb4187b4b2308.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0031.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0031.png)

### frame-0032.png

![frame-0032.png](../assets/51/51d7753a265cb966d3e8dc2dd4710ab0444f6d78f3fc8498d80ae72f42e468ca.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0032.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0032.png)

### frame-0033.png

![frame-0033.png](../assets/3e/3e2140b5890bfb89aa8ac7855587320b55d2f234d84a184346ee5da7e18102f3.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0033.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0033.png)

### frame-0034.png

![frame-0034.png](../assets/ef/ef0c8e920921748790c37c83467ec2531b7982f476e6740aa4e6305d8546d4e3.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0034.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0034.png)

### frame-0035.png

![frame-0035.png](../assets/5f/5f30de21ecdb30d23f923fbf71e5c80d3d21b6c31f3ca7e5a801c06eef1d1215.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0035.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0035.png)

### frame-0036.png

![frame-0036.png](../assets/aa/aad1c87b228f8d05459721bb4f0b82e05a2cf7d9f90dfa23ce1325a844bbd44b.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0036.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0036.png)

### frame-0037.png

![frame-0037.png](../assets/b8/b8d58f720ed1f6e609cdac5315b1dd9c82f9c44536615fd7101c8b0ac199900b.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0037.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0037.png)

### frame-0038.png

![frame-0038.png](../assets/65/658da1c6cec9e6b9ced8ea6f3c2476a213ebdbc2007b7ed0e71f7da90461c5b9.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0038.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0038.png)

### frame-0039.png

![frame-0039.png](../assets/53/53d5b5c96dc2abef66e157f1b46f90ceea1a2574c06de88c758f7e1b1c03ed26.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0039.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0039.png)

### frame-0040.png

![frame-0040.png](../assets/0d/0d40d475792fb4bd5bfa86c14ae81d7c4d675b33358f3253b07d8e830022558d.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0040.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0040.png)

### frame-0041.png

![frame-0041.png](../assets/a0/a0efad5676fc39201139442839d8a08b0c9dad0e1197d390e3aeceaf63e88d8b.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0041.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0041.png)

### frame-0042.png

![frame-0042.png](../assets/48/48f4d1696e5e8030a8a2e8cf612bdc2c1adae5a5cffe693e619db2ff5b5edb82.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0042.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0042.png)

### frame-0043.png

![frame-0043.png](../assets/ad/ade8d5154605c2cb3ac8c8438ad3fca7b651bfa4c7d1b9750ccae5a7a9c67f62.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0043.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0043.png)

### frame-0044.png

![frame-0044.png](../assets/27/272a7d56542bd70d34d342091f60e496c21141d96ee49cc987df5604c058ba35.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0044.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0044.png)

### frame-0045.png

![frame-0045.png](../assets/c4/c4aade398aa6ca2e8e6263385b14b04b298eed01d466f6be651590206bfc3842.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0045.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0045.png)

### frame-0046.png

![frame-0046.png](../assets/02/025afb7d7313b2be928bd6892f80a6a4078655ab40ec34db28c4e1f5d269b9b2.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0046.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0046.png)

### frame-0047.png

![frame-0047.png](../assets/e8/e8c1550c86b06f136520639673842b694def13260958e46a5b034a2aa556a9ff.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0047.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0047.png)

### frame-0048.png

![frame-0048.png](../assets/a5/a5a15f4326c88f89c78b7dc2c731f082a5a1a1b0aff1c2cb469799ad0bebb379.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0048.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0048.png)

### frame-0049.png

![frame-0049.png](../assets/89/89bd3cd5d7feafbb7fe2b88a368f3dd6a1b9f5fb1b1073eba298f79a12e5c732.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0049.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0049.png)

### frame-0050.png

![frame-0050.png](../assets/ef/ef632cd83fb2256f99d08f3bc18d93f04c77c8d0a544ebe295a0b627a9171da2.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0050.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0050.png)

### frame-0051.png

![frame-0051.png](../assets/0b/0b663469b56bcd8bd9dade01d069121aca9df68337d269f48be095c759bd822b.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0051.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0051.png)

### frame-0052.png

![frame-0052.png](../assets/d5/d50023ee60aa1d1d1f8aec76d34763b284efec8a9dea1c79754ba6241b8b744a.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0052.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0052.png)

### frame-0053.png

![frame-0053.png](../assets/5f/5f9a6f2ae78f2f6b84443151df3dd678bade26108460a758628ab6ab00e2e136.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0053.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0053.png)

### frame-0054.png

![frame-0054.png](../assets/55/5533a91bfb303910a9e7c462742af226a77f4a058d499112c8612fe84fb13f74.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0054.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0054.png)

### frame-0055.png

![frame-0055.png](../assets/49/49147e2fbee427d7edc7782aebf0eea8e4f61cfdc6b98a3b7ed2009756e0bbef.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0055.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0055.png)

### frame-0056.png

![frame-0056.png](../assets/49/49d197389f23771bad77e96af06caa1042ca41d47cf2a3a36cb5c25082d3c4a1.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0056.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0056.png)

### frame-0057.png

![frame-0057.png](../assets/c8/c818d4de394236910591e8953655ca818157fc03cd5496abf7620d4f7207d071.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0057.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0057.png)

### frame-0058.png

![frame-0058.png](../assets/5e/5e3e9a1ef87b992d0cf5e5271476ee91e028948c9d443d41de456cae4a1d7359.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0058.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0058.png)

### frame-0059.png

![frame-0059.png](../assets/be/beb8ed16846811fa33f7593a7bacff1bf9ba4989d254b7f9457191825e52aee7.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0059.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0059.png)

### frame-0060.png

![frame-0060.png](../assets/9f/9f9ba1d4c8096dd6a1dc54cf7f455b75edcf7eab6ec8c57655c4b3557bc9be1d.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0060.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0060.png)

### frame-0061.png

![frame-0061.png](../assets/4e/4e48e7945e3611923a306bebfe00c140db823f4eb9ce9f0abb2c6a3d82498e90.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0061.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0061.png)

### frame-0062.png

![frame-0062.png](../assets/a9/a9f91267c74d16fb9aa5bc2d0fc36e47d8d7484649bf15796d94bfa0f2f83fea.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0062.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0062.png)

### frame-0063.png

![frame-0063.png](../assets/6e/6eaedaddb72e759a42b824cb55fc4ac320f19df0612c754fe17726ceedad9bc9.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0063.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0063.png)

### frame-0064.png

![frame-0064.png](../assets/85/85587677a5d0a19b0cf52b9fb3129805275d7a338548b4ad15df0700cdf9651d.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0064.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0064.png)

### frame-0065.png

![frame-0065.png](../assets/8f/8f45b69ebecb50251461c13cb3d747254ef7194da7ef056ed91f9e3f91e10873.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0065.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0065.png)

### frame-0066.png

![frame-0066.png](../assets/7a/7a5e5dfadabe7b83f74283fad0898d49cde205145c907ee7e3e6ef443c86e088.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0066.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0066.png)

### frame-0067.png

![frame-0067.png](../assets/19/1951390033a9fd532169c79d9c8065765533df5d036439a9dbc8911c4fbda5b9.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0067.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0067.png)

### frame-0068.png

![frame-0068.png](../assets/7e/7ec85b77a9fa722b834a0858b25d1d93c8f0fabcbffbaef84035abdbb20a84ec.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0068.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0068.png)

### frame-0069.png

![frame-0069.png](../assets/50/50ff2566e256d2d447318a0c8ba23b1f5c7aef628eb3f46b0138828bed9001e5.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0069.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0069.png)

### frame-0070.png

![frame-0070.png](../assets/52/5238227a3fd8368b156bc8a0fb84d6ba5cab05bbc4f02f95682f76c8d096bc85.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0070.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0070.png)

### frame-0071.png

![frame-0071.png](../assets/3b/3bca546deb3a1a9a2d361689a9a320d97871443be95e9b5f9ea8c0817c78eab4.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0071.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0071.png)

### frame-0072.png

![frame-0072.png](../assets/ac/acd16c0c3e3cd3f3924a25779199de4c0315560c4440cb6f5a30cf7134ee3f9d.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0072.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0072.png)

### frame-0073.png

![frame-0073.png](../assets/08/08f385b308667215d599de5803a4b5c673e5895fc33bde026e83c51e08e4e899.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0073.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0073.png)

### frame-0074.png

![frame-0074.png](../assets/54/544c7d2ed445221e6f0db1fc3ec84ec575d0abdc0048adfe98c65859e7998a6f.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0074.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0074.png)

### frame-0075.png

![frame-0075.png](../assets/2a/2ad60d18cf9cbedb70ba602eb9237abf15548f59d9d6bb9dc634643e08a548bd.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0075.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0075.png)

### frame-0076.png

![frame-0076.png](../assets/27/27b227a774c001b7f933103971057df709ee24231d01ac8e968b0e5d045cbaf9.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0076.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0076.png)

### frame-0077.png

![frame-0077.png](../assets/f8/f8aec0763e131b6ceb3403add47f3e34621f510d22742e58a587da05dfdfaddb.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0077.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0077.png)

### frame-0078.png

![frame-0078.png](../assets/12/120f3989006818bbb941fc64020d2a594de27bb631ef2f832df908eafbe64b09.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0078.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0078.png)

### frame-0079.png

![frame-0079.png](../assets/1e/1e2b5cbb1ec8ca6352ccaa6e4bedaaafb1bedaf8305ac27664477ccc1908309d.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0079.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0079.png)

### frame-0080.png

![frame-0080.png](../assets/b8/b8f931cc9b9dab1c0eae726860e1fd7cb3ee662f8d88f34b1af19a90c19db41a.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0080.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0080.png)

### frame-0081.png

![frame-0081.png](../assets/11/11eb43ddc776e8a62fdeb28d6c70975bd6af257960b12279347c589de32fe556.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0081.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0081.png)

### frame-0082.png

![frame-0082.png](../assets/73/73ab8e8ae35fd7d5d02fca2133e066893114c49a36ee92dc1d6741da44800476.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0082.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0082.png)

### frame-0083.png

![frame-0083.png](../assets/c3/c3972b341972980c963464c89e6c03fd39885de0ddcc6fd4941e73ca6637249c.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0083.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0083.png)

### frame-0084.png

![frame-0084.png](../assets/f5/f55fa2a91e771b9589cb422bbcbbb5f980515d75c3781a96dfb0f880532a887d.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0084.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0084.png)

### frame-0085.png

![frame-0085.png](../assets/f1/f17dd5e2133f562483779532d005dd610d9bb91ce8f7bbeaf8e5a46c1184645a.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0085.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0085.png)

### frame-0086.png

![frame-0086.png](../assets/28/28f9be4a2b0b2c67f703877d7bca9239dbe9e49b8a68a478c9811d5d8853c284.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0086.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0086.png)

### frame-0087.png

![frame-0087.png](../assets/42/42c4d341b05818b022b102d39ff251ede1df87c6d61a0835c16f6b03ca90d04a.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0087.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0087.png)

### frame-0088.png

![frame-0088.png](../assets/f7/f748600d3e6b5310669c81a364f2bd1d41691be34d4677cdb13cf68f10d4d081.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0088.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0088.png)

### frame-0089.png

![frame-0089.png](../assets/f3/f398e9a4553df630c2a4f4b247d28183f64d5519b1cb5067b7e5cda1b3357ad8.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0089.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0089.png)

### frame-0090.png

![frame-0090.png](../assets/92/9251c0b4c9e3f684daa8b233c2ab7fb6a7fb5302456fbe427c0ff625476f10a0.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0090.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0090.png)

### frame-0091.png

![frame-0091.png](../assets/1f/1fb8fe87917561e3f97230084d3df965e8d2ac00e37c92c73804a363e9c799a0.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0091.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0091.png)

### frame-0092.png

![frame-0092.png](../assets/c2/c2cddedd652dd5b66090711b3fb20ed0aa78cdd03c3cfddbcea307eec3dd1c8a.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0092.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0092.png)

### frame-0093.png

![frame-0093.png](../assets/88/88687a2449cb1b08549e9ad9a15c01a4fcadcdcb8d868b62f9e54b55b8ca6004.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0093.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0093.png)

### frame-0094.png

![frame-0094.png](../assets/00/00fbc12e9be23356690838cbb289097e80550168e9ed287d7c9cf50395f1cbc7.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0094.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0094.png)

### frame-0095.png

![frame-0095.png](../assets/a9/a950d0fe628d04fa5f660b1345caae21a941f0a4c3404dd076518d35f786e1e2.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0095.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0095.png)

### frame-0096.png

![frame-0096.png](../assets/52/52d9517a0aa7af8c22e8c0fb58b28e438d1daf8015e36426b327a7f579762c20.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0096.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0096.png)

### frame-0097.png

![frame-0097.png](../assets/f4/f4af81801c8422033f47d51fb567683891d12e5288552b67c03f5c115184132b.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0097.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0097.png)

### frame-0098.png

![frame-0098.png](../assets/df/dfc3c2e7febff78cdb5ed0771b145bd4b8624d586590f92e45feb80c4f01baac.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0098.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0098.png)

### frame-0099.png

![frame-0099.png](../assets/5b/5bc651f837adaa637957d4c62e0f3afad3bd7f4ea36c6b981fc3d68c61cd8f2e.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0099.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0099.png)

### frame-0100.png

![frame-0100.png](../assets/16/16ef70c9def11a71dd3d54abc4f1dc34536e36cbc6238d327cff2eb363d2733d.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0100.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0100.png)

### frame-0101.png

![frame-0101.png](../assets/bd/bd8c5ca0cccef38b0a3f572df42757843fc7337c3521fd2c651a29a97e09be6e.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0101.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0101.png)

### frame-0102.png

![frame-0102.png](../assets/bf/bf6c296bde7d650cc1d89879d2c9e783edcce30b77efb5ed55ea50935627d681.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0102.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0102.png)

### frame-0103.png

![frame-0103.png](../assets/11/116d3495da65317dcb6ddbe2a7f6ec7cf808935f47eb16a4c7b8154483e4a17c.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0103.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0103.png)

### frame-0104.png

![frame-0104.png](../assets/c9/c93a12e2261304913f48d435f9a4407321c4e03706ccaf01f2cfd06ff35f42de.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0104.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0104.png)

### frame-0105.png

![frame-0105.png](../assets/70/7082cdf22105192cc360cade957ca9395648cb52121bcd62b4b854f4422b2b27.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0105.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0105.png)

### frame-0106.png

![frame-0106.png](../assets/93/93b6e44d072c42f46b2fef091d8480c890846980aa1b5657d9cf36c25ec8ae63.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0106.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0106.png)

### frame-0107.png

![frame-0107.png](../assets/5b/5b17efd8ec13c9d2c01e8cbd05ac4d62fc714b22dffab8143255aa2829d4e348.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0107.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0107.png)

### frame-0108.png

![frame-0108.png](../assets/c9/c9d796e93a621447443de69e49d59ec1b6940287c3124ab696f6a709c3eb628c.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0108.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0108.png)

### frame-0109.png

![frame-0109.png](../assets/e7/e776901d7f70d2f716daf01cfd0012aa751050c81c8fbce577fceff6425a610b.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0109.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0109.png)

### frame-0110.png

![frame-0110.png](../assets/d3/d353d833d8590822a438373c7461330113fc8c5411952767e2ea3cf775f18168.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0110.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0110.png)

### frame-0111.png

![frame-0111.png](../assets/68/682a6cb1b5788b45a2d6755e2b7599553d9e1e263586b6ef39cff920c1b02017.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0111.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0111.png)

### frame-0112.png

![frame-0112.png](../assets/03/0330dbc2c13513244e520c0b24c856266b13ed8c2a7c9d0b62745b32e5b05beb.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0112.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0112.png)

### frame-0113.png

![frame-0113.png](../assets/48/483c5f3582c59dc029a298f8a2e34b26fe10f763def673e962413b37ef62fc3b.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0113.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0113.png)

### frame-0114.png

![frame-0114.png](../assets/77/7786c8e8494e2c7f9fb43570f639da2991e549356a39e51ab15b6386257651d0.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0114.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0114.png)

### frame-0115.png

![frame-0115.png](../assets/e3/e30143d00b8243142adc46563c06a20fc226e2eea92c741ee60d95566700bfe8.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0115.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0115.png)

### frame-0116.png

![frame-0116.png](../assets/da/dad8ea236a15cca2ce12d8df9dfb885e6fac29ee904c5e9b723bb9c86ecf07f4.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0116.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0116.png)

### frame-0117.png

![frame-0117.png](../assets/c5/c5b27ea016dfeab4f58ad175bb756155bb405ae7904fd8b0e862604357e2a190.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0117.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0117.png)

### frame-0118.png

![frame-0118.png](../assets/1b/1b7ea34efa39609e071df8358cefdcc5c0debac1c4b23297686d43316d5126a4.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0118.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0118.png)

### frame-0119.png

![frame-0119.png](../assets/a3/a3cc5a0cc8657fb5084b03c7c9be3f17d23bc066dd0a70de031ad5c1aec3521a.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0119.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0119.png)

### frame-0120.png

![frame-0120.png](../assets/4d/4d36de7eb5f5cd8315348ccf08e3468b59a5f23da0b9726bd6d577c1ec1f2b0e.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0120.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0120.png)

### frame-0121.png

![frame-0121.png](../assets/63/631c033ad694e6e371144615fd4a4c86b8e22250ff6d36a6db333f3d8a291d02.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0121.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0121.png)

### frame-0122.png

![frame-0122.png](../assets/e3/e3cd3fe4c874d049b63ca4058b8b74159a1f0d89a91b73b7b1f20bfae5248043.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0122.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0122.png)

### frame-0123.png

![frame-0123.png](../assets/a8/a8b4faef24be9b8b5fadafc4bd369de9cc287dd5e59def0b0e73df22ed455c50.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0123.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0123.png)

### frame-0124.png

![frame-0124.png](../assets/f4/f43606f4e17d62c4b1256c3eab0eb4e4430466e9fe0b2da9246abd2968a2e75b.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0124.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0124.png)

### frame-0125.png

![frame-0125.png](../assets/88/883abc70c6478349c5628fbe19a75e192076e69b653f0da8c1f3310d731998cb.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0125.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0125.png)

### frame-0126.png

![frame-0126.png](../assets/1c/1c7c6f5226cf0b29f3cd46ff96420bb528a0616835d92f7849b17137070c015a.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0126.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0126.png)

### frame-0127.png

![frame-0127.png](../assets/31/31b5740a75931175d8efb3f82539ee5a08feda09d1169ba88697a099faddc4d9.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0127.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0127.png)

### frame-0128.png

![frame-0128.png](../assets/9c/9c19a41c9bc6a4f86088dae9896a24af205b2edffc057de2f287afce69ee15bd.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0128.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0128.png)

### frame-0129.png

![frame-0129.png](../assets/fb/fb57f965cdf924a513cdd75e066cd9dfc3f96303187f0e8e62cee16f36637473.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0129.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0129.png)

### frame-0130.png

![frame-0130.png](../assets/d7/d7579eecc3527e500fa4157ac009fef5e0398ef0e4891c5b5b7e576578a3ac6f.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0130.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0130.png)

### frame-0131.png

![frame-0131.png](../assets/97/97833967b2334a68d39d47b645c0b6084bd9064cd030a013f1713ff08ef33f86.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0131.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0131.png)

### frame-0132.png

![frame-0132.png](../assets/c4/c4bd9912bd23de267d934372305a71c7fa0315cc5eff791a934705d3ccf33e5b.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0132.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0132.png)

### frame-0133.png

![frame-0133.png](../assets/bc/bca32fba8c605737c51d84db4093045e736d468d6236322193d8a6c8724f9d81.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0133.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0133.png)

### frame-0134.png

![frame-0134.png](../assets/53/53f29c006ba491fb003ad54339baa0a77c9cc1b923ede1c626a669545baa3807.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0134.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0134.png)

### frame-0135.png

![frame-0135.png](../assets/4d/4d5f974252670dad11d03983079eec3f9cb48ae0dfcc3445cf5a9411d48486a1.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0135.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0135.png)

### frame-0136.png

![frame-0136.png](../assets/fb/fb690237fccbc6dd95a13ccf01f6606f9c17cc1d38ffe3f1f9c0fc06515dc9ae.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0136.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0136.png)

### frame-0137.png

![frame-0137.png](../assets/f5/f5d1b9ec218dd9ad94cded10dc5f7c31da95930dc6f2b9ea7e3ec206c3cb9b7c.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0137.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0137.png)

### frame-0138.png

![frame-0138.png](../assets/19/192d2806066577759733a50f2a9c8daa4a8ac1ab3948d18bec0e44e7c1cd130e.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0138.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0138.png)

### frame-0139.png

![frame-0139.png](../assets/7d/7da346bd57467d0be2b43e697c51283db97865b323767d76aba49fab919ad581.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0139.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0139.png)

### frame-0140.png

![frame-0140.png](../assets/fd/fdcdea44eb0f767f27112f602d070a122be7f6bf5e17b58132ec8d45bc7f38a8.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0140.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0140.png)

### frame-0141.png

![frame-0141.png](../assets/21/21d7c8fe2041d34fb3d74c4afe270c64d4e1d9428d61f69ac7eba9ba2e1946df.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0141.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0141.png)

### frame-0142.png

![frame-0142.png](../assets/db/db91bf66916cc8fcdfdcf475babee4acaefa9973a8bc7ddd828b7d2aba085c9d.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0142.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0142.png)

### frame-0143.png

![frame-0143.png](../assets/23/2318b967935d2363779d23f4603e9ab47003c6ef687a7d729fd293eb3744f30d.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0143.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0143.png)

### frame-0144.png

![frame-0144.png](../assets/e8/e81ab0e464032ced08e26aaf4bc62214d46b5138bea4b92290ae2d3fe29c6783.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0144.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0144.png)

### frame-0145.png

![frame-0145.png](../assets/56/56ea1ac149874f4bd8c04ab33c528074e17f64bbf69db1a9630360589f3a6e30.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0145.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0145.png)

### frame-0146.png

![frame-0146.png](../assets/4e/4e925fb042145bb88b4c0973941d0f4c355e0258e0a08ddab760e28021821b19.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0146.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0146.png)

### frame-0147.png

![frame-0147.png](../assets/36/36327ddaa6f7504c3680debf9c79176366bd4e3c9186162d3348c5ff2ff37289.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0147.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0147.png)

### frame-0148.png

![frame-0148.png](../assets/0c/0cd63423a2bca2d4ef7af9cd45b0dfd136c66a07c25f1e849aa75db17b95e87f.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0148.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0148.png)

### frame-0149.png

![frame-0149.png](../assets/32/325538ef0cb845923b9c21dc6d10b28c502bfd337fac47f64a583b2f3ada88bb.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0149.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0149.png)

### frame-0150.png

![frame-0150.png](../assets/85/855c4804536d3cbeb5eede350de7f1254542cf5cc584b86f98136246d5b3f7ef.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0150.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0150.png)

### frame-0151.png

![frame-0151.png](../assets/56/56e8eabac916945e01130c7aa32905d9d83d2c83bdd83f0ea8705632bbd54ddf.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0151.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0151.png)

### frame-0152.png

![frame-0152.png](../assets/a7/a77077fbcfbd04aa0d575fa10263eb90a5c19f597584ba0789e50a3093f071f5.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0152.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0152.png)

### frame-0153.png

![frame-0153.png](../assets/4a/4a56718d0a70aac9902f14d7d1bb57844a9b043fd57fe54ec624dac63d7c5c9f.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0153.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0153.png)

### frame-0154.png

![frame-0154.png](../assets/57/5791849766e65456fef95ba186317f38ea122bed30a292cac8aa0c1e146cd88a.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0154.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0154.png)

### frame-0155.png

![frame-0155.png](../assets/52/525726743288c2a8dcdd2f45d8c2091f196df1318e691afc1bf129ac2aa5013f.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0155.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0155.png)

### frame-0156.png

![frame-0156.png](../assets/a1/a16adfa74efdf77bc35b83b4b6dafd919a414db8da12abf1f4e8a374529a0a28.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0156.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0156.png)

### frame-0157.png

![frame-0157.png](../assets/dd/dd9ae6d7f3dd835282b9991920e47f73b0bd57e63c0631d51f2d6a6a05d61ab2.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0157.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0157.png)

### frame-0158.png

![frame-0158.png](../assets/d5/d54cf04013b9aae8e9911e1cc5b0879bcb374fb2fc446fb75e2b6e12ef956618.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0158.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0158.png)

### frame-0159.png

![frame-0159.png](../assets/20/20da0045b695954efb4976be8555db7775b4b13d819a3c69000f919cd54db946.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0159.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0159.png)

### frame-0160.png

![frame-0160.png](../assets/72/7285502554dd16ab96c7eb3c27e6bd725988e20e7a42dcaa5887a1acc372068b.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0160.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0160.png)

### frame-0161.png

![frame-0161.png](../assets/34/34073f62869ebb4249584d566dc15b51049644da779338747f548b63c49871a7.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0161.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0161.png)

### frame-0162.png

![frame-0162.png](../assets/59/59151151926f89232420d2364f4bd594fb2bcc9675faa58eb3fdae0dddfe7b44.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0162.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0162.png)

### frame-0163.png

![frame-0163.png](../assets/49/49d09036c6d34b77013e2c7821cdb9d7cb3006934b6eced3dd342330a03efeb0.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0163.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0163.png)

### frame-0164.png

![frame-0164.png](../assets/33/336c1959fc39272523f47b5c3c6529d42d776fb29df5c8951e781c5506bc016f.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0164.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0164.png)

### frame-0165.png

![frame-0165.png](../assets/6e/6e5110bdd6727fcc266fd1033869e34c167b8046b3a45e3fb8c92a6710146fea.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0165.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0165.png)

### frame-0166.png

![frame-0166.png](../assets/46/46d7f36258a69b84195dfe6afe12b4e59d737e357369764ca2e4b71272e3b98b.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0166.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0166.png)

### frame-0167.png

![frame-0167.png](../assets/b4/b4a8016743e0ebe3e37a2a2bbb08069d457db251809b330c22e92a3d81b38473.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0167.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0167.png)

### frame-0168.png

![frame-0168.png](../assets/21/21a32164268dbd66b2672de550bd8b94be98c31d534c5ad984d1ced8382727ba.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0168.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0168.png)

### frame-0169.png

![frame-0169.png](../assets/df/dfa415d0ea3f6c49465e3db172f856bc3bd847e1f289149377e8d64570212733.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0169.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0169.png)

### frame-0170.png

![frame-0170.png](../assets/00/00f7abe4c6ca600b644ab2d1c2fd126c869de9781aee44b199f92eee8ea4882a.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0170.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0170.png)

### frame-0171.png

![frame-0171.png](../assets/06/063a7354b94d100c5fa818e9da84ea9019f6fef1f61bc5f0fe74ff6bcd36049a.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0171.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0171.png)

### frame-0172.png

![frame-0172.png](../assets/6b/6b23fea7557ae816b6bd55813a84f6ba4c90bb1d5f098c9085ac2d1878ad4146.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0172.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0172.png)

### frame-0173.png

![frame-0173.png](../assets/b1/b1ec4c7772b44a52b1f73639dbc6acf090c613b40e5b3fdacadf849d3b6f1877.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0173.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0173.png)

### frame-0174.png

![frame-0174.png](../assets/6f/6f0735ce3a99a595c6451d7da2e3c92fc87af2699b511f9c008d8d35e9933bb0.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0174.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0174.png)

### frame-0175.png

![frame-0175.png](../assets/cb/cb03f145790e0524907cee141b5f32e123bd6a50efff3252461804a917f3a6db.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0175.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0175.png)

### frame-0176.png

![frame-0176.png](../assets/c8/c8ca72c6430ef4163bb222af3445695fec2d6ccf6508e2d19b745e7f9bc41dfd.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0176.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0176.png)

### frame-0177.png

![frame-0177.png](../assets/66/665ba3ee997f5174adbfd10f59cf93a3e2a2569b42163de02dd2e69759cb2e92.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0177.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0177.png)

### frame-0178.png

![frame-0178.png](../assets/1e/1edcd7eaf6a574a0cb746a9cfebea4a7bac9bfcd0ecb244c2e243d375787f159.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0178.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0178.png)

### frame-0179.png

![frame-0179.png](../assets/09/09f7f56b19204c05fc339b8e90017d9d5a9af32df044737e7326a537f376add2.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0179.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/matrix-frames-v1/frame-0179.png)

### turn-boundaries-compact_u-v1.png

![turn-boundaries-compact_u-v1.png](../assets/5e/5e0517151b9d5ac472b532c9c8c99e397be0a72f99dc3b04fa6f4925b18057f5.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/turn-boundaries-compact_u-v1.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/turn-boundaries-compact_u-v1.png)

### turn-boundaries-double_left-v1.png

![turn-boundaries-double_left-v1.png](../assets/62/62478ab50a4af0959f58a75c1e47ac7030ae620b38dd1509a0948d4249f7a63c.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/turn-boundaries-double_left-v1.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/turn-boundaries-double_left-v1.png)

### turn-boundaries-double_right-v1.png

![turn-boundaries-double_right-v1.png](../assets/d1/d1814cc4ab7ab323aba481b9a16f8c43d69464c712ef93b28b680e41daf45dc6.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/turn-boundaries-double_right-v1.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/turn-boundaries-double_right-v1.png)

### turn-boundaries-tight_s-v1.png

![turn-boundaries-tight_s-v1.png](../assets/bc/bcddb23b22ee1aba48469754da10b45e5574174cbb750ab7f057fe59701387a3.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/turn-boundaries-tight_s-v1.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/turn-boundaries-tight_s-v1.png)

### workshop-guides-v1.png

![workshop-guides-v1.png](../assets/cd/cda467653582eafb500be29bb3802629175dd605825d60184f5af938cfe839be.png)

Live source: [versions/epsilon/art/previews/round-43-charlie-head-led/workshop-guides-v1.png](../../versions/epsilon/art/previews/round-43-charlie-head-led/workshop-guides-v1.png)

## Sources, prompts and reports

- [ART-DIRECTION.md](../assets/22/22c833a5da5866f4f8751476ff194b981178ee0b056eaa41fcef83895bb0d6cc.md.txt) — [versions/epsilon/ART-DIRECTION.md](../../versions/epsilon/ART-DIRECTION.md)
- [COORDINATION.md](../assets/82/828784f0f43be61be23066df22c6bb39310592e9ac4d4923809cf97c902454dd.md.txt) — [versions/epsilon/COORDINATION.md](../../versions/epsilon/COORDINATION.md)
- [PLAN.md](../assets/9f/9fec4712c83673fcfa36133dc21600b2216f4b47a299c41dbb0989d3209928fb.md.txt) — [versions/epsilon/PLAN.md](../../versions/epsilon/PLAN.md)
- [PRODUCTION.md](../assets/f6/f690d20986d6ddfb4f32b27d34abd19c038ef8b198af2e3ae5eb411203da28c4.md.txt) — [versions/epsilon/PRODUCTION.md](../../versions/epsilon/PRODUCTION.md)
- [README.md](../assets/12/123fae2face44a81c6254595a753c9e798dd5cb6c5c5d771ea1a95364a32afb6.md.txt) — [versions/epsilon/README.md](../../versions/epsilon/README.md)
- [manifest.json](../assets/67/67bc46c1502515398aa3dc4546178ce486a3d95962d657fa0a65cb73bb96b7c1.json) — [versions/epsilon/art/exports/snake-rig-v7/manifest.json](../../versions/epsilon/art/exports/snake-rig-v7/manifest.json)
- [README.md](../assets/49/493a275060cb6cc877ad8b5fa9fcdec8666b4fbcae5c07a4c3078d6c102dcd77.md.txt) — [versions/epsilon/art/previews/round-43-charlie-head-led/README.md](../../versions/epsilon/art/previews/round-43-charlie-head-led/README.md)
- [test_sprite_lab.txt](../assets/9b/9bab3966bde79cfdc436fc1caada9081a29d29e9d0b43891e35780f3cbd05a23.txt) — [versions/epsilon/art/previews/round-43-charlie-head-led/engine-checks-v1/test_sprite_lab.txt](../../versions/epsilon/art/previews/round-43-charlie-head-led/engine-checks-v1/test_sprite_lab.txt) · [versions/epsilon/art/previews/round-43-charlie-head-led/suites-v1.txt](../../versions/epsilon/art/previews/round-43-charlie-head-led/suites-v1.txt)
- [test_arena_motion_path.txt](../assets/c4/c49e88a9bcb66f77985db83baa213241a84029bb83da7814ec60d56b175a5a63.txt) — [versions/epsilon/art/previews/round-43-charlie-head-led/engine-checks-v2/test_arena_motion_path.txt](../../versions/epsilon/art/previews/round-43-charlie-head-led/engine-checks-v2/test_arena_motion_path.txt)
- [test_arena_motion_review.txt](../assets/31/311f20b3f2f4469a5a1de172373e35e3c630337462eea76d85ee7835c12264bb.txt) — [versions/epsilon/art/previews/round-43-charlie-head-led/engine-checks-v2/test_arena_motion_review.txt](../../versions/epsilon/art/previews/round-43-charlie-head-led/engine-checks-v2/test_arena_motion_review.txt)
- [test_arena_review.txt](../assets/35/35a6984de70f867f2f973ed53a14c50a65568e3f772467a58a994b01c6ef55c3.txt) — [versions/epsilon/art/previews/round-43-charlie-head-led/engine-checks-v2/test_arena_review.txt](../../versions/epsilon/art/previews/round-43-charlie-head-led/engine-checks-v2/test_arena_review.txt)
- [test_arena_review_v2.txt](../assets/8e/8e410de1d65a5bad5c0f5a0a16566d009c3ca3ca694ac2f7df34ebb1f223c0c6.txt) — [versions/epsilon/art/previews/round-43-charlie-head-led/engine-checks-v2/test_arena_review_v2.txt](../../versions/epsilon/art/previews/round-43-charlie-head-led/engine-checks-v2/test_arena_review_v2.txt)
- [test_arena_review_v3.txt](../assets/62/624d3135422b9e3e2866137d248c93558f0acf7bc1ada38f47786c4f73b4e575.txt) — [versions/epsilon/art/previews/round-43-charlie-head-led/engine-checks-v2/test_arena_review_v3.txt](../../versions/epsilon/art/previews/round-43-charlie-head-led/engine-checks-v2/test_arena_review_v3.txt)
- [test_arena_review_v4.txt](../assets/62/628efa7d4940acbacf40ceaeb51a1832f8cc18a5c7412d7125271d32390ddcc0.txt) — [versions/epsilon/art/previews/round-43-charlie-head-led/engine-checks-v2/test_arena_review_v4.txt](../../versions/epsilon/art/previews/round-43-charlie-head-led/engine-checks-v2/test_arena_review_v4.txt)
- [test_coordinated_head.txt](../assets/d0/d0c6fa0eab7a93fadc6f47e1e13335c8f13ec6f13d8242573c07f07da612171d.txt) — [versions/epsilon/art/previews/round-43-charlie-head-led/engine-checks-v2/test_coordinated_head.txt](../../versions/epsilon/art/previews/round-43-charlie-head-led/engine-checks-v2/test_coordinated_head.txt)
- [test_coordination.txt](../assets/a2/a29ebc363729add0198ce6c6dc42dddc599047810e0d819d6368df41fb36a6ba.txt) — [versions/epsilon/art/previews/round-43-charlie-head-led/engine-checks-v2/test_coordination.txt](../../versions/epsilon/art/previews/round-43-charlie-head-led/engine-checks-v2/test_coordination.txt)
- [test_directional_review.txt](../assets/a8/a8ef85d46c878b40e335cfd9929e971c7d3e3e625fe8ce8a6188272b84b28f25.txt) — [versions/epsilon/art/previews/round-43-charlie-head-led/engine-checks-v2/test_directional_review.txt](../../versions/epsilon/art/previews/round-43-charlie-head-led/engine-checks-v2/test_directional_review.txt)
- [test_food_library.txt](../assets/d8/d84356254ff306d4cde4e39ddeed9b12a1ba84625609eb4bb709002461f188ce.txt) — [versions/epsilon/art/previews/round-43-charlie-head-led/engine-checks-v2/test_food_library.txt](../../versions/epsilon/art/previews/round-43-charlie-head-led/engine-checks-v2/test_food_library.txt)
- [test_neck_shoulder.txt](../assets/13/1312635322fb52d476387538d87200321458923b4e06e40ef7a25ed094dc4edf.txt) — [versions/epsilon/art/previews/round-43-charlie-head-led/engine-checks-v2/test_neck_shoulder.txt](../../versions/epsilon/art/previews/round-43-charlie-head-led/engine-checks-v2/test_neck_shoulder.txt)
- [test_reference_scene.txt](../assets/b9/b988b1a336c002997620a157fa42a836795093c02249afa16466073582210c2d.txt) — [versions/epsilon/art/previews/round-43-charlie-head-led/engine-checks-v2/test_reference_scene.txt](../../versions/epsilon/art/previews/round-43-charlie-head-led/engine-checks-v2/test_reference_scene.txt)
- [test_snake_approved_head.txt](../assets/40/40d029a4a9a1123cf3fc21c41a2f180b13ebb45e70d5c17252aa353fb2eacc39.txt) — [versions/epsilon/art/previews/round-43-charlie-head-led/engine-checks-v2/test_snake_approved_head.txt](../../versions/epsilon/art/previews/round-43-charlie-head-led/engine-checks-v2/test_snake_approved_head.txt)
- [test_snake_motion_path.txt](../assets/a9/a9257f5ba0649100daf751eda446440d0ac1a1e4bbb08b9927c48aa7756bbbc4.txt) — [versions/epsilon/art/previews/round-43-charlie-head-led/engine-checks-v2/test_snake_motion_path.txt](../../versions/epsilon/art/previews/round-43-charlie-head-led/engine-checks-v2/test_snake_motion_path.txt)
- [test_snake_rig.txt](../assets/14/145fdd6c65277be71cfdc2b0f906422e41e367bab1d44f8df0be154af1abe1ba.txt) — [versions/epsilon/art/previews/round-43-charlie-head-led/engine-checks-v2/test_snake_rig.txt](../../versions/epsilon/art/previews/round-43-charlie-head-led/engine-checks-v2/test_snake_rig.txt)
- [test_snake_skin_cloth.txt](../assets/5e/5e8e6c3b13420aa9c794605d93eee524abed014feb36cf455c3e9369c0a2d5b8.txt) — [versions/epsilon/art/previews/round-43-charlie-head-led/engine-checks-v2/test_snake_skin_cloth.txt](../../versions/epsilon/art/previews/round-43-charlie-head-led/engine-checks-v2/test_snake_skin_cloth.txt)
- [test_sprite_lab.txt](../assets/2f/2faf86b7b1ffe3beddd5f27d7e572921a0894fa58aba2791de1acdd2b110f06e.txt) — [versions/epsilon/art/previews/round-43-charlie-head-led/engine-checks-v2/test_sprite_lab.txt](../../versions/epsilon/art/previews/round-43-charlie-head-led/engine-checks-v2/test_sprite_lab.txt)
- [test_web_review.txt](../assets/1f/1f49c00449e5b62618b2628554f858bad567da9e9b5073d1e598d8de73b83844.txt) — [versions/epsilon/art/previews/round-43-charlie-head-led/engine-checks-v2/test_web_review.txt](../../versions/epsilon/art/previews/round-43-charlie-head-led/engine-checks-v2/test_web_review.txt)
- [frame-archive-v1.json](../assets/45/4511e223e35673e26671e9745ff367df11f336d3b21042ec54b2aa82bce01fcb.json) — [versions/epsilon/art/previews/round-43-charlie-head-led/frame-archive-v1.json](../../versions/epsilon/art/previews/round-43-charlie-head-led/frame-archive-v1.json)
- [head-led-turns-v1-native-frames.zip](../assets/f4/f4180a57dba95525f02aeb9c0e081c51cd48150ff7cd40cf9607e55df07f4d26.zip) — [versions/epsilon/art/previews/round-43-charlie-head-led/head-led-turns-v1-native-frames.zip](../../versions/epsilon/art/previews/round-43-charlie-head-led/head-led-turns-v1-native-frames.zip)
- [head-led-turns-v1.json](../assets/20/207af2ad24fa734444f842c6ae1104e1a92672d3602d65e994f35f1a63b1c3dc.json) — [versions/epsilon/art/previews/round-43-charlie-head-led/head-led-turns-v1.json](../../versions/epsilon/art/previews/round-43-charlie-head-led/head-led-turns-v1.json)
- [interactive-process-v1.txt](../assets/5c/5c5c7ed558252f5b5cede9a55ae5618d924fb787bf4fc2b2caaf7beeb9d7423b.txt) — [versions/epsilon/art/previews/round-43-charlie-head-led/interactive-process-v1.txt](../../versions/epsilon/art/previews/round-43-charlie-head-led/interactive-process-v1.txt)
- [interactive-v1.txt](../assets/e7/e73819cd7f8351ecff94a4d3fe1a2000bb71fa61325caa7e8aab9dea08118fde.txt) — [versions/epsilon/art/previews/round-43-charlie-head-led/interactive-v1.txt](../../versions/epsilon/art/previews/round-43-charlie-head-led/interactive-v1.txt)
- [native-checks-v1.json](../assets/97/97c0f884d4f43bed223665823033739c062df2c608f719fe84f1327e4648d00d.json) — [versions/epsilon/art/previews/round-43-charlie-head-led/native-checks-v1.json](../../versions/epsilon/art/previews/round-43-charlie-head-led/native-checks-v1.json)
- [native-v1.txt](../assets/45/458f268b26ed942b2c362834a3d777fe2cffd7ba76db300cf9f851dde9d94762.txt) — [versions/epsilon/art/previews/round-43-charlie-head-led/native-v1.txt](../../versions/epsilon/art/previews/round-43-charlie-head-led/native-v1.txt)
- [path-check-v1.gd](../assets/17/171fe19bdd8e20633012d4d333ac5275a9e2d48073adc49fc59e45c827a3919a.gd) — [versions/epsilon/art/previews/round-43-charlie-head-led/path-check-v1.gd](../../versions/epsilon/art/previews/round-43-charlie-head-led/path-check-v1.gd)
- [path-check-v1.txt](../assets/5c/5ce8f76045f853697814c76c5399de2d79292198f81b0a60d9c7adfa9cf6389d.txt) — [versions/epsilon/art/previews/round-43-charlie-head-led/path-check-v1.txt](../../versions/epsilon/art/previews/round-43-charlie-head-led/path-check-v1.txt)
- [preserved-sources-v1.json](../assets/c5/c526a2063c6b8bd83af7f7a13b88753e1c64621e78ee8e09b21a8abb554b1b99.json) — [versions/epsilon/art/previews/round-43-charlie-head-led/preserved-sources-v1.json](../../versions/epsilon/art/previews/round-43-charlie-head-led/preserved-sources-v1.json)
- [review-checks-v1.json](../assets/a5/a5055f073e683db0217a12da82fbbe317c8d4ef58793562881f46446e1c4e8ff.json) — [versions/epsilon/art/previews/round-43-charlie-head-led/review-checks-v1.json](../../versions/epsilon/art/previews/round-43-charlie-head-led/review-checks-v1.json) · [versions/epsilon/art/previews/round-43-charlie-head-led/review-checks-v2.json](../../versions/epsilon/art/previews/round-43-charlie-head-led/review-checks-v2.json)
- [review-run-v2.txt](../assets/9c/9cef78412f597fc51c12c2f3445c3e39ff07d80f8a32c389cc99a71612f0796b.txt) — [versions/epsilon/art/previews/round-43-charlie-head-led/review-run-v2.txt](../../versions/epsilon/art/previews/round-43-charlie-head-led/review-run-v2.txt)
- [review-visual-v1.json](../assets/2c/2cf592e9c5307c41f9bde8c63da7ef002f46f9494085c19d53f9ebabea005264.json) — [versions/epsilon/art/previews/round-43-charlie-head-led/review-visual-v1.json](../../versions/epsilon/art/previews/round-43-charlie-head-led/review-visual-v1.json)
- [suites-v2.txt](../assets/5e/5e0e9d00965ad61485027f384bd09f472fae0f52fe1c7eb823072396529927fd.txt) — [versions/epsilon/art/previews/round-43-charlie-head-led/suites-v2.txt](../../versions/epsilon/art/previews/round-43-charlie-head-led/suites-v2.txt)
- [head_led_path.gd](../assets/b7/b7fdfd332cd41cbad28d72f789c0c12ef8dd65f50c2097a7793a38875d988d5e.gd) — [versions/epsilon/presentation/charlie2d/head_led_path.gd](../../versions/epsilon/presentation/charlie2d/head_led_path.gd)
- [head_led_rig.gd](../assets/a1/a1c45a770c861e57e41c7db0bbfd60854961e61e8a35b0b26aa54299931312d9.gd) — [versions/epsilon/presentation/charlie2d/head_led_rig.gd](../../versions/epsilon/presentation/charlie2d/head_led_rig.gd)
- [head_led_workshop.gd](../assets/86/86fac85b660fd69d2cb620e42bbe7f8b9d9b40c544a3fd409af35e95d8bf7bdf.gd) — [versions/epsilon/presentation/charlie2d/head_led_workshop.gd](../../versions/epsilon/presentation/charlie2d/head_led_workshop.gd)
- [head_led_workshop.tscn](../assets/74/745b9a51b50f05e1d613a9694cbf3a2f85e431aba21f8be99e4a57cacd2dbdfc.tscn) — [versions/epsilon/presentation/charlie2d/head_led_workshop.tscn](../../versions/epsilon/presentation/charlie2d/head_led_workshop.tscn)
- [perspective_routes.gd](../assets/da/da92ddc2ac652027b29c60a57bfa7627f80f19f71c2acc92805594ec0c678395.gd) — [versions/epsilon/presentation/charlie2d/perspective_routes.gd](../../versions/epsilon/presentation/charlie2d/perspective_routes.gd)
- [perspective_skin.gdshader](../assets/e5/e599ae82afe940918c6eedfdcc02af793949273a651bafb9e0307ada3da9864b.gdshader) — [versions/epsilon/presentation/charlie2d/perspective_skin.gdshader](../../versions/epsilon/presentation/charlie2d/perspective_skin.gdshader)
- [capture_head_led.gd](../assets/9c/9c33342155551538ccfb0fcefc38bf70d2b5ff6038acc773efac80e086359c78.gd) — [versions/epsilon/tests/capture_head_led.gd](../../versions/epsilon/tests/capture_head_led.gd)
- [test_head_led.gd](../assets/66/66963499e3c731864c8c418b43a6db62c8c4ee1057d16a0e8b6711292ba539a8.gd) — [versions/epsilon/tests/test_head_led.gd](../../versions/epsilon/tests/test_head_led.gd)
- [charlie_head_led_archive.py](../assets/df/df49632b79cdf5910a31c06d5fa2a742c576432c5b1a9afc7bb976db2d7971e2.py) — [versions/epsilon/tools/charlie_head_led_archive.py](../../versions/epsilon/tools/charlie_head_led_archive.py)
- [charlie_head_led_preview.gd](../assets/4f/4f77f250d296fc29b1f1fd18e40f4104056399341b2f5c86fa6475b7e7ff2eb5.gd) — [versions/epsilon/tools/charlie_head_led_preview.gd](../../versions/epsilon/tools/charlie_head_led_preview.gd)
- [encode_coordination_video.swift](../assets/7e/7e2eee6058dfde2bd698382e8e92db60d3dfec93036bf1568685a28e257a1d5a.swift) — [versions/epsilon/tools/encode_coordination_video.swift](../../versions/epsilon/tools/encode_coordination_video.swift)
- [Launch-charlie-2d-perspective-v2.command](../assets/bc/bc0f77cd631af0d4900aa58dca789f60229fbee9c6b5619767bc531e929b578d.command) — [versions/epsilon/tools/launchers/Launch-charlie-2d-perspective-v2.command](../../versions/epsilon/tools/launchers/Launch-charlie-2d-perspective-v2.command)
- [Launch-charlie-2d.command](../assets/2b/2b3cf1a6bdae3aa5477144da5725e414af9a8b24ae40359a0707165c2177ecf8.command) — [versions/epsilon/tools/launchers/Launch-charlie-2d.command](../../versions/epsilon/tools/launchers/Launch-charlie-2d.command)

## Related documentation

- [Open head-led prototype](../../versions/epsilon/tools/launchers/Launch-charlie-2d.command)
- [Controls, movement contract, evidence and remaining limits](../../versions/epsilon/art/previews/round-43-charlie-head-led/README.md)
- [Head-led turn replay](../../versions/epsilon/art/previews/round-43-charlie-head-led/head-led-turns-v1.mp4)
- [Tight consecutive-turn boundary comparison](../../versions/epsilon/art/previews/round-43-charlie-head-led/turn-boundaries-tight_s-v1.png)

## Archive record

291 source files, 289 distinct file contents. [Entry metadata](../entries/r24-10-charlie-head-led-v1.json) · [Snapshot hashes and provenance](../index.json)
