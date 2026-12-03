# Foxtrot uses the original painted Charlie and plunges onto fruit

[Main changelog](../../CHANGELOG.md) · [History guide](../README.md) · [Previous change](foxtrot-01-first-slice.md) · [Next change](foxtrot-03-throat-wrap.md)

Put the original directional face and coral folds into the playable snake, use the concept’s scale and belly paint on its body, and let the raised head dip onto fruit.

Status: review pending. Change date: 2026-11-30.

Files first archived on 2026-11-30. This page displays immutable snapshots; source links open working files.

## What changed

Alexandre selected the original Foxtrot turnaround shown in his screenshot. The original full-resolution Foxtrot source remains preserved. The asset tool keys eight actual painted head and cloth pairs and records their join, muzzle, and cloth landmarks. The original Moonwell concept contributes a repeatable strip of painted green scales and cream scutes. The shader samples that strip along the existing flexible body.

The head and its cloth share the neck transform. During an accepted food approach, a deterministic pose envelope lowers and pitches the head onto the old fruit position, briefly holds through consumption, and raises it again. The lifted neck and displayed reach are distributed through the body ribbon. Logical steering, grid collision, fruit timing and growth remain grid-driven.

Native v4 shows the initial running revision. Native v5 uses the same rendering with wider directional review crops. The recorded assembly includes the bare, dressed, raised, descending, contacting and recovery views. The plunge uses the existing painted face. Artistic approval, Web and physical-phone verification remain pending.

## Verification

Regeneration reproduced the eight layers and registered assets byte-for-byte. Godot 4.6.3 Compatibility passed 720 replay poses and seven food contacts, with at most 0.47 native pixel of muzzle error against the registered contact point. The head lowered through contact and recovered. Native gameplay checks covered pause, recoil, turned and adjacent meals, time partitioning, controls, growth and collisions. All 2,448 raised and biting turn cases passed winding and growth kept its existing UVs. The visible bandana toggle changed 328 pixels local to the neck. The 360-frame H.264 replay was decoded and checked at 480 × 300, 30 fps and 12 seconds. History and factory unit tests passed.

```sh
python3 tools/factory.py start foxtrot-painted-head --scope 'foxtrot/**' --scope 'docs/decisions/0006-foxtrot-painted-head.md' --scope 'history/**' --scope CHANGELOG.md
foxtrot/tools/Launch-foxtrot.command --headless --script res://tools/prepare_charlie_painted.gd
foxtrot/tools/Launch-foxtrot.command --headless --editor --import --quit
foxtrot/tools/Launch-foxtrot.command --headless --script res://tools/check_game.gd
foxtrot/tools/Launch-foxtrot.command --headless --script res://tools/snake_rig_check.gd
foxtrot/tools/Launch-foxtrot.command --resolution 480x300 --disable-vsync --script res://tools/capture.gd -- /private/tmp/foxtrot-painted-replay-v5 v5
swift -module-cache-path /private/tmp/foxtrot-swift-cache epsilon/tools/encode_coordination_video.swift /private/tmp/foxtrot-painted-replay-v5 foxtrot/art/review/moonwell-replay-v5.mp4 30
python3 -m unittest discover -s history/tools -p 'test_*.py'
python3 -m unittest discover -s tools -p 'test_*.py'
python3 history/tools/history.py build
python3 tools/factory.py verify --session foxtrot-painted-head
```

## Videos

### moonwell-replay-v5.mp4

<video controls preload="metadata" src="../assets/b3/b3b0d693595f9f313d209cfbc4b6b4b6b4a02e9ca59ea636a9420678f8f6651c.mp4" poster="../assets/d0/d06944ae32a6e0f4c813f43169360e74175b08744d6f8d8b0474ef7d00b755de.png"></video>

[Open video](../assets/b3/b3b0d693595f9f313d209cfbc4b6b4b6b4a02e9ca59ea636a9420678f8f6651c.mp4)

Live source: [versions/foxtrot/art/review/moonwell-replay-v5.mp4](../../versions/foxtrot/art/review/moonwell-replay-v5.mp4)

## Images and artwork

### bandana-fit-v4.png

![bandana-fit-v4.png](../assets/03/0332d5fad79d3df40125325f7e8d80b8896113ebad139459b2329d015a3c257a.png)

Live source: [versions/foxtrot/art/review/bandana-fit-v4.png](../../versions/foxtrot/art/review/bandana-fit-v4.png) · [versions/foxtrot/art/review/bandana-fit-v5.png](../../versions/foxtrot/art/review/bandana-fit-v5.png)

### charlie-painted-source-v1.png

![charlie-painted-source-v1.png](../assets/1c/1cb778fc2d468caaa1cbba40cd025ab9bd81783f796d0a481b01965da0455a93.png)

Live source: [versions/foxtrot/art/review/charlie-painted-source-v1.png](../../versions/foxtrot/art/review/charlie-painted-source-v1.png)

### charlie-plunge-v4.png

![charlie-plunge-v4.png](../assets/79/792e453a2c7348b5bb7b31f721838be6deb743c3cb7677bf8127e63491a5d790.png)

Live source: [versions/foxtrot/art/review/charlie-plunge-v4.png](../../versions/foxtrot/art/review/charlie-plunge-v4.png) · [versions/foxtrot/art/review/charlie-plunge-v5.png](../../versions/foxtrot/art/review/charlie-plunge-v5.png)

### charlie-runtime-directions-v4.png

![charlie-runtime-directions-v4.png](../assets/60/6090109b57ca29325bd817ab12a3aaa7230bdd364f1f219a2a79a50e84cea961.png)

Live source: [versions/foxtrot/art/review/charlie-runtime-directions-v4.png](../../versions/foxtrot/art/review/charlie-runtime-directions-v4.png)

### charlie-runtime-directions-v5.png

![charlie-runtime-directions-v5.png](../assets/4a/4ab9f01a51830952165c99eecc182c4c12d84a89da0707887d0f58748473f376.png)

Live source: [versions/foxtrot/art/review/charlie-runtime-directions-v5.png](../../versions/foxtrot/art/review/charlie-runtime-directions-v5.png)

### moonwell-bare-v4.png

![moonwell-bare-v4.png](../assets/99/99fe01e7e472db65c53ed1b1f828bdf52ba3b7760aa0ff1f690f71d87f36c015.png)

Live source: [versions/foxtrot/art/review/moonwell-bare-v4.png](../../versions/foxtrot/art/review/moonwell-bare-v4.png) · [versions/foxtrot/art/review/moonwell-bare-v5.png](../../versions/foxtrot/art/review/moonwell-bare-v5.png)

### moonwell-dressed-v4.png

![moonwell-dressed-v4.png](../assets/21/21f40ccee57b4a3d66c19316b6607e3ab2a066c84744e148efcdef3f85d4cdf4.png)

Live source: [versions/foxtrot/art/review/moonwell-dressed-v4.png](../../versions/foxtrot/art/review/moonwell-dressed-v4.png) · [versions/foxtrot/art/review/moonwell-dressed-v5.png](../../versions/foxtrot/art/review/moonwell-dressed-v5.png)

### moonwell-gameplay-v4.png

![moonwell-gameplay-v4.png](../assets/b3/b32566f8110f0482a87b94b1bb3cfe4f4a313e031dd3944cdf4ece4e19455b72.png)

Live source: [versions/foxtrot/art/review/moonwell-gameplay-v4.png](../../versions/foxtrot/art/review/moonwell-gameplay-v4.png) · [versions/foxtrot/art/review/moonwell-gameplay-v5.png](../../versions/foxtrot/art/review/moonwell-gameplay-v5.png)

### moonwell-plunge-v4.png

![moonwell-plunge-v4.png](../assets/55/55313f082e5582d1da7260256978a7c171dde70d78b3607bd1cde7ec7e9b898e.png)

Live source: [versions/foxtrot/art/review/moonwell-plunge-v4.png](../../versions/foxtrot/art/review/moonwell-plunge-v4.png) · [versions/foxtrot/art/review/moonwell-plunge-v5.png](../../versions/foxtrot/art/review/moonwell-plunge-v5.png)

### moonwell-replay-v5.proof.png

![moonwell-replay-v5.proof.png](../assets/d0/d06944ae32a6e0f4c813f43169360e74175b08744d6f8d8b0474ef7d00b755de.png)

Live source: [versions/foxtrot/art/review/moonwell-replay-v5.proof.png](../../versions/foxtrot/art/review/moonwell-replay-v5.proof.png)

### charlie-painted-cloth-v1.png

![charlie-painted-cloth-v1.png](../assets/26/26aebff1ac28253ca2069be97f32e24c8ca37b0705d577af42d9069f4fd47e04.png)

Live source: [versions/foxtrot/art/runtime/charlie-painted-cloth-v1.png](../../versions/foxtrot/art/runtime/charlie-painted-cloth-v1.png)

### charlie-painted-heads-v1.png

![charlie-painted-heads-v1.png](../assets/38/381dbeea53165fd284f05c6ad66cf52e89512ccbb23e56a6b8826bb319708f46.png)

Live source: [versions/foxtrot/art/runtime/charlie-painted-heads-v1.png](../../versions/foxtrot/art/runtime/charlie-painted-heads-v1.png)

### charlie-painted-scales-v1.png

![charlie-painted-scales-v1.png](../assets/f8/f89dc0243e63cd30a7e5516f6721c9f029c37a5fee5ea825223a7873747bcc65.png)

Live source: [versions/foxtrot/art/runtime/charlie-painted-scales-v1.png](../../versions/foxtrot/art/runtime/charlie-painted-scales-v1.png)

## Sources, prompts and reports

- [0006-foxtrot-painted-head.md](../assets/d9/d9061c172fe3639473bc21eaf6c2c11bd5e88bb30cd2ff920a0ae0e3ec592786.md.txt) — [docs/decisions/0006-foxtrot-painted-head.md](../../docs/decisions/0006-foxtrot-painted-head.md)
- [PLAN.md](../assets/c2/c236678d74c3eccaf1fa2c3cb4f2c2bc82e3908afd46f7947067a60efd366b45.md.txt) — [versions/foxtrot/PLAN.md](../../versions/foxtrot/PLAN.md)
- [README.md](../assets/39/393eb36fa371a917dc6eb49d75eb12c04ed7bf894326f594c3745a0d427070e5.md.txt) — [versions/foxtrot/README.md](../../versions/foxtrot/README.md)
- [moonwell-replay-v5.json](../assets/e4/e43106dcfc4e394e8272ce511821fe10c6a378ed3963c9f79828b2d5daf47156.json) — [versions/foxtrot/art/review/moonwell-replay-v5.json](../../versions/foxtrot/art/review/moonwell-replay-v5.json)
- [charlie-painted-landmarks-v1.json](../assets/ec/eccddd52672d9aeb4c5bbacd715e58a8004b613560503bd62f90124aa0c3d9ad.json) — [versions/foxtrot/art/runtime/charlie-painted-landmarks-v1.json](../../versions/foxtrot/art/runtime/charlie-painted-landmarks-v1.json)
- [game.gd](../assets/f6/f6f0a11259ae514d3af083c2f31ecdc86009a3058f9d6a53d59af92d405f51d7.gd) — [versions/foxtrot/game.gd](../../versions/foxtrot/game.gd)
- [snake_renderer.gd](../assets/68/686ecf2637cf717655f565bd0e94a1eb37239e47ead09c822612cb7e58fc60f2.gd) — [versions/foxtrot/snake_renderer.gd](../../versions/foxtrot/snake_renderer.gd)
- [snake_skin.gdshader](../assets/5b/5b4362e43ee38dcedd94c93c3d631e3909d54996ad1588643b4393f63dd073df.gdshader) — [versions/foxtrot/snake_skin.gdshader](../../versions/foxtrot/snake_skin.gdshader)
- [capture.gd](../assets/a5/a54c3135fb523163494fe895152fd5e8590443be517bbf32af161ee95b32c0d5.gd) — [versions/foxtrot/tools/capture.gd](../../versions/foxtrot/tools/capture.gd)
- [check_game.gd](../assets/89/89335e72396639f1fa675e98166d2e647662b4bade18bf03793ab01472978e0b.gd) — [versions/foxtrot/tools/check_game.gd](../../versions/foxtrot/tools/check_game.gd)
- [prepare_charlie_painted.gd](../assets/81/812467a913bc97e42bd49bcc643e28451100b5c3ba797b5e4ed8c172fa005bb8.gd) — [versions/foxtrot/tools/prepare_charlie_painted.gd](../../versions/foxtrot/tools/prepare_charlie_painted.gd)
- [snake_rig_check.gd](../assets/f0/f01f0cdbcb028d942f85d5ab0b1c528990d27882bc5ff6bdcf1711c22eb7c127.gd) — [versions/foxtrot/tools/snake_rig_check.gd](../../versions/foxtrot/tools/snake_rig_check.gd)

## Related documentation

- [Original directional art](../../versions/foxtrot/art/source/charlie-turnaround-guide-v1.png)
- [Painted runtime head and plunge decision](../../docs/decisions/0006-foxtrot-painted-head.md)
- [Native gameplay replay](../../versions/foxtrot/art/review/moonwell-replay-v5.mp4)
- [Native raised, descent, contact and recovery](../../versions/foxtrot/art/review/charlie-plunge-v5.png)

## Archive record

32 source files, 26 distinct file contents. [Entry metadata](../entries/foxtrot-02-painted-plunge.json) · [Snapshot hashes and provenance](../index.json)
