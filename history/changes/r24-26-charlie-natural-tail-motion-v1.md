# Charlie tail sways more freely with smooth irregular timing

[Main changelog](../../CHANGELOG.md) · [History guide](../README.md) · [Previous change](r24-25-whole-snake-outline-v2.md) · [Next change](r24-26-food-style-snake-outline-v3.md)

Give the rounded tail a stronger sideways swish than the body, release the pinned endpoint and vary the rhythm without jitter.

Status: review pending. Change date: 2026-11-29.

Files first archived on 2026-11-29. This page displays immutable snapshots; source links open working files.

## What changed

Alexandre asked for more tail wobble and a less repetitive natural motion because Charlie still looked like a rigid snake sliding across the floor. The previous cap clamp pinned the tip, and the restrained body wave remained mostly subpixel. The revision releases the terminal point for a visibly stronger lateral floor sway, retaining the quiet middle-body wave, rounded cap and original artwork. No new bitmap painting or prompts were used.

The extra tail-only field uses a 5 px gain, smooth length gain, adaptive taper fade and existing curvature attenuation, with zero movement throughout the final 24 px under the skull. A travelling sinusoid has a smoothly varying phase and a second seeded noise signal; quintic interpolation keeps noise value, speed and acceleration continuous at knots. The analytic spatial derivative includes envelope and noise terms with supplied curvature held fixed. All phase uses travelled distance, so pause, seek, restart and speed changes reproduce the same pose in this runtime. No wall-clock clock or per-frame random calls are added. Cross-platform bitwise noise identity is not claimed.

The former cap-only pin is removed. The rounded tip moves sideways in the floor plane rather than acquiring elevation; height_px remains zero and the unchanged shadow consumes the same organic_offset_px. Logical ground samples, occupied length, head motion and source paint remain unchanged. A scripted growth test retains logical tail distance while lateral presentation continues as the head travels. The existing motion toggle disables all sway, and pause freezes geometry and UV phase. Expanded drawn clearance still needs production gameplay/collision acceptance.

Final actual-mesh verification passes 12,091,441 assertions across 7,566 poses and 3,062,874 triangles, with zero reversed/degenerate triangles, exact ground head samples and exact projected head attachment. Coverage includes 12 routes, five lengths, all eight ordered cardinal turns, 0/6/12 px lift, organic-on/off tight bends, pause and seek. Integrated-map regression passes 226,887 checks / 495 poses / 204,435 triangles, and all 18 required Godot suites pass.

The corrected motion-math report records 18,537 assertions before its final write guard (18,538 in the console). Across 2,400 travelled-distance samples, normal-length tip RMS is 2.464 px versus 0.408 px at the middle-body probe, a 6.041× ratio. Successive nominal swings differ in 2,308 samples, maximum change per 0.5 px travel is 0.130422 px, and constant-curvature derivative error stays below 0.000081. Growth/toggle checks pass and all 72 protected original-art/head/path/profile/shader states match the starting baseline. Independent read-only source/native review found no blocker; its separate length-continuity reproduction is recorded with its mathematical scope.

Native before/after replay on macOS Godot 4.6.3 Compatibility / Apple M1 Pro shows two matched three-second segments at the actual simulation speed and approved 48 px grid: straight/start motion and an opposite-direction bend. The six-second 768×384/24 fps movie places previous motion left and revised motion right, with native map crops above and fixed-ground-reference nearest-2× tail details below. The old endpoint offset is 0 px; the new capture ranges from −3.215 to +4.094 px with zero height. Native pause/seek are pixel-exact. All 432 before/after/comparison source PNG frames are SHA256/CRC archived. The H264 encoding passes duration, dimensions and decoded-proof verification.

The first math helper had GDScript type-inference parse errors; its exact source and log remain separate from the corrected passing report. Sandboxed H264 encoding could not access the macOS encoder; the outside-sandbox retry passes, with both attempt logs retained. No runtime geometry trial failed. Guides and the plan now describe the stronger tail field and supersede older fixed-tip assumptions. Source art, earlier renderers, independent shadow/outline changes and immutable history are preserved.

Artistic naturalness should be judged in motion. Exact original likeness, production collision/steering/feeding and Web/phone acceptance remain open. This does not add an independent idle-animation clock. No commit, push, deployment or external message was performed.

## Verification

PASS runtime: all 18 required Godot suites; full matrix 12,091,441 checks / 7,566 poses / 3,062,874 triangles, no reversed/degenerate faces and exact ground/head attachment; map regression 226,887 checks / 495 poses / 204,435 triangles; corrected motion-math, held-growth/toggle and 72 protected-source checks; native before/after exact pause/seek and zero tail elevation; all 432 PNG frames CRC/SHA256 archived; six-second H264 dimensions/duration/decoded proof verified; independent review. Failed math-helper and restricted encoder attempts retained. Native macOS only; art approval and gameplay/Web/phone remain open. Final delivery is checked with the history build and scoped factory gate.

```sh
python3 tools/factory.py start charlie-natural-tail-motion-v1 --scope 'epsilon/presentation/charlie2d/head_led_organic_motion.gd' --scope 'epsilon/presentation/charlie2d/head_led_rig.gd' --scope 'epsilon/tests/*tail_wobble*' --scope 'epsilon/tools/*tail_wobble*' --scope 'epsilon/art/previews/round-56-charlie-tail-motion/**' --scope 'epsilon/README.md' --scope 'epsilon/PLAN.md' --scope 'epsilon/ART-DIRECTION.md' --scope 'epsilon/COORDINATION.md' --scope 'history/entries/r24-26-charlie-natural-tail-motion-v1.json'
epsilon/tools/godot.sh --path epsilon --script res://tests/capture_tail_wobble.gd -- --revision=before-v1 (also after-v1)
epsilon/tools/godot.sh --headless --path epsilon --script res://tests/test_tail_wobble.gd -- --revision=v1
epsilon/tools/godot.sh --headless --path epsilon --script res://art/previews/round-56-charlie-tail-motion/check-motion.gd (failed v1 helper source/log retained; corrected v2 report passes)
epsilon/tools/godot.sh --headless --path epsilon --script res://art/previews/round-56-charlie-tail-motion/check-growth.gd
epsilon/tools/godot.sh --headless --path epsilon --script res://art/previews/round-56-charlie-tail-motion/map-integration-check.gd -- --revision=map-v1
SINAPS_CHECK_REPORT_DIR=epsilon/art/previews/round-56-charlie-tail-motion/engine-checks-v1 epsilon/tools/check_godot.sh
epsilon/tools/godot.sh --headless --path epsilon --script res://art/previews/round-56-charlie-tail-motion/assemble-motion.gd
python3 epsilon/tools/tail_wobble_archive.py
swift -module-cache-path /tmp/sinaps-tail-wobble-swift-cache epsilon/tools/encode_coordination_video.swift /tmp/sinaps-tail-wobble-comparison-v1 epsilon/art/previews/round-56-charlie-tail-motion/tail-wobble-before-after-v1.mp4 24 (sandboxed encoder unavailable; failed attempt log retained)
swift -module-cache-path /tmp/sinaps-tail-wobble-swift-cache epsilon/tools/encode_coordination_video.swift /tmp/sinaps-tail-wobble-comparison-v1 epsilon/art/previews/round-56-charlie-tail-motion/tail-wobble-before-after-v2.mp4 24 (outside-sandbox retry passes)
Python SHA256 comparison of 72 protected art/head/path/profile/shader states against original task baseline
python3 history/tools/history.py build
python3 tools/factory.py verify --session charlie-natural-tail-motion-v1
```

## Videos

### tail-wobble-before-after-v2.mp4

<video controls preload="metadata" src="../assets/a0/a0b0fb831afd18ab9926e8bfff1b9b9a675cf8aff1e0fc633c378e241169c750.mp4" poster="../assets/87/87bcdadb4a8496d31b17ec7893aa1744ce61af4ef9f95984c4ddff1160f98a6e.png"></video>

[Open video](../assets/a0/a0b0fb831afd18ab9926e8bfff1b9b9a675cf8aff1e0fc633c378e241169c750.mp4)

Live source: [versions/epsilon/art/previews/round-56-charlie-tail-motion/tail-wobble-before-after-v2.mp4](../../versions/epsilon/art/previews/round-56-charlie-tail-motion/tail-wobble-before-after-v2.mp4)

## Images and artwork

### comparison-frame-048-v1.png

![comparison-frame-048-v1.png](../assets/e6/e6b270e32488dae20d74b1cb9732b217f220ec5ea9446bc8a5d23796bded4715.png)

Live source: [versions/epsilon/art/previews/round-56-charlie-tail-motion/comparison-frame-048-v1.png](../../versions/epsilon/art/previews/round-56-charlie-tail-motion/comparison-frame-048-v1.png)

### comparison-motion-strip-v1.png

![comparison-motion-strip-v1.png](../assets/06/06b19d600464de8bab8749b3dc9be9253b4872b09af6b707a8cc657d6f594e47.png)

Live source: [versions/epsilon/art/previews/round-56-charlie-tail-motion/comparison-motion-strip-v1.png](../../versions/epsilon/art/previews/round-56-charlie-tail-motion/comparison-motion-strip-v1.png)

### map-clean-after-v1.png

![map-clean-after-v1.png](../assets/32/32de291803dade5bc10db02b70215e77a94e53bb8fee3724d5416da85fe3806b.png)

Live source: [versions/epsilon/art/previews/round-56-charlie-tail-motion/map-clean-after-v1.png](../../versions/epsilon/art/previews/round-56-charlie-tail-motion/map-clean-after-v1.png)

### map-clean-before-v1.png

![map-clean-before-v1.png](../assets/cb/cbbadb7bb52b172e1f1f80e82d36e985014379669c7e5421dd14a7dc3837faf8.png)

Live source: [versions/epsilon/art/previews/round-56-charlie-tail-motion/map-clean-before-v1.png](../../versions/epsilon/art/previews/round-56-charlie-tail-motion/map-clean-before-v1.png)

### map-guides-after-v1.png

![map-guides-after-v1.png](../assets/da/dabc4e349d914b2204b2c6987cd7072c706403a9c48eae016207e0be71765f07.png)

Live source: [versions/epsilon/art/previews/round-56-charlie-tail-motion/map-guides-after-v1.png](../../versions/epsilon/art/previews/round-56-charlie-tail-motion/map-guides-after-v1.png)

### map-guides-before-v1.png

![map-guides-before-v1.png](../assets/fa/fab461cf62c272b737cfbe7267b178ba93ca88728842e9e3a1e9afeb79795d1c.png)

Live source: [versions/epsilon/art/previews/round-56-charlie-tail-motion/map-guides-before-v1.png](../../versions/epsilon/art/previews/round-56-charlie-tail-motion/map-guides-before-v1.png)

### native-detail-after-v1.png

![native-detail-after-v1.png](../assets/3c/3cd3afa8f4708875e4d21f3ea396117192be218aad11497bdcd63dc06814f339.png)

Live source: [versions/epsilon/art/previews/round-56-charlie-tail-motion/native-detail-after-v1.png](../../versions/epsilon/art/previews/round-56-charlie-tail-motion/native-detail-after-v1.png)

### native-detail-before-v1.png

![native-detail-before-v1.png](../assets/cc/ccea2b6df43df4875f10307c5c4e7b911a65fb114246889287ebb8f5c07ff7a3.png)

Live source: [versions/epsilon/art/previews/round-56-charlie-tail-motion/native-detail-before-v1.png](../../versions/epsilon/art/previews/round-56-charlie-tail-motion/native-detail-before-v1.png)

### tail-motion-strip-after-v1.png

![tail-motion-strip-after-v1.png](../assets/bb/bbeadedfa1988cbabccebff08bb5b54bcb883d45a3a21b95abc279947b82f5ef.png)

Live source: [versions/epsilon/art/previews/round-56-charlie-tail-motion/tail-motion-strip-after-v1.png](../../versions/epsilon/art/previews/round-56-charlie-tail-motion/tail-motion-strip-after-v1.png)

### tail-motion-strip-before-v1.png

![tail-motion-strip-before-v1.png](../assets/b6/b6a2022fda9af68087ba56e3fcdb71de1665157546e9382932b5673154fd1a9c.png)

Live source: [versions/epsilon/art/previews/round-56-charlie-tail-motion/tail-motion-strip-before-v1.png](../../versions/epsilon/art/previews/round-56-charlie-tail-motion/tail-motion-strip-before-v1.png)

### tail-wobble-before-after-v2.proof.png

![tail-wobble-before-after-v2.proof.png](../assets/87/87bcdadb4a8496d31b17ec7893aa1744ce61af4ef9f95984c4ddff1160f98a6e.png)

Live source: [versions/epsilon/art/previews/round-56-charlie-tail-motion/tail-wobble-before-after-v2.proof.png](../../versions/epsilon/art/previews/round-56-charlie-tail-motion/tail-wobble-before-after-v2.proof.png)

## Sources, prompts and reports

- [ART-DIRECTION.md](../assets/83/830b9c91191109b8de95e2fd804ebd25a871e4061db5d952ceddfa9bda33badb.md.txt) — [versions/epsilon/ART-DIRECTION.md](../../versions/epsilon/ART-DIRECTION.md)
- [COORDINATION.md](../assets/62/6266b26914f857dd94f5617f9eaef8f82676bedbd9c72370e8f10c6fa805798f.md.txt) — [versions/epsilon/COORDINATION.md](../../versions/epsilon/COORDINATION.md)
- [PLAN.md](../assets/ba/ba609191112762ab1ed888306bc3aa2fa7dec8e497d0bd4b3664226f3adf084c.md.txt) — [versions/epsilon/PLAN.md](../../versions/epsilon/PLAN.md)
- [README.md](../assets/e3/e3febdc132bff44644dfb5e54f35419fc511e50be455250f44ebff1a33c85256.md.txt) — [versions/epsilon/README.md](../../versions/epsilon/README.md)
- [README.md](../assets/6b/6b2f3bae0d6ea2f9bccfd699a07368f8938e28e023233c697028bc0f67d607f3.md.txt) — [versions/epsilon/art/previews/round-56-charlie-tail-motion/README.md](../../versions/epsilon/art/previews/round-56-charlie-tail-motion/README.md)
- [assemble-motion.gd](../assets/53/53418440420fc33af3342d061078ff6ed8e9735c62ebf10f7eed46bea5e31544.gd) — [versions/epsilon/art/previews/round-56-charlie-tail-motion/assemble-motion.gd](../../versions/epsilon/art/previews/round-56-charlie-tail-motion/assemble-motion.gd)
- [assembly-v1.txt](../assets/0b/0bd56a445f8a945427dad782c2981f58c52deacb3178eae76cc7cd9160c7eaba.txt) — [versions/epsilon/art/previews/round-56-charlie-tail-motion/assembly-v1.txt](../../versions/epsilon/art/previews/round-56-charlie-tail-motion/assembly-v1.txt)
- [check-growth.gd](../assets/7e/7e4c7b3d0cf09a53ffb2a02fb00befcb62ab38868ccfb105affa367b9dfd2e0f.gd) — [versions/epsilon/art/previews/round-56-charlie-tail-motion/check-growth.gd](../../versions/epsilon/art/previews/round-56-charlie-tail-motion/check-growth.gd)
- [check-motion-failed-v1.gd.txt](../assets/f0/f05af7ae35ad3bf20c72783c437995889a09dc360a80eeafdcfc2d7c0e5c06a2.txt) — [versions/epsilon/art/previews/round-56-charlie-tail-motion/check-motion-failed-v1.gd.txt](../../versions/epsilon/art/previews/round-56-charlie-tail-motion/check-motion-failed-v1.gd.txt)
- [check-motion.gd](../assets/d2/d29f8670a2e0c8e6abe7a6594a1598bf94f9036107c66be2df600f7f76d310f9.gd) — [versions/epsilon/art/previews/round-56-charlie-tail-motion/check-motion.gd](../../versions/epsilon/art/previews/round-56-charlie-tail-motion/check-motion.gd)
- [checks-v1.txt](../assets/fd/fd4dd57a97a63c4051b240e3e6ba99cd096c7f07d05ab64d392138fa24c47a56.txt) — [versions/epsilon/art/previews/round-56-charlie-tail-motion/checks-v1.txt](../../versions/epsilon/art/previews/round-56-charlie-tail-motion/checks-v1.txt)
- [encode-v1.txt](../assets/dd/ddaaeca352fa1e0beb3c36f61b61a1ad16c41ed68e318860db5e28b79c1bf741.txt) — [versions/epsilon/art/previews/round-56-charlie-tail-motion/encode-v1.txt](../../versions/epsilon/art/previews/round-56-charlie-tail-motion/encode-v1.txt)
- [encode-v2.txt](../assets/16/16bcd3ff0484bb4dfb4cc56dd4a3c2dc25934d34c45ce374ec5007ec7df5e392.txt) — [versions/epsilon/art/previews/round-56-charlie-tail-motion/encode-v2.txt](../../versions/epsilon/art/previews/round-56-charlie-tail-motion/encode-v2.txt)
- [test_arena_motion_path.txt](../assets/a4/a461545bd0e10e84a682a696ac5281edcca22c30117ee86f9c2abd7cbf45b6b7.txt) — [versions/epsilon/art/previews/round-56-charlie-tail-motion/engine-checks-v1/test_arena_motion_path.txt](../../versions/epsilon/art/previews/round-56-charlie-tail-motion/engine-checks-v1/test_arena_motion_path.txt)
- [test_arena_motion_review.txt](../assets/11/11e5d0090562e32874f80682c1cc884329cbc95ed1aa735624efd0d50c57591a.txt) — [versions/epsilon/art/previews/round-56-charlie-tail-motion/engine-checks-v1/test_arena_motion_review.txt](../../versions/epsilon/art/previews/round-56-charlie-tail-motion/engine-checks-v1/test_arena_motion_review.txt)
- [test_arena_review.txt](../assets/11/118b673bce3346649d1a49b018989760cbe2a89de6bedc1b55dcf3c20865645f.txt) — [versions/epsilon/art/previews/round-56-charlie-tail-motion/engine-checks-v1/test_arena_review.txt](../../versions/epsilon/art/previews/round-56-charlie-tail-motion/engine-checks-v1/test_arena_review.txt)
- [test_arena_review_v2.txt](../assets/ad/ad5d6fd6dc28c1818d6ce423c210f2319ec3ef4b1420e9128af0062107e3e5d9.txt) — [versions/epsilon/art/previews/round-56-charlie-tail-motion/engine-checks-v1/test_arena_review_v2.txt](../../versions/epsilon/art/previews/round-56-charlie-tail-motion/engine-checks-v1/test_arena_review_v2.txt)
- [test_arena_review_v3.txt](../assets/91/911bf0136ffc6985e71be9d10ee86c8d093bb83b1231bad5f78f94ae20d9d441.txt) — [versions/epsilon/art/previews/round-56-charlie-tail-motion/engine-checks-v1/test_arena_review_v3.txt](../../versions/epsilon/art/previews/round-56-charlie-tail-motion/engine-checks-v1/test_arena_review_v3.txt)
- [test_arena_review_v4.txt](../assets/59/59753ce101e9ec649842324e3833fadf3bc500ddaa0b50276da54fbca76617e8.txt) — [versions/epsilon/art/previews/round-56-charlie-tail-motion/engine-checks-v1/test_arena_review_v4.txt](../../versions/epsilon/art/previews/round-56-charlie-tail-motion/engine-checks-v1/test_arena_review_v4.txt)
- [test_coordinated_head.txt](../assets/c0/c0217db30d9f71c5a68d09c816c43441c8df7a090fbf0e49579ec21f7202392a.txt) — [versions/epsilon/art/previews/round-56-charlie-tail-motion/engine-checks-v1/test_coordinated_head.txt](../../versions/epsilon/art/previews/round-56-charlie-tail-motion/engine-checks-v1/test_coordinated_head.txt)
- [test_coordination.txt](../assets/21/21fb5d59c8172201b6636c1c8e81b3541846f45a5c4887ef6e262b7bef952f63.txt) — [versions/epsilon/art/previews/round-56-charlie-tail-motion/engine-checks-v1/test_coordination.txt](../../versions/epsilon/art/previews/round-56-charlie-tail-motion/engine-checks-v1/test_coordination.txt)
- [test_directional_review.txt](../assets/72/72e1010093c7b042d1c4c35f68ccd7eae1d1bdd7fb12678d89ff191136dee8ad.txt) — [versions/epsilon/art/previews/round-56-charlie-tail-motion/engine-checks-v1/test_directional_review.txt](../../versions/epsilon/art/previews/round-56-charlie-tail-motion/engine-checks-v1/test_directional_review.txt)
- [test_food_library.txt](../assets/60/6090c9f46d8e53cb178ea37491091c8cd2d816322bbd5131edcb9eaa4aec1f9f.txt) — [versions/epsilon/art/previews/round-56-charlie-tail-motion/engine-checks-v1/test_food_library.txt](../../versions/epsilon/art/previews/round-56-charlie-tail-motion/engine-checks-v1/test_food_library.txt)
- [test_neck_shoulder.txt](../assets/0b/0b7cd4e58808a266bfd74a709d10313920ff24725b65080c23ba04a6a29e34e1.txt) — [versions/epsilon/art/previews/round-56-charlie-tail-motion/engine-checks-v1/test_neck_shoulder.txt](../../versions/epsilon/art/previews/round-56-charlie-tail-motion/engine-checks-v1/test_neck_shoulder.txt)
- [test_reference_scene.txt](../assets/4f/4fc41a381c4da639beee1febc92d275bd981c3eabf3d1906d0977e28e5e17fb8.txt) — [versions/epsilon/art/previews/round-56-charlie-tail-motion/engine-checks-v1/test_reference_scene.txt](../../versions/epsilon/art/previews/round-56-charlie-tail-motion/engine-checks-v1/test_reference_scene.txt)
- [test_snake_approved_head.txt](../assets/71/711350fd4d6f45e3701ba36aec04393d67a75557f4f8b1cde878f55d98521b6c.txt) — [versions/epsilon/art/previews/round-56-charlie-tail-motion/engine-checks-v1/test_snake_approved_head.txt](../../versions/epsilon/art/previews/round-56-charlie-tail-motion/engine-checks-v1/test_snake_approved_head.txt)
- [test_snake_motion_path.txt](../assets/79/797706e2d71224458b0e3833ff1ae6feda541933430fa169c2c30c76fbf9d46a.txt) — [versions/epsilon/art/previews/round-56-charlie-tail-motion/engine-checks-v1/test_snake_motion_path.txt](../../versions/epsilon/art/previews/round-56-charlie-tail-motion/engine-checks-v1/test_snake_motion_path.txt)
- [test_snake_rig.txt](../assets/cf/cffad0bbac3fe886df219921f057595cbbaa72fb4213c53a34548a8c3421c44e.txt) — [versions/epsilon/art/previews/round-56-charlie-tail-motion/engine-checks-v1/test_snake_rig.txt](../../versions/epsilon/art/previews/round-56-charlie-tail-motion/engine-checks-v1/test_snake_rig.txt)
- [test_snake_skin_cloth.txt](../assets/23/23bb0040f1990db8593d71cf83cd0fb0db463cdd9a3aea0c268aeba8576b7550.txt) — [versions/epsilon/art/previews/round-56-charlie-tail-motion/engine-checks-v1/test_snake_skin_cloth.txt](../../versions/epsilon/art/previews/round-56-charlie-tail-motion/engine-checks-v1/test_snake_skin_cloth.txt)
- [test_sprite_lab.txt](../assets/b6/b699588c12c8f260828f1e6f946f6226e42b2374504bb2e34a1c221dee53a093.txt) — [versions/epsilon/art/previews/round-56-charlie-tail-motion/engine-checks-v1/test_sprite_lab.txt](../../versions/epsilon/art/previews/round-56-charlie-tail-motion/engine-checks-v1/test_sprite_lab.txt)
- [test_web_review.txt](../assets/31/31f8276aa2960d83c5d848e8668fb8bc55558e8932e45f141a72694351435406.txt) — [versions/epsilon/art/previews/round-56-charlie-tail-motion/engine-checks-v1/test_web_review.txt](../../versions/epsilon/art/previews/round-56-charlie-tail-motion/engine-checks-v1/test_web_review.txt)
- [frame-archives-v1.json](../assets/60/60f12917c5df58b0f731410b9723082e901b60168b5bc3e974ac3f2e6dd899f5.json) — [versions/epsilon/art/previews/round-56-charlie-tail-motion/frame-archives-v1.json](../../versions/epsilon/art/previews/round-56-charlie-tail-motion/frame-archives-v1.json)
- [growth-and-toggle-v1.json](../assets/fd/fd6875c57c7af23aca75c8e12552dc11c0b277eea8dbe02468142e9821d39df6.json) — [versions/epsilon/art/previews/round-56-charlie-tail-motion/growth-and-toggle-v1.json](../../versions/epsilon/art/previews/round-56-charlie-tail-motion/growth-and-toggle-v1.json)
- [growth-and-toggle-v1.txt](../assets/3e/3e07535cdc422a76624052dfb2fd99bbdfa595c7c4d21d93528f8e04e35edab1.txt) — [versions/epsilon/art/previews/round-56-charlie-tail-motion/growth-and-toggle-v1.txt](../../versions/epsilon/art/previews/round-56-charlie-tail-motion/growth-and-toggle-v1.txt)
- [independent-review-v1.txt](../assets/ab/ab465ff65106ed8447bebc99f4c071dc94de8920500d11ad3015adebcec96bd3.txt) — [versions/epsilon/art/previews/round-56-charlie-tail-motion/independent-review-v1.txt](../../versions/epsilon/art/previews/round-56-charlie-tail-motion/independent-review-v1.txt)
- [map-checks-v1.txt](../assets/05/05a39cdee51e1ef4cb4f811667fd9225240ef822d8b362a3bdecce1dcee6d69d.txt) — [versions/epsilon/art/previews/round-56-charlie-tail-motion/map-checks-v1.txt](../../versions/epsilon/art/previews/round-56-charlie-tail-motion/map-checks-v1.txt)
- [map-integration-check.gd](../assets/30/30ef24e3f8eed5e40713f25cb026c6c1f8ccc945f266591986963a0e83987f2d.gd) — [versions/epsilon/art/previews/round-56-charlie-tail-motion/map-integration-check.gd](../../versions/epsilon/art/previews/round-56-charlie-tail-motion/map-integration-check.gd)
- [motion-math-v1.txt](../assets/cb/cbe3bee052e8940ef805162c9f4bc29944339045c123c5a565867d1d19f3dd73.txt) — [versions/epsilon/art/previews/round-56-charlie-tail-motion/motion-math-v1.txt](../../versions/epsilon/art/previews/round-56-charlie-tail-motion/motion-math-v1.txt)
- [motion-math-v2.json](../assets/b7/b77f0180fbacc003ad8c7b0ac6eccc7e30327643b802bd558527388e76729f9b.json) — [versions/epsilon/art/previews/round-56-charlie-tail-motion/motion-math-v2.json](../../versions/epsilon/art/previews/round-56-charlie-tail-motion/motion-math-v2.json)
- [motion-math-v2.txt](../assets/74/74fee89e4452eb888023e157e5c9e88da4d86e189b0b9f3b8ec7b16b4cf51cc0.txt) — [versions/epsilon/art/previews/round-56-charlie-tail-motion/motion-math-v2.txt](../../versions/epsilon/art/previews/round-56-charlie-tail-motion/motion-math-v2.txt)
- [native-after-v1.json](../assets/0a/0a047fa8d79ae3e02329e90802b588dc417f8b02deeb47dccec0754c570cf56a.json) — [versions/epsilon/art/previews/round-56-charlie-tail-motion/native-after-v1.json](../../versions/epsilon/art/previews/round-56-charlie-tail-motion/native-after-v1.json)
- [native-after-v1.txt](../assets/6c/6cf14f6a0fa7fe1eb8caa2bcf63630d2c13c08f3946ccfbf4c28cdc433da3bb1.txt) — [versions/epsilon/art/previews/round-56-charlie-tail-motion/native-after-v1.txt](../../versions/epsilon/art/previews/round-56-charlie-tail-motion/native-after-v1.txt)
- [native-before-v1.json](../assets/7d/7da08ec3a66eb4f258c5f7c30ff3ab1891713c4730bd5c9fe2a6a63a41c99e98.json) — [versions/epsilon/art/previews/round-56-charlie-tail-motion/native-before-v1.json](../../versions/epsilon/art/previews/round-56-charlie-tail-motion/native-before-v1.json)
- [native-before-v1.txt](../assets/1d/1d3583cc9af47c24b0fdc34584b0dad5eb813a717a36eaf7d102ce6362791eda.txt) — [versions/epsilon/art/previews/round-56-charlie-tail-motion/native-before-v1.txt](../../versions/epsilon/art/previews/round-56-charlie-tail-motion/native-before-v1.txt)
- [native-frames-after-v1.zip](../assets/a6/a66cdf0bf0136fa545eb3b7a7f367f0c38263c610761dadd955655cc5b99550c.zip) — [versions/epsilon/art/previews/round-56-charlie-tail-motion/native-frames-after-v1.zip](../../versions/epsilon/art/previews/round-56-charlie-tail-motion/native-frames-after-v1.zip)
- [native-frames-before-v1.zip](../assets/a2/a2c7237ddcc3ae494265187fc3f8991582baea14343ed663d371be47358ed2eb.zip) — [versions/epsilon/art/previews/round-56-charlie-tail-motion/native-frames-before-v1.zip](../../versions/epsilon/art/previews/round-56-charlie-tail-motion/native-frames-before-v1.zip)
- [native-frames-comparison-v1.zip](../assets/bf/bf6c55481139f48826d1e8889ca7e6d4d9e766984d5e4be18c50f5919ae71f56.zip) — [versions/epsilon/art/previews/round-56-charlie-tail-motion/native-frames-comparison-v1.zip](../../versions/epsilon/art/previews/round-56-charlie-tail-motion/native-frames-comparison-v1.zip)
- [protected-source-v1.json](../assets/cb/cb1e6be64e8e931e5ea0882972617857128b6efc0dbe0d8eba028d35b8700638.json) — [versions/epsilon/art/previews/round-56-charlie-tail-motion/protected-source-v1.json](../../versions/epsilon/art/previews/round-56-charlie-tail-motion/protected-source-v1.json)
- [review-checks-map-v1.json](../assets/6b/6b7f518e0f58b282189cf0f4b30fa6972d45cec29e66e786939836525964c41f.json) — [versions/epsilon/art/previews/round-56-charlie-tail-motion/review-checks-map-v1.json](../../versions/epsilon/art/previews/round-56-charlie-tail-motion/review-checks-map-v1.json)
- [review-checks-v1.json](../assets/f9/f9890f8d7778df3b8a6f430bb1d01208a6f3d856a721a782712a86864faf409e.json) — [versions/epsilon/art/previews/round-56-charlie-tail-motion/review-checks-v1.json](../../versions/epsilon/art/previews/round-56-charlie-tail-motion/review-checks-v1.json)
- [suites-v1.txt](../assets/82/8247d8dda08dfdce03a61f731ab2cd58f9586ec5373f82e9fa72942138d7cc3c.txt) — [versions/epsilon/art/previews/round-56-charlie-tail-motion/suites-v1.txt](../../versions/epsilon/art/previews/round-56-charlie-tail-motion/suites-v1.txt)
- [tail-wobble-before-after-v2.json](../assets/00/005e330e336ca54e2525602dc80935c980e739fc68e3756cf1540e535731db97.json) — [versions/epsilon/art/previews/round-56-charlie-tail-motion/tail-wobble-before-after-v2.json](../../versions/epsilon/art/previews/round-56-charlie-tail-motion/tail-wobble-before-after-v2.json)
- [head_led_organic_motion.gd](../assets/4b/4b4b62e6921347f44b54dead6c048947a21ee5ad576da7983080ab1c00738c31.gd) — [versions/epsilon/presentation/charlie2d/head_led_organic_motion.gd](../../versions/epsilon/presentation/charlie2d/head_led_organic_motion.gd)
- [head_led_rig.gd](../assets/ac/ac3980994625ca3835a2a37db81ed0c7f51d6b3f146075dec5abd4be5d1646e0.gd) — [versions/epsilon/presentation/charlie2d/head_led_rig.gd](../../versions/epsilon/presentation/charlie2d/head_led_rig.gd)
- [capture_tail_wobble.gd](../assets/2e/2ee18a93853ef0d7a3d84445f40acedfdbe6de54583980d0dd0b83287717413e.gd) — [versions/epsilon/tests/capture_tail_wobble.gd](../../versions/epsilon/tests/capture_tail_wobble.gd)
- [test_tail_wobble.gd](../assets/5a/5a9d26a47ec74ad53f02cfeeeef28ede2da5f897e9c9e86bf44e08d91095d372.gd) — [versions/epsilon/tests/test_tail_wobble.gd](../../versions/epsilon/tests/test_tail_wobble.gd)
- [tail_wobble_archive.py](../assets/fa/fa37a2cc326559f45f950512a86f2c7bd12b19448861ea076c9458b6f27d9418.py) — [versions/epsilon/tools/tail_wobble_archive.py](../../versions/epsilon/tools/tail_wobble_archive.py)

## Related documentation

- [Previous left / stronger tail right: native movie](../../versions/epsilon/art/previews/round-56-charlie-tail-motion/tail-wobble-before-after-v2.mp4)
- [Representative native comparison](../../versions/epsilon/art/previews/round-56-charlie-tail-motion/comparison-frame-048-v1.png)
- [Review and verification](../../versions/epsilon/art/previews/round-56-charlie-tail-motion/README.md)

## Archive record

69 source files, 69 distinct file contents. [Entry metadata](../entries/r24-26-charlie-natural-tail-motion-v1.json) · [Snapshot hashes and provenance](../index.json)
