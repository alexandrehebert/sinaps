# Snake v11: fit the collar to the skull contour

[Main changelog](../../CHANGELOG.md) · [History guide](../README.md) · [Previous change](r21-10-snake-rear-join-v10.md) · [Next change](r21-12-snake-skull-collar-replay.md)

Register the rear bandana to the skull socket and curve its rim around the measured shoulders.

Status: review pending. Change date: 2026-11-29.

Files first archived on 2026-11-29. This page displays immutable snapshots; source links open working files.

## What changed

Measure each source skull silhouette eight pixels forward of the socket. Interpolate the transverse span with the head pose and wrap the rim around the rear shoulders. The skull occludes the overlapping fabric.

Use the neck tangent and original collar position toward profile views. Keep the body ribbon aligned with the registered head socket when the fabric is hidden.

## Verification

All 17 Godot suites and 27 tooling tests passed. Engine tests validate rear collar anchor and width plus 752 authored view-boundary states. Native macOS captures checked 32 authored headings and 64 turn samples with and without the bandana. The paired rear close-up was inspected. Artistic approval remains open.

```sh
SINAPS_CHECK_REPORT_DIR=/tmp/sinaps-skull-collar-check epsilon/tools/check_godot.sh
epsilon/tools/godot.sh --path epsilon --script res://tests/capture_snake_head_only.gd --audio-driver Dummy
python3 -m unittest discover -s history/tools -p 'test_*.py'
python3 -m unittest discover -s tools -p 'test_*.py'
python3 history/tools/history.py build
python3 tools/factory.py verify --session snake-skull-collar
```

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

## Sources, prompts and reports

- [COORDINATION.md](../assets/48/4882e6f2c28b27fbb93fde8686acaab24fa0f3d618a50c506c6975c3990d6311.md.txt) — [versions/epsilon/COORDINATION.md](../../versions/epsilon/COORDINATION.md)
- [PLAN.md](../assets/da/da62536db746b612a2bdb0626c198829350625af9caad7522e3e8b92df27df9b.md.txt) — [versions/epsilon/PLAN.md](../../versions/epsilon/PLAN.md)
- [README.md](../assets/e4/e4eab5e004f95332c1cd2025b835ae2223187171fc307e7900dcec94202472eb.md.txt) — [versions/epsilon/art/previews/round-30-skull-collar/README.md](../../versions/epsilon/art/previews/round-30-skull-collar/README.md)
- [godot-checks-v11.txt](../assets/60/6040a957b128ddf481f5b45a737d3fc125ad1bd03a77b2025a4aee799dea3035.txt) — [versions/epsilon/art/previews/round-30-skull-collar/godot-checks-v11.txt](../../versions/epsilon/art/previews/round-30-skull-collar/godot-checks-v11.txt)
- [native-checks-v11.json](../assets/6e/6ea192a76044317c6692461b396e2beaa559f9b9ed1e56b387bc26bef0d8d0ea.json) — [versions/epsilon/art/previews/round-30-skull-collar/native-checks-v11.json](../../versions/epsilon/art/previews/round-30-skull-collar/native-checks-v11.json)
- [snake_rig.gd](../assets/72/72c92f3abf5ca587b5d8f3a9939e7f51a5654eb2118b2ce95c8d19b12d3b8d9b.gd) — [versions/epsilon/presentation/snake_rig.gd](../../versions/epsilon/presentation/snake_rig.gd)
- [capture_snake_head_only.gd](../assets/e8/e872f29dfdfd782b150a2889f4f78668e6896eb65da84f80511c2c2936ef3375.gd) — [versions/epsilon/tests/capture_snake_head_only.gd](../../versions/epsilon/tests/capture_snake_head_only.gd)
- [test_snake_skin_cloth.gd](../assets/14/14cda6fb7ec0c47d4bd0123493649d2efc7aa9c73539ba8ec67b8e7c7e0b179f.gd) — [versions/epsilon/tests/test_snake_skin_cloth.gd](../../versions/epsilon/tests/test_snake_skin_cloth.gd)

## Archive record

13 source files, 13 distinct file contents. [Entry metadata](../entries/r21-11-snake-skull-collar-v11.json) · [Snapshot hashes and provenance](../index.json)
