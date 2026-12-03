# Snake v17 study: connect the cream belly directly into the jaw

[Main changelog](../../CHANGELOG.md) · [History guide](../README.md) · [Previous change](r21-17-right-neck-paint-study-v16.md) · [Next change](r21-19-belly-jaw-runtime-v18.md)

Correct the interrupted pale underside in the three-pose full-thickness neck reference.

Status: concept review pending. Change date: 2026-11-29.

Files first archived on 2026-11-29. This page displays immutable snapshots; source links open working files.

## What changed

Alexandre identified that the white belly was interrupted instead of aligning with the white jaw in the previous full-thickness target. This revision corrects that image study while retaining the requested substantial body continuing beneath the head.

The built-in ImageGen tool edited target B with a continuous cream ventral band from the cropped body into the jaw in all three poses. Transverse belly plates continue through the bend; the intervening green patches are removed. The exact prompt and original generated output are preserved. Earlier study images remain unchanged.

The output was visually inspected in all three poses and its dimensions verified as 2172 x 724. The image communicates the requested surface continuity, but is unregistered generated artwork with possible detail/contour changes, not a replacement sprite or artistic approval.

The runtime follow-up remains local to approximately 300-345 degrees: retain body width, continue beneath the jaw, and align the visible cream edge without green wedges or detached pale patches. This task changes only the image study and relevant guides. No engine scripts or exports changed, and Godot suites/native motion captures were not rerun.

History build and the scoped factory gate passed. No commit, push or deployment was performed.

## Verification

The generated PNG was visually inspected in all three poses and is readable at 2172 x 724. Cream belly plates now continue directly into the jaw in this image study. Runtime remains unchanged, with native implementation and motion verification pending. History build and the scoped factory gate passed.

```sh
sips -g pixelWidth -g pixelHeight epsilon/art/source/round-36-belly-jaw-study/painted-target-v17.png
python3 history/tools/history.py build
python3 tools/factory.py verify --session right-belly-jaw-study-v17
```

## Images and artwork

### painted-target-v17.png

![painted-target-v17.png](../assets/c2/c21f11ea3469f6722bb09d4a169f9de8c4ab4a5cdb8cee06e7b968d6fbf16887.png)

Live source: [versions/epsilon/art/source/round-36-belly-jaw-study/painted-target-v17.png](../../versions/epsilon/art/source/round-36-belly-jaw-study/painted-target-v17.png)

## Sources, prompts and reports

- [COORDINATION.md](../assets/29/290326a396970e39a925d02472bcd42155d95eb32c5f12c185164f03de3c36db.md.txt) — [versions/epsilon/COORDINATION.md](../../versions/epsilon/COORDINATION.md)
- [PLAN.md](../assets/43/439f7287460edb37252b29713ff741a2f9a38caf26283d620d46b318913d248b.md.txt) — [versions/epsilon/PLAN.md](../../versions/epsilon/PLAN.md)
- [PRODUCTION.md](../assets/28/289a222536dcc9be7ac1a6b2f0d52905ab077c92add272ad931fe39656792035.md.txt) — [versions/epsilon/PRODUCTION.md](../../versions/epsilon/PRODUCTION.md)
- [README.md](../assets/ca/ca40de7d563a7960281a083face6cfc43d9f8bba7e1989309b278f165591d20d.md.txt) — [versions/epsilon/art/previews/round-36-belly-jaw-study/README.md](../../versions/epsilon/art/previews/round-36-belly-jaw-study/README.md)
- [painted-target-v17.prompt.txt](../assets/29/29faaca9c24def5045cb7888af5a17706f254cddf9862ce7087b8f411f0a52bd.txt) — [versions/epsilon/art/source/round-36-belly-jaw-study/painted-target-v17.prompt.txt](../../versions/epsilon/art/source/round-36-belly-jaw-study/painted-target-v17.prompt.txt)

## Related documentation

- [Continuous belly-to-jaw target and prompt](../../versions/epsilon/art/previews/round-36-belly-jaw-study/README.md)

## Archive record

6 source files, 6 distinct file contents. [Entry metadata](../entries/r21-18-belly-jaw-paint-study-v17.json) · [Snapshot hashes and provenance](../index.json)
