# Study a continuous folded bandana using game references

[Main changelog](../../CHANGELOG.md) · [History guide](../README.md) · [Previous change](r24-31-bandana-opposed-directional-v4.md) · [Next change](r24-33-bandana-study-workflow-notes.md)

Reject v4's disconnected appearance and generate two smaller assembled East/North cloth concepts, guided by official game imagery and documented sprite workflows.

Status: review pending. Change date: 2026-11-30.

Files first archived on 2026-11-30. This page displays immutable snapshots; source links open working files.

## What changed

Alexandre supplied straight and bent North screenshots and rejected the live bandana appearance. The independent review found a green gap between wrap and triangle, a flat strap silhouette and excess bulk from old collar paint in the knot crop. Prior v4 checks establish stable roots and part presence, not convincing fabric or continuous cloth. V4 is marked artistically rejected while its immutable code, art and prior checks remain intact.

Research uses official Nintendo Pokémon Mystery Dungeon: Rescue Team DX character art for compact folded neck-cloth shape, and Heart Machine Hyper Light Drifter media for readable small pixel cloth. These are visual references, not claims about either game's internal implementation. Aseprite documentation supports registered frame/layer cels; Spine documentation supports bone attachments and draw order. The proposed Charlie pipeline authors the complete garment on the actual neck before extracting registered layers, preserving the existing flexible neck.

Built-in image generation edits the existing East close-up and the user's straight North screenshot into one assembled two-pose concept. The first raw version connects the triangle into a curved fold but is too large. A targeted second raw edit reduces the flap, knot and wrap. Both raw outputs, both exact prompts, tool/input provenance and both user screenshots are preserved under new names. No third-party game asset is used as an input.

V2 places the East triangle near the cream flank and the North triangle on screen right, with one compact opposite knot in each pose. Independent review finds no obvious detached tab, duplicate knot or same-side placement in these static images. The wrap remains thick and the gold chevron prominent. A nearest-neighbor readability thumbnail is inspected, but is explicitly approximate and not a calibrated native capture.

Six PNGs pass structure, CRC, dimensions and SHA256 checks; original-input/prompt manifest hashes match. Godot's CPU image helper verifies exact decoded PNG thumbnail readback. All 1,537 protected presentation/export/test/domain/application/project configuration states match the original task baseline. No runtime script, exported sprite or setting changes, and no new engine scene or motion validation is claimed.

Artistic approval, exact original anatomy/pixel identity, South/West and intermediate views, production layer extraction, stable motion, Web and phone checks remain open. The live map retains rejected v4 until a later implementation. This delivery covers researched guidance and generated static appearance studies only; no commit, push or deployment.

## Verification

PASS: six concept/reference PNG CRC/dimension/hash checks, source/prompt manifest, exact thumbnail PNG readback and 1,537 protected runtime states. Independent static review finds connected cloth with a single opposite knot in each v2 pose. Relative wrap thickness and gold mark still require judgment. No new engine scene, registered production fit, exact original pixels, motion, Web/phone verification or artistic approval is claimed. Final history/factory gate reported separately.

```sh
Built-in image_gen.imagegen using prompt-assembled-v1.txt and the recorded two image inputs
Built-in image_gen.imagegen using prompt-assembled-v2.txt and assembled-cloth-v1.png
epsilon/tools/godot.sh --headless --path /tmp --script /tmp/sinaps-bandana-thumbnail-review.gd (exact helper preserved as thumbnail-review.gd.txt)
python3 epsilon/art/previews/round-61-bandana-study/verify-study.py
Visual inspection of supplied screenshots, generated v1/v2 and nearest-neighbor readability thumbnail; independent appearance review
python3 history/tools/history.py build
python3 tools/factory.py verify --session charlie-bandana-assembled-study-v5
```

## Images and artwork

### east-detail-nearest4x-v1.png

![east-detail-nearest4x-v1.png](../assets/e0/e054f7c42dfaf1cc08defc85d46284eb01fdd415496b498f7a7e1bf9a698616c.png)

Live source: [versions/epsilon/art/previews/round-60-bandana-directional/east-detail-nearest4x-v1.png](../../versions/epsilon/art/previews/round-60-bandana-directional/east-detail-nearest4x-v1.png)

### readability-nearest4x-v2.png

![readability-nearest4x-v2.png](../assets/83/832444456a06f482666485377ece390d0d7875485db7ce7ca823b04cf4511883.png)

Live source: [versions/epsilon/art/previews/round-61-bandana-study/readability-nearest4x-v2.png](../../versions/epsilon/art/previews/round-61-bandana-study/readability-nearest4x-v2.png)

### readability-thumbnail-v2.png

![readability-thumbnail-v2.png](../assets/dd/dd0fe4d4fd2c4a7347f938003684d278b6f4cc54013b1edd95469470da86f13c.png)

Live source: [versions/epsilon/art/previews/round-61-bandana-study/readability-thumbnail-v2.png](../../versions/epsilon/art/previews/round-61-bandana-study/readability-thumbnail-v2.png)

### assembled-cloth-v1.png

![assembled-cloth-v1.png](../assets/20/204f1d4b3d3d5e1f34786bc6d1b9416c7def774f0763586968a242f58ac20d51.png)

Live source: [versions/epsilon/art/source/round-61-bandana-study/assembled-cloth-v1.png](../../versions/epsilon/art/source/round-61-bandana-study/assembled-cloth-v1.png)

### assembled-cloth-v2.png

![assembled-cloth-v2.png](../assets/7b/7ba62a25d17b916aefb5cecdf7cd90b29a3a2302f64907296ac57cc640cf5298.png)

Live source: [versions/epsilon/art/source/round-61-bandana-study/assembled-cloth-v2.png](../../versions/epsilon/art/source/round-61-bandana-study/assembled-cloth-v2.png)

### user-north-bend-v1.png

![user-north-bend-v1.png](../assets/cf/cf03976bd442e032d2ac5b0dc333dc2484915fb239cb6ef0e99cb32d54926ac8.png)

Live source: [versions/epsilon/art/source/round-61-bandana-study/user-north-bend-v1.png](../../versions/epsilon/art/source/round-61-bandana-study/user-north-bend-v1.png)

### user-north-straight-v1.png

![user-north-straight-v1.png](../assets/9d/9d1dd27f02f83f09f15ee1d0d555cb12a0fcc3b241195cef0ce6aeead5363a30.png)

Live source: [versions/epsilon/art/source/round-61-bandana-study/user-north-straight-v1.png](../../versions/epsilon/art/source/round-61-bandana-study/user-north-straight-v1.png)

## Sources, prompts and reports

- [ART-DIRECTION.md](../assets/5a/5a3caf9de0e792f618237b2de06f22b77a2dc1cf416fd50e79c03bec04f1035a.md.txt) — [versions/epsilon/ART-DIRECTION.md](../../versions/epsilon/ART-DIRECTION.md)
- [PLAN.md](../assets/37/37f6bb3ca8ab790238c33aa62d66acfe03bc95f6ce8fd45312d493ea00cb9e69.md.txt) — [versions/epsilon/PLAN.md](../../versions/epsilon/PLAN.md)
- [README.md](../assets/31/311cdb99a6bfd1bbbb4e007020cf9177e23db691856b94a76166c3690c5b6018.md.txt) — [versions/epsilon/README.md](../../versions/epsilon/README.md)
- [independent-review-v1.txt](../assets/8a/8a8efcf7a251367ef7b8d4cf50dfb268ad8ccd843cf1a796c3479964113873ec.txt) — [versions/epsilon/art/previews/round-61-bandana-study/independent-review-v1.txt](../../versions/epsilon/art/previews/round-61-bandana-study/independent-review-v1.txt)
- [runtime-protection-v1.json](../assets/5f/5fda95ff649ddf517a751b2a234278b4e9f9a96f63bdb37698f94370001579a5.json) — [versions/epsilon/art/previews/round-61-bandana-study/runtime-protection-v1.json](../../versions/epsilon/art/previews/round-61-bandana-study/runtime-protection-v1.json)
- [study-checks-v1.json](../assets/bf/bf2faf24ca5894826f038445c41515421cf7fc1981649e3d55e00e4da9998fc2.json) — [versions/epsilon/art/previews/round-61-bandana-study/study-checks-v1.json](../../versions/epsilon/art/previews/round-61-bandana-study/study-checks-v1.json)
- [thumbnail-checks-v2.json](../assets/62/6261f7b6f281d83b2f7341169d821dbc8913a4b1abcd0d2d9d071e9a733d044d.json) — [versions/epsilon/art/previews/round-61-bandana-study/thumbnail-checks-v2.json](../../versions/epsilon/art/previews/round-61-bandana-study/thumbnail-checks-v2.json)
- [thumbnail-review.gd.txt](../assets/ce/cef43f96426b33f17324df90f09e8fec0595300882d4bb81ddd250175c188c07.txt) — [versions/epsilon/art/previews/round-61-bandana-study/thumbnail-review.gd.txt](../../versions/epsilon/art/previews/round-61-bandana-study/thumbnail-review.gd.txt)
- [verify-study.py](../assets/55/55e42879d9d91f0018a70c7b7a9a9a3496527e1e0c358f0dd47a9fd88e4e1b04.py) — [versions/epsilon/art/previews/round-61-bandana-study/verify-study.py](../../versions/epsilon/art/previews/round-61-bandana-study/verify-study.py)
- [generation-manifest-v1.json](../assets/14/1473eb3672edebf65e70d0353e73cc9756d98683e0257ca39c814412f1940c61.json) — [versions/epsilon/art/source/round-61-bandana-study/generation-manifest-v1.json](../../versions/epsilon/art/source/round-61-bandana-study/generation-manifest-v1.json)
- [prompt-assembled-v1.txt](../assets/21/21d0c0d001bf6d504a0307ffe80f429e9bbd3f53c9619a9d0a2582cfd89734c3.txt) — [versions/epsilon/art/source/round-61-bandana-study/prompt-assembled-v1.txt](../../versions/epsilon/art/source/round-61-bandana-study/prompt-assembled-v1.txt)
- [prompt-assembled-v2.txt](../assets/f1/f1b8ffd0af500a05a8535d5e51c14d3ecec6caeffe00df00a84998148d7a5013.txt) — [versions/epsilon/art/source/round-61-bandana-study/prompt-assembled-v2.txt](../../versions/epsilon/art/source/round-61-bandana-study/prompt-assembled-v2.txt)

## Related documentation

- [Smaller assembled East/North concept](../../versions/epsilon/art/source/round-61-bandana-study/assembled-cloth-v2.png)
- [Research, workflow and limits](../../versions/epsilon/art/previews/round-61-bandana-study/game-references-v1.md)
- [Review and preserved prompts](../../versions/epsilon/art/previews/round-61-bandana-study/README.md)

## Archive record

19 source files, 19 distinct file contents. [Entry metadata](../entries/r24-32-bandana-assembled-cloth-study-v5.json) · [Snapshot hashes and provenance](../index.json)
