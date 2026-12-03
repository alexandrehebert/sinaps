# Magical blue and orange portal centers

[Main changelog](../../CHANGELOG.md) · [History guide](../README.md) · [Previous change](r22-01-player-journey-concepts.md) · [Next change](r24-01-charlie-3d-prototype-v1.md)

Add visible depth-filled magical energy inside the existing stone portals, as separate static layers prepared for later animation.

Status: review pending. Change date: 2026-11-28.

Files first archived on 2026-11-28. This page displays immutable snapshots; source links open working files.

## What changed

The active blue and orange portals now have a dark receding center, a luminous oval edge and curved inner energy ripples, following the first mechanism canvas. Built-in ImageGen supplies a new untouched two-field master with the exact prompt and reference paths preserved. Swift crops, uniformly fits and clips each field to the existing transparent aperture, then composes it beneath the unchanged stone artwork. The inactive states remain dormant.

Both fields share the existing 144 by 128 px canvas, anchor and threshold [72,110]. Their actual painted energy fit is 53 by 69 px. Export the energy layer, aperture mask and filled review composite separately. The scene selects the new composite for the two active states only. All 114 existing mechanism exports and metadata files remain byte-identical to the task-start hashes; stone apertures, rear/front lips and transit masks remain authoritative. Animation later changes the energy phase without moving the stone, registration or clipping geometry; reduced motion freezes one phase.

Focused Godot checks and the existing 72-food/20-mechanism integration suite pass, as do native clean and guide captures at 48 px world-cell scale. Independent visual inspection and PNG decoding confirm filled centers, aperture-only binary alpha, 2810 blue and 2811 orange energy pixels, exact stone composition and fixed registration. The full regression rerun passes fourteen suites, but its fifteenth rig check cannot complete while concurrent snake work removes cloth_mesh and its test still accesses that property. The runner was interrupted after the repeated errors, and that unmodified-work blocker is retained in the report. An earlier run caught the concurrent Web scene/test between revisions; that check passes in the rerun.

New art remains review-pending. This iteration prepares one static warp key pose per color and a future layer-order contract; energy animation, full-body portal traversal, other painted directions, packaged exports and phone verification remain pending. No snake or Web sources were modified, and no commit, push or deployment was performed.

## Verification

Portal exporter, focused portal test, existing preproduction integration test, independent PNG/hash review and two native captures pass on macOS Godot 4.6.3. All 114 prior mechanism files remain unchanged. Fourteen full-suite checks pass; the fifteenth snake-rig check is incomplete because concurrent unmodified rig/test files disagree about removed cloth_mesh. The runner was interrupted after repeated errors. First full attempt encountered a transient concurrent Web mismatch, resolved in the rerun. History build, immutable coverage and the scoped factory gate pass. Energy animation, artistic approval, traversal and platform checks remain pending.

```sh
cd epsilon && swift -module-cache-path /tmp/sinaps-portal-warp art/source/round-23-portal-warp/pack.swift
epsilon/tools/godot.sh --headless --path epsilon --quit-after 600 --script res://tests/test_portal_warp.gd
epsilon/tools/godot.sh --headless --path epsilon --quit-after 600 --script res://tests/test_preproduction.gd
epsilon/tools/godot.sh --path epsilon --quit-after 600 --script res://tests/test_portal_warp.gd --audio-driver Dummy -- --capture
SINAPS_CHECK_REPORT_DIR=epsilon/art/previews/round-23-portal-warp/engine epsilon/tools/check_godot.sh
SINAPS_CHECK_REPORT_DIR=epsilon/art/previews/round-23-portal-warp/engine-final epsilon/tools/check_godot.sh
python3 history/tools/history.py build
python3 tools/factory.py verify --session portal-warp-centers
```

## Images and artwork

### portal_blue_active-aperture.png

![portal_blue_active-aperture.png](../assets/58/58000c5986f8d39ee282321fd2ba4d639c310c6c74f57f52319e950c06976312.png)

Live source: [versions/epsilon/art/exports/portal-warp-v1/portal_blue_active-aperture.png](../../versions/epsilon/art/exports/portal-warp-v1/portal_blue_active-aperture.png)

### portal_blue_active-composite.png

![portal_blue_active-composite.png](../assets/d1/d16cf775b3631610581b0a8bffdf89b7a0494fb9c966559c600dd45ce548103a.png)

Live source: [versions/epsilon/art/exports/portal-warp-v1/portal_blue_active-composite.png](../../versions/epsilon/art/exports/portal-warp-v1/portal_blue_active-composite.png)

### portal_blue_active-energy.png

![portal_blue_active-energy.png](../assets/54/541ac61acc9a4bb3b2f7972e54dabf70b10d119ebbc4d674ce2283839d90f8b1.png)

Live source: [versions/epsilon/art/exports/portal-warp-v1/portal_blue_active-energy.png](../../versions/epsilon/art/exports/portal-warp-v1/portal_blue_active-energy.png)

### portal_orange_active-aperture.png

![portal_orange_active-aperture.png](../assets/38/38d5bce805c2e1ee799fd2ea935a7879b61c65ba44a6f8b38c5541b432375c2b.png)

Live source: [versions/epsilon/art/exports/portal-warp-v1/portal_orange_active-aperture.png](../../versions/epsilon/art/exports/portal-warp-v1/portal_orange_active-aperture.png)

### portal_orange_active-composite.png

![portal_orange_active-composite.png](../assets/45/45277fd618d1aeb7ad23b6bf794f61744ca3e437573b4596932c9976d02a4b8e.png)

Live source: [versions/epsilon/art/exports/portal-warp-v1/portal_orange_active-composite.png](../../versions/epsilon/art/exports/portal-warp-v1/portal_orange_active-composite.png)

### portal_orange_active-energy.png

![portal_orange_active-energy.png](../assets/ee/eea277c34e6fd85bb52606fb29d61fc0a7a47867c84c3056d26979786ec47ac4.png)

Live source: [versions/epsilon/art/exports/portal-warp-v1/portal_orange_active-energy.png](../../versions/epsilon/art/exports/portal-warp-v1/portal_orange_active-energy.png)

### native-mechanisms-clean-v1.png

![native-mechanisms-clean-v1.png](../assets/5a/5a9fb294606dc6c65c0dd9e33eb3836f345f28a63ba3eddc89531837f440b63d.png)

Live source: [versions/epsilon/art/previews/round-23-portal-warp/native-mechanisms-clean-v1.png](../../versions/epsilon/art/previews/round-23-portal-warp/native-mechanisms-clean-v1.png)

### native-mechanisms-guides-v1.png

![native-mechanisms-guides-v1.png](../assets/18/1830e50a6eb19ea7c2a78aa7fe6caac349185c5026255eb972a6c08931270683.png)

Live source: [versions/epsilon/art/previews/round-23-portal-warp/native-mechanisms-guides-v1.png](../../versions/epsilon/art/previews/round-23-portal-warp/native-mechanisms-guides-v1.png)

### portal-pair-v1.png

![portal-pair-v1.png](../assets/0d/0d75d10ba22a11eb78c74ef30e6f4d951ede03c0a0a5995ef8e71ae858747a78.png)

Live source: [versions/epsilon/art/previews/round-23-portal-warp/portal-pair-v1.png](../../versions/epsilon/art/previews/round-23-portal-warp/portal-pair-v1.png)

### source-v1.png

![source-v1.png](../assets/ea/ea79e6aa2debc19de13d7a302c74f93fbbd2f9870630af0143217bf8fdaeb111.png)

Live source: [versions/epsilon/art/source/round-23-portal-warp/source-v1.png](../../versions/epsilon/art/source/round-23-portal-warp/source-v1.png)

## Sources, prompts and reports

- [ART-DIRECTION.md](../assets/c5/c529fdfa7b15558d9800fc9cf5e76b994791a517b1723bfd5fe0369af629cf7c.md.txt) — [versions/epsilon/ART-DIRECTION.md](../../versions/epsilon/ART-DIRECTION.md)
- [GAME-DESIGN.md](../assets/b0/b0240feebfa1fb163ced02906a48e0312c14612f658a08f033fb1483ff0f2a74.md.txt) — [versions/epsilon/GAME-DESIGN.md](../../versions/epsilon/GAME-DESIGN.md)
- [PLAN.md](../assets/b2/b2574ddc694c5c7c7c7cbf7fd347230fc8db838a38f4ffee6d1499695efa7c5a.md.txt) — [versions/epsilon/PLAN.md](../../versions/epsilon/PLAN.md)
- [PRODUCTION.md](../assets/bb/bbf6faf0862949f6a03f8a26b461769e86cb4fd9b5f9ca8b1f2aa2115441de28.md.txt) — [versions/epsilon/PRODUCTION.md](../../versions/epsilon/PRODUCTION.md)
- [manifest.json](../assets/61/61a59e5a80950b8c976c75792211e7fb4370d2cf393bc4a78bccc1d6095e043b.json) — [versions/epsilon/art/exports/portal-warp-v1/manifest.json](../../versions/epsilon/art/exports/portal-warp-v1/manifest.json)
- [pack-report.txt](../assets/b3/b39e65d5f3fcf61609b5000ab28faf9cc3046d7c609a838701e80dc958fe00ec.txt) — [versions/epsilon/art/exports/portal-warp-v1/pack-report.txt](../../versions/epsilon/art/exports/portal-warp-v1/pack-report.txt)
- [validation.json](../assets/17/179292361b1f5e5aa644c0c685f2d7b9b4958ccfc58f604e9b73f188e9353b43.json) — [versions/epsilon/art/exports/portal-warp-v1/validation.json](../../versions/epsilon/art/exports/portal-warp-v1/validation.json)
- [manifest.json](../assets/91/91a0834f364bb0d34a8bf8ecc3b41984d29e84fd93709dde3a689a5e9fd627d5.json) — [versions/epsilon/art/manifest.json](../../versions/epsilon/art/manifest.json)
- [README.md](../assets/7b/7b27f484cb9c5bb1da400d64dcf7611d80bb13147c116846fc415d807a444a9a.md.txt) — [versions/epsilon/art/previews/round-23-portal-warp/README.md](../../versions/epsilon/art/previews/round-23-portal-warp/README.md)
- [engine-checks-final-v1.txt](../assets/99/993e8ce81efc23963a2f306e181faddbfcdfbf342096128f0ff5e6c327bf8b07.txt) — [versions/epsilon/art/previews/round-23-portal-warp/engine-checks-final-v1.txt](../../versions/epsilon/art/previews/round-23-portal-warp/engine-checks-final-v1.txt)
- [engine-checks-v1.txt](../assets/e3/e3a25eddd4f79c955ae09f40ddf1f95b3a2b858ff729d678601acf533da981a9.txt) — [versions/epsilon/art/previews/round-23-portal-warp/engine-checks-v1.txt](../../versions/epsilon/art/previews/round-23-portal-warp/engine-checks-v1.txt)
- [test_arena_motion_path.txt](../assets/ff/ff142a9b5fc3394633966f6664744094f7442505f110fda01a8fc9e98f145e5d.txt) — [versions/epsilon/art/previews/round-23-portal-warp/engine-final/test_arena_motion_path.txt](../../versions/epsilon/art/previews/round-23-portal-warp/engine-final/test_arena_motion_path.txt)
- [test_arena_motion_review.txt](../assets/19/19a9284bca8b32e68e794b8d91f194963502e21cf44e118f2fb8756d26523eca.txt) — [versions/epsilon/art/previews/round-23-portal-warp/engine-final/test_arena_motion_review.txt](../../versions/epsilon/art/previews/round-23-portal-warp/engine-final/test_arena_motion_review.txt)
- [test_arena_review.txt](../assets/b2/b2afc9f3d89b0f7b9f0b2a91c542a7f09d936fe56402cdc829712f11843542f8.txt) — [versions/epsilon/art/previews/round-23-portal-warp/engine-final/test_arena_review.txt](../../versions/epsilon/art/previews/round-23-portal-warp/engine-final/test_arena_review.txt)
- [test_arena_review_v2.txt](../assets/67/674743ff9e5aff15b279e7f9edf9960abc4f8da115dbd9ac9a2a4e291551ce13.txt) — [versions/epsilon/art/previews/round-23-portal-warp/engine-final/test_arena_review_v2.txt](../../versions/epsilon/art/previews/round-23-portal-warp/engine-final/test_arena_review_v2.txt)
- [test_arena_review_v3.txt](../assets/52/5279a7297a47912c01fd34f5f83c760f40db1784eed52b71aabdd30912054be1.txt) — [versions/epsilon/art/previews/round-23-portal-warp/engine-final/test_arena_review_v3.txt](../../versions/epsilon/art/previews/round-23-portal-warp/engine-final/test_arena_review_v3.txt)
- [test_arena_review_v4.txt](../assets/fd/fd705d8cc7e7ef473cd94cbe1382cd81668b5a8ae3fab26ff038d9c8f2b28d4c.txt) — [versions/epsilon/art/previews/round-23-portal-warp/engine-final/test_arena_review_v4.txt](../../versions/epsilon/art/previews/round-23-portal-warp/engine-final/test_arena_review_v4.txt)
- [test_coordinated_head.txt](../assets/4d/4d7b8a9eec4d4b28b5437a9090d741055f36aaa268d1e46fcae179709c75e452.txt) — [versions/epsilon/art/previews/round-23-portal-warp/engine-final/test_coordinated_head.txt](../../versions/epsilon/art/previews/round-23-portal-warp/engine-final/test_coordinated_head.txt)
- [test_coordination.txt](../assets/6f/6f64e44b62e945b523794388c99e8506bd0ad021bde04fa644884a400ac92dbd.txt) — [versions/epsilon/art/previews/round-23-portal-warp/engine-final/test_coordination.txt](../../versions/epsilon/art/previews/round-23-portal-warp/engine-final/test_coordination.txt)
- [test_directional_review.txt](../assets/79/79a81ff712ebeb5281d546da7cbd3b0030fc50d45ac258bca7dd16e4523b5035.txt) — [versions/epsilon/art/previews/round-23-portal-warp/engine-final/test_directional_review.txt](../../versions/epsilon/art/previews/round-23-portal-warp/engine-final/test_directional_review.txt)
- [test_food_library.txt](../assets/f6/f61f82c842f366cb70fbfa45751678e62cde0a896b2fa26ef1529a74c825ea6b.txt) — [versions/epsilon/art/previews/round-23-portal-warp/engine-final/test_food_library.txt](../../versions/epsilon/art/previews/round-23-portal-warp/engine-final/test_food_library.txt)
- [test_reference_scene.txt](../assets/d3/d303697afafd228645e504c166c558f595dea58987f3266923184d857349d38d.txt) — [versions/epsilon/art/previews/round-23-portal-warp/engine-final/test_reference_scene.txt](../../versions/epsilon/art/previews/round-23-portal-warp/engine-final/test_reference_scene.txt)
- [test_snake_motion_path.txt](../assets/18/18fa5f48150c66c166569b8a382330bc08d11a82a1c5be3053bb5fcf58603871.txt) — [versions/epsilon/art/previews/round-23-portal-warp/engine-final/test_snake_motion_path.txt](../../versions/epsilon/art/previews/round-23-portal-warp/engine-final/test_snake_motion_path.txt)
- [test_snake_rig.txt](../assets/96/9651f19b2bbac1b37ea6c3e09b5799279f48e7fae6a8d99fa1f03d6005ab5d70.txt) — [versions/epsilon/art/previews/round-23-portal-warp/engine-final/test_snake_rig.txt](../../versions/epsilon/art/previews/round-23-portal-warp/engine-final/test_snake_rig.txt)
- [test_sprite_lab.txt](../assets/63/63d7ecd13dfb9f07536e65889bffd3cf6e5abebeff7cb85f9ae8922400e1dfbe.txt) — [versions/epsilon/art/previews/round-23-portal-warp/engine-final/test_sprite_lab.txt](../../versions/epsilon/art/previews/round-23-portal-warp/engine-final/test_sprite_lab.txt)
- [test_web_review.txt](../assets/4f/4fde31203c77a5332db9099af7a38a47042ad069fa042bcaa2ca2229f3c70ee6.txt) — [versions/epsilon/art/previews/round-23-portal-warp/engine-final/test_web_review.txt](../../versions/epsilon/art/previews/round-23-portal-warp/engine-final/test_web_review.txt)
- [test_arena_motion_path.txt](../assets/93/93a13917f41b19b2623154ba41bb7b09c94b2af9e2dee9696e7f51d2b8a8fd89.txt) — [versions/epsilon/art/previews/round-23-portal-warp/engine/test_arena_motion_path.txt](../../versions/epsilon/art/previews/round-23-portal-warp/engine/test_arena_motion_path.txt)
- [test_arena_motion_review.txt](../assets/f7/f7a2dd49a2d3203fc3fd0f704a13794180169139f400b8c2d138a87a9fa9744b.txt) — [versions/epsilon/art/previews/round-23-portal-warp/engine/test_arena_motion_review.txt](../../versions/epsilon/art/previews/round-23-portal-warp/engine/test_arena_motion_review.txt)
- [test_arena_review.txt](../assets/74/743d277f282b0016058d97fbd82b3f786b4101969a485f222c75952ec9d08441.txt) — [versions/epsilon/art/previews/round-23-portal-warp/engine/test_arena_review.txt](../../versions/epsilon/art/previews/round-23-portal-warp/engine/test_arena_review.txt)
- [test_arena_review_v2.txt](../assets/9d/9d5b6b4a2f069255ad242f324a6774d0d3a3cce42015191b1f7eb2c321687882.txt) — [versions/epsilon/art/previews/round-23-portal-warp/engine/test_arena_review_v2.txt](../../versions/epsilon/art/previews/round-23-portal-warp/engine/test_arena_review_v2.txt)
- [test_arena_review_v3.txt](../assets/75/750146701660590bfbfce8b0ce9c2866e2753c514db07ec4109ee5c5411d5ce4.txt) — [versions/epsilon/art/previews/round-23-portal-warp/engine/test_arena_review_v3.txt](../../versions/epsilon/art/previews/round-23-portal-warp/engine/test_arena_review_v3.txt)
- [test_arena_review_v4.txt](../assets/2c/2c78d6a7fd822e0308e5b7ae4538cb3f3ed0e5e79b31c5175daeeb731febcf29.txt) — [versions/epsilon/art/previews/round-23-portal-warp/engine/test_arena_review_v4.txt](../../versions/epsilon/art/previews/round-23-portal-warp/engine/test_arena_review_v4.txt)
- [test_coordinated_head.txt](../assets/17/17138dbf7383f3ccbb4bee0e6e38983623e875b0377dfbfda42d24b05e4ace56.txt) — [versions/epsilon/art/previews/round-23-portal-warp/engine/test_coordinated_head.txt](../../versions/epsilon/art/previews/round-23-portal-warp/engine/test_coordinated_head.txt)
- [test_coordination.txt](../assets/3d/3d135d04072b2d8b22afe7f426a3eb5f6464d3c8a1c8bfc73579b09296bf124d.txt) — [versions/epsilon/art/previews/round-23-portal-warp/engine/test_coordination.txt](../../versions/epsilon/art/previews/round-23-portal-warp/engine/test_coordination.txt)
- [test_directional_review.txt](../assets/41/4197ffadc12e1d8672956217b928bb615da95b674b42ba6f8ca6e74481f012bd.txt) — [versions/epsilon/art/previews/round-23-portal-warp/engine/test_directional_review.txt](../../versions/epsilon/art/previews/round-23-portal-warp/engine/test_directional_review.txt)
- [test_food_library.txt](../assets/a7/a7052b01f3064577f2649efcb64525fa3179aad67fa3919a48cbd15860ae9fbb.txt) — [versions/epsilon/art/previews/round-23-portal-warp/engine/test_food_library.txt](../../versions/epsilon/art/previews/round-23-portal-warp/engine/test_food_library.txt)
- [test_reference_scene.txt](../assets/6f/6ffa5b8f38e8e11e3fd009abf868644cac6bc400709bc889a4370647bedb6be6.txt) — [versions/epsilon/art/previews/round-23-portal-warp/engine/test_reference_scene.txt](../../versions/epsilon/art/previews/round-23-portal-warp/engine/test_reference_scene.txt)
- [test_sprite_lab.txt](../assets/f4/f471928335318ea39204239704b75a95a0d0327cb4637742ebe14fa1b0eff336.txt) — [versions/epsilon/art/previews/round-23-portal-warp/engine/test_sprite_lab.txt](../../versions/epsilon/art/previews/round-23-portal-warp/engine/test_sprite_lab.txt)
- [test_web_review.txt](../assets/95/959f65fcb34b6226f28caab459413f3560a4b2393947bef8bf5addcc3859350d.txt) — [versions/epsilon/art/previews/round-23-portal-warp/engine/test_web_review.txt](../../versions/epsilon/art/previews/round-23-portal-warp/engine/test_web_review.txt)
- [native-capture-v1.txt](../assets/ba/ba9e12fc3f944eb2a4b96acc124cb03620770d63d483f77f23f9cbf26232cf2e.txt) — [versions/epsilon/art/previews/round-23-portal-warp/native-capture-v1.txt](../../versions/epsilon/art/previews/round-23-portal-warp/native-capture-v1.txt)
- [portal-checks-v1.txt](../assets/6c/6ce2181b3f7e80e8a974819cfdb60496ad3661772f0cd0760e11b434843ede7c.txt) — [versions/epsilon/art/previews/round-23-portal-warp/portal-checks-v1.txt](../../versions/epsilon/art/previews/round-23-portal-warp/portal-checks-v1.txt)
- [preproduction-checks-v1.txt](../assets/9b/9bcb73fa360b5f17095f2c0671624066305a709dd71fd39519902e9fa5c41fcc.txt) — [versions/epsilon/art/previews/round-23-portal-warp/preproduction-checks-v1.txt](../../versions/epsilon/art/previews/round-23-portal-warp/preproduction-checks-v1.txt)
- [stone-preservation-v1.json](../assets/19/1924133740dc9aab2666213c5f550a734dc2f23d628cf3dd7ea7d555364aa935.json) — [versions/epsilon/art/previews/round-23-portal-warp/stone-preservation-v1.json](../../versions/epsilon/art/previews/round-23-portal-warp/stone-preservation-v1.json)
- [pack.swift](../assets/98/98c05282f4b3c7aded673d84bb7e0cbc9a82b08514d13eed5ccbdeff76b4e949.swift) — [versions/epsilon/art/source/round-23-portal-warp/pack.swift](../../versions/epsilon/art/source/round-23-portal-warp/pack.swift)
- [prompt-v1.txt](../assets/18/183a33f3862efd1878bed00f558f0594f04f45365c2f790e8be78f99b68eca1e.txt) — [versions/epsilon/art/source/round-23-portal-warp/prompt-v1.txt](../../versions/epsilon/art/source/round-23-portal-warp/prompt-v1.txt)
- [provenance-v1.json](../assets/99/99f9cb531afc361fbe484653739bb921e9b3913f8512671c4b430486ae039e19.json) — [versions/epsilon/art/source/round-23-portal-warp/provenance-v1.json](../../versions/epsilon/art/source/round-23-portal-warp/provenance-v1.json)
- [mechanism-art-v1.json](../assets/bf/bf48e6301ff768070874ca4d77cfb7b62dc8708c70be2c6647e6e4ad913031b8.json) — [versions/epsilon/data/design/mechanism-art-v1.json](../../versions/epsilon/data/design/mechanism-art-v1.json)
- [preproduction_review.gd](../assets/95/954e100f06da2faa85740e403f6be6f7b4056d8c06a75c03723b977d311ce67c.gd) — [versions/epsilon/presentation/preproduction_review.gd](../../versions/epsilon/presentation/preproduction_review.gd)
- [test_portal_warp.gd](../assets/4b/4b50ee127662cf973ae78424c7a4bd950ac6fc163f529340188a55e1169730a3.gd) — [versions/epsilon/tests/test_portal_warp.gd](../../versions/epsilon/tests/test_portal_warp.gd)

## Related documentation

- [Portal warp review and recipes](../../versions/epsilon/art/previews/round-23-portal-warp/README.md)

## Archive record

59 source files, 59 distinct file contents. [Entry metadata](../entries/r23-01-magical-portal-centers.json) · [Snapshot hashes and provenance](../index.json)
