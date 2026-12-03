# Restore Charlie’s artwork contour on the flexible body

[Main changelog](../../CHANGELOG.md) · [History guide](../README.md) · [Previous change](r24-22-charlie-shadow-style-navigation.md) · [Next change](r24-24-charlie-body-shadow-v1.md)

Add a continuous native-pixel dark green border to Charlie’s body and flexible neck, following the first gameplay artwork.

Status: review pending. Change date: 2026-11-29.

Files first archived on 2026-11-29. This page displays immutable snapshots; source links open working files.

## What changed

The existing body shader only darkened a narrow proportional rim, leaving the integrated snake without the dark silhouette ink visible in the reference. The material now applies a one-native-pixel dark green contour inside both ribbon edges, measured using screen-space UV derivatives. It retains scale pigment, cream sampling and volume shading. The original head shader and bitmap artwork are unchanged.

The contour follows the current live tail geometry without editing its profile, rig, path, shadows or food. Native comparisons use the approved forest map at 48px cells. Paired images show previous above and corrected below. Exact runtime hashes identify the concurrent tail state used for evidence. The first capture’s pause assertion failed because its shadow-only alpha probe was not restored before normal refresh; the retained second capture corrects the test setup and passes.

Native evidence contains 19 paired states: six headings, five samples in each turn sense and one/two/ten-cell examples. A separate 32-heading actor comparison records zero silhouette-alpha differences and 11,571 changed RGB pixels. Pause freezes exact native pixels. All 18 required Godot suites pass. Inspection shows a clearer dark body/cream border; final artistic approval, the deferred jaw/belly surface correction and Web/phone acceptance remain open.

## Verification

PASS all 18 required Godot suites. Native v1 produced retained material comparisons but failed the pause check due to capture-only shadow state; corrected v2 passes 19 paired comparisons, 32 headings with zero alpha differences, changed contour RGB, exact pause and stable runtime hashes. Native macOS Compatibility renderer on Apple M1 Pro. Artistic approval and Web/phone acceptance remain open. PASS history build and scoped factory gate: all 74 changed maintained file states covered; immutable hashes, media, generated documents and documentation links verified. The initial gate waited for concurrent tail/shadow review documents, then passed once those documents were present.

```sh
SINAPS_CHECK_REPORT_DIR=epsilon/art/previews/round-54-charlie-outline/engine-checks-v1 epsilon/tools/check_godot.sh > epsilon/art/previews/round-54-charlie-outline/engine-suite-v1.txt 2>&1
epsilon/tools/godot.sh --path epsilon --script res://tests/capture_charlie_outline.gd > epsilon/art/previews/round-54-charlie-outline/native-v1.txt 2>&1
epsilon/tools/godot.sh --path epsilon --script res://tests/capture_charlie_outline.gd -- --revision=v2 > epsilon/art/previews/round-54-charlie-outline/native-v2.txt 2>&1
python3 history/tools/history.py build
python3 tools/factory.py verify --session charlie-artwork-outline-v1
```

## Images and artwork

### angle--45-before-after-4x-v1.png

![angle--45-before-after-4x-v1.png](../assets/4a/4a11eedcb74d435ad4de6270e74d2aa2df364db825e7c627b2134c89bb9cd8fb.png)

Live source: [versions/epsilon/art/previews/round-54-charlie-outline/angle--45-before-after-4x-v1.png](../../versions/epsilon/art/previews/round-54-charlie-outline/angle--45-before-after-4x-v1.png) · [versions/epsilon/art/previews/round-54-charlie-outline/angle--45-before-after-4x-v2.png](../../versions/epsilon/art/previews/round-54-charlie-outline/angle--45-before-after-4x-v2.png)

### angle--90-before-after-4x-v1.png

![angle--90-before-after-4x-v1.png](../assets/7c/7c073555191c2634b75158252f0fbaaf86b9f1c591c03945fce8439edd2cb638.png)

Live source: [versions/epsilon/art/previews/round-54-charlie-outline/angle--90-before-after-4x-v1.png](../../versions/epsilon/art/previews/round-54-charlie-outline/angle--90-before-after-4x-v1.png) · [versions/epsilon/art/previews/round-54-charlie-outline/angle--90-before-after-4x-v2.png](../../versions/epsilon/art/previews/round-54-charlie-outline/angle--90-before-after-4x-v2.png)

### angle-0-before-after-4x-v1.png

![angle-0-before-after-4x-v1.png](../assets/88/8800666748d61b178d796254ef3d855b12a18cb7bdc02baff0bd860ecd2ced25.png)

Live source: [versions/epsilon/art/previews/round-54-charlie-outline/angle-0-before-after-4x-v1.png](../../versions/epsilon/art/previews/round-54-charlie-outline/angle-0-before-after-4x-v1.png) · [versions/epsilon/art/previews/round-54-charlie-outline/angle-0-before-after-4x-v2.png](../../versions/epsilon/art/previews/round-54-charlie-outline/angle-0-before-after-4x-v2.png)

### angle-180-before-after-4x-v1.png

![angle-180-before-after-4x-v1.png](../assets/c7/c791403723b4009977622346a13561756fe1325d54936faccdf1985e7bdcd721.png)

Live source: [versions/epsilon/art/previews/round-54-charlie-outline/angle-180-before-after-4x-v1.png](../../versions/epsilon/art/previews/round-54-charlie-outline/angle-180-before-after-4x-v1.png) · [versions/epsilon/art/previews/round-54-charlie-outline/angle-180-before-after-4x-v2.png](../../versions/epsilon/art/previews/round-54-charlie-outline/angle-180-before-after-4x-v2.png)

### angle-45-before-after-4x-v1.png

![angle-45-before-after-4x-v1.png](../assets/8c/8cf5a4cef4bbe7c3d8ace0bcc209894b29003603bbb36ab3e04a97f140cee7a1.png)

Live source: [versions/epsilon/art/previews/round-54-charlie-outline/angle-45-before-after-4x-v1.png](../../versions/epsilon/art/previews/round-54-charlie-outline/angle-45-before-after-4x-v1.png) · [versions/epsilon/art/previews/round-54-charlie-outline/angle-45-before-after-4x-v2.png](../../versions/epsilon/art/previews/round-54-charlie-outline/angle-45-before-after-4x-v2.png)

### angle-90-before-after-4x-v1.png

![angle-90-before-after-4x-v1.png](../assets/16/1608f38a69fd57a4cdcfb3ed3e1ee3b5fd88d7045a22cc9dc3634c9a0dd22ef7.png)

Live source: [versions/epsilon/art/previews/round-54-charlie-outline/angle-90-before-after-4x-v1.png](../../versions/epsilon/art/previews/round-54-charlie-outline/angle-90-before-after-4x-v1.png) · [versions/epsilon/art/previews/round-54-charlie-outline/angle-90-before-after-4x-v2.png](../../versions/epsilon/art/previews/round-54-charlie-outline/angle-90-before-after-4x-v2.png)

### artwork-detail-5x-v1.png

![artwork-detail-5x-v1.png](../assets/19/196640fb92b510f4dd92378d0c83e0ab6081173ef6976aca77a22fdc0d26d94b.png)

Live source: [versions/epsilon/art/previews/round-54-charlie-outline/artwork-detail-5x-v1.png](../../versions/epsilon/art/previews/round-54-charlie-outline/artwork-detail-5x-v1.png) · [versions/epsilon/art/previews/round-54-charlie-outline/artwork-detail-5x-v2.png](../../versions/epsilon/art/previews/round-54-charlie-outline/artwork-detail-5x-v2.png)

### length-1-before-after-4x-v1.png

![length-1-before-after-4x-v1.png](../assets/cc/cc1e1660247f867658b2c0a9c614b14478eb2f4d7c77820e00ce559a4d2f73a7.png)

Live source: [versions/epsilon/art/previews/round-54-charlie-outline/length-1-before-after-4x-v1.png](../../versions/epsilon/art/previews/round-54-charlie-outline/length-1-before-after-4x-v1.png) · [versions/epsilon/art/previews/round-54-charlie-outline/length-1-before-after-4x-v2.png](../../versions/epsilon/art/previews/round-54-charlie-outline/length-1-before-after-4x-v2.png)

### length-10-before-after-4x-v1.png

![length-10-before-after-4x-v1.png](../assets/8a/8a0133f66aecb13d06f7890f02c844ce3178c2505814fd84c7a75edc7fcb1756.png)

Live source: [versions/epsilon/art/previews/round-54-charlie-outline/length-10-before-after-4x-v1.png](../../versions/epsilon/art/previews/round-54-charlie-outline/length-10-before-after-4x-v1.png) · [versions/epsilon/art/previews/round-54-charlie-outline/length-10-before-after-4x-v2.png](../../versions/epsilon/art/previews/round-54-charlie-outline/length-10-before-after-4x-v2.png)

### length-2-before-after-4x-v1.png

![length-2-before-after-4x-v1.png](../assets/f5/f50967a36d427df190c63275dc34fdb9fcd75c4f34829ec68264868687fab570.png)

Live source: [versions/epsilon/art/previews/round-54-charlie-outline/length-2-before-after-4x-v1.png](../../versions/epsilon/art/previews/round-54-charlie-outline/length-2-before-after-4x-v1.png) · [versions/epsilon/art/previews/round-54-charlie-outline/length-2-before-after-4x-v2.png](../../versions/epsilon/art/previews/round-54-charlie-outline/length-2-before-after-4x-v2.png)

### map-after-v1.png

![map-after-v1.png](../assets/23/23e70aea1a3aaff7492f2751b4182bd28827689c5009d5aba2cb4244fec8a251.png)

Live source: [versions/epsilon/art/previews/round-54-charlie-outline/map-after-v1.png](../../versions/epsilon/art/previews/round-54-charlie-outline/map-after-v1.png) · [versions/epsilon/art/previews/round-54-charlie-outline/map-after-v2.png](../../versions/epsilon/art/previews/round-54-charlie-outline/map-after-v2.png)

### map-before-v1.png

![map-before-v1.png](../assets/70/70e1be3b8a92391b31944302e71e255da49a750b5fbd091d5d8c1d4e32c4c2db.png)

Live source: [versions/epsilon/art/previews/round-54-charlie-outline/map-before-v1.png](../../versions/epsilon/art/previews/round-54-charlie-outline/map-before-v1.png) · [versions/epsilon/art/previews/round-54-charlie-outline/map-before-v2.png](../../versions/epsilon/art/previews/round-54-charlie-outline/map-before-v2.png)

### turn-0-0-before-after-4x-v1.png

![turn-0-0-before-after-4x-v1.png](../assets/d0/d02f27347c0036756bdf278cebd6ef373c41f0848e24b01e1c1c02030fc4f4b2.png)

Live source: [versions/epsilon/art/previews/round-54-charlie-outline/turn-0-0-before-after-4x-v1.png](../../versions/epsilon/art/previews/round-54-charlie-outline/turn-0-0-before-after-4x-v1.png) · [versions/epsilon/art/previews/round-54-charlie-outline/turn-0-0-before-after-4x-v2.png](../../versions/epsilon/art/previews/round-54-charlie-outline/turn-0-0-before-after-4x-v2.png)

### turn-0-1-before-after-4x-v1.png

![turn-0-1-before-after-4x-v1.png](../assets/a1/a1e63cc336522a1a864353840d86f903b88c244bdddb93d2de5f2239273b9c0b.png)

Live source: [versions/epsilon/art/previews/round-54-charlie-outline/turn-0-1-before-after-4x-v1.png](../../versions/epsilon/art/previews/round-54-charlie-outline/turn-0-1-before-after-4x-v1.png) · [versions/epsilon/art/previews/round-54-charlie-outline/turn-0-1-before-after-4x-v2.png](../../versions/epsilon/art/previews/round-54-charlie-outline/turn-0-1-before-after-4x-v2.png)

### turn-0-2-before-after-4x-v1.png

![turn-0-2-before-after-4x-v1.png](../assets/34/34d9520bc22bdee7655170953cd4c139563dd7891971df98c1f391458fa77bc2.png)

Live source: [versions/epsilon/art/previews/round-54-charlie-outline/turn-0-2-before-after-4x-v1.png](../../versions/epsilon/art/previews/round-54-charlie-outline/turn-0-2-before-after-4x-v1.png) · [versions/epsilon/art/previews/round-54-charlie-outline/turn-0-2-before-after-4x-v2.png](../../versions/epsilon/art/previews/round-54-charlie-outline/turn-0-2-before-after-4x-v2.png)

### turn-0-3-before-after-4x-v1.png

![turn-0-3-before-after-4x-v1.png](../assets/e7/e76cb34aa19435906dec77e8ee2b1466e7678ebe6440dcfa3ccc4cc317e2947a.png)

Live source: [versions/epsilon/art/previews/round-54-charlie-outline/turn-0-3-before-after-4x-v1.png](../../versions/epsilon/art/previews/round-54-charlie-outline/turn-0-3-before-after-4x-v1.png) · [versions/epsilon/art/previews/round-54-charlie-outline/turn-0-3-before-after-4x-v2.png](../../versions/epsilon/art/previews/round-54-charlie-outline/turn-0-3-before-after-4x-v2.png)

### turn-0-4-before-after-4x-v1.png

![turn-0-4-before-after-4x-v1.png](../assets/5f/5f0c15b00597eb8dd15b2252908073f036edb784963f572e72375b868886e613.png)

Live source: [versions/epsilon/art/previews/round-54-charlie-outline/turn-0-4-before-after-4x-v1.png](../../versions/epsilon/art/previews/round-54-charlie-outline/turn-0-4-before-after-4x-v1.png) · [versions/epsilon/art/previews/round-54-charlie-outline/turn-0-4-before-after-4x-v2.png](../../versions/epsilon/art/previews/round-54-charlie-outline/turn-0-4-before-after-4x-v2.png)

### turn-1-0-before-after-4x-v1.png

![turn-1-0-before-after-4x-v1.png](../assets/7a/7acf67bdaa4f4e7b5f3a78a1710e7448f56d4c29968360283bd3e337984e846e.png)

Live source: [versions/epsilon/art/previews/round-54-charlie-outline/turn-1-0-before-after-4x-v1.png](../../versions/epsilon/art/previews/round-54-charlie-outline/turn-1-0-before-after-4x-v1.png) · [versions/epsilon/art/previews/round-54-charlie-outline/turn-1-0-before-after-4x-v2.png](../../versions/epsilon/art/previews/round-54-charlie-outline/turn-1-0-before-after-4x-v2.png)

### turn-1-1-before-after-4x-v1.png

![turn-1-1-before-after-4x-v1.png](../assets/43/43b0aa20322b13c4e14398ae03b9f57346e1d131f335746abe1158ade0962565.png)

Live source: [versions/epsilon/art/previews/round-54-charlie-outline/turn-1-1-before-after-4x-v1.png](../../versions/epsilon/art/previews/round-54-charlie-outline/turn-1-1-before-after-4x-v1.png) · [versions/epsilon/art/previews/round-54-charlie-outline/turn-1-1-before-after-4x-v2.png](../../versions/epsilon/art/previews/round-54-charlie-outline/turn-1-1-before-after-4x-v2.png)

### turn-1-2-before-after-4x-v1.png

![turn-1-2-before-after-4x-v1.png](../assets/90/903f489439569757522c91745e913b0c10a276f5b8120412ad2aa76993ab5244.png)

Live source: [versions/epsilon/art/previews/round-54-charlie-outline/turn-1-2-before-after-4x-v1.png](../../versions/epsilon/art/previews/round-54-charlie-outline/turn-1-2-before-after-4x-v1.png) · [versions/epsilon/art/previews/round-54-charlie-outline/turn-1-2-before-after-4x-v2.png](../../versions/epsilon/art/previews/round-54-charlie-outline/turn-1-2-before-after-4x-v2.png)

### turn-1-3-before-after-4x-v1.png

![turn-1-3-before-after-4x-v1.png](../assets/51/51c52efedc7d1376189cf2f9d607b1ad45e4cdd8b2f78f595008a4ee121b462d.png)

Live source: [versions/epsilon/art/previews/round-54-charlie-outline/turn-1-3-before-after-4x-v1.png](../../versions/epsilon/art/previews/round-54-charlie-outline/turn-1-3-before-after-4x-v1.png) · [versions/epsilon/art/previews/round-54-charlie-outline/turn-1-3-before-after-4x-v2.png](../../versions/epsilon/art/previews/round-54-charlie-outline/turn-1-3-before-after-4x-v2.png)

### turn-1-4-before-after-4x-v1.png

![turn-1-4-before-after-4x-v1.png](../assets/08/0814b7e1c4731ac8694a8c5b49e535fbc97e5e5d660e1a79fca3817c66a2c316.png)

Live source: [versions/epsilon/art/previews/round-54-charlie-outline/turn-1-4-before-after-4x-v1.png](../../versions/epsilon/art/previews/round-54-charlie-outline/turn-1-4-before-after-4x-v1.png) · [versions/epsilon/art/previews/round-54-charlie-outline/turn-1-4-before-after-4x-v2.png](../../versions/epsilon/art/previews/round-54-charlie-outline/turn-1-4-before-after-4x-v2.png)

## Sources, prompts and reports

- [ART-DIRECTION.md](../assets/48/48dda2a2770044bfc34cd62aaaf8550568d38c14037631c2632828c432b84bdd.md.txt) — [versions/epsilon/ART-DIRECTION.md](../../versions/epsilon/ART-DIRECTION.md)
- [PLAN.md](../assets/51/51d3cfa4aaa50acef42820a0dcd675d64a7fdb680fa2bd6a768e440e85b869d8.md.txt) — [versions/epsilon/PLAN.md](../../versions/epsilon/PLAN.md)
- [README.md](../assets/7b/7b8cd58c31e1a52db867f1119d2390d9afa9356c631f478b75690fbbbc1ee90d.md.txt) — [versions/epsilon/art/previews/round-54-charlie-outline/README.md](../../versions/epsilon/art/previews/round-54-charlie-outline/README.md)
- [baseline-head_led_skin.gdshader](../assets/c9/c9b1a095febbe4c30d9447d8359487cb2bfef172cf35cc66465b953c80767147.gdshader) — [versions/epsilon/art/previews/round-54-charlie-outline/baseline-head_led_skin.gdshader](../../versions/epsilon/art/previews/round-54-charlie-outline/baseline-head_led_skin.gdshader)
- [capture-trial-v1.gd](../assets/13/13832a9a4e46c6098ee093fbce81b4aa931d9a74d229540af242c6d7ebe070f4.gd) — [versions/epsilon/art/previews/round-54-charlie-outline/capture-trial-v1.gd](../../versions/epsilon/art/previews/round-54-charlie-outline/capture-trial-v1.gd)
- [test_arena_motion_path.txt](../assets/ae/ae09f84857679039602cff4a04dd5e7a5c260025621c174228de83c2c45b3238.txt) — [versions/epsilon/art/previews/round-54-charlie-outline/engine-checks-v1/test_arena_motion_path.txt](../../versions/epsilon/art/previews/round-54-charlie-outline/engine-checks-v1/test_arena_motion_path.txt)
- [test_arena_motion_review.txt](../assets/eb/eb41ca5d205c12e1ccca418b46fbfa84e1f86bfb74ff198f39b4e79402ffe23f.txt) — [versions/epsilon/art/previews/round-54-charlie-outline/engine-checks-v1/test_arena_motion_review.txt](../../versions/epsilon/art/previews/round-54-charlie-outline/engine-checks-v1/test_arena_motion_review.txt)
- [test_arena_review.txt](../assets/e3/e345e637b457841bfe474d49e979ad9d20aaf7164c088f15b1af11f8071fcdd5.txt) — [versions/epsilon/art/previews/round-54-charlie-outline/engine-checks-v1/test_arena_review.txt](../../versions/epsilon/art/previews/round-54-charlie-outline/engine-checks-v1/test_arena_review.txt)
- [test_arena_review_v2.txt](../assets/0a/0ae500bc2bca414c6d497e25d8c4e13ee9d9b903a7e3982ee0cd2a885634b7bd.txt) — [versions/epsilon/art/previews/round-54-charlie-outline/engine-checks-v1/test_arena_review_v2.txt](../../versions/epsilon/art/previews/round-54-charlie-outline/engine-checks-v1/test_arena_review_v2.txt)
- [test_arena_review_v3.txt](../assets/d6/d6acff36cbc4742b4bbe6e132df00f664012ba1fea347711112f9a7338d110b2.txt) — [versions/epsilon/art/previews/round-54-charlie-outline/engine-checks-v1/test_arena_review_v3.txt](../../versions/epsilon/art/previews/round-54-charlie-outline/engine-checks-v1/test_arena_review_v3.txt)
- [test_arena_review_v4.txt](../assets/3a/3af97c0aaf37b52af137f2fc0cc12008b4932de0289c67ae837086d722990727.txt) — [versions/epsilon/art/previews/round-54-charlie-outline/engine-checks-v1/test_arena_review_v4.txt](../../versions/epsilon/art/previews/round-54-charlie-outline/engine-checks-v1/test_arena_review_v4.txt)
- [test_coordinated_head.txt](../assets/d8/d84b0c35f89b5c4714932ed1ca16461e11d87799b2a7f0032a71f9f185aa5704.txt) — [versions/epsilon/art/previews/round-54-charlie-outline/engine-checks-v1/test_coordinated_head.txt](../../versions/epsilon/art/previews/round-54-charlie-outline/engine-checks-v1/test_coordinated_head.txt)
- [test_coordination.txt](../assets/a5/a572abe935147bce930a1f83fe80a50985ad21081f92fb3772d70e3ed62d62a6.txt) — [versions/epsilon/art/previews/round-54-charlie-outline/engine-checks-v1/test_coordination.txt](../../versions/epsilon/art/previews/round-54-charlie-outline/engine-checks-v1/test_coordination.txt)
- [test_directional_review.txt](../assets/1c/1c39cf874f1b2c611ea55626a46e432e492d486853e13278509f052d099c7f14.txt) — [versions/epsilon/art/previews/round-54-charlie-outline/engine-checks-v1/test_directional_review.txt](../../versions/epsilon/art/previews/round-54-charlie-outline/engine-checks-v1/test_directional_review.txt)
- [test_food_library.txt](../assets/08/08ea17a03fa0f39a3f2990f002ffe249a03d30e05dbc8caca4140670db13d181.txt) — [versions/epsilon/art/previews/round-54-charlie-outline/engine-checks-v1/test_food_library.txt](../../versions/epsilon/art/previews/round-54-charlie-outline/engine-checks-v1/test_food_library.txt)
- [test_neck_shoulder.txt](../assets/df/dfad041576e1324599bc4df958cce35b5d0030651e6f6f0787872d0312a15019.txt) — [versions/epsilon/art/previews/round-54-charlie-outline/engine-checks-v1/test_neck_shoulder.txt](../../versions/epsilon/art/previews/round-54-charlie-outline/engine-checks-v1/test_neck_shoulder.txt)
- [test_reference_scene.txt](../assets/6c/6c1b91773a8c5478dc906fc3ea334cfcf25932a108f3bef48a5c71214b878270.txt) — [versions/epsilon/art/previews/round-54-charlie-outline/engine-checks-v1/test_reference_scene.txt](../../versions/epsilon/art/previews/round-54-charlie-outline/engine-checks-v1/test_reference_scene.txt)
- [test_snake_approved_head.txt](../assets/8f/8ff8f4a07bd3cc23e3fc6ad3303fb66726da142b2e493dca0878864541c42919.txt) — [versions/epsilon/art/previews/round-54-charlie-outline/engine-checks-v1/test_snake_approved_head.txt](../../versions/epsilon/art/previews/round-54-charlie-outline/engine-checks-v1/test_snake_approved_head.txt)
- [test_snake_motion_path.txt](../assets/d5/d5179b0c46d2ed446cf177402ace0660053dab998293c1613244aad721c60d5d.txt) — [versions/epsilon/art/previews/round-54-charlie-outline/engine-checks-v1/test_snake_motion_path.txt](../../versions/epsilon/art/previews/round-54-charlie-outline/engine-checks-v1/test_snake_motion_path.txt)
- [test_snake_rig.txt](../assets/00/0034c2f695e6205be6a4321ae9674df887331b2b3e4dccd3aa3648a8367991d3.txt) — [versions/epsilon/art/previews/round-54-charlie-outline/engine-checks-v1/test_snake_rig.txt](../../versions/epsilon/art/previews/round-54-charlie-outline/engine-checks-v1/test_snake_rig.txt)
- [test_snake_skin_cloth.txt](../assets/27/275caf9a02b2a51bd6872f60184e8a63ae95c563bfadce846c47b4431802aa82.txt) — [versions/epsilon/art/previews/round-54-charlie-outline/engine-checks-v1/test_snake_skin_cloth.txt](../../versions/epsilon/art/previews/round-54-charlie-outline/engine-checks-v1/test_snake_skin_cloth.txt)
- [test_sprite_lab.txt](../assets/61/61325b34b90c89f1d430b193ad160d0e2c116f077e856b205de1fa7521673d60.txt) — [versions/epsilon/art/previews/round-54-charlie-outline/engine-checks-v1/test_sprite_lab.txt](../../versions/epsilon/art/previews/round-54-charlie-outline/engine-checks-v1/test_sprite_lab.txt)
- [test_web_review.txt](../assets/6b/6bf7d07ea2a619454645529ff57528b848eb02192291dc33dcff750f3f2cca69.txt) — [versions/epsilon/art/previews/round-54-charlie-outline/engine-checks-v1/test_web_review.txt](../../versions/epsilon/art/previews/round-54-charlie-outline/engine-checks-v1/test_web_review.txt)
- [engine-suite-v1.txt](../assets/56/56ee9efd5ccb1617d8c90570d73c1b08e3e234b25f74cf4784d9f0c16c1a6bcb.txt) — [versions/epsilon/art/previews/round-54-charlie-outline/engine-suite-v1.txt](../../versions/epsilon/art/previews/round-54-charlie-outline/engine-suite-v1.txt)
- [native-v1.json](../assets/90/909d3fb31305b8b5e5347fa58cb2f105aba69fd6e0ec992c012b91fecca13a6f.json) — [versions/epsilon/art/previews/round-54-charlie-outline/native-v1.json](../../versions/epsilon/art/previews/round-54-charlie-outline/native-v1.json)
- [native-v1.txt](../assets/34/34d1129f45c362459d0f77b07e9174fbfb4dc7d485ff01e38667096d6df92284.txt) — [versions/epsilon/art/previews/round-54-charlie-outline/native-v1.txt](../../versions/epsilon/art/previews/round-54-charlie-outline/native-v1.txt)
- [native-v2.json](../assets/97/97fcb94abce711b122e2c5d7e2e53c329795d8171e02a69f3768010a413e4572.json) — [versions/epsilon/art/previews/round-54-charlie-outline/native-v2.json](../../versions/epsilon/art/previews/round-54-charlie-outline/native-v2.json)
- [native-v2.txt](../assets/23/234dc27c200470bba7e05ca40b30cbfacac5258789fbf791466d434cbcd1f45d.txt) — [versions/epsilon/art/previews/round-54-charlie-outline/native-v2.txt](../../versions/epsilon/art/previews/round-54-charlie-outline/native-v2.txt)
- [head_led_skin.gdshader](../assets/10/10f0a615f4736dd6a2a15c8e5221f8d718ad3379c18676720a5a29fdbbd4a5d4.gdshader) — [versions/epsilon/presentation/charlie2d/head_led_skin.gdshader](../../versions/epsilon/presentation/charlie2d/head_led_skin.gdshader)
- [capture_charlie_outline.gd](../assets/f4/f446bbab3a29ac65e473987867714dbd7b4025d5f37db1e6b7fddaecb8e6b01b.gd) — [versions/epsilon/tests/capture_charlie_outline.gd](../../versions/epsilon/tests/capture_charlie_outline.gd)

## Archive record

74 source files, 52 distinct file contents. [Entry metadata](../entries/r24-23-charlie-artwork-outline-v1.json) · [Snapshot hashes and provenance](../index.json)
