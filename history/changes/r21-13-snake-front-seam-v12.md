# Snake v12: remove the intermittent black neck stripe

[Main changelog](../../CHANGELOG.md) · [History guide](../README.md) · [Previous change](r21-12-snake-skull-collar-replay.md) · [Next change](r21-14-snake-bandana-head-lock-v13.md)

Sample overhead scales directly from the body strip so crossing vertical cannot expose black texels.

Status: review pending. Change date: 2026-11-29.

Files first archived on 2026-11-29. This page displays immutable snapshots; source links open working files.

## What changed

The black line was reproduced in a southbound feeding pose and isolated to the opaque body layer. The profile row changes sides on the vertical tangent and its interpolated values could read outside the overhead paint.

Derive the overhead sample row from the transverse strip UV and retain profile shading for side views. The matched native comparison shows the old sampling and the corrected sampling at the same time on the same route.

## Verification

All 17 Godot suites and 27 tooling tests passed. The native macOS readback checked 54 southbound feeding frames and found zero black pixels in the sampled opaque neck rows. The reproduced frame was inspected with and without the bandana. Artistic review remains open.

```sh
SINAPS_CHECK_REPORT_DIR=/tmp/sinaps-front-check epsilon/tools/check_godot.sh
epsilon/tools/godot.sh --path epsilon --script res://tests/capture_snake_front_seam.gd --audio-driver Dummy
python3 -m unittest discover -s history/tools -p 'test_*.py'
python3 -m unittest discover -s tools -p 'test_*.py'
python3 history/tools/history.py build
python3 tools/factory.py verify --session snake-front-seam
```

## Images and artwork

### front-seam-before-v12.png

![front-seam-before-v12.png](../assets/8d/8db91d23788356e942d59c0065d536b04f2efa78aef4764a337dbb777d75a00e.png)

Live source: [versions/epsilon/art/previews/round-31-front-seam/front-seam-before-v12.png](../../versions/epsilon/art/previews/round-31-front-seam/front-seam-before-v12.png)

### front-seam-comparison-v12.png

![front-seam-comparison-v12.png](../assets/3f/3f67cdccb982bb89d33c57684bb72a5e8022d6a677a0efc42a0c0685b2f87aaa.png)

Live source: [versions/epsilon/art/previews/round-31-front-seam/front-seam-comparison-v12.png](../../versions/epsilon/art/previews/round-31-front-seam/front-seam-comparison-v12.png)

### front-seam-dressed-v12.png

![front-seam-dressed-v12.png](../assets/ab/abb474c54bb87433ea7531c7c256c31e886619ac2b639d5d5f0b11215cf407b6.png)

Live source: [versions/epsilon/art/previews/round-31-front-seam/front-seam-dressed-v12.png](../../versions/epsilon/art/previews/round-31-front-seam/front-seam-dressed-v12.png)

### front-seam-fixed-v12.png

![front-seam-fixed-v12.png](../assets/f0/f07ec130bddf1dd4c1f001a9eb4a8f62fbc7b943c293a70d31dbdd10e5dc9ce1.png)

Live source: [versions/epsilon/art/previews/round-31-front-seam/front-seam-fixed-v12.png](../../versions/epsilon/art/previews/round-31-front-seam/front-seam-fixed-v12.png)

## Sources, prompts and reports

- [COORDINATION.md](../assets/36/36a105a01e9944c8a8a5c416bbf87675f8e1e45a96c92a9fb377e3440aa3aed8.md.txt) — [versions/epsilon/COORDINATION.md](../../versions/epsilon/COORDINATION.md)
- [PLAN.md](../assets/04/046c7ed1d2c33a5efcf938abc816cdcab32f282ecbfebce6179af1b3d7e82db6.md.txt) — [versions/epsilon/PLAN.md](../../versions/epsilon/PLAN.md)
- [README.md](../assets/f4/f4d9dfacd01623c56836b6a0f318f46050b6b46d6fc0f4ff62d55e5f6f1019c0.md.txt) — [versions/epsilon/art/previews/round-31-front-seam/README.md](../../versions/epsilon/art/previews/round-31-front-seam/README.md)
- [godot-checks-v12.txt](../assets/60/6040a957b128ddf481f5b45a737d3fc125ad1bd03a77b2025a4aee799dea3035.txt) — [versions/epsilon/art/previews/round-31-front-seam/godot-checks-v12.txt](../../versions/epsilon/art/previews/round-31-front-seam/godot-checks-v12.txt)
- [native-seam-check-v12.json](../assets/79/796481244ed5dfd193474c36dd63929c01c673a79dfefeaf70b5c07f26e3729e.json) — [versions/epsilon/art/previews/round-31-front-seam/native-seam-check-v12.json](../../versions/epsilon/art/previews/round-31-front-seam/native-seam-check-v12.json)
- [snake_neck.gdshader](../assets/79/791927bf72c28f3860ea1f76322f35b5794a0e23821e745085ef952db36712a3.gdshader) — [versions/epsilon/presentation/snake_neck.gdshader](../../versions/epsilon/presentation/snake_neck.gdshader)
- [snake_skin.gdshader](../assets/f6/f6bd55791c71e6a6f533d14ee2278c1cc11d107d2d5ceb0909e7e2615f872a52.gdshader) — [versions/epsilon/presentation/snake_skin.gdshader](../../versions/epsilon/presentation/snake_skin.gdshader)
- [snake_skin_palette.gdshaderinc](../assets/46/468b799b87a97efd26c2be4c976dfd1bf57380aea0729ba221fbb49a08b60e4f.gdshaderinc) — [versions/epsilon/presentation/snake_skin_palette.gdshaderinc](../../versions/epsilon/presentation/snake_skin_palette.gdshaderinc)
- [capture_snake_front_seam.gd](../assets/3e/3e69ba1105d42a0802af4e852ab2968ccd67a585e3e9d3927c25f6ae9a8cc512.gd) — [versions/epsilon/tests/capture_snake_front_seam.gd](../../versions/epsilon/tests/capture_snake_front_seam.gd)

## Archive record

13 source files, 13 distinct file contents. [Entry metadata](../entries/r21-13-snake-front-seam-v12.json) · [Snapshot hashes and provenance](../index.json)
