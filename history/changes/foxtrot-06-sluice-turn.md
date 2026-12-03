# Rehearse all eight grid turns with neutral B

[Main changelog](../../CHANGELOG.md) · [History guide](../README.md) · [Previous change](foxtrot-05-flank-drape.md) · [Next change](foxtrot-07-b-jaw-fit.md)

Draw the raised green snake from the selected six-pose reference and capture every quarter turn in Godot with a five-cell body and a fitted saffron bandana.

Status: review pending. Change date: 2026-11-30.

Files first archived on 2026-11-30. This page displays immutable snapshots; source links open working files.

## What changed

Alexandre selected the six-pose east-to-south screenshot as the sole visual reference. The archived image is a byte-identical copy of the supplied attachment. Native B head artwork uses eight directional views and a continuous green ribbon with olive diamonds and a thin white belly. The flagstone atlas samples empty squares from the approved image.

The gallery samples a five-cell span of an orthogonal rail. Rounded elbows stay inside their tiles, the head anticipates the exit, and the tail follows the same rail. The initial and exit elbows are four cells apart, so exchanging corner arcs keeps the visible spine length consistent.

The fit reads the local neck rails. The triangular flap is sewn to B's anatomical right, with the knot and two ends on the left. Shading and clipping follow the projected depth of each attachment, while the near and far layers let the neck and skull occlude the far fabric. The gallery is an independent rehearsal scene.

```mermaid
flowchart LR
  Cells[Five adjacent cells] --> Rail[Orthogonal rail with rounded corner tiles]
  Rail --> Skin[Continuous skin mesh]
  Rail --> Head[Directional head with look-ahead]
  Skin --> Fit[Bandana mapped to neck cross-section]
  Fit --> Right[Triangle on right]
  Fit --> Left[Knot on left]
  Right --> Depth[Depth clipping in native viewport]
  Left --> Depth
```

## Verification

Native macOS Godot 4.6.3 captured and checked all eight turns across 816 frames. Every pose held five adjacent cells, the body stayed in the occupied lanes, and the measured rail length stayed within 0.001 pixels. The triangle and knot stayed on opposite sides with continuous anchor motion. The Foxtrot replay passed 720 poses and seven fruit contacts. The original rig passed 2,448 turn and bite fixtures. History and factory tests passed. The 960 × 600 MP4 decodes at 30 fps and runs for 27.2 seconds. This review covers the native macOS gallery. Artistic sign-off and other platforms remain open.

```sh
foxtrot/tools/Launch-foxtrot.command --headless --script res://tools/prepare_sluice_floor.gd
foxtrot/tools/Launch-foxtrot.command --headless --editor --import
foxtrot/tools/Launch-foxtrot.command --headless --script res://tools/check_game.gd
foxtrot/tools/Launch-foxtrot.command --headless --script res://tools/snake_rig_check.gd -- --original
foxtrot/tools/Launch-foxtrot.command --resolution 480x300 --disable-vsync --max-fps 120 --script res://tools/capture_turn_gallery.gd -- /private/tmp/sluice-b-v3/frames /Users/axoune/Projects/axoon/sinaps/foxtrot/art/review/sluice-b-turns-v3
swift -module-cache-path /private/tmp/foxtrot-swift-cache epsilon/tools/encode_coordination_video.swift /private/tmp/sluice-b-v3/frames foxtrot/art/review/sluice-b-turns-v3/all-eight-turns.mp4 30
python3 -m unittest discover -s history/tools -p 'test_*.py'
python3 -m unittest discover -s tools -p 'test_*.py'
python3 history/tools/history.py build
python3 tools/factory.py verify --session foxtrot-06-sluice-turn
```

## Videos

### all-eight-turns.mp4

<video controls preload="metadata" src="../assets/02/02e166ac78937ed2be123fde538daf9437ff6c985bed28c107f47e6dca468d45.mp4" poster="../assets/b7/b75dfa2e5c9f1a4fce8da10686e4481b9edb1162eabe7266cc2651c4796ee787.png"></video>

[Open video](../assets/02/02e166ac78937ed2be123fde538daf9437ff6c985bed28c107f47e6dca468d45.mp4)

Live source: [versions/foxtrot/art/review/sluice-b-turns-v3/all-eight-turns.mp4](../../versions/foxtrot/art/review/sluice-b-turns-v3/all-eight-turns.mp4)

## Images and artwork

### all-eight-turns.proof.png

![all-eight-turns.proof.png](../assets/b7/b75dfa2e5c9f1a4fce8da10686e4481b9edb1162eabe7266cc2651c4796ee787.png)

Live source: [versions/foxtrot/art/review/sluice-b-turns-v3/all-eight-turns.proof.png](../../versions/foxtrot/art/review/sluice-b-turns-v3/all-eight-turns.proof.png)

### exit-poses.png

![exit-poses.png](../assets/58/5816c0e5ae2f27e16b7b6f34f91bfd671f506245002b318dc85e15427fb1b96e.png)

Live source: [versions/foxtrot/art/review/sluice-b-turns-v3/exit-poses.png](../../versions/foxtrot/art/review/sluice-b-turns-v3/exit-poses.png)

### five-grid-cells.png

![five-grid-cells.png](../assets/41/412c02f7b75ca5fe7c24b351afb83b60b37bed1808519d3f05848996b6d9c209.png)

Live source: [versions/foxtrot/art/review/sluice-b-turns-v3/five-grid-cells.png](../../versions/foxtrot/art/review/sluice-b-turns-v3/five-grid-cells.png)

### sluice-b-floor-v1.png

![sluice-b-floor-v1.png](../assets/e4/e4e816ec7da7808f9af4bbe1a869502513890f0ec73b1e6f11aa1ad86ac2cf26.png)

Live source: [versions/foxtrot/art/runtime/sluice-b-floor-v1.png](../../versions/foxtrot/art/runtime/sluice-b-floor-v1.png)

### sluice-b-grid-reference-v1.png

![sluice-b-grid-reference-v1.png](../assets/d8/d82ec3abb7161434288c0d8fe7c740d7941354b71af6dc5a2311ca0769117493.png)

Live source: [versions/foxtrot/art/source/sluice-b-grid-reference-v1.png](../../versions/foxtrot/art/source/sluice-b-grid-reference-v1.png)

## Sources, prompts and reports

- [PLAN.md](../assets/c2/c24fc0531488441dbde1edab6b4dd5ea3a0f6118dc262bb05f31698e8b1ac437.md.txt) — [versions/foxtrot/PLAN.md](../../versions/foxtrot/PLAN.md)
- [README.md](../assets/1d/1d4d86d182ad5590b06138d5c525550084c2b9cb467d453958b4afbfd0f2162e.md.txt) — [versions/foxtrot/README.md](../../versions/foxtrot/README.md)
- [all-eight-turns.json](../assets/ee/ee43faa892dd494ba538c514f41c88f6ed6dd2dae87821e5f6d8448d42776937.json) — [versions/foxtrot/art/review/sluice-b-turns-v3/all-eight-turns.json](../../versions/foxtrot/art/review/sluice-b-turns-v3/all-eight-turns.json)
- [sluice_b_head.gd](../assets/37/37464d82ce7623ddb25106d2b92b299ea16b3ad5003272ce49fdcb5ba448993c.gd) — [versions/foxtrot/art/runtime/sluice_b_head.gd](../../versions/foxtrot/art/runtime/sluice_b_head.gd)
- [sluice_b_skin.gdshader](../assets/b0/b03766ba499fec73d3c0aa896984dd20e459794c2a05d3d41d7cdd60c8de9f54.gdshader) — [versions/foxtrot/sluice_b_skin.gdshader](../../versions/foxtrot/sluice_b_skin.gdshader)
- [snake_bandana_b.gd](../assets/e8/e891726894bf7bfa2b951c253192a325ebbcf968acbcac01f2d928905314a0a8.gd) — [versions/foxtrot/snake_bandana_b.gd](../../versions/foxtrot/snake_bandana_b.gd)
- [snake_renderer.gd](../assets/cb/cbd576b2b5adc90136499a13923d6d1c3cdfff3317549217c4d7e7797e514240.gd) — [versions/foxtrot/snake_renderer.gd](../../versions/foxtrot/snake_renderer.gd)
- [capture_turn_gallery.gd](../assets/93/931dc7964e53f0fcf8eefe9d5409b7d03a9531cf59e7211267293ccfe1254d51.gd) — [versions/foxtrot/tools/capture_turn_gallery.gd](../../versions/foxtrot/tools/capture_turn_gallery.gd)
- [prepare_sluice_floor.gd](../assets/c5/c52b1da33babcbfe9866a55647f51e9481a97468a42d085702c7ba1ff095342a.gd) — [versions/foxtrot/tools/prepare_sluice_floor.gd](../../versions/foxtrot/tools/prepare_sluice_floor.gd)
- [turn_gallery.gd](../assets/ee/ee9c24a20da80aece9c3b84931871412362a8c3b20da8ba9b0721c1d76ff1144.gd) — [versions/foxtrot/turn_gallery.gd](../../versions/foxtrot/turn_gallery.gd)
- [turn_gallery.tscn](../assets/76/7680625dfaa2f5e23f5ccd9fef90453499c1bbd3621448efb1fd03f730068bfa.tscn) — [versions/foxtrot/turn_gallery.tscn](../../versions/foxtrot/turn_gallery.tscn)
- [turn_gallery_path.gd](../assets/35/359416b189960b09488ba50f9387aaf06e78aac3f2e4e23ea4b731dde20f4a52.gd) — [versions/foxtrot/turn_gallery_path.gd](../../versions/foxtrot/turn_gallery_path.gd)

## Related documentation

- [All eight turns in slow motion](../../versions/foxtrot/art/review/sluice-b-turns-v3/all-eight-turns.mp4)
- [All eight exit poses](../../versions/foxtrot/art/review/sluice-b-turns-v3/exit-poses.png)
- [Five occupied cells highlighted](../../versions/foxtrot/art/review/sluice-b-turns-v3/five-grid-cells.png)
- [Run the turn gallery](../../versions/foxtrot/README.md)

## Archive record

18 source files, 18 distinct file contents. [Entry metadata](../entries/foxtrot-06-sluice-turn.json) · [Snapshot hashes and provenance](../index.json)
