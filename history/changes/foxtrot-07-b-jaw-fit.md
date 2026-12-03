# Use B’s reference paint and fit the bandana behind the jaw

[Main changelog](../../CHANGELOG.md) · [History guide](../README.md) · [Previous change](foxtrot-06-sluice-turn.md) · [Next change](foxtrot-08-exact-b-poses.md)

Map the approved body paint onto the five-cell rail and bring the bandana forward to the rear of the jaw.

Status: review pending. Change date: 2026-11-30.

Files first archived on 2026-11-30. This page displays immutable snapshots; source links open working files.

## What changed

Alexandre pointed out that the procedural diamonds differed from the selected screenshot and the scarf read too far back along the body. The runtime now samples the green-and-gold paint and white scutes from the straight section of the supplied pose. Nearest-neighbor sampling keeps the native pixels crisp.

The wrap fits the neck 4.5 native pixels behind the skull socket along the rail. Its wider free flap drapes from the right flank and the knot ends extend from the left. The gallery measures the wrap-to-skull gap and the movement of both anchors for every captured pose.

The matched-scale profile shows the selected screenshot on the left and the Godot scene on the right. The replay records all eight turns in the corrected artwork.

## Verification

All 816 native macOS frames passed the five-cell and opposing-attachment checks. The projected wrap center stayed within 5.113 pixels of the skull socket. The reel decoded at 960 × 600 and 30 fps with a 27.2 second duration. The replay and original-art rig checks passed 720 and 2,448 poses respectively. All 27 history and factory unit tests passed. The match is ready for visual review. No other platform was tested.

```sh
foxtrot/tools/Launch-foxtrot.command --headless --script res://tools/prepare_sluice_skin.gd
foxtrot/tools/Launch-foxtrot.command --headless --editor --import
foxtrot/tools/Launch-foxtrot.command --headless --check-only --script res://tools/capture_turn_gallery.gd
foxtrot/tools/Launch-foxtrot.command --headless --script res://tools/check_game.gd
foxtrot/tools/Launch-foxtrot.command --headless --script res://tools/snake_rig_check.gd -- --original
foxtrot/tools/Launch-foxtrot.command --resolution 480x300 --disable-vsync --max-fps 120 --script res://tools/capture_turn_gallery.gd -- /private/tmp/foxtrot-b-jaw/frames /Users/axoune/Projects/axoon/sinaps/foxtrot/art/review/sluice-b-jaw-fit-v1
swift -module-cache-path /private/tmp/foxtrot-swift-cache epsilon/tools/encode_coordination_video.swift /private/tmp/foxtrot-b-jaw/frames foxtrot/art/review/sluice-b-jaw-fit-v1/all-eight-turns.mp4 30
python3 -m unittest discover -s history/tools -p 'test_*.py'
python3 -m unittest discover -s tools -p 'test_*.py'
python3 history/tools/history.py build
python3 tools/factory.py verify --session foxtrot-07-b-jaw-fit
```

## Videos

### all-eight-turns.mp4

<video controls preload="metadata" src="../assets/f2/f262e7285bfb3b9b71c3210af252889ed99d2467cec316043d65d2dd6b82569b.mp4" poster="../assets/a2/a2fb4da84bf5558fb9b2a569cf754d862090704d229de59ae62b6b68022161e4.png"></video>

[Open video](../assets/f2/f262e7285bfb3b9b71c3210af252889ed99d2467cec316043d65d2dd6b82569b.mp4)

Live source: [versions/foxtrot/art/review/sluice-b-jaw-fit-v1/all-eight-turns.mp4](../../versions/foxtrot/art/review/sluice-b-jaw-fit-v1/all-eight-turns.mp4)

## Images and artwork

### all-eight-turns.proof.png

![all-eight-turns.proof.png](../assets/a2/a2fb4da84bf5558fb9b2a569cf754d862090704d229de59ae62b6b68022161e4.png)

Live source: [versions/foxtrot/art/review/sluice-b-jaw-fit-v1/all-eight-turns.proof.png](../../versions/foxtrot/art/review/sluice-b-jaw-fit-v1/all-eight-turns.proof.png)

### exit-poses.png

![exit-poses.png](../assets/1c/1ca1b5769caf1f19ad1fc8602fe2adeed479aaef53feab2396026ea63e5bb23a.png)

Live source: [versions/foxtrot/art/review/sluice-b-jaw-fit-v1/exit-poses.png](../../versions/foxtrot/art/review/sluice-b-jaw-fit-v1/exit-poses.png)

### five-grid-cells.png

![five-grid-cells.png](../assets/28/28f49b846906bab38f826bf51b6f281a8ad3a0b55f7985437cab0361195b7178.png)

Live source: [versions/foxtrot/art/review/sluice-b-jaw-fit-v1/five-grid-cells.png](../../versions/foxtrot/art/review/sluice-b-jaw-fit-v1/five-grid-cells.png)

### profile-comparison.png

![profile-comparison.png](../assets/e0/e01837d195237a9bc1088eb17bf865ebc7b1b422edb24e1e46861a223d4c0dbe.png)

Live source: [versions/foxtrot/art/review/sluice-b-jaw-fit-v1/profile-comparison.png](../../versions/foxtrot/art/review/sluice-b-jaw-fit-v1/profile-comparison.png)

### sluice-b-body-paint-v1.png

![sluice-b-body-paint-v1.png](../assets/ff/ff8e55ffeed2065bfdfaedc536ea3afd2e5eb90b9e73bf95a9940431e50a9b85.png)

Live source: [versions/foxtrot/art/runtime/sluice-b-body-paint-v1.png](../../versions/foxtrot/art/runtime/sluice-b-body-paint-v1.png)

### sluice-b-grid-reference-v1.png

![sluice-b-grid-reference-v1.png](../assets/d8/d82ec3abb7161434288c0d8fe7c740d7941354b71af6dc5a2311ca0769117493.png)

Live source: [versions/foxtrot/art/source/sluice-b-grid-reference-v1.png](../../versions/foxtrot/art/source/sluice-b-grid-reference-v1.png)

## Sources, prompts and reports

- [PLAN.md](../assets/6e/6e9d1a55bcba95797f189205713c46e69d1fc2ae30393dc98395209f3425f833.md.txt) — [versions/foxtrot/PLAN.md](../../versions/foxtrot/PLAN.md)
- [README.md](../assets/56/560b1f8652353381a5af02b631f33d5292b33669084288da6cc1fb1277628e10.md.txt) — [versions/foxtrot/README.md](../../versions/foxtrot/README.md)
- [all-eight-turns.json](../assets/6b/6b67087a4c0d38db11caa33faafa61f35346c90703c0d884b9f5d5f46742a744.json) — [versions/foxtrot/art/review/sluice-b-jaw-fit-v1/all-eight-turns.json](../../versions/foxtrot/art/review/sluice-b-jaw-fit-v1/all-eight-turns.json)
- [sluice_b_skin.gdshader](../assets/4e/4e97681f609b8e68bc9bef551c87db85652de619508196da080cb6b9dc81e3b0.gdshader) — [versions/foxtrot/sluice_b_skin.gdshader](../../versions/foxtrot/sluice_b_skin.gdshader)
- [snake_bandana_b.gd](../assets/fb/fb8f2876c1f4c4211b09062385e8259535451ff6fd2e70430635e5996a5d11e1.gd) — [versions/foxtrot/snake_bandana_b.gd](../../versions/foxtrot/snake_bandana_b.gd)
- [snake_renderer.gd](../assets/77/776321c263d2137164040d08e12e1f890aea98de45650955c1af1e649c55ecb0.gd) — [versions/foxtrot/snake_renderer.gd](../../versions/foxtrot/snake_renderer.gd)
- [capture_turn_gallery.gd](../assets/1d/1df62ee0b48ff166b03f151995180adc574210123a576b0278038d57982f2040.gd) — [versions/foxtrot/tools/capture_turn_gallery.gd](../../versions/foxtrot/tools/capture_turn_gallery.gd)
- [prepare_sluice_skin.gd](../assets/13/1336ca81873dd377855e206268207f78e56a7f5cbada9a405c78da86041cdbad.gd) — [versions/foxtrot/tools/prepare_sluice_skin.gd](../../versions/foxtrot/tools/prepare_sluice_skin.gd)

## Related documentation

- [Reference and native profile](../../versions/foxtrot/art/review/sluice-b-jaw-fit-v1/profile-comparison.png)
- [Revised eight-turn reel](../../versions/foxtrot/art/review/sluice-b-jaw-fit-v1/all-eight-turns.mp4)
- [Original turn gallery record](foxtrot-06-sluice-turn.md)

## Archive record

15 source files, 15 distinct file contents. [Entry metadata](../entries/foxtrot-07-b-jaw-fit.json) · [Snapshot hashes and provenance](../index.json)
