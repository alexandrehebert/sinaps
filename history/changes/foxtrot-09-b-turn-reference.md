# Build B’s chronological frame reference for every turn

[Main changelog](../../CHANGELOG.md) · [History guide](../README.md) · [Previous change](foxtrot-08-exact-b-poses.md) · [Next change](epsilon-workflow-scope.md)

Source-painted head and cloth layers follow one five-cell rail through every recorded pose of all eight legal quarter turns.

Status: review pending. Change date: 2026-11-30.

Files first archived on 2026-11-30. This page displays immutable snapshots; source links open working files.

## What changed

Alexandre requested a chronological image for each position, with each new pose following directly from the previous one. Each sequence advances the previous pose by one native pixel along the same orthogonal rail. Each sheet contains 97 poses and the frame index records adjacency, path position, heading and the two cloth attachment points.

The east, southeast and south head paint and the two bandana pieces are sampled from the approved screenshot. Bare-skin symmetry and derived rear crown views supply the missing headings. A row-based reprojection carries head contours between authored views at native scale. The right-hand flap and left-hand knot keep their own fitted anchors, with separate depth clipping through a turn.

The turn reference is a Godot review scene, with frame stepping and optional grid and anchor overlays. The original six pictured poses are available in the source-scale review player.

```mermaid
flowchart LR
  Previous[Previous pose] --> Rail[Advance one native pixel along the rail]
  Rail --> Five[Five occupied grid cells]
  Rail --> Mesh[Continuous body mesh]
  Rail --> Skull[Heading and registered head art]
  Mesh --> Neck[Fitted throat cross-section]
  Neck --> Right[Right triangle anchor]
  Neck --> Left[Left knot anchor]
  Right --> Image[Render and verify frame]
  Left --> Image
  Skull --> Image
  Five --> Image
```

## Verification

Native macOS Godot 4.6.3 rendered and checked 776 poses, 97 per turn. Every pose held five unique, edge-adjacent occupied cells, and the head and tail moved at most 1.000 native pixels per step. The sewn points remained on opposite anatomical sides, with at most 1.515 pixels of projected motion per step. The 840-frame MP4 decoded at 960 × 600, 24 fps and 35 seconds. The replay and original rig checks passed 720 and 2,448 poses respectively. The 27 history and factory unit tests passed. The derived art is ready for visual review. Verification covers native macOS.

```sh
foxtrot/tools/Launch-foxtrot.command --headless --script res://tools/prepare_sluice_turn_heads.gd
foxtrot/tools/Launch-foxtrot.command --headless --script res://tools/prepare_sluice_turn_cloth.gd
foxtrot/tools/Launch-foxtrot.command --headless --editor --import
foxtrot/tools/Launch-foxtrot.command --headless --script res://tools/check_game.gd
foxtrot/tools/Launch-foxtrot.command --headless --script res://tools/snake_rig_check.gd -- --original
foxtrot/tools/Launch-foxtrot.command --resolution 480x300 --disable-vsync --max-fps 120 --script res://tools/capture_turn_reference.gd -- /private/tmp/foxtrot-b-reference-final/frames /private/tmp/foxtrot-b-reference-final/review
swift -module-cache-path /private/tmp/foxtrot-swift-cache epsilon/tools/encode_coordination_video.swift /private/tmp/foxtrot-b-reference-final/frames foxtrot/art/review/sluice-b-turn-reference-v1/all-eight-turns.mp4 24
python3 -m unittest discover -s history/tools -p 'test_*.py'
python3 -m unittest discover -s tools -p 'test_*.py'
python3 history/tools/history.py build
python3 tools/factory.py verify --session foxtrot-09-b-turn-reference
```

## Videos

### all-eight-turns.mp4

<video controls preload="metadata" src="../assets/43/434f775e2392b5ef55bc69b1acb494f0bb13cf38d6d6c01d891dee66c4fcf410.mp4" poster="../assets/53/532d7d5f13d15fb7aa600f1f20787219672d1d4e3e3d160c432dc61550d93b02.png"></video>

[Open video](../assets/43/434f775e2392b5ef55bc69b1acb494f0bb13cf38d6d6c01d891dee66c4fcf410.mp4)

Live source: [versions/foxtrot/art/review/sluice-b-turn-reference-v1/all-eight-turns.mp4](../../versions/foxtrot/art/review/sluice-b-turn-reference-v1/all-eight-turns.mp4)

## Images and artwork

### all-eight-turns.proof.png

![all-eight-turns.proof.png](../assets/53/532d7d5f13d15fb7aa600f1f20787219672d1d4e3e3d160c432dc61550d93b02.png)

Live source: [versions/foxtrot/art/review/sluice-b-turn-reference-v1/all-eight-turns.proof.png](../../versions/foxtrot/art/review/sluice-b-turn-reference-v1/all-eight-turns.proof.png)

### east-north.png

![east-north.png](../assets/d5/d5cd9d1ff9bb615bae8aff892316633db59bf1fc1adcb1a0f9251c5be43f59a7.png)

Live source: [versions/foxtrot/art/review/sluice-b-turn-reference-v1/east-north.png](../../versions/foxtrot/art/review/sluice-b-turn-reference-v1/east-north.png)

### east-south.png

![east-south.png](../assets/e7/e73fc268d413baeb5b6bc847a9c992d49c223b3093b77aec5ea5a757effc8ca8.png)

Live source: [versions/foxtrot/art/review/sluice-b-turn-reference-v1/east-south.png](../../versions/foxtrot/art/review/sluice-b-turn-reference-v1/east-south.png)

### grid-and-anchors.png

![grid-and-anchors.png](../assets/3d/3d88f6ccabcd1637f3faba88f7e6bfa2d673736a174da0acac7532781f6bfad7.png)

Live source: [versions/foxtrot/art/review/sluice-b-turn-reference-v1/grid-and-anchors.png](../../versions/foxtrot/art/review/sluice-b-turn-reference-v1/grid-and-anchors.png)

### north-east.png

![north-east.png](../assets/df/df820fc26e5c4d65c141d0f362c0e43cc64a44f4fef510fe9f8ff7329d697311.png)

Live source: [versions/foxtrot/art/review/sluice-b-turn-reference-v1/north-east.png](../../versions/foxtrot/art/review/sluice-b-turn-reference-v1/north-east.png)

### north-west.png

![north-west.png](../assets/ab/abe8f739761e7ab450d30e0d2691cf27eb3b49a0d083c7d7b2085b6e3438d5b6.png)

Live source: [versions/foxtrot/art/review/sluice-b-turn-reference-v1/north-west.png](../../versions/foxtrot/art/review/sluice-b-turn-reference-v1/north-west.png)

### south-east.png

![south-east.png](../assets/ce/cebddd0c7def6cf5cdf95ddc99bf8578956bd4f692ada09add2dbba646a6ff00.png)

Live source: [versions/foxtrot/art/review/sluice-b-turn-reference-v1/south-east.png](../../versions/foxtrot/art/review/sluice-b-turn-reference-v1/south-east.png)

### south-west.png

![south-west.png](../assets/2a/2ad9b856c35b094d7c64f6e1979c33feafa70219bee3927d8b312a55e22c2bd7.png)

Live source: [versions/foxtrot/art/review/sluice-b-turn-reference-v1/south-west.png](../../versions/foxtrot/art/review/sluice-b-turn-reference-v1/south-west.png)

### west-north.png

![west-north.png](../assets/13/133a0e2141a01d7506fbfcff54ef95001c44a6e74f5be2ae8d4084140bf9681c.png)

Live source: [versions/foxtrot/art/review/sluice-b-turn-reference-v1/west-north.png](../../versions/foxtrot/art/review/sluice-b-turn-reference-v1/west-north.png)

### west-south.png

![west-south.png](../assets/61/612ad66a861a3dbb65dbba9c181962b95f7d312d51c6235c5564da10701141fb.png)

Live source: [versions/foxtrot/art/review/sluice-b-turn-reference-v1/west-south.png](../../versions/foxtrot/art/review/sluice-b-turn-reference-v1/west-south.png)

### sluice-b-sequential-cloth-v1.png

![sluice-b-sequential-cloth-v1.png](../assets/d1/d1a46161faaba1070f3e54724879dcb61e992335782da49cd362ad872dcedfa1.png)

Live source: [versions/foxtrot/art/runtime/sluice-b-sequential-cloth-v1.png](../../versions/foxtrot/art/runtime/sluice-b-sequential-cloth-v1.png)

### sluice-b-sequential-heads-v1.png

![sluice-b-sequential-heads-v1.png](../assets/80/80e845d6780f8670b68c4ae4eefa6289366b9693c08a6bf59de9813c8e1a8028.png)

Live source: [versions/foxtrot/art/runtime/sluice-b-sequential-heads-v1.png](../../versions/foxtrot/art/runtime/sluice-b-sequential-heads-v1.png)

### sluice-b-grid-reference-v1.png

![sluice-b-grid-reference-v1.png](../assets/d8/d82ec3abb7161434288c0d8fe7c740d7941354b71af6dc5a2311ca0769117493.png)

Live source: [versions/foxtrot/art/source/sluice-b-grid-reference-v1.png](../../versions/foxtrot/art/source/sluice-b-grid-reference-v1.png)

## Sources, prompts and reports

- [PLAN.md](../assets/ad/ad31f2b4803586b361d476a856e8ae4aa62f4482c55f4ab2720ed97b039a7421.md.txt) — [versions/foxtrot/PLAN.md](../../versions/foxtrot/PLAN.md)
- [README.md](../assets/a0/a0494482e51eaf080e86170a2f576590675b7439dd5ffa91f3432e945ffd3d92.md.txt) — [versions/foxtrot/README.md](../../versions/foxtrot/README.md)
- [README.md](../assets/25/256d3ea5bac67c5027fa03894836c81cae10841f4f73883054b0d3dd658a5a53.md.txt) — [versions/foxtrot/art/review/sluice-b-turn-reference-v1/README.md](../../versions/foxtrot/art/review/sluice-b-turn-reference-v1/README.md)
- [all-eight-turns.json](../assets/df/df4cfb8d49eb5d3ecaf5c4955d9feb411b3489d73bc0d678bf8a0afae7780509.json) — [versions/foxtrot/art/review/sluice-b-turn-reference-v1/all-eight-turns.json](../../versions/foxtrot/art/review/sluice-b-turn-reference-v1/all-eight-turns.json)
- [frame-index.json](../assets/0b/0bb32c6c93178d9a8a6c7c940a253bc5a6871817797da7c47a9bbbe44e7ef2ed.json) — [versions/foxtrot/art/review/sluice-b-turn-reference-v1/frame-index.json](../../versions/foxtrot/art/review/sluice-b-turn-reference-v1/frame-index.json)
- [sluice_head_transition.gd](../assets/49/49c08ccfcda42507a02829d411c8991d9902912a8a35dfc91f3697212975fd2a.gd) — [versions/foxtrot/art/runtime/sluice_head_transition.gd](../../versions/foxtrot/art/runtime/sluice_head_transition.gd)
- [snake_bandana_reference.gd](../assets/eb/eb3e71fb051ce796d5e6ba98bded69c706cecf9345d38209c2c0ded975787d56.gd) — [versions/foxtrot/snake_bandana_reference.gd](../../versions/foxtrot/snake_bandana_reference.gd)
- [snake_renderer.gd](../assets/1a/1ae70e013ca8fdae54c70e9a63a96129fc94c7f352a06f4233d14864257659b2.gd) — [versions/foxtrot/snake_renderer.gd](../../versions/foxtrot/snake_renderer.gd)
- [capture_turn_reference.gd](../assets/e4/e4a6653c997b55bca56d5ded4af5f4af7fce3f8990fc0836469f090f6204bc0f.gd) — [versions/foxtrot/tools/capture_turn_reference.gd](../../versions/foxtrot/tools/capture_turn_reference.gd)
- [prepare_sluice_turn_cloth.gd](../assets/d5/d5fdc5c771b1c37e1bfbe7379723e5ae6e0a93d804d6abc5017266261c5f365d.gd) — [versions/foxtrot/tools/prepare_sluice_turn_cloth.gd](../../versions/foxtrot/tools/prepare_sluice_turn_cloth.gd)
- [prepare_sluice_turn_heads.gd](../assets/a2/a2efd03e2d22e498f059e16fb4c5bf20b1e83bd63844950fff3e4277b27ded5c.gd) — [versions/foxtrot/tools/prepare_sluice_turn_heads.gd](../../versions/foxtrot/tools/prepare_sluice_turn_heads.gd)
- [turn_reference.gd](../assets/b9/b9704a4b274a800c79de07afc47729ed12e81f8edf55ddf196b87dbb7f71752e.gd) — [versions/foxtrot/turn_reference.gd](../../versions/foxtrot/turn_reference.gd)
- [turn_reference.tscn](../assets/64/648480161031d1ffa82e39d7c69ac69e0490442332bbf9c87b2ff40b661dcc0c.tscn) — [versions/foxtrot/turn_reference.tscn](../../versions/foxtrot/turn_reference.tscn)
- [turn_reference_sequence.gd](../assets/8a/8adb9ab387a785bd49a5c820de5f7bfeb9d96669f74a83a99b359c6edd8ad45b.gd) — [versions/foxtrot/turn_reference_sequence.gd](../../versions/foxtrot/turn_reference_sequence.gd)

## Related documentation

- [All eight chronological turn sheets](../../versions/foxtrot/art/review/sluice-b-turn-reference-v1/README.md)
- [Turn playback](../../versions/foxtrot/art/review/sluice-b-turn-reference-v1/all-eight-turns.mp4)
- [Five-cell grid and cloth anchors](../../versions/foxtrot/art/review/sluice-b-turn-reference-v1/grid-and-anchors.png)
- [Godot frame review scene](../../versions/foxtrot/turn_reference.tscn)

## Archive record

28 source files, 28 distinct file contents. [Entry metadata](../entries/foxtrot-09-b-turn-reference.json) · [Snapshot hashes and provenance](../index.json)
