# Canopy v2: remove the translucent duplicate leaf

[Main changelog](../../CHANGELOG.md) · [History guide](../README.md) · [Previous change](r19-02-motion-v7-fixed-bulge.md) · [Next change](r19-05-wall-shadow-v11.md)

Remove the shifted central green leaf copy and its cast shadow from the shared Twilight Forest arena and motion study.

Status: review pending. Change date: 2026-11-28.

Files first archived on 2026-11-28. This page displays immutable snapshots; source links open working files.

## What changed

The reported ghost leaf was a second cutting of the green clump already painted into the forest rim. Its color-keyed opacity exposed the floor through the copied leaves. A new versioned packer omits only this cutting; the original illustration, v1 exports, approved v10 captures and both side overhangs are retained. No generated artwork or image-generation prompt was used.

Native macOS Godot 4.6.3 captures use the approved v10 pose, 744 by 764 frame and 48 px grid. Clean, guide and shadows-disabled comparisons show that every pixel outside the removed clump and its shadow is identical. The export loses 1124 nontransparent pixels; the shaded native frame changes 2039 pixels within x=294–355, y=56–119. The central duplicate has zero remaining alpha.

All twelve Godot suites pass. Native motion capture passes 12 rendered states, body coverage, held scales, 285 moving neck pixels, 3121 protected head/cloth pixels and a board-fixed food bulge. The initial restricted headless suite encountered the known macOS system certificate error; the permitted outside-sandbox rerun passed. Eight history and seventeen factory unit tests pass.

Update the asset manifest, source guide, roadmap and reference-capture instructions. The original factory baseline hashes are retained; owned paths scope this delivery away from concurrent history/factory work in the shared checkout. This correction awaits visual review. No Web export or phone verification was performed.

## Verification

PASS: versioned packing, twelve Godot suites, native fixed-pose and twelve motion states, localized pixel comparison, eight history regressions and seventeen factory regressions. Native launches and the successful suite rerun used the outside-sandbox repository launcher. Visual approval and Web/mobile behavior remain unverified. History build and the scoped factory delivery gate pass, including global immutable bindings, recorded snapshot hashes, generated documents and documentation links.

```sh
python3 tools/factory.py start ghost-leaf-fix
cd epsilon && swift -module-cache-path /tmp/sinaps-swift-cache art/source/round-17-arena/canopy/pack-v2.swift
SINAPS_CHECK_REPORT_DIR=epsilon/art/exports/engine-validation/canopy-v2 epsilon/tools/check_godot.sh
SINAPS_CAPTURE_DIR=res://art/previews/round-17-arena/canopy-v2/before epsilon/tools/godot.sh --path epsilon --script res://tests/capture_arena_review.gd --audio-driver Dummy -- --v4 --reference-pose
SINAPS_CAPTURE_DIR=res://art/previews/round-17-arena/canopy-v2/after epsilon/tools/godot.sh --path epsilon --script res://tests/capture_arena_review.gd --audio-driver Dummy -- --v4 --reference-pose
SINAPS_CAPTURE_DIR=res://art/previews/round-17-arena/canopy-v2/motion epsilon/tools/godot.sh --path epsilon --script res://tests/capture_arena_motion.gd --audio-driver Dummy
cd epsilon && swift -module-cache-path /tmp/sinaps-swift-cache art/source/round-17-arena/canopy/review-v2.swift
python3 -m unittest discover -s history/tools -p 'test_*.py'
python3 -m unittest discover -s tools -p 'test_*.py'
python3 history/tools/history.py build
python3 tools/factory.py verify --session ghost-leaf-fix
```

## Images and artwork

### forest-canopy-leaves-v2.png

![forest-canopy-leaves-v2.png](../assets/53/538cb651b3dc3dbb963fdac2fd078c9924210285579847037b88634e0e70db00.png)

Live source: [versions/epsilon/art/exports/arena-review-v4/forest-canopy-leaves-v2.png](../../versions/epsilon/art/exports/arena-review-v4/forest-canopy-leaves-v2.png)

### godot-pose-grid-v10.png

![godot-pose-grid-v10.png](../assets/f0/f0cb95fd15d6c7643b3faee0aed6178cf08c4f64c57c3edf434fbdf59d72f9ac.png)

Live source: [versions/epsilon/art/previews/round-17-arena/canopy-v2/after/godot-pose-grid-v10.png](../../versions/epsilon/art/previews/round-17-arena/canopy-v2/after/godot-pose-grid-v10.png)

### godot-pose-no-shadows-v10.png

![godot-pose-no-shadows-v10.png](../assets/74/74b7defd06ba42efd0482544acf06f23059e280358caa50ce7456d0c81a4fa5f.png)

Live source: [versions/epsilon/art/previews/round-17-arena/canopy-v2/after/godot-pose-no-shadows-v10.png](../../versions/epsilon/art/previews/round-17-arena/canopy-v2/after/godot-pose-no-shadows-v10.png)

### godot-pose-v10.png

![godot-pose-v10.png](../assets/cf/cfd4c83671bb0f19d88a6ed799376aa07803e92d7d2a0e432e54c43eb678eec8.png)

Live source: [versions/epsilon/art/previews/round-17-arena/canopy-v2/after/godot-pose-v10.png](../../versions/epsilon/art/previews/round-17-arena/canopy-v2/after/godot-pose-v10.png)

### godot-pose-grid-v10.png

![godot-pose-grid-v10.png](../assets/ac/ac753d4874954bde403dae432077753cfb4164c9349a9210c0eeaec08fe3a4b1.png)

Live source: [versions/epsilon/art/previews/round-17-arena/canopy-v2/before/godot-pose-grid-v10.png](../../versions/epsilon/art/previews/round-17-arena/canopy-v2/before/godot-pose-grid-v10.png)

### godot-pose-no-shadows-v10.png

![godot-pose-no-shadows-v10.png](../assets/5f/5f6c9cbe28b8fa1a9e561939591aeec2cb0d45f6669d772923e484b7e67f833a.png)

Live source: [versions/epsilon/art/previews/round-17-arena/canopy-v2/before/godot-pose-no-shadows-v10.png](../../versions/epsilon/art/previews/round-17-arena/canopy-v2/before/godot-pose-no-shadows-v10.png)

### godot-pose-v10.png

![godot-pose-v10.png](../assets/c3/c34ef9161a0bc0a5d958d887b08b5356fb8e2afa684ed0404e74b90f0cb7702c.png)

Live source: [versions/epsilon/art/previews/round-17-arena/canopy-v2/before/godot-pose-v10.png](../../versions/epsilon/art/previews/round-17-arena/canopy-v2/before/godot-pose-v10.png)

### comparison-v2.png

![comparison-v2.png](../assets/16/166c94bb53284dd431f6f27757f97d08a18e30da5b9b5f52a46e34c349140583.png)

Live source: [versions/epsilon/art/previews/round-17-arena/canopy-v2/comparison-v2.png](../../versions/epsilon/art/previews/round-17-arena/canopy-v2/comparison-v2.png)

### motion-complete-v7.png

![motion-complete-v7.png](../assets/92/927e36ac7ba6275fec8d918ba4bac1674040fdfa0e98d0ce5d91f0b060401dcc.png)

Live source: [versions/epsilon/art/previews/round-17-arena/canopy-v2/motion/motion-complete-v7.png](../../versions/epsilon/art/previews/round-17-arena/canopy-v2/motion/motion-complete-v7.png) · [versions/epsilon/art/previews/round-17-arena/canopy-v2/motion/motion-stopped-early-v7.png](../../versions/epsilon/art/previews/round-17-arena/canopy-v2/motion/motion-stopped-early-v7.png) · [versions/epsilon/art/previews/round-17-arena/canopy-v2/motion/motion-stopped-late-v7.png](../../versions/epsilon/art/previews/round-17-arena/canopy-v2/motion/motion-stopped-late-v7.png) · [versions/epsilon/art/previews/round-17-arena/canopy-v2/motion/motion-travel-end-v7.png](../../versions/epsilon/art/previews/round-17-arena/canopy-v2/motion/motion-travel-end-v7.png)

### motion-contact-v7.png

![motion-contact-v7.png](../assets/3c/3c47cfcb4b6ed6133c81d584c2302a3009999d7fc0df07f86ce2f94013c02dc9.png)

Live source: [versions/epsilon/art/previews/round-17-arena/canopy-v2/motion/motion-contact-v7.png](../../versions/epsilon/art/previews/round-17-arena/canopy-v2/motion/motion-contact-v7.png)

### motion-digestion-v7.png

![motion-digestion-v7.png](../assets/27/279c922e61e49c191a5b66dbaf44a3575f4538e9a8fc14639b7258d2cb699b09.png)

Live source: [versions/epsilon/art/previews/round-17-arena/canopy-v2/motion/motion-digestion-v7.png](../../versions/epsilon/art/previews/round-17-arena/canopy-v2/motion/motion-digestion-v7.png)

### motion-growth-early-v7.png

![motion-growth-early-v7.png](../assets/64/64b57cfb48d392e194354eb249d5221256f55a95e5a05ce6cf7f795be18b6788.png)

Live source: [versions/epsilon/art/previews/round-17-arena/canopy-v2/motion/motion-growth-early-v7.png](../../versions/epsilon/art/previews/round-17-arena/canopy-v2/motion/motion-growth-early-v7.png)

### motion-growth-late-v7.png

![motion-growth-late-v7.png](../assets/cb/cbc9962fe8d31468dbf1eeaefe0727c877c6488a310785c0eceb5dbda32cf1ef.png)

Live source: [versions/epsilon/art/previews/round-17-arena/canopy-v2/motion/motion-growth-late-v7.png](../../versions/epsilon/art/previews/round-17-arena/canopy-v2/motion/motion-growth-late-v7.png)

### motion-resumed-v7.png

![motion-resumed-v7.png](../assets/ce/ceb95091a496bcdfb62f484ad5afb8b78438b802c66b87b74b6f3174d58d7638.png)

Live source: [versions/epsilon/art/previews/round-17-arena/canopy-v2/motion/motion-resumed-v7.png](../../versions/epsilon/art/previews/round-17-arena/canopy-v2/motion/motion-resumed-v7.png)

### motion-start-guides-v7.png

![motion-start-guides-v7.png](../assets/4f/4f52009dfb99be79ff0c388c72ad4db227e4dcd9a28c36d31ee5fe6ea91c5b05.png)

Live source: [versions/epsilon/art/previews/round-17-arena/canopy-v2/motion/motion-start-guides-v7.png](../../versions/epsilon/art/previews/round-17-arena/canopy-v2/motion/motion-start-guides-v7.png)

### motion-start-v7.png

![motion-start-v7.png](../assets/21/21f59293376e8cbac4ed6a825276bd8dab22ad3afe7a23058e6c7ff61a20c556.png)

Live source: [versions/epsilon/art/previews/round-17-arena/canopy-v2/motion/motion-start-v7.png](../../versions/epsilon/art/previews/round-17-arena/canopy-v2/motion/motion-start-v7.png)

### motion-stopped-guides-v7.png

![motion-stopped-guides-v7.png](../assets/80/804976106e3b211b977c5970847965c118e21374f0be50b2c227de87c83a9a84.png)

Live source: [versions/epsilon/art/previews/round-17-arena/canopy-v2/motion/motion-stopped-guides-v7.png](../../versions/epsilon/art/previews/round-17-arena/canopy-v2/motion/motion-stopped-guides-v7.png)

### reported-ghost-leaf.png

![reported-ghost-leaf.png](../assets/ce/ce4d31f747d2159068c367e42f65483aa9a6ca3a3ad68145aeaae4bcd71a40b8.png)

Live source: [history/inbox/r19-03-ghost-leaf/reported-ghost-leaf.png](../inbox/r19-03-ghost-leaf/reported-ghost-leaf.png)

## Sources, prompts and reports

- [PLAN.md](../assets/c9/c9ba77a39d4674f1d19adb7a3959292ffb613315c877e4fa7cc131a197522144.md.txt) — [versions/epsilon/PLAN.md](../../versions/epsilon/PLAN.md)
- [native-after.txt](../assets/26/26b920849410cb59c306a0031ac14fc7b335e062921c1cc5d2f8c057db6c2fb4.txt) — [versions/epsilon/art/exports/engine-validation/canopy-v2/native-after.txt](../../versions/epsilon/art/exports/engine-validation/canopy-v2/native-after.txt)
- [native-before.txt](../assets/b3/b33c0ea37fc71f643df750ed817e8a9577d00259cf49de7acf294f5fb59473d7.txt) — [versions/epsilon/art/exports/engine-validation/canopy-v2/native-before.txt](../../versions/epsilon/art/exports/engine-validation/canopy-v2/native-before.txt)
- [native-motion.txt](../assets/f8/f8ced5c1e7772b6d37e058315c10a4fd7a211b05abab8c853400c7d44a9f5479.txt) — [versions/epsilon/art/exports/engine-validation/canopy-v2/native-motion.txt](../../versions/epsilon/art/exports/engine-validation/canopy-v2/native-motion.txt)
- [test_arena_motion_path.txt](../assets/4c/4c688e97dcbcc90f847099d71a21007ae06061f9b4311fdc73d989d64055ec46.txt) — [versions/epsilon/art/exports/engine-validation/canopy-v2/test_arena_motion_path.txt](../../versions/epsilon/art/exports/engine-validation/canopy-v2/test_arena_motion_path.txt)
- [test_arena_motion_review.txt](../assets/4e/4ee23179de90547383c9c107bf81c43724e6d8f5ae9f43e83315ea79ef95dd45.txt) — [versions/epsilon/art/exports/engine-validation/canopy-v2/test_arena_motion_review.txt](../../versions/epsilon/art/exports/engine-validation/canopy-v2/test_arena_motion_review.txt)
- [test_arena_review.txt](../assets/ef/efaa0f6722876df7d5c7f0916d714ff7e58ed4ddf97ed0aaf5b6008f48d2af45.txt) — [versions/epsilon/art/exports/engine-validation/canopy-v2/test_arena_review.txt](../../versions/epsilon/art/exports/engine-validation/canopy-v2/test_arena_review.txt)
- [test_arena_review_v2.txt](../assets/12/128323fe668c64ebd158fb18f4e78dbbca1abc64cc8eaa77226ca50545c672a4.txt) — [versions/epsilon/art/exports/engine-validation/canopy-v2/test_arena_review_v2.txt](../../versions/epsilon/art/exports/engine-validation/canopy-v2/test_arena_review_v2.txt)
- [test_arena_review_v3.txt](../assets/04/0428a97dcb79c7d0a5263867c40fd87da5878d4153938d114b8ecb68fd5f44c4.txt) — [versions/epsilon/art/exports/engine-validation/canopy-v2/test_arena_review_v3.txt](../../versions/epsilon/art/exports/engine-validation/canopy-v2/test_arena_review_v3.txt)
- [test_arena_review_v4.txt](../assets/85/8517e4f0486935ecfeea6f9dab5801654ee6009fb0365f585f2dbae4587c2e1c.txt) — [versions/epsilon/art/exports/engine-validation/canopy-v2/test_arena_review_v4.txt](../../versions/epsilon/art/exports/engine-validation/canopy-v2/test_arena_review_v4.txt)
- [test_coordinated_head.txt](../assets/59/59c81e91e2aeba3d54c084fb9ccf8b0e1e16076252abccce6dcf9c468dc9ba7f.txt) — [versions/epsilon/art/exports/engine-validation/canopy-v2/test_coordinated_head.txt](../../versions/epsilon/art/exports/engine-validation/canopy-v2/test_coordinated_head.txt)
- [test_coordination.txt](../assets/dc/dcb1d1fbe13db02c3046a13f3cf2a50cd67d8afc27b28d200b19f1c56abf0b45.txt) — [versions/epsilon/art/exports/engine-validation/canopy-v2/test_coordination.txt](../../versions/epsilon/art/exports/engine-validation/canopy-v2/test_coordination.txt)
- [test_directional_review.txt](../assets/f0/f0a41089c18f9088a7a2b3f5a6bb0bcc1f59a9f6c16612b1e7860b46c76a2339.txt) — [versions/epsilon/art/exports/engine-validation/canopy-v2/test_directional_review.txt](../../versions/epsilon/art/exports/engine-validation/canopy-v2/test_directional_review.txt)
- [test_food_library.txt](../assets/be/bef864b2442a9a82b810b80be7b819459e0522f3d408c77b8b056552647cea84.txt) — [versions/epsilon/art/exports/engine-validation/canopy-v2/test_food_library.txt](../../versions/epsilon/art/exports/engine-validation/canopy-v2/test_food_library.txt)
- [test_reference_scene.txt](../assets/c1/c1f94ee5d87148f34f1188fcde56ae0fcda7b4db746957bfe7ce42319baf14be.txt) — [versions/epsilon/art/exports/engine-validation/canopy-v2/test_reference_scene.txt](../../versions/epsilon/art/exports/engine-validation/canopy-v2/test_reference_scene.txt)
- [test_sprite_lab.txt](../assets/d7/d7096ffe882c6c0c732c49a366359445d1d6230834802dfbf36ab0d4279004bb.txt) — [versions/epsilon/art/exports/engine-validation/canopy-v2/test_sprite_lab.txt](../../versions/epsilon/art/exports/engine-validation/canopy-v2/test_sprite_lab.txt)
- [manifest.json](../assets/10/10e135377aa72db46c37e979c616b4c03d6d002548bffffa931db735be6389fa.json) — [versions/epsilon/art/manifest.json](../../versions/epsilon/art/manifest.json)
- [README.md](../assets/c1/c1bba705297edb3c4a43af3522fed34c52d4bf5b71deeeaa01a0a8aa8d80ff62.md.txt) — [versions/epsilon/art/previews/round-17-arena/canopy-v2/README.md](../../versions/epsilon/art/previews/round-17-arena/canopy-v2/README.md)
- [motion-bulge-checks-v7.json](../assets/a4/a44175de49776af8b22297ad06b1ae5b885b1327ab1e9cb60f55716967d6640f.json) — [versions/epsilon/art/previews/round-17-arena/canopy-v2/motion/motion-bulge-checks-v7.json](../../versions/epsilon/art/previews/round-17-arena/canopy-v2/motion/motion-bulge-checks-v7.json)
- [motion-neck-checks-v7.json](../assets/8a/8abe5a10eee7dd0d0364da6214795af2d80ac7c514ad60d400909b76ccf8909a.json) — [versions/epsilon/art/previews/round-17-arena/canopy-v2/motion/motion-neck-checks-v7.json](../../versions/epsilon/art/previews/round-17-arena/canopy-v2/motion/motion-neck-checks-v7.json)
- [pixel-checks-v2.json](../assets/8c/8ced625449321535387edebb4bacfea7f4c9a99411dfbceb4c56129bc3576191.json) — [versions/epsilon/art/previews/round-17-arena/canopy-v2/pixel-checks-v2.json](../../versions/epsilon/art/previews/round-17-arena/canopy-v2/pixel-checks-v2.json)
- [README.md](../assets/ea/ea5838cf143e48164f5ce494be261422139043d044617c5284353129232741c0.md.txt) — [versions/epsilon/art/previews/round-17-arena/reference-pose/README.md](../../versions/epsilon/art/previews/round-17-arena/reference-pose/README.md)
- [README.md](../assets/e1/e1b9d3f3d7135c7f995a04f77732b539da0f80c7396debc68a3862cf7c278b37.md.txt) — [versions/epsilon/art/source/README.md](../../versions/epsilon/art/source/README.md)
- [pack-v2.swift](../assets/5e/5e5728928c19b983276a0f590ef3ee90374100e798f6f539a24ed2bf94bc580b.swift) — [versions/epsilon/art/source/round-17-arena/canopy/pack-v2.swift](../../versions/epsilon/art/source/round-17-arena/canopy/pack-v2.swift)
- [review-v2.swift](../assets/5f/5fbb324eed9fe8902b478c61558f71861d63e7f0409600881fa90cbd87ef8bd8.swift) — [versions/epsilon/art/source/round-17-arena/canopy/review-v2.swift](../../versions/epsilon/art/source/round-17-arena/canopy/review-v2.swift)
- [arena_review_v4.gd](../assets/dc/dc9dbe3d5cdfc98dc4dfc46b753f16f46b9646f599dfe636cf39eb74c2c155ce.gd) — [versions/epsilon/presentation/arena_review_v4.gd](../../versions/epsilon/presentation/arena_review_v4.gd)

## Related documentation

- [Canopy v2 native comparison and reproduction](../../versions/epsilon/art/previews/round-17-arena/canopy-v2/README.md)

## Archive record

47 source files, 44 distinct file contents. [Entry metadata](../entries/r19-04-canopy-v2-ghost-leaf.json) · [Snapshot hashes and provenance](../index.json)
