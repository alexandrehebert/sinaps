# Motion v7: Charlie moves over a fixed food bulge

[Main changelog](../../CHANGELOG.md) · [History guide](../README.md) · [Previous change](r19-01-development-history.md) · [Next change](r19-04-canopy-v2-ghost-leaf.md)

Anchor the swallowed rosehip bulge to its original board cell so movement carries Charlie over it and stopping leaves it still; provide a new native video.

Status: review pending. Change date: 2026-11-28.

Files first archived on 2026-11-28. This page displays immutable snapshots; source links open working files.

## What changed

Replace elapsed-time digestion travel with a retained food coordinate on the East study rail. Keep one-cell growth and body texture registration; extend the straight travel by half a cell to reveal the bulge behind the fitted head while keeping the entire head inside the arena, then hold still for two seconds. Update English and French status text and coordination guidance.

All twelve Godot 4.6.3 suites pass. Regressions cover the fixed food coordinate during growth, motion and stopping, tail clearance on a longer path, pause/reset, frame rates and time jumps. Native capture passes 14 rendered states, checks body coverage and held scales, verifies 285 moving neck pixels and 3121 protected master pixels, and confirms identical stopped snake pixels 1.5 seconds apart.

The native 110-frame recording is 744 by 764 pixels at 24 fps, lasting 4.583 seconds. The repository encoder reopens the completed H.264 MP4 to verify dimensions, frame rate and duration and save a decoded proof frame. Twilight Forest v10 remains the approved fixed reference; motion v7 awaits visual review. No new generated artwork or image-generation prompts were used.

## Videos

### motion-v7.mp4

<video controls preload="metadata" src="../assets/67/67bbad694eecc257b6ab71982a67893c4541c8954b414f528f3cbb1da0d3e24d.mp4" poster="../assets/25/25db9c3f5134cd48bda816f2e1c7f0f0ee8b038c47892a566380060a869d7429.png"></video>

[Open video](../assets/67/67bbad694eecc257b6ab71982a67893c4541c8954b414f528f3cbb1da0d3e24d.mp4)

Live source: [versions/epsilon/art/previews/round-18-motion/motion-v7.mp4](../../versions/epsilon/art/previews/round-18-motion/motion-v7.mp4)

## Images and artwork

### motion-complete-v7.png

![motion-complete-v7.png](../assets/fe/fedc5996bde4ae0270cb51926f04fee85527eb015417f619808ec4268bfc155b.png)

Live source: [versions/epsilon/art/previews/round-18-motion/motion-complete-v7.png](../../versions/epsilon/art/previews/round-18-motion/motion-complete-v7.png) · [versions/epsilon/art/previews/round-18-motion/motion-stopped-early-v7.png](../../versions/epsilon/art/previews/round-18-motion/motion-stopped-early-v7.png) · [versions/epsilon/art/previews/round-18-motion/motion-stopped-late-v7.png](../../versions/epsilon/art/previews/round-18-motion/motion-stopped-late-v7.png) · [versions/epsilon/art/previews/round-18-motion/motion-travel-end-v7.png](../../versions/epsilon/art/previews/round-18-motion/motion-travel-end-v7.png)

### motion-contact-v7.png

![motion-contact-v7.png](../assets/9e/9e473954a0fb742d5075e8f387edcd22e3439ff37c8584c1b2ffb7366de182e8.png)

Live source: [versions/epsilon/art/previews/round-18-motion/motion-contact-v7.png](../../versions/epsilon/art/previews/round-18-motion/motion-contact-v7.png)

### motion-digestion-v7.png

![motion-digestion-v7.png](../assets/6e/6e187090ff1a5d6f40a0a69e0e03f15236c8be89af709a433e3aff2b80874da8.png)

Live source: [versions/epsilon/art/previews/round-18-motion/motion-digestion-v7.png](../../versions/epsilon/art/previews/round-18-motion/motion-digestion-v7.png)

### motion-growth-early-v7.png

![motion-growth-early-v7.png](../assets/a4/a48883b418482bbedff0df8d5cdd5c728497f816fb667e6420f1b7affd8e4abb.png)

Live source: [versions/epsilon/art/previews/round-18-motion/motion-growth-early-v7.png](../../versions/epsilon/art/previews/round-18-motion/motion-growth-early-v7.png)

### motion-growth-late-v7.png

![motion-growth-late-v7.png](../assets/8f/8fac691b215b13ab2d55ba69f8bde7730470a3eb3e9ea14150b85f7d3494a872.png)

Live source: [versions/epsilon/art/previews/round-18-motion/motion-growth-late-v7.png](../../versions/epsilon/art/previews/round-18-motion/motion-growth-late-v7.png)

### motion-resumed-v7.png

![motion-resumed-v7.png](../assets/34/34965a432631c5b576fbb6518caa896c5715827222c11999bc0bd5250721ca1b.png)

Live source: [versions/epsilon/art/previews/round-18-motion/motion-resumed-v7.png](../../versions/epsilon/art/previews/round-18-motion/motion-resumed-v7.png)

### motion-start-guides-v7.png

![motion-start-guides-v7.png](../assets/e0/e018e05815b737709109cab8aa7b6cb6d2166e824595f83c77a7831154edbd21.png)

Live source: [versions/epsilon/art/previews/round-18-motion/motion-start-guides-v7.png](../../versions/epsilon/art/previews/round-18-motion/motion-start-guides-v7.png)

### motion-start-v7.png

![motion-start-v7.png](../assets/e5/e5d2e5a33ac35e9044027a60b5dc5b4f297d119151a032bdfe2225b109edabc1.png)

Live source: [versions/epsilon/art/previews/round-18-motion/motion-start-v7.png](../../versions/epsilon/art/previews/round-18-motion/motion-start-v7.png)

### motion-stopped-guides-v7.png

![motion-stopped-guides-v7.png](../assets/71/7172f1fc9bf0a7a46fcb31ad3fc53a4fdf77565dd09b173cdcad5fed991d7eb3.png)

Live source: [versions/epsilon/art/previews/round-18-motion/motion-stopped-guides-v7.png](../../versions/epsilon/art/previews/round-18-motion/motion-stopped-guides-v7.png)

### motion-v7.proof.png

![motion-v7.proof.png](../assets/25/25db9c3f5134cd48bda816f2e1c7f0f0ee8b038c47892a566380060a869d7429.png)

Live source: [versions/epsilon/art/previews/round-18-motion/motion-v7.proof.png](../../versions/epsilon/art/previews/round-18-motion/motion-v7.proof.png)

## Sources, prompts and reports

- [COORDINATION.md](../assets/1c/1c6f4baee2f7a34c239f65309624812d2be58db1a0d8ede80c8b4284c47811c5.md.txt) — [versions/epsilon/COORDINATION.md](../../versions/epsilon/COORDINATION.md)
- [PLAN.md](../assets/50/50dbae00d358a1530c1e8ca02e52097c31227333338c3f03db9a4d73796269c7.md.txt) — [versions/epsilon/PLAN.md](../../versions/epsilon/PLAN.md)
- [PRODUCTION.md](../assets/6f/6ff9422f090e7d8c691c9ff86492a8eeaf245a38ccacc4dad832e620328e4552.md.txt) — [versions/epsilon/PRODUCTION.md](../../versions/epsilon/PRODUCTION.md)
- [native-capture.txt](../assets/ae/aed92fe682681aaf743379c99646bf738a04961dc63947beaed7c74e00c337ab.txt) — [versions/epsilon/art/exports/engine-validation/motion-v7/native-capture.txt](../../versions/epsilon/art/exports/engine-validation/motion-v7/native-capture.txt)
- [test_arena_motion_path.txt](../assets/68/68b6e4839cc5f4f51224abe62c54ea1265611a26f95b17540b41b8e76ee9a646.txt) — [versions/epsilon/art/exports/engine-validation/motion-v7/test_arena_motion_path.txt](../../versions/epsilon/art/exports/engine-validation/motion-v7/test_arena_motion_path.txt)
- [test_arena_motion_review.txt](../assets/68/683dbc4576be55694c4510071d410311553f827b5e2a6c37b5ec43b41ab63020.txt) — [versions/epsilon/art/exports/engine-validation/motion-v7/test_arena_motion_review.txt](../../versions/epsilon/art/exports/engine-validation/motion-v7/test_arena_motion_review.txt)
- [test_arena_review.txt](../assets/08/0894ad77f44c6ed2dbb6482452ec36851ad519b72f2e700a1dfda29743521047.txt) — [versions/epsilon/art/exports/engine-validation/motion-v7/test_arena_review.txt](../../versions/epsilon/art/exports/engine-validation/motion-v7/test_arena_review.txt)
- [test_arena_review_v2.txt](../assets/85/857698a6949e3a5b682ccb491e978a0596a3c3f5e9a0164d02a5355e80c1d1c0.txt) — [versions/epsilon/art/exports/engine-validation/motion-v7/test_arena_review_v2.txt](../../versions/epsilon/art/exports/engine-validation/motion-v7/test_arena_review_v2.txt)
- [test_arena_review_v3.txt](../assets/ff/ffd4284c44271a254849a69c5d9c7e92d6d6f7fdadb215111cff32e5d3406613.txt) — [versions/epsilon/art/exports/engine-validation/motion-v7/test_arena_review_v3.txt](../../versions/epsilon/art/exports/engine-validation/motion-v7/test_arena_review_v3.txt)
- [test_arena_review_v4.txt](../assets/02/021fa6a8c3a9951bc17a4e08125a355ff4b53a65dcecda60690c4b77fcf1853b.txt) — [versions/epsilon/art/exports/engine-validation/motion-v7/test_arena_review_v4.txt](../../versions/epsilon/art/exports/engine-validation/motion-v7/test_arena_review_v4.txt)
- [test_coordinated_head.txt](../assets/22/2289dcba9a97d57e3a91f154ffc35eb236b43fbad33c47c118b9220746c27940.txt) — [versions/epsilon/art/exports/engine-validation/motion-v7/test_coordinated_head.txt](../../versions/epsilon/art/exports/engine-validation/motion-v7/test_coordinated_head.txt)
- [test_coordination.txt](../assets/96/9672c714564cc520338c0b854a25542d53a78e3f0f9e3b1d05618962aea280a7.txt) — [versions/epsilon/art/exports/engine-validation/motion-v7/test_coordination.txt](../../versions/epsilon/art/exports/engine-validation/motion-v7/test_coordination.txt)
- [test_directional_review.txt](../assets/74/74f90078305d8ff5e375351515709179c5f142ca0ee1b2b41bf9f9c2c31e074f.txt) — [versions/epsilon/art/exports/engine-validation/motion-v7/test_directional_review.txt](../../versions/epsilon/art/exports/engine-validation/motion-v7/test_directional_review.txt)
- [test_food_library.txt](../assets/4f/4fc20dc61b8646797e87c8ba5d14a36941a275b26f8edf4c096c327179fde3c1.txt) — [versions/epsilon/art/exports/engine-validation/motion-v7/test_food_library.txt](../../versions/epsilon/art/exports/engine-validation/motion-v7/test_food_library.txt)
- [test_reference_scene.txt](../assets/e9/e9a3785847ad55d8bc80394cb73b351d924571fcb33e98daa149054333cb5f25.txt) — [versions/epsilon/art/exports/engine-validation/motion-v7/test_reference_scene.txt](../../versions/epsilon/art/exports/engine-validation/motion-v7/test_reference_scene.txt)
- [test_sprite_lab.txt](../assets/14/14a31dec40f403fac0a2baa86aac77da059504090a986fca18ad2e51a1a49e44.txt) — [versions/epsilon/art/exports/engine-validation/motion-v7/test_sprite_lab.txt](../../versions/epsilon/art/exports/engine-validation/motion-v7/test_sprite_lab.txt)
- [README.md](../assets/f8/f8cdbcfdedb176922572bef965c778792e8a24c572bff1293a8c6eb8b207f7a9.md.txt) — [versions/epsilon/art/previews/round-18-motion/README.md](../../versions/epsilon/art/previews/round-18-motion/README.md)
- [motion-bulge-checks-v7.json](../assets/a4/a44175de49776af8b22297ad06b1ae5b885b1327ab1e9cb60f55716967d6640f.json) — [versions/epsilon/art/previews/round-18-motion/motion-bulge-checks-v7.json](../../versions/epsilon/art/previews/round-18-motion/motion-bulge-checks-v7.json)
- [motion-neck-checks-v7.json](../assets/8a/8abe5a10eee7dd0d0364da6214795af2d80ac7c514ad60d400909b76ccf8909a.json) — [versions/epsilon/art/previews/round-18-motion/motion-neck-checks-v7.json](../../versions/epsilon/art/previews/round-18-motion/motion-neck-checks-v7.json)
- [motion-v7.json](../assets/83/8335d35ed298f1af35c4218383222a548f3aadd2cb70e1160ac716c2aa1a0fc1.json) — [versions/epsilon/art/previews/round-18-motion/motion-v7.json](../../versions/epsilon/art/previews/round-18-motion/motion-v7.json)
- [fr.po](../assets/35/3575d0f70f129bf9083a265d268b83f42c364a0d908981bfa2e7e6a15b23fb5b.po) — [versions/epsilon/localization/fr.po](../../versions/epsilon/localization/fr.po)
- [arena_motion_path.gd](../assets/f1/f145a1564f01c5c2283420bfa7426b3f995b621c7ca7785b9b8c25e081e73dc1.gd) — [versions/epsilon/presentation/arena_motion_path.gd](../../versions/epsilon/presentation/arena_motion_path.gd)
- [arena_motion_review.gd](../assets/e5/e518bde0cd344ada4098f0e1b97cb15cc6189366b5cf7db2b126bdf176d9af08.gd) — [versions/epsilon/presentation/arena_motion_review.gd](../../versions/epsilon/presentation/arena_motion_review.gd)
- [capture_arena_motion.gd](../assets/38/38930981e0e2f7d8ae89d14ad7df35861a716abd1cb4a22568de42431b7f1bdf.gd) — [versions/epsilon/tests/capture_arena_motion.gd](../../versions/epsilon/tests/capture_arena_motion.gd)
- [test_arena_motion_path.gd](../assets/b6/b62f7c1e5a2f5df956b192a9a8dc545f25173b5d9399f0fd06dbafedca09e556.gd) — [versions/epsilon/tests/test_arena_motion_path.gd](../../versions/epsilon/tests/test_arena_motion_path.gd)
- [test_arena_motion_review.gd](../assets/7a/7ae45938e4b1d08a62db4c90e0bbf79014edeec5ba5d6c71916f6d0e4726ef67.gd) — [versions/epsilon/tests/test_arena_motion_review.gd](../../versions/epsilon/tests/test_arena_motion_review.gd)
- [encode_coordination_video.swift](../assets/7e/7e2eee6058dfde2bd698382e8e92db60d3dfec93036bf1568685a28e257a1d5a.swift) — [versions/epsilon/tools/encode_coordination_video.swift](../../versions/epsilon/tools/encode_coordination_video.swift)

## Archive record

41 source files, 38 distinct file contents. [Entry metadata](../entries/r19-02-motion-v7-fixed-bulge.json) · [Snapshot hashes and provenance](../index.json)
