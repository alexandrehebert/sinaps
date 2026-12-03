# Snake v6: redraw the head on a continuous turn pose

[Main changelog](../../CHANGELOG.md) · [History guide](../README.md) · [Previous change](r21-05-snake-continuity-v5.md) · [Next change](r21-07-snake-head-only-v7.md)

Register facial landmarks across all eight views and deform the scale texture and silhouette through each turn.

Status: review pending. Change date: 2026-11-29.

Files first archived on 2026-11-29. This page displays immutable snapshots; source links open working files.

## What changed

Move the muzzle, two eye sockets, jaw and crown in head-local coordinates before sampling the painted textures. The rear neck stays pinned to the shared path and the authored source poses remain intact.

Shape the intermediate silhouette to suppress the extra translucent edge where the warped paintings differ. The rig generates intermediate poses from the original art.

## Verification

All 17 Godot suites and 27 history and factory unit tests passed. Native macOS readback tested 16 boundaries, with 18 of 50,056 occupied pixels changing above tolerance immediately across a boundary. Disabling the deformation changes at least 1,528 pixels at each midpoint. All 189 tail center samples remain opaque. The 438-frame H.264 replay passed decode, dimension and duration checks at 24 fps. Artistic approval and live gameplay steering remain open.

```sh
SINAPS_CHECK_REPORT_DIR=/tmp/sinaps-head-turn-final epsilon/tools/check_godot.sh
epsilon/tools/godot.sh --path epsilon --script res://tests/capture_snake_head_turn.gd --audio-driver Dummy -- --record
epsilon/tools/godot.sh --path epsilon --script res://tests/capture_snake_head_turn.gd --audio-driver Dummy
/tmp/sinaps-turn-encode /tmp/sinaps-snake-head-turn-v6 epsilon/art/previews/round-25-snake-head-turn/snake-head-turn-v6.mp4 24
python3 -m unittest discover -s history/tools -p 'test_*.py'
python3 -m unittest discover -s tools -p 'test_*.py'
python3 history/tools/history.py build
python3 tools/factory.py verify --session snake-head-morph
```

## Videos

### snake-head-turn-v6.mp4

<video controls preload="metadata" src="../assets/97/97413996b7825191ec2c80cbdbefbbd7c71ea79f991e0654d7aa9ba7fe2d1772.mp4" poster="../assets/bd/bdf15c919edec0a51bde4f17291b0c4612fde1274f535c85f70ac6137419560f.png"></video>

[Open video](../assets/97/97413996b7825191ec2c80cbdbefbbd7c71ea79f991e0654d7aa9ba7fe2d1772.mp4)

Live source: [versions/epsilon/art/previews/round-25-snake-head-turn/snake-head-turn-v6.mp4](../../versions/epsilon/art/previews/round-25-snake-head-turn/snake-head-turn-v6.mp4)

## Images and artwork

### all-turn-boundaries-v6.png

![all-turn-boundaries-v6.png](../assets/e1/e11520d21bb2c0f75563c0bef4710002eafdf329a37caaec5472a5c240418293.png)

Live source: [versions/epsilon/art/previews/round-25-snake-head-turn/all-turn-boundaries-v6.png](../../versions/epsilon/art/previews/round-25-snake-head-turn/all-turn-boundaries-v6.png)

### length-1-tail-fit-v6.png

![length-1-tail-fit-v6.png](../assets/08/08b5eaa0e6b0327eadee1e3821a240b22469501fb4242083dfb30cadc8260ed0.png)

Live source: [versions/epsilon/art/previews/round-25-snake-head-turn/length-1-tail-fit-v6.png](../../versions/epsilon/art/previews/round-25-snake-head-turn/length-1-tail-fit-v6.png)

### length-3-tail-fit-v6.png

![length-3-tail-fit-v6.png](../assets/26/26e6a3057d1e96fb164bd1fa9e6bf7496c30b1373dbd2a8065196a700922672d.png)

Live source: [versions/epsilon/art/previews/round-25-snake-head-turn/length-3-tail-fit-v6.png](../../versions/epsilon/art/previews/round-25-snake-head-turn/length-3-tail-fit-v6.png)

### length-6-tail-fit-v6.png

![length-6-tail-fit-v6.png](../assets/81/814e1c1f2fe50165be11d81dc23f0b746f5460569dc5294f2dbdf8fefbf7ccc3.png)

Live source: [versions/epsilon/art/previews/round-25-snake-head-turn/length-6-tail-fit-v6.png](../../versions/epsilon/art/previews/round-25-snake-head-turn/length-6-tail-fit-v6.png)

### route-0-head-blend-v6.png

![route-0-head-blend-v6.png](../assets/be/be1e205d48d602e264e03c33ff859556bce66a54acc9cf1c3822fcbe8fb03f8b.png)

Live source: [versions/epsilon/art/previews/round-25-snake-head-turn/route-0-head-blend-v6.png](../../versions/epsilon/art/previews/round-25-snake-head-turn/route-0-head-blend-v6.png)

### route-1-head-blend-v6.png

![route-1-head-blend-v6.png](../assets/8f/8f5ebadb025beeb53d89d2d255e5fb5266282ac735a31a6f3fb9262e5ad8de61.png)

Live source: [versions/epsilon/art/previews/round-25-snake-head-turn/route-1-head-blend-v6.png](../../versions/epsilon/art/previews/round-25-snake-head-turn/route-1-head-blend-v6.png)

### snake-head-turn-v6.proof.png

![snake-head-turn-v6.proof.png](../assets/bd/bdf15c919edec0a51bde4f17291b0c4612fde1274f535c85f70ac6137419560f.png)

Live source: [versions/epsilon/art/previews/round-25-snake-head-turn/snake-head-turn-v6.proof.png](../../versions/epsilon/art/previews/round-25-snake-head-turn/snake-head-turn-v6.proof.png)

## Sources, prompts and reports

- [COORDINATION.md](../assets/1b/1bdb17fbb4be06288f8c08f01ecd3b8f82d6db31aa2cb60bf5f4cf65ac4e440a.md.txt) — [versions/epsilon/COORDINATION.md](../../versions/epsilon/COORDINATION.md)
- [PLAN.md](../assets/e2/e222396116379e027f7064afd1e8ece87fddc20c510ca7ffedbe93acd8e43500.md.txt) — [versions/epsilon/PLAN.md](../../versions/epsilon/PLAN.md)
- [README.md](../assets/8c/8c29cc60c9f6f40e3ad3eadb8cb941625a457468ab42d8495d83dabdbb366645.md.txt) — [versions/epsilon/art/previews/round-25-snake-head-turn/README.md](../../versions/epsilon/art/previews/round-25-snake-head-turn/README.md)
- [godot-checks-v6.txt](../assets/39/39ad298f3f9c0fd45d1cd284154c3099ba38c1093bd12a419e6eb0690e12ec6c.txt) — [versions/epsilon/art/previews/round-25-snake-head-turn/godot-checks-v6.txt](../../versions/epsilon/art/previews/round-25-snake-head-turn/godot-checks-v6.txt)
- [native-checks-v6.json](../assets/f7/f7d8da37c4fc400cba420d9192d0e4a6d3328e1e7cf3c75ce1a23de87d3c0027.json) — [versions/epsilon/art/previews/round-25-snake-head-turn/native-checks-v6.json](../../versions/epsilon/art/previews/round-25-snake-head-turn/native-checks-v6.json)
- [snake-head-turn-v6.json](../assets/46/4650ab242194c93d46d217f586cf0d46d5a6cff3924a105c9c9d9d52738d0181.json) — [versions/epsilon/art/previews/round-25-snake-head-turn/snake-head-turn-v6.json](../../versions/epsilon/art/previews/round-25-snake-head-turn/snake-head-turn-v6.json)
- [snake_neck.gdshader](../assets/39/39b6fdbf7abb51f9f90b22f2a010477a5b258fd707c29a96560bc00b201a7bc6.gdshader) — [versions/epsilon/presentation/snake_neck.gdshader](../../versions/epsilon/presentation/snake_neck.gdshader)
- [snake_rig.gd](../assets/86/86c1bcece4546aae43f2604405de0de4f744af3249fbfce8d4689154cc43dfbc.gd) — [versions/epsilon/presentation/snake_rig.gd](../../versions/epsilon/presentation/snake_rig.gd)
- [capture_snake_head_turn.gd](../assets/68/68b72e0ebcaefc590924a6b92680ecb93f72440c8f8e98e3166fc81bb63dccfe.gd) — [versions/epsilon/tests/capture_snake_head_turn.gd](../../versions/epsilon/tests/capture_snake_head_turn.gd)

## Archive record

17 source files, 17 distinct file contents. [Entry metadata](../entries/r21-06-snake-head-turn-v6.json) · [Snapshot hashes and provenance](../index.json)
