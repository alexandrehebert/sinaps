# Snake v8: keep neck width and wrap the bandana

[Main changelog](../../CHANGELOG.md) · [History guide](../README.md) · [Previous change](r21-07-snake-head-only-v7.md) · [Next change](r21-09-snake-bandana-v9.md)

Keep the exposed neck at body width up to the skull and curve the collar around the neck in overhead views.

Status: review pending. Change date: 2026-11-29.

Files first archived on 2026-11-29. This page displays immutable snapshots; source links open working files.

## What changed

Move the start of the taper from 10 px before the skull socket to the socket itself. The front strip tapers underneath the skull.

Curve the collar center forward in overhead views and bring the sides closer to the neck. The cloth tips retain the shared collar projection and exact attachment vertices.

## Verification

All 17 Godot suites and 27 history and factory unit tests passed. Native macOS readback passed at 32 authored angles and 64 paired dressed and bare turn poses, with at least 145 shared head and neck pixels at every sampled join. The paired rear close-up was reviewed. Artistic approval remains open.

```sh
SINAPS_CHECK_REPORT_DIR=/tmp/sinaps-collar-check epsilon/tools/check_godot.sh
epsilon/tools/godot.sh --path epsilon --script res://tests/capture_snake_head_only.gd --audio-driver Dummy
python3 -m unittest discover -s history/tools -p 'test_*.py'
python3 -m unittest discover -s tools -p 'test_*.py'
python3 history/tools/history.py build
python3 tools/factory.py verify --session snake-collar-fit
```

## Images and artwork

### directions-bandana-v8.png

![directions-bandana-v8.png](../assets/63/6318f736a5e7ebd2a3d6f4dade92c12f153ecc31247c33b561bf08c9d0e4d9c6.png)

Live source: [versions/epsilon/art/previews/round-27-snake-collar/directions-bandana-v8.png](../../versions/epsilon/art/previews/round-27-snake-collar/directions-bandana-v8.png)

### directions-bare-v8.png

![directions-bare-v8.png](../assets/ed/ed73db94583330f9a1cbe39083a3e3a90d70edb4d8eea0ae7ba0b88859794fba.png)

Live source: [versions/epsilon/art/previews/round-27-snake-collar/directions-bare-v8.png](../../versions/epsilon/art/previews/round-27-snake-collar/directions-bare-v8.png)

### rear-neck-fit-v8.png

![rear-neck-fit-v8.png](../assets/07/07d08e94429fb443506f6552daafd6770781e25c17b611f9c5cd73abc282c218.png)

Live source: [versions/epsilon/art/previews/round-27-snake-collar/rear-neck-fit-v8.png](../../versions/epsilon/art/previews/round-27-snake-collar/rear-neck-fit-v8.png)

### route-0-turns-v8.png

![route-0-turns-v8.png](../assets/ca/ca68e46cbd85f04c173bd589eb2e05134a30155ffea4f6c7259e4c22c5da4bfd.png)

Live source: [versions/epsilon/art/previews/round-27-snake-collar/route-0-turns-v8.png](../../versions/epsilon/art/previews/round-27-snake-collar/route-0-turns-v8.png)

### route-1-turns-v8.png

![route-1-turns-v8.png](../assets/f6/f683592291872afaaca2032adaf02dc5a754e087bd89452c0454c52b5375162e.png)

Live source: [versions/epsilon/art/previews/round-27-snake-collar/route-1-turns-v8.png](../../versions/epsilon/art/previews/round-27-snake-collar/route-1-turns-v8.png)

## Sources, prompts and reports

- [COORDINATION.md](../assets/cf/cf274277d5f96cf45b0105da5367af77fa5e13d7fe45bd6c70fb8e77b1715215.md.txt) — [versions/epsilon/COORDINATION.md](../../versions/epsilon/COORDINATION.md)
- [PLAN.md](../assets/f7/f710df47d3f210630a81f0584b5dd785968a7818f5c8a9f11b71887bddce81a3.md.txt) — [versions/epsilon/PLAN.md](../../versions/epsilon/PLAN.md)
- [README.md](../assets/82/823da58a53563c10bcb6b6bfdc05e9ac521041db2a588d4208cc067641ee0f50.md.txt) — [versions/epsilon/art/previews/round-27-snake-collar/README.md](../../versions/epsilon/art/previews/round-27-snake-collar/README.md)
- [godot-checks-v8.txt](../assets/02/022290e74c6148dc01996a5a2301f770c60b45934512142c1f47eed769d7ccd1.txt) — [versions/epsilon/art/previews/round-27-snake-collar/godot-checks-v8.txt](../../versions/epsilon/art/previews/round-27-snake-collar/godot-checks-v8.txt)
- [native-checks-v8.json](../assets/b0/b078c95bdb8096843baeff89849d59061a0d30ba74ebaa17c0a379730aaa4896.json) — [versions/epsilon/art/previews/round-27-snake-collar/native-checks-v8.json](../../versions/epsilon/art/previews/round-27-snake-collar/native-checks-v8.json)
- [snake_rig.gd](../assets/ff/ff951453a6771b539b7779e7bb8030e6d6a476362fa235e9ebd775263d1ef09d.gd) — [versions/epsilon/presentation/snake_rig.gd](../../versions/epsilon/presentation/snake_rig.gd)
- [capture_snake_head_only.gd](../assets/1f/1f1f933760566adcef9b85a6090a3a60ad182092bd8561d455a0631b9713c69e.gd) — [versions/epsilon/tests/capture_snake_head_only.gd](../../versions/epsilon/tests/capture_snake_head_only.gd)
- [test_snake_skin_cloth.gd](../assets/98/9838621e027dad75d1c7c9bedc0f5405b0eea1e68e18e670e56f0281e7e49cdc.gd) — [versions/epsilon/tests/test_snake_skin_cloth.gd](../../versions/epsilon/tests/test_snake_skin_cloth.gd)

## Archive record

13 source files, 13 distinct file contents. [Entry metadata](../entries/r21-08-snake-neck-collar-v8.json) · [Snapshot hashes and provenance](../index.json)
