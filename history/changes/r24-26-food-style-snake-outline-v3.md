# Match the whole snake outline to the food renderer

[Main changelog](../../CHANGELOG.md) · [History guide](../README.md) · [Previous change](r24-26-charlie-natural-tail-motion-v1.md) · [Next change](r24-27-charlie-driven-tail-v1.md)

Apply the food’s outer plum silhouette ink to Charlie’s entire head, neck, body and rounded tail cap, with a heavier underside.

Status: review pending. Change date: 2026-11-29.

Files first archived on 2026-11-29. This page displays immutable snapshots; source links open working files.

## What changed

The previous whole-snake pass drew a uniform green line inside the silhouette. Comparison against food and the first artwork showed why it felt thinner: food adds outer plum ink behind its existing paint and reinforces the lower edge. The user requested that same food treatment across the whole snake. The current CanvasGroup shader now uses the food algorithm: alpha cutoff 0.55, four cardinal neighbors, one native pixel of exterior ink, shared plum #211426, opacity 0.60 on top/sides and 0.84 underneath, composited behind the original assembled paint.

ArenaRaster names its existing food tint/cutoff/opacity constants; their original values and food rendering behavior are unchanged. The snake rig binds those exact constants to its shared outline material. Combined head/body alpha prevents an internal collar and covers the muzzle, crown, jaw, flexible body and terminal rounded cap. Source artwork, head/body surface shaders, tail profile and occupied movement path are preserved. Existing partially transparent head paint is retained rather than thresholding or repainting the source artwork. The added outer alpha is intentional, replacing the prior inside-only contour.

Native old/new pairs show the previous inner contour on the left and food-style border on the right. Nineteen poses cover six directions, both turn senses and one/two/ten-cell examples, with focused 6x head and cap views, full map captures and 32-heading sheets. A native CPU oracle calls the actual food silhouette_ink function on the assembled paint at every sampled heading and compares its paint-over-ink result to the shader. Maximum alpha error is 0.002661 and RGB error 0.002052, both below one RGBA8 byte. Across 32 headings, 9,985 pixels gain border coverage, including 1,609 in the leading-head region and 728 around the cap; every heading has explicit head and tail additions. Zero core-paint changes and zero changes outside the food recipe are recorded.

All 18 required Godot suites and the current map regression pass: 226,887 checks, 495 poses and 204,435 triangles. Exact native pause and owned runtime hashes pass. Independent read-only review found no blocker and confirmed food algorithm parity. Seventy protected artwork/surface/tail/path files match the initial task baseline. A broader initial preservation guard detected a concurrent map_shadow.gd update; shadow ownership is left to that chat, and the food oracle hides shadows. Artistic approval, Web/phone acceptance and the deferred jaw/belly surface correction remain open.

## Verification

PASS all 18 required Godot suites, current map regression, 19 native comparison poses, 32-heading actual food-function oracle, head/tail exterior additions, exact core paint and pause, protected-source hashes and independent review. Native macOS Compatibility renderer on Apple M1 Pro. The outer alpha intentionally grows by the food border. Original partially transparent head paint remains intact; artistic approval and Web/phone acceptance remain open. PASS history build and scoped factory gate: all 62 changed maintained file states covered; immutable hashes, media, generated pages and documentation links verified. The initial gate waited for a concurrent tail-motion review document and passed once that file was present.

```sh
epsilon/tools/godot.sh --path epsilon --script res://tests/capture_food_style_snake_outline.gd > epsilon/art/previews/round-56-food-style-snake-outline/native-v1.txt 2>&1
SINAPS_CHECK_REPORT_DIR=epsilon/art/previews/round-56-food-style-snake-outline/engine-checks-v1 epsilon/tools/check_godot.sh > epsilon/art/previews/round-56-food-style-snake-outline/engine-suite-v1.txt 2>&1
epsilon/tools/godot.sh --headless --path epsilon --script res://art/previews/round-56-food-style-snake-outline/map-integration-check.gd -- --revision=food-outline-v3 > epsilon/art/previews/round-56-food-style-snake-outline/map-integration-v3.txt 2>&1
python3 epsilon/art/previews/round-56-food-style-snake-outline/check_protected_sources.py
python3 history/tools/history.py build
python3 tools/factory.py verify --session charlie-food-outline-v3
```

## Images and artwork

### angle--45-before-after-3x-v1.png

![angle--45-before-after-3x-v1.png](../assets/e2/e22677149b37802d9d0f8e0bcdd512e71433be29f538154c3d6798a7bddfd788.png)

Live source: [versions/epsilon/art/previews/round-56-food-style-snake-outline/angle--45-before-after-3x-v1.png](../../versions/epsilon/art/previews/round-56-food-style-snake-outline/angle--45-before-after-3x-v1.png)

### angle--90-before-after-3x-v1.png

![angle--90-before-after-3x-v1.png](../assets/e3/e3ea5cfb684d523e8d2016c7c3bcf9400f0d70f753365a52e026202c235cd754.png)

Live source: [versions/epsilon/art/previews/round-56-food-style-snake-outline/angle--90-before-after-3x-v1.png](../../versions/epsilon/art/previews/round-56-food-style-snake-outline/angle--90-before-after-3x-v1.png)

### angle-0-before-after-3x-v1.png

![angle-0-before-after-3x-v1.png](../assets/7e/7eaf84e62651cfd9572fdc721becbc1d7c23b9dec71eea37e6bcfa430ff6aa36.png)

Live source: [versions/epsilon/art/previews/round-56-food-style-snake-outline/angle-0-before-after-3x-v1.png](../../versions/epsilon/art/previews/round-56-food-style-snake-outline/angle-0-before-after-3x-v1.png)

### angle-180-before-after-3x-v1.png

![angle-180-before-after-3x-v1.png](../assets/de/de2e67d02f07fb4ead94e1254a0d218799591457085c106c8a6c55653ae80724.png)

Live source: [versions/epsilon/art/previews/round-56-food-style-snake-outline/angle-180-before-after-3x-v1.png](../../versions/epsilon/art/previews/round-56-food-style-snake-outline/angle-180-before-after-3x-v1.png)

### angle-45-before-after-3x-v1.png

![angle-45-before-after-3x-v1.png](../assets/91/91d6e3d2e3c397a8f81d0cb560ea29dae7e1a5ec7ad97fb4572e2036ac70b10e.png)

Live source: [versions/epsilon/art/previews/round-56-food-style-snake-outline/angle-45-before-after-3x-v1.png](../../versions/epsilon/art/previews/round-56-food-style-snake-outline/angle-45-before-after-3x-v1.png)

### angle-90-before-after-3x-v1.png

![angle-90-before-after-3x-v1.png](../assets/13/137cffe9ba12804f7ef563c348fbdf54cff5effbfb488829a4ccc4dd797929cd.png)

Live source: [versions/epsilon/art/previews/round-56-food-style-snake-outline/angle-90-before-after-3x-v1.png](../../versions/epsilon/art/previews/round-56-food-style-snake-outline/angle-90-before-after-3x-v1.png)

### artwork-detail-5x-v1.png

![artwork-detail-5x-v1.png](../assets/19/196640fb92b510f4dd92378d0c83e0ab6081173ef6976aca77a22fdc0d26d94b.png)

Live source: [versions/epsilon/art/previews/round-56-food-style-snake-outline/artwork-detail-5x-v1.png](../../versions/epsilon/art/previews/round-56-food-style-snake-outline/artwork-detail-5x-v1.png)

### head-before-after-6x-v1.png

![head-before-after-6x-v1.png](../assets/4f/4f32347efaddebdefd4fafc3a87c0b9bc0401ef2ddfae3f1ad45a32c4e18712b.png)

Live source: [versions/epsilon/art/previews/round-56-food-style-snake-outline/head-before-after-6x-v1.png](../../versions/epsilon/art/previews/round-56-food-style-snake-outline/head-before-after-6x-v1.png)

### head-contours-32-headings-v1.png

![head-contours-32-headings-v1.png](../assets/ee/ee042b42673cc1f2ae1df4c354dec0eb72acb50edc5524cb1e577cfedffef576.png)

Live source: [versions/epsilon/art/previews/round-56-food-style-snake-outline/head-contours-32-headings-v1.png](../../versions/epsilon/art/previews/round-56-food-style-snake-outline/head-contours-32-headings-v1.png)

### length-1-before-after-3x-v1.png

![length-1-before-after-3x-v1.png](../assets/89/892a3505f9002472549e0d33f04162e90106b60271e7a5fd6f4552397b06fd3a.png)

Live source: [versions/epsilon/art/previews/round-56-food-style-snake-outline/length-1-before-after-3x-v1.png](../../versions/epsilon/art/previews/round-56-food-style-snake-outline/length-1-before-after-3x-v1.png)

### length-10-before-after-3x-v1.png

![length-10-before-after-3x-v1.png](../assets/3b/3be7f975d7a99cbd66f42c200aa6c9ab8b2f9f92e69b06cdc2ff594170f4a795.png)

Live source: [versions/epsilon/art/previews/round-56-food-style-snake-outline/length-10-before-after-3x-v1.png](../../versions/epsilon/art/previews/round-56-food-style-snake-outline/length-10-before-after-3x-v1.png)

### length-2-before-after-3x-v1.png

![length-2-before-after-3x-v1.png](../assets/3d/3d53770c438b4fe5314f756c2700f0257f2fe99eeb1fd648e60c6587b5f368cb.png)

Live source: [versions/epsilon/art/previews/round-56-food-style-snake-outline/length-2-before-after-3x-v1.png](../../versions/epsilon/art/previews/round-56-food-style-snake-outline/length-2-before-after-3x-v1.png)

### map-after-v1.png

![map-after-v1.png](../assets/63/63c1d85328444186937543807f00e1ca908b020dbec269c0a4e03b9b6bdbf298.png)

Live source: [versions/epsilon/art/previews/round-56-food-style-snake-outline/map-after-v1.png](../../versions/epsilon/art/previews/round-56-food-style-snake-outline/map-after-v1.png)

### map-before-v1.png

![map-before-v1.png](../assets/b1/b17d5002c99db508853a739dfa834c57d44e57c4ecc8c2b1deb0c32d5cad8081.png)

Live source: [versions/epsilon/art/previews/round-56-food-style-snake-outline/map-before-v1.png](../../versions/epsilon/art/previews/round-56-food-style-snake-outline/map-before-v1.png)

### tail-before-after-6x-v1.png

![tail-before-after-6x-v1.png](../assets/f4/f498694e1be4c6e8d580c9885aef447350d8ad7fc0849c0bd08cd274559cecc8.png)

Live source: [versions/epsilon/art/previews/round-56-food-style-snake-outline/tail-before-after-6x-v1.png](../../versions/epsilon/art/previews/round-56-food-style-snake-outline/tail-before-after-6x-v1.png)

### tail-caps-32-headings-v1.png

![tail-caps-32-headings-v1.png](../assets/a0/a031241f52008d9fe986decf4e783df7bfc4e24bae0149d1bc86f5f344dfbd86.png)

Live source: [versions/epsilon/art/previews/round-56-food-style-snake-outline/tail-caps-32-headings-v1.png](../../versions/epsilon/art/previews/round-56-food-style-snake-outline/tail-caps-32-headings-v1.png)

### turn-0-0-before-after-3x-v1.png

![turn-0-0-before-after-3x-v1.png](../assets/97/979da094632bb8d54de68d877f481278440903f529728aba9a5fcdfadaa34c93.png)

Live source: [versions/epsilon/art/previews/round-56-food-style-snake-outline/turn-0-0-before-after-3x-v1.png](../../versions/epsilon/art/previews/round-56-food-style-snake-outline/turn-0-0-before-after-3x-v1.png)

### turn-0-1-before-after-3x-v1.png

![turn-0-1-before-after-3x-v1.png](../assets/bc/bc93e91f43b4a6c35da3a45b6297df0f3bdd4faa2b3ac7db0a781eae125f98da.png)

Live source: [versions/epsilon/art/previews/round-56-food-style-snake-outline/turn-0-1-before-after-3x-v1.png](../../versions/epsilon/art/previews/round-56-food-style-snake-outline/turn-0-1-before-after-3x-v1.png)

### turn-0-2-before-after-3x-v1.png

![turn-0-2-before-after-3x-v1.png](../assets/df/dfd98c6a18e605b9c78739183d3fc70d47f37547ac24bf48bf4839d032317eb0.png)

Live source: [versions/epsilon/art/previews/round-56-food-style-snake-outline/turn-0-2-before-after-3x-v1.png](../../versions/epsilon/art/previews/round-56-food-style-snake-outline/turn-0-2-before-after-3x-v1.png)

### turn-0-3-before-after-3x-v1.png

![turn-0-3-before-after-3x-v1.png](../assets/8f/8f5b84f24f0fd6b2b3d4e4fbb87781489b5face603c75ca6a0c573e4d1385341.png)

Live source: [versions/epsilon/art/previews/round-56-food-style-snake-outline/turn-0-3-before-after-3x-v1.png](../../versions/epsilon/art/previews/round-56-food-style-snake-outline/turn-0-3-before-after-3x-v1.png)

### turn-0-4-before-after-3x-v1.png

![turn-0-4-before-after-3x-v1.png](../assets/b8/b88c52c54328c7385362a8f65f53d42c9ee55fd348a1a91fd15bf252d9e0820f.png)

Live source: [versions/epsilon/art/previews/round-56-food-style-snake-outline/turn-0-4-before-after-3x-v1.png](../../versions/epsilon/art/previews/round-56-food-style-snake-outline/turn-0-4-before-after-3x-v1.png)

### turn-1-0-before-after-3x-v1.png

![turn-1-0-before-after-3x-v1.png](../assets/85/853b7b4ee84940708bdb9824ef9d6287334c11d3351d33586a0e96b951cbfaf1.png)

Live source: [versions/epsilon/art/previews/round-56-food-style-snake-outline/turn-1-0-before-after-3x-v1.png](../../versions/epsilon/art/previews/round-56-food-style-snake-outline/turn-1-0-before-after-3x-v1.png)

### turn-1-1-before-after-3x-v1.png

![turn-1-1-before-after-3x-v1.png](../assets/19/1980a441319f3000994f80805db5b6e7ab4866a5676fbbb5f257799ede9342d5.png)

Live source: [versions/epsilon/art/previews/round-56-food-style-snake-outline/turn-1-1-before-after-3x-v1.png](../../versions/epsilon/art/previews/round-56-food-style-snake-outline/turn-1-1-before-after-3x-v1.png)

### turn-1-2-before-after-3x-v1.png

![turn-1-2-before-after-3x-v1.png](../assets/55/55c15db45d426835382cda71f117b87d38116a6f62c46caa9d5cd3276902508d.png)

Live source: [versions/epsilon/art/previews/round-56-food-style-snake-outline/turn-1-2-before-after-3x-v1.png](../../versions/epsilon/art/previews/round-56-food-style-snake-outline/turn-1-2-before-after-3x-v1.png)

### turn-1-3-before-after-3x-v1.png

![turn-1-3-before-after-3x-v1.png](../assets/cd/cdbb03d2b4019695455548c0189f7b843c96f0b843ca7a9ca9a86cb683e75c46.png)

Live source: [versions/epsilon/art/previews/round-56-food-style-snake-outline/turn-1-3-before-after-3x-v1.png](../../versions/epsilon/art/previews/round-56-food-style-snake-outline/turn-1-3-before-after-3x-v1.png)

### turn-1-4-before-after-3x-v1.png

![turn-1-4-before-after-3x-v1.png](../assets/3e/3ecf277fa8d8c4afed2198daedc993ed05549182253e2b762d0294dbde4add30.png)

Live source: [versions/epsilon/art/previews/round-56-food-style-snake-outline/turn-1-4-before-after-3x-v1.png](../../versions/epsilon/art/previews/round-56-food-style-snake-outline/turn-1-4-before-after-3x-v1.png)

## Sources, prompts and reports

- [ART-DIRECTION.md](../assets/83/830b9c91191109b8de95e2fd804ebd25a871e4061db5d952ceddfa9bda33badb.md.txt) — [versions/epsilon/ART-DIRECTION.md](../../versions/epsilon/ART-DIRECTION.md)
- [COORDINATION.md](../assets/62/6266b26914f857dd94f5617f9eaef8f82676bedbd9c72370e8f10c6fa805798f.md.txt) — [versions/epsilon/COORDINATION.md](../../versions/epsilon/COORDINATION.md)
- [PLAN.md](../assets/ba/ba609191112762ab1ed888306bc3aa2fa7dec8e497d0bd4b3664226f3adf084c.md.txt) — [versions/epsilon/PLAN.md](../../versions/epsilon/PLAN.md)
- [README.md](../assets/a7/a714cbae222efe9de9866e16efd6ea373a483c29b0c44d7ece7943707d2c8f38.md.txt) — [versions/epsilon/art/previews/round-56-food-style-snake-outline/README.md](../../versions/epsilon/art/previews/round-56-food-style-snake-outline/README.md)
- [baseline-inner-outline-v2.gdshader](../assets/ea/ea1f730e2b413d017ff65e6c41f719ef05d67389a7c024371a39fe186ddec139.gdshader) — [versions/epsilon/art/previews/round-56-food-style-snake-outline/baseline-inner-outline-v2.gdshader](../../versions/epsilon/art/previews/round-56-food-style-snake-outline/baseline-inner-outline-v2.gdshader)
- [check_protected_sources.py](../assets/9e/9ee5907bedf0cb43165607ffef1f5d891b3a32cce7163de600262cb314e6a9ff.py) — [versions/epsilon/art/previews/round-56-food-style-snake-outline/check_protected_sources.py](../../versions/epsilon/art/previews/round-56-food-style-snake-outline/check_protected_sources.py)
- [test_arena_motion_path.txt](../assets/b8/b8861f28697650e8e792497faa24962b44125f560722a7870b2c821102f22bb3.txt) — [versions/epsilon/art/previews/round-56-food-style-snake-outline/engine-checks-v1/test_arena_motion_path.txt](../../versions/epsilon/art/previews/round-56-food-style-snake-outline/engine-checks-v1/test_arena_motion_path.txt)
- [test_arena_motion_review.txt](../assets/8e/8e8df394ee55dcf6a3936dbcbd94b6ee25dd3ddb0dcc509705d5904be13178a0.txt) — [versions/epsilon/art/previews/round-56-food-style-snake-outline/engine-checks-v1/test_arena_motion_review.txt](../../versions/epsilon/art/previews/round-56-food-style-snake-outline/engine-checks-v1/test_arena_motion_review.txt)
- [test_arena_review.txt](../assets/a4/a4a1a069b7f9e8da75064e76312756c2d22f3894d6a835a279216631b73135f7.txt) — [versions/epsilon/art/previews/round-56-food-style-snake-outline/engine-checks-v1/test_arena_review.txt](../../versions/epsilon/art/previews/round-56-food-style-snake-outline/engine-checks-v1/test_arena_review.txt)
- [test_arena_review_v2.txt](../assets/91/916b855bce21c8b0a19d37bfc26a095f86dac506407ced3659093e5c7c9180fe.txt) — [versions/epsilon/art/previews/round-56-food-style-snake-outline/engine-checks-v1/test_arena_review_v2.txt](../../versions/epsilon/art/previews/round-56-food-style-snake-outline/engine-checks-v1/test_arena_review_v2.txt)
- [test_arena_review_v3.txt](../assets/2e/2eddb7ef9fb73dfcf9808fd55b11f0b7c878ca1ba8e256a9ca1b67ea8df9ae84.txt) — [versions/epsilon/art/previews/round-56-food-style-snake-outline/engine-checks-v1/test_arena_review_v3.txt](../../versions/epsilon/art/previews/round-56-food-style-snake-outline/engine-checks-v1/test_arena_review_v3.txt)
- [test_arena_review_v4.txt](../assets/e2/e2b4690092a1b8004d748dccd11ea4b25bc46233525313214d7b1b28bf71ea73.txt) — [versions/epsilon/art/previews/round-56-food-style-snake-outline/engine-checks-v1/test_arena_review_v4.txt](../../versions/epsilon/art/previews/round-56-food-style-snake-outline/engine-checks-v1/test_arena_review_v4.txt)
- [test_coordinated_head.txt](../assets/43/43d020983caa3261e22a74c7d4b007937d0187f7be89fcec4f66121cb42de0c7.txt) — [versions/epsilon/art/previews/round-56-food-style-snake-outline/engine-checks-v1/test_coordinated_head.txt](../../versions/epsilon/art/previews/round-56-food-style-snake-outline/engine-checks-v1/test_coordinated_head.txt)
- [test_coordination.txt](../assets/ca/caad3ef560fd795accda9888e2a8ee7adc4887764732dbeb0e221d8c49d5944b.txt) — [versions/epsilon/art/previews/round-56-food-style-snake-outline/engine-checks-v1/test_coordination.txt](../../versions/epsilon/art/previews/round-56-food-style-snake-outline/engine-checks-v1/test_coordination.txt)
- [test_directional_review.txt](../assets/e9/e91af3738ece14689e73bcb78159d867d9dfea6702319d2381a0f2ef9e7e5d4f.txt) — [versions/epsilon/art/previews/round-56-food-style-snake-outline/engine-checks-v1/test_directional_review.txt](../../versions/epsilon/art/previews/round-56-food-style-snake-outline/engine-checks-v1/test_directional_review.txt)
- [test_food_library.txt](../assets/3b/3b48e092ab45fa38917e2b0d7414ac0ba37bfb36e9acda76875a636214083585.txt) — [versions/epsilon/art/previews/round-56-food-style-snake-outline/engine-checks-v1/test_food_library.txt](../../versions/epsilon/art/previews/round-56-food-style-snake-outline/engine-checks-v1/test_food_library.txt)
- [test_neck_shoulder.txt](../assets/95/954e36a820dfc7bbff4db1acc10df836a085582d0976093bb8513b162c0e36de.txt) — [versions/epsilon/art/previews/round-56-food-style-snake-outline/engine-checks-v1/test_neck_shoulder.txt](../../versions/epsilon/art/previews/round-56-food-style-snake-outline/engine-checks-v1/test_neck_shoulder.txt)
- [test_reference_scene.txt](../assets/71/71869cd86678e88d52ee8634e3304c8ccbaa0ed77526db4ba50231448bdb29d8.txt) — [versions/epsilon/art/previews/round-56-food-style-snake-outline/engine-checks-v1/test_reference_scene.txt](../../versions/epsilon/art/previews/round-56-food-style-snake-outline/engine-checks-v1/test_reference_scene.txt)
- [test_snake_approved_head.txt](../assets/c7/c77fc991dbb3d714db272c80794600f06bee79b3266a902e9b92b3ae7147b7f3.txt) — [versions/epsilon/art/previews/round-56-food-style-snake-outline/engine-checks-v1/test_snake_approved_head.txt](../../versions/epsilon/art/previews/round-56-food-style-snake-outline/engine-checks-v1/test_snake_approved_head.txt)
- [test_snake_motion_path.txt](../assets/1f/1f630be36eaca4efec073eb85be853ef2ea6dacd7eac35a069c75ed189f21248.txt) — [versions/epsilon/art/previews/round-56-food-style-snake-outline/engine-checks-v1/test_snake_motion_path.txt](../../versions/epsilon/art/previews/round-56-food-style-snake-outline/engine-checks-v1/test_snake_motion_path.txt)
- [test_snake_rig.txt](../assets/c5/c5bd964558b5a0efa9fa5e39fa8b9b5e6b4e9ed11920244f6349c40f3c411091.txt) — [versions/epsilon/art/previews/round-56-food-style-snake-outline/engine-checks-v1/test_snake_rig.txt](../../versions/epsilon/art/previews/round-56-food-style-snake-outline/engine-checks-v1/test_snake_rig.txt)
- [test_snake_skin_cloth.txt](../assets/e7/e7ef9e9f654fcef48b57d2a3a064f63458ec6cd280279eadf733ba15a5884d69.txt) — [versions/epsilon/art/previews/round-56-food-style-snake-outline/engine-checks-v1/test_snake_skin_cloth.txt](../../versions/epsilon/art/previews/round-56-food-style-snake-outline/engine-checks-v1/test_snake_skin_cloth.txt)
- [test_sprite_lab.txt](../assets/57/578325e43ce434a4dc70b3fd74755bf2a36e024e712a12a2782cef820f333002.txt) — [versions/epsilon/art/previews/round-56-food-style-snake-outline/engine-checks-v1/test_sprite_lab.txt](../../versions/epsilon/art/previews/round-56-food-style-snake-outline/engine-checks-v1/test_sprite_lab.txt)
- [test_web_review.txt](../assets/b9/b9192c8c52e21a2538be93cbe97e19f7f6cf7afef74b2518f7f65379c3051c47.txt) — [versions/epsilon/art/previews/round-56-food-style-snake-outline/engine-checks-v1/test_web_review.txt](../../versions/epsilon/art/previews/round-56-food-style-snake-outline/engine-checks-v1/test_web_review.txt)
- [engine-suite-v1.txt](../assets/0f/0f3709bd636140f05d01e97efc6fd469111974e24286c1d6568705b20cb8e9c7.txt) — [versions/epsilon/art/previews/round-56-food-style-snake-outline/engine-suite-v1.txt](../../versions/epsilon/art/previews/round-56-food-style-snake-outline/engine-suite-v1.txt)
- [independent-review-v3.txt](../assets/d3/d301705ba547fab777142e5b00f7f6c42daf9ebf0c251f6198fa2bd2b1561c85.txt) — [versions/epsilon/art/previews/round-56-food-style-snake-outline/independent-review-v3.txt](../../versions/epsilon/art/previews/round-56-food-style-snake-outline/independent-review-v3.txt)
- [map-integration-check.gd](../assets/fd/fda1d31fbe1065fbcb11f8af46d7a58c0a4fb99acdaf5fbdb663bda6a76824c1.gd) — [versions/epsilon/art/previews/round-56-food-style-snake-outline/map-integration-check.gd](../../versions/epsilon/art/previews/round-56-food-style-snake-outline/map-integration-check.gd)
- [map-integration-v3.txt](../assets/51/514a3f0058454d27ee924b039b356333a585c5673d8da4918270e9c9e2d4b099.txt) — [versions/epsilon/art/previews/round-56-food-style-snake-outline/map-integration-v3.txt](../../versions/epsilon/art/previews/round-56-food-style-snake-outline/map-integration-v3.txt)
- [native-v1.json](../assets/34/34ce52bc5b9ea5fa63ff9027a2bd938d0eb89bd4f0fbe4dc0f3e8b014991611c.json) — [versions/epsilon/art/previews/round-56-food-style-snake-outline/native-v1.json](../../versions/epsilon/art/previews/round-56-food-style-snake-outline/native-v1.json)
- [native-v1.txt](../assets/f7/f748bcd8898c5d9cd79a2bab98dd713a4d830ecdfca43d606adff75162ea2591.txt) — [versions/epsilon/art/previews/round-56-food-style-snake-outline/native-v1.txt](../../versions/epsilon/art/previews/round-56-food-style-snake-outline/native-v1.txt)
- [protected-sources-v3.json](../assets/f1/f1c1f87a5a99c3cb21c5f49d0aadfad307d955764494d1fd62cd986f78bc79e6.json) — [versions/epsilon/art/previews/round-56-food-style-snake-outline/protected-sources-v3.json](../../versions/epsilon/art/previews/round-56-food-style-snake-outline/protected-sources-v3.json)
- [review-checks-food-outline-v3.json](../assets/6b/6b7f518e0f58b282189cf0f4b30fa6972d45cec29e66e786939836525964c41f.json) — [versions/epsilon/art/previews/round-56-food-style-snake-outline/review-checks-food-outline-v3.json](../../versions/epsilon/art/previews/round-56-food-style-snake-outline/review-checks-food-outline-v3.json)
- [arena_raster.gd](../assets/cd/cdacf63bad5c07d533de8acef45a2c7460dbad5a6d3136a7e2aa313918e5d063.gd) — [versions/epsilon/presentation/arena/arena_raster.gd](../../versions/epsilon/presentation/arena/arena_raster.gd)
- [head_led_rig.gd](../assets/ac/ac3980994625ca3835a2a37db81ed0c7f51d6b3f146075dec5abd4be5d1646e0.gd) — [versions/epsilon/presentation/charlie2d/head_led_rig.gd](../../versions/epsilon/presentation/charlie2d/head_led_rig.gd)
- [whole_snake_outline.gdshader](../assets/97/97fa8a4eb9d700bc2378f32fd38285caf84cf5ec3eace8c124af8801e744bab3.gdshader) — [versions/epsilon/presentation/charlie2d/whole_snake_outline.gdshader](../../versions/epsilon/presentation/charlie2d/whole_snake_outline.gdshader)
- [capture_food_style_snake_outline.gd](../assets/cd/cdbe3ef78697c6235a44101aabed85666111ad797c2dcc5b2b9e5677abf4e671.gd) — [versions/epsilon/tests/capture_food_style_snake_outline.gd](../../versions/epsilon/tests/capture_food_style_snake_outline.gd)

## Related documentation

- [Previous inner whole-snake contour](r24-25-whole-snake-outline-v2.md)

## Archive record

62 source files, 62 distinct file contents. [Entry metadata](../entries/r24-26-food-style-snake-outline-v3.json) · [Snapshot hashes and provenance](../index.json)
