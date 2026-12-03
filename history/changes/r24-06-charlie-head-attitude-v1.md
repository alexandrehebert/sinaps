# Charlie head attitude: three assertive but cute 2D design attempts

[Main changelog](../../CHANGELOG.md) · [History guide](../README.md) · [Previous change](r24-05-charlie-2d-prototype-guide.md) · [Next change](r24-07-charlie-2d-perspective-v2.md)

Compare a restrained original-like wedge, mischievous brow and firmer muzzle across profile, rising and rear views before altering the turn animation.

Status: review pending. Change date: 2026-11-29.

Files first archived on 2026-11-29. This page displays immutable snapshots; source links open working files.

## What changed

Alexandre found the horizontal/rising prototype head too round and requested several attempts with more aggression while retaining cuteness, plus an explicit goal. The studies focus on a flatter crown, natural brow ridge, more defined wedge muzzle and jaw corner while preserving Charlie's olive/teal scales, generous amber slit eye, rounded snout tip and restrained mouth corner. No bandana is drawn. The current assembled animation remains unchanged.

Three built-in ImageGen calls produced separately named original 2172x724 A/B/C sheets, each with four requested views: East, about35degrees toward North, about70degrees toward North and the North/back view. Every call uses the same three read-only reference crops: exact approved64x43 head enlarged8x nearest, original portrait head for wedge/brow anatomy, and overly round current prototype head enlarged5x nearest. Exact prompts, full original outputs and reference crops are retained together; no API/CLI fallback or replacement of source artwork was used.

A is the restrained original-like correction. B strengthens cheek/brow and a slightly more playful mouth. C pushes the flatter, firmer muzzle silhouette furthest while retaining the warm eye. C is the coordinator's preferred silhouette direction, and independent visual review also favors C's shape while finding B friendlier. This is a review recommendation, not Alexandre's approval or an instruction to replace the runtime sprites.

An independent worker owned the comparison helper and panel, then reviewed all12 poses. The initial equal-grid comparison clips muzzles because generated heads cross nominal source-cell boundaries. It remains preserved as v1. The corrected v2 uses actual foreground projection gaps and padding to crop complete designs, with one common nearest scale per sheet, recorded source rectangles and SHA256 hashes. All12 complete heads/necks are visible without neighboring fragments. Actual original/current heads appear separately at3x native size. The concept rows are normalized review images, not production-native-size sprites.

All source/result PNGs decode; comparison Swift typecheck and12 in-bounds source-rectangle checks pass. A preservation report verifies40 original/source/runtime states match the factory starting hashes. The original illustrations, approved head pixels, existing 2D frames/playback and old media are unchanged. This task modifies concept art and design documentation only, so Godot suites and native animation captures were not rerun and are not claimed as verification of these drawings.

All final North drawings show green back without profile eyes or cream side stripes. The rising-view angles are prompt intentions, not measured headings: these heads still pitch upward more than they turn away under the fixed camera. C retains more visible amber in its requested70degree view, the generated clusters are coarser than the original, and crown patterns/volume vary between views. Final likeness, pixel cleanup, camera registration and continuous occlusion animation remain open. No gameplay, commit, push, deployment or external messaging was performed.

## Verification

Three complete four-view design attempts generated and reviewed. PNG decoding, Swift typecheck, all12 comparison source rectangles and40 unchanged original/runtime states pass. V1 grid-crop comparison is rejected and retained; v2 complete-design comparison passes visual packing review. C is preferred for silhouette and B for friendly expression, without artistic approval. Native pixel fidelity, exact camera headings and animation registration remain open. No engine or gameplay changes were made. History build and scoped factory delivery pass:120 generated pages,3545 immutable files and all19 changed maintained file states covered; previous artifact bindings remain unchanged.

```sh
python3 tools/factory.py start charlie-head-attitude-v1 --scope 'epsilon/art/sources/charlie-head-attitude-v1/**' --scope 'epsilon/art/previews/round-41-charlie-head-attitude/**' --scope 'epsilon/tools/charlie_head_attitude_*' --scope 'epsilon/ART-DIRECTION.md' --scope 'epsilon/PLAN.md' --scope 'history/entries/r24-06-charlie-head-attitude-v1.json'
swift -module-cache-path /tmp/sinaps-head-swift-cache epsilon/tools/charlie_head_attitude_reference.swift
swiftc -typecheck -module-cache-path /tmp/sinaps-head-swift-cache epsilon/tools/charlie_head_attitude_compare.swift
swift -module-cache-path /tmp/sinaps-head-swift-cache epsilon/tools/charlie_head_attitude_compare.swift
Read .factory/work/charlie-head-attitude-v1.json; compare SHA256 of original identity artwork and existing2D playback/exports; save preserved-source-check-v1.json
Visually inspect A/B/C originals and comparison-v2.png; check all12 complete poses, brow/muzzle character, eye/underside occlusion, no garment, fair scaling and no crop fragments
python3 history/tools/history.py build
python3 tools/factory.py verify --session charlie-head-attitude-v1
```

## Images and artwork

### assembled-v3-000.png

![assembled-v3-000.png](../assets/cc/cc44f02d2ee048885a34d62c6db72150e441d609b75a16eaa643608f49e02c1b.png)

Live source: [versions/epsilon/art/exports/charlie-2d-master-v1/assembled-v3-000.png](../../versions/epsilon/art/exports/charlie-2d-master-v1/assembled-v3-000.png)

### e-closed.png

![e-closed.png](../assets/f4/f428ef2a66f6fdee21fb70a0507ad4e3fc8097480f0dda378727fedbb8f12dce.png)

Live source: [versions/epsilon/art/exports/snake-rig-v7/e-closed.png](../../versions/epsilon/art/exports/snake-rig-v7/e-closed.png)

### a-twilight-v1.png

![a-twilight-v1.png](../assets/13/13ea6033583156e4d2b97cab6efbfc752c7ca1fb31840b5f005def7e02923fc1.png)

Live source: [versions/epsilon/art/previews/round-01/a-twilight-v1.png](../../versions/epsilon/art/previews/round-01/a-twilight-v1.png)

### comparison-v1.png

![comparison-v1.png](../assets/2b/2bbd2540d1d92fd694e3dee2cd9519793fddfa4b221c784b1ae17d046b5af158.png)

Live source: [versions/epsilon/art/previews/round-41-charlie-head-attitude/comparison-v1.png](../../versions/epsilon/art/previews/round-41-charlie-head-attitude/comparison-v1.png)

### comparison-v2.png

![comparison-v2.png](../assets/ab/ab3bfc887d34fc53643984894a5b368aa294f2937c61d7569079a08bb9eed6d0.png)

Live source: [versions/epsilon/art/previews/round-41-charlie-head-attitude/comparison-v2.png](../../versions/epsilon/art/previews/round-41-charlie-head-attitude/comparison-v2.png)

### attempt-a-v1.png

![attempt-a-v1.png](../assets/b6/b6b9e2f64d62d7242e586c62a76286e4e342d3d4d5ed916b87c4ac09624ccb48.png)

Live source: [versions/epsilon/art/sources/charlie-head-attitude-v1/attempt-a-v1.png](../../versions/epsilon/art/sources/charlie-head-attitude-v1/attempt-a-v1.png)

### attempt-b-v1.png

![attempt-b-v1.png](../assets/d2/d27eaa4a513dcfaf0ee2d61e1ab42652954a84e7517b7dac9f9e43c6b5e4bb7f.png)

Live source: [versions/epsilon/art/sources/charlie-head-attitude-v1/attempt-b-v1.png](../../versions/epsilon/art/sources/charlie-head-attitude-v1/attempt-b-v1.png)

### attempt-c-v1.png

![attempt-c-v1.png](../assets/c0/c096dded1e212891657c4f3412620ac28f1935c5a94b6ce09dcd2e1187383867.png)

Live source: [versions/epsilon/art/sources/charlie-head-attitude-v1/attempt-c-v1.png](../../versions/epsilon/art/sources/charlie-head-attitude-v1/attempt-c-v1.png)

### current-head-reference-v1.png

![current-head-reference-v1.png](../assets/44/440023d66d2b28b0ffdb8e6c6389cb2456b0d66d769ec3f65deaa59edd426206.png)

Live source: [versions/epsilon/art/sources/charlie-head-attitude-v1/current-head-reference-v1.png](../../versions/epsilon/art/sources/charlie-head-attitude-v1/current-head-reference-v1.png)

### original-head-reference-v1.png

![original-head-reference-v1.png](../assets/dd/dde290d4d21149fb4d4f8d9bcecbae18adf7a06e02eb2adab48cebf9055bcd31.png)

Live source: [versions/epsilon/art/sources/charlie-head-attitude-v1/original-head-reference-v1.png](../../versions/epsilon/art/sources/charlie-head-attitude-v1/original-head-reference-v1.png)

### portrait-head-reference-v1.png

![portrait-head-reference-v1.png](../assets/ae/ae4e10d4820e8ee1c715329f126744141d7f2b22100832d01b72bd114be53852.png)

Live source: [versions/epsilon/art/sources/charlie-head-attitude-v1/portrait-head-reference-v1.png](../../versions/epsilon/art/sources/charlie-head-attitude-v1/portrait-head-reference-v1.png)

## Sources, prompts and reports

- [ART-DIRECTION.md](../assets/59/59824df287a35b51107aed24fc2f6218b43d6bd5d80a2e5c1880d786378b34e4.md.txt) — [versions/epsilon/ART-DIRECTION.md](../../versions/epsilon/ART-DIRECTION.md)
- [PLAN.md](../assets/26/26cf4ec073ff8d8518b4fe81b4c7e207782231d8c3db5f491f056b78210e437a.md.txt) — [versions/epsilon/PLAN.md](../../versions/epsilon/PLAN.md)
- [README.md](../assets/00/001f23495064e2f16698bb323f39b1bd4ee4a4bd3c2c48d3abba5fd3d963a775.md.txt) — [versions/epsilon/art/previews/round-41-charlie-head-attitude/README.md](../../versions/epsilon/art/previews/round-41-charlie-head-attitude/README.md)
- [comparison-checks-v1.json](../assets/24/248327fb1047f10f750c290005c7ab485323a916355c726135ccf27d3ed0f4fc.json) — [versions/epsilon/art/previews/round-41-charlie-head-attitude/comparison-checks-v1.json](../../versions/epsilon/art/previews/round-41-charlie-head-attitude/comparison-checks-v1.json)
- [comparison-checks-v2.json](../assets/52/52c4f3176627a4afd3b6ee2cefda1dd2d21f2b88a80a1372d085295f85472a34.json) — [versions/epsilon/art/previews/round-41-charlie-head-attitude/comparison-checks-v2.json](../../versions/epsilon/art/previews/round-41-charlie-head-attitude/comparison-checks-v2.json)
- [preserved-source-check-v1.json](../assets/b6/b6d1f9c235ccba7844a04bd888523a62db7bdb74f61cf5caac112d1c4c49cb35.json) — [versions/epsilon/art/previews/round-41-charlie-head-attitude/preserved-source-check-v1.json](../../versions/epsilon/art/previews/round-41-charlie-head-attitude/preserved-source-check-v1.json)
- [attempt-a-v1.prompt.txt](../assets/5f/5f011e21ecf3d79f361fd32c2f0c4380b684279f2f98051e04a87452d2b947a3.txt) — [versions/epsilon/art/sources/charlie-head-attitude-v1/attempt-a-v1.prompt.txt](../../versions/epsilon/art/sources/charlie-head-attitude-v1/attempt-a-v1.prompt.txt)
- [attempt-b-v1.prompt.txt](../assets/e1/e1e266c0381a7217505146cafbe119e1c1c3a23b66034607a989127be045d560.txt) — [versions/epsilon/art/sources/charlie-head-attitude-v1/attempt-b-v1.prompt.txt](../../versions/epsilon/art/sources/charlie-head-attitude-v1/attempt-b-v1.prompt.txt)
- [attempt-c-v1.prompt.txt](../assets/42/4282e48c333aa3630e83cae75b6b37bee8de420dff3142830235202be4045b39.txt) — [versions/epsilon/art/sources/charlie-head-attitude-v1/attempt-c-v1.prompt.txt](../../versions/epsilon/art/sources/charlie-head-attitude-v1/attempt-c-v1.prompt.txt)
- [charlie_head_attitude_compare.swift](../assets/eb/eb50acac7b4ce7d8c1b4d89d4dbfc7f98797c4d964b3dacb92b72a8c6e1415b8.swift) — [versions/epsilon/tools/charlie_head_attitude_compare.swift](../../versions/epsilon/tools/charlie_head_attitude_compare.swift)
- [charlie_head_attitude_reference.swift](../assets/6b/6bef5c8848a4418a19524c626a94177a90a5221fc3d1dfd5125eadded0b09405.swift) — [versions/epsilon/tools/charlie_head_attitude_reference.swift](../../versions/epsilon/tools/charlie_head_attitude_reference.swift)

## Related documentation

- [Labeled original/current/A/B/C comparison](../../versions/epsilon/art/previews/round-41-charlie-head-attitude/comparison-v2.png)
- [Studies, exact prompts, reference roles and limits](../../versions/epsilon/art/previews/round-41-charlie-head-attitude/README.md)

## Archive record

22 source files, 22 distinct file contents. [Entry metadata](../entries/r24-06-charlie-head-attitude-v1.json) · [Snapshot hashes and provenance](../index.json)
