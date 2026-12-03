# Charlie head pixel cohesion: shared body greens and coarser pigment clusters

[Main changelog](../../CHANGELOG.md) · [History guide](../README.md) · [Previous change](r24-10-charlie-head-led-v1.md) · [Next change](r24-12-charlie-raised-head-tail-v1.md)

Keep the improved skull-led movement and simplify head shading to match the body and map palette/pixel grain through a reversible material.

Status: review pending. Change date: 2026-11-29.

Files first archived on 2026-11-29. This page displays immutable snapshots; source links open working files.

## What changed

Alexandre described the head-led movement as much better, then identified the head texture and green as different from the body. He wants an Octopath-inspired level of pixelisation and suggested the body/map as the reference, with less fine head detail. This change leaves the skull-led path, flexible neck, body paint, map and original PNGs unchanged. No bandana is present. No bitmap artwork was generated or edited; a code-native material provides a reversible appearance pass.

The head material groups green pigment on an approximately two-native-pixel skull-local grid and selects from six actual body colors. A deterministic extraction clusters eligible green RGB samples in the retained body source and chooses actual source representatives: #1a372e, #29503d, #3b6d51, #568b58, #7d9d4a, #aaba4f. Dark teal shadows and warm olive highlights replace fine muted intermediates. Original alpha remains exact; amber eyes, cream jaw and protected dark facial ink retain source samples. The existing head shape/scale, view selection and skull center registration remain unchanged. The main workshop defaults the new material on and adds a Body palette comparison toggle.

V1 revealed cream contamination from an overly broad green-family filter. V2 tightens both extraction and shader eligibility. V3 retains that material and corrects a close-up crop that clipped the East muzzle. The simplified diagonal head appeared too flat, so V4 expands eligible green luminance contrast before the same six-color selection, restoring brighter olive highlights without changing geometry or silhouette. Original intermediate renders, trial implementations, checks and movie sources are retained under distinct version names. The final runtime is V4; the body and map remain the reference throughout.

Before/after images compare identical four principal/diagonal poses, previous left and updated right, at native scale and nearest 4x detail. Context is an exact crop of the approved Twilight Forest map screenshot, not new scene/lighting integration. Additional native sheets cover 32 sampled headings and the full workshop. The final six-second half-speed turn replay keeps the head/neck in a translated detail camera; its 144 authoritative PNGs and three earlier iterations total 576 preserved frames, each CRC/source-SHA256 verified in four ZIPs. Both retained six-second H264 encodings pass dimensions, duration and decoded proof.

Independent material checks pass 260 assertions including a separate report overwrite guard (259 material assertions recorded in JSON) across 56 poses. All 32 head views, eight ordered cardinal turns, exact six-color body RGB provenance and identical vertices, UVs, body sections, head/nose positions and sprite transforms pass across the material toggle. Seventy protected source files and five movement/geometry functions remain byte-identical to the preceding baseline/snapshot. An initial provenance test incorrectly compared source alpha with deliberately opaque pigment colors; that failed trial is preserved, and corrected exact-RGB plus opaque-palette checks pass. Native final GPU checks show exactly zero alpha error across eight directions and unchanged geometry, with clean macOS Godot4.6.3 Compatibility/M1Pro shader startup. All 18 existing Epsilon suites pass. Native interactive startup/process are verified separately from UI-click acceptance.

The independent visual review finds closer greens, coarser pigment and restored highlight volume while keeping eyes, jaw and North occlusion legible. This is still a rendering approximation: some squared patches, fine protected contours and original small anatomical scale shapes remain. It does not author new large-scale head drawings or measure an exact match to Octopath pixel density. Moving artistic approval, final likeness, continuous material phase across the skull join, steering/collision, feeding, arena lighting and Web/phone performance remain open. No commit, push, deployment or external message was performed.

## Verification

PASS: all18 existing Godot suites; independent260 checks including the output guard across56 poses (259 material assertions in JSON); native zero alpha error/equal geometry,32 heading captures, clean shader/workshop startup on macOS Godot4.6.3 Compatibility/M1Pro; both6second H264 encodings and all576 source-frame archive CRC/SHA256 checks;70 protected source files and five movement/geometry functions unchanged. Native interactive process63555 verified. History build and scoped factory pass:125 pages,4122 immutable files and all94 changed maintained states covered, with original baseline and immutable bindings preserved. Body-derived greens and coarser pigment improve cohesion; inherited fine scale shapes/squared patches and moving artistic approval remain open. No exact Octopath-density, gameplay/collision, lighting or Web/phone acceptance is claimed.

```sh
python3 tools/factory.py start charlie-pixel-cohesion-v1 --scope 'epsilon/presentation/charlie2d/head_led_rig.gd' --scope 'epsilon/presentation/charlie2d/head_led_palette*' --scope 'epsilon/presentation/charlie2d/head_led_workshop.gd' --scope 'epsilon/tests/*pixel_cohesion*' --scope 'epsilon/art/previews/round-44-charlie-pixel-cohesion/**' --scope 'epsilon/tools/charlie_pixel_cohesion*' --scope 'epsilon/README.md' --scope 'epsilon/ART-DIRECTION.md' --scope 'epsilon/COORDINATION.md' --scope 'epsilon/PLAN.md' --scope 'epsilon/PRODUCTION.md' --scope 'history/entries/r24-11-charlie-pixel-cohesion-v1.json'
epsilon/tools/godot.sh --headless --path epsilon --script res://tests/capture_pixel_cohesion.gd --check-only
epsilon/tools/godot.sh --path epsilon --script res://tests/capture_pixel_cohesion.gd -- --revision=v4 > epsilon/art/previews/round-44-charlie-pixel-cohesion/native-v4.txt 2>&1 (also separately v1/v2/v3)
epsilon/tools/godot.sh --headless --path epsilon --script res://tests/test_pixel_cohesion.gd -- --revision=v4 (independent outside-sandbox run; earlier separately named trials retained)
SINAPS_CHECK_REPORT_DIR=epsilon/art/previews/round-44-charlie-pixel-cohesion/engine-checks-v1 epsilon/tools/check_godot.sh > epsilon/art/previews/round-44-charlie-pixel-cohesion/suites-v1.txt 2>&1
swift -module-cache-path /tmp/sinaps-2d-swift-cache epsilon/tools/encode_coordination_video.swift /tmp/sinaps-pixel-cohesion-v4 epsilon/art/previews/round-44-charlie-pixel-cohesion/matched-turn-v4.mp4 24 (also retained V3 encoding)
python3 epsilon/tools/charlie_pixel_cohesion_archive.py
python3 epsilon/tools/charlie_pixel_cohesion_archive.py --v4
epsilon/tools/godot.sh --path epsilon --script res://tools/charlie_pixel_cohesion_workshop.gd > epsilon/art/previews/round-44-charlie-pixel-cohesion/workshop-v4.txt 2>&1
epsilon/tools/launchers/Launch-charlie-2d.command > epsilon/art/previews/round-44-charlie-pixel-cohesion/interactive-v4.txt 2>&1
ps -axo pid,etime,args | rg head_led_workshop.tscn; inspect native startup log
python3 history/tools/history.py build
python3 tools/factory.py verify --session charlie-pixel-cohesion-v1
```

## Videos

### matched-turn-v3.mp4

<video controls preload="metadata" src="../assets/1d/1d9810e6ee5eb2ce76222e30761dcf3fe25d44cfec67a965a926d610de91b3a4.mp4" poster="../assets/1c/1cae09afc9a29d06643d14365fb7ba2fbd70b876913f0a454f41faf402973d9e.png"></video>

[Open video](../assets/1d/1d9810e6ee5eb2ce76222e30761dcf3fe25d44cfec67a965a926d610de91b3a4.mp4)

Live source: [versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/matched-turn-v3.mp4](../../versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/matched-turn-v3.mp4)

### matched-turn-v4.mp4

<video controls preload="metadata" src="../assets/df/df372d64133ab45f32ed471e5997f85a08be45dbe7ae36995bf8be07951e504c.mp4" poster="../assets/81/81c969ef959f7676cd6832d38b27aaa68bb1ec1774318dc90f29e8bdf2540249.png"></video>

[Open video](../assets/df/df372d64133ab45f32ed471e5997f85a08be45dbe7ae36995bf8be07951e504c.mp4)

Live source: [versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/matched-turn-v4.mp4](../../versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/matched-turn-v4.mp4)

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

### godot-pose-v10.png

![godot-pose-v10.png](../assets/c3/c34ef9161a0bc0a5d958d887b08b5356fb8e2afa684ed0404e74b90f0cb7702c.png)

Live source: [versions/epsilon/art/previews/round-17-arena/reference-pose/godot-pose-v10.png](../../versions/epsilon/art/previews/round-17-arena/reference-pose/godot-pose-v10.png)

### before-v1.png

![before-v1.png](../assets/17/17429c9af025296536b23f982d5b0b5db78255b7a0bd05a953bd04fa5d1d51d0.png)

Live source: [versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/before-v1.png](../../versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/before-v1.png) · [versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/before-v2.png](../../versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/before-v2.png) · [versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/before-v3.png](../../versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/before-v3.png) · [versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/before-v4.png](../../versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/before-v4.png)

### comparison-v1.png

![comparison-v1.png](../assets/9f/9fb881bc887a23eafafa7da3a7a611bee9ec97a9633153e309c77bedf6ca18b5.png)

Live source: [versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/comparison-v1.png](../../versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/comparison-v1.png)

### comparison-v2.png

![comparison-v2.png](../assets/4b/4baca6c228a188ca969e31ce7747e3329b90e314500148b48d22dab4156d747f.png)

Live source: [versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/comparison-v2.png](../../versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/comparison-v2.png) · [versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/comparison-v3.png](../../versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/comparison-v3.png)

### comparison-v4.png

![comparison-v4.png](../assets/1a/1a8c0b435a4d3a76d2fa435e792b5fe499c67eeb31252dec014fa4a79637e57b.png)

Live source: [versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/comparison-v4.png](../../versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/comparison-v4.png)

### detail-4x-v1.png

![detail-4x-v1.png](../assets/2e/2ecb582b8a5bf58bbdad416667cb6fd9fd0d830e4c8ca5c091bcbb10680d12de.png)

Live source: [versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/detail-4x-v1.png](../../versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/detail-4x-v1.png)

### detail-4x-v2.png

![detail-4x-v2.png](../assets/94/9497caf840b136ef8738e2b43efafd15a8133026c795304a9f6564a8d9c5743b.png)

Live source: [versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/detail-4x-v2.png](../../versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/detail-4x-v2.png)

### detail-4x-v3.png

![detail-4x-v3.png](../assets/bc/bc5f534fd11a3ebadae5337a07ed39038621007e29c848df0745745763639d37.png)

Live source: [versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/detail-4x-v3.png](../../versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/detail-4x-v3.png)

### detail-4x-v4.png

![detail-4x-v4.png](../assets/40/408c7a48b980118260433968195a815ada9741f9263b94f9f7a44f0f475d178d.png)

Live source: [versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/detail-4x-v4.png](../../versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/detail-4x-v4.png)

### directions-v1.png

![directions-v1.png](../assets/64/647c9329a80e43d4a212cef701ff6fd9fd23b45e559abf4925fe3943f228604a.png)

Live source: [versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/directions-v1.png](../../versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/directions-v1.png)

### directions-v2.png

![directions-v2.png](../assets/51/51934b8d9be2d73b142008ef7fc9b8e49537f69e17d415b4b824c2c2e2a67805.png)

Live source: [versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/directions-v2.png](../../versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/directions-v2.png) · [versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/directions-v3.png](../../versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/directions-v3.png)

### directions-v4.png

![directions-v4.png](../assets/9f/9f8f0733d4174cc337759f96c336d90f3628a44974e7bb37a33be9230ca3c65c.png)

Live source: [versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/directions-v4.png](../../versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/directions-v4.png)

### matched-turn-v3.proof.png

![matched-turn-v3.proof.png](../assets/1c/1cae09afc9a29d06643d14365fb7ba2fbd70b876913f0a454f41faf402973d9e.png)

Live source: [versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/matched-turn-v3.proof.png](../../versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/matched-turn-v3.proof.png)

### matched-turn-v4.proof.png

![matched-turn-v4.proof.png](../assets/81/81c969ef959f7676cd6832d38b27aaa68bb1ec1774318dc90f29e8bdf2540249.png)

Live source: [versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/matched-turn-v4.proof.png](../../versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/matched-turn-v4.proof.png)

### matched-v1.png

![matched-v1.png](../assets/23/232882e902455d03e88695367b82b242c508080fabea00ba4db7a4dac0707bfd.png)

Live source: [versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/matched-v1.png](../../versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/matched-v1.png)

### matched-v2.png

![matched-v2.png](../assets/5d/5df190d8b4de2ac01cefed5f119f219124e2f017c700dca4d909f61e4e6c0ad9.png)

Live source: [versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/matched-v2.png](../../versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/matched-v2.png) · [versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/matched-v3.png](../../versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/matched-v3.png)

### matched-v4.png

![matched-v4.png](../assets/ca/cac9b9b0817607d6c7548fc7db826b5e8885cd0a4c2f41bb0665291b64bc2903.png)

Live source: [versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/matched-v4.png](../../versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/matched-v4.png)

### workshop-v3.png

![workshop-v3.png](../assets/8b/8be033966a05221424cf56cf0c6704de6119bc0e4c6ddb5b5d8dac83ae59548e.png)

Live source: [versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/workshop-v3.png](../../versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/workshop-v3.png)

### workshop-v4.png

![workshop-v4.png](../assets/65/650fe50b52740e5d370ca9696a4a4d3e3f07c94e99e675681741c860fda4c8d0.png)

Live source: [versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/workshop-v4.png](../../versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/workshop-v4.png)

## Sources, prompts and reports

- [ART-DIRECTION.md](../assets/e6/e6c1bcc08015bd79b20bcad785368335aeeb95eb56599b27ee3dc0be0802ed0e.md.txt) — [versions/epsilon/ART-DIRECTION.md](../../versions/epsilon/ART-DIRECTION.md)
- [COORDINATION.md](../assets/7d/7d79744fa7165b304dbf47c21954efb612136b40394418b20a1cf739c9e1fda4.md.txt) — [versions/epsilon/COORDINATION.md](../../versions/epsilon/COORDINATION.md)
- [PLAN.md](../assets/4a/4a2735f264d00d86f3c87c2dad5dd27e6a63b0ae2333072fbcbc2bf1d709154d.md.txt) — [versions/epsilon/PLAN.md](../../versions/epsilon/PLAN.md)
- [PRODUCTION.md](../assets/3e/3e111b57c7690ae47c3333eeeb6a40e71e895f7634f40dc15e5784d2d3b1c462.md.txt) — [versions/epsilon/PRODUCTION.md](../../versions/epsilon/PRODUCTION.md)
- [README.md](../assets/9f/9fe459653d93daa4f51692e7bdd6e0dbf81c644e262dc01d3c9966242e46c994.md.txt) — [versions/epsilon/README.md](../../versions/epsilon/README.md)
- [manifest.json](../assets/67/67bc46c1502515398aa3dc4546178ce486a3d95962d657fa0a65cb73bb96b7c1.json) — [versions/epsilon/art/exports/snake-rig-v7/manifest.json](../../versions/epsilon/art/exports/snake-rig-v7/manifest.json)
- [README.md](../assets/5e/5e081fd241cf469be9c58a408104dc696210bd172cab8b6f211628f8220fa03d.md.txt) — [versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/README.md](../../versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/README.md)
- [test_arena_motion_path.txt](../assets/60/602c5ebef9a92f4eac7cf814c475f31188aeb30e4824119d1bec2968706e6cb3.txt) — [versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/engine-checks-v1/test_arena_motion_path.txt](../../versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/engine-checks-v1/test_arena_motion_path.txt)
- [test_arena_motion_review.txt](../assets/a4/a4d92d6dd7b5ae868f171856cf268aeeef6f7e9daa70e27fb8e4cef21bd40c25.txt) — [versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/engine-checks-v1/test_arena_motion_review.txt](../../versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/engine-checks-v1/test_arena_motion_review.txt)
- [test_arena_review.txt](../assets/3e/3e0d9f97c762cced0cda12fab9ecf454a5d06a05b473bfa8005c02e4489b9202.txt) — [versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/engine-checks-v1/test_arena_review.txt](../../versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/engine-checks-v1/test_arena_review.txt)
- [test_arena_review_v2.txt](../assets/7e/7e1262605539457f60b2b027cfd72b12d20d33b4adaa39a0853cb41744a4d873.txt) — [versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/engine-checks-v1/test_arena_review_v2.txt](../../versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/engine-checks-v1/test_arena_review_v2.txt)
- [test_arena_review_v3.txt](../assets/ca/cada8106f22eb510b4aa54d6c22bb68cc9a3dbae0fec5264dd7f220174f9e2f9.txt) — [versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/engine-checks-v1/test_arena_review_v3.txt](../../versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/engine-checks-v1/test_arena_review_v3.txt)
- [test_arena_review_v4.txt](../assets/15/156c1b960bd7e6b9ff3bc51d348ea89168c6b4905f4720b1c94270216d3eae4d.txt) — [versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/engine-checks-v1/test_arena_review_v4.txt](../../versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/engine-checks-v1/test_arena_review_v4.txt)
- [test_coordinated_head.txt](../assets/fb/fbe21a34a0e656e9c504b9c9d1e4c58c0352cc8e7b50045936b75f1920671be7.txt) — [versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/engine-checks-v1/test_coordinated_head.txt](../../versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/engine-checks-v1/test_coordinated_head.txt)
- [test_coordination.txt](../assets/b1/b17eff498a2e4b6a9469a991419f991e7da8be8c77f90cf0a5f3e89c926cb1e3.txt) — [versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/engine-checks-v1/test_coordination.txt](../../versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/engine-checks-v1/test_coordination.txt)
- [test_directional_review.txt](../assets/5d/5d3947b02d8f0da836e9d129653870bf9263948e54f8075e6755e40c774bbc2f.txt) — [versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/engine-checks-v1/test_directional_review.txt](../../versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/engine-checks-v1/test_directional_review.txt)
- [test_food_library.txt](../assets/a0/a045cb0741ed15b0b9cf59b46159d42704e77f1a849d5112a48cd817fe46d430.txt) — [versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/engine-checks-v1/test_food_library.txt](../../versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/engine-checks-v1/test_food_library.txt)
- [test_neck_shoulder.txt](../assets/a3/a3b830f44226a3d9ccc6973353d0ad5b85c2ae11be31f0debb1f1b299d395c11.txt) — [versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/engine-checks-v1/test_neck_shoulder.txt](../../versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/engine-checks-v1/test_neck_shoulder.txt)
- [test_reference_scene.txt](../assets/b4/b4158d89567f209c32bf9070dfad4bd2a17251e1365f7466f003f2ab34e8094e.txt) — [versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/engine-checks-v1/test_reference_scene.txt](../../versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/engine-checks-v1/test_reference_scene.txt)
- [test_snake_approved_head.txt](../assets/8b/8b9f2958fb4ed409f355cd1143e5754be3a3c7bee9aa93f864af854a2334b343.txt) — [versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/engine-checks-v1/test_snake_approved_head.txt](../../versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/engine-checks-v1/test_snake_approved_head.txt)
- [test_snake_motion_path.txt](../assets/5e/5ea9e49a6e675cb44787e0341abffc42c186b9c0b29e627165837088a2907480.txt) — [versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/engine-checks-v1/test_snake_motion_path.txt](../../versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/engine-checks-v1/test_snake_motion_path.txt)
- [test_snake_rig.txt](../assets/b3/b327711db53d1147aedc88fe8a2ac46874e252503d5a2100b386dc2f17b06c4e.txt) — [versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/engine-checks-v1/test_snake_rig.txt](../../versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/engine-checks-v1/test_snake_rig.txt)
- [test_snake_skin_cloth.txt](../assets/79/7974f6976ea25d81814374f2b249e1c4aa7c83662cc1bba341ec43ddb8ac8956.txt) — [versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/engine-checks-v1/test_snake_skin_cloth.txt](../../versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/engine-checks-v1/test_snake_skin_cloth.txt)
- [test_sprite_lab.txt](../assets/83/831da679c0d10eb3c90be1b1c16cf312e400b2a017b4d8fd9cb88f7691735532.txt) — [versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/engine-checks-v1/test_sprite_lab.txt](../../versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/engine-checks-v1/test_sprite_lab.txt)
- [test_web_review.txt](../assets/55/55f9001a759a75377b1a9f2ec3c722bffe092a4d37d5a35e204f3ecdeb81e269.txt) — [versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/engine-checks-v1/test_web_review.txt](../../versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/engine-checks-v1/test_web_review.txt)
- [frame-archives-v1.json](../assets/00/00de01f528aaec80e049fdfb04346a6543a12b3abe4d4c9ec85156a044c8d030.json) — [versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/frame-archives-v1.json](../../versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/frame-archives-v1.json)
- [frame-archives-v4.json](../assets/ef/eff7eb61ff30a21d3700e4eac997cfc21c751529d38b1e608d541bd9b3a066cb.json) — [versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/frame-archives-v4.json](../../versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/frame-archives-v4.json)
- [interactive-process-v4.txt](../assets/3d/3df59a1ad7492bd341e6aade7065627a6b13ddd69c02ffcfcb6c5bd806ebdf7c.txt) — [versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/interactive-process-v4.txt](../../versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/interactive-process-v4.txt)
- [interactive-v4.txt](../assets/19/190eab1935622df5f41b58d9710e7273fbd78f7ab1fea5d2815f3605249ad3b8.txt) — [versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/interactive-v4.txt](../../versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/interactive-v4.txt)
- [matched-turn-v3.json](../assets/8c/8cc59af1b5b42cc61bad655cdfb4056ceb3c16195bed5585a805b2e33e81cb40.json) — [versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/matched-turn-v3.json](../../versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/matched-turn-v3.json)
- [matched-turn-v4.json](../assets/a4/a485333e911022a238814765cbc7223b195efda4eb4cf97208cbde538f910fe0.json) — [versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/matched-turn-v4.json](../../versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/matched-turn-v4.json)
- [native-checks-v1.json](../assets/6f/6f7e1dd26b64a4f2d0478c6109e6096821d7604db29f17a06c9821d6c08a945e.json) — [versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/native-checks-v1.json](../../versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/native-checks-v1.json)
- [native-checks-v2.json](../assets/0d/0df94d2c779617ebcec0347ac070646b1447f321504ae1c0d1feaa94c724b592.json) — [versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/native-checks-v2.json](../../versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/native-checks-v2.json) · [versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/native-checks-v3.json](../../versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/native-checks-v3.json) · [versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/native-checks-v4.json](../../versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/native-checks-v4.json)
- [native-frames-v1.zip](../assets/62/62a3e34ebc79103f51047fcdbed10e4771b95358ad6a428fe4c2bba60c7df7c2.zip) — [versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/native-frames-v1.zip](../../versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/native-frames-v1.zip)
- [native-frames-v2.zip](../assets/e2/e25188637d6a6f183ddb2bc35abedcfd450b4a9a0bed761d46d9e381114b0fb1.zip) — [versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/native-frames-v2.zip](../../versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/native-frames-v2.zip)
- [native-frames-v3.zip](../assets/de/decc9db64b64d30c7011950544b5365f12d7fd72f1023db0a771b46fa6de4121.zip) — [versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/native-frames-v3.zip](../../versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/native-frames-v3.zip)
- [native-frames-v4.zip](../assets/4a/4a0cfa307a34ebc315240855cf501bad7b63f85d5e2bb0f643dc9225ae77859d.zip) — [versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/native-frames-v4.zip](../../versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/native-frames-v4.zip)
- [native-v1.txt](../assets/50/5073ccec00cf62eb79358c397a9f30fd0bfc6af0eb9fae22d0a5020900f9ca4c.txt) — [versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/native-v1.txt](../../versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/native-v1.txt)
- [native-v2.txt](../assets/90/90553c8fa3359d4b5ab70d3bcf5f05c94faac107dbb3276d2f01414c95e8bba7.txt) — [versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/native-v2.txt](../../versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/native-v2.txt)
- [native-v3.txt](../assets/9e/9ef5d74574c19acd105b646e98d22fff60100845ba3c76fe72042e1997180acb.txt) — [versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/native-v3.txt](../../versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/native-v3.txt)
- [native-v4.txt](../assets/0f/0f0f166c0ef503badd72f4aaf3bbf10c4a636488cf3be3be3375e9982c3a6562.txt) — [versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/native-v4.txt](../../versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/native-v4.txt)
- [review-baseline-v1.json](../assets/c2/c2e1abffca790feca491e9f3b1f8753036adfd110f7cca149bdf7e061ba99f4c.json) — [versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/review-baseline-v1.json](../../versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/review-baseline-v1.json)
- [review-material-checks-v1.json](../assets/37/377f34aa1984b038cfc2ff353756c73da2d2df8eb022d912261f7496d28e0043.json) — [versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/review-material-checks-v1.json](../../versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/review-material-checks-v1.json)
- [review-material-checks-v2.json](../assets/ca/ca883d892f2130a35546138c46163129f3304df667dcdf403ab07750447fa1b3.json) — [versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/review-material-checks-v2.json](../../versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/review-material-checks-v2.json)
- [review-material-checks-v3.json](../assets/f8/f85771d99e0951ced87134348f8b7ba20d43816ecdfbb1c30c39a102f6229b6b.json) — [versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/review-material-checks-v3.json](../../versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/review-material-checks-v3.json) · [versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/review-material-checks-v4.json](../../versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/review-material-checks-v4.json)
- [review-material-run-v1.txt](../assets/a2/a2f196cc3a7703cc179588e39198b25ad91b8543dc3483448e29d69641e82cf5.txt) — [versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/review-material-run-v1.txt](../../versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/review-material-run-v1.txt)
- [review-material-run-v2.txt](../assets/57/57d1d752c4fd56a3f40e3826a5bfcbbbbef551dd48514ca0a75fc3130b13f42a.txt) — [versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/review-material-run-v2.txt](../../versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/review-material-run-v2.txt)
- [review-material-run-v3.txt](../assets/7b/7b5d5d4c43f72adf1776d0b386037cc354fb885bff87d9a14b12a9651d348d57.txt) — [versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/review-material-run-v3.txt](../../versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/review-material-run-v3.txt)
- [review-material-run-v4.txt](../assets/7d/7d8ac0e10679406202261f624b703d924d5113239f52e7c4d70e626f4bc7c774.txt) — [versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/review-material-run-v4.txt](../../versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/review-material-run-v4.txt)
- [review-preservation-v1.json](../assets/47/474fc1db6bbf63aa32d9ae04454e69e000f4fbb3750c0f3f4851ab83c25f2b5c.json) — [versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/review-preservation-v1.json](../../versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/review-preservation-v1.json)
- [review-visual-v2.json](../assets/21/215ed25d31c6be36118fac7ea1a4e8f20a6d524b44f75a5e141e31d4b696c689.json) — [versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/review-visual-v2.json](../../versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/review-visual-v2.json)
- [review-visual-v4.json](../assets/24/242fe8dcb8d4362b90da4f94e8459f1ce92d8ca732ef86467d0897c00b284ca1.json) — [versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/review-visual-v4.json](../../versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/review-visual-v4.json)
- [shader-before-contrast-v3.gdshader](../assets/f5/f594665e872f1a33398daae6f328436bf8803bc6ecb62b5ec7e33cacd593464b.gdshader) — [versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/shader-before-contrast-v3.gdshader](../../versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/shader-before-contrast-v3.gdshader)
- [suites-v1.txt](../assets/14/14995dd8b7a937e92fd458477be0922ac737622d764397e3bc82456f5befb591.txt) — [versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/suites-v1.txt](../../versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/suites-v1.txt)
- [trial-v1-head_led_palette.gd](../assets/6a/6ab8a9b4d8c1fbfc07cece1f304c194c27ce07733acb25b0d458959473feaaf8.gd) — [versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/trial-v1-head_led_palette.gd](../../versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/trial-v1-head_led_palette.gd)
- [trial-v1-head_led_palette.gdshader](../assets/08/08a0457bb538f06c9e027cede5ca597b3164df95158be3f6600ed97197ee81de.gdshader) — [versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/trial-v1-head_led_palette.gdshader](../../versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/trial-v1-head_led_palette.gdshader)
- [workshop-v3.txt](../assets/70/708d015e3cdf0b862985a5a2641747444cc903d384965c6852dda427150b5026.txt) — [versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/workshop-v3.txt](../../versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/workshop-v3.txt)
- [workshop-v4.txt](../assets/b9/b98b4101c9399a8020694129b6785c8e2f40daaad894f3bcffc23393c5d67acc.txt) — [versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/workshop-v4.txt](../../versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/workshop-v4.txt)
- [head_led_palette.gd](../assets/3c/3c0995e747b6a956b35999b59503a93a8018f99337615567f1db8991f62e5975.gd) — [versions/epsilon/presentation/charlie2d/head_led_palette.gd](../../versions/epsilon/presentation/charlie2d/head_led_palette.gd)
- [head_led_palette.gdshader](../assets/50/50f775944106e793bb6904abea3d756e54f483266384fb6deab951f1a4695268.gdshader) — [versions/epsilon/presentation/charlie2d/head_led_palette.gdshader](../../versions/epsilon/presentation/charlie2d/head_led_palette.gdshader)
- [head_led_path.gd](../assets/b7/b7fdfd332cd41cbad28d72f789c0c12ef8dd65f50c2097a7793a38875d988d5e.gd) — [versions/epsilon/presentation/charlie2d/head_led_path.gd](../../versions/epsilon/presentation/charlie2d/head_led_path.gd)
- [head_led_rig.gd](../assets/00/00176521b012e0c6ac420544146552306a8fb9b6649ee4be739cc5246bfe64a9.gd) — [versions/epsilon/presentation/charlie2d/head_led_rig.gd](../../versions/epsilon/presentation/charlie2d/head_led_rig.gd)
- [head_led_workshop.gd](../assets/78/78ec45198e9ebded16824a4c0806ed82727c07bc9d813610d3b64ad07aeb8d75.gd) — [versions/epsilon/presentation/charlie2d/head_led_workshop.gd](../../versions/epsilon/presentation/charlie2d/head_led_workshop.gd)
- [perspective_skin.gdshader](../assets/e5/e599ae82afe940918c6eedfdcc02af793949273a651bafb9e0307ada3da9864b.gdshader) — [versions/epsilon/presentation/charlie2d/perspective_skin.gdshader](../../versions/epsilon/presentation/charlie2d/perspective_skin.gdshader)
- [capture_pixel_cohesion.gd](../assets/c8/c81b1eda2b4d391e0ee2bc026f5dd61c7aedca1f7f1c953b785fc41819f5d15a.gd) — [versions/epsilon/tests/capture_pixel_cohesion.gd](../../versions/epsilon/tests/capture_pixel_cohesion.gd)
- [test_pixel_cohesion.gd](../assets/99/99c4a3317059bcc8ec15197ea8e0f646d80a020c9049ed071449918321bd3528.gd) — [versions/epsilon/tests/test_pixel_cohesion.gd](../../versions/epsilon/tests/test_pixel_cohesion.gd)
- [charlie_pixel_cohesion_archive.py](../assets/93/93fc85bce065f7dc9b8c7714db7c50da3a42a73e3a20681180c0a5976c25ebbc.py) — [versions/epsilon/tools/charlie_pixel_cohesion_archive.py](../../versions/epsilon/tools/charlie_pixel_cohesion_archive.py)
- [charlie_pixel_cohesion_workshop.gd](../assets/6f/6f10e3dcee9357c9a3fd99e236637181997d014f93e298a6b0ddc2a09fc809dc.gd) — [versions/epsilon/tools/charlie_pixel_cohesion_workshop.gd](../../versions/epsilon/tools/charlie_pixel_cohesion_workshop.gd)
- [encode_coordination_video.swift](../assets/7e/7e2eee6058dfde2bd698382e8e92db60d3dfec93036bf1568685a28e257a1d5a.swift) — [versions/epsilon/tools/encode_coordination_video.swift](../../versions/epsilon/tools/encode_coordination_video.swift)

## Related documentation

- [Open updated prototype](../../versions/epsilon/tools/launchers/Launch-charlie-2d.command)
- [Native before/after comparison](../../versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/comparison-v4.png)
- [Close-up comparison](../../versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/detail-4x-v4.png)
- [Matched turn replay](../../versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/matched-turn-v4.mp4)
- [Controls, versions, checks and limits](../../versions/epsilon/art/previews/round-44-charlie-pixel-cohesion/README.md)

## Archive record

132 source files, 123 distinct file contents. [Entry metadata](../entries/r24-11-charlie-pixel-cohesion-v1.json) · [Snapshot hashes and provenance](../index.json)
