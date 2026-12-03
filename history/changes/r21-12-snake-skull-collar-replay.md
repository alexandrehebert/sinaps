# Snake v11: dressed and bare turn replay

[Main changelog](../../CHANGELOG.md) · [History guide](../README.md) · [Previous change](r21-11-snake-skull-collar-v11.md) · [Next change](r21-13-snake-front-seam-v12.md)

Record the skull-fitted collar alongside the bare neck through both turn routes.

Status: review pending. Change date: 2026-11-29.

Files first archived on 2026-11-29. This page displays immutable snapshots; source links open working files.

## What changed

Record the skull-fitted collar alongside the bare neck through both turn routes.

## Verification

Native Godot confirmed 32 authored angles and 64 dressed and bare turn samples. The native encoder verified the 876-frame H.264 replay at 640 × 320 and 24 fps, with a decoded duration of 36.5 seconds. The video records the v11 visual state for review.

```sh
epsilon/tools/godot.sh --path epsilon --script res://tests/capture_snake_head_only.gd --audio-driver Dummy -- --record
/tmp/sinaps-turn-encode /tmp/sinaps-head-only-v11 epsilon/art/previews/round-30-skull-collar/skull-collar-turns-v11.mp4 24
python3 history/tools/history.py build
python3 tools/factory.py verify --session snake-skull-collar-replay
```

## Videos

### skull-collar-turns-v11.mp4

<video controls preload="metadata" src="../assets/60/60f2ef017bcce3364da6afe9218e96400c3aa2ce395b41fb69d4c8dd032a5e98.mp4" poster="../assets/65/65fad5580ba4d75ed0ce66452bcd92de454e1d34a083bcc64c6bb202ae570b68.png"></video>

[Open video](../assets/60/60f2ef017bcce3364da6afe9218e96400c3aa2ce395b41fb69d4c8dd032a5e98.mp4)

Live source: [versions/epsilon/art/previews/round-30-skull-collar/skull-collar-turns-v11.mp4](../../versions/epsilon/art/previews/round-30-skull-collar/skull-collar-turns-v11.mp4)

## Images and artwork

### directions-bandana-v11.png

![directions-bandana-v11.png](../assets/82/82fff17b4f5523c04fa23392940fb6704480e3f59399d32a1c7e87ca838dfe33.png)

Live source: [versions/epsilon/art/previews/round-30-skull-collar/directions-bandana-v11.png](../../versions/epsilon/art/previews/round-30-skull-collar/directions-bandana-v11.png)

### directions-bare-v11.png

![directions-bare-v11.png](../assets/59/59c777ad342fce2d527e42c5d5549be349a286d7f192d10a148a9a5a4789217f.png)

Live source: [versions/epsilon/art/previews/round-30-skull-collar/directions-bare-v11.png](../../versions/epsilon/art/previews/round-30-skull-collar/directions-bare-v11.png)

### rear-neck-fit-v11.png

![rear-neck-fit-v11.png](../assets/e2/e2761dd74e3852f4e1486423becdf6a29fea3c65827a37df330a8052c7ea76b5.png)

Live source: [versions/epsilon/art/previews/round-30-skull-collar/rear-neck-fit-v11.png](../../versions/epsilon/art/previews/round-30-skull-collar/rear-neck-fit-v11.png)

### route-0-turns-v11.png

![route-0-turns-v11.png](../assets/fd/fd6ca72d7cc9a8299ff7780e9fcb686f6588eb299c45a10b2680dec40bfede5e.png)

Live source: [versions/epsilon/art/previews/round-30-skull-collar/route-0-turns-v11.png](../../versions/epsilon/art/previews/round-30-skull-collar/route-0-turns-v11.png)

### route-1-turns-v11.png

![route-1-turns-v11.png](../assets/19/19bbe8c4dfe19d9ba3803c70792a2c5b9fbdcc268f7d54d41ff49907496cfb79.png)

Live source: [versions/epsilon/art/previews/round-30-skull-collar/route-1-turns-v11.png](../../versions/epsilon/art/previews/round-30-skull-collar/route-1-turns-v11.png)

### skull-collar-turns-v11.proof.png

![skull-collar-turns-v11.proof.png](../assets/65/65fad5580ba4d75ed0ce66452bcd92de454e1d34a083bcc64c6bb202ae570b68.png)

Live source: [versions/epsilon/art/previews/round-30-skull-collar/skull-collar-turns-v11.proof.png](../../versions/epsilon/art/previews/round-30-skull-collar/skull-collar-turns-v11.proof.png)

## Sources, prompts and reports

- [README.md](../assets/c2/c2c90e0ac14396a59136c2ef29006cfe83f70587b69bc8832c75f3d84ceed05a.md.txt) — [versions/epsilon/art/previews/round-30-skull-collar/README.md](../../versions/epsilon/art/previews/round-30-skull-collar/README.md)
- [godot-checks-v11.txt](../assets/60/6040a957b128ddf481f5b45a737d3fc125ad1bd03a77b2025a4aee799dea3035.txt) — [versions/epsilon/art/previews/round-30-skull-collar/godot-checks-v11.txt](../../versions/epsilon/art/previews/round-30-skull-collar/godot-checks-v11.txt)
- [native-checks-v11.json](../assets/6e/6ea192a76044317c6692461b396e2beaa559f9b9ed1e56b387bc26bef0d8d0ea.json) — [versions/epsilon/art/previews/round-30-skull-collar/native-checks-v11.json](../../versions/epsilon/art/previews/round-30-skull-collar/native-checks-v11.json)
- [skull-collar-turns-v11.json](../assets/e6/e68daf5f5f6dc54d2ac6d21b5e48116d259ff223e64252db63f63576ac784b42.json) — [versions/epsilon/art/previews/round-30-skull-collar/skull-collar-turns-v11.json](../../versions/epsilon/art/previews/round-30-skull-collar/skull-collar-turns-v11.json)

## Archive record

11 source files, 11 distinct file contents. [Entry metadata](../entries/r21-12-snake-skull-collar-replay.json) · [Snapshot hashes and provenance](../index.json)
