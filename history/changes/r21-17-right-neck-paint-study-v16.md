# Snake v16 study: continue the full-thickness body beneath the jaw

[Main changelog](../../CHANGELOG.md) · [History guide](../README.md) · [Previous change](r21-16-snake-neck-shoulder-v15.md) · [Next change](r21-18-belly-jaw-paint-study-v17.md)

Generate a focused right/up-facing paint reference that keeps the body thick and hides its front end under the jaw.

Status: concept review pending. Change date: 2026-11-29.

Files first archived on 2026-11-29. This page displays immutable snapshots; source links open working files.

## What changed

Alexandre identified a remaining lower protuberance below the jaw and an occasional upper neck bump in the right/up-facing transition. He requested a generated image to clarify the desired appearance and said this directional turn was the remaining problem. The task is an image study and analysis, not another global renderer rewrite.

The built-in ImageGen tool produced target A from the supplied three-pose screenshot. It connected the cream throat but narrowed the neck. Alexandre rejected the narrowing and clarified the target: retain the body's thickness and simply draw it forward beneath the jaw. Target B uses the original screenshot as the edit target and A as an explicitly rejected thin-neck reference. The original feedback image, exact prompts and both unmodified generated outputs are retained.

Target B keeps a substantial tube beneath the head, with the head and jaw occluding its front end instead of a visible cap, lobe or thin connector. This is the intended local body-extension/occlusion target. Generated head details, proportions and resolution differ from the original sprite, so neither image is a registered replacement or evidence that the engine now implements the target. Target B remains a concept for review.

A read-only independent review identified both contour and surface issues. The retained v15 section report at 315 degrees samples widths around 30, 13.5, 27.5 and 30 px approaching the socket; a later zero-leak overlap test misses that earlier notch/re-expansion. The isolated-skull mask and fitted path are likely contributors, but those section samples alone do not isolate which causes the pinch. The shader also multiplies throat fitting by one minus dorsal visibility: around a 45-degree local tangent the body is about 90 percent dorsal, suppressing cream while the head painting still has a visible cream jaw. This is a likely contributor to the disconnected throat surface.

The proposed follow-up stays within roughly 300-345 degrees: continue the existing full-width body beneath the actual jaw root, replace the early pinch with an assembled head/body overlap, ease the upper contour, and match local throat visibility to that head painting. Do not create a thin neck bridge or change global turning speed based on this static study. Native mask/extension comparisons and turn review remain necessary before implementing or approving a renderer change.

Both output PNGs were visually inspected and verified as readable 2171 x 724 images with sips. Source artwork, runtime scripts and runtime exports were not changed. Godot suites and native motion were not rerun for this concept-only work. The coordinator preserved the requested correction, updated the plan and guides, and owns history integration. No commit, push or deployment was requested or performed.

## Verification

Two built-in ImageGen paint studies and their exact prompts were retained. Both PNGs are readable at 2171 x 724 and were inspected visually. Target A was rejected for neck thinning; target B follows the requested full-thickness body-under-jaw construction. This is not artistic approval, a registered sprite export, or a runtime fix; generated head details changed, and native implementation/motion checks remain pending. History build and the scoped factory gate passed.

```sh
sips -g pixelWidth -g pixelHeight epsilon/art/source/round-35-right-neck-study/painted-target-v16.png epsilon/art/source/round-35-right-neck-study/painted-target-v16b.png
python3 history/tools/history.py build
python3 tools/factory.py verify --session right-neck-paint-study-v16
```

## Images and artwork

### painted-target-v16.png

![painted-target-v16.png](../assets/03/0396fa7bdf246333697d894d80087cfe6f6bda7cdc4957eabb8e6a04ec35ec38.png)

Live source: [versions/epsilon/art/source/round-35-right-neck-study/painted-target-v16.png](../../versions/epsilon/art/source/round-35-right-neck-study/painted-target-v16.png)

### painted-target-v16b.png

![painted-target-v16b.png](../assets/c3/c367aa06a7aeed143b2508ea0594fb6bf793263a8fb0fce1da336aba77af8014.png)

Live source: [versions/epsilon/art/source/round-35-right-neck-study/painted-target-v16b.png](../../versions/epsilon/art/source/round-35-right-neck-study/painted-target-v16b.png)

### user-right-neck-v15.png

![user-right-neck-v15.png](../assets/7d/7dfed14ddec72b5aaaa034401a948ccaa670e255e94ee4661f8d6cb5143a1f68.png)

Live source: [versions/epsilon/art/source/round-35-right-neck-study/user-right-neck-v15.png](../../versions/epsilon/art/source/round-35-right-neck-study/user-right-neck-v15.png)

## Sources, prompts and reports

- [COORDINATION.md](../assets/05/052186ee2673c1f559e9a246502f61ec3e1530ef5698606cc2069d3a07b2ad12.md.txt) — [versions/epsilon/COORDINATION.md](../../versions/epsilon/COORDINATION.md)
- [PLAN.md](../assets/c2/c28ce7da48e87c538d6145ce6a42cb1d17fd0e869592e28dc2b1816020bae507.md.txt) — [versions/epsilon/PLAN.md](../../versions/epsilon/PLAN.md)
- [PRODUCTION.md](../assets/cf/cf82da6b785576bff85bbd71aabdcd9cd3ceb160194d8c2e17568e05cd4f5939.md.txt) — [versions/epsilon/PRODUCTION.md](../../versions/epsilon/PRODUCTION.md)
- [README.md](../assets/be/be54a51f7226c21f5eae05b0b71489e2846bcb41471b3ae6bc6e9c1f5b8cedf0.md.txt) — [versions/epsilon/art/previews/round-35-right-neck-study/README.md](../../versions/epsilon/art/previews/round-35-right-neck-study/README.md)
- [painted-target-v16.prompt.txt](../assets/63/6335080ce43061c22eefe1a95817b6202ac5bbed8f464ec063f8ca8170a2781b.txt) — [versions/epsilon/art/source/round-35-right-neck-study/painted-target-v16.prompt.txt](../../versions/epsilon/art/source/round-35-right-neck-study/painted-target-v16.prompt.txt)
- [painted-target-v16b.prompt.txt](../assets/c2/c2a57623a1106578a7f375a6a2f11ad8d518cf7d8d0e0c42c2e02b98cbaa0007.txt) — [versions/epsilon/art/source/round-35-right-neck-study/painted-target-v16b.prompt.txt](../../versions/epsilon/art/source/round-35-right-neck-study/painted-target-v16b.prompt.txt)

## Related documentation

- [Target B and scoped implementation notes](../../versions/epsilon/art/previews/round-35-right-neck-study/README.md)

## Archive record

9 source files, 9 distinct file contents. [Entry metadata](../entries/r21-17-right-neck-paint-study-v16.json) · [Snapshot hashes and provenance](../index.json)
