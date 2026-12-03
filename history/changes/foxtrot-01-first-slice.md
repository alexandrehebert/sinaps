# Foxtrot opens the playable Moonwell Clearing

[Main changelog](../../CHANGELOG.md) · [History guide](../README.md) · [Previous change](r25-03-raised-head-height-shadow-v2.md) · [Next change](foxtrot-02-painted-plunge.md)

Start a separate Godot Snake prototype with original moonlit artwork, a continuous textured Charlie, eight head views, and a fitted coral bandana.

Status: review pending. Change date: 2026-11-30.

Files first archived on 2026-11-30. This page displays immutable snapshots; source links open working files.

## What changed

Foxtrot uses Godot 4.6 Compatibility, a 480 × 300 world raster and a 12 × 9 grid. The initial replay demonstrates steering, eating, growth and tight turns. Keyboard input takes over into play, with restart, pause, cloth toggle, wall and self collision. Swipe handling is available for later device checks.

The built-in image generator produced an original Moonwell concept, unoccupied arena plate and eight-direction Charlie guide inspired by Sea of Stars' pixel clusters, cool ambient color and warm lights. Exact prompts and raw outputs are retained. The registered arena plate is used in play. The character uses its own native-pixel head paintings, geometry and material. The original concept and turnaround serve as art targets.

The same distance-sampled rail drives the flexible body and raised neck. Tapered textured skin, a shared silhouette outline and two stepped footprint bands provide continuity through bends. The latest scale coordinates are anchored by distance behind the head, preserving the existing texture phase when extending the tail. The second cloth pass widens the folded triangle and moves the wrap closer to the jaw. Initial and revised native fit captures are retained. The third review capture includes the final scale coordinates.

The first review is for the visual prototype at one camera scale. The generated artwork remains ahead of the runtime character in finish. Head transitions, jaw and belly paint, and cloth likeness remain open for artistic review, along with responsive lantern lighting, Web export and physical phone checks.

```mermaid
flowchart LR
    A[Grid and replay] --> B[Distance-sampled rail]
    B --> C[Body, head, and cloth]
    B --> D[Ground shadow]
    C --> E[Native pixel composition]
    D --> E
    F[Registered Moonwell art] --> E
```

## Verification

Godot 4.6.3 macOS Compatibility passed 720 gameplay frames, eight heading sectors, seven replay meals, keyboard dispatch, pause, cloth toggle, growth and collisions. The rig passed 816 turn fixtures for skin and shadow winding and preserved material coordinates during growth. Native v3 captured 360 frames at 30 fps and eight heading crops. The matched cloth toggle changed 170 pixels local to the neck. The H.264 MP4 was decoded and verified for dimensions, frame rate and duration. History and factory unit tests passed. Artistic approval, Web and real-phone checks remain pending.

```sh
python3 tools/factory.py start foxtrot-first-slice --scope 'foxtrot/**' --scope 'docs/decisions/0005-foxtrot-snake.md' --scope 'history/entries/foxtrot-01-first-slice.json' --scope 'history/**' --scope CHANGELOG.md
foxtrot/tools/Launch-foxtrot.command --headless --script res://tools/prepare_moonwell.gd
foxtrot/tools/Launch-foxtrot.command --headless --editor --import --quit
foxtrot/tools/Launch-foxtrot.command --headless --script res://tools/check_game.gd
foxtrot/tools/Launch-foxtrot.command --headless --script res://tools/snake_rig_check.gd
foxtrot/tools/Launch-foxtrot.command --resolution 480x300 --disable-vsync --script res://tools/capture.gd -- /private/tmp/foxtrot-replay-v3 v3
swift -module-cache-path /private/tmp/foxtrot-swift-cache epsilon/tools/encode_coordination_video.swift /private/tmp/foxtrot-replay-v3 foxtrot/art/review/moonwell-replay-v3.mp4 30
python3 -m unittest discover -s history/tools -p 'test_*.py'
python3 -m unittest discover -s tools -p 'test_*.py'
python3 history/tools/history.py build
python3 tools/factory.py verify --session foxtrot-first-slice
```

## Videos

### moonwell-replay-v3.mp4

<video controls preload="metadata" src="../assets/82/825d27bc4d37a7923042d1da2f9118c61794a29c9167a44cfd5ad41bf404d07b.mp4" poster="../assets/bf/bf3c9579cefa001f8e8c094bd4565526d732878e05da70fe144fe088bb62cb4e.png"></video>

[Open video](../assets/82/825d27bc4d37a7923042d1da2f9118c61794a29c9167a44cfd5ad41bf404d07b.mp4)

Live source: [versions/foxtrot/art/review/moonwell-replay-v3.mp4](../../versions/foxtrot/art/review/moonwell-replay-v3.mp4)

## Images and artwork

### bandana-fit-v2.png

![bandana-fit-v2.png](../assets/27/271d77d518d872aad27b4fa9e2fbf4b201de8903909d34abe3107174da0897ce.png)

Live source: [versions/foxtrot/art/review/bandana-fit-v2.png](../../versions/foxtrot/art/review/bandana-fit-v2.png)

### bandana-fit-v3.png

![bandana-fit-v3.png](../assets/62/62b8f5508c8e1c7c11f3d3ab6ec8b116188d8637166fa84350b8c86bdd3c3b50.png)

Live source: [versions/foxtrot/art/review/bandana-fit-v3.png](../../versions/foxtrot/art/review/bandana-fit-v3.png)

### charlie-runtime-directions-v1.png

![charlie-runtime-directions-v1.png](../assets/41/413a087d1a1e3155f054a9248d552b516e721942f8b31254c06447304a3acdb7.png)

Live source: [versions/foxtrot/art/review/charlie-runtime-directions-v1.png](../../versions/foxtrot/art/review/charlie-runtime-directions-v1.png)

### charlie-runtime-directions-v2.png

![charlie-runtime-directions-v2.png](../assets/c3/c3d7eed837ac8038d6b52a9705f4c4734a532a61b77e833fa97a99acca872901.png)

Live source: [versions/foxtrot/art/review/charlie-runtime-directions-v2.png](../../versions/foxtrot/art/review/charlie-runtime-directions-v2.png)

### charlie-runtime-directions-v3.png

![charlie-runtime-directions-v3.png](../assets/6c/6c198979747c39749ebf5c101939c510fe12f369193e0024b4a3d9f2e3ccbac8.png)

Live source: [versions/foxtrot/art/review/charlie-runtime-directions-v3.png](../../versions/foxtrot/art/review/charlie-runtime-directions-v3.png)

### moonwell-bare-v1.png

![moonwell-bare-v1.png](../assets/ab/abf6ee45c646937baeb01488adb12287a3337e331c606e09d69be1fe2207c2bf.png)

Live source: [versions/foxtrot/art/review/moonwell-bare-v1.png](../../versions/foxtrot/art/review/moonwell-bare-v1.png)

### moonwell-bare-v2.png

![moonwell-bare-v2.png](../assets/b1/b16871d3103849ef7e6e5d9ba821d3ed6db487d82ec1a760bf7652b33e837958.png)

Live source: [versions/foxtrot/art/review/moonwell-bare-v2.png](../../versions/foxtrot/art/review/moonwell-bare-v2.png)

### moonwell-bare-v3.png

![moonwell-bare-v3.png](../assets/8d/8df31a876f72fd14a844de49276010b30dac570fc31a61e6518275aac80e801d.png)

Live source: [versions/foxtrot/art/review/moonwell-bare-v3.png](../../versions/foxtrot/art/review/moonwell-bare-v3.png)

### moonwell-dressed-v1.png

![moonwell-dressed-v1.png](../assets/b3/b34f935cede795d30e1b8f81f9aeed965afaca8c2a8b865eaaf31798bbec3a33.png)

Live source: [versions/foxtrot/art/review/moonwell-dressed-v1.png](../../versions/foxtrot/art/review/moonwell-dressed-v1.png)

### moonwell-dressed-v2.png

![moonwell-dressed-v2.png](../assets/78/7873adca61f9f95191e38f52d2883e2612d8fb5c588a9ad3fceada627b651aae.png)

Live source: [versions/foxtrot/art/review/moonwell-dressed-v2.png](../../versions/foxtrot/art/review/moonwell-dressed-v2.png)

### moonwell-dressed-v3.png

![moonwell-dressed-v3.png](../assets/5f/5faac1cb8932a28a0a2697ff8aa7daabc2f4058ba6e4dc3567fd440a74513a1d.png)

Live source: [versions/foxtrot/art/review/moonwell-dressed-v3.png](../../versions/foxtrot/art/review/moonwell-dressed-v3.png)

### moonwell-gameplay-v3.png

![moonwell-gameplay-v3.png](../assets/58/582e0f2db95063d2cf8e003b74b56bc914f700abd4248f0654c9c00fa59c4794.png)

Live source: [versions/foxtrot/art/review/moonwell-gameplay-v3.png](../../versions/foxtrot/art/review/moonwell-gameplay-v3.png)

### moonwell-replay-v3.proof.png

![moonwell-replay-v3.proof.png](../assets/bf/bf3c9579cefa001f8e8c094bd4565526d732878e05da70fe144fe088bb62cb4e.png)

Live source: [versions/foxtrot/art/review/moonwell-replay-v3.proof.png](../../versions/foxtrot/art/review/moonwell-replay-v3.proof.png)

### moonwell-plate-v1.png

![moonwell-plate-v1.png](../assets/70/7010feafa024629ac93954552de167a30864c70bd4760066c4cf73060fee6442.png)

Live source: [versions/foxtrot/art/runtime/moonwell-plate-v1.png](../../versions/foxtrot/art/runtime/moonwell-plate-v1.png)

### charlie-moonwell-concept-v1.png

![charlie-moonwell-concept-v1.png](../assets/f2/f23e9a22b7fae068dd9207d2b303045a9dcec6067cc21b7b43cc98d321aa5165.png)

Live source: [versions/foxtrot/art/source/charlie-moonwell-concept-v1.png](../../versions/foxtrot/art/source/charlie-moonwell-concept-v1.png)

### charlie-turnaround-guide-v1.png

![charlie-turnaround-guide-v1.png](../assets/33/334f3439989befb1e11c5a1844cea533cdb662b2cefc90f1c829230618c60bc7.png)

Live source: [versions/foxtrot/art/source/charlie-turnaround-guide-v1.png](../../versions/foxtrot/art/source/charlie-turnaround-guide-v1.png)

### moonwell-plate-v1.png

![moonwell-plate-v1.png](../assets/21/212fa7b9ac9aa02997ded34102a3bcfe5bb56496a04a30952114b6803b1872ec.png)

Live source: [versions/foxtrot/art/source/moonwell-plate-v1.png](../../versions/foxtrot/art/source/moonwell-plate-v1.png)

## Sources, prompts and reports

- [0005-foxtrot-snake.md](../assets/b7/b790f00a7ddea9881a7e660da5136421f849048afdd94db7e9ed8c07bdde8f03.md.txt) — [docs/decisions/0005-foxtrot-snake.md](../../docs/decisions/0005-foxtrot-snake.md)
- [.gitignore](../assets/53/531d0d253cec1addb97b2cb2d144b6589ff934513eb9c9b8cf882cb49e4c0c32) — [versions/foxtrot/.gitignore](../../versions/foxtrot/.gitignore)
- [PLAN.md](../assets/40/40adfaf8a75ad62959d141e9841d957c9b9b66e09ff9a8480984ef012a75be19.md.txt) — [versions/foxtrot/PLAN.md](../../versions/foxtrot/PLAN.md)
- [README.md](../assets/f5/f5037bc53af99925431827f9ccfefd09b1d33c0b24b87fe54a5d3a1a04effa53.md.txt) — [versions/foxtrot/README.md](../../versions/foxtrot/README.md)
- [arena.gd](../assets/53/5340991a711ab47d752dccbb48576686645e4cbc90dea65db7f1990497efac03.gd) — [versions/foxtrot/arena.gd](../../versions/foxtrot/arena.gd)
- [.gdignore](../assets/e3/e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855.txt) — [versions/foxtrot/art/review/.gdignore](../../versions/foxtrot/art/review/.gdignore) · [versions/foxtrot/art/source/.gdignore](../../versions/foxtrot/art/source/.gdignore)
- [moonwell-replay-v3.json](../assets/cb/cb5765a9b4b5ee99841fdc9a7db144c0afa4bc59c01869b758a9a3952efbda3e.json) — [versions/foxtrot/art/review/moonwell-replay-v3.json](../../versions/foxtrot/art/review/moonwell-replay-v3.json)
- [snake_head_art.gd](../assets/53/53a2d4e5b1e14adea5a3e2172ec294dd99854ea4e8fbd3dc2b9daa65b136b6a6.gd) — [versions/foxtrot/art/runtime/snake_head_art.gd](../../versions/foxtrot/art/runtime/snake_head_art.gd)
- [charlie-moonwell-concept-v1.txt](../assets/02/02dc32fc2c2321621df4f2eed9fd009b24f2359f959a4a5131f1dc73963e7d2c.txt) — [versions/foxtrot/art/source/charlie-moonwell-concept-v1.txt](../../versions/foxtrot/art/source/charlie-moonwell-concept-v1.txt)
- [charlie-turnaround-guide-v1.txt](../assets/67/6734b5e0f456ae8544b49d88bbc883aab36b729ef184f45d081e208a2efe6956.txt) — [versions/foxtrot/art/source/charlie-turnaround-guide-v1.txt](../../versions/foxtrot/art/source/charlie-turnaround-guide-v1.txt)
- [moonwell-plate-v1.txt](../assets/7a/7a9d647e33dfba4eab4b620a92c2458df84e199581e0ba4abf52dd689fdfd246.txt) — [versions/foxtrot/art/source/moonwell-plate-v1.txt](../../versions/foxtrot/art/source/moonwell-plate-v1.txt)
- [game.gd](../assets/4f/4fcf02906418880e2fee61fbbbe64ea360d7daa03a6ea41d73ced7e4f6511d7b.gd) — [versions/foxtrot/game.gd](../../versions/foxtrot/game.gd)
- [main.tscn](../assets/cc/cc9e75b6eef00c37f3ab7de20fefcd35226890e0bf2c6e67547cf119937ab82a.tscn) — [versions/foxtrot/main.tscn](../../versions/foxtrot/main.tscn)
- [project.godot](../assets/4e/4e79118ae78c8f9a5131086dc7bae9a2804f197fe1468a633e2e328b8b5a78e1.godot) — [versions/foxtrot/project.godot](../../versions/foxtrot/project.godot)
- [snake_outline.gdshader](../assets/c8/c85dd1d44a389d22338113b9d7ca3e051f6397860d57b48b88d6cefc99138bef.gdshader) — [versions/foxtrot/snake_outline.gdshader](../../versions/foxtrot/snake_outline.gdshader)
- [snake_renderer.gd](../assets/d5/d52bf1547be284841ffd91d8b92c5354c98c044628eedc88a348cc429b995f81.gd) — [versions/foxtrot/snake_renderer.gd](../../versions/foxtrot/snake_renderer.gd)
- [snake_skin.gdshader](../assets/38/387ba9c26f6b8a021274bf275b94bce63a03fca3b37a9c2ad5203b2911ca77ff.gdshader) — [versions/foxtrot/snake_skin.gdshader](../../versions/foxtrot/snake_skin.gdshader)
- [Launch-foxtrot.command](../assets/56/56f6a2c0be99708a4c2503ad9719afeafdfe7fdf53b4dd9a0962bf4cf6cded90.command) — [versions/foxtrot/tools/Launch-foxtrot.command](../../versions/foxtrot/tools/Launch-foxtrot.command)
- [capture.gd](../assets/e3/e374b67b2c8a46f4f5812d7ce76e3cd4b3558f8ca6e48bd8488e6dc933188139.gd) — [versions/foxtrot/tools/capture.gd](../../versions/foxtrot/tools/capture.gd)
- [check_game.gd](../assets/dd/dd22798f3d3976914efe0b620deeb1ab849a0f23d1247e1c212805460b35d23a.gd) — [versions/foxtrot/tools/check_game.gd](../../versions/foxtrot/tools/check_game.gd)
- [prepare_moonwell.gd](../assets/ca/caf0cb70381d2f6c17256ba828795173bea448d5c4135bc9a201470d33daab62.gd) — [versions/foxtrot/tools/prepare_moonwell.gd](../../versions/foxtrot/tools/prepare_moonwell.gd)
- [snake_rig_check.gd](../assets/18/18bcf708e5118955ad7743239a59eb8e17803138c3485d7525c36824fd8c62e5.gd) — [versions/foxtrot/tools/snake_rig_check.gd](../../versions/foxtrot/tools/snake_rig_check.gd)
- [ui.gd](../assets/fc/fc460f9880f6fed31152f29a2b36031789163e03931bdc23a7a697321a9babc9.gd) — [versions/foxtrot/ui.gd](../../versions/foxtrot/ui.gd)

## Related documentation

- [Play and review Foxtrot](../../versions/foxtrot/README.md)
- [Architecture decision](../../docs/decisions/0005-foxtrot-snake.md)
- [Native replay](../../versions/foxtrot/art/review/moonwell-replay-v3.mp4)
- [Eight runtime headings](../../versions/foxtrot/art/review/charlie-runtime-directions-v3.png)
- [Bandana at the same turn pose](../../versions/foxtrot/art/review/bandana-fit-v3.png)

## Archive record

42 source files, 41 distinct file contents. [Entry metadata](../entries/foxtrot-01-first-slice.json) · [Snapshot hashes and provenance](../index.json)
