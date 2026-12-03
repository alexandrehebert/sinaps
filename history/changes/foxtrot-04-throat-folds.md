# Keep the Foxtrot throat hem visible through tight bends

[Main changelog](../../CHANGELOG.md) · [History guide](../README.md) · [Previous change](foxtrot-03-throat-wrap.md) · [Next change](foxtrot-05-flank-drape.md)

Draw the curved hem in small facets and recapture the original-art turn and fruit bite with and without the bandana.

Status: review pending. Change date: 2026-11-30.

Files first archived on 2026-11-30. This page displays immutable snapshots; source links open working files.

## What changed

The full twelve-second native gameplay replay exposed a self-intersecting screen-space hem on tight bends outside the side-by-side review scenes. Godot could skip the entire band on those frames. The final hem draws small nondegenerate facets from the same fitted skin edges.

The short review comparisons are unchanged pixel-for-pixel across the renderer correction. The corrected scene was recorded again at quarter speed and both videos were encoded and read back. In each video the dressed pose is on the left and the bare pose on the right.

## Verification

The complete default macOS gameplay replay passed all 720 graphical frames without renderer warnings or errors. The final quarter-speed capture passed all 282 paired pose and fruit-state checks. All paired capture PNGs and both stills matched the first comparison pixel-for-pixel. MP4 readback passed for 196 frames of turning (6.533 s) and 86 frames of biting (2.867 s) at 30 fps. Artistic approval and other devices remain for review.

```sh
foxtrot/tools/Launch-foxtrot.command --resolution 480x300 --disable-vsync --fixed-fps 60 --quit-after 720 --log-file /private/tmp/foxtrot-throat-wrap-default.log (initial trial exposed 127 draw errors)
foxtrot/tools/Launch-foxtrot.command --resolution 480x300 --disable-vsync --fixed-fps 60 --quit-after 720 --log-file /private/tmp/foxtrot-throat-wrap-v2-default.log
foxtrot/tools/Launch-foxtrot.command --resolution 480x300 --disable-vsync --script res://tools/capture_bandana.gd -- /private/tmp/foxtrot-throat-wrap-v2/frames /private/tmp/foxtrot-throat-wrap-v2/stills
swift -module-cache-path /private/tmp/foxtrot-swift-cache epsilon/tools/encode_coordination_video.swift /private/tmp/foxtrot-throat-wrap-v2/frames/slow-turn foxtrot/art/review/throat-wrap-v2/slow-turn.mp4 30
swift -module-cache-path /private/tmp/foxtrot-swift-cache epsilon/tools/encode_coordination_video.swift /private/tmp/foxtrot-throat-wrap-v2/frames/fruit-bite foxtrot/art/review/throat-wrap-v2/fruit-bite.mp4 30
python3 history/tools/history.py build
python3 tools/factory.py verify --session foxtrot-throat-wrap
```

## Videos

### fruit-bite.mp4

<video controls preload="metadata" src="../assets/7d/7d1940ba88bf0a58b41e27fae6ecc09f82fba08f53df19471e4f66773c58ffc7.mp4" poster="../assets/7a/7a221a75e9ff8470759165aa368a7a0bffd91ae6e5935ee4f839cb44248f9f85.png"></video>

[Open video](../assets/7d/7d1940ba88bf0a58b41e27fae6ecc09f82fba08f53df19471e4f66773c58ffc7.mp4)

Live source: [versions/foxtrot/art/review/throat-wrap-v2/fruit-bite.mp4](../../versions/foxtrot/art/review/throat-wrap-v2/fruit-bite.mp4)

### slow-turn.mp4

<video controls preload="metadata" src="../assets/63/63f78997b7ffa9033e7ae39f85851a7e7d047e97f84059b01e75b016735db4cc.mp4" poster="../assets/2f/2fe5974b5a6dd26138e7385c7d33f1162a4e7cb78bb7d7d13dba13a7005f1b44.png"></video>

[Open video](../assets/63/63f78997b7ffa9033e7ae39f85851a7e7d047e97f84059b01e75b016735db4cc.mp4)

Live source: [versions/foxtrot/art/review/throat-wrap-v2/slow-turn.mp4](../../versions/foxtrot/art/review/throat-wrap-v2/slow-turn.mp4)

## Images and artwork

### fruit-bite.png

![fruit-bite.png](../assets/ea/ea7ca0baed78202f08daff349fb1ba26702904eda50402e120bed0382bf414ed.png)

Live source: [versions/foxtrot/art/review/throat-wrap-v2/fruit-bite.png](../../versions/foxtrot/art/review/throat-wrap-v2/fruit-bite.png)

### fruit-bite.proof.png

![fruit-bite.proof.png](../assets/7a/7a221a75e9ff8470759165aa368a7a0bffd91ae6e5935ee4f839cb44248f9f85.png)

Live source: [versions/foxtrot/art/review/throat-wrap-v2/fruit-bite.proof.png](../../versions/foxtrot/art/review/throat-wrap-v2/fruit-bite.proof.png)

### slow-turn.png

![slow-turn.png](../assets/28/286daf7da13d35e39dc836efa912cb9ebc046aa09a8122e6c4ab0a7f94d9e78b.png)

Live source: [versions/foxtrot/art/review/throat-wrap-v2/slow-turn.png](../../versions/foxtrot/art/review/throat-wrap-v2/slow-turn.png)

### slow-turn.proof.png

![slow-turn.proof.png](../assets/2f/2fe5974b5a6dd26138e7385c7d33f1162a4e7cb78bb7d7d13dba13a7005f1b44.png)

Live source: [versions/foxtrot/art/review/throat-wrap-v2/slow-turn.proof.png](../../versions/foxtrot/art/review/throat-wrap-v2/slow-turn.proof.png)

## Sources, prompts and reports

- [0007-foxtrot-throat-wrap.md](../assets/4f/4f1afee5e2a52868dcc93343d36dcdb6763faf78519ad02a8649a62ce8c7ea55.md.txt) — [docs/decisions/0007-foxtrot-throat-wrap.md](../../docs/decisions/0007-foxtrot-throat-wrap.md)
- [PLAN.md](../assets/8b/8bacfa794f47fd24082b3279915cd875a03828d3e68154a1255873b9f614bff4.md.txt) — [versions/foxtrot/PLAN.md](../../versions/foxtrot/PLAN.md)
- [README.md](../assets/e7/e7fe1ba59ec08c94453e7bd6af8f40be98fa2e72f409521840628a834c25b5ce.md.txt) — [versions/foxtrot/README.md](../../versions/foxtrot/README.md)
- [fruit-bite.json](../assets/04/04074b78a0bd0cb64e7dc309ef64c4180cb106ab4663018e7a8194ed51b296b0.json) — [versions/foxtrot/art/review/throat-wrap-v2/fruit-bite.json](../../versions/foxtrot/art/review/throat-wrap-v2/fruit-bite.json)
- [slow-turn.json](../assets/0f/0f6759849da0aced072b90331d709c269b954c32f5f5dd0a8ec73486b4cc7429.json) — [versions/foxtrot/art/review/throat-wrap-v2/slow-turn.json](../../versions/foxtrot/art/review/throat-wrap-v2/slow-turn.json)
- [snake_bandana.gd](../assets/88/889548d8bac841384c6bb68b024ac369c2cbdc0e3cbb349587ed8fcce13648f2.gd) — [versions/foxtrot/snake_bandana.gd](../../versions/foxtrot/snake_bandana.gd)

## Related documentation

- [Final slow turn](../../versions/foxtrot/art/review/throat-wrap-v2/slow-turn.mp4)
- [Final fruit bite](../../versions/foxtrot/art/review/throat-wrap-v2/fruit-bite.mp4)
- [Initial fitting decision and evidence](foxtrot-03-throat-wrap.md)

## Archive record

12 source files, 12 distinct file contents. [Entry metadata](../entries/foxtrot-04-throat-folds.json) · [Snapshot hashes and provenance](../index.json)
