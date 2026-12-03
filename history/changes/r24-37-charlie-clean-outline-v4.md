# Give Charlie a clean dark outline from head to tail

[Main changelog](../../CHANGELOG.md) · [History guide](../README.md) · [Previous change](r24-34-charlie-tail-shadow-v1-review-notes.md) · [Next change](r24-38-bandana-in-game-v6.md)

Clear the pale head fringe, preserve the fruit’s outer plum stroke, and darken one pixel of Charlie’s own paint just inside the silhouette.

Status: review pending. Change date: 2026-11-30.

Files first archived on 2026-11-30. This page displays immutable snapshots; source links open working files.

## What changed

The native audit found brighter paint in the forward head outline at 31 of 32 headings. The fruit’s added ink sits on clear pixels alongside its own dark painted edge. Charlie’s earlier version laid pale semitransparent paint over the outer ink, and the middle of the body and tail often had only the added stroke before the bright paint began.

V4 derives both edges from the assembled head, body and optional bandana. At the shared 0.55 alpha cutoff, the outer row uses the food renderer’s four-neighbor plum stroke and directional opacity. The first inside row has opaque coverage and a brightness cap of 0.12 that preserves the original hue and darker ink. The shader clears the remaining low-alpha fringe. Paint farther inside retains its exact RGBA. The source art, geometry, food renderer and shadow are unchanged by this delivery.

The native comparison shows bare Charlie alongside the same rosehip and a dressed tight bend. All 32 directions pass in both wardrobe states, along with three tight turns. The food oracle matches 20,782 outer pixels, 214,494 deeper paint pixels stay byte-identical, and 4,967 low-opacity fringe pixels are replaced or cleared. The paired native rosehip crop stays byte-identical.

The historical V3 capture now loads a frozen copy of its exact shader so its food-recipe check still targets the original revision.

## Verification

PASS native outline and visual review at 48 px per cell on macOS, Godot 4.6.3 Compatibility, Apple M1 Pro. PASS all 18 required suites and the map regression with 226,887 checks across 495 poses and 204,435 triangles. Artistic approval and Web/phone verification remain pending.

```sh
epsilon/tools/godot.sh --path epsilon --script res://tests/capture_charlie_clean_outline.gd
SINAPS_CHECK_REPORT_DIR=<temporary report directory> epsilon/tools/check_godot.sh
epsilon/tools/godot.sh --headless --path epsilon --script <temporary copy of epsilon/tests/test_charlie_map.gd with only its report directory changed> -- --revision=outline-v4
python3 history/tools/history.py build
python3 tools/factory.py verify --session charlie-clean-outline-v4
```

## Images and artwork

### native-food-and-charlie-v1.png

![native-food-and-charlie-v1.png](../assets/d3/d3fc3ffde479cbf567284ab1838ac1d4b7e596c3b887ca66bf31828e24565ed3.png)

Live source: [versions/epsilon/art/previews/round-64-charlie-clean-outline/native-food-and-charlie-v1.png](../../versions/epsilon/art/previews/round-64-charlie-clean-outline/native-food-and-charlie-v1.png)

### outline-before-after-2x-v1.png

![outline-before-after-2x-v1.png](../assets/08/08bd9110bcba7387994ee3c1165e7da648e9d088fc8d5019420bcecdceba11be.png)

Live source: [versions/epsilon/art/previews/round-64-charlie-clean-outline/outline-before-after-2x-v1.png](../../versions/epsilon/art/previews/round-64-charlie-clean-outline/outline-before-after-2x-v1.png)

## Sources, prompts and reports

- [ART-DIRECTION.md](../assets/ee/ee1f42dadb6ef018f05b06561ac9470058dd8f67984d12f4f4192fe282491228.md.txt) — [versions/epsilon/ART-DIRECTION.md](../../versions/epsilon/ART-DIRECTION.md)
- [COORDINATION.md](../assets/d3/d3c34083f10a5e9b1f9d5b1b0941988c1e74b1648feedd0260d9850059f14e6f.md.txt) — [versions/epsilon/COORDINATION.md](../../versions/epsilon/COORDINATION.md)
- [PLAN.md](../assets/3d/3dbdb74f6f53110789b7dc5331f2d9f4d6b902c562629cbfb14d653c607b2608.md.txt) — [versions/epsilon/PLAN.md](../../versions/epsilon/PLAN.md)
- [README.md](../assets/c2/c2c97f0c0811201aa3c55ce1726e11f2bf9314f9c00b0637ac8459fd9e3a55f8.md.txt) — [versions/epsilon/art/previews/round-64-charlie-clean-outline/README.md](../../versions/epsilon/art/previews/round-64-charlie-clean-outline/README.md)
- [engine-suite-v4.txt](../assets/2d/2d697acd960981b567f12af7645b291c4b969a7231f93db0510fff5548115a18.txt) — [versions/epsilon/art/previews/round-64-charlie-clean-outline/engine-suite-v4.txt](../../versions/epsilon/art/previews/round-64-charlie-clean-outline/engine-suite-v4.txt)
- [native-checks-v1.json](../assets/1b/1b33c63d0c9f4092a22ffc28e219270e1f1fb15395ea7ff299153a9186ccbf27.json) — [versions/epsilon/art/previews/round-64-charlie-clean-outline/native-checks-v1.json](../../versions/epsilon/art/previews/round-64-charlie-clean-outline/native-checks-v1.json)
- [previous-outline-v3.gdshader](../assets/97/97fa8a4eb9d700bc2378f32fd38285caf84cf5ec3eace8c124af8801e744bab3.gdshader) — [versions/epsilon/art/previews/round-64-charlie-clean-outline/previous-outline-v3.gdshader](../../versions/epsilon/art/previews/round-64-charlie-clean-outline/previous-outline-v3.gdshader)
- [review-checks-outline-v4.json](../assets/fe/feb5ef0daf573416e0ef47ca5dec6fde87c311e1be2feee191c81e4c45716c17.json) — [versions/epsilon/art/previews/round-64-charlie-clean-outline/review-checks-outline-v4.json](../../versions/epsilon/art/previews/round-64-charlie-clean-outline/review-checks-outline-v4.json)
- [whole_snake_outline.gdshader](../assets/55/55f84ab0570ffc275a74e88a9dbe3a4f0cc6e1df445aaf2a159848d747d09e2d.gdshader) — [versions/epsilon/presentation/charlie2d/whole_snake_outline.gdshader](../../versions/epsilon/presentation/charlie2d/whole_snake_outline.gdshader)
- [capture_charlie_clean_outline.gd](../assets/9a/9a200b4722226f27114bc101d4f7a92337ea5e6b3f25ae279dc2831d89399f2a.gd) — [versions/epsilon/tests/capture_charlie_clean_outline.gd](../../versions/epsilon/tests/capture_charlie_clean_outline.gd)
- [capture_food_style_snake_outline.gd](../assets/bc/bcdb474ee89ce3341bfeb1fffbd0b0b351092f398c659952049c660b8a569294.gd) — [versions/epsilon/tests/capture_food_style_snake_outline.gd](../../versions/epsilon/tests/capture_food_style_snake_outline.gd)

## Related documentation

- [Previous food-style outline](r24-26-food-style-snake-outline-v3.md)
- [Original Twilight Forest illustration](../../versions/epsilon/art/previews/round-01/a-twilight-v1.png)

## Archive record

13 source files, 13 distinct file contents. [Entry metadata](../entries/r24-37-charlie-clean-outline-v4.json) · [Snapshot hashes and provenance](../index.json)
