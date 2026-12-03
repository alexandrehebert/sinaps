# Charlie original-detail head, subtle elevation and a graceful adaptive tail

[Main changelog](../../CHANGELOG.md) · [History guide](../README.md) · [Previous change](r24-11-charlie-pixel-cohesion-v1.md) · [Next change](r24-13-charlie-organic-turn-v1.md)

Restore original head pixels after the coarse material was rejected, raise the skull through a flexible neck, and compare a longer tail at two/three-cell starting sizes.

Status: review pending. Change date: 2026-11-29.

Files first archived on 2026-11-29. This page displays immutable snapshots; source links open working files.

## What changed

Alexandre rejected the coarse head-pixel treatment and asked to use the original artwork as reference. He also requested a slightly raised head like the initial artwork, a longer nicer tail that could occupy two body parts on a longer snake, and suggestions on two versus three cells as minimum size. He explicitly requested a goal and agents. The coordinator created that goal and delegated head finish, tail profile and independent verification/capture with distinct ownership. The main launcher now opens the integrated revision; source artwork and older immutable evidence remain preserved. No bandana is present.

The head shader restores direct nearest-filtered source pigment/alpha, removing forced two-pixel blocks, averaging, six-color snapping and contrast expansion. Original head PNGs remain untouched. The default disables body matching; optional Gentle tint is a weak 12% continuous body-color blend that preserves original detail and protected eye/jaw/ink families. Native source comparison verifies byte-exact RGBA for all 32 views when tint is off, and 1,272 protected opaque samples plus zero alpha error when it is on. No new bitmap generation or prompts were used.

Logical head_position and ground heading still lead the unchanged analytic grid path, completing turns at cell exits. drawn_head_position is projected 6 px screen-up. A cubic smoothstep rise over the last min(48, body_length*0.6) px projects the same flexible ribbon under the raised skull; each body section retains ground_position/ground_tangent separately. Width normals use the projected derivative, while belly visibility uses ground yaw. A stepped plum floor shadow and above-art cyan-ground/pink-raised guides clarify the separation. There is no rigid neck drawing, head-locked extension or changed ground occupancy.

The new continuous tail profile occupies 48 px at two cells and 72 px at three, then eases smoothly through 90 px at four to a 96 px/two-cell cap at five cells and longer. Its cubic width joins smoothly, adapts continuously during growth and remains one taper inside the existing path, with no extra occupied length. The old 27 px point remains a comparison toggle. Native two/three-cell views show a clearer full-width middle at three; the recommendation is three cells as the starting presentation, retaining two as a compact supported option and one as an explicitly labeled stress case. This is not an accepted production game-rule change or new body-part-count model.

An initially exposed 10 px height option passed static appearance review but failed the full tight-turn matrix with 601 reversed triangles. That failure, exact trial rig/workshop/test sources and reports are retained. The coordinator removed the option and capped supported lift at 0–6 px. Final verification checks explicit 10→6 and negative→0 clamps; native final controls expose only grounded 0 and raised 6 px. The six-pixel version passes the complete configured sweep. The failed experiment is not treated as passing evidence or left accessible through the normal review UI.

Final independent V4 passes 1,525,731 assertions across 2,432 poses and 1,027,528 actual triangles: zero reversed/degenerate triangles, ground-path error0px, projection-formula error0px and raised attachment error0px. All eight ordered cardinal turn types, the 12-route/five-length matrix,32-heading sweeps, growth and pause are included. Separate tail math checks pass 399,575 assertions for taper bounds/continuity; the first restricted run had the macOS certificate warning and the clean outside-sandbox V2 is retained. The updated material-toggle regression passes 260 checks/56 poses. All 18 required Epsilon suites pass after the final cap.

Final native capture checks two supported heights, four tail lengths,32-headings, six short-bend states, exact paused pixels and stable source hashes on macOS Godot 4.6.3 Compatibility / M1 Pro. Full controls fit 1360×920 and the overlay is visible. V1/V2/V4 movies retain 576 authoritative PNG frames in three CRC/source-SHA256-verified ZIPs. The final 8-second 768×384/24 fps H264 replay shows a six-cell double-left at 0.75 simulation speed and three-cell tight S at 0.4 speed with a translated detail camera. Both retained encodings verify duration/dimensions/decoded proof.97 protected earlier art/path states match the original task baseline. Native full-workshop capture and clean interactive startup/exit are verified. The final process snapshot finds no persistent workshop, so no still-open claim is made.

This is a reviewable presentation revision, not final artistic approval or a production gameplay minimum. The longer tail samples retained body paint, rather than extracting the original painted tip; fine tip treatment remains a possible refinement. Source scale/cream phase at the head join, continuous material advection, exact all-angle original likeness, steering/collision occupancy, feeding/contact height, arena lighting and Web/phone behavior remain open. The height projection/shadow is a 2D presentation treatment, not a new 3D simulation. No commit, push, deployment or external message was performed.

## Verification

PASS final supported 0–6 px revision: all 18 existing suites; independent 1,525,731 checks / 2,432 poses / 1,027,528 triangles with zero folds and exact ground/projection/attachment; explicit 10→6 and negative→0 caps; 399,575 tail continuity checks; 260 material-toggle checks / 56 poses; all 32 original head views byte-exact RGBA, optional tint 1,272 protected samples and zero alpha error; native 2 supported heights / 4 lengths / 32 headings / 6 short bends, exact pause and source hashes; both 8-second movie encodings and all 576 source-frame CRC/SHA256 checks; 97 protected earlier states preserved. Native workshop capture and clean interactive startup/exit checked; no persistent-open claim. Rejected 10 px/601-fold trial retained and removed from supported range. History build and scoped factory pass: 126 pages, 4,244 immutable files and all 162 changed maintained states covered, preserving original baseline and immutable bindings. Original-tip paint extraction, final artistic, gameplay/collision/feeding and Web/phone acceptance remain open.

```sh
python3 tools/factory.py start charlie-raised-head-tail-v1 --scope 'epsilon/presentation/charlie2d/head_led*' --scope 'epsilon/tests/*raised_head_tail*' --scope 'epsilon/tests/test_pixel_cohesion.gd' --scope 'epsilon/tools/charlie_raised_head_tail*' --scope 'epsilon/art/previews/round-45-charlie-raised-head-tail/**' --scope 'epsilon/README.md' --scope 'epsilon/PLAN.md' --scope 'epsilon/ART-DIRECTION.md' --scope 'epsilon/COORDINATION.md' --scope 'epsilon/PRODUCTION.md' --scope 'history/entries/r24-12-charlie-raised-head-tail-v1.json'
epsilon/tools/godot.sh --path epsilon --script res://art/previews/round-45-charlie-raised-head-tail/art-native-check-v1.gd
epsilon/tools/godot.sh --headless --path epsilon --script res://art/previews/round-45-charlie-raised-head-tail/tail-math-check-v2.gd
epsilon/tools/godot.sh --headless --path epsilon --script res://tests/test_pixel_cohesion.gd -- --revision=source-restored-v1 > epsilon/art/previews/round-45-charlie-raised-head-tail/cohesion-regression-v1.txt 2>&1
epsilon/tools/godot.sh --headless --path epsilon --script res://tests/test_raised_head_tail.gd -- --revision=v4 --lift=6
epsilon/tools/godot.sh --headless --path epsilon --script res://tests/test_raised_head_tail.gd -- --revision=lift10-v3 --lift=10 (pre-cap rejected trial;601reversed triangles)
epsilon/tools/godot.sh --path epsilon --script res://tests/capture_raised_head_tail.gd -- --revision=v4 (earlierV1/V2captures retained)
SINAPS_CHECK_REPORT_DIR=epsilon/art/previews/round-45-charlie-raised-head-tail/engine-checks-v2 epsilon/tools/check_godot.sh > epsilon/art/previews/round-45-charlie-raised-head-tail/suites-v2.txt 2>&1
swift -module-cache-path /tmp/sinaps-2d-swift-cache epsilon/tools/encode_coordination_video.swift /tmp/sinaps-raised-tail-v4 epsilon/art/previews/round-45-charlie-raised-head-tail/raised-head-tail-v4.mp4 24 (also retainedV2encoding)
python3 epsilon/tools/charlie_raised_head_tail_archive.py
python3 epsilon/tools/charlie_raised_head_tail_archive.py --v4
epsilon/tools/launchers/Launch-charlie-2d.command > epsilon/art/previews/round-45-charlie-raised-head-tail/interactive-v4.txt 2>&1
ps -axo pid,etime,args | rg head_led_workshop.tscn; inspect clean native startup
python3 history/tools/history.py build
python3 tools/factory.py verify --session charlie-raised-head-tail-v1
```

## Videos

### raised-head-tail-v2.mp4

<video controls preload="metadata" src="../assets/a5/a50f9b8a3cf6e9b3119f97937ce60a8d8265603562049b8747f448a1fa26a877.mp4" poster="../assets/bb/bb70a597806bfd95f7a3f9969dd2fb4caf882a697c065d885c99a726b1757a97.png"></video>

[Open video](../assets/a5/a50f9b8a3cf6e9b3119f97937ce60a8d8265603562049b8747f448a1fa26a877.mp4)

Live source: [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/raised-head-tail-v2.mp4](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/raised-head-tail-v2.mp4)

### raised-head-tail-v4.mp4

<video controls preload="metadata" src="../assets/79/79c18d21a039d20014b12354708d738956f18f2cdb90a55f795e91366831788c.mp4" poster="../assets/bb/bb70a597806bfd95f7a3f9969dd2fb4caf882a697c065d885c99a726b1757a97.png"></video>

[Open video](../assets/79/79c18d21a039d20014b12354708d738956f18f2cdb90a55f795e91366831788c.mp4)

Live source: [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/raised-head-tail-v4.mp4](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/raised-head-tail-v4.mp4)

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

### a-twilight-v1.png

![a-twilight-v1.png](../assets/13/13ea6033583156e4d2b97cab6efbfc752c7ca1fb31840b5f005def7e02923fc1.png)

Live source: [versions/epsilon/art/previews/round-01/a-twilight-v1.png](../../versions/epsilon/art/previews/round-01/a-twilight-v1.png)

### art-native-source-east-v1.png

![art-native-source-east-v1.png](../assets/e3/e362c722ef1eab98a4cab1c7a4f0fcd915a0d368a1327d99f4c22f09ee3d77f6.png)

Live source: [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/art-native-source-east-v1.png](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/art-native-source-east-v1.png)

### art-native-tint-east-v1.png

![art-native-tint-east-v1.png](../assets/af/af044b651308acb7d5f037ed0c6daeb333849ed70cad3e2c48578b5162d6308f.png)

Live source: [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/art-native-tint-east-v1.png](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/art-native-tint-east-v1.png)

### raised-head-tail-v2.proof.png

![raised-head-tail-v2.proof.png](../assets/bb/bb70a597806bfd95f7a3f9969dd2fb4caf882a697c065d885c99a726b1757a97.png)

Live source: [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/raised-head-tail-v2.proof.png](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/raised-head-tail-v2.proof.png) · [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/raised-head-tail-v4.proof.png](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/raised-head-tail-v4.proof.png)

### review-directions-v1.png

![review-directions-v1.png](../assets/1a/1a9542d2dbfc26d9647c5de8f8351bdefde3cf3d0c37c2fa1158be3096b50103.png)

Live source: [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-directions-v1.png](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-directions-v1.png) · [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-directions-v2.png](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-directions-v2.png) · [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-directions-v4.png](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-directions-v4.png)

### review-head-lift-0-diagonal-v1.png

![review-head-lift-0-diagonal-v1.png](../assets/13/13720e53f63b5c6670988c4786995d0ce6c06d7062b7a22be74f870c3e7e870e.png)

Live source: [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-head-lift-0-diagonal-v1.png](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-head-lift-0-diagonal-v1.png) · [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-head-lift-0-diagonal-v2.png](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-head-lift-0-diagonal-v2.png) · [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-head-lift-0-diagonal-v4.png](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-head-lift-0-diagonal-v4.png)

### review-head-lift-0-east-v1.png

![review-head-lift-0-east-v1.png](../assets/0c/0cea9c92ede3246821d7951ee12c4c4b38c36e431fa257b70b49cce1aa1b8393.png)

Live source: [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-head-lift-0-east-v1.png](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-head-lift-0-east-v1.png) · [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-head-lift-0-east-v2.png](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-head-lift-0-east-v2.png) · [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-head-lift-0-east-v4.png](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-head-lift-0-east-v4.png)

### review-head-lift-10-diagonal-v1.png

![review-head-lift-10-diagonal-v1.png](../assets/04/04ad630ac1c39ccaaa94df5eaed0ed0a8590aac5b61070ec6f80f46d93921d50.png)

Live source: [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-head-lift-10-diagonal-v1.png](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-head-lift-10-diagonal-v1.png) · [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-head-lift-10-diagonal-v2.png](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-head-lift-10-diagonal-v2.png)

### review-head-lift-10-east-v1.png

![review-head-lift-10-east-v1.png](../assets/f7/f7934d581c7844b9f8b338725cd21c3954343c900c10f014628b118a27657b2b.png)

Live source: [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-head-lift-10-east-v1.png](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-head-lift-10-east-v1.png) · [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-head-lift-10-east-v2.png](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-head-lift-10-east-v2.png)

### review-head-lift-6-diagonal-v1.png

![review-head-lift-6-diagonal-v1.png](../assets/30/303fb6edd20f958affb27e9ceeaa935f2685ed7c4581e3e7a69fa5ae98f6c70a.png)

Live source: [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-head-lift-6-diagonal-v1.png](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-head-lift-6-diagonal-v1.png) · [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-head-lift-6-diagonal-v2.png](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-head-lift-6-diagonal-v2.png) · [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-head-lift-6-diagonal-v4.png](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-head-lift-6-diagonal-v4.png)

### review-head-lift-6-east-v1.png

![review-head-lift-6-east-v1.png](../assets/b0/b0a4594b795278458fcdd35d3f5ffd40b56588355310fa3bfd452d03714d52a5.png)

Live source: [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-head-lift-6-east-v1.png](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-head-lift-6-east-v1.png) · [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-head-lift-6-east-v2.png](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-head-lift-6-east-v2.png) · [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-head-lift-6-east-v4.png](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-head-lift-6-east-v4.png) · [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-tail-3-cells-long-v1.png](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-tail-3-cells-long-v1.png) · [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-tail-3-cells-long-v2.png](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-tail-3-cells-long-v2.png) · [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-tail-3-cells-long-v4.png](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-tail-3-cells-long-v4.png)

### review-head-lift-comparison-v1.png

![review-head-lift-comparison-v1.png](../assets/5e/5ef4b4c5f4d4aaa8837bee4f209a5b2eeb4812d0e97847c12229343a6998f229.png)

Live source: [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-head-lift-comparison-v1.png](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-head-lift-comparison-v1.png) · [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-head-lift-comparison-v2.png](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-head-lift-comparison-v2.png)

### review-head-lift-comparison-v4.png

![review-head-lift-comparison-v4.png](../assets/21/21ac916548ee6e0e1d3a068b99202c9140e86923bdae76a96f23814914ae6069.png)

Live source: [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-head-lift-comparison-v4.png](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-head-lift-comparison-v4.png)

### review-head-lift-detail-4x-v1.png

![review-head-lift-detail-4x-v1.png](../assets/b7/b7ccf1a4428239a79c891b5981f431a1a889f513a1d0fd6bfeb28eaed538b9af.png)

Live source: [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-head-lift-detail-4x-v1.png](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-head-lift-detail-4x-v1.png) · [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-head-lift-detail-4x-v2.png](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-head-lift-detail-4x-v2.png)

### review-head-lift-detail-4x-v4.png

![review-head-lift-detail-4x-v4.png](../assets/92/92b62d3926f46ecb9ed6bced2f525d3a62c65a5d3dfd1f6f4fd0d371896aa9ec.png)

Live source: [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-head-lift-detail-4x-v4.png](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-head-lift-detail-4x-v4.png)

### review-minimum-2-vs-3-cells-2x-v1.png

![review-minimum-2-vs-3-cells-2x-v1.png](../assets/a8/a8c86576b3e2957ee8fe22ad7cb425d9a1efca137af430d1c8ff77039712bfb1.png)

Live source: [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-minimum-2-vs-3-cells-2x-v1.png](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-minimum-2-vs-3-cells-2x-v1.png) · [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-minimum-2-vs-3-cells-2x-v2.png](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-minimum-2-vs-3-cells-2x-v2.png) · [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-minimum-2-vs-3-cells-2x-v4.png](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-minimum-2-vs-3-cells-2x-v4.png)

### review-short-bends-2-vs-3-cells-v1.png

![review-short-bends-2-vs-3-cells-v1.png](../assets/b7/b7c17db7ffcd8a711131ab3d9750367878f5cd3e0586e23b3c84b470c5e4486b.png)

Live source: [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-short-bends-2-vs-3-cells-v1.png](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-short-bends-2-vs-3-cells-v1.png) · [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-short-bends-2-vs-3-cells-v2.png](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-short-bends-2-vs-3-cells-v2.png) · [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-short-bends-2-vs-3-cells-v4.png](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-short-bends-2-vs-3-cells-v4.png)

### review-tail-10-cells-long-v1.png

![review-tail-10-cells-long-v1.png](../assets/f7/f782d18216f940d928b2dab37819ac91e6dfc8d3727fdb40aceb04f9730f4fe4.png)

Live source: [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-tail-10-cells-long-v1.png](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-tail-10-cells-long-v1.png) · [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-tail-10-cells-long-v2.png](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-tail-10-cells-long-v2.png) · [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-tail-10-cells-long-v4.png](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-tail-10-cells-long-v4.png)

### review-tail-10-cells-old-v1.png

![review-tail-10-cells-old-v1.png](../assets/81/818dbf0e860183ecbd31609a70418ba90763fb1c3b146d01b15aa50c50695a6a.png)

Live source: [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-tail-10-cells-old-v1.png](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-tail-10-cells-old-v1.png) · [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-tail-10-cells-old-v2.png](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-tail-10-cells-old-v2.png) · [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-tail-10-cells-old-v4.png](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-tail-10-cells-old-v4.png)

### review-tail-2-cells-long-v1.png

![review-tail-2-cells-long-v1.png](../assets/a9/a93678fd77aee458774a0011740c7740b0a97237f1079c25bb5ec66347eeab4c.png)

Live source: [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-tail-2-cells-long-v1.png](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-tail-2-cells-long-v1.png) · [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-tail-2-cells-long-v2.png](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-tail-2-cells-long-v2.png) · [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-tail-2-cells-long-v4.png](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-tail-2-cells-long-v4.png)

### review-tail-2-cells-old-v1.png

![review-tail-2-cells-old-v1.png](../assets/22/22976e13286141745f1c5e341052afed1b0885c5cc3d8750bf9c492a463378fe.png)

Live source: [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-tail-2-cells-old-v1.png](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-tail-2-cells-old-v1.png) · [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-tail-2-cells-old-v2.png](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-tail-2-cells-old-v2.png) · [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-tail-2-cells-old-v4.png](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-tail-2-cells-old-v4.png)

### review-tail-3-cells-old-v1.png

![review-tail-3-cells-old-v1.png](../assets/9c/9c958b968dfac6bd0cf6535462c3222a572c7ecded7d590ec1814165fbb2a761.png)

Live source: [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-tail-3-cells-old-v1.png](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-tail-3-cells-old-v1.png) · [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-tail-3-cells-old-v2.png](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-tail-3-cells-old-v2.png) · [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-tail-3-cells-old-v4.png](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-tail-3-cells-old-v4.png)

### review-tail-6-cells-long-v1.png

![review-tail-6-cells-long-v1.png](../assets/eb/eb30379ec31c8fe6b7a07c40bc7f20329ee4aec0aa500cc29ac24b42b244b765.png)

Live source: [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-tail-6-cells-long-v1.png](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-tail-6-cells-long-v1.png) · [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-tail-6-cells-long-v2.png](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-tail-6-cells-long-v2.png) · [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-tail-6-cells-long-v4.png](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-tail-6-cells-long-v4.png)

### review-tail-6-cells-old-v1.png

![review-tail-6-cells-old-v1.png](../assets/23/239cce40fce134fe64fe9823bbff3ebaf3d897d211e04d54b67fd7d38496f520.png)

Live source: [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-tail-6-cells-old-v1.png](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-tail-6-cells-old-v1.png) · [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-tail-6-cells-old-v2.png](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-tail-6-cells-old-v2.png) · [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-tail-6-cells-old-v4.png](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-tail-6-cells-old-v4.png)

### review-tail-length-comparison-v1.png

![review-tail-length-comparison-v1.png](../assets/38/38581c4f695040494b7453b15088f2347d736aa346f5e3da55e3d8563545a15b.png)

Live source: [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-tail-length-comparison-v1.png](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-tail-length-comparison-v1.png) · [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-tail-length-comparison-v2.png](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-tail-length-comparison-v2.png) · [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-tail-length-comparison-v4.png](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-tail-length-comparison-v4.png)

### review-workshop-v1.png

![review-workshop-v1.png](../assets/fb/fb333958457109c55250ee06666c4d47752406a1a853756d4b96099148376f61.png)

Live source: [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-workshop-v1.png](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-workshop-v1.png)

### review-workshop-v2.png

![review-workshop-v2.png](../assets/cb/cb43ebe9ebbf7bc5e589d9ec4702c25d7c19071528eaf9ffc9af05cd6725c251.png)

Live source: [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-workshop-v2.png](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-workshop-v2.png)

### review-workshop-v4.png

![review-workshop-v4.png](../assets/49/498cdbdb5b02f1bb8d82e53be6f3604cba328c9054a5e0ef24fa988690e25741.png)

Live source: [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-workshop-v4.png](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-workshop-v4.png)

## Sources, prompts and reports

- [ART-DIRECTION.md](../assets/13/133614bc535739020a43bc05ffdf24ae2fd9826d7164a53d4a834f1d640aefd0.md.txt) — [versions/epsilon/ART-DIRECTION.md](../../versions/epsilon/ART-DIRECTION.md)
- [COORDINATION.md](../assets/fc/fc6f63919cb8e0904915cd79813a82419b7f5c0bf8b19df03905a376ca417e13.md.txt) — [versions/epsilon/COORDINATION.md](../../versions/epsilon/COORDINATION.md)
- [PLAN.md](../assets/8b/8ba4bd167e8be24f9ff7b3013cebd498627814a8778aece1182e44c63eb6b3e8.md.txt) — [versions/epsilon/PLAN.md](../../versions/epsilon/PLAN.md)
- [PRODUCTION.md](../assets/f5/f5a5f0674a83c3a81b5e8e37ff8dee25dea4eec14c62b02b335b32df0c17cc7c.md.txt) — [versions/epsilon/PRODUCTION.md](../../versions/epsilon/PRODUCTION.md)
- [README.md](../assets/80/80b8ebb0f7b1479ea6fbc6ff953ad1a31a4a11d56e4436630c5f78b5fbc41a95.md.txt) — [versions/epsilon/README.md](../../versions/epsilon/README.md)
- [manifest.json](../assets/67/67bc46c1502515398aa3dc4546178ce486a3d95962d657fa0a65cb73bb96b7c1.json) — [versions/epsilon/art/exports/snake-rig-v7/manifest.json](../../versions/epsilon/art/exports/snake-rig-v7/manifest.json)
- [README.md](../assets/3e/3ef0ff3983518b1a6670a6092aa2073b5703fa16cf8410fab5e5136d366d574e.md.txt) — [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/README.md](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/README.md)
- [art-native-check-v1.gd](../assets/20/20929dda90bf7f4732a9df4905a841f3d1695ac099d1949c77ec6895ca4a4cfd.gd) — [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/art-native-check-v1.gd](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/art-native-check-v1.gd)
- [art-native-check-v1.json](../assets/ac/acb3929d993b1545c6d8031c590b436759d4e2a42c8a3e4adbedf5dc273a30c4.json) — [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/art-native-check-v1.json](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/art-native-check-v1.json)
- [art-native-check-v1.txt](../assets/8b/8bacdf53843fc57bea8c9c39514e654ac1e309563c0b3d10a48b20e471281538.txt) — [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/art-native-check-v1.txt](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/art-native-check-v1.txt)
- [art-reference-review-v1.json](../assets/ad/ad9ddc41885e77d9dbabe4ae47037895f4d4b4583af9c621f45af36f49c03908.json) — [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/art-reference-review-v1.json](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/art-reference-review-v1.json)
- [cohesion-regression-checks-source-restored-v1.json](../assets/df/df5e420edcbf9c84debe2347828dbd42fb0afc9c2b7376bb2c2f46ee874c413e.json) — [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/cohesion-regression-checks-source-restored-v1.json](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/cohesion-regression-checks-source-restored-v1.json)
- [cohesion-regression-v1.txt](../assets/1d/1dbea369f4060e8aac8810ee458d959f0826b33f97ef9d60d621945e006500b2.txt) — [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/cohesion-regression-v1.txt](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/cohesion-regression-v1.txt)
- [test_arena_motion_path.txt](../assets/c1/c12b5c5dbcc7cdab2e86cfa01dee9b5b5bcac84db93bad736c7b743153de5f63.txt) — [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/engine-checks-v1/test_arena_motion_path.txt](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/engine-checks-v1/test_arena_motion_path.txt)
- [test_arena_motion_review.txt](../assets/7e/7e0ab542e23d71ae37a4bb2c3ba407e2ac5d4b4714333e837ad8ab9f41418f48.txt) — [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/engine-checks-v1/test_arena_motion_review.txt](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/engine-checks-v1/test_arena_motion_review.txt)
- [test_arena_review.txt](../assets/2c/2c31db7ac67926efa3e8a5d310e606126c9ae8fc69142df9d2d80073ba5c3206.txt) — [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/engine-checks-v1/test_arena_review.txt](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/engine-checks-v1/test_arena_review.txt)
- [test_arena_review_v2.txt](../assets/e4/e48e323d75a23c8308f184b6939b7c4f3cdce4962457a234a644f50f35ad28d4.txt) — [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/engine-checks-v1/test_arena_review_v2.txt](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/engine-checks-v1/test_arena_review_v2.txt)
- [test_arena_review_v3.txt](../assets/fb/fb5f44da7ae27070e0a8968585baf9290a689df93b3dbd653a0ac18520cfc725.txt) — [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/engine-checks-v1/test_arena_review_v3.txt](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/engine-checks-v1/test_arena_review_v3.txt)
- [test_arena_review_v4.txt](../assets/0b/0bd49873bdf58ae5f31dd9eac46c4cfc1a34385b46edcf0d76fa4d05ba6e06ce.txt) — [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/engine-checks-v1/test_arena_review_v4.txt](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/engine-checks-v1/test_arena_review_v4.txt)
- [test_coordinated_head.txt](../assets/c0/c0e2fa5c9568f474a4e3a2a4998df4255c76042ae49cacdb991020532db8063e.txt) — [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/engine-checks-v1/test_coordinated_head.txt](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/engine-checks-v1/test_coordinated_head.txt)
- [test_coordination.txt](../assets/bf/bf8191fcb9daf8770c30b046b542d4d4c0dd264d56c7ee2cd14cfd47b536d6aa.txt) — [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/engine-checks-v1/test_coordination.txt](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/engine-checks-v1/test_coordination.txt)
- [test_directional_review.txt](../assets/ef/ef85eb8ca7081f1814c4c908f430c0268959859d7d4b64fb8a11a55121dad88c.txt) — [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/engine-checks-v1/test_directional_review.txt](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/engine-checks-v1/test_directional_review.txt)
- [test_food_library.txt](../assets/d0/d025287feaff43c2f6d28f0f3095a55ecc36e268024fc06dbd91fb5fd79ab905.txt) — [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/engine-checks-v1/test_food_library.txt](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/engine-checks-v1/test_food_library.txt)
- [test_neck_shoulder.txt](../assets/3a/3a0c5b5b065473323fc7cdef0cc8dd439fdccf7460fda505199438b554ba184f.txt) — [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/engine-checks-v1/test_neck_shoulder.txt](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/engine-checks-v1/test_neck_shoulder.txt)
- [test_reference_scene.txt](../assets/91/918b9600142bed43062f578e785424f9818085f62984b452bdaba3b0e3aad601.txt) — [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/engine-checks-v1/test_reference_scene.txt](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/engine-checks-v1/test_reference_scene.txt)
- [test_snake_approved_head.txt](../assets/c9/c9a99f8f2149d70186025ba9983e67e9cd94e6adeb1957f6a47664beff21d1e1.txt) — [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/engine-checks-v1/test_snake_approved_head.txt](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/engine-checks-v1/test_snake_approved_head.txt)
- [test_snake_motion_path.txt](../assets/13/13a967ef2535d8b62806c927927180e4289037837b57141d3e4ab2876a31dfc4.txt) — [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/engine-checks-v1/test_snake_motion_path.txt](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/engine-checks-v1/test_snake_motion_path.txt)
- [test_snake_rig.txt](../assets/93/936bca79893ff0682c367a3ea8422ca218bc5c73a83668ead9b9c0488094ce5b.txt) — [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/engine-checks-v1/test_snake_rig.txt](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/engine-checks-v1/test_snake_rig.txt)
- [test_snake_skin_cloth.txt](../assets/76/7612096eebc9af040f41dcaf078d8bc116def2076d3357288bd55f5c778003c5.txt) — [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/engine-checks-v1/test_snake_skin_cloth.txt](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/engine-checks-v1/test_snake_skin_cloth.txt)
- [test_sprite_lab.txt](../assets/21/216145923d886d2da0c1777d0233651c69d0a9ae88fa71de4422ee6778b875ce.txt) — [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/engine-checks-v1/test_sprite_lab.txt](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/engine-checks-v1/test_sprite_lab.txt)
- [test_web_review.txt](../assets/d6/d6ed470557ed51b1b8360398e2ba8ac0e41ea0d647bf2efd663e76d293635c14.txt) — [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/engine-checks-v1/test_web_review.txt](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/engine-checks-v1/test_web_review.txt)
- [test_arena_motion_path.txt](../assets/ba/ba8b7e38cd0a65cad6600421481ee019456fd57c6cc23444c2cbc8394ab564cb.txt) — [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/engine-checks-v2/test_arena_motion_path.txt](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/engine-checks-v2/test_arena_motion_path.txt)
- [test_arena_motion_review.txt](../assets/ef/ef2784be6eccfe6a783e1a32fcf39abb408406ede285be19aa1749b914d0fb24.txt) — [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/engine-checks-v2/test_arena_motion_review.txt](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/engine-checks-v2/test_arena_motion_review.txt)
- [test_arena_review.txt](../assets/da/da6e67bf13620551395aa8f60b77a5908224db4f6a3180c2641131caa4879076.txt) — [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/engine-checks-v2/test_arena_review.txt](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/engine-checks-v2/test_arena_review.txt)
- [test_arena_review_v2.txt](../assets/b4/b470fa5a72798c9f1039e50504cb7dfa689ed7e6720b0600282fe2b78a2a20d2.txt) — [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/engine-checks-v2/test_arena_review_v2.txt](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/engine-checks-v2/test_arena_review_v2.txt)
- [test_arena_review_v3.txt](../assets/f4/f4f108846b70ccfc04d6d553947434a0526e94ee9ba715ba56c507f5e6120c38.txt) — [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/engine-checks-v2/test_arena_review_v3.txt](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/engine-checks-v2/test_arena_review_v3.txt)
- [test_arena_review_v4.txt](../assets/19/19f116bf59519d7acf8729b92b43a449bff74b8e9f5be1d1c591662cf08fe57c.txt) — [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/engine-checks-v2/test_arena_review_v4.txt](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/engine-checks-v2/test_arena_review_v4.txt)
- [test_coordinated_head.txt](../assets/88/8874346dd576182d906c75bbd8549d2650784966fc1e5b3e6d5d1837d7c7e545.txt) — [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/engine-checks-v2/test_coordinated_head.txt](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/engine-checks-v2/test_coordinated_head.txt)
- [test_coordination.txt](../assets/01/0181156f91c3e27ef29954653e70f96ad7722836a30fd31f600f8d6803d54e00.txt) — [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/engine-checks-v2/test_coordination.txt](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/engine-checks-v2/test_coordination.txt)
- [test_directional_review.txt](../assets/52/528e16b1872640a5f5e330b516cfda424215711f20d80dca123222cfb1fb8942.txt) — [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/engine-checks-v2/test_directional_review.txt](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/engine-checks-v2/test_directional_review.txt)
- [test_food_library.txt](../assets/ba/ba4f8d947eed5d254796eef6bd8eb14c9ded7450c8459f80cccf9f814ed262d2.txt) — [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/engine-checks-v2/test_food_library.txt](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/engine-checks-v2/test_food_library.txt)
- [test_neck_shoulder.txt](../assets/4b/4b47b5a21aeb0425397f10ed3d4e2fd755e5d492222efe102bd86559fc707114.txt) — [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/engine-checks-v2/test_neck_shoulder.txt](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/engine-checks-v2/test_neck_shoulder.txt)
- [test_reference_scene.txt](../assets/b5/b5bdd8e4a2d8f2e5cd91dff721b5a09fc5d7792d0a5f7bf372b74ac674b3350f.txt) — [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/engine-checks-v2/test_reference_scene.txt](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/engine-checks-v2/test_reference_scene.txt)
- [test_snake_approved_head.txt](../assets/fe/fef1af6081326d144fe10dfa628376212259c7fea650a8d000a41ecde556e7a8.txt) — [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/engine-checks-v2/test_snake_approved_head.txt](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/engine-checks-v2/test_snake_approved_head.txt)
- [test_snake_motion_path.txt](../assets/b3/b3b171fdf01db5222a7806309c4274edd1f4b34587d8f3185ddeca05fc1e93f8.txt) — [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/engine-checks-v2/test_snake_motion_path.txt](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/engine-checks-v2/test_snake_motion_path.txt)
- [test_snake_rig.txt](../assets/4a/4ad2fd8be9412afb24217a366eca3be2ceb0f3d99f681e85efc85feee7e0fc05.txt) — [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/engine-checks-v2/test_snake_rig.txt](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/engine-checks-v2/test_snake_rig.txt)
- [test_snake_skin_cloth.txt](../assets/cf/cf683b265b6c70aa40fa0341fbefafbc56483559d7102d06348bb8fd1ab8ef58.txt) — [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/engine-checks-v2/test_snake_skin_cloth.txt](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/engine-checks-v2/test_snake_skin_cloth.txt)
- [test_sprite_lab.txt](../assets/d2/d210081db383e221beb5a9f63b86a720babe51d2bf2b7c4c68dbc6b8b98a177c.txt) — [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/engine-checks-v2/test_sprite_lab.txt](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/engine-checks-v2/test_sprite_lab.txt)
- [test_web_review.txt](../assets/12/12773eb17730f21f183c89b96c71ae28154feb8fb2a764b9d5ddc1acee344ec5.txt) — [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/engine-checks-v2/test_web_review.txt](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/engine-checks-v2/test_web_review.txt)
- [frame-archives-v1.json](../assets/6e/6eb6deb19f6b8655700fb8f7c7c8288f0690a0c8b0365f2c530169c1df1002af.json) — [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/frame-archives-v1.json](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/frame-archives-v1.json)
- [frame-archives-v4.json](../assets/64/6495c058565e296bc0bf90ff36314e706297c69b18defb8446bd2fe430d6c497.json) — [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/frame-archives-v4.json](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/frame-archives-v4.json)
- [height10-trial-rig.gd](../assets/d4/d4df3fc0d2a1ac5091f788ec09137442dbe5dfa714a7d85f0a98c96e2f68259c.gd) — [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/height10-trial-rig.gd](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/height10-trial-rig.gd)
- [height10-trial-test.gd](../assets/63/63518cd72a8bd8a835b8f1e408526b318b63bad092c1558f83d667ec143d8d2d.gd) — [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/height10-trial-test.gd](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/height10-trial-test.gd)
- [height10-trial-workshop.gd](../assets/90/90eabebd16590d0fdd660b1370c1d10dc0ef196bc8bf071b7a699c3ef64aa96e.gd) — [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/height10-trial-workshop.gd](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/height10-trial-workshop.gd)
- [interactive-process-v4.txt](../assets/e3/e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855.txt) — [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/interactive-process-v4.txt](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/interactive-process-v4.txt)
- [interactive-v2.txt](../assets/fc/fca0d7aa99b277fe9ccdedec97d6e1aa5c5043ae1ac8ea4aa357ef2ea7b099b1.txt) — [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/interactive-v2.txt](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/interactive-v2.txt)
- [interactive-v4.txt](../assets/99/99ccb83771a83dd6504ef23fd7cbc6b7243c35e1e406b554609c2ea202488d6e.txt) — [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/interactive-v4.txt](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/interactive-v4.txt)
- [native-frames-v1.zip](../assets/a3/a3df858cad957ea7225107b6f6bb0111376611ff48bc2effe680c2332c17351c.zip) — [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/native-frames-v1.zip](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/native-frames-v1.zip)
- [native-frames-v2.zip](../assets/00/00ab48c89145d005dd3cbd6a0b6de7525272a250e692e269ceb30b6abfaae274.zip) — [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/native-frames-v2.zip](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/native-frames-v2.zip)
- [native-frames-v4.zip](../assets/c8/c81b3e431e1238b1616816ff9300cdf73ff32295ec8f2ec7df8b8028b175bca8.zip) — [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/native-frames-v4.zip](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/native-frames-v4.zip)
- [raised-head-tail-v2.json](../assets/a5/a5666eb76143492a71d256ed76d487e62211284e39215175a4bd07d33cc5e27b.json) — [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/raised-head-tail-v2.json](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/raised-head-tail-v2.json)
- [raised-head-tail-v4.json](../assets/e8/e8c629044f39399535ae84b16947a91a053125bf72083bffde9c9a1ddf02708b.json) — [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/raised-head-tail-v4.json](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/raised-head-tail-v4.json)
- [review-checks-lift10-v3.json](../assets/31/31b375abcec3fe804f1c97c4f33fd2081f11e72bff4dac1b97ac2f963ea9e73c.json) — [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-checks-lift10-v3.json](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-checks-lift10-v3.json)
- [review-checks-v1.json](../assets/02/020cbec13dde2785e3b53df3f90dc7c433aa8c66338137496882aa61145ed16e.json) — [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-checks-v1.json](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-checks-v1.json) · [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-checks-v2.json](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-checks-v2.json)
- [review-checks-v4.json](../assets/5b/5b3cbfe8f69e275f89f4f5e62a5b3e2049860be42aaae70c5cfb324745dff21b.json) — [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-checks-v4.json](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-checks-v4.json)
- [review-height-limit-v3.json](../assets/fd/fd67394b3aac1cf7084350207e716fa5e85b45be9d0842984fe9104216107b9d.json) — [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-height-limit-v3.json](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-height-limit-v3.json)
- [review-native-run-v1.txt](../assets/c7/c74d846b6f3474f83366c745acc8d0919b5a0caa6791eae4dfd93b6cff32a9b5.txt) — [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-native-run-v1.txt](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-native-run-v1.txt)
- [review-native-run-v2.txt](../assets/d1/d1b2c180c064ddc940d7a79807dd3933715f060a42b58f7de5017959367ccd6b.txt) — [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-native-run-v2.txt](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-native-run-v2.txt)
- [review-native-run-v4.txt](../assets/ca/ca75dc35b60bcc4a00583f2834e50c3089a82607f2f843ca845e5ecd41212f13.txt) — [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-native-run-v4.txt](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-native-run-v4.txt)
- [review-native-v1.json](../assets/06/06ddbc83c29ed46836600a90b852004471300b6efed73540cdc74506204b9f5c.json) — [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-native-v1.json](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-native-v1.json)
- [review-native-v2.json](../assets/b3/b3b7105c32c6c46d7b234b878e0ad6ca0e50bd0d5fd6b82106ffc3926d692546.json) — [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-native-v2.json](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-native-v2.json)
- [review-native-v4.json](../assets/a9/a98020496ba12ffc1055a9947bddb9505ade1c7d313f06adacf95bdb4bd2dce0.json) — [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-native-v4.json](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-native-v4.json)
- [review-preservation-v1.json](../assets/84/848167554615da185fe816176874568e375fb3eec7e00810d86c2a5cf982e0f7.json) — [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-preservation-v1.json](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-preservation-v1.json)
- [review-run-lift10-v3.txt](../assets/2d/2d3ed0c8934d2a600e900702bf83512ac529a3e2c5e837165cafebd4ad10803f.txt) — [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-run-lift10-v3.txt](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-run-lift10-v3.txt)
- [review-run-v1.txt](../assets/df/df43c834feaf650537e5fb8bd7584135575421a6d776c2f84e0cc67e66a75172.txt) — [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-run-v1.txt](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-run-v1.txt)
- [review-run-v2.txt](../assets/5d/5da9711a9a277e0150dca52b92351c3aa5a8f6d7e9a0e44dcbd5840002500190.txt) — [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-run-v2.txt](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-run-v2.txt)
- [review-run-v4.txt](../assets/0c/0c0ee199b2f2d18dd51f49aef071de78aa879077bab2293dd2485e58e683bf79.txt) — [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-run-v4.txt](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-run-v4.txt)
- [review-visual-v2.json](../assets/a9/a9b47557c1bc9b08ee80c9618325a25d6cbbca5dc702fee43d332f4e49a229af.json) — [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-visual-v2.json](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-visual-v2.json)
- [review-visual-v4.json](../assets/86/86a87a5e5d263ce1b23fa0b5a9614e1adb9e03719ba81e7f1e47a0a8cc735a25.json) — [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-visual-v4.json](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-visual-v4.json)
- [suites-v1.txt](../assets/ea/eab23c072429bdc6c56d06400ca93df25448297de905f8ccbd0b0a1af68d94fe.txt) — [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/suites-v1.txt](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/suites-v1.txt)
- [suites-v2.txt](../assets/26/264c56b769a9a6f62b1a276712224e8d7ebac003797610c20b4c1a4908320663.txt) — [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/suites-v2.txt](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/suites-v2.txt)
- [tail-math-check-v1.json](../assets/fe/fe459d75b9fe7ecf5b104042a7859c8cd988369834782aa44fcdc01ba559f1b4.json) — [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/tail-math-check-v1.json](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/tail-math-check-v1.json) · [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/tail-math-check-v2.json](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/tail-math-check-v2.json)
- [tail-math-check-v1.txt](../assets/20/207705c62010fb0e8e7e4f5df551153ecd772a357c8ae019a988724f40b7e2df.txt) — [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/tail-math-check-v1.txt](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/tail-math-check-v1.txt)
- [tail-math-check-v2.gd](../assets/c9/c9d0bd06663e22908f699d8aeb61e125560d2527a41dccbae201383e1a6786ae.gd) — [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/tail-math-check-v2.gd](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/tail-math-check-v2.gd)
- [tail-math-check-v2.txt](../assets/b7/b724b546c9f6119a5fc7cf1a40628eb2a610acb50f2074f7c1a7b98da2ace56d.txt) — [versions/epsilon/art/previews/round-45-charlie-raised-head-tail/tail-math-check-v2.txt](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/tail-math-check-v2.txt)
- [head_led_palette.gd](../assets/79/794dee464e30dbb4207c9caa3e54bebeb355c75865043c75b95502b66f22f44a.gd) — [versions/epsilon/presentation/charlie2d/head_led_palette.gd](../../versions/epsilon/presentation/charlie2d/head_led_palette.gd)
- [head_led_palette.gdshader](../assets/11/1135927b8749839a11c54a27132be4b46966bebb5f1df72f24810be2cab09bf1.gdshader) — [versions/epsilon/presentation/charlie2d/head_led_palette.gdshader](../../versions/epsilon/presentation/charlie2d/head_led_palette.gdshader)
- [head_led_path.gd](../assets/b7/b7fdfd332cd41cbad28d72f789c0c12ef8dd65f50c2097a7793a38875d988d5e.gd) — [versions/epsilon/presentation/charlie2d/head_led_path.gd](../../versions/epsilon/presentation/charlie2d/head_led_path.gd)
- [head_led_rig.gd](../assets/dd/dd7809539715d604c8b3426ba7e004097d273c77124d65db0762b7a3a858e429.gd) — [versions/epsilon/presentation/charlie2d/head_led_rig.gd](../../versions/epsilon/presentation/charlie2d/head_led_rig.gd)
- [head_led_tail_profile.gd](../assets/0f/0fe6881c1fe5465e04e3f8d21abad5950493a6bcfaed716e4dff54de354fe502.gd) — [versions/epsilon/presentation/charlie2d/head_led_tail_profile.gd](../../versions/epsilon/presentation/charlie2d/head_led_tail_profile.gd)
- [head_led_workshop.gd](../assets/bf/bfd2d68e7641f01be29a4c07f086db041b1ecaf631897b22ba3ee56dcdcf35e6.gd) — [versions/epsilon/presentation/charlie2d/head_led_workshop.gd](../../versions/epsilon/presentation/charlie2d/head_led_workshop.gd)
- [perspective_routes.gd](../assets/da/da92ddc2ac652027b29c60a57bfa7627f80f19f71c2acc92805594ec0c678395.gd) — [versions/epsilon/presentation/charlie2d/perspective_routes.gd](../../versions/epsilon/presentation/charlie2d/perspective_routes.gd)
- [perspective_skin.gdshader](../assets/e5/e599ae82afe940918c6eedfdcc02af793949273a651bafb9e0307ada3da9864b.gdshader) — [versions/epsilon/presentation/charlie2d/perspective_skin.gdshader](../../versions/epsilon/presentation/charlie2d/perspective_skin.gdshader)
- [capture_raised_head_tail.gd](../assets/df/df51675ce1704bee4bb99fd7789590ac5c12b188a22d4c9c225e569c3ba7fe2d.gd) — [versions/epsilon/tests/capture_raised_head_tail.gd](../../versions/epsilon/tests/capture_raised_head_tail.gd)
- [test_pixel_cohesion.gd](../assets/4a/4aebc86b1f93bd11bb1b1d83c7d5c483957bddb051d5c5c00d0f5e5d414d37cb.gd) — [versions/epsilon/tests/test_pixel_cohesion.gd](../../versions/epsilon/tests/test_pixel_cohesion.gd)
- [test_raised_head_tail.gd](../assets/f5/f52c09fb08d22b493311056ba56bcda982f3297e7d638cf4627910b1f3056a60.gd) — [versions/epsilon/tests/test_raised_head_tail.gd](../../versions/epsilon/tests/test_raised_head_tail.gd)
- [charlie_raised_head_tail_archive.py](../assets/82/82b1e1d1a247d9375ebe3fd30779b253d027b4b47ae8c328db127564c8a2d0d3.py) — [versions/epsilon/tools/charlie_raised_head_tail_archive.py](../../versions/epsilon/tools/charlie_raised_head_tail_archive.py)
- [encode_coordination_video.swift](../assets/7e/7e2eee6058dfde2bd698382e8e92db60d3dfec93036bf1568685a28e257a1d5a.swift) — [versions/epsilon/tools/encode_coordination_video.swift](../../versions/epsilon/tools/encode_coordination_video.swift)

## Related documentation

- [Open updated prototype](../../versions/epsilon/tools/launchers/Launch-charlie-2d.command)
- [Controls, recommendation, failed trial and passing evidence](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/README.md)
- [Final raised-head/long-tail replay](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/raised-head-tail-v4.mp4)
- [Two versus three cell comparison](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-minimum-2-vs-3-cells-2x-v4.png)
- [Head posture comparison](../../versions/epsilon/art/previews/round-45-charlie-raised-head-tail/review-head-lift-comparison-v4.png)

## Archive record

201 source files, 161 distinct file contents. [Entry metadata](../entries/r24-12-charlie-raised-head-tail-v1.json) · [Snapshot hashes and provenance](../index.json)
