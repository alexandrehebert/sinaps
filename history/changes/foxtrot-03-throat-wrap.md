# Fit the bandana to the original Foxtrot throat

[Main changelog](../../CHANGELOG.md) · [History guide](../README.md) · [Previous change](foxtrot-02-painted-plunge.md) · [Next change](foxtrot-04-throat-folds.md)

Restore the original Moonwell replay artwork in the default scene and fit a narrow coral wrap just behind Charlie’s jaw, with one triangle and one opposite knot.

Status: review pending. Change date: 2026-11-30.

Files first archived on 2026-11-30. This page displays immutable snapshots; source links open working files.

## What changed

Alexandre identified the original twelve-second Moonwell replay as the appearance reference. The original native head drawings, exact archived scale shader, six-pixel raised travel posture and arena are used by the default scene. The painted variant and its source artwork retain their previous scene. Both scenes share the gameplay and feeding motion.

The new garment samples the fitted skin edges below and behind the jaw instead of copying the painted skull transform. Three sampled throat sections locate a tapered, bowed hem and two opposed wrap roots. Far fabric draws below the body, near fabric above it and the painted head above both. The fitted skin also responds to the reach at fruit contact, so the cloth follows the actual dipping neck.

The first native trial exposed a crossing facet under some rotations. The final triangular cloth uses simple separate facets, with a thinner bowed hem. The final graphical comparisons directly pair the same poses, backgrounds and game events at quarter speed. The isolated turn parks the fruit outside the route. The bite plays normally in simulation and keeps the original mouth at the first real fruit before recovery. A subsequent full gameplay replay exposed hem triangulation errors on tight bends outside those comparison shots. The followed-up hem revision records the fix and rerun.

## Verification

Both Godot game checks passed 720 replay poses and seven aligned bite contacts each. Maximum original-art mouth error was 0.50 native px. Both variants passed 2,448 raised and biting geometry states. Original-art attachment checks passed the same matrix. The clean native macOS Compatibility recording passed all 282 paired frames, including 196 turn and 86 bite frames. The toggle changed 56 to 154 native pixels per pair, local to the head and throat. Both H.264 clips decoded at the expected dimensions, durations and 30 fps. History and factory unit tests passed. Artistic approval and other-device verification are pending.

```sh
python3 tools/factory.py start foxtrot-throat-wrap with scoped renderer, tools, media and documentation; scope updated to include the restored default scene and its shader after the art reference was clarified, retaining original baseline hashes
foxtrot/tools/Launch-foxtrot.command --headless --script res://tools/check_game.gd
foxtrot/tools/Launch-foxtrot.command --headless --script res://tools/check_game.gd -- --painted
foxtrot/tools/Launch-foxtrot.command --headless --script res://tools/snake_rig_check.gd -- --original
foxtrot/tools/Launch-foxtrot.command --headless --script res://tools/snake_rig_check.gd
foxtrot/tools/Launch-foxtrot.command --resolution 480x300 --disable-vsync --script res://tools/capture_bandana.gd -- /private/tmp/foxtrot-throat-wrap-v1/frames /private/tmp/foxtrot-throat-wrap-v1/stills
swift -module-cache-path /private/tmp/foxtrot-swift-cache epsilon/tools/encode_coordination_video.swift /private/tmp/foxtrot-throat-wrap-v1/frames/slow-turn foxtrot/art/review/throat-wrap-v1/slow-turn.mp4 30
swift -module-cache-path /private/tmp/foxtrot-swift-cache epsilon/tools/encode_coordination_video.swift /private/tmp/foxtrot-throat-wrap-v1/frames/fruit-bite foxtrot/art/review/throat-wrap-v1/fruit-bite.mp4 30
python3 -m unittest discover -s history/tools -p 'test_*.py'
python3 -m unittest discover -s tools -p 'test_*.py'
python3 history/tools/history.py build
python3 tools/factory.py verify --session foxtrot-throat-wrap
```

## Videos

### fruit-bite.mp4

<video controls preload="metadata" src="../assets/1d/1df479a44960f68e3e1d4bd5e57b50cbabd6289a49e34701a8732452d70f415e.mp4" poster="../assets/7a/7a221a75e9ff8470759165aa368a7a0bffd91ae6e5935ee4f839cb44248f9f85.png"></video>

[Open video](../assets/1d/1df479a44960f68e3e1d4bd5e57b50cbabd6289a49e34701a8732452d70f415e.mp4)

Live source: [versions/foxtrot/art/review/throat-wrap-v1/fruit-bite.mp4](../../versions/foxtrot/art/review/throat-wrap-v1/fruit-bite.mp4)

### slow-turn.mp4

<video controls preload="metadata" src="../assets/41/41ecbf797366d7a25a0c0094707388c841ca15264f3264d475fe083194646c61.mp4" poster="../assets/2f/2fe5974b5a6dd26138e7385c7d33f1162a4e7cb78bb7d7d13dba13a7005f1b44.png"></video>

[Open video](../assets/41/41ecbf797366d7a25a0c0094707388c841ca15264f3264d475fe083194646c61.mp4)

Live source: [versions/foxtrot/art/review/throat-wrap-v1/slow-turn.mp4](../../versions/foxtrot/art/review/throat-wrap-v1/slow-turn.mp4)

## Images and artwork

### fruit-bite.png

![fruit-bite.png](../assets/ea/ea7ca0baed78202f08daff349fb1ba26702904eda50402e120bed0382bf414ed.png)

Live source: [versions/foxtrot/art/review/throat-wrap-v1/fruit-bite.png](../../versions/foxtrot/art/review/throat-wrap-v1/fruit-bite.png)

### fruit-bite.proof.png

![fruit-bite.proof.png](../assets/7a/7a221a75e9ff8470759165aa368a7a0bffd91ae6e5935ee4f839cb44248f9f85.png)

Live source: [versions/foxtrot/art/review/throat-wrap-v1/fruit-bite.proof.png](../../versions/foxtrot/art/review/throat-wrap-v1/fruit-bite.proof.png)

### slow-turn.png

![slow-turn.png](../assets/28/286daf7da13d35e39dc836efa912cb9ebc046aa09a8122e6c4ab0a7f94d9e78b.png)

Live source: [versions/foxtrot/art/review/throat-wrap-v1/slow-turn.png](../../versions/foxtrot/art/review/throat-wrap-v1/slow-turn.png)

### slow-turn.proof.png

![slow-turn.proof.png](../assets/2f/2fe5974b5a6dd26138e7385c7d33f1162a4e7cb78bb7d7d13dba13a7005f1b44.png)

Live source: [versions/foxtrot/art/review/throat-wrap-v1/slow-turn.proof.png](../../versions/foxtrot/art/review/throat-wrap-v1/slow-turn.proof.png)

## Sources, prompts and reports

- [0007-foxtrot-throat-wrap.md](../assets/29/29e8315f6d571397f8c860b2e9a0eb93cbe2f46e65f0ae83fba2d024f61cd576.md.txt) — [docs/decisions/0007-foxtrot-throat-wrap.md](../../docs/decisions/0007-foxtrot-throat-wrap.md)
- [PLAN.md](../assets/1b/1b7ed712e3967a91ae423e9c002de528ad9fc391ddbb418f46ec6aade200ac60.md.txt) — [versions/foxtrot/PLAN.md](../../versions/foxtrot/PLAN.md)
- [README.md](../assets/83/838c2997e1ad610fd23f5e3a7166f0e62fe1279aa57a7ffc8158a746e5d30f32.md.txt) — [versions/foxtrot/README.md](../../versions/foxtrot/README.md)
- [fruit-bite.json](../assets/d3/d396cff089445075776c3377de4ade343eab82aa4f4d8ca7b82011d8f80d5de6.json) — [versions/foxtrot/art/review/throat-wrap-v1/fruit-bite.json](../../versions/foxtrot/art/review/throat-wrap-v1/fruit-bite.json)
- [slow-turn.json](../assets/60/6027530447b3a787612ad699b628064561d4f951cd117f80754e34ff1676bc01.json) — [versions/foxtrot/art/review/throat-wrap-v1/slow-turn.json](../../versions/foxtrot/art/review/throat-wrap-v1/slow-turn.json)
- [moonwell_original.tscn](../assets/64/643d76f2c51e520a20fd09d7e89b897ccc82f68dad5fb6d4324dfd0c3c2336d5.tscn) — [versions/foxtrot/moonwell_original.tscn](../../versions/foxtrot/moonwell_original.tscn)
- [project.godot](../assets/71/719a2766aa6a38d67bceef9794879f7d63da089b71db46aa84a8e9d70f723fe3.godot) — [versions/foxtrot/project.godot](../../versions/foxtrot/project.godot)
- [snake_bandana.gd](../assets/be/be1ee6fb39142745351de20ab909a2a7077a0c99276907f84158c615ce885690.gd) — [versions/foxtrot/snake_bandana.gd](../../versions/foxtrot/snake_bandana.gd)
- [snake_renderer.gd](../assets/2d/2d40ab763065cd512f500d7b9c32c8cbff82b9ff60f75c2585e1b105b2622c19.gd) — [versions/foxtrot/snake_renderer.gd](../../versions/foxtrot/snake_renderer.gd)
- [snake_skin_original.gdshader](../assets/38/387ba9c26f6b8a021274bf275b94bce63a03fca3b37a9c2ad5203b2911ca77ff.gdshader) — [versions/foxtrot/snake_skin_original.gdshader](../../versions/foxtrot/snake_skin_original.gdshader)
- [capture_bandana.gd](../assets/ae/aeab18e7581541d70c02dc03d03f867596b74ba9c7fb289c772b8e550fbd2384.gd) — [versions/foxtrot/tools/capture_bandana.gd](../../versions/foxtrot/tools/capture_bandana.gd)
- [check_game.gd](../assets/a3/a3a4882868aec62564b58fb06518c9ee8762abf87eb9c005e47477ee97402a94.gd) — [versions/foxtrot/tools/check_game.gd](../../versions/foxtrot/tools/check_game.gd)
- [snake_rig_check.gd](../assets/35/351efeead557db8a80013790b2bd290ce883b6eb8211c0cef11f91416980d4f5.gd) — [versions/foxtrot/tools/snake_rig_check.gd](../../versions/foxtrot/tools/snake_rig_check.gd)

## Related documentation

- [Slow turn with and without the bandana](../../versions/foxtrot/art/review/throat-wrap-v1/slow-turn.mp4)
- [Fruit bite with and without the bandana](../../versions/foxtrot/art/review/throat-wrap-v1/fruit-bite.mp4)
- [Original art reference](../../versions/foxtrot/art/review/moonwell-replay-v3.mp4)
- [Throat fit decision](../../docs/decisions/0007-foxtrot-throat-wrap.md)

## Archive record

19 source files, 19 distinct file contents. [Entry metadata](../entries/foxtrot-03-throat-wrap.json) · [Snapshot hashes and provenance](../index.json)
