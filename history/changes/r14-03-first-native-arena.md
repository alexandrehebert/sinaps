# First native 14 × 12 arena

[Main changelog](../../CHANGELOG.md) · [History guide](../README.md) · [Previous change](r14-02-arena-charlie-v2.md) · [Next change](r15-01-refined-tiles-and-bricks.md)

Built a Godot arena with walls, grid guides, directional shadow views and a measured crop of the first illustration.

Status: historical study. Exact change date was not retained.

Exact generation date was not retained; sequence follows archived rounds and version names.

Files first archived on 2026-11-28. This page displays immutable snapshots; source links open working files.

## What changed

The first illustration has an estimated 36 px cell pitch. The comparison scales its whole gameplay crop by 48 ÷ 36 using nearest-neighbor sampling, while Godot uses native 48 px cells.

The archived captures include the initial wall kit, normal and guide views, shadow direction variants and a shadow-disabled view. This first board was still visibly different from the desired original materials.

## Images and artwork

### brick-face.png

![brick-face.png](../assets/a1/a1032947d475d8a243c0e6f7f328ec8cd13b877b9cdac5bf3565487d29d444f8.png)

Live source: [versions/epsilon/art/exports/arena-review-v1/brick-face.png](../../versions/epsilon/art/exports/arena-review-v1/brick-face.png)

### brick-top.png

![brick-top.png](../assets/97/97b6afa1bacfabb3fb9e60f7ecd22f22cc7797334ab64e14356238d611fa6f8d.png)

Live source: [versions/epsilon/art/exports/arena-review-v1/brick-top.png](../../versions/epsilon/art/exports/arena-review-v1/brick-top.png)

### charlie-east.png

![charlie-east.png](../assets/47/4771ca87db1b36e391d170487593c16121c21bf9097c8a4761f1a334d286359f.png)

Live source: [versions/epsilon/art/exports/arena-review-v1/charlie-east.png](../../versions/epsilon/art/exports/arena-review-v1/charlie-east.png)

### block.png

![block.png](../assets/88/882e7a857146fbd9f8b1fe951b17e66471cff90744676a2edfcb03e78f1bed92.png)

Live source: [versions/epsilon/art/exports/arena-review-v1/walls/block.png](../../versions/epsilon/art/exports/arena-review-v1/walls/block.png) · [versions/epsilon/art/exports/arena-review-v1/walls/neighbors-00.png](../../versions/epsilon/art/exports/arena-review-v1/walls/neighbors-00.png)

### corner-inner.png

![corner-inner.png](../assets/cb/cbad2da4d62117b5dd946986c118ec3348708a5c7a6499469b6e2e904297e5eb.png)

Live source: [versions/epsilon/art/exports/arena-review-v1/walls/corner-inner.png](../../versions/epsilon/art/exports/arena-review-v1/walls/corner-inner.png)

### corner-outer.png

![corner-outer.png](../assets/46/460b939d33fd1a0521e57be3434d33f46ea98cbf50b5cce59139cc9b045974fd.png)

Live source: [versions/epsilon/art/exports/arena-review-v1/walls/corner-outer.png](../../versions/epsilon/art/exports/arena-review-v1/walls/corner-outer.png)

### horizontal-2.png

![horizontal-2.png](../assets/69/69a332b5a4eea3bf7acfcf1f16aa8d51985e3e07bfdac7fa950f8b50a44be7cc.png)

Live source: [versions/epsilon/art/exports/arena-review-v1/walls/horizontal-2.png](../../versions/epsilon/art/exports/arena-review-v1/walls/horizontal-2.png)

### horizontal-3.png

![horizontal-3.png](../assets/d5/d5066e5b7e1f7a51d526b09a63e3c78fa42202d603a0f77b0d0eefff97f30b8b.png)

Live source: [versions/epsilon/art/exports/arena-review-v1/walls/horizontal-3.png](../../versions/epsilon/art/exports/arena-review-v1/walls/horizontal-3.png)

### neighbors-01.png

![neighbors-01.png](../assets/78/7855cd683b6da1e5a43dbdab70c640fb72e56b06b817216317605167a60cd93a.png)

Live source: [versions/epsilon/art/exports/arena-review-v1/walls/neighbors-01.png](../../versions/epsilon/art/exports/arena-review-v1/walls/neighbors-01.png)

### neighbors-02.png

![neighbors-02.png](../assets/17/1791452ed39940dc5e580893a0c67bab7a4973090d53b393abad003c45662a99.png)

Live source: [versions/epsilon/art/exports/arena-review-v1/walls/neighbors-02.png](../../versions/epsilon/art/exports/arena-review-v1/walls/neighbors-02.png)

### neighbors-03.png

![neighbors-03.png](../assets/e1/e10d3afed79344ebbc168334aa025463fb94b3a2d0c0238f46060b897fa71615.png)

Live source: [versions/epsilon/art/exports/arena-review-v1/walls/neighbors-03.png](../../versions/epsilon/art/exports/arena-review-v1/walls/neighbors-03.png)

### neighbors-04.png

![neighbors-04.png](../assets/45/45f690a522111ee95467db5472efa582e3b35470a94f92d49e5cbc89da6342cc.png)

Live source: [versions/epsilon/art/exports/arena-review-v1/walls/neighbors-04.png](../../versions/epsilon/art/exports/arena-review-v1/walls/neighbors-04.png)

### neighbors-05.png

![neighbors-05.png](../assets/b9/b946275f6b47f11a686bfc59dcb017e9a83cc108cdc368e5f64c6631bece349a.png)

Live source: [versions/epsilon/art/exports/arena-review-v1/walls/neighbors-05.png](../../versions/epsilon/art/exports/arena-review-v1/walls/neighbors-05.png)

### neighbors-06.png

![neighbors-06.png](../assets/25/25e6df6272d6c6f7278ea516a45a499093c35bcfaf541e6029d6b6902c39056f.png)

Live source: [versions/epsilon/art/exports/arena-review-v1/walls/neighbors-06.png](../../versions/epsilon/art/exports/arena-review-v1/walls/neighbors-06.png)

### neighbors-07.png

![neighbors-07.png](../assets/52/5285dd1f23bf68b4972426e6a30d9b2edaef84b291e7cd65708ea771fbf943dc.png)

Live source: [versions/epsilon/art/exports/arena-review-v1/walls/neighbors-07.png](../../versions/epsilon/art/exports/arena-review-v1/walls/neighbors-07.png)

### neighbors-08.png

![neighbors-08.png](../assets/8f/8f3101410cc079173f56246c87f0a345b0c9590cc86d14a69d61651819fd7c20.png)

Live source: [versions/epsilon/art/exports/arena-review-v1/walls/neighbors-08.png](../../versions/epsilon/art/exports/arena-review-v1/walls/neighbors-08.png)

### neighbors-09.png

![neighbors-09.png](../assets/d2/d2f1d3492daddfc6e20f84d19ce0ae01da42ae212f9fc17f8fb603c1cb1af30b.png)

Live source: [versions/epsilon/art/exports/arena-review-v1/walls/neighbors-09.png](../../versions/epsilon/art/exports/arena-review-v1/walls/neighbors-09.png)

### neighbors-10.png

![neighbors-10.png](../assets/0a/0a6c591fa8aae7308536829d890c12b70a3b6988e86fb2e65b8d0c03ea0dd2ec.png)

Live source: [versions/epsilon/art/exports/arena-review-v1/walls/neighbors-10.png](../../versions/epsilon/art/exports/arena-review-v1/walls/neighbors-10.png)

### neighbors-11.png

![neighbors-11.png](../assets/72/7275cad494f836f0da0bc25d20958565fe1a3dbd6248e7edd089cc9b791c151e.png)

Live source: [versions/epsilon/art/exports/arena-review-v1/walls/neighbors-11.png](../../versions/epsilon/art/exports/arena-review-v1/walls/neighbors-11.png)

### neighbors-12.png

![neighbors-12.png](../assets/53/53a43f7c8f9ab7d6fd3e147049a05bf15e289541a7b4c8f0b71ddc2f47b5af23.png)

Live source: [versions/epsilon/art/exports/arena-review-v1/walls/neighbors-12.png](../../versions/epsilon/art/exports/arena-review-v1/walls/neighbors-12.png)

### neighbors-13.png

![neighbors-13.png](../assets/7e/7e05be421e8eb969c2c6f9c62b931121fa227da297b5abe219788f0ad8fb6f2f.png)

Live source: [versions/epsilon/art/exports/arena-review-v1/walls/neighbors-13.png](../../versions/epsilon/art/exports/arena-review-v1/walls/neighbors-13.png)

### neighbors-14.png

![neighbors-14.png](../assets/0e/0eef6302746ea60d9483eaf03a845ddb320b429eb51331460d5b3ed00d90307b.png)

Live source: [versions/epsilon/art/exports/arena-review-v1/walls/neighbors-14.png](../../versions/epsilon/art/exports/arena-review-v1/walls/neighbors-14.png)

### neighbors-15.png

![neighbors-15.png](../assets/fd/fdf2e8c6976ca48d2f48412aacbaf8998d66173cfa40246f2fc819c1d05681b7.png)

Live source: [versions/epsilon/art/exports/arena-review-v1/walls/neighbors-15.png](../../versions/epsilon/art/exports/arena-review-v1/walls/neighbors-15.png)

### one-cell-passage.png

![one-cell-passage.png](../assets/a9/a9f7832013f7e61d2e5c1d9478c5c5161b35de3928f87f67f76d2bdff4cab7f6.png)

Live source: [versions/epsilon/art/exports/arena-review-v1/walls/one-cell-passage.png](../../versions/epsilon/art/exports/arena-review-v1/walls/one-cell-passage.png)

### vertical-2.png

![vertical-2.png](../assets/af/af536ccc9494b7c752b4c8d49641afa579573dd03e5e8520d05498c37fbfe442.png)

Live source: [versions/epsilon/art/exports/arena-review-v1/walls/vertical-2.png](../../versions/epsilon/art/exports/arena-review-v1/walls/vertical-2.png)

### vertical-3.png

![vertical-3.png](../assets/ec/ec7340a04b5529d2fbebbefbb4159eec569fa21b5a7d595bed27f738f4bac1ed.png)

Live source: [versions/epsilon/art/exports/arena-review-v1/walls/vertical-3.png](../../versions/epsilon/art/exports/arena-review-v1/walls/vertical-3.png)

### arena-comparison-v1.png

![arena-comparison-v1.png](../assets/14/14e103deb1f275905c8f44611a8795259d3f34ee2e349bb9205f6a0bd5a05f25.png)

Live source: [versions/epsilon/art/previews/round-14-arena/audit/arena-comparison-v1.png](../../versions/epsilon/art/previews/round-14-arena/audit/arena-comparison-v1.png)

### grid-before-v1.png

![grid-before-v1.png](../assets/02/02931c48b6ab3d720ef1188b612cdabb42a405c5a4915776dd8cbfe7723d9253.png)

Live source: [versions/epsilon/art/previews/round-14-arena/audit/grid-before-v1.png](../../versions/epsilon/art/previews/round-14-arena/audit/grid-before-v1.png)

### original-arena-v1.png

![original-arena-v1.png](../assets/72/72004334cf1718eea65572d8993d8954b5b41a8c08f76d4af45f5fe4b3b217a2.png)

Live source: [versions/epsilon/art/previews/round-14-arena/audit/original-arena-v1.png](../../versions/epsilon/art/previews/round-14-arena/audit/original-arena-v1.png)

### arena-clean-v1.png

![arena-clean-v1.png](../assets/ed/ed875de797b711cb01181d56a182768cc60c5fc4757c4997e06116c228418e97.png)

Live source: [versions/epsilon/art/previews/round-14-arena/engine/arena-clean-v1.png](../../versions/epsilon/art/previews/round-14-arena/engine/arena-clean-v1.png)

### arena-grid-v1.png

![arena-grid-v1.png](../assets/9b/9b0963567070f6a5b31a88a1254e9cbb2cf083dcfd59f3990385ab2650fd44d8.png)

Live source: [versions/epsilon/art/previews/round-14-arena/engine/arena-grid-v1.png](../../versions/epsilon/art/previews/round-14-arena/engine/arena-grid-v1.png)

### arena-review-v1.png

![arena-review-v1.png](../assets/82/8204ad8f154252676095f5f6d0b956f64030f40c7b433234c38bc3c228c2b533.png)

Live source: [versions/epsilon/art/previews/round-14-arena/engine/arena-review-v1.png](../../versions/epsilon/art/previews/round-14-arena/engine/arena-review-v1.png)

### arena-shadow-n-v1.png

![arena-shadow-n-v1.png](../assets/10/100b10408240223f47b7830290c4165f70b7109874b1b24fc98ed8ecaddbf517.png)

Live source: [versions/epsilon/art/previews/round-14-arena/engine/arena-shadow-n-v1.png](../../versions/epsilon/art/previews/round-14-arena/engine/arena-shadow-n-v1.png)

### arena-shadow-s-v1.png

![arena-shadow-s-v1.png](../assets/1b/1bd611d20a440ca9bce0edab52ef44f67abf512b449c559cba54e75fb45b6dff.png)

Live source: [versions/epsilon/art/previews/round-14-arena/engine/arena-shadow-s-v1.png](../../versions/epsilon/art/previews/round-14-arena/engine/arena-shadow-s-v1.png)

### arena-shadow-w-v1.png

![arena-shadow-w-v1.png](../assets/d8/d89a1594bcc059e1548439890096bbe74adf10fabe774bcc37609ad2afd1d7e5.png)

Live source: [versions/epsilon/art/previews/round-14-arena/engine/arena-shadow-w-v1.png](../../versions/epsilon/art/previews/round-14-arena/engine/arena-shadow-w-v1.png)

### arena-without-shadows-v1.png

![arena-without-shadows-v1.png](../assets/78/786dd8f6273afb142b4bfd813239ee0bf410d22ad333e2ad06f05ba08cd358ec.png)

Live source: [versions/epsilon/art/previews/round-14-arena/engine/arena-without-shadows-v1.png](../../versions/epsilon/art/previews/round-14-arena/engine/arena-without-shadows-v1.png)

### wall-kit-grid-v1.png

![wall-kit-grid-v1.png](../assets/58/585ac220fcb42763883e14a6f8eac70d9be70373bb733c2da233e211dbd107cb.png)

Live source: [versions/epsilon/art/previews/round-14-arena/engine/wall-kit-grid-v1.png](../../versions/epsilon/art/previews/round-14-arena/engine/wall-kit-grid-v1.png)

### wall-kit-v1.png

![wall-kit-v1.png](../assets/db/db6214971cd3a62fe3473d0d3d5f2631ca4dd56be1cfdaae91c8ac36af29c671.png)

Live source: [versions/epsilon/art/previews/round-14-arena/engine/wall-kit-v1.png](../../versions/epsilon/art/previews/round-14-arena/engine/wall-kit-v1.png)

### bricks-master-v1.png

![bricks-master-v1.png](../assets/f8/f84e7c2905258dec2943cbd16fb0aa5042afee6cbda3ab6064c80c37b8dc2d1d.png)

Live source: [versions/epsilon/art/source/round-14-arena/bricks/bricks-master-v1.png](../../versions/epsilon/art/source/round-14-arena/bricks/bricks-master-v1.png)

## Sources, prompts and reports

- [charlie-east.json](../assets/ef/ef0bfd1c953560607aab64e694eff4e7a8456d5bee732092fb9b0f8a7c7de5a5.json) — [versions/epsilon/art/exports/arena-review-v1/charlie-east.json](../../versions/epsilon/art/exports/arena-review-v1/charlie-east.json)
- [assemble_comparison.swift](../assets/82/824acab8b800d6cf995616db1c20c178c3823c6318913360c6f43789be1431d5.swift) — [versions/epsilon/art/previews/round-14-arena/audit/assemble_comparison.swift](../../versions/epsilon/art/previews/round-14-arena/audit/assemble_comparison.swift)
- [export.swift](../assets/b0/b0f661983426a9ecb963144cc2335948b1c3c70e3ea3c0c9698c72822398bbf1.swift) — [versions/epsilon/art/source/round-14-arena/bricks/export.swift](../../versions/epsilon/art/source/round-14-arena/bricks/export.swift)
- [prompt-bricks-v1.txt](../assets/5e/5ead0d06472feb786726fb8635951f758eb90a5d7646f252713d47a9646885e5.txt) — [versions/epsilon/art/source/round-14-arena/bricks/prompt-bricks-v1.txt](../../versions/epsilon/art/source/round-14-arena/bricks/prompt-bricks-v1.txt)

## Related documentation

- [Art direction](../../versions/epsilon/ART-DIRECTION.md)

## Archive record

44 source files, 43 distinct file contents. [Entry metadata](../entries/r14-03-first-native-arena.json) · [Snapshot hashes and provenance](../index.json)
