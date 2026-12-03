# Restore the artwork-like shadow beneath Charlie’s body

[Main changelog](../../CHANGELOG.md) · [History guide](../README.md) · [Previous change](r24-23-charlie-artwork-outline-v1.md) · [Next change](r24-24-charlie-body-shadow-review-notes.md)

Expose a continuous supporting band below the cream belly while retaining the map’s darkness and pixel treatment.

Status: review pending. Change date: 2026-11-29.

Files first archived on 2026-11-29. This page displays immutable snapshots; source links open working files.

## What changed

The user identified the remaining body/head shadow imbalance and requested an artwork-like visible body shadow, identical map darkness/pixelisation, before/after evidence and documentation. Matching opacity alone had left most body coverage hidden.

Use full-width body cast instead of90%, with a5px south offset instead of2. Blend into the unchanged head footprint through the actual raised neck. Decouple true ground contact from displaced cast coverage, retaining one bounded final opacity pass, map plum/3×3 stepped palette and source art/movement. No head darkening or body elevation is used to compensate.

Native same-pose before/after, full-map stills, opposite turns, headings, short/long bodies and lifts are retained. An8second24fps movie has192 archived lossless source frames. The same exposed-floor probe beneath the cream body increases from36 to252 nonzero shadow pixels; darkness/pixel palette remains unchanged.

Art direction, plan and main README make visible artwork-like footprint and map rendering mandatory art requirements. The continuous jaw/belly alignment defect remains deferred. Native engineering evidence is separate from artistic approval and Web/phone acceptance.

## Verification

PASS component76519checks/384poses; final native32headings/94563nonzeroalpha/max209of255/sharedpalette/exact3x3blocks/expanded exposed belly band/pause/toggle/unchanged shadow-off actor.18requiredsuites pass.292protectedfiles unchanged; runtime hashes stable.192PNG archive and8second H264 verified. Restricted component run produced known macOS CA diagnostic but geometry completed; native/full checks outside sandbox. Native Mac only; final art and Web/phone acceptance remain open.

```sh
python3 tools/factory.py start charlie-body-shadow-footprint-v1 --scope (owned code, tests, docs, media and entry)
epsilon/tools/godot.sh --headless --path epsilon --script res://tests/test_map_shadow.gd -- --revision=v1
epsilon/tools/godot.sh --path epsilon --script res://tests/capture_body_shadow.gd -- --revision=body-v1 --quick
epsilon/tools/godot.sh --path epsilon --script res://tests/capture_body_shadow.gd -- --revision=body-v2
SINAPS_CHECK_REPORT_DIR=epsilon/art/previews/round-55-charlie-body-shadow/engine-checks-v1 epsilon/tools/check_godot.sh
swift -module-cache-path /tmp/sinaps-2d-swift-cache epsilon/tools/encode_coordination_video.swift /tmp/sinaps-body-shadow-body-v2 epsilon/art/previews/round-55-charlie-body-shadow/body-shadow-v1.mp4 24
Python ZIP CRC/byte verification, baseline protected artwork SHA256 and post-capture runtime stability
epsilon/Launch-arena.command; inspect clean native startup log
python3 history/tools/history.py build
python3 tools/factory.py verify --session charlie-body-shadow-footprint-v1
```

## Videos

### body-shadow-v1.mp4

<video controls preload="metadata" src="../assets/1a/1ada21f7f126bcce17eb49e642830d87d981efa9b5b5537de8ac092dc42284d5.mp4" poster="../assets/52/5241834c8461dd111271602e80679f741879c3f92018ab2d5156c3c857fd17a3.png"></video>

[Open video](../assets/1a/1ada21f7f126bcce17eb49e642830d87d981efa9b5b5537de8ac092dc42284d5.mp4)

Live source: [versions/epsilon/art/previews/round-55-charlie-body-shadow/body-shadow-v1.mp4](../../versions/epsilon/art/previews/round-55-charlie-body-shadow/body-shadow-v1.mp4)

## Images and artwork

### body-shadow-v1.proof.png

![body-shadow-v1.proof.png](../assets/52/5241834c8461dd111271602e80679f741879c3f92018ab2d5156c3c857fd17a3.png)

Live source: [versions/epsilon/art/previews/round-55-charlie-body-shadow/body-shadow-v1.proof.png](../../versions/epsilon/art/previews/round-55-charlie-body-shadow/body-shadow-v1.proof.png)

### review-angle--45-4x-body-v1.png

![review-angle--45-4x-body-v1.png](../assets/44/447d4bc9389462a7bad52527a10bd02489f226b20a9413377e1b9f3c4ad98547.png)

Live source: [versions/epsilon/art/previews/round-55-charlie-body-shadow/review-angle--45-4x-body-v1.png](../../versions/epsilon/art/previews/round-55-charlie-body-shadow/review-angle--45-4x-body-v1.png) · [versions/epsilon/art/previews/round-55-charlie-body-shadow/review-angle--45-4x-body-v2.png](../../versions/epsilon/art/previews/round-55-charlie-body-shadow/review-angle--45-4x-body-v2.png)

### review-angle--90-4x-body-v1.png

![review-angle--90-4x-body-v1.png](../assets/05/052fe169b7aed5349dc65c8a527786e3feed8814da4f63edc7bcdaa9a12b5dd5.png)

Live source: [versions/epsilon/art/previews/round-55-charlie-body-shadow/review-angle--90-4x-body-v1.png](../../versions/epsilon/art/previews/round-55-charlie-body-shadow/review-angle--90-4x-body-v1.png) · [versions/epsilon/art/previews/round-55-charlie-body-shadow/review-angle--90-4x-body-v2.png](../../versions/epsilon/art/previews/round-55-charlie-body-shadow/review-angle--90-4x-body-v2.png)

### review-angle-180-4x-body-v1.png

![review-angle-180-4x-body-v1.png](../assets/00/0025a3a6ec0c97cd34ea11358cbb41ba68f60a5c0e107ed12154b16ab79c9e5b.png)

Live source: [versions/epsilon/art/previews/round-55-charlie-body-shadow/review-angle-180-4x-body-v1.png](../../versions/epsilon/art/previews/round-55-charlie-body-shadow/review-angle-180-4x-body-v1.png) · [versions/epsilon/art/previews/round-55-charlie-body-shadow/review-angle-180-4x-body-v2.png](../../versions/epsilon/art/previews/round-55-charlie-body-shadow/review-angle-180-4x-body-v2.png)

### review-angle-45-4x-body-v1.png

![review-angle-45-4x-body-v1.png](../assets/af/af04a18f3c59cb99a15ef80d17f41d6bbb90dc08bf851f2d68bc164595c73d64.png)

Live source: [versions/epsilon/art/previews/round-55-charlie-body-shadow/review-angle-45-4x-body-v1.png](../../versions/epsilon/art/previews/round-55-charlie-body-shadow/review-angle-45-4x-body-v1.png) · [versions/epsilon/art/previews/round-55-charlie-body-shadow/review-angle-45-4x-body-v2.png](../../versions/epsilon/art/previews/round-55-charlie-body-shadow/review-angle-45-4x-body-v2.png)

### review-angle-90-4x-body-v1.png

![review-angle-90-4x-body-v1.png](../assets/b4/b4dd960f897c6732def024136b54ac3acd47a178ab24880f0f277df51d19b1db.png)

Live source: [versions/epsilon/art/previews/round-55-charlie-body-shadow/review-angle-90-4x-body-v1.png](../../versions/epsilon/art/previews/round-55-charlie-body-shadow/review-angle-90-4x-body-v1.png) · [versions/epsilon/art/previews/round-55-charlie-body-shadow/review-angle-90-4x-body-v2.png](../../versions/epsilon/art/previews/round-55-charlie-body-shadow/review-angle-90-4x-body-v2.png)

### review-east-before-after-4x-body-v1.png

![review-east-before-after-4x-body-v1.png](../assets/75/757c976bc4ab60dc12b1ff7b0c08b500b33bd188682f80843e2cb32c62406820.png)

Live source: [versions/epsilon/art/previews/round-55-charlie-body-shadow/review-east-before-after-4x-body-v1.png](../../versions/epsilon/art/previews/round-55-charlie-body-shadow/review-east-before-after-4x-body-v1.png) · [versions/epsilon/art/previews/round-55-charlie-body-shadow/review-east-before-after-4x-body-v2.png](../../versions/epsilon/art/previews/round-55-charlie-body-shadow/review-east-before-after-4x-body-v2.png)

### review-length-1-4x-body-v1.png

![review-length-1-4x-body-v1.png](../assets/fe/fea6be27ccd72db6148e0894237e71e4b5717c6fd5dae2840270fc8368de5076.png)

Live source: [versions/epsilon/art/previews/round-55-charlie-body-shadow/review-length-1-4x-body-v1.png](../../versions/epsilon/art/previews/round-55-charlie-body-shadow/review-length-1-4x-body-v1.png) · [versions/epsilon/art/previews/round-55-charlie-body-shadow/review-length-1-4x-body-v2.png](../../versions/epsilon/art/previews/round-55-charlie-body-shadow/review-length-1-4x-body-v2.png)

### review-length-10-4x-body-v1.png

![review-length-10-4x-body-v1.png](../assets/60/6040994f5b76d0a815310d93c11070b75081b0b9f5ecf0da9181ace1784fb7b7.png)

Live source: [versions/epsilon/art/previews/round-55-charlie-body-shadow/review-length-10-4x-body-v1.png](../../versions/epsilon/art/previews/round-55-charlie-body-shadow/review-length-10-4x-body-v1.png) · [versions/epsilon/art/previews/round-55-charlie-body-shadow/review-length-10-4x-body-v2.png](../../versions/epsilon/art/previews/round-55-charlie-body-shadow/review-length-10-4x-body-v2.png)

### review-length-2-4x-body-v1.png

![review-length-2-4x-body-v1.png](../assets/00/001213de4e323d8a040058cdcf1ba8e32140b474df38cf84f0dce86086fa3149.png)

Live source: [versions/epsilon/art/previews/round-55-charlie-body-shadow/review-length-2-4x-body-v1.png](../../versions/epsilon/art/previews/round-55-charlie-body-shadow/review-length-2-4x-body-v1.png) · [versions/epsilon/art/previews/round-55-charlie-body-shadow/review-length-2-4x-body-v2.png](../../versions/epsilon/art/previews/round-55-charlie-body-shadow/review-length-2-4x-body-v2.png)

### review-lift-0-4x-body-v1.png

![review-lift-0-4x-body-v1.png](../assets/d4/d46b0f564fce5bd6376ade962bd4ffa68efcaafa634f082bf26526611ca46a43.png)

Live source: [versions/epsilon/art/previews/round-55-charlie-body-shadow/review-lift-0-4x-body-v1.png](../../versions/epsilon/art/previews/round-55-charlie-body-shadow/review-lift-0-4x-body-v1.png) · [versions/epsilon/art/previews/round-55-charlie-body-shadow/review-lift-0-4x-body-v2.png](../../versions/epsilon/art/previews/round-55-charlie-body-shadow/review-lift-0-4x-body-v2.png)

### review-lift-12-4x-body-v1.png

![review-lift-12-4x-body-v1.png](../assets/1d/1ddd509fce80a628ad6a3d9077da4afd487c93943cb7806100a1652cd31553a0.png)

Live source: [versions/epsilon/art/previews/round-55-charlie-body-shadow/review-lift-12-4x-body-v1.png](../../versions/epsilon/art/previews/round-55-charlie-body-shadow/review-lift-12-4x-body-v1.png) · [versions/epsilon/art/previews/round-55-charlie-body-shadow/review-lift-12-4x-body-v2.png](../../versions/epsilon/art/previews/round-55-charlie-body-shadow/review-lift-12-4x-body-v2.png)

### review-map-after-body-v1.png

![review-map-after-body-v1.png](../assets/63/63c1d85328444186937543807f00e1ca908b020dbec269c0a4e03b9b6bdbf298.png)

Live source: [versions/epsilon/art/previews/round-55-charlie-body-shadow/review-map-after-body-v1.png](../../versions/epsilon/art/previews/round-55-charlie-body-shadow/review-map-after-body-v1.png) · [versions/epsilon/art/previews/round-55-charlie-body-shadow/review-map-after-body-v2.png](../../versions/epsilon/art/previews/round-55-charlie-body-shadow/review-map-after-body-v2.png)

### review-map-before-body-v1.png

![review-map-before-body-v1.png](../assets/ec/ece86e931d517face76bad7a55168386ca94609ad582f3721552a04e12c33613.png)

Live source: [versions/epsilon/art/previews/round-55-charlie-body-shadow/review-map-before-body-v1.png](../../versions/epsilon/art/previews/round-55-charlie-body-shadow/review-map-before-body-v1.png) · [versions/epsilon/art/previews/round-55-charlie-body-shadow/review-map-before-body-v2.png](../../versions/epsilon/art/previews/round-55-charlie-body-shadow/review-map-before-body-v2.png)

### review-turn-left-4x-body-v1.png

![review-turn-left-4x-body-v1.png](../assets/5b/5bd3875a7f530bea01f02e41bef2793bab18b37d374ac72c1353ce2b8d73273d.png)

Live source: [versions/epsilon/art/previews/round-55-charlie-body-shadow/review-turn-left-4x-body-v1.png](../../versions/epsilon/art/previews/round-55-charlie-body-shadow/review-turn-left-4x-body-v1.png) · [versions/epsilon/art/previews/round-55-charlie-body-shadow/review-turn-left-4x-body-v2.png](../../versions/epsilon/art/previews/round-55-charlie-body-shadow/review-turn-left-4x-body-v2.png)

### review-turn-right-4x-body-v1.png

![review-turn-right-4x-body-v1.png](../assets/ff/ff30d4248c9b2fa76af9a3f8fe3a5cc6b35599d0aa4ac2e9f151f03f34bc021a.png)

Live source: [versions/epsilon/art/previews/round-55-charlie-body-shadow/review-turn-right-4x-body-v1.png](../../versions/epsilon/art/previews/round-55-charlie-body-shadow/review-turn-right-4x-body-v1.png) · [versions/epsilon/art/previews/round-55-charlie-body-shadow/review-turn-right-4x-body-v2.png](../../versions/epsilon/art/previews/round-55-charlie-body-shadow/review-turn-right-4x-body-v2.png)

## Sources, prompts and reports

- [ART-DIRECTION.md](../assets/52/521685a87787bac54d70138c51c50ca9f526323034fb2ec5b054548ac6ec2081.md.txt) — [versions/epsilon/ART-DIRECTION.md](../../versions/epsilon/ART-DIRECTION.md)
- [PLAN.md](../assets/cb/cb3f9c0c06c6fee9c3c5ae319af4d1b7d28582b9d0efb8c250f3edc68747b3aa.md.txt) — [versions/epsilon/PLAN.md](../../versions/epsilon/PLAN.md)
- [README.md](../assets/5c/5c9b666ce7e161dd229cdef34d2225f48d9aed7ad3c5ef0001e22f72646e473e.md.txt) — [versions/epsilon/README.md](../../versions/epsilon/README.md)
- [baseline-map_shadow.gd](../assets/09/099bdd4b3b50ce12a64d3aadc3c3e964b6fe39471b5de199a76040bbf324a8aa.gd) — [versions/epsilon/art/previews/round-55-charlie-body-shadow/baseline-map_shadow.gd](../../versions/epsilon/art/previews/round-55-charlie-body-shadow/baseline-map_shadow.gd)
- [baseline-map_shadow.gdshader](../assets/b0/b093ab81261b805da2094da9c6c941d9d8f7ee9d42855c84f9c7661b5d806bff.gdshader) — [versions/epsilon/art/previews/round-55-charlie-body-shadow/baseline-map_shadow.gdshader](../../versions/epsilon/art/previews/round-55-charlie-body-shadow/baseline-map_shadow.gdshader) · [versions/epsilon/presentation/charlie2d/map_shadow.gdshader](../../versions/epsilon/presentation/charlie2d/map_shadow.gdshader)
- [body-shadow-v1.json](../assets/48/4841e181ee34ae7862963b4de0f658f2e1ca5756c18bdd96bf4026cbd7b3b4c4.json) — [versions/epsilon/art/previews/round-55-charlie-body-shadow/body-shadow-v1.json](../../versions/epsilon/art/previews/round-55-charlie-body-shadow/body-shadow-v1.json)
- [test_arena_motion_path.txt](../assets/82/82ff1ae7740d3c755c68776722f633f85a7c9f249330d44958a521cd7369190a.txt) — [versions/epsilon/art/previews/round-55-charlie-body-shadow/engine-checks-v1/test_arena_motion_path.txt](../../versions/epsilon/art/previews/round-55-charlie-body-shadow/engine-checks-v1/test_arena_motion_path.txt)
- [test_arena_motion_review.txt](../assets/17/17122fd30225384a4b5771bcdb9124881428d96755ce4c370e754b42b38dccb2.txt) — [versions/epsilon/art/previews/round-55-charlie-body-shadow/engine-checks-v1/test_arena_motion_review.txt](../../versions/epsilon/art/previews/round-55-charlie-body-shadow/engine-checks-v1/test_arena_motion_review.txt)
- [test_arena_review.txt](../assets/0f/0f12e19ec6ea392b880cad04365b06a5304f2da9a932525afbc5402a91c63e75.txt) — [versions/epsilon/art/previews/round-55-charlie-body-shadow/engine-checks-v1/test_arena_review.txt](../../versions/epsilon/art/previews/round-55-charlie-body-shadow/engine-checks-v1/test_arena_review.txt)
- [test_arena_review_v2.txt](../assets/0d/0db966091f1aa36ee1eff7e2ca255564608418ad0448d85b2342aee2f4907412.txt) — [versions/epsilon/art/previews/round-55-charlie-body-shadow/engine-checks-v1/test_arena_review_v2.txt](../../versions/epsilon/art/previews/round-55-charlie-body-shadow/engine-checks-v1/test_arena_review_v2.txt)
- [test_arena_review_v3.txt](../assets/35/35ae1be04216218a0af608b087f325a90c28fac7111c36e96f16b2605fc89d82.txt) — [versions/epsilon/art/previews/round-55-charlie-body-shadow/engine-checks-v1/test_arena_review_v3.txt](../../versions/epsilon/art/previews/round-55-charlie-body-shadow/engine-checks-v1/test_arena_review_v3.txt)
- [test_arena_review_v4.txt](../assets/75/75393c60d50289eba700525425934ddb80ce1385cbf6ebc4a94d24a731119e0f.txt) — [versions/epsilon/art/previews/round-55-charlie-body-shadow/engine-checks-v1/test_arena_review_v4.txt](../../versions/epsilon/art/previews/round-55-charlie-body-shadow/engine-checks-v1/test_arena_review_v4.txt)
- [test_coordinated_head.txt](../assets/09/09050f274baebd0e8abe5b6b03c1842010b341cbcdb23a8cfc0e657f98bffb19.txt) — [versions/epsilon/art/previews/round-55-charlie-body-shadow/engine-checks-v1/test_coordinated_head.txt](../../versions/epsilon/art/previews/round-55-charlie-body-shadow/engine-checks-v1/test_coordinated_head.txt)
- [test_coordination.txt](../assets/56/56f2b90d49f846d7c08aab4c336a1f720a9d36dcb57e7223962866259affe7a5.txt) — [versions/epsilon/art/previews/round-55-charlie-body-shadow/engine-checks-v1/test_coordination.txt](../../versions/epsilon/art/previews/round-55-charlie-body-shadow/engine-checks-v1/test_coordination.txt)
- [test_directional_review.txt](../assets/08/08174cb02855f180fe9729e29ddff5b7ef588578aea504e83f34583a7255e31c.txt) — [versions/epsilon/art/previews/round-55-charlie-body-shadow/engine-checks-v1/test_directional_review.txt](../../versions/epsilon/art/previews/round-55-charlie-body-shadow/engine-checks-v1/test_directional_review.txt)
- [test_food_library.txt](../assets/8f/8f64f4c1b267cd153ef3dbffa2eb9bee0e08435f6d9355fb58286c268d43e3cc.txt) — [versions/epsilon/art/previews/round-55-charlie-body-shadow/engine-checks-v1/test_food_library.txt](../../versions/epsilon/art/previews/round-55-charlie-body-shadow/engine-checks-v1/test_food_library.txt)
- [test_neck_shoulder.txt](../assets/fa/fa0c6fdc38166c499d3a9fc5f7b25d11778d332f41472c6d6a8d3279aa7fc1e9.txt) — [versions/epsilon/art/previews/round-55-charlie-body-shadow/engine-checks-v1/test_neck_shoulder.txt](../../versions/epsilon/art/previews/round-55-charlie-body-shadow/engine-checks-v1/test_neck_shoulder.txt)
- [test_reference_scene.txt](../assets/25/2521f7359cd545580fcc8d65b342b5a1f159d93cff67d939a6d23942cd1a46ea.txt) — [versions/epsilon/art/previews/round-55-charlie-body-shadow/engine-checks-v1/test_reference_scene.txt](../../versions/epsilon/art/previews/round-55-charlie-body-shadow/engine-checks-v1/test_reference_scene.txt)
- [test_snake_approved_head.txt](../assets/65/6588c877f18cb608fdaf005e17c9168d4be3d8c28d437a73c04d1dfd3ef1fec6.txt) — [versions/epsilon/art/previews/round-55-charlie-body-shadow/engine-checks-v1/test_snake_approved_head.txt](../../versions/epsilon/art/previews/round-55-charlie-body-shadow/engine-checks-v1/test_snake_approved_head.txt)
- [test_snake_motion_path.txt](../assets/44/44508aa6251b9928a87dcfd0ec0deffc757aaa28867ce29cac1c8709cd8af80f.txt) — [versions/epsilon/art/previews/round-55-charlie-body-shadow/engine-checks-v1/test_snake_motion_path.txt](../../versions/epsilon/art/previews/round-55-charlie-body-shadow/engine-checks-v1/test_snake_motion_path.txt)
- [test_snake_rig.txt](../assets/7f/7f53d391a86dff7a243b52e9cedc8ed3efa1373a7f0fc91d3b5e3564488597da.txt) — [versions/epsilon/art/previews/round-55-charlie-body-shadow/engine-checks-v1/test_snake_rig.txt](../../versions/epsilon/art/previews/round-55-charlie-body-shadow/engine-checks-v1/test_snake_rig.txt)
- [test_snake_skin_cloth.txt](../assets/8e/8e5524de5a5c7ab4f4d67c395aa48eeef4a5785b0d718326c1c1c41adae431fc.txt) — [versions/epsilon/art/previews/round-55-charlie-body-shadow/engine-checks-v1/test_snake_skin_cloth.txt](../../versions/epsilon/art/previews/round-55-charlie-body-shadow/engine-checks-v1/test_snake_skin_cloth.txt)
- [test_sprite_lab.txt](../assets/c8/c80486334d75c32e84d0e94e5ceaa6952cfc25fecf305293146db248ca16ecbd.txt) — [versions/epsilon/art/previews/round-55-charlie-body-shadow/engine-checks-v1/test_sprite_lab.txt](../../versions/epsilon/art/previews/round-55-charlie-body-shadow/engine-checks-v1/test_sprite_lab.txt)
- [test_web_review.txt](../assets/ec/ec66eb3fd6939b966fc7474b3be0876162e0cb11fb88b47d4ca244714dc3d937.txt) — [versions/epsilon/art/previews/round-55-charlie-body-shadow/engine-checks-v1/test_web_review.txt](../../versions/epsilon/art/previews/round-55-charlie-body-shadow/engine-checks-v1/test_web_review.txt)
- [frame-archive-v1.json](../assets/bd/bd15fdb198c511093682c8b987bc026a8588eef08ba0a675813260d93057e0d0.json) — [versions/epsilon/art/previews/round-55-charlie-body-shadow/frame-archive-v1.json](../../versions/epsilon/art/previews/round-55-charlie-body-shadow/frame-archive-v1.json)
- [native-frames-v1.zip](../assets/35/353820a2add48c75a56d944de9da22e72b903d70e8a497fbb8d7fe42bbedbfc2.zip) — [versions/epsilon/art/previews/round-55-charlie-body-shadow/native-frames-v1.zip](../../versions/epsilon/art/previews/round-55-charlie-body-shadow/native-frames-v1.zip)
- [preservation-v1.json](../assets/63/631ad5454c5d251319a59bd5fa32d9d52edefc1673fcc192ec6b9ae23bd22637.json) — [versions/epsilon/art/previews/round-55-charlie-body-shadow/preservation-v1.json](../../versions/epsilon/art/previews/round-55-charlie-body-shadow/preservation-v1.json)
- [review-checks-v1.json](../assets/ad/ad6a429073116e1e05fb277ac60a89961ef23b5628c8b866fcd864cb74d40307.json) — [versions/epsilon/art/previews/round-55-charlie-body-shadow/review-checks-v1.json](../../versions/epsilon/art/previews/round-55-charlie-body-shadow/review-checks-v1.json)
- [review-native-body-v2.json](../assets/b5/b5d36ee333f67ab71c84612d0da909204ed5d4ccd0300895edff9787cb01227d.json) — [versions/epsilon/art/previews/round-55-charlie-body-shadow/review-native-body-v2.json](../../versions/epsilon/art/previews/round-55-charlie-body-shadow/review-native-body-v2.json)
- [review-quick-body-v1.json](../assets/56/56ff79c0d176f0320359180c31116ad23eb7b08f3d345f9e5d517ab7c753d043.json) — [versions/epsilon/art/previews/round-55-charlie-body-shadow/review-quick-body-v1.json](../../versions/epsilon/art/previews/round-55-charlie-body-shadow/review-quick-body-v1.json)
- [source-stability-v1.json](../assets/c2/c2776f70cad0322081ecfcc2621432cbaa1d11e092363580a8ac3dcedc686903.json) — [versions/epsilon/art/previews/round-55-charlie-body-shadow/source-stability-v1.json](../../versions/epsilon/art/previews/round-55-charlie-body-shadow/source-stability-v1.json)
- [map_shadow.gd](../assets/45/45a776337178ff145898dc99b1cf9a37a39a046804f81074a28b033928d7fb4a.gd) — [versions/epsilon/presentation/charlie2d/map_shadow.gd](../../versions/epsilon/presentation/charlie2d/map_shadow.gd)
- [capture_body_shadow.gd](../assets/d6/d6332e3df157f9350f49f3b25cb4d14aa0443ba225f119077ea5716e22f4b231.gd) — [versions/epsilon/tests/capture_body_shadow.gd](../../versions/epsilon/tests/capture_body_shadow.gd)
- [test_map_shadow.gd](../assets/1c/1cb683f151aaafbf4bb1cdf01c8e5e98ec2bf3b9b9ef5b17b231cb275e63ecd1.gd) — [versions/epsilon/tests/test_map_shadow.gd](../../versions/epsilon/tests/test_map_shadow.gd)

## Related documentation

- [Before / after body shadow](../../versions/epsilon/art/previews/round-55-charlie-body-shadow/review-east-before-after-4x-body-v2.png)
- [Both turn directions before / after](../../versions/epsilon/art/previews/round-55-charlie-body-shadow/body-shadow-v1.mp4)
- [Contract and verification](../../versions/epsilon/art/previews/round-55-charlie-body-shadow/README.md)

## Archive record

67 source files, 51 distinct file contents. [Entry metadata](../entries/r24-24-charlie-body-shadow-v1.json) · [Snapshot hashes and provenance](../index.json)
