# Charlie's shadow tapers toward the tail tip

[Main changelog](../../CHANGELOG.md) · [History guide](../README.md) · [Previous change](r24-33-bandana-study-workflow-notes.md) · [Next change](r24-34-charlie-tail-shadow-v1-review-notes.md)

Shorten the floor cast as the tail narrows on the Twilight Forest map.

Status: review pending. Change date: 2026-11-30.

Files first archived on 2026-11-30. This page displays immutable snapshots; source links open working files.

## What changed

The shadow ribbon already followed the drawn tail width. It now also scales the five-pixel southward cast by the same taper, bringing the cast and contact together at the floor-seated tip. The established full-width cast, raised head treatment and arena shadow palette still apply.

Native comparisons use the same poses on the 48 px grid. The straight, Forest bend and Reverse bend crops show fewer exposed shadow pixels. The full-width body and head match exactly in the straight comparison, and the three shadow-hidden frames match the baseline pixel for pixel.

## Verification

Native macOS Godot 4.6.3 comparisons passed on the straight run and both turn directions. All 18 required engine suites, the 495-pose map regression and 27 history and factory unit tests passed. Artistic approval and Web and phone rendering remain open.

```sh
SINAPS_TAIL_SHADOW_BASELINE=/tmp/sinaps-tail-shadow-baseline-v1 epsilon/tools/godot.sh --path epsilon --script res://art/previews/round-63-charlie-tail-shadow/capture-v1.gd -- --before
SINAPS_TAIL_SHADOW_BASELINE=/tmp/sinaps-tail-shadow-baseline-v1 epsilon/tools/godot.sh --path epsilon --script res://art/previews/round-63-charlie-tail-shadow/capture-v1.gd
SINAPS_CHECK_REPORT_DIR=/tmp/sinaps-tail-shadow-engine-v1 epsilon/tools/check_godot.sh
sed 's|res://art/previews/round-52-charlie-map/|/tmp/sinaps-tail-shadow-map-v1/|' epsilon/tests/test_charlie_map.gd > /tmp/sinaps-tail-shadow-map-v1.gd
epsilon/tools/godot.sh --headless --path epsilon --script /tmp/sinaps-tail-shadow-map-v1.gd -- --revision=tail-shadow-v1
python3 -m unittest discover -s history/tools -p 'test_*.py'
python3 -m unittest discover -s tools -p 'test_*.py'
python3 history/tools/history.py build
python3 tools/factory.py verify --session charlie-tail-shadow-v1
```

## Images and artwork

### forest-bend-before-after-v1.png

![forest-bend-before-after-v1.png](../assets/14/14c5fef3ac1f4bfd62e447c0f83360f4ad2d7eb41902c341241b9f05665c0b41.png)

Live source: [versions/epsilon/art/previews/round-63-charlie-tail-shadow/forest-bend-before-after-v1.png](../../versions/epsilon/art/previews/round-63-charlie-tail-shadow/forest-bend-before-after-v1.png)

### map-straight-v1.png

![map-straight-v1.png](../assets/fc/fc454566c13329ae32fd2a474a545e1a284abbd11ff3edf2163cf88f1e046ec9.png)

Live source: [versions/epsilon/art/previews/round-63-charlie-tail-shadow/map-straight-v1.png](../../versions/epsilon/art/previews/round-63-charlie-tail-shadow/map-straight-v1.png)

### reverse-bend-before-after-v1.png

![reverse-bend-before-after-v1.png](../assets/0a/0af80f619ea80a3b86f130e9d363d8efd50c04739cd3b25bb9b14bc187f5c29a.png)

Live source: [versions/epsilon/art/previews/round-63-charlie-tail-shadow/reverse-bend-before-after-v1.png](../../versions/epsilon/art/previews/round-63-charlie-tail-shadow/reverse-bend-before-after-v1.png)

### straight-before-after-v1.png

![straight-before-after-v1.png](../assets/5d/5dddbecf0ac27227699c57fe28a40e5be7da63c169a524a89ea8287bd9a96500.png)

Live source: [versions/epsilon/art/previews/round-63-charlie-tail-shadow/straight-before-after-v1.png](../../versions/epsilon/art/previews/round-63-charlie-tail-shadow/straight-before-after-v1.png)

## Sources, prompts and reports

- [ART-DIRECTION.md](../assets/1e/1e2eb74b61481a61325dd6232ebce417d0bb8f7dc2643f3e225abe04d0d1ae53.md.txt) — [versions/epsilon/ART-DIRECTION.md](../../versions/epsilon/ART-DIRECTION.md)
- [PLAN.md](../assets/58/581ca6565a12dfd797d3e023dcb6a449539567eebd18e38aba7a4877689d4561.md.txt) — [versions/epsilon/PLAN.md](../../versions/epsilon/PLAN.md)
- [capture-v1.gd](../assets/89/890530279eb612b7a44e2e97340046e4a4a829b847f16ce42b0e06f6127333c0.gd) — [versions/epsilon/art/previews/round-63-charlie-tail-shadow/capture-v1.gd](../../versions/epsilon/art/previews/round-63-charlie-tail-shadow/capture-v1.gd)
- [review-checks-tail-shadow-v1.json](../assets/ee/ee3348b0a298e704c679fbeae78cfcfb56200a1062685dc9403135d8b0ae0f8b.json) — [versions/epsilon/art/previews/round-63-charlie-tail-shadow/review-checks-tail-shadow-v1.json](../../versions/epsilon/art/previews/round-63-charlie-tail-shadow/review-checks-tail-shadow-v1.json)
- [head_led_rig.gd](../assets/48/48995e5b85cd7832a4db68f91c519690ff4cee84e557a8f3d057f9d6fa2b6d9a.gd) — [versions/epsilon/presentation/charlie2d/head_led_rig.gd](../../versions/epsilon/presentation/charlie2d/head_led_rig.gd)
- [map_shadow.gd](../assets/9e/9e18eba44e036e2d654bddd1d0ad7fae08e4b02c7458d6e1c19b5d32d1563b8d.gd) — [versions/epsilon/presentation/charlie2d/map_shadow.gd](../../versions/epsilon/presentation/charlie2d/map_shadow.gd)

## Related documentation

- [Native before and after comparisons](../../versions/epsilon/art/previews/round-63-charlie-tail-shadow/README.md)

## Archive record

10 source files, 10 distinct file contents. [Entry metadata](../entries/r24-34-charlie-tail-shadow-v1.json) · [Snapshot hashes and provenance](../index.json)
