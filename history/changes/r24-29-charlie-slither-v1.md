# Charlie slithers with a travelling body wave and a slight head bob

[Main changelog](../../CHANGELOG.md) · [History guide](../README.md) · [Previous change](r24-29-charlie-bandana-triangle-v2.md) · [Next change](r24-29-charlie-slither-review-notes.md)

Give Charlie's straight runs visible body articulation and vary the strength and spacing of the sway through replays.

Status: review pending. Change date: 2026-11-29.

Files first archived on 2026-11-29. This page displays immutable snapshots; source links open working files.

## What changed

Straight motion appeared to slide across the floor. Two distance-driven waves now move from front to back at different rates, producing alternating bends with varying strength and spacing. Straight body sway is bounded by 3.8 native px before the existing damped tail response. Short bodies have a shorter fade and tight curves attenuate sway. The overlap under the skull stays anchored laterally.

The head rises and dips within 1.25 native px of its resting lift. The movement fades near the start and stop of the replay. The head, flexible neck, bandana and shadow use the same projected pose. Body sections past the neck remain at floor elevation. Subtle motion controls the body wave and head bob together. Both motions use sampled travel distance, with exact pause and seek.

The headless geometry sweep passes 5,940 poses and 2,536,584 triangles on 12 routes, five lengths and three lift settings. Minimum projected triangle double area is 0.274089 square px and the straight-wave derivative agrees with finite differences within 0.00000982. The default painted head lift ranges from 4.77 to 7.24 px. The integrated map passes 495 poses and 204,435 triangles with exact skull attachment.

Native macOS Godot 4.6.3 captures compare the same route times and 48 px grid scale. The six-second comparison runs at 24 fps with the previous pose on the left and the revised pose on the right. Both captures pass pixel-exact pause and seek. The encoded movie was read back and the 432 native and composite PNGs passed CRC and SHA-256 checks. Native appearance was reviewed on the straight approach and through both turn senses. Artistic approval and Web and phone validation remain open.

## Verification

All 18 required engine suites, 5,940 slither poses, 495 map poses and native macOS captures passed. The native comparison verified exact pause and seek. All 27 history and factory unit tests passed. Artistic approval, Web and phone validation remain open.

```sh
epsilon/tools/godot.sh --headless --path epsilon --script res://tests/test_slither.gd (repeated outside the sandbox for a clean macOS run)
SINAPS_CHECK_REPORT_DIR=/tmp/sinaps-slither-engine epsilon/tools/check_godot.sh (outside sandbox)
sed 's|res://art/previews/round-52-charlie-map/|/tmp/sinaps-slither-map/|' epsilon/tests/test_charlie_map.gd > /tmp/sinaps-test-slither-map.gd
epsilon/tools/godot.sh --headless --path epsilon --script /tmp/sinaps-test-slither-map.gd -- --revision=slither-clean-v1 (outside sandbox)
epsilon/tools/godot.sh --path epsilon --script res://tests/capture_slither.gd -- --revision=before (native macOS outside sandbox)
epsilon/tools/godot.sh --path epsilon --script res://tests/capture_slither.gd -- --revision=after-v1 (native macOS outside sandbox)
epsilon/tools/godot.sh --headless --path epsilon --script res://tests/capture_slither.gd -- --compose --after=after-v1
swift -module-cache-path /tmp/sinaps-slither-swift-cache epsilon/tools/encode_coordination_video.swift /tmp/sinaps-slither-comparison-after-v1 epsilon/art/previews/round-58-charlie-slither/slither-before-after-v1.mp4 24 (outside sandbox)
Python zipfile and hashlib CRC and SHA-256 checks on all 432 native and composite frames
python3 -m unittest discover -s history/tools -p 'test_*.py'
python3 -m unittest discover -s tools -p 'test_*.py'
python3 history/tools/history.py build
python3 tools/factory.py verify --session charlie-slither-v1
```

## Videos

### slither-before-after-v1.mp4

<video controls preload="metadata" src="../assets/56/569e351c6999bc7cce25778fc2751d866ab537a8be9372d4528a5ac289f6890c.mp4" poster="../assets/04/04eec26f20a86040cd08c67a2938f74caf89b9267c1bbe6d17ea153fcd08d4c7.png"></video>

[Open video](../assets/56/569e351c6999bc7cce25778fc2751d866ab537a8be9372d4528a5ac289f6890c.mp4)

Live source: [versions/epsilon/art/previews/round-58-charlie-slither/slither-before-after-v1.mp4](../../versions/epsilon/art/previews/round-58-charlie-slither/slither-before-after-v1.mp4)

## Images and artwork

### comparison-route-0-after-v1.png

![comparison-route-0-after-v1.png](../assets/5a/5ae222d3d3374eb85d25475a21c226c15b2b372a20ac35c37436cdbcc854cb00.png)

Live source: [versions/epsilon/art/previews/round-58-charlie-slither/comparison-route-0-after-v1.png](../../versions/epsilon/art/previews/round-58-charlie-slither/comparison-route-0-after-v1.png)

### comparison-route-1-after-v1.png

![comparison-route-1-after-v1.png](../assets/ad/ad2edada375a6a43ab63a15ff37a363735f9b18b18a5fcd2d5b638c075968c9b.png)

Live source: [versions/epsilon/art/previews/round-58-charlie-slither/comparison-route-1-after-v1.png](../../versions/epsilon/art/previews/round-58-charlie-slither/comparison-route-1-after-v1.png)

### map-route-0-after-v1.png

![map-route-0-after-v1.png](../assets/f3/f315481221e246a0edcd757ba9cd640bf09ce14a3467b2c4fc0188145a05f8e2.png)

Live source: [versions/epsilon/art/previews/round-58-charlie-slither/map-route-0-after-v1.png](../../versions/epsilon/art/previews/round-58-charlie-slither/map-route-0-after-v1.png)

### map-route-0-before.png

![map-route-0-before.png](../assets/08/08c44ace26b84a3c078466806a41199ad5cad913f5fe4b3a2657c934571f7dfb.png)

Live source: [versions/epsilon/art/previews/round-58-charlie-slither/map-route-0-before.png](../../versions/epsilon/art/previews/round-58-charlie-slither/map-route-0-before.png)

### map-route-1-after-v1.png

![map-route-1-after-v1.png](../assets/db/db0ffe2cbbdc3cad4da7db31f7ae5fb3d315c16bf2821ce0414df8b0facd0462.png)

Live source: [versions/epsilon/art/previews/round-58-charlie-slither/map-route-1-after-v1.png](../../versions/epsilon/art/previews/round-58-charlie-slither/map-route-1-after-v1.png)

### map-route-1-before.png

![map-route-1-before.png](../assets/12/12e60527871fc138688cb282dbe291732c3780b23767ea842adb23c5fcf22c6b.png)

Live source: [versions/epsilon/art/previews/round-58-charlie-slither/map-route-1-before.png](../../versions/epsilon/art/previews/round-58-charlie-slither/map-route-1-before.png)

### slither-before-after-v1.proof.png

![slither-before-after-v1.proof.png](../assets/04/04eec26f20a86040cd08c67a2938f74caf89b9267c1bbe6d17ea153fcd08d4c7.png)

Live source: [versions/epsilon/art/previews/round-58-charlie-slither/slither-before-after-v1.proof.png](../../versions/epsilon/art/previews/round-58-charlie-slither/slither-before-after-v1.proof.png)

## Sources, prompts and reports

- [COORDINATION.md](../assets/01/015194e590a9e3f2925fc62b50d0a24c8f7be0723746f5f3d9fcb879c9957772.md.txt) — [versions/epsilon/COORDINATION.md](../../versions/epsilon/COORDINATION.md)
- [PLAN.md](../assets/e1/e158e03f90d03472986b98a4165a8ac690198b2c2d0e41cc6f18c0a57d88431a.md.txt) — [versions/epsilon/PLAN.md](../../versions/epsilon/PLAN.md)
- [README.md](../assets/86/86e8212060685eb0fc7d1e41b1925e510123d95579853d63692db9938f0658a8.md.txt) — [versions/epsilon/README.md](../../versions/epsilon/README.md)
- [map-checks-v1.json](../assets/2a/2a7703c7f1ba68ab150fbeb92e94ca89e7fdae7075c92ab9571c04158c33fddc.json) — [versions/epsilon/art/previews/round-58-charlie-slither/map-checks-v1.json](../../versions/epsilon/art/previews/round-58-charlie-slither/map-checks-v1.json)
- [native-after-v1.json](../assets/93/93c05addaa8b832ef7ff791d90bf4de5430ba9e474ef63bb44724f249aa82982.json) — [versions/epsilon/art/previews/round-58-charlie-slither/native-after-v1.json](../../versions/epsilon/art/previews/round-58-charlie-slither/native-after-v1.json)
- [native-before.json](../assets/51/51d5330af3467890bd3397bb934559107430e52d883cce6a3333a48360ef39e5.json) — [versions/epsilon/art/previews/round-58-charlie-slither/native-before.json](../../versions/epsilon/art/previews/round-58-charlie-slither/native-before.json)
- [native-frames-v1.zip](../assets/d7/d751303e871082c77802fe1ef6a92b3ae7613fb409c2258579fd4e31ffb1dca8.zip) — [versions/epsilon/art/previews/round-58-charlie-slither/native-frames-v1.zip](../../versions/epsilon/art/previews/round-58-charlie-slither/native-frames-v1.zip)
- [slither-before-after-v1.json](../assets/03/03fbb2dad943f59c1fca34e19a3f9fa562abea3b61cea0df8bb051fe025d30a1.json) — [versions/epsilon/art/previews/round-58-charlie-slither/slither-before-after-v1.json](../../versions/epsilon/art/previews/round-58-charlie-slither/slither-before-after-v1.json)
- [head_led_organic_motion.gd](../assets/33/33b409bdfc7239b492f6b54ae3edbbe097cab442c5cf16e2530dede1779aa9e1.gd) — [versions/epsilon/presentation/charlie2d/head_led_organic_motion.gd](../../versions/epsilon/presentation/charlie2d/head_led_organic_motion.gd)
- [head_led_rig.gd](../assets/af/afcbfc5ea93339350090e44b44d6f2f7c193047dae3d50d12026b0677ccaf89d.gd) — [versions/epsilon/presentation/charlie2d/head_led_rig.gd](../../versions/epsilon/presentation/charlie2d/head_led_rig.gd)
- [capture_slither.gd](../assets/07/07f7033cb4b49d825c9a08f3c3ac7c9563c515c8b6e9ac81102e05ce1dcfc8a0.gd) — [versions/epsilon/tests/capture_slither.gd](../../versions/epsilon/tests/capture_slither.gd)
- [test_slither.gd](../assets/57/5778ffb0e18c790da88b880e49e669196a65977e32bafbebd52d0642b3cf9105.gd) — [versions/epsilon/tests/test_slither.gd](../../versions/epsilon/tests/test_slither.gd)

## Related documentation

- [Slither comparison and review notes](../../versions/epsilon/art/previews/round-58-charlie-slither/README.md)

## Archive record

20 source files, 20 distinct file contents. [Entry metadata](../entries/r24-29-charlie-slither-v1.json) · [Snapshot hashes and provenance](../index.json)
