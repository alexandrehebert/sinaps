# Integrate head-led 2D Charlie into the Epsilon forest map

[Main changelog](../../CHANGELOG.md) · [History guide](../README.md) · [Previous change](r24-18-charlie-neck-seam-v1.md) · [Next change](r24-21-charlie-grounded-tail-v1.md)

Make the current2D Charlie the default forest review with existing food and canopy, ground-aware shadows and reusable on-map debugging.

Status: review pending. Change date: 2026-11-29.

Files first archived on 2026-11-29. This page displays immutable snapshots; source links open working files.

## What changed

Alexandre selected the current head-led2D prototype for map integration and explicitly deferred the cream join. Persist the true art contract: jaw white and belly cream form one continuous anatomical surface; the current fade onto green and independently starting belly remain a defect. Future local mesh/surface stretch or compression must align their boundary through turns, without restoring a rigid neck. This integration does not claim that correction.

New arena-v4 subclass retains the approved Twilight Forest floor, walls, food and canopy. The unchanged48px-grid head-led rig renders into a672×576 native board viewport at the existing origin. Three deterministic replay routes, both turn senses and lengths1/2/3/6/10 provide context while avoiding configured wall/food centers. Food remains visible and centered; this is a moving review, not playable steering, ingestion or full collision envelopes. No bandana.

Ground-aware shadow node follows actual ground body sections and selected-head footprint with fixed southward3/13px casts, plum tint and3pxGPU raster. Disable the standalone footprint to avoid double shadows. Existing food/wall/canopy shadows remain. Debug controls include grid, skull/nose/trail, turn borders, food cells/edible bounds, speed, pause/restart/frame-step/scrub, subtle motion and a2×crop of the same map texture. Focus loss pauses explicitly. Native project Run/main launcher now open this map; historical Web/Arena and standalone studies remain untouched.

The selected-scene Web preset includes the new runtime and exact original dependencies, excluding old preview frame archives. Isolated resource-pack testing caught raw-only PNG loading after Godot export conversion. The minimal raw-first image adapter falls back to the existing imported TextureLoader in packs. All36decoded runtime images including derived East exactly match checkout RGBA. All14staticPNGs and192nativeframes remain byte-identical after this adapter. A native resource-pack check does not establish browser/WebGL or phone rendering.

Independent final review passes231,540checks/495poses/209,088triangles, exact attachment, food/grid placement and actual wrapper control signals/modes/focus. Native clean/guided/shadow toggles restore exact pixels, pause and source hashes remain exact. Resized desktop390×844/844×390/1200×900 fits checked controls. All18required engine suites pass.87protected original/material/path/historicalscene states remain unchanged.

v1 assertion passes exposed a status-label ownership leak at shutdown; v2 parents it and synchronizes the length picker; v3 adds packaging-compatible loading. Intermediate files/logs and all576nativePNGframes are retained and CRC/source-SHA verified. Final eight-second744×764/24fpsH264 covers both turn senses; duration/dimensions/decoded proof pass. Native macOSGodot4.6.3Compatibility/M1Pro main-map process11171 and cleanstartup were observed. The restricted importer/editor-settings warning and failedfirstpackprobe are retained as failures, not final passing checks.

Artistic approval, exact all-angle paint likeness, continuous jaw/belly registration, joystick/steering, food contact/growth/collision and actual browser/phone acceptance remain open. No commit,push,deployment or external messages.

## Verification

PASS:231,540integrationchecks/495poses/209,088triangles/exactattachment; nativepause/guides/shadows/controls/hashstable; desktopresizedlayouts;18requiredsuites; isolated exportedpack with36exactdecodedRGBAimages;14static/192moviePNGsbyteidenticalafteradapter;87protectedstates;576CRC/SHAarchivedframes;finalH264duration/dimensions/decodedproof. Native macOSGodot4.6.3Compatibility/M1Pro mainmap process11171/cleanstartupverified. History/factory PASS:133pages,5019immutablefiles,all139changedmaintainedstatescovered. Continuouscream/artistic/gameplay/browser/phoneacceptance remain open.

```sh
python3 tools/factory.py start charlie-map-integration-v1 --scope (owned paths; exportpreset/2loader scopes appended without changing original baseline hashes)
epsilon/tools/godot.sh --headless --path epsilon --script res://tests/test_charlie_map.gd -- --revision=v3
epsilon/tools/godot.sh --path epsilon --script res://tests/capture_charlie_map.gd -- --revision=v3
Independent resized desktop/control probe; actual logs/screenshots/reports retained
SINAPS_CHECK_REPORT_DIR=epsilon/art/previews/round-52-charlie-map/engine-checks-v3 epsilon/tools/check_godot.sh
python3 epsilon/tools/export_web.py --output /tmp/sinaps-charlie-map-web-v2
epsilon/tools/godot.sh --headless --path epsilon --script res://tools/charlie_map_pack_probe.gd -- --reference
epsilon/tools/godot.sh --headless --path /tmp/sinaps-charlie-map-pack-probe --script /Users/axoune/Projects/axoon/sinaps/epsilon/tools/charlie_map_pack_probe.gd
swift -module-cache-path /tmp/sinaps-2d-swift-cache epsilon/tools/encode_coordination_video.swift /tmp/sinaps-charlie-map-v3 epsilon/art/previews/round-52-charlie-map/charlie-map-v3.mp4 24
python3 epsilon/tools/charlie_map_archive.py v1/v2/v3 (separate invocations)
87protected source SHA256 checks;14static/192frame byte-identical adapter comparison
epsilon/Launch-arena.command; process11171/cleanstartup observed
python3 history/tools/history.py build
python3 tools/factory.py verify --session charlie-map-integration-v1
```

## Videos

### charlie-map-v3.mp4

<video controls preload="metadata" src="../assets/37/37a7201dd76f366c229469af2eb573f244aa5d9c09267f3826f775a91ef97a89.mp4" poster="../assets/29/2970d5b775624c258ad579cc06c7f7dd1c29da3053d1b0ae2dd9a72d42164f4e.png"></video>

[Open video](../assets/37/37a7201dd76f366c229469af2eb573f244aa5d9c09267f3826f775a91ef97a89.mp4)

Live source: [versions/epsilon/art/previews/round-52-charlie-map/charlie-map-v3.mp4](../../versions/epsilon/art/previews/round-52-charlie-map/charlie-map-v3.mp4)

## Images and artwork

### charlie-map-v3.proof.png

![charlie-map-v3.proof.png](../assets/29/2970d5b775624c258ad579cc06c7f7dd1c29da3053d1b0ae2dd9a72d42164f4e.png)

Live source: [versions/epsilon/art/previews/round-52-charlie-map/charlie-map-v3.proof.png](../../versions/epsilon/art/previews/round-52-charlie-map/charlie-map-v3.proof.png)

### review-desktop-detail-v1.png

![review-desktop-detail-v1.png](../assets/30/302be0d0974e503840f683fc9a33d79d9866ce3fc16397ec175f129634f4087d.png)

Live source: [versions/epsilon/art/previews/round-52-charlie-map/review-desktop-detail-v1.png](../../versions/epsilon/art/previews/round-52-charlie-map/review-desktop-detail-v1.png)

### review-desktop-detail-v2.png

![review-desktop-detail-v2.png](../assets/cd/cd3158f4ee78dcdc2244e6b72157cece70524c197f20c0e4cc20912bf915953b.png)

Live source: [versions/epsilon/art/previews/round-52-charlie-map/review-desktop-detail-v2.png](../../versions/epsilon/art/previews/round-52-charlie-map/review-desktop-detail-v2.png) · [versions/epsilon/art/previews/round-52-charlie-map/review-desktop-detail-v3.png](../../versions/epsilon/art/previews/round-52-charlie-map/review-desktop-detail-v3.png)

### review-desktop-guides-v1.png

![review-desktop-guides-v1.png](../assets/3a/3af69e3731a0764723bcb3514ff2761997a637ba62ab85c148bf35cf792f8b71.png)

Live source: [versions/epsilon/art/previews/round-52-charlie-map/review-desktop-guides-v1.png](../../versions/epsilon/art/previews/round-52-charlie-map/review-desktop-guides-v1.png) · [versions/epsilon/art/previews/round-52-charlie-map/review-desktop-guides-v2.png](../../versions/epsilon/art/previews/round-52-charlie-map/review-desktop-guides-v2.png) · [versions/epsilon/art/previews/round-52-charlie-map/review-desktop-guides-v3.png](../../versions/epsilon/art/previews/round-52-charlie-map/review-desktop-guides-v3.png)

### review-desktop-v1.png

![review-desktop-v1.png](../assets/0a/0a8a45737ecee6961ad48a54e369dcc82f6d13bfd5aac21157254de8360122be.png)

Live source: [versions/epsilon/art/previews/round-52-charlie-map/review-desktop-v1.png](../../versions/epsilon/art/previews/round-52-charlie-map/review-desktop-v1.png) · [versions/epsilon/art/previews/round-52-charlie-map/review-desktop-v2.png](../../versions/epsilon/art/previews/round-52-charlie-map/review-desktop-v2.png) · [versions/epsilon/art/previews/round-52-charlie-map/review-desktop-v3.png](../../versions/epsilon/art/previews/round-52-charlie-map/review-desktop-v3.png)

### review-layout-1200x900-v1.png

![review-layout-1200x900-v1.png](../assets/ba/ba0d249f861301b9d2ca21d609f52498bd23d3e253a5409ae0fd627861ab8702.png)

Live source: [versions/epsilon/art/previews/round-52-charlie-map/review-layout-1200x900-v1.png](../../versions/epsilon/art/previews/round-52-charlie-map/review-layout-1200x900-v1.png)

### review-layout-390x844-v1.png

![review-layout-390x844-v1.png](../assets/8b/8b633abea9d4fb946cda148f012a58a79d0d85f788d6f13d28316291185c5fbc.png)

Live source: [versions/epsilon/art/previews/round-52-charlie-map/review-layout-390x844-v1.png](../../versions/epsilon/art/previews/round-52-charlie-map/review-layout-390x844-v1.png)

### review-layout-844x390-v1.png

![review-layout-844x390-v1.png](../assets/65/650479483df2cf54bd5a468ed299b9e80c24270f79ed3041e4feb8916887a80b.png)

Live source: [versions/epsilon/art/previews/round-52-charlie-map/review-layout-844x390-v1.png](../../versions/epsilon/art/previews/round-52-charlie-map/review-layout-844x390-v1.png)

### review-length-1-v1.png

![review-length-1-v1.png](../assets/12/12e2853d32f06db9494b6d9d2ece22dfe8171b23ad6f28488508481d798f762c.png)

Live source: [versions/epsilon/art/previews/round-52-charlie-map/review-length-1-v1.png](../../versions/epsilon/art/previews/round-52-charlie-map/review-length-1-v1.png) · [versions/epsilon/art/previews/round-52-charlie-map/review-length-1-v2.png](../../versions/epsilon/art/previews/round-52-charlie-map/review-length-1-v2.png) · [versions/epsilon/art/previews/round-52-charlie-map/review-length-1-v3.png](../../versions/epsilon/art/previews/round-52-charlie-map/review-length-1-v3.png)

### review-length-10-v1.png

![review-length-10-v1.png](../assets/5d/5dffe885fe390ac01d6b231fd8ae342b33635079c1c4280210e1f7ce807128aa.png)

Live source: [versions/epsilon/art/previews/round-52-charlie-map/review-length-10-v1.png](../../versions/epsilon/art/previews/round-52-charlie-map/review-length-10-v1.png) · [versions/epsilon/art/previews/round-52-charlie-map/review-length-10-v2.png](../../versions/epsilon/art/previews/round-52-charlie-map/review-length-10-v2.png) · [versions/epsilon/art/previews/round-52-charlie-map/review-length-10-v3.png](../../versions/epsilon/art/previews/round-52-charlie-map/review-length-10-v3.png)

### review-length-2-v1.png

![review-length-2-v1.png](../assets/0f/0fef692ab5e804a2dbbd28a1a15e844f8178274bf18fc3645c5e59424a74f688.png)

Live source: [versions/epsilon/art/previews/round-52-charlie-map/review-length-2-v1.png](../../versions/epsilon/art/previews/round-52-charlie-map/review-length-2-v1.png) · [versions/epsilon/art/previews/round-52-charlie-map/review-length-2-v2.png](../../versions/epsilon/art/previews/round-52-charlie-map/review-length-2-v2.png) · [versions/epsilon/art/previews/round-52-charlie-map/review-length-2-v3.png](../../versions/epsilon/art/previews/round-52-charlie-map/review-length-2-v3.png)

### review-length-3-v1.png

![review-length-3-v1.png](../assets/06/06c684dfd7ed0d0644e6dd41da8fd322a01794e24be5ff3ec5f7461f2cb02eac.png)

Live source: [versions/epsilon/art/previews/round-52-charlie-map/review-length-3-v1.png](../../versions/epsilon/art/previews/round-52-charlie-map/review-length-3-v1.png) · [versions/epsilon/art/previews/round-52-charlie-map/review-length-3-v2.png](../../versions/epsilon/art/previews/round-52-charlie-map/review-length-3-v2.png) · [versions/epsilon/art/previews/round-52-charlie-map/review-length-3-v3.png](../../versions/epsilon/art/previews/round-52-charlie-map/review-length-3-v3.png) · [versions/epsilon/art/previews/round-52-charlie-map/review-map-clean-v1.png](../../versions/epsilon/art/previews/round-52-charlie-map/review-map-clean-v1.png) · [versions/epsilon/art/previews/round-52-charlie-map/review-map-clean-v2.png](../../versions/epsilon/art/previews/round-52-charlie-map/review-map-clean-v2.png) · [versions/epsilon/art/previews/round-52-charlie-map/review-map-clean-v3.png](../../versions/epsilon/art/previews/round-52-charlie-map/review-map-clean-v3.png) · [versions/epsilon/art/previews/round-52-charlie-map/review-route-0-v1.png](../../versions/epsilon/art/previews/round-52-charlie-map/review-route-0-v1.png) · [versions/epsilon/art/previews/round-52-charlie-map/review-route-0-v2.png](../../versions/epsilon/art/previews/round-52-charlie-map/review-route-0-v2.png) · [versions/epsilon/art/previews/round-52-charlie-map/review-route-0-v3.png](../../versions/epsilon/art/previews/round-52-charlie-map/review-route-0-v3.png)

### review-map-guides-v1.png

![review-map-guides-v1.png](../assets/45/459f69bf5ce23b3e871fb564985b027084caf8c14b82e01618c4d187e60a9c24.png)

Live source: [versions/epsilon/art/previews/round-52-charlie-map/review-map-guides-v1.png](../../versions/epsilon/art/previews/round-52-charlie-map/review-map-guides-v1.png) · [versions/epsilon/art/previews/round-52-charlie-map/review-map-guides-v2.png](../../versions/epsilon/art/previews/round-52-charlie-map/review-map-guides-v2.png) · [versions/epsilon/art/previews/round-52-charlie-map/review-map-guides-v3.png](../../versions/epsilon/art/previews/round-52-charlie-map/review-map-guides-v3.png)

### review-map-head-4x-v1.png

![review-map-head-4x-v1.png](../assets/d4/d4479b2ac36dcbe1d358e50b1b0acfa36c52d88c6c1cfce1837c03ef5764d35e.png)

Live source: [versions/epsilon/art/previews/round-52-charlie-map/review-map-head-4x-v1.png](../../versions/epsilon/art/previews/round-52-charlie-map/review-map-head-4x-v1.png) · [versions/epsilon/art/previews/round-52-charlie-map/review-map-head-4x-v2.png](../../versions/epsilon/art/previews/round-52-charlie-map/review-map-head-4x-v2.png) · [versions/epsilon/art/previews/round-52-charlie-map/review-map-head-4x-v3.png](../../versions/epsilon/art/previews/round-52-charlie-map/review-map-head-4x-v3.png)

### review-map-no-shadows-v1.png

![review-map-no-shadows-v1.png](../assets/7f/7fb76070451d2b1737d603e219f600ed3221bbd78297f0cccdb17bd1a6cf64ec.png)

Live source: [versions/epsilon/art/previews/round-52-charlie-map/review-map-no-shadows-v1.png](../../versions/epsilon/art/previews/round-52-charlie-map/review-map-no-shadows-v1.png) · [versions/epsilon/art/previews/round-52-charlie-map/review-map-no-shadows-v2.png](../../versions/epsilon/art/previews/round-52-charlie-map/review-map-no-shadows-v2.png) · [versions/epsilon/art/previews/round-52-charlie-map/review-map-no-shadows-v3.png](../../versions/epsilon/art/previews/round-52-charlie-map/review-map-no-shadows-v3.png)

### review-route-1-v1.png

![review-route-1-v1.png](../assets/7b/7b61fd8e35d326d114d263d05a776210e80210795fc6b609524797243d3a3ab0.png)

Live source: [versions/epsilon/art/previews/round-52-charlie-map/review-route-1-v1.png](../../versions/epsilon/art/previews/round-52-charlie-map/review-route-1-v1.png) · [versions/epsilon/art/previews/round-52-charlie-map/review-route-1-v2.png](../../versions/epsilon/art/previews/round-52-charlie-map/review-route-1-v2.png) · [versions/epsilon/art/previews/round-52-charlie-map/review-route-1-v3.png](../../versions/epsilon/art/previews/round-52-charlie-map/review-route-1-v3.png)

### review-route-2-v1.png

![review-route-2-v1.png](../assets/13/138b72402ccf4cb04af0895252181ff06b3f085fdc13e718a09d5362f1935a23.png)

Live source: [versions/epsilon/art/previews/round-52-charlie-map/review-route-2-v1.png](../../versions/epsilon/art/previews/round-52-charlie-map/review-route-2-v1.png) · [versions/epsilon/art/previews/round-52-charlie-map/review-route-2-v2.png](../../versions/epsilon/art/previews/round-52-charlie-map/review-route-2-v2.png) · [versions/epsilon/art/previews/round-52-charlie-map/review-route-2-v3.png](../../versions/epsilon/art/previews/round-52-charlie-map/review-route-2-v3.png)

### shadow-unit-native-v1.png

![shadow-unit-native-v1.png](../assets/9a/9acc6530dd80873349f947c645c787ef7cdc5aee21940de7b3c9fce48da1a8e7.png)

Live source: [versions/epsilon/art/previews/round-52-charlie-map/shadow-unit-native-v1.png](../../versions/epsilon/art/previews/round-52-charlie-map/shadow-unit-native-v1.png)

## Sources, prompts and reports

- [ANIMATION-RETROSPECTIVE.md](../assets/9a/9a3168416b2e1b9ec7249e063b1853896544e4b4f7736b363b584d671a2c4178.md.txt) — [versions/epsilon/ANIMATION-RETROSPECTIVE.md](../../versions/epsilon/ANIMATION-RETROSPECTIVE.md)
- [ART-DIRECTION.md](../assets/61/61ed1b67e3561513e4f76219441c5b50c99aab9f4dd34f5e080ac6f582765458.md.txt) — [versions/epsilon/ART-DIRECTION.md](../../versions/epsilon/ART-DIRECTION.md)
- [COORDINATION.md](../assets/21/2116873831b957a4dcb2a155e08ba0b2b0bb0bc1a231c72f7159740d380e7d39.md.txt) — [versions/epsilon/COORDINATION.md](../../versions/epsilon/COORDINATION.md)
- [Launch-arena.command](../assets/45/45673fab409befe55d6e167a1a2e34929bade71c94f76c4a15821ee24c987dba.command) — [versions/epsilon/Launch-arena.command](../../versions/epsilon/Launch-arena.command)
- [PLAN.md](../assets/a6/a6da82dadc99554abaf01752199d2da0fdf2ad0c30d5d5a8192b8f3a37e881a0.md.txt) — [versions/epsilon/PLAN.md](../../versions/epsilon/PLAN.md)
- [PRODUCTION.md](../assets/9d/9d642ac430675bd6b1d765451998dcd831ea07039ddc4d19638f69d2c1678090.md.txt) — [versions/epsilon/PRODUCTION.md](../../versions/epsilon/PRODUCTION.md)
- [README.md](../assets/30/30df238dcd846a36614aba8a7a54e8e4fd17da32d8040de43af8fd57fbaa1790.md.txt) — [versions/epsilon/README.md](../../versions/epsilon/README.md)
- [README.md](../assets/30/30de59dcaa4908237f3dcc09349ff1c45515ac166da41e2a7e365f6bf882a923.md.txt) — [versions/epsilon/art/previews/round-52-charlie-map/README.md](../../versions/epsilon/art/previews/round-52-charlie-map/README.md)
- [baseline-head_led_rig.gd](../assets/e9/e9c9c85002080d8ca59e3edc9a3c1c51d052b3b1cd27b0bb3c5c1d180382aaa1.gd) — [versions/epsilon/art/previews/round-52-charlie-map/baseline-head_led_rig.gd](../../versions/epsilon/art/previews/round-52-charlie-map/baseline-head_led_rig.gd)
- [baseline-head_led_view_finish.gd](../assets/25/251ed5f34d2bc3f126a7142654313dcdedec8ffbfc23c376bfefd3d57090fdaf.gd) — [versions/epsilon/art/previews/round-52-charlie-map/baseline-head_led_view_finish.gd](../../versions/epsilon/art/previews/round-52-charlie-map/baseline-head_led_view_finish.gd)
- [charlie-map-v3.json](../assets/00/0017ad22dd2734b012e64be43c223cb8038f270020eedf7a11445e79890eff88.json) — [versions/epsilon/art/previews/round-52-charlie-map/charlie-map-v3.json](../../versions/epsilon/art/previews/round-52-charlie-map/charlie-map-v3.json)
- [test_arena_motion_path.txt](../assets/ed/ed31dc2e90fad3f19d2990cb2abd516eb671e62dd3a73d79f065a02b2ad5c07b.txt) — [versions/epsilon/art/previews/round-52-charlie-map/engine-checks-v3/test_arena_motion_path.txt](../../versions/epsilon/art/previews/round-52-charlie-map/engine-checks-v3/test_arena_motion_path.txt)
- [test_arena_motion_review.txt](../assets/5e/5e5ab1eec5bb839140434247aab14fe07740603a84a024383b84e08674527e24.txt) — [versions/epsilon/art/previews/round-52-charlie-map/engine-checks-v3/test_arena_motion_review.txt](../../versions/epsilon/art/previews/round-52-charlie-map/engine-checks-v3/test_arena_motion_review.txt)
- [test_arena_review.txt](../assets/f5/f5b40c45b7367719df011c4fa2f047ac10bcaf471f8280b67ad0a1a604722b8c.txt) — [versions/epsilon/art/previews/round-52-charlie-map/engine-checks-v3/test_arena_review.txt](../../versions/epsilon/art/previews/round-52-charlie-map/engine-checks-v3/test_arena_review.txt)
- [test_arena_review_v2.txt](../assets/70/706d5201c90b72106e390ed17035c94233dda79fca439d9510a6f5e370b337a7.txt) — [versions/epsilon/art/previews/round-52-charlie-map/engine-checks-v3/test_arena_review_v2.txt](../../versions/epsilon/art/previews/round-52-charlie-map/engine-checks-v3/test_arena_review_v2.txt)
- [test_arena_review_v3.txt](../assets/0b/0b36bad706c370ed7a0c3b0de9373fee7b0d40108049ad0d05be24bd6fb6ac76.txt) — [versions/epsilon/art/previews/round-52-charlie-map/engine-checks-v3/test_arena_review_v3.txt](../../versions/epsilon/art/previews/round-52-charlie-map/engine-checks-v3/test_arena_review_v3.txt)
- [test_arena_review_v4.txt](../assets/1c/1cf212c2a362ab1789705ea6b94b87c95ea52bc62ada680e75ca578705aa8d2d.txt) — [versions/epsilon/art/previews/round-52-charlie-map/engine-checks-v3/test_arena_review_v4.txt](../../versions/epsilon/art/previews/round-52-charlie-map/engine-checks-v3/test_arena_review_v4.txt)
- [test_coordinated_head.txt](../assets/a1/a1098ba96a8ea3e68ef288f04a12ee9bd0e78e2300c7bcbccddea47cad7ca6ed.txt) — [versions/epsilon/art/previews/round-52-charlie-map/engine-checks-v3/test_coordinated_head.txt](../../versions/epsilon/art/previews/round-52-charlie-map/engine-checks-v3/test_coordinated_head.txt)
- [test_coordination.txt](../assets/33/33fb5738656b3f4311a1862cba511af0f70e0b1cbc3e8ee9385a082827936a3e.txt) — [versions/epsilon/art/previews/round-52-charlie-map/engine-checks-v3/test_coordination.txt](../../versions/epsilon/art/previews/round-52-charlie-map/engine-checks-v3/test_coordination.txt)
- [test_directional_review.txt](../assets/0a/0a16673a2ba44b84b8bb1d1c597d5107ad36d4bf03a018922f28d6e96a8b011e.txt) — [versions/epsilon/art/previews/round-52-charlie-map/engine-checks-v3/test_directional_review.txt](../../versions/epsilon/art/previews/round-52-charlie-map/engine-checks-v3/test_directional_review.txt)
- [test_food_library.txt](../assets/57/575cc1971857f880befe7ad3766ecfdfbce97b77ce91b5496150974513066eb7.txt) — [versions/epsilon/art/previews/round-52-charlie-map/engine-checks-v3/test_food_library.txt](../../versions/epsilon/art/previews/round-52-charlie-map/engine-checks-v3/test_food_library.txt)
- [test_neck_shoulder.txt](../assets/0b/0b8867b0ca094a7c4c6db1aa54f99a19a65aab3063bd2d37ac705ab1c061d969.txt) — [versions/epsilon/art/previews/round-52-charlie-map/engine-checks-v3/test_neck_shoulder.txt](../../versions/epsilon/art/previews/round-52-charlie-map/engine-checks-v3/test_neck_shoulder.txt)
- [test_reference_scene.txt](../assets/d0/d040e007ae5f2b0e3b0c6fdc672ce6d5b01c098897a6cf489b2db7052c5cdd59.txt) — [versions/epsilon/art/previews/round-52-charlie-map/engine-checks-v3/test_reference_scene.txt](../../versions/epsilon/art/previews/round-52-charlie-map/engine-checks-v3/test_reference_scene.txt)
- [test_snake_approved_head.txt](../assets/40/40d6dd069037fa799d735d2c2efdfa380dee34b64bdbf7f5ac77bab9e309096b.txt) — [versions/epsilon/art/previews/round-52-charlie-map/engine-checks-v3/test_snake_approved_head.txt](../../versions/epsilon/art/previews/round-52-charlie-map/engine-checks-v3/test_snake_approved_head.txt)
- [test_snake_motion_path.txt](../assets/90/9013987273673f2b29f3bb53cc36b26f148b7742a003e257c08a11f9d5fc72f5.txt) — [versions/epsilon/art/previews/round-52-charlie-map/engine-checks-v3/test_snake_motion_path.txt](../../versions/epsilon/art/previews/round-52-charlie-map/engine-checks-v3/test_snake_motion_path.txt)
- [test_snake_rig.txt](../assets/49/49b762fb999618faa2dc5f5bd5de3df86a2e9358743e7278dc014d57925da8cf.txt) — [versions/epsilon/art/previews/round-52-charlie-map/engine-checks-v3/test_snake_rig.txt](../../versions/epsilon/art/previews/round-52-charlie-map/engine-checks-v3/test_snake_rig.txt)
- [test_snake_skin_cloth.txt](../assets/cb/cbea67016b145805b12ddfe98e992ccad4319ee2309f29dbf55f14420c80c9ce.txt) — [versions/epsilon/art/previews/round-52-charlie-map/engine-checks-v3/test_snake_skin_cloth.txt](../../versions/epsilon/art/previews/round-52-charlie-map/engine-checks-v3/test_snake_skin_cloth.txt)
- [test_sprite_lab.txt](../assets/6d/6dae438ebc56df4fddcbfd37546a2f9fadccfa1c3f63f24c3cda6098aaac79c0.txt) — [versions/epsilon/art/previews/round-52-charlie-map/engine-checks-v3/test_sprite_lab.txt](../../versions/epsilon/art/previews/round-52-charlie-map/engine-checks-v3/test_sprite_lab.txt)
- [test_web_review.txt](../assets/f9/f9aa7e2c920000eb93923d1f4e7d631e3c2ac655f621a42f05629f3feb3f17bc.txt) — [versions/epsilon/art/previews/round-52-charlie-map/engine-checks-v3/test_web_review.txt](../../versions/epsilon/art/previews/round-52-charlie-map/engine-checks-v3/test_web_review.txt)
- [export-web-v1.txt](../assets/66/6624dd751250598ab145a6d672f847756a893ff9e7355fe331d13a7c35368727.txt) — [versions/epsilon/art/previews/round-52-charlie-map/export-web-v1.txt](../../versions/epsilon/art/previews/round-52-charlie-map/export-web-v1.txt)
- [export-web-v2.txt](../assets/0f/0f9a8caf954a9529d92d1d4582ab9a3a6e3869d71e7c2e59a53fcaf3c81a1ca2.txt) — [versions/epsilon/art/previews/round-52-charlie-map/export-web-v2.txt](../../versions/epsilon/art/previews/round-52-charlie-map/export-web-v2.txt)
- [frame-archive-v1.json](../assets/09/090f63db893f8a56fc65bc5b50961e0aa2ba554ddd85e89e62a783f3257d9298.json) — [versions/epsilon/art/previews/round-52-charlie-map/frame-archive-v1.json](../../versions/epsilon/art/previews/round-52-charlie-map/frame-archive-v1.json)
- [frame-archive-v2.json](../assets/c7/c7537a76142cb06cb77361bf2dba12a4f325500584b94b536319c90eb24bdfe5.json) — [versions/epsilon/art/previews/round-52-charlie-map/frame-archive-v2.json](../../versions/epsilon/art/previews/round-52-charlie-map/frame-archive-v2.json)
- [frame-archive-v3.json](../assets/a2/a2afd17f25374f11f17122e041bbc6ea2a1ac25d405c2a0e20e58b7650e83258.json) — [versions/epsilon/art/previews/round-52-charlie-map/frame-archive-v3.json](../../versions/epsilon/art/previews/round-52-charlie-map/frame-archive-v3.json)
- [import-v1.txt](../assets/43/439adc45b66c3c11dbc7226df9877bd5565e88a55d4cfe4859c6f10cb160d1aa.txt) — [versions/epsilon/art/previews/round-52-charlie-map/import-v1.txt](../../versions/epsilon/art/previews/round-52-charlie-map/import-v1.txt)
- [interactive-v3.txt](../assets/92/92edc9b5586fbeb6d047b89b2a8bbec62656ad66394b75c96276b7218bb4e403.txt) — [versions/epsilon/art/previews/round-52-charlie-map/interactive-v3.txt](../../versions/epsilon/art/previews/round-52-charlie-map/interactive-v3.txt)
- [native-frames-v1.zip](../assets/31/31225ed566ed7945cdbbd19f35426cf3a88efe88c80cd9a11697571ff9467d79.zip) — [versions/epsilon/art/previews/round-52-charlie-map/native-frames-v1.zip](../../versions/epsilon/art/previews/round-52-charlie-map/native-frames-v1.zip)
- [native-frames-v2.zip](../assets/da/da258008862a6be3d12d81400dcbc14fb9a4811f6fe29310cd9226952ac4dd8c.zip) — [versions/epsilon/art/previews/round-52-charlie-map/native-frames-v2.zip](../../versions/epsilon/art/previews/round-52-charlie-map/native-frames-v2.zip)
- [native-frames-v3.zip](../assets/99/99e027d85e10c8fb3867ec30adee137908cb3413d587c334960406994161c8be.zip) — [versions/epsilon/art/previews/round-52-charlie-map/native-frames-v3.zip](../../versions/epsilon/art/previews/round-52-charlie-map/native-frames-v3.zip)
- [pack-pixel-reference-v2.json](../assets/ab/ab30d27bb80c2e7fa37cb19a224b926ebc0458892b11266e9cfea7dda5e97563.json) — [versions/epsilon/art/previews/round-52-charlie-map/pack-pixel-reference-v2.json](../../versions/epsilon/art/previews/round-52-charlie-map/pack-pixel-reference-v2.json)
- [pack-probe-helper-v1.gd](../assets/85/85e7633c985be3b4868c82cf7d316d3796ca2e38c3b4f2449ca3334c034cad72.gd) — [versions/epsilon/art/previews/round-52-charlie-map/pack-probe-helper-v1.gd](../../versions/epsilon/art/previews/round-52-charlie-map/pack-probe-helper-v1.gd)
- [pack-probe-v1.json](../assets/f7/f7d9d6567c1a97d46831b3c37c6f1f19d2de338932349ffdcd0b663ca50f5949.json) — [versions/epsilon/art/previews/round-52-charlie-map/pack-probe-v1.json](../../versions/epsilon/art/previews/round-52-charlie-map/pack-probe-v1.json)
- [pack-probe-v1.txt](../assets/c1/c159d3a66b77da0d47bded3a90cc0d4d6c90274328b003d2dbcadf185a4bc1de.txt) — [versions/epsilon/art/previews/round-52-charlie-map/pack-probe-v1.txt](../../versions/epsilon/art/previews/round-52-charlie-map/pack-probe-v1.txt)
- [pack-probe-v2.json](../assets/74/74d4a96b29c58081a78727da3a1144657acd5612a1e636f5c956e5fee11633af.json) — [versions/epsilon/art/previews/round-52-charlie-map/pack-probe-v2.json](../../versions/epsilon/art/previews/round-52-charlie-map/pack-probe-v2.json)
- [pack-probe-v2.txt](../assets/6e/6e0e990b4e699a9bc58cc726227b458e203ce96959e9581b3b76841ccb73e222.txt) — [versions/epsilon/art/previews/round-52-charlie-map/pack-probe-v2.txt](../../versions/epsilon/art/previews/round-52-charlie-map/pack-probe-v2.txt)
- [pack-reference-v2.txt](../assets/7e/7eb952db531669110323a6ba3d3b20f566363e8c8979d8311779f9b5bbdda513.txt) — [versions/epsilon/art/previews/round-52-charlie-map/pack-reference-v2.txt](../../versions/epsilon/art/previews/round-52-charlie-map/pack-reference-v2.txt)
- [preservation-v1.json](../assets/2f/2f28885770de4cd6b828a9a1ddf1708ae8b7accfda16225d7b61581be6507d99.json) — [versions/epsilon/art/previews/round-52-charlie-map/preservation-v1.json](../../versions/epsilon/art/previews/round-52-charlie-map/preservation-v1.json)
- [preservation-v3.json](../assets/1e/1e9f65f0d98a7b5a617c448d3e554151d386d0922ca828d968372253b61f8159.json) — [versions/epsilon/art/previews/round-52-charlie-map/preservation-v3.json](../../versions/epsilon/art/previews/round-52-charlie-map/preservation-v3.json)
- [review-adapter-pixels-v3.json](../assets/b3/b3c3f97fefcfc1367a2fd8c534d6dab533089aca8fc6bb33ec3f9bc7a10431c2.json) — [versions/epsilon/art/previews/round-52-charlie-map/review-adapter-pixels-v3.json](../../versions/epsilon/art/previews/round-52-charlie-map/review-adapter-pixels-v3.json)
- [review-checks-v1.json](../assets/55/55e7c9706b12588a579273c2f5a48285133292fca7ac699249661b12806998d3.json) — [versions/epsilon/art/previews/round-52-charlie-map/review-checks-v1.json](../../versions/epsilon/art/previews/round-52-charlie-map/review-checks-v1.json)
- [review-checks-v1.txt](../assets/68/688339a80cff810b44eefa7191ee8591eeeb45199b68f693ac03148bd1f2992d.txt) — [versions/epsilon/art/previews/round-52-charlie-map/review-checks-v1.txt](../../versions/epsilon/art/previews/round-52-charlie-map/review-checks-v1.txt)
- [review-checks-v2.json](../assets/8b/8b10394cdeb5d64ac79f25a678e2b5165c74982665ee7bd583083049f7014d0d.json) — [versions/epsilon/art/previews/round-52-charlie-map/review-checks-v2.json](../../versions/epsilon/art/previews/round-52-charlie-map/review-checks-v2.json)
- [review-checks-v2.txt](../assets/6e/6e2c639eff0c77e46e3002910eb8c9193fa0f2daee2627c13b84400c80227f33.txt) — [versions/epsilon/art/previews/round-52-charlie-map/review-checks-v2.txt](../../versions/epsilon/art/previews/round-52-charlie-map/review-checks-v2.txt)
- [review-checks-v3.json](../assets/10/10f8599dac6e7ba092c24979f1fde7b28dd9d1b546d25d07693c26005510c177.json) — [versions/epsilon/art/previews/round-52-charlie-map/review-checks-v3.json](../../versions/epsilon/art/previews/round-52-charlie-map/review-checks-v3.json)
- [review-checks-v3.txt](../assets/ec/ec7bda61a8c0197160ea1d74d08e7fd9c45e507425fd56b92df6c40a5c2e0555.txt) — [versions/epsilon/art/previews/round-52-charlie-map/review-checks-v3.txt](../../versions/epsilon/art/previews/round-52-charlie-map/review-checks-v3.txt)
- [review-helper-v1-capture_charlie_map.gd](../assets/cd/cd75beede452c81def696bcfbb7ee7d19b150177db40f043a83fe9d204a379eb.gd) — [versions/epsilon/art/previews/round-52-charlie-map/review-helper-v1-capture_charlie_map.gd](../../versions/epsilon/art/previews/round-52-charlie-map/review-helper-v1-capture_charlie_map.gd)
- [review-helper-v1-test_charlie_map.gd](../assets/02/02bcca76d7733e6d5400b7c988dbfce08a5b5f1c7f7ff7b484b9336614127122.gd) — [versions/epsilon/art/previews/round-52-charlie-map/review-helper-v1-test_charlie_map.gd](../../versions/epsilon/art/previews/round-52-charlie-map/review-helper-v1-test_charlie_map.gd)
- [review-helper-v2-capture_charlie_map.gd](../assets/2a/2ac1f6fab6c916f5d411267c718c9e5c1131b0235c6e80eb69c23ab208276ec3.gd) — [versions/epsilon/art/previews/round-52-charlie-map/review-helper-v2-capture_charlie_map.gd](../../versions/epsilon/art/previews/round-52-charlie-map/review-helper-v2-capture_charlie_map.gd) · [versions/epsilon/tests/capture_charlie_map.gd](../../versions/epsilon/tests/capture_charlie_map.gd)
- [review-helper-v2-test_charlie_map.gd](../assets/64/64adc0b0b2e6a84c14a5a7b142d086dbcd9b048fdb837f199d88d82ba24f0194.gd) — [versions/epsilon/art/previews/round-52-charlie-map/review-helper-v2-test_charlie_map.gd](../../versions/epsilon/art/previews/round-52-charlie-map/review-helper-v2-test_charlie_map.gd) · [versions/epsilon/tests/test_charlie_map.gd](../../versions/epsilon/tests/test_charlie_map.gd)
- [review-native-v1.json](../assets/25/25b5e916d6c76904b68f788c0bb01939a1e8e8f0dff446a5feb3cd2fbe112931.json) — [versions/epsilon/art/previews/round-52-charlie-map/review-native-v1.json](../../versions/epsilon/art/previews/round-52-charlie-map/review-native-v1.json)
- [review-native-v1.txt](../assets/56/5605b33dd1028cbc9a73302471671dea414599155b60ae32d84543e7784a3590.txt) — [versions/epsilon/art/previews/round-52-charlie-map/review-native-v1.txt](../../versions/epsilon/art/previews/round-52-charlie-map/review-native-v1.txt)
- [review-native-v2.json](../assets/f3/f33130f6a88e779e7d3a73655e5fccc0d37910fbbf3dd3e5d5f56c75f107d552.json) — [versions/epsilon/art/previews/round-52-charlie-map/review-native-v2.json](../../versions/epsilon/art/previews/round-52-charlie-map/review-native-v2.json)
- [review-native-v2.txt](../assets/f0/f03136c3eae7bde90360e647b31c0fa5ca5179817fb694415a51e7715c7149af.txt) — [versions/epsilon/art/previews/round-52-charlie-map/review-native-v2.txt](../../versions/epsilon/art/previews/round-52-charlie-map/review-native-v2.txt)
- [review-native-v3.json](../assets/2e/2eaf24ecd86950507721b43ac98e5e356c2dc1906009eee201e03309562fd360.json) — [versions/epsilon/art/previews/round-52-charlie-map/review-native-v3.json](../../versions/epsilon/art/previews/round-52-charlie-map/review-native-v3.json)
- [review-native-v3.txt](../assets/54/5449b1a0576966ea6b35c0b0c6c8c418b5eba8fc114bd2128b3e50990b2ed094.txt) — [versions/epsilon/art/previews/round-52-charlie-map/review-native-v3.txt](../../versions/epsilon/art/previews/round-52-charlie-map/review-native-v3.txt)
- [review-responsive-v1.gd](../assets/2e/2ec99bd936ea39c56f1b6950bd42a4e3f6a0291a24b58e4780423b0b869b6571.gd) — [versions/epsilon/art/previews/round-52-charlie-map/review-responsive-v1.gd](../../versions/epsilon/art/previews/round-52-charlie-map/review-responsive-v1.gd)
- [review-responsive-v1.json](../assets/07/07673d01039a75691a2cbf5b448862164a910d5f892c110b3386c39fe8847129.json) — [versions/epsilon/art/previews/round-52-charlie-map/review-responsive-v1.json](../../versions/epsilon/art/previews/round-52-charlie-map/review-responsive-v1.json)
- [review-responsive-v1.txt](../assets/54/5410f9ed026d129f169154727e63bd08a84d3e9edec7a2dcebb2f5ce6aaf8cc0.txt) — [versions/epsilon/art/previews/round-52-charlie-map/review-responsive-v1.txt](../../versions/epsilon/art/previews/round-52-charlie-map/review-responsive-v1.txt)
- [review-visual-v2.json](../assets/4a/4af51b5c3b79c1875304b06a29d27231ba89ea67d671fc16bf7c80c172f2ecdf.json) — [versions/epsilon/art/previews/round-52-charlie-map/review-visual-v2.json](../../versions/epsilon/art/previews/round-52-charlie-map/review-visual-v2.json)
- [review-visual-v3.json](../assets/44/44ce6f3139f9478310cb74473dfa48dc4fb6ae87bf5f1b82a80424852af57111.json) — [versions/epsilon/art/previews/round-52-charlie-map/review-visual-v3.json](../../versions/epsilon/art/previews/round-52-charlie-map/review-visual-v3.json)
- [shadow-unit-v1.gd](../assets/43/439f813748048a74b5eeb087e355143ec2f104587d21cf27d3175e604a206626.gd) — [versions/epsilon/art/previews/round-52-charlie-map/shadow-unit-v1.gd](../../versions/epsilon/art/previews/round-52-charlie-map/shadow-unit-v1.gd)
- [startup-headless-v1.txt](../assets/ab/ab7498b780b087ddff20c189d8af5a1314faedd9208499a6f8360e89abf8dc26.txt) — [versions/epsilon/art/previews/round-52-charlie-map/startup-headless-v1.txt](../../versions/epsilon/art/previews/round-52-charlie-map/startup-headless-v1.txt)
- [suites-v3.txt](../assets/39/39233ca69c9eadf5c2f7c7d13de34109998fb4cabeb28b47a9fc43352fc2580e.txt) — [versions/epsilon/art/previews/round-52-charlie-map/suites-v3.txt](../../versions/epsilon/art/previews/round-52-charlie-map/suites-v3.txt)
- [trial-v1-charlie_map_arena.gd](../assets/7f/7f1a45ad8d80557003726759d23e12f672fdf5026bde3319b61e8816d9f6c6be.gd) — [versions/epsilon/art/previews/round-52-charlie-map/trial-v1-charlie_map_arena.gd](../../versions/epsilon/art/previews/round-52-charlie-map/trial-v1-charlie_map_arena.gd)
- [trial-v1-charlie_map_review.gd](../assets/45/45dd17370e01e0de98497185dd08fbf2f5788ee0cadd3f3985298dc4cf6517f3.gd) — [versions/epsilon/art/previews/round-52-charlie-map/trial-v1-charlie_map_review.gd](../../versions/epsilon/art/previews/round-52-charlie-map/trial-v1-charlie_map_review.gd)
- [web-build-v1.json](../assets/b1/b13e0191ac46647fcbe2f9f4edfcba68ad785bdbf6624063c1b2946035f18422.json) — [versions/epsilon/art/previews/round-52-charlie-map/web-build-v1.json](../../versions/epsilon/art/previews/round-52-charlie-map/web-build-v1.json)
- [web-build-v2.json](../assets/81/81796e31ae186e5e26f67317501b5c832ef037eafcf5531b4d032267e173d8f8.json) — [versions/epsilon/art/previews/round-52-charlie-map/web-build-v2.json](../../versions/epsilon/art/previews/round-52-charlie-map/web-build-v2.json)
- [export_presets.cfg](../assets/a7/a7e6bdf0e9ecc1cc92d59e3c65f2727cda1e2c06cc65420d80dedc96c1583ba3.cfg) — [versions/epsilon/export_presets.cfg](../../versions/epsilon/export_presets.cfg)
- [head_led_rig.gd](../assets/09/09aa3b7958f47c5c311dcb5be8c4bc503642593185e9e129e241257ba12466a2.gd) — [versions/epsilon/presentation/charlie2d/head_led_rig.gd](../../versions/epsilon/presentation/charlie2d/head_led_rig.gd)
- [head_led_view_finish.gd](../assets/81/811c58b44162eb57644caa854592e7e7de84d5803054df41a635dbbcbffb3726.gd) — [versions/epsilon/presentation/charlie2d/head_led_view_finish.gd](../../versions/epsilon/presentation/charlie2d/head_led_view_finish.gd)
- [map_shadow.gd](../assets/62/6225c64635518f7c212a5a650d25d52ce4058481117e691e1fefd82e03b839ad.gd) — [versions/epsilon/presentation/charlie2d/map_shadow.gd](../../versions/epsilon/presentation/charlie2d/map_shadow.gd)
- [map_shadow.gdshader](../assets/16/1658b77923aa3ea59458529dbb91e3bcf9b569e7d5a329999a357a9d09cc7d73.gdshader) — [versions/epsilon/presentation/charlie2d/map_shadow.gdshader](../../versions/epsilon/presentation/charlie2d/map_shadow.gdshader)
- [charlie_map_arena.gd](../assets/0d/0d93fbe4f74cf8463c82462017a2f3ce453de359a88ef4e640532527bbe49b4c.gd) — [versions/epsilon/presentation/charlie_map_arena.gd](../../versions/epsilon/presentation/charlie_map_arena.gd)
- [charlie_map_arena.tscn](../assets/c5/c5b8f3e605b10f0e10763bbd0d48ae96e28e81cc3938edb451a9b9fe8b0d199f.tscn) — [versions/epsilon/presentation/charlie_map_arena.tscn](../../versions/epsilon/presentation/charlie_map_arena.tscn)
- [charlie_map_review.gd](../assets/aa/aa571635f97ce0d76838ad24f6069f11a29f4b4ebad94822dff660e37cd72c71.gd) — [versions/epsilon/presentation/charlie_map_review.gd](../../versions/epsilon/presentation/charlie_map_review.gd)
- [charlie_map_review.tscn](../assets/0a/0aa677fb28b2607d789cccb3eb8ba20ba7e3530f0644547122d72217beab0629.tscn) — [versions/epsilon/presentation/charlie_map_review.tscn](../../versions/epsilon/presentation/charlie_map_review.tscn)
- [project.godot](../assets/1f/1f30bff834e2f013b0eb5225711a9dacf09508e206a570d14eae663ddf3c2dd7.godot) — [versions/epsilon/project.godot](../../versions/epsilon/project.godot)
- [charlie_map_archive.py](../assets/05/058a7b7cba2ebbb594590d2a7f55640dc94d7cca4c9731f6afba21576930a53f.py) — [versions/epsilon/tools/charlie_map_archive.py](../../versions/epsilon/tools/charlie_map_archive.py)
- [charlie_map_pack_probe.gd](../assets/60/60e4d66dd2775e5605e9036796421d4d2ab832cd02b2afd2370219850777e88e.gd) — [versions/epsilon/tools/charlie_map_pack_probe.gd](../../versions/epsilon/tools/charlie_map_pack_probe.gd)

## Related documentation

- [Charlie on the forest map](../../versions/epsilon/art/previews/round-52-charlie-map/charlie-map-v3.mp4)
- [Map and live detail/debug controls](../../versions/epsilon/art/previews/round-52-charlie-map/review-desktop-detail-v3.png)
- [Controls, pending cream surface and evidence](../../versions/epsilon/art/previews/round-52-charlie-map/README.md)
- [Isolated resourcepack pixel verification](../../versions/epsilon/art/previews/round-52-charlie-map/pack-probe-v2.json)

## Archive record

139 source files, 108 distinct file contents. [Entry metadata](../entries/r24-19-charlie-map-integration-v1.json) · [Snapshot hashes and provenance](../index.json)
