# Snake v5: smooth head turns and tail attachment

[Main changelog](../../CHANGELOG.md) · [History guide](../README.md) · [Previous change](r21-04-snake-turn-fit-v4.md) · [Next change](r21-06-snake-head-turn-v6.md)

Blend adjacent direction paintings at the shared head anchor and fade the tail into one continuous body texture phase.

Status: review pending. Change date: 2026-11-29.

Files first archived on 2026-11-29. This page displays immutable snapshots; source links open working files.

## What changed

The head blend is driven by current heading and combines both registered paintings with premultiplied opacity in a single draw. Both views use the same jaw state.

The tail reaches the body painting before its final section and samples the same body texture at the shared edge. This removes the abrupt opacity switch and texture wrap at the join.

## Verification

All 17 Godot suites passed. Native macOS readback checked 16 directional boundaries with 25 of 59,802 occupied pixels differing above tolerance. All 189 tail join center samples were opaque across one-, three- and six-cell bodies. The 438-frame H.264 replay passed decode, dimension and duration checks at 24 fps. The 27 history and factory unit tests passed. Visual review and gameplay steering remain open.

```sh
SINAPS_CHECK_REPORT_DIR=/tmp/sinaps-continuity-check epsilon/tools/check_godot.sh
epsilon/tools/godot.sh --path epsilon --script res://tests/capture_snake_continuity.gd --audio-driver Dummy -- --record
/tmp/sinaps-turn-encode /tmp/sinaps-snake-continuity-v5 epsilon/art/previews/round-24-snake-continuity/snake-continuity-v5.mp4 24
python3 -m unittest discover -s history/tools -p 'test_*.py'
python3 -m unittest discover -s tools -p 'test_*.py'
python3 history/tools/history.py build
python3 tools/factory.py verify --session snake-continuity
```

## Videos

### snake-continuity-v5.mp4

<video controls preload="metadata" src="../assets/37/37bac2a02ba7a0eb6661ba0f6097f905219b0f93b58737c5424679be35b7ac79.mp4" poster="../assets/bd/bdf15c919edec0a51bde4f17291b0c4612fde1274f535c85f70ac6137419560f.png"></video>

[Open video](../assets/37/37bac2a02ba7a0eb6661ba0f6097f905219b0f93b58737c5424679be35b7ac79.mp4)

Live source: [versions/epsilon/art/previews/round-24-snake-continuity/snake-continuity-v5.mp4](../../versions/epsilon/art/previews/round-24-snake-continuity/snake-continuity-v5.mp4)

## Images and artwork

### length-1-tail-fit-v5.png

![length-1-tail-fit-v5.png](../assets/08/08b5eaa0e6b0327eadee1e3821a240b22469501fb4242083dfb30cadc8260ed0.png)

Live source: [versions/epsilon/art/previews/round-24-snake-continuity/length-1-tail-fit-v5.png](../../versions/epsilon/art/previews/round-24-snake-continuity/length-1-tail-fit-v5.png)

### length-3-tail-fit-v5.png

![length-3-tail-fit-v5.png](../assets/26/26e6a3057d1e96fb164bd1fa9e6bf7496c30b1373dbd2a8065196a700922672d.png)

Live source: [versions/epsilon/art/previews/round-24-snake-continuity/length-3-tail-fit-v5.png](../../versions/epsilon/art/previews/round-24-snake-continuity/length-3-tail-fit-v5.png)

### length-6-tail-fit-v5.png

![length-6-tail-fit-v5.png](../assets/81/814e1c1f2fe50165be11d81dc23f0b746f5460569dc5294f2dbdf8fefbf7ccc3.png)

Live source: [versions/epsilon/art/previews/round-24-snake-continuity/length-6-tail-fit-v5.png](../../versions/epsilon/art/previews/round-24-snake-continuity/length-6-tail-fit-v5.png)

### route-0-head-blend-v5.png

![route-0-head-blend-v5.png](../assets/39/39a23350f84f8c28a8e6d0fcae373493fa299f0cec88b43d92a4ccc47ac8f21a.png)

Live source: [versions/epsilon/art/previews/round-24-snake-continuity/route-0-head-blend-v5.png](../../versions/epsilon/art/previews/round-24-snake-continuity/route-0-head-blend-v5.png)

### route-1-head-blend-v5.png

![route-1-head-blend-v5.png](../assets/ab/abaf0858a54c1f9c9b71a5e6875fbe008393fd1e0c2e3eb511535ce33a5b7870.png)

Live source: [versions/epsilon/art/previews/round-24-snake-continuity/route-1-head-blend-v5.png](../../versions/epsilon/art/previews/round-24-snake-continuity/route-1-head-blend-v5.png)

### snake-continuity-v5.proof.png

![snake-continuity-v5.proof.png](../assets/bd/bdf15c919edec0a51bde4f17291b0c4612fde1274f535c85f70ac6137419560f.png)

Live source: [versions/epsilon/art/previews/round-24-snake-continuity/snake-continuity-v5.proof.png](../../versions/epsilon/art/previews/round-24-snake-continuity/snake-continuity-v5.proof.png)

## Sources, prompts and reports

- [COORDINATION.md](../assets/60/602f4d1f30285a6aa13c3cc2c860b43ef09c0e841915019699c5cb1be8c59c8a.md.txt) — [versions/epsilon/COORDINATION.md](../../versions/epsilon/COORDINATION.md)
- [PLAN.md](../assets/09/09015d66918867d63d574e53bace7c2724abc839bbb49e36cba1e71866a77452.md.txt) — [versions/epsilon/PLAN.md](../../versions/epsilon/PLAN.md)
- [README.md](../assets/fb/fbd6be2239bd784aa7566ca9c9c162e28f8d944d8370e47212b898baf3dfe238.md.txt) — [versions/epsilon/art/previews/round-24-snake-continuity/README.md](../../versions/epsilon/art/previews/round-24-snake-continuity/README.md)
- [godot-checks-v5.txt](../assets/d0/d00940f1e9b0360d7701f6068e187dacd50d3b57eaaacce9b9b6c13f5e2f0398.txt) — [versions/epsilon/art/previews/round-24-snake-continuity/godot-checks-v5.txt](../../versions/epsilon/art/previews/round-24-snake-continuity/godot-checks-v5.txt)
- [native-checks-v5.json](../assets/36/364cb1a8f18a9cac94af8cab7fb517476aca6e770a82ee090e47fdf67d053e48.json) — [versions/epsilon/art/previews/round-24-snake-continuity/native-checks-v5.json](../../versions/epsilon/art/previews/round-24-snake-continuity/native-checks-v5.json)
- [snake-continuity-v5.json](../assets/db/db198af747e97aa74d7dcd704778d5efc18e182194e46c1a903f931dff008bfb.json) — [versions/epsilon/art/previews/round-24-snake-continuity/snake-continuity-v5.json](../../versions/epsilon/art/previews/round-24-snake-continuity/snake-continuity-v5.json)
- [snake_neck.gdshader](../assets/38/38340b76bc22e8c3b4fb04cbc5c7bba26e88a10b65cb8598e77d68b4c42c0f03.gdshader) — [versions/epsilon/presentation/snake_neck.gdshader](../../versions/epsilon/presentation/snake_neck.gdshader)
- [snake_rig.gd](../assets/8b/8bc11dba585d16bd2ca3b97059305f8cac9597e5a287f1e8b52fff00e29fc203.gd) — [versions/epsilon/presentation/snake_rig.gd](../../versions/epsilon/presentation/snake_rig.gd)
- [snake_skin.gdshader](../assets/a8/a84ea72b548cd610e9d70b87df47b336eacd174f7c642408dd38b3e2a35e653f.gdshader) — [versions/epsilon/presentation/snake_skin.gdshader](../../versions/epsilon/presentation/snake_skin.gdshader)
- [capture_snake_continuity.gd](../assets/e3/e33051f5db9f1c404ea114a5b0fdb9a8c0f0903327be920f502ca96f0082aef6.gd) — [versions/epsilon/tests/capture_snake_continuity.gd](../../versions/epsilon/tests/capture_snake_continuity.gd)

## Archive record

17 source files, 17 distinct file contents. [Entry metadata](../entries/r21-05-snake-continuity-v5.json) · [Snapshot hashes and provenance](../index.json)
