# Restore Charlie’s green scale contrast and balance the cream paint

[Main changelog](../../CHANGELOG.md) · [History guide](../README.md) · [Previous change](r24-38-bandana-in-game-v6.md) · [Next change](r24-39-bandana-v6-rejection-feedback.md)

Deepen the greens on the head and body, tone down the cream belly and restore warmer ivory to the jaw.

Status: review pending. Change date: 2026-11-30.

Files first archived on 2026-11-30. This page displays immutable snapshots; source links open working files.

## What changed

The original Twilight Forest gameplay illustration was the reference. In the East profile the live green midtones were brighter and the green brightness spread was narrower. The belly cream was brighter; the jaw cream was cooler and dimmer.

The head and body materials now share a continuous green tone curve with independently tuned strength. The body grades its existing cream scute band. The head applies a separate warmth and brightness correction to suitable lower-face pigment. The grade operates on RGB after paint selection, with nearest source sampling and plain mode preserved.

In the East sample, green P90–P10 went from 108 to 123 on the head (original 125) and 116 to 128 on the body (original 126), on a 0–255 display-brightness scale. Median cream moved from 194 to 184 on the belly (original 188) and from 175 to 187 on the jaw (original 197). A broader sample corroborates the directions of change.

Native captures covered 32 headings in both wardrobe settings and three tight turns. Coverage and outer ink stayed exact, along with the sampled amber eye and exposed bandana pixels and the board pixels outside Charlie in the comparison. All 18 engine suites passed. The selected-scene Web preset includes the shader resource, and its exported pack opened on macOS. Artistic approval and actual browser and phone validation are pending.

## Verification

PASS native visual inspection and pixel checks on Apple M1 Pro with Godot 4.6.3 Compatibility, 64 heading and wardrobe poses and three tight turns. PASS all 18 required engine suites, Web proof pack resource inclusion and isolated native launch. Artistic approval and browser and phone verification remain pending.

```sh
epsilon/tools/godot.sh --path epsilon --script res://tests/capture_charlie_paint_grade.gd
SINAPS_CHECK_REPORT_DIR=<temporary report directory> epsilon/tools/check_godot.sh
epsilon/tools/godot.sh --headless --path epsilon --export-pack 'Web proof' <temporary pack>
epsilon/tools/godot.sh --path <temporary directory> --main-pack <temporary pack> --quit-after 25
python3 history/tools/history.py build
python3 tools/factory.py verify --session charlie-paint-contrast-v1
```

## Images and artwork

### native-charlie-grade-v1.png

![native-charlie-grade-v1.png](../assets/d0/d0d9584462da67054187e958b350cf748ca335296d815a26555a52449debb2b3.png)

Live source: [versions/epsilon/art/previews/round-65-charlie-paint-contrast/native-charlie-grade-v1.png](../../versions/epsilon/art/previews/round-65-charlie-paint-contrast/native-charlie-grade-v1.png)

### original-before-after-3x-v1.png

![original-before-after-3x-v1.png](../assets/3b/3b8c71281be0e30dfbf204d2066edf2a264ded9412553990d7d91fdcb8c21e5e.png)

Live source: [versions/epsilon/art/previews/round-65-charlie-paint-contrast/original-before-after-3x-v1.png](../../versions/epsilon/art/previews/round-65-charlie-paint-contrast/original-before-after-3x-v1.png)

## Sources, prompts and reports

- [ART-DIRECTION.md](../assets/ed/ed99bfdd53f08be241b121374c58124768ab3dceca01b9901fdc6992590740e0.md.txt) — [versions/epsilon/ART-DIRECTION.md](../../versions/epsilon/ART-DIRECTION.md)
- [COORDINATION.md](../assets/74/74a8afd36777f4895094b258cad7dc1ee63328ddb9b47881171ffa460d5d2a88.md.txt) — [versions/epsilon/COORDINATION.md](../../versions/epsilon/COORDINATION.md)
- [PLAN.md](../assets/cb/cb62be383a4494bedccb3fdc20c68b152388d237981de2fed008e25760c8c506.md.txt) — [versions/epsilon/PLAN.md](../../versions/epsilon/PLAN.md)
- [README.md](../assets/a1/a111ef3a794b84f23564e120c178f30323dd8ebb5097e431c4ea035df8ccab55.md.txt) — [versions/epsilon/art/previews/round-65-charlie-paint-contrast/README.md](../../versions/epsilon/art/previews/round-65-charlie-paint-contrast/README.md)
- [east-pigment-measurements-v1.json](../assets/b0/b05d3de7c9def2a2c2f1cd2c558101cc944e3041c1288fc94fbb32bdd11c5e2a.json) — [versions/epsilon/art/previews/round-65-charlie-paint-contrast/east-pigment-measurements-v1.json](../../versions/epsilon/art/previews/round-65-charlie-paint-contrast/east-pigment-measurements-v1.json)
- [engine-suite-v1.txt](../assets/90/909efb55b4f023c0f7b6e61748253148ce6c382e0164b4c1c6d4c2895d3ae620.txt) — [versions/epsilon/art/previews/round-65-charlie-paint-contrast/engine-suite-v1.txt](../../versions/epsilon/art/previews/round-65-charlie-paint-contrast/engine-suite-v1.txt)
- [native-paint-checks-v1.json](../assets/36/368efca5f6d73aa2ea9597aba8f0c41e6bf72c81763f228db93de19ed7afe26e.json) — [versions/epsilon/art/previews/round-65-charlie-paint-contrast/native-paint-checks-v1.json](../../versions/epsilon/art/previews/round-65-charlie-paint-contrast/native-paint-checks-v1.json)
- [web-pack-smoke-v1.txt](../assets/f7/f767693dd6211b4f5d08fb146f8803eaf0cfa838b36de7ec22a3ece974f6c9c1.txt) — [versions/epsilon/art/previews/round-65-charlie-paint-contrast/web-pack-smoke-v1.txt](../../versions/epsilon/art/previews/round-65-charlie-paint-contrast/web-pack-smoke-v1.txt)
- [export_presets.cfg](../assets/14/141419ca9b5fbf4d84691615018cc37d14a377f55d01b00a2bcdc5669030350c.cfg) — [versions/epsilon/export_presets.cfg](../../versions/epsilon/export_presets.cfg)
- [charlie_paint_grade.gdshaderinc](../assets/06/0663921623e647b8c4725b54707922d9b43a65fc8f536fa201ac4d8c7003f70e.gdshaderinc) — [versions/epsilon/presentation/charlie2d/charlie_paint_grade.gdshaderinc](../../versions/epsilon/presentation/charlie2d/charlie_paint_grade.gdshaderinc)
- [head_led_palette.gdshader](../assets/0e/0e45a5ced252ce64ce5801867f789f407853ec24e0651baa68e94444097157e4.gdshader) — [versions/epsilon/presentation/charlie2d/head_led_palette.gdshader](../../versions/epsilon/presentation/charlie2d/head_led_palette.gdshader)
- [head_led_skin.gdshader](../assets/1f/1f2841ac9aaf9081b7356b8a9261a09bd73be10ceb91accf6461c0f34970d56c.gdshader) — [versions/epsilon/presentation/charlie2d/head_led_skin.gdshader](../../versions/epsilon/presentation/charlie2d/head_led_skin.gdshader)
- [capture_charlie_paint_grade.gd](../assets/15/15f0133699dc11b5fef68673ce787de3a6b1a2461fbb1ae21d3a632fc579709a.gd) — [versions/epsilon/tests/capture_charlie_paint_grade.gd](../../versions/epsilon/tests/capture_charlie_paint_grade.gd)

## Related documentation

- [Original Twilight Forest illustration](../../versions/epsilon/art/previews/round-01/a-twilight-v1.png)
- [Clean outline v4](r24-37-charlie-clean-outline-v4.md)

## Archive record

15 source files, 15 distinct file contents. [Entry metadata](../entries/r24-38-charlie-paint-contrast-v1.json) · [Snapshot hashes and provenance](../index.json)
