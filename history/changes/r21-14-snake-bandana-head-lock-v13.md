# Snake v13: keep the bandana attached to the head through turns

[Main changelog](../../CHANGELOG.md) · [History guide](../README.md) · [Previous change](r21-13-snake-front-seam-v12.md) · [Next change](r21-15-snake-shared-bandana-master-v14.md)

Use the skull socket, heading and width for the collar in every direction, and draw its near rim over the body join.

Status: rejected. Change date: 2026-11-29.

Files first archived on 2026-11-29. This page displays immutable snapshots; source links open working files.

## What changed

The previous collar followed the local body-path tangent in profile and blended onto the skull in rear views. Those competing frames could disagree during a turn even though geometry stayed continuous at infinitesimal view changes. The collar now remains entirely in the interpolated head frame; its existing 16 paintings use the skull heading. Only trailing fabric receives secondary motion.

The center projects 4 px behind the skull socket in profile and 8 px into the visible shoulder in rear views. The near fabric rim draws after the head, with the original painted opening revealing the skull. This covers the skin/skull join while preserving face pixels, the continuous body, growth and bandana visibility behavior. No source artwork or prompts were modified.

The original 64-heading capture and trial A are retained. Trial A put every collar 8 px into the skull and pushed the front wrap too far onto the crown; the final head-local profile/rear projection corrects that placement. Final sheets show 64 headings and 96 curved dressed/bare poses; the 36.5-second replay shows both turn orders with feeding.

All 17 Godot suites pass, including 1,944 all-heading attachment states, 752 view-boundary states, 408 dressed/bare states and 183 skin joins. Native checks find at least 357 opaque fabric/skin overlap pixels per pose and zero changes across 117,375 protected face/muzzle samples. Visual inspection of direction/route sheets, representative replay frames and the decoded movie proof found no obvious collar detachment. These checks do not grant artistic approval or real-phone acceptance. Independent read-only review checked the attachment contract and native sheets.

Restricted execution hit the documented macOS system certificate error and unavailable H.264 encoder. The repository launchers and video encoder succeeded outside the sandbox. Temporary PNG recording frames are encoding intermediates; the retained native sheets, encoded replay, decoded proof and reports are the review artifacts. No commit, push or deployment was requested or performed.

Alexandre subsequently rejected this visual result on November 29, 2026: the supplied screenshots show the bandana crossing the skull and wrapping poorly around the neck despite the passing attachment metrics. The v14 revision replaces the separate fitting with cloth derived from assembled head/neck masters and also addresses the bare neck join.

## Verification

All 17 Godot suites, 160 native pixel poses and 27 history/factory tooling tests passed. The H.264 replay was encoded from 876 frames at 640 x 320, 24 fps, 36.5 seconds; dimensions, duration and a decoded proof were verified. Native checks run on macOS Godot 4.6.3 at the approved 48 px cell scale. Head-space attachment and cloth/skin overlap pass the measured checks; artistic approval, live steering/collision integration, packaged Web and real-phone validation remain open. History build and the scoped delivery gate passed.

```sh
epsilon/tools/godot.sh --path epsilon --script res://tests/capture_snake_bandana_lock.gd --audio-driver Dummy -- --baseline
epsilon/tools/godot.sh --headless --path epsilon --quit-after 600 --script res://tests/test_snake_skin_cloth.gd
SINAPS_CHECK_REPORT_DIR=epsilon/art/previews/round-32-head-locked-bandana/engine-checks epsilon/tools/check_godot.sh > /tmp/sinaps-bandana-suite-v13.txt 2>&1
epsilon/tools/godot.sh --path epsilon --script res://tests/capture_snake_bandana_lock.gd --audio-driver Dummy -- --record
SWIFT_MODULECACHE_PATH=/tmp/sinaps-bandana-swift-cache swift -module-cache-path /tmp/sinaps-bandana-swift-cache epsilon/tools/encode_coordination_video.swift /tmp/sinaps-bandana-lock-v13 epsilon/art/previews/round-32-head-locked-bandana/bandana-turns-v13.mp4 24
python3 -m unittest discover -s history/tools -p 'test_*.py' > epsilon/art/previews/round-32-head-locked-bandana/history-tool-tests.txt 2>&1
python3 -m unittest discover -s tools -p 'test_*.py' > epsilon/art/previews/round-32-head-locked-bandana/factory-tool-tests.txt 2>&1
python3 history/tools/history.py build
python3 tools/factory.py verify --session bandana-head-lock-v13
```

## Videos

### bandana-turns-v13.mp4

<video controls preload="metadata" src="../assets/76/767c5de22a819730674906ee75b7642646d8fd1eaca51c0e083542fbb425f389.mp4" poster="../assets/a6/a679e5fafb82db200b840aca4706f327638bf05d679a4e4ed33bb41b7b32d07f.png"></video>

[Open video](../assets/76/767c5de22a819730674906ee75b7642646d8fd1eaca51c0e083542fbb425f389.mp4)

Live source: [versions/epsilon/art/previews/round-32-head-locked-bandana/bandana-turns-v13.mp4](../../versions/epsilon/art/previews/round-32-head-locked-bandana/bandana-turns-v13.mp4)

## Images and artwork

### bandana-turns-v13.proof.png

![bandana-turns-v13.proof.png](../assets/a6/a679e5fafb82db200b840aca4706f327638bf05d679a4e4ed33bb41b7b32d07f.png)

Live source: [versions/epsilon/art/previews/round-32-head-locked-bandana/bandana-turns-v13.proof.png](../../versions/epsilon/art/previews/round-32-head-locked-bandana/bandana-turns-v13.proof.png)

### directions-before-v13.png

![directions-before-v13.png](../assets/7a/7adf9261c64693263fa800f4ea2f3dbe0a5f69314bbf34049fc530f1c1757ce7.png)

Live source: [versions/epsilon/art/previews/round-32-head-locked-bandana/directions-before-v13.png](../../versions/epsilon/art/previews/round-32-head-locked-bandana/directions-before-v13.png)

### directions-v13.png

![directions-v13.png](../assets/41/41d032cf77f28b31e16c6b124fdba94cf85b531e4a8abf0b00713056c7d6d4a1.png)

Live source: [versions/epsilon/art/previews/round-32-head-locked-bandana/directions-v13.png](../../versions/epsilon/art/previews/round-32-head-locked-bandana/directions-v13.png)

### route-0-paired-v13.png

![route-0-paired-v13.png](../assets/51/519a720efc5b672e51dce23d2bb32488d84b3fceb70c71dbe6ccefd4f4c8fd48.png)

Live source: [versions/epsilon/art/previews/round-32-head-locked-bandana/route-0-paired-v13.png](../../versions/epsilon/art/previews/round-32-head-locked-bandana/route-0-paired-v13.png)

### route-1-paired-v13.png

![route-1-paired-v13.png](../assets/3d/3ddf7bd079e9c7e9693667e5be7e63c9ad19dd7280032c52f104ef21d463d8a9.png)

Live source: [versions/epsilon/art/previews/round-32-head-locked-bandana/route-1-paired-v13.png](../../versions/epsilon/art/previews/round-32-head-locked-bandana/route-1-paired-v13.png)

### route-2-paired-v13.png

![route-2-paired-v13.png](../assets/f4/f423313076b758e287fff5e765fb4d04d015f76cd40239d45803ba54e9641946.png)

Live source: [versions/epsilon/art/previews/round-32-head-locked-bandana/route-2-paired-v13.png](../../versions/epsilon/art/previews/round-32-head-locked-bandana/route-2-paired-v13.png)

### trial-a-directions-v13.png

![trial-a-directions-v13.png](../assets/66/66301b73480e84001907639204bf65222c0d51ae879bb027d8cbbeb054c13fc8.png)

Live source: [versions/epsilon/art/previews/round-32-head-locked-bandana/trial-a-directions-v13.png](../../versions/epsilon/art/previews/round-32-head-locked-bandana/trial-a-directions-v13.png)

### trial-a-route-0-paired-v13.png

![trial-a-route-0-paired-v13.png](../assets/35/35dc688bd3be323a3e1dc8f4bad75a259bef0687d798c3e34ecdb20a451c3a3a.png)

Live source: [versions/epsilon/art/previews/round-32-head-locked-bandana/trial-a-route-0-paired-v13.png](../../versions/epsilon/art/previews/round-32-head-locked-bandana/trial-a-route-0-paired-v13.png)

### trial-a-route-1-paired-v13.png

![trial-a-route-1-paired-v13.png](../assets/b5/b582e7882bc19623fe4ffabfb40a54ee74e522675546e34e4170d9e0f807bc1d.png)

Live source: [versions/epsilon/art/previews/round-32-head-locked-bandana/trial-a-route-1-paired-v13.png](../../versions/epsilon/art/previews/round-32-head-locked-bandana/trial-a-route-1-paired-v13.png)

### trial-a-route-2-paired-v13.png

![trial-a-route-2-paired-v13.png](../assets/1a/1ac7723438d4d65b18245c2f6023cde1f9dfda9dc2c2f1ada052d00b52364890.png)

Live source: [versions/epsilon/art/previews/round-32-head-locked-bandana/trial-a-route-2-paired-v13.png](../../versions/epsilon/art/previews/round-32-head-locked-bandana/trial-a-route-2-paired-v13.png)

## Sources, prompts and reports

- [COORDINATION.md](../assets/f6/f60e19356fdc150473822c63b13bc6c067847a2d126e458397ac62432b2ce820.md.txt) — [versions/epsilon/COORDINATION.md](../../versions/epsilon/COORDINATION.md)
- [PLAN.md](../assets/d5/d524dcd956df50692fe7fd07cd26e8445112270a33c3c328aaeeafdec67ab3d5.md.txt) — [versions/epsilon/PLAN.md](../../versions/epsilon/PLAN.md)
- [PRODUCTION.md](../assets/5c/5ce7529ceea795607dc3377646f8ea6e86ae0af63b1f6317fe2e21103121f5f1.md.txt) — [versions/epsilon/PRODUCTION.md](../../versions/epsilon/PRODUCTION.md)
- [README.md](../assets/2f/2fc14733169f992cc6dc3d1b3ba4893cd33f6271092f146c8dfac0445958e3d1.md.txt) — [versions/epsilon/art/previews/round-32-head-locked-bandana/README.md](../../versions/epsilon/art/previews/round-32-head-locked-bandana/README.md)
- [bandana-turns-v13.json](../assets/38/3887c541b0beb0e1f3f0c2f346ba35fb18353911993c3f1742d01622aa8b6034.json) — [versions/epsilon/art/previews/round-32-head-locked-bandana/bandana-turns-v13.json](../../versions/epsilon/art/previews/round-32-head-locked-bandana/bandana-turns-v13.json)
- [test_arena_motion_path.txt](../assets/40/408a02eb2f45b387391de24891f8aac786b08c72abfbee3a4b9e3df4d0cfaacc.txt) — [versions/epsilon/art/previews/round-32-head-locked-bandana/engine-checks/test_arena_motion_path.txt](../../versions/epsilon/art/previews/round-32-head-locked-bandana/engine-checks/test_arena_motion_path.txt)
- [test_arena_motion_review.txt](../assets/79/79061fcaea0bc50eb20d3afbfabb540e9b37fc661e79c170d81a025cfc873c4e.txt) — [versions/epsilon/art/previews/round-32-head-locked-bandana/engine-checks/test_arena_motion_review.txt](../../versions/epsilon/art/previews/round-32-head-locked-bandana/engine-checks/test_arena_motion_review.txt)
- [test_arena_review.txt](../assets/58/5834d55c13295176cf50f321c913af76825b7d19921dc1b926526a40ab97b984.txt) — [versions/epsilon/art/previews/round-32-head-locked-bandana/engine-checks/test_arena_review.txt](../../versions/epsilon/art/previews/round-32-head-locked-bandana/engine-checks/test_arena_review.txt)
- [test_arena_review_v2.txt](../assets/ec/ec2475ce68a3f504e979c03c99a51f8b89f07ae9864086bc59ca4178ba987976.txt) — [versions/epsilon/art/previews/round-32-head-locked-bandana/engine-checks/test_arena_review_v2.txt](../../versions/epsilon/art/previews/round-32-head-locked-bandana/engine-checks/test_arena_review_v2.txt)
- [test_arena_review_v3.txt](../assets/50/50fac6bbf298549411f5ae8241dbce5b8fbe006e6a39cfac149cd90b4d583a7f.txt) — [versions/epsilon/art/previews/round-32-head-locked-bandana/engine-checks/test_arena_review_v3.txt](../../versions/epsilon/art/previews/round-32-head-locked-bandana/engine-checks/test_arena_review_v3.txt)
- [test_arena_review_v4.txt](../assets/20/20d7b751d4cc041043ac73493b602f6af78a8b6baf3a31682c5acf5399ecd041.txt) — [versions/epsilon/art/previews/round-32-head-locked-bandana/engine-checks/test_arena_review_v4.txt](../../versions/epsilon/art/previews/round-32-head-locked-bandana/engine-checks/test_arena_review_v4.txt)
- [test_coordinated_head.txt](../assets/cc/ccd85d2d9de9e0e79c7af1d356c9315780209c5880475cb6e35c2206e7aba274.txt) — [versions/epsilon/art/previews/round-32-head-locked-bandana/engine-checks/test_coordinated_head.txt](../../versions/epsilon/art/previews/round-32-head-locked-bandana/engine-checks/test_coordinated_head.txt)
- [test_coordination.txt](../assets/eb/eb3a4cbdc9efc3e381fb12ec51d902c2bf35b59dc14e3bd4b76c58258e5335b1.txt) — [versions/epsilon/art/previews/round-32-head-locked-bandana/engine-checks/test_coordination.txt](../../versions/epsilon/art/previews/round-32-head-locked-bandana/engine-checks/test_coordination.txt)
- [test_directional_review.txt](../assets/c7/c761dd5c430321a971df68bd6c7eb1e3055a7dff831df4c2f9a0e600e720be23.txt) — [versions/epsilon/art/previews/round-32-head-locked-bandana/engine-checks/test_directional_review.txt](../../versions/epsilon/art/previews/round-32-head-locked-bandana/engine-checks/test_directional_review.txt)
- [test_food_library.txt](../assets/74/74f1f6d78c4c391a433d1bea299c9224c8b35f2d15b9a9f4a5b676002c3bfa45.txt) — [versions/epsilon/art/previews/round-32-head-locked-bandana/engine-checks/test_food_library.txt](../../versions/epsilon/art/previews/round-32-head-locked-bandana/engine-checks/test_food_library.txt)
- [test_reference_scene.txt](../assets/79/794d63221c4096540af7437b39cc2a66d789b1e517023ed5438fd033ba09667f.txt) — [versions/epsilon/art/previews/round-32-head-locked-bandana/engine-checks/test_reference_scene.txt](../../versions/epsilon/art/previews/round-32-head-locked-bandana/engine-checks/test_reference_scene.txt)
- [test_snake_approved_head.txt](../assets/17/179a48addf6043c3c923c41db036c9451e4012047c16786d4e278a9ed673ca60.txt) — [versions/epsilon/art/previews/round-32-head-locked-bandana/engine-checks/test_snake_approved_head.txt](../../versions/epsilon/art/previews/round-32-head-locked-bandana/engine-checks/test_snake_approved_head.txt)
- [test_snake_motion_path.txt](../assets/51/515487be55ce9ad0cd056ed4b697fc53aa571d7593aef8a66d4b7f8088d9f09b.txt) — [versions/epsilon/art/previews/round-32-head-locked-bandana/engine-checks/test_snake_motion_path.txt](../../versions/epsilon/art/previews/round-32-head-locked-bandana/engine-checks/test_snake_motion_path.txt)
- [test_snake_rig.txt](../assets/11/11fa7d2ea9b99a03caca26ae9599d780a15f3bd324b8294a73aad41fa2c6f4d2.txt) — [versions/epsilon/art/previews/round-32-head-locked-bandana/engine-checks/test_snake_rig.txt](../../versions/epsilon/art/previews/round-32-head-locked-bandana/engine-checks/test_snake_rig.txt)
- [test_snake_skin_cloth.txt](../assets/00/0066c085c3450b9b663c332794c3b55b056300cc41c4becb91cf36708494c185.txt) — [versions/epsilon/art/previews/round-32-head-locked-bandana/engine-checks/test_snake_skin_cloth.txt](../../versions/epsilon/art/previews/round-32-head-locked-bandana/engine-checks/test_snake_skin_cloth.txt)
- [test_sprite_lab.txt](../assets/4a/4a697cc4db7972b91ad2dd0c53a51d46e4fc9fdf70027cb4d9ea2769b5a6a26a.txt) — [versions/epsilon/art/previews/round-32-head-locked-bandana/engine-checks/test_sprite_lab.txt](../../versions/epsilon/art/previews/round-32-head-locked-bandana/engine-checks/test_sprite_lab.txt)
- [test_web_review.txt](../assets/3c/3c1df2288586a0446a3bf023969f2f8a72ffb301faca87234ac7106b710eacf5.txt) — [versions/epsilon/art/previews/round-32-head-locked-bandana/engine-checks/test_web_review.txt](../../versions/epsilon/art/previews/round-32-head-locked-bandana/engine-checks/test_web_review.txt)
- [factory-tool-tests.txt](../assets/2f/2f38512aed1bd0c0dc477fddc24c88f71b115c99b587686b42dde74fb2dee2ef.txt) — [versions/epsilon/art/previews/round-32-head-locked-bandana/factory-tool-tests.txt](../../versions/epsilon/art/previews/round-32-head-locked-bandana/factory-tool-tests.txt)
- [history-tool-tests.txt](../assets/b9/b9ea8ff74292d1d33c821a5718b20032d76288143a9af19c326b96e9a8b87d17.txt) — [versions/epsilon/art/previews/round-32-head-locked-bandana/history-tool-tests.txt](../../versions/epsilon/art/previews/round-32-head-locked-bandana/history-tool-tests.txt)
- [native-checks-before-v13.json](../assets/2b/2b06be5dad2c9984d5ebfe09ad6822e3cf5225e80f0e00a7306f2bd9489e5b6b.json) — [versions/epsilon/art/previews/round-32-head-locked-bandana/native-checks-before-v13.json](../../versions/epsilon/art/previews/round-32-head-locked-bandana/native-checks-before-v13.json)
- [native-checks-v13.json](../assets/fd/fd04ae710ab463239fe84609c0fca04d39206bc3675aa10cace1483045df3546.json) — [versions/epsilon/art/previews/round-32-head-locked-bandana/native-checks-v13.json](../../versions/epsilon/art/previews/round-32-head-locked-bandana/native-checks-v13.json)
- [trial-a-native-checks-v13.json](../assets/35/35964542eac8aff59eae6bfd026f6b4484512a4537ddc9584951f80e4c7a1217.json) — [versions/epsilon/art/previews/round-32-head-locked-bandana/trial-a-native-checks-v13.json](../../versions/epsilon/art/previews/round-32-head-locked-bandana/trial-a-native-checks-v13.json)
- [snake_rig.gd](../assets/60/603b706149474278e5b62fef1a8290bb94769005b20b5530ce640fb9b554a381.gd) — [versions/epsilon/presentation/snake_rig.gd](../../versions/epsilon/presentation/snake_rig.gd)
- [capture_snake_bandana_lock.gd](../assets/38/387f295e819a7cc2a13fdc08dbd1322f2668b5088c530aa75bab23ed13ef89ca.gd) — [versions/epsilon/tests/capture_snake_bandana_lock.gd](../../versions/epsilon/tests/capture_snake_bandana_lock.gd)
- [test_snake_skin_cloth.gd](../assets/cd/cde555f3d02c596d8a0eb6598a0c0153c5d582ae67b1dfdde2b65ae8c4a1ebac.gd) — [versions/epsilon/tests/test_snake_skin_cloth.gd](../../versions/epsilon/tests/test_snake_skin_cloth.gd)

## Archive record

41 source files, 41 distinct file contents. [Entry metadata](../entries/r21-14-snake-bandana-head-lock-v13.json) · [Snapshot hashes and provenance](../index.json)
