# Apply one artwork outline to the entire snake

[Main changelog](../../CHANGELOG.md) · [History guide](../README.md) · [Previous change](r24-24-charlie-body-shadow-integration-notes.md) · [Next change](r24-26-charlie-natural-tail-motion-v1.md)

Complete the requested outline across Charlie’s head, flexible neck/body and rounded tail cap using one combined silhouette pass.

Status: review pending. Change date: 2026-11-29.

Files first archived on 2026-11-29. This page displays immutable snapshots; source links open working files.

## What changed

The first outline pass was incomplete: it treated the flexible body sides while retaining the head’s original painted border. The user clarified that the whole snake must receive the same treatment, including its head and tail. This change replaces the body-only ink calculation with a shader on a CanvasGroup containing both the head Sprite2D and complete flexible ribbon. Four adjacent native-alpha samples identify the exposed boundary; the same dark green ink covers crown, muzzle, jaw, neck, body and terminal tail cap.

The outline is drawn inside the assembled alpha silhouette. Covered head/body overlap does not create an internal ring. The shader retains alpha and recovers straight RGB from the premultiplied CanvasGroup buffer before applying contour pigment. Shadows and guides stay outside this group, and plain mode disables its outline. Source PNGs, head surface shader, tail profile, path and shadow materials are unchanged. Existing rig fields and transformations remain available to the workshop and integrated map.

Native comparisons use the current forest map at 48px cells. Old body-only treatment is shown left, complete-snake contour right. Nineteen poses cover six headings, both turn senses and short/long bodies, with additional focused 6x head/tail comparisons. At each of 32 headings, contour-on/off probes show head and tail-tip RGB changes. Combined totals are 28,553 changed RGB pixels, including 13,913 in the leading-head region and 676 near the terminal cap, with zero alpha changes and zero opaque-interior changes. Exact pause and runtime hash checks pass.

All 18 required Godot suites pass. The current map integration regression passes 226,887 checks across 495 poses and 204,435 triangles. Independent read-only review found no blocking implementation issue and requested clearer comparison framing, an undistorted montage and the current map test; these are addressed in retained v2 evidence. V1 sources/images remain preserved. Artistic approval, Web/phone acceptance, performance benchmarking and the deferred cream jaw/belly correction remain separate.

## Verification

PASS all 18 required Godot suites, native complete-silhouette probes/captures and current map integration regression. Every sampled heading has explicit head and tail-tip contour changes; alpha, opaque interiors, pause and runtime source hashes remain exact in native on/off checks. Native macOS Compatibility renderer on Apple M1 Pro. Independent review recommendations addressed. Artistic approval and Web/phone acceptance remain open. PASS history build and scoped factory gate: all 87 changed maintained file states covered; immutable hashes, media, generated pages and documentation links verified.

```sh
SINAPS_CHECK_REPORT_DIR=epsilon/art/previews/round-55-whole-snake-outline/engine-checks-v1 epsilon/tools/check_godot.sh > epsilon/art/previews/round-55-whole-snake-outline/engine-suite-v1.txt 2>&1
epsilon/tools/godot.sh --path epsilon --script res://tests/capture_whole_snake_outline.gd > epsilon/art/previews/round-55-whole-snake-outline/native-v1.txt 2>&1
epsilon/tools/godot.sh --path epsilon --script res://tests/capture_whole_snake_outline.gd -- --revision=v2 > epsilon/art/previews/round-55-whole-snake-outline/native-v2.txt 2>&1
epsilon/tools/godot.sh --headless --path epsilon --script res://art/previews/round-55-whole-snake-outline/map-integration-check.gd -- --revision=outline-v2 > epsilon/art/previews/round-55-whole-snake-outline/map-integration-v2.txt 2>&1
python3 history/tools/history.py build
python3 tools/factory.py verify --session charlie-whole-snake-outline-v2
```

## Images and artwork

### angle--45-before-after-3x-v1.png

![angle--45-before-after-3x-v1.png](../assets/8e/8e1168d74d991b61e4186655c6a198119115a5cc46d40af3d8eecb11f2f437fd.png)

Live source: [versions/epsilon/art/previews/round-55-whole-snake-outline/angle--45-before-after-3x-v1.png](../../versions/epsilon/art/previews/round-55-whole-snake-outline/angle--45-before-after-3x-v1.png) · [versions/epsilon/art/previews/round-55-whole-snake-outline/angle--45-before-after-3x-v2.png](../../versions/epsilon/art/previews/round-55-whole-snake-outline/angle--45-before-after-3x-v2.png)

### angle--90-before-after-3x-v1.png

![angle--90-before-after-3x-v1.png](../assets/7a/7aa14c1456da0e28e9b626f101c22784edd49c50f56dbbbe2346ce759dc3d817.png)

Live source: [versions/epsilon/art/previews/round-55-whole-snake-outline/angle--90-before-after-3x-v1.png](../../versions/epsilon/art/previews/round-55-whole-snake-outline/angle--90-before-after-3x-v1.png) · [versions/epsilon/art/previews/round-55-whole-snake-outline/angle--90-before-after-3x-v2.png](../../versions/epsilon/art/previews/round-55-whole-snake-outline/angle--90-before-after-3x-v2.png)

### angle-0-before-after-3x-v1.png

![angle-0-before-after-3x-v1.png](../assets/28/28a17368e41ed675b5300f73dd6a12122334aed2e7bd91cb607df76739bf2fa8.png)

Live source: [versions/epsilon/art/previews/round-55-whole-snake-outline/angle-0-before-after-3x-v1.png](../../versions/epsilon/art/previews/round-55-whole-snake-outline/angle-0-before-after-3x-v1.png) · [versions/epsilon/art/previews/round-55-whole-snake-outline/angle-0-before-after-3x-v2.png](../../versions/epsilon/art/previews/round-55-whole-snake-outline/angle-0-before-after-3x-v2.png)

### angle-180-before-after-3x-v1.png

![angle-180-before-after-3x-v1.png](../assets/12/12403cb48dcb4e1b1034d2aa73b96410b117b14fe9f49e8909854c72db714043.png)

Live source: [versions/epsilon/art/previews/round-55-whole-snake-outline/angle-180-before-after-3x-v1.png](../../versions/epsilon/art/previews/round-55-whole-snake-outline/angle-180-before-after-3x-v1.png) · [versions/epsilon/art/previews/round-55-whole-snake-outline/angle-180-before-after-3x-v2.png](../../versions/epsilon/art/previews/round-55-whole-snake-outline/angle-180-before-after-3x-v2.png)

### angle-45-before-after-3x-v1.png

![angle-45-before-after-3x-v1.png](../assets/51/516b585c3c59e2f419c53a312445839db6cea501d9790aa5c55647012dd6a220.png)

Live source: [versions/epsilon/art/previews/round-55-whole-snake-outline/angle-45-before-after-3x-v1.png](../../versions/epsilon/art/previews/round-55-whole-snake-outline/angle-45-before-after-3x-v1.png) · [versions/epsilon/art/previews/round-55-whole-snake-outline/angle-45-before-after-3x-v2.png](../../versions/epsilon/art/previews/round-55-whole-snake-outline/angle-45-before-after-3x-v2.png)

### angle-90-before-after-3x-v1.png

![angle-90-before-after-3x-v1.png](../assets/53/539030292ba0c50af3e5cc4518a94193267af00e474c146511cc8516a3ed745d.png)

Live source: [versions/epsilon/art/previews/round-55-whole-snake-outline/angle-90-before-after-3x-v1.png](../../versions/epsilon/art/previews/round-55-whole-snake-outline/angle-90-before-after-3x-v1.png) · [versions/epsilon/art/previews/round-55-whole-snake-outline/angle-90-before-after-3x-v2.png](../../versions/epsilon/art/previews/round-55-whole-snake-outline/angle-90-before-after-3x-v2.png)

### artwork-detail-5x-v1.png

![artwork-detail-5x-v1.png](../assets/19/196640fb92b510f4dd92378d0c83e0ab6081173ef6976aca77a22fdc0d26d94b.png)

Live source: [versions/epsilon/art/previews/round-55-whole-snake-outline/artwork-detail-5x-v1.png](../../versions/epsilon/art/previews/round-55-whole-snake-outline/artwork-detail-5x-v1.png) · [versions/epsilon/art/previews/round-55-whole-snake-outline/artwork-detail-5x-v2.png](../../versions/epsilon/art/previews/round-55-whole-snake-outline/artwork-detail-5x-v2.png)

### head-before-after-6x-v2.png

![head-before-after-6x-v2.png](../assets/15/1512c5de323b1be3ddec7cf2c220a1ec7d7f4793e2d9007bbdbca8b543f56c61.png)

Live source: [versions/epsilon/art/previews/round-55-whole-snake-outline/head-before-after-6x-v2.png](../../versions/epsilon/art/previews/round-55-whole-snake-outline/head-before-after-6x-v2.png)

### head-contours-32-views-v1.png

![head-contours-32-views-v1.png](../assets/b7/b7348e9807fbec2e35056210dc6dc1bdb35a5614daff9e1f8aec6d44682db8cf.png)

Live source: [versions/epsilon/art/previews/round-55-whole-snake-outline/head-contours-32-views-v1.png](../../versions/epsilon/art/previews/round-55-whole-snake-outline/head-contours-32-views-v1.png)

### head-contours-32-views-v2.png

![head-contours-32-views-v2.png](../assets/69/697b8d1cc471b67c65edd90e9729ca36d8936934a5c88619b57b9f2aa1448e5b.png)

Live source: [versions/epsilon/art/previews/round-55-whole-snake-outline/head-contours-32-views-v2.png](../../versions/epsilon/art/previews/round-55-whole-snake-outline/head-contours-32-views-v2.png)

### length-1-before-after-3x-v1.png

![length-1-before-after-3x-v1.png](../assets/61/61d3aa2390b8234c8f017e0fe7e5b3bd2777f4cf9d9c60d8163cf0743b6103c5.png)

Live source: [versions/epsilon/art/previews/round-55-whole-snake-outline/length-1-before-after-3x-v1.png](../../versions/epsilon/art/previews/round-55-whole-snake-outline/length-1-before-after-3x-v1.png) · [versions/epsilon/art/previews/round-55-whole-snake-outline/length-1-before-after-3x-v2.png](../../versions/epsilon/art/previews/round-55-whole-snake-outline/length-1-before-after-3x-v2.png)

### length-10-before-after-3x-v1.png

![length-10-before-after-3x-v1.png](../assets/ac/ace01ce858295caf3003cc77e0f095e07229d683293996bc6c55fcacef892b56.png)

Live source: [versions/epsilon/art/previews/round-55-whole-snake-outline/length-10-before-after-3x-v1.png](../../versions/epsilon/art/previews/round-55-whole-snake-outline/length-10-before-after-3x-v1.png) · [versions/epsilon/art/previews/round-55-whole-snake-outline/length-10-before-after-3x-v2.png](../../versions/epsilon/art/previews/round-55-whole-snake-outline/length-10-before-after-3x-v2.png)

### length-2-before-after-3x-v1.png

![length-2-before-after-3x-v1.png](../assets/2a/2a731c373357fc0a22b1c71bc066fa8ce531265b0bee8a80a05c86baabf4647c.png)

Live source: [versions/epsilon/art/previews/round-55-whole-snake-outline/length-2-before-after-3x-v1.png](../../versions/epsilon/art/previews/round-55-whole-snake-outline/length-2-before-after-3x-v1.png) · [versions/epsilon/art/previews/round-55-whole-snake-outline/length-2-before-after-3x-v2.png](../../versions/epsilon/art/previews/round-55-whole-snake-outline/length-2-before-after-3x-v2.png)

### map-after-v1.png

![map-after-v1.png](../assets/cd/cd7662e75cd265a0d85a8302f5d1db8ac8eaeec5bf3d8b4904094e4f5d9415ca.png)

Live source: [versions/epsilon/art/previews/round-55-whole-snake-outline/map-after-v1.png](../../versions/epsilon/art/previews/round-55-whole-snake-outline/map-after-v1.png) · [versions/epsilon/art/previews/round-55-whole-snake-outline/map-after-v2.png](../../versions/epsilon/art/previews/round-55-whole-snake-outline/map-after-v2.png)

### map-before-v1.png

![map-before-v1.png](../assets/7d/7dcdb18c1f7a2b0375fcb73532a0bf6849505914e7e8448f7fd8f411f6dcc4e8.png)

Live source: [versions/epsilon/art/previews/round-55-whole-snake-outline/map-before-v1.png](../../versions/epsilon/art/previews/round-55-whole-snake-outline/map-before-v1.png) · [versions/epsilon/art/previews/round-55-whole-snake-outline/map-before-v2.png](../../versions/epsilon/art/previews/round-55-whole-snake-outline/map-before-v2.png)

### tail-before-after-6x-v2.png

![tail-before-after-6x-v2.png](../assets/66/66609b2dc35d205bed8c33a45fdc1643501856e98e6d074bccdb1cc13606b7be.png)

Live source: [versions/epsilon/art/previews/round-55-whole-snake-outline/tail-before-after-6x-v2.png](../../versions/epsilon/art/previews/round-55-whole-snake-outline/tail-before-after-6x-v2.png)

### tail-caps-32-headings-v1.png

![tail-caps-32-headings-v1.png](../assets/06/06b288923e61628efc1ebbeca0b99f5424cbfba44c2163f7c76407cbdcd2cf6b.png)

Live source: [versions/epsilon/art/previews/round-55-whole-snake-outline/tail-caps-32-headings-v1.png](../../versions/epsilon/art/previews/round-55-whole-snake-outline/tail-caps-32-headings-v1.png) · [versions/epsilon/art/previews/round-55-whole-snake-outline/tail-caps-32-headings-v2.png](../../versions/epsilon/art/previews/round-55-whole-snake-outline/tail-caps-32-headings-v2.png)

### turn-0-0-before-after-3x-v1.png

![turn-0-0-before-after-3x-v1.png](../assets/c1/c1cb9cae20cbd5f217ad7d4b26f8c6a1cdcc527c746eef40deae0bcb4eafea78.png)

Live source: [versions/epsilon/art/previews/round-55-whole-snake-outline/turn-0-0-before-after-3x-v1.png](../../versions/epsilon/art/previews/round-55-whole-snake-outline/turn-0-0-before-after-3x-v1.png) · [versions/epsilon/art/previews/round-55-whole-snake-outline/turn-0-0-before-after-3x-v2.png](../../versions/epsilon/art/previews/round-55-whole-snake-outline/turn-0-0-before-after-3x-v2.png)

### turn-0-1-before-after-3x-v1.png

![turn-0-1-before-after-3x-v1.png](../assets/57/57b06a7b2485a4a1de44d78002ed2bd9a6add4e6fbac9112e7265390455919d6.png)

Live source: [versions/epsilon/art/previews/round-55-whole-snake-outline/turn-0-1-before-after-3x-v1.png](../../versions/epsilon/art/previews/round-55-whole-snake-outline/turn-0-1-before-after-3x-v1.png) · [versions/epsilon/art/previews/round-55-whole-snake-outline/turn-0-1-before-after-3x-v2.png](../../versions/epsilon/art/previews/round-55-whole-snake-outline/turn-0-1-before-after-3x-v2.png)

### turn-0-2-before-after-3x-v1.png

![turn-0-2-before-after-3x-v1.png](../assets/8b/8bbc13732fefd8c65d788e388a17dd5914ffbb7ce0bf43d0752189a2b10f8816.png)

Live source: [versions/epsilon/art/previews/round-55-whole-snake-outline/turn-0-2-before-after-3x-v1.png](../../versions/epsilon/art/previews/round-55-whole-snake-outline/turn-0-2-before-after-3x-v1.png) · [versions/epsilon/art/previews/round-55-whole-snake-outline/turn-0-2-before-after-3x-v2.png](../../versions/epsilon/art/previews/round-55-whole-snake-outline/turn-0-2-before-after-3x-v2.png)

### turn-0-3-before-after-3x-v1.png

![turn-0-3-before-after-3x-v1.png](../assets/dd/ddf969ecbc6434ebdd7090f06f171848c173628d78b363faf71b3d925ed7669b.png)

Live source: [versions/epsilon/art/previews/round-55-whole-snake-outline/turn-0-3-before-after-3x-v1.png](../../versions/epsilon/art/previews/round-55-whole-snake-outline/turn-0-3-before-after-3x-v1.png) · [versions/epsilon/art/previews/round-55-whole-snake-outline/turn-0-3-before-after-3x-v2.png](../../versions/epsilon/art/previews/round-55-whole-snake-outline/turn-0-3-before-after-3x-v2.png)

### turn-0-4-before-after-3x-v1.png

![turn-0-4-before-after-3x-v1.png](../assets/32/3290bc307f27e3b68d4fd52919c372dc793d29d159d3241de71e431e72800d6c.png)

Live source: [versions/epsilon/art/previews/round-55-whole-snake-outline/turn-0-4-before-after-3x-v1.png](../../versions/epsilon/art/previews/round-55-whole-snake-outline/turn-0-4-before-after-3x-v1.png) · [versions/epsilon/art/previews/round-55-whole-snake-outline/turn-0-4-before-after-3x-v2.png](../../versions/epsilon/art/previews/round-55-whole-snake-outline/turn-0-4-before-after-3x-v2.png)

### turn-1-0-before-after-3x-v1.png

![turn-1-0-before-after-3x-v1.png](../assets/6d/6d935e4015cfca4a8025148f4293f41f19e236b5c3b307f952056517b0a4af87.png)

Live source: [versions/epsilon/art/previews/round-55-whole-snake-outline/turn-1-0-before-after-3x-v1.png](../../versions/epsilon/art/previews/round-55-whole-snake-outline/turn-1-0-before-after-3x-v1.png) · [versions/epsilon/art/previews/round-55-whole-snake-outline/turn-1-0-before-after-3x-v2.png](../../versions/epsilon/art/previews/round-55-whole-snake-outline/turn-1-0-before-after-3x-v2.png)

### turn-1-1-before-after-3x-v1.png

![turn-1-1-before-after-3x-v1.png](../assets/56/561de93d51cc9fe9ecabf0f842f36988589005094894bb6b0ca1b53866554b8f.png)

Live source: [versions/epsilon/art/previews/round-55-whole-snake-outline/turn-1-1-before-after-3x-v1.png](../../versions/epsilon/art/previews/round-55-whole-snake-outline/turn-1-1-before-after-3x-v1.png) · [versions/epsilon/art/previews/round-55-whole-snake-outline/turn-1-1-before-after-3x-v2.png](../../versions/epsilon/art/previews/round-55-whole-snake-outline/turn-1-1-before-after-3x-v2.png)

### turn-1-2-before-after-3x-v1.png

![turn-1-2-before-after-3x-v1.png](../assets/aa/aaf8dbf6df82c005402d7ad633160f82c81f05c0eb03278319c582da72cdbc25.png)

Live source: [versions/epsilon/art/previews/round-55-whole-snake-outline/turn-1-2-before-after-3x-v1.png](../../versions/epsilon/art/previews/round-55-whole-snake-outline/turn-1-2-before-after-3x-v1.png) · [versions/epsilon/art/previews/round-55-whole-snake-outline/turn-1-2-before-after-3x-v2.png](../../versions/epsilon/art/previews/round-55-whole-snake-outline/turn-1-2-before-after-3x-v2.png)

### turn-1-3-before-after-3x-v1.png

![turn-1-3-before-after-3x-v1.png](../assets/28/28e9804295c262551cb52a069feaba5bf5b558e4544e1c7c7cd34c64cda3f392.png)

Live source: [versions/epsilon/art/previews/round-55-whole-snake-outline/turn-1-3-before-after-3x-v1.png](../../versions/epsilon/art/previews/round-55-whole-snake-outline/turn-1-3-before-after-3x-v1.png) · [versions/epsilon/art/previews/round-55-whole-snake-outline/turn-1-3-before-after-3x-v2.png](../../versions/epsilon/art/previews/round-55-whole-snake-outline/turn-1-3-before-after-3x-v2.png)

### turn-1-4-before-after-3x-v1.png

![turn-1-4-before-after-3x-v1.png](../assets/10/10f0a6c3a00137d27d90b788707cb8319478f06640cd8fba39f12f1edfc7b1e2.png)

Live source: [versions/epsilon/art/previews/round-55-whole-snake-outline/turn-1-4-before-after-3x-v1.png](../../versions/epsilon/art/previews/round-55-whole-snake-outline/turn-1-4-before-after-3x-v1.png) · [versions/epsilon/art/previews/round-55-whole-snake-outline/turn-1-4-before-after-3x-v2.png](../../versions/epsilon/art/previews/round-55-whole-snake-outline/turn-1-4-before-after-3x-v2.png)

## Sources, prompts and reports

- [ART-DIRECTION.md](../assets/32/32b2090085c32783c982b0a15065a097966ad1711274119166acc79e7ad49e39.md.txt) — [versions/epsilon/ART-DIRECTION.md](../../versions/epsilon/ART-DIRECTION.md)
- [COORDINATION.md](../assets/73/739f9c35a6d9f009904423afe8402ce5370eff7726b3214ab524d2bbec33ce9b.md.txt) — [versions/epsilon/COORDINATION.md](../../versions/epsilon/COORDINATION.md)
- [PLAN.md](../assets/d9/d98b292c26a3c49dd255a0e92e06c7ab35f188cabf12d25aaf7239a633404547.md.txt) — [versions/epsilon/PLAN.md](../../versions/epsilon/PLAN.md)
- [README.md](../assets/d9/d9774232994d052adf636f4ed71611a495dfa00139bceb1791b628487cea0046.md.txt) — [versions/epsilon/art/previews/round-55-whole-snake-outline/README.md](../../versions/epsilon/art/previews/round-55-whole-snake-outline/README.md)
- [baseline-body-outline-v1.gdshader](../assets/10/10f0a615f4736dd6a2a15c8e5221f8d718ad3379c18676720a5a29fdbbd4a5d4.gdshader) — [versions/epsilon/art/previews/round-55-whole-snake-outline/baseline-body-outline-v1.gdshader](../../versions/epsilon/art/previews/round-55-whole-snake-outline/baseline-body-outline-v1.gdshader)
- [capture-trial-v1.gd](../assets/7b/7b46b8f2c2c8e2e105cf898d2d6b2cdd33e145be269ec6a016af4d4273e7f87b.gd) — [versions/epsilon/art/previews/round-55-whole-snake-outline/capture-trial-v1.gd](../../versions/epsilon/art/previews/round-55-whole-snake-outline/capture-trial-v1.gd)
- [test_arena_motion_path.txt](../assets/70/7063f4bc43df12cb0f762f668ff33548f6802693dd6b071a2df3808db74739ea.txt) — [versions/epsilon/art/previews/round-55-whole-snake-outline/engine-checks-v1/test_arena_motion_path.txt](../../versions/epsilon/art/previews/round-55-whole-snake-outline/engine-checks-v1/test_arena_motion_path.txt)
- [test_arena_motion_review.txt](../assets/c1/c1d4ce5f83d3f80f4fb37e5819e1d50e34893a5cf87bbaa7fb3e323141750346.txt) — [versions/epsilon/art/previews/round-55-whole-snake-outline/engine-checks-v1/test_arena_motion_review.txt](../../versions/epsilon/art/previews/round-55-whole-snake-outline/engine-checks-v1/test_arena_motion_review.txt)
- [test_arena_review.txt](../assets/bd/bd8c1d13a4991fa9b9543f963c21b6b6c61d4f110cd3d59ed67917224899134b.txt) — [versions/epsilon/art/previews/round-55-whole-snake-outline/engine-checks-v1/test_arena_review.txt](../../versions/epsilon/art/previews/round-55-whole-snake-outline/engine-checks-v1/test_arena_review.txt)
- [test_arena_review_v2.txt](../assets/77/77a9c441c160fe8afdfa911a60f3be7608d7d79f600825618dac4153698f4561.txt) — [versions/epsilon/art/previews/round-55-whole-snake-outline/engine-checks-v1/test_arena_review_v2.txt](../../versions/epsilon/art/previews/round-55-whole-snake-outline/engine-checks-v1/test_arena_review_v2.txt)
- [test_arena_review_v3.txt](../assets/0d/0db4a135d01dfe38ed79ea68f4a683c857a3c1d6fa73494d160e07ec0db0d312.txt) — [versions/epsilon/art/previews/round-55-whole-snake-outline/engine-checks-v1/test_arena_review_v3.txt](../../versions/epsilon/art/previews/round-55-whole-snake-outline/engine-checks-v1/test_arena_review_v3.txt)
- [test_arena_review_v4.txt](../assets/3b/3b0efada26a2a7120f47f244f679fa1c6b97103fc8051935a72833dda8c4b150.txt) — [versions/epsilon/art/previews/round-55-whole-snake-outline/engine-checks-v1/test_arena_review_v4.txt](../../versions/epsilon/art/previews/round-55-whole-snake-outline/engine-checks-v1/test_arena_review_v4.txt)
- [test_coordinated_head.txt](../assets/8d/8d030a0f912bc8f0d79f84190a773f8edec26eef22b60f9e163deec874ad049c.txt) — [versions/epsilon/art/previews/round-55-whole-snake-outline/engine-checks-v1/test_coordinated_head.txt](../../versions/epsilon/art/previews/round-55-whole-snake-outline/engine-checks-v1/test_coordinated_head.txt)
- [test_coordination.txt](../assets/c0/c03e07daec42f5705348a582ddb8b2e1f72c0a14c8cbd5b5712aff4fec8e4ebf.txt) — [versions/epsilon/art/previews/round-55-whole-snake-outline/engine-checks-v1/test_coordination.txt](../../versions/epsilon/art/previews/round-55-whole-snake-outline/engine-checks-v1/test_coordination.txt)
- [test_directional_review.txt](../assets/15/1585a6e86d18bcc3a8af8e55cfc3eadf9c59a5d917d3237f740fae6afb93db61.txt) — [versions/epsilon/art/previews/round-55-whole-snake-outline/engine-checks-v1/test_directional_review.txt](../../versions/epsilon/art/previews/round-55-whole-snake-outline/engine-checks-v1/test_directional_review.txt)
- [test_food_library.txt](../assets/f9/f9d4935109812d6297e01c6b05d309b988be0d8e163435b8e43d7849864f7b76.txt) — [versions/epsilon/art/previews/round-55-whole-snake-outline/engine-checks-v1/test_food_library.txt](../../versions/epsilon/art/previews/round-55-whole-snake-outline/engine-checks-v1/test_food_library.txt)
- [test_neck_shoulder.txt](../assets/11/11cab916ef3d8c8fa50b6d052d4e218f50026fb37ea125fadf87cbb753b80f8f.txt) — [versions/epsilon/art/previews/round-55-whole-snake-outline/engine-checks-v1/test_neck_shoulder.txt](../../versions/epsilon/art/previews/round-55-whole-snake-outline/engine-checks-v1/test_neck_shoulder.txt)
- [test_reference_scene.txt](../assets/d0/d0c940fa131dbda3066ecc4ddb33053e8257d5acde01b0e8806450783e2eae78.txt) — [versions/epsilon/art/previews/round-55-whole-snake-outline/engine-checks-v1/test_reference_scene.txt](../../versions/epsilon/art/previews/round-55-whole-snake-outline/engine-checks-v1/test_reference_scene.txt)
- [test_snake_approved_head.txt](../assets/90/90a71362fc289ce0bdac04b5baa9b6bc15801336ffad3695765afa3ea344f089.txt) — [versions/epsilon/art/previews/round-55-whole-snake-outline/engine-checks-v1/test_snake_approved_head.txt](../../versions/epsilon/art/previews/round-55-whole-snake-outline/engine-checks-v1/test_snake_approved_head.txt)
- [test_snake_motion_path.txt](../assets/d6/d66b9f32667ae2053c897c957947c7736cc612f2982a303d9b4c46f37412abea.txt) — [versions/epsilon/art/previews/round-55-whole-snake-outline/engine-checks-v1/test_snake_motion_path.txt](../../versions/epsilon/art/previews/round-55-whole-snake-outline/engine-checks-v1/test_snake_motion_path.txt)
- [test_snake_rig.txt](../assets/f4/f4a09f0d143fb02e78b7b42eb595d43fd321e423242c8c9795625fe214461eea.txt) — [versions/epsilon/art/previews/round-55-whole-snake-outline/engine-checks-v1/test_snake_rig.txt](../../versions/epsilon/art/previews/round-55-whole-snake-outline/engine-checks-v1/test_snake_rig.txt)
- [test_snake_skin_cloth.txt](../assets/4e/4e6b7496bcf59744711e36b351ec7b1fc7a1d6d4d90f2a639e1edc9c48bec842.txt) — [versions/epsilon/art/previews/round-55-whole-snake-outline/engine-checks-v1/test_snake_skin_cloth.txt](../../versions/epsilon/art/previews/round-55-whole-snake-outline/engine-checks-v1/test_snake_skin_cloth.txt)
- [test_sprite_lab.txt](../assets/b3/b3d9b9367a2658124d52ea63d8d9ce1f64565fbda3d1ecfda359108d18039082.txt) — [versions/epsilon/art/previews/round-55-whole-snake-outline/engine-checks-v1/test_sprite_lab.txt](../../versions/epsilon/art/previews/round-55-whole-snake-outline/engine-checks-v1/test_sprite_lab.txt)
- [test_web_review.txt](../assets/b1/b10e8be19090f63207471f1233daedb39007370b186c0a1d54ddc4820a8d78c9.txt) — [versions/epsilon/art/previews/round-55-whole-snake-outline/engine-checks-v1/test_web_review.txt](../../versions/epsilon/art/previews/round-55-whole-snake-outline/engine-checks-v1/test_web_review.txt)
- [engine-suite-v1.txt](../assets/1b/1b5807c4deb69df2026928ffa7d98498bc273ecc613040079f88e0f7fea2a10b.txt) — [versions/epsilon/art/previews/round-55-whole-snake-outline/engine-suite-v1.txt](../../versions/epsilon/art/previews/round-55-whole-snake-outline/engine-suite-v1.txt)
- [independent-review-v2.txt](../assets/84/846048f28c79992dcab1510a5f3635ca6defd75aea1c82eba088fddd2841c460.txt) — [versions/epsilon/art/previews/round-55-whole-snake-outline/independent-review-v2.txt](../../versions/epsilon/art/previews/round-55-whole-snake-outline/independent-review-v2.txt)
- [map-integration-check.gd](../assets/91/91f67d3b12e1ca4ddc27005b6b6430103757ffdd9e42ecd16972e8208f9f827a.gd) — [versions/epsilon/art/previews/round-55-whole-snake-outline/map-integration-check.gd](../../versions/epsilon/art/previews/round-55-whole-snake-outline/map-integration-check.gd)
- [map-integration-v2.txt](../assets/f9/f9fc69629d8aaeacc6397373a44288bc69972001b1a74a6bc07d1caf5e3a8ada.txt) — [versions/epsilon/art/previews/round-55-whole-snake-outline/map-integration-v2.txt](../../versions/epsilon/art/previews/round-55-whole-snake-outline/map-integration-v2.txt)
- [native-v1.json](../assets/fb/fbfaae3cd657924fc7ec7caea15d260a72e29cafd19dca84ac8b3b2a1a3b974d.json) — [versions/epsilon/art/previews/round-55-whole-snake-outline/native-v1.json](../../versions/epsilon/art/previews/round-55-whole-snake-outline/native-v1.json) · [versions/epsilon/art/previews/round-55-whole-snake-outline/native-v2.json](../../versions/epsilon/art/previews/round-55-whole-snake-outline/native-v2.json)
- [native-v1.txt](../assets/0d/0d216f82160a4ef1fdcd4aa6d904bc54f4d77d4674971ecdbe01215ce4416d64.txt) — [versions/epsilon/art/previews/round-55-whole-snake-outline/native-v1.txt](../../versions/epsilon/art/previews/round-55-whole-snake-outline/native-v1.txt)
- [native-v2.txt](../assets/94/9455b9aa538adb12079afd0fa8bea23f681bda504f7dccbdae65034cb7da7636.txt) — [versions/epsilon/art/previews/round-55-whole-snake-outline/native-v2.txt](../../versions/epsilon/art/previews/round-55-whole-snake-outline/native-v2.txt)
- [review-checks-outline-v2.json](../assets/f5/f51a8b875ba09efebba63022eb832bb976dcccf27c7acdea6a80183e0e751b95.json) — [versions/epsilon/art/previews/round-55-whole-snake-outline/review-checks-outline-v2.json](../../versions/epsilon/art/previews/round-55-whole-snake-outline/review-checks-outline-v2.json)
- [head_led_rig.gd](../assets/10/10ab9cfec502bb84b9f5e102b3f9ac4c0579eb851bce3245b0db9aad1d9dac10.gd) — [versions/epsilon/presentation/charlie2d/head_led_rig.gd](../../versions/epsilon/presentation/charlie2d/head_led_rig.gd)
- [head_led_skin.gdshader](../assets/a8/a8a9d3b8e44d323cf4accc2b970c4976b4f6c6030dd6737295be4d6c7fc38e9c.gdshader) — [versions/epsilon/presentation/charlie2d/head_led_skin.gdshader](../../versions/epsilon/presentation/charlie2d/head_led_skin.gdshader)
- [whole_snake_outline.gdshader](../assets/ea/ea1f730e2b413d017ff65e6c41f719ef05d67389a7c024371a39fe186ddec139.gdshader) — [versions/epsilon/presentation/charlie2d/whole_snake_outline.gdshader](../../versions/epsilon/presentation/charlie2d/whole_snake_outline.gdshader)
- [capture_whole_snake_outline.gd](../assets/25/25fb136235896627a17698d48ba521be94b179650c6fc6ef428c9123cb0ada41.gd) — [versions/epsilon/tests/capture_whole_snake_outline.gd](../../versions/epsilon/tests/capture_whole_snake_outline.gd)

## Related documentation

- [Previous body-only contour](r24-23-charlie-artwork-outline-v1.md)

## Archive record

87 source files, 63 distinct file contents. [Entry metadata](../entries/r24-25-whole-snake-outline-v2.json) · [Snapshot hashes and provenance](../index.json)
