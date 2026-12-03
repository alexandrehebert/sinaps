# Compare supported bandana placements before directional sprite production

[Main changelog](../../CHANGELOG.md) · [History guide](../README.md) · [Previous change](r24-29-charlie-slither-review-notes.md) · [Next change](r24-31-bandana-opposed-directional-v4.md)

Preview a compact upper-back triangle and a fixed-flank triangle, preserving earlier assembled hanging-bib studies across the 32 retained head-view slots.

Status: rejected. Change date: 2026-11-29.

Files first archived on 2026-11-29. This page displays immutable snapshots; source links open working files.

## What changed

Alexandre rejected the mixed generated placements: the vertical triangle appeared above the head, knot placement changed sides or suggested two knots, and the garment disappeared. The final requested constraint is one side triangle usually covering cream, exactly one knot on the opposite side, fitted sprites for the head directions and actual motion checks. Concept bytes and their original limitations remain preserved.

Alexandre first rejected v2’s directional placement and requested the knot over the neck, triangle underneath, with a fitted garment drawing for each head sprite and an assembled multi-position preview. The task rendered all 32 retained bare head/neck/body targets at the current 48px grid, then used the built-in image-generation tool for an eight-direction overview and four eight-pose assembled concept sheets. All raw outputs and exact prompts are preserved, with intended head IDs/angles recorded separately from approximate generated yaw.

During concept work Alexandre questioned whether the hanging bib would look natural and suggested a triangle above the body or on one side. A matched East/South/West/North comparison now shows the upper-back triangle in its top row and a supported fixed-right-flank triangle in its bottom row. The current recommendation is a compact upper-back panel, with its point following the body toward the tail, because it rests on the body and reads in every direction. This is a recommendation for review, not a user-approved final placement. The flank alternative naturally disappears when its side turns away rather than being mirrored into view.

Independent static review confirms readable garment hierarchy and no obvious eye/mouth crossing in the initial assembled views. It flagged an abrupt 240→247.5degree rear transition in sheet 3; a targeted second generation narrows the exposed bib and retains a small ventral edge. Bow registration remains unresolved. The later upper-back option is clearer and better supported, while the flank option is consistent with near/far occlusion in East/West/North but concealed in South. The upper-back South pose needs clearer flat folds/contact to avoid a pointed-hat reading, and North needs one explicit knot landmark rather than two apparent ties.

These are concept images. Generation repaints some heads, eyes, cream shapes and scale clusters; exact original pixels and fine yaw spacing are not established. Some adjacent intended headings appear almost identical. Nearest-only density previews calibrate each 4×2 sheet to 192px cells and offer a 2× enlargement. They do not establish production masks, registration or native pixel identity. The retained 127.5-degree head study gets a concept slot but remains omitted from runtime selection.

Final checks validate 26 PNG artifacts and SHA256 provenance, visible snake content in all 32 montage cells and unchanged bandana class, hem shader, rig, map controls/arena and export preset. The original calibration montage failed because RGB source sheets were blitted into RGBA; its source/log/output are retained. Corrected v2 previews convert to RGBA8 and pass content checks. Native macOS Godot 4.6.3 Compatibility / M1 Pro supplied the bare references. No runtime implementation, cloth extraction, animation-continuity proof, gameplay or Web/phone check is claimed. V2’s history status is marked rejected without changing archived bytes. No commit, push, deployment or external message was performed.

## Verification

PASS concept provenance,32 cell-content montage,26 PNG artifacts,6 unchanged runtime sources and independent static fit review. Earlier failed montage is retained; final v2 previews pass. Generated anatomy, exact yaw, registration, knot motion, artistic approval and platform behavior remain unverified. Upper-back is the current recommendation; no final placement or runtime replacement is approved.

```sh
epsilon/tools/godot.sh --path epsilon --script /tmp/make-bandana-masters-ref.gd
epsilon/tools/godot.sh --headless --path epsilon --script /tmp/bandana-overview-ref.gd
Built-in image_gen.imagegen: seven exact prompts saved with all original generated PNG outputs
epsilon/tools/godot.sh --headless --path epsilon --script /tmp/calibrate-bandana-concepts.gd (RGB/RGBA montage failed; retained)
epsilon/tools/godot.sh --headless --path epsilon --script /tmp/calibrate-bandana-concepts-v2.gd (RGBA8 conversion and32cell-content checks pass)
epsilon/tools/godot.sh --headless --path epsilon --script /tmp/bandana-placement-options.gd
epsilon/tools/godot.sh --headless --path epsilon --script /tmp/preview-bandana-options.gd
Python PNG-header/dimension/SHA256 verification of26artifacts and comparison of6runtime files against original factory baseline
Independent static visual review of overview, all32initial slots, sheet3v2 and upper-back/fixed-flank alternatives
python3 history/tools/history.py build
python3 tools/factory.py verify --session charlie-bandana-direction-concepts-v3
```

## Images and artwork

### charlie-east-finish-v1.png

![charlie-east-finish-v1.png](../assets/4b/4b77a23aee972aad109d8777123b31e840c363747df6acb647198c861cae45e1.png)

Live source: [versions/epsilon/art/exports/arena-review-v4/charlie-east-finish-v1.png](../../versions/epsilon/art/exports/arena-review-v4/charlie-east-finish-v1.png)

### all32-concepts-native-density-v1.png

![all32-concepts-native-density-v1.png](../assets/6f/6f3a3e03f3c4bc60de889cffde928970de914cb1dc68ba719ff8a4011e7d5ed1.png)

Live source: [versions/epsilon/art/previews/round-59-bandana-masters/all32-concepts-native-density-v1.png](../../versions/epsilon/art/previews/round-59-bandana-masters/all32-concepts-native-density-v1.png)

### all32-concepts-native-density-v2.png

![all32-concepts-native-density-v2.png](../assets/96/96183118a5757def5b4c229c05924dd2b79e0889da086c9014d4bf349a8ffbec.png)

Live source: [versions/epsilon/art/previews/round-59-bandana-masters/all32-concepts-native-density-v2.png](../../versions/epsilon/art/previews/round-59-bandana-masters/all32-concepts-native-density-v2.png)

### masters-01-native-density-v1.png

![masters-01-native-density-v1.png](../assets/f9/f9fd0303d79665e99c48bb356fb1242141bb277dae2a53ce9387c1749f211f33.png)

Live source: [versions/epsilon/art/previews/round-59-bandana-masters/masters-01-native-density-v1.png](../../versions/epsilon/art/previews/round-59-bandana-masters/masters-01-native-density-v1.png)

### masters-01-native-density-v2.png

![masters-01-native-density-v2.png](../assets/d7/d7d27ad8e67390c2a220838d3008cdac5371ecd42ed8aaa93885fefa5a593067.png)

Live source: [versions/epsilon/art/previews/round-59-bandana-masters/masters-01-native-density-v2.png](../../versions/epsilon/art/previews/round-59-bandana-masters/masters-01-native-density-v2.png)

### masters-01-nearest2x-v1.png

![masters-01-nearest2x-v1.png](../assets/33/33862b9be3f3cc596c70898fc69a4590ec159988f2450c56dd45c3489eaf6969.png)

Live source: [versions/epsilon/art/previews/round-59-bandana-masters/masters-01-nearest2x-v1.png](../../versions/epsilon/art/previews/round-59-bandana-masters/masters-01-nearest2x-v1.png)

### masters-01-nearest2x-v2.png

![masters-01-nearest2x-v2.png](../assets/2b/2bcaa4dc1dfe471acb0b81db1a53750d5245a13ce3154b9e7739ee77b7545625.png)

Live source: [versions/epsilon/art/previews/round-59-bandana-masters/masters-01-nearest2x-v2.png](../../versions/epsilon/art/previews/round-59-bandana-masters/masters-01-nearest2x-v2.png)

### masters-02-native-density-v1.png

![masters-02-native-density-v1.png](../assets/27/2700a95e3f0cba93ad1881eda163d9bec1870b718bc93911097f84e745a79af3.png)

Live source: [versions/epsilon/art/previews/round-59-bandana-masters/masters-02-native-density-v1.png](../../versions/epsilon/art/previews/round-59-bandana-masters/masters-02-native-density-v1.png)

### masters-02-native-density-v2.png

![masters-02-native-density-v2.png](../assets/09/09d30c992f63bf2b38262580307f2b8bbfdabfdbe3042aa4722410e7a210ba67.png)

Live source: [versions/epsilon/art/previews/round-59-bandana-masters/masters-02-native-density-v2.png](../../versions/epsilon/art/previews/round-59-bandana-masters/masters-02-native-density-v2.png)

### masters-02-nearest2x-v1.png

![masters-02-nearest2x-v1.png](../assets/0c/0c975466c62c32f452ed3ee9c5bbb6a4e0a7ab0d54e08b9af33a1757405582dc.png)

Live source: [versions/epsilon/art/previews/round-59-bandana-masters/masters-02-nearest2x-v1.png](../../versions/epsilon/art/previews/round-59-bandana-masters/masters-02-nearest2x-v1.png)

### masters-02-nearest2x-v2.png

![masters-02-nearest2x-v2.png](../assets/af/afe71b25b3bc61cb9656da79ce8a96f47f4ccbef6eaaf810caa00089557fe9b2.png)

Live source: [versions/epsilon/art/previews/round-59-bandana-masters/masters-02-nearest2x-v2.png](../../versions/epsilon/art/previews/round-59-bandana-masters/masters-02-nearest2x-v2.png)

### masters-03-native-density-v1.png

![masters-03-native-density-v1.png](../assets/26/261b7a155366aa6f53bff820e50c32925d17859a39c4c22420966a4eaa363ead.png)

Live source: [versions/epsilon/art/previews/round-59-bandana-masters/masters-03-native-density-v1.png](../../versions/epsilon/art/previews/round-59-bandana-masters/masters-03-native-density-v1.png)

### masters-03-native-density-v2.png

![masters-03-native-density-v2.png](../assets/29/29a76c8edc593d51ca93e30cd3f43eb0b6da810536602227ff3961f615ed9ddc.png)

Live source: [versions/epsilon/art/previews/round-59-bandana-masters/masters-03-native-density-v2.png](../../versions/epsilon/art/previews/round-59-bandana-masters/masters-03-native-density-v2.png)

### masters-03-nearest2x-v1.png

![masters-03-nearest2x-v1.png](../assets/55/55d9fd4dee9e566ba1e8df9992e1e44fe7d07fe423be488b9060c25f4b317bfe.png)

Live source: [versions/epsilon/art/previews/round-59-bandana-masters/masters-03-nearest2x-v1.png](../../versions/epsilon/art/previews/round-59-bandana-masters/masters-03-nearest2x-v1.png)

### masters-03-nearest2x-v2.png

![masters-03-nearest2x-v2.png](../assets/f1/f126ffa3019dc5a485773ff341b5f905b7d094e9d0866ab266d7e55092af003b.png)

Live source: [versions/epsilon/art/previews/round-59-bandana-masters/masters-03-nearest2x-v2.png](../../versions/epsilon/art/previews/round-59-bandana-masters/masters-03-nearest2x-v2.png)

### masters-04-native-density-v1.png

![masters-04-native-density-v1.png](../assets/5e/5ef8f9b1aebef9c50c83864315391b178bf8507f5e7298647e5903e27698a10a.png)

Live source: [versions/epsilon/art/previews/round-59-bandana-masters/masters-04-native-density-v1.png](../../versions/epsilon/art/previews/round-59-bandana-masters/masters-04-native-density-v1.png)

### masters-04-native-density-v2.png

![masters-04-native-density-v2.png](../assets/fe/fec143742929c7785d8780652acc039850ae761a51914176394c454f5e8996b1.png)

Live source: [versions/epsilon/art/previews/round-59-bandana-masters/masters-04-native-density-v2.png](../../versions/epsilon/art/previews/round-59-bandana-masters/masters-04-native-density-v2.png)

### masters-04-nearest2x-v1.png

![masters-04-nearest2x-v1.png](../assets/6f/6f40ff92ae55a1587ec01e0b94d0d030560c40e12a8db5ae3eb6a49d1a22330d.png)

Live source: [versions/epsilon/art/previews/round-59-bandana-masters/masters-04-nearest2x-v1.png](../../versions/epsilon/art/previews/round-59-bandana-masters/masters-04-nearest2x-v1.png)

### masters-04-nearest2x-v2.png

![masters-04-nearest2x-v2.png](../assets/6a/6a7f7bfec207bf039fe2351900562cc851b1fc5cde1bf94e000fcac19ddbb58b.png)

Live source: [versions/epsilon/art/previews/round-59-bandana-masters/masters-04-nearest2x-v2.png](../../versions/epsilon/art/previews/round-59-bandana-masters/masters-04-nearest2x-v2.png)

### overview-native-density-v1.png

![overview-native-density-v1.png](../assets/01/0128972e2eaedf02f16a4c27a970c7072f4f2c33d53488ac6dba6209fda7c00e.png)

Live source: [versions/epsilon/art/previews/round-59-bandana-masters/overview-native-density-v1.png](../../versions/epsilon/art/previews/round-59-bandana-masters/overview-native-density-v1.png) · [versions/epsilon/art/previews/round-59-bandana-masters/overview-native-density-v2.png](../../versions/epsilon/art/previews/round-59-bandana-masters/overview-native-density-v2.png)

### overview-nearest2x-v1.png

![overview-nearest2x-v1.png](../assets/9b/9b2a89ba280cd8b94b859416e8d1467fb78f2243d31e767ea8e652eda524dd3c.png)

Live source: [versions/epsilon/art/previews/round-59-bandana-masters/overview-nearest2x-v1.png](../../versions/epsilon/art/previews/round-59-bandana-masters/overview-nearest2x-v1.png) · [versions/epsilon/art/previews/round-59-bandana-masters/overview-nearest2x-v2.png](../../versions/epsilon/art/previews/round-59-bandana-masters/overview-nearest2x-v2.png)

### placement-options-native-v1.png

![placement-options-native-v1.png](../assets/8a/8ae5ce1aca51a6685f016b3c7dfbb26e5661d6a225b8d015e8166eb26206f7f1.png)

Live source: [versions/epsilon/art/previews/round-59-bandana-masters/placement-options-native-v1.png](../../versions/epsilon/art/previews/round-59-bandana-masters/placement-options-native-v1.png)

### placement-options-nearest2x-v1.png

![placement-options-nearest2x-v1.png](../assets/95/95b25f6c401bc9b90d664d395633e114cf4b06f6eaf92f71f94e009eab7949ed.png)

Live source: [versions/epsilon/art/previews/round-59-bandana-masters/placement-options-nearest2x-v1.png](../../versions/epsilon/art/previews/round-59-bandana-masters/placement-options-nearest2x-v1.png)

### assembled-masters-01-v1.png

![assembled-masters-01-v1.png](../assets/63/6302f8a9f1458bf5531f61748e39517ee89aff66d185e10e173df829f2738b00.png)

Live source: [versions/epsilon/art/source/round-59-bandana-masters/assembled-masters-01-v1.png](../../versions/epsilon/art/source/round-59-bandana-masters/assembled-masters-01-v1.png)

### assembled-masters-02-v1.png

![assembled-masters-02-v1.png](../assets/05/056713fa75f43194bd211f813853510399c448fec3287803de5b01d9128255ed.png)

Live source: [versions/epsilon/art/source/round-59-bandana-masters/assembled-masters-02-v1.png](../../versions/epsilon/art/source/round-59-bandana-masters/assembled-masters-02-v1.png)

### assembled-masters-03-v1.png

![assembled-masters-03-v1.png](../assets/9b/9b7b410909f60a984cb1de63b64cb4a57c7ee3cdd75bead5e35eb9ec86b31401.png)

Live source: [versions/epsilon/art/source/round-59-bandana-masters/assembled-masters-03-v1.png](../../versions/epsilon/art/source/round-59-bandana-masters/assembled-masters-03-v1.png)

### assembled-masters-03-v2.png

![assembled-masters-03-v2.png](../assets/25/251a30b811355fefdbfb11c1a2febec4cc30469ba3450dba217365a0a3ae8f60.png)

Live source: [versions/epsilon/art/source/round-59-bandana-masters/assembled-masters-03-v2.png](../../versions/epsilon/art/source/round-59-bandana-masters/assembled-masters-03-v2.png)

### assembled-masters-04-v1.png

![assembled-masters-04-v1.png](../assets/fe/fe491dded340a597197b061f4f6e7cfff8ee6741b67a3d99c15d19b07bc9ab86.png)

Live source: [versions/epsilon/art/source/round-59-bandana-masters/assembled-masters-04-v1.png](../../versions/epsilon/art/source/round-59-bandana-masters/assembled-masters-04-v1.png)

### assembled-overview-v1.png

![assembled-overview-v1.png](../assets/0d/0d930fc6090eeda0a87a43bfa4b28e6fedc847303cd7ed1f5f914633e49075e5.png)

Live source: [versions/epsilon/art/source/round-59-bandana-masters/assembled-overview-v1.png](../../versions/epsilon/art/source/round-59-bandana-masters/assembled-overview-v1.png)

### bare-masters-01.png

![bare-masters-01.png](../assets/54/54d14308eb77139d4cce7602acb358e62b3d814a15a3889b2476625a023ca150.png)

Live source: [versions/epsilon/art/source/round-59-bandana-masters/bare-masters-01.png](../../versions/epsilon/art/source/round-59-bandana-masters/bare-masters-01.png)

### bare-masters-02.png

![bare-masters-02.png](../assets/49/491ed9aa5f8f6f62d685af90b85e7a3ba9d91a67e6cc074df4e646bc2052e99f.png)

Live source: [versions/epsilon/art/source/round-59-bandana-masters/bare-masters-02.png](../../versions/epsilon/art/source/round-59-bandana-masters/bare-masters-02.png)

### bare-masters-03.png

![bare-masters-03.png](../assets/42/42e2208294a63374a95e5de337be0a9975ba0b9a9239b2389619f4dca4ad96c4.png)

Live source: [versions/epsilon/art/source/round-59-bandana-masters/bare-masters-03.png](../../versions/epsilon/art/source/round-59-bandana-masters/bare-masters-03.png)

### bare-masters-04.png

![bare-masters-04.png](../assets/fa/fa440c6846bba5416cb16d7ef73a7ce0e5731c7b4fabc6eee7c87064bde98e0f.png)

Live source: [versions/epsilon/art/source/round-59-bandana-masters/bare-masters-04.png](../../versions/epsilon/art/source/round-59-bandana-masters/bare-masters-04.png)

### bare-overview-eight.png

![bare-overview-eight.png](../assets/03/039dceb9cfeac7d908ba3c716402d141b54d849d85280471152b4389d5f41923.png)

Live source: [versions/epsilon/art/source/round-59-bandana-masters/bare-overview-eight.png](../../versions/epsilon/art/source/round-59-bandana-masters/bare-overview-eight.png)

### bare-placement-options.png

![bare-placement-options.png](../assets/01/017a131388becbc3ba940952361df713890871a1e2ad2c27fb63a9a1e28d16b0.png)

Live source: [versions/epsilon/art/source/round-59-bandana-masters/bare-placement-options.png](../../versions/epsilon/art/source/round-59-bandana-masters/bare-placement-options.png)

### placement-options-v1.png

![placement-options-v1.png](../assets/a9/a910b895d29721e52a9ba78edeff3a5970e0f4dc4d02f2cf74ac1903e8756da3.png)

Live source: [versions/epsilon/art/source/round-59-bandana-masters/placement-options-v1.png](../../versions/epsilon/art/source/round-59-bandana-masters/placement-options-v1.png)

## Sources, prompts and reports

- [ART-DIRECTION.md](../assets/5a/5af517e441b1015c313be56d78fab3086254f919206af6805a0e7833172e6a38.md.txt) — [versions/epsilon/ART-DIRECTION.md](../../versions/epsilon/ART-DIRECTION.md)
- [COORDINATION.md](../assets/92/924470f513e6ec568c6967429bd9675e51ac33daa7a0a05456f34fd362d9c0e7.md.txt) — [versions/epsilon/COORDINATION.md](../../versions/epsilon/COORDINATION.md)
- [PLAN.md](../assets/64/64109bd4229a040c3aa1e803d0607c3ebbd75eb1541d8c8c0443212db4448f32.md.txt) — [versions/epsilon/PLAN.md](../../versions/epsilon/PLAN.md)
- [README.md](../assets/2b/2b037e13fdc393484c866d3638de132b3320bd51248360f92521d5936d64ba5c.md.txt) — [versions/epsilon/README.md](../../versions/epsilon/README.md)
- [manifest.json](../assets/67/67bc46c1502515398aa3dc4546178ce486a3d95962d657fa0a65cb73bb96b7c1.json) — [versions/epsilon/art/exports/snake-rig-v7/manifest.json](../../versions/epsilon/art/exports/snake-rig-v7/manifest.json)
- [README.md](../assets/1f/1f5c4c583bae9cd4d86043e0b876da4b2dfce2514f40120f15cc18cde1342d6e.md.txt) — [versions/epsilon/art/previews/round-59-bandana-masters/README.md](../../versions/epsilon/art/previews/round-59-bandana-masters/README.md)
- [artifact-checks-v1.json](../assets/8c/8c878d884d32075ccfc8473ea61c135efcb46498ba85dd98d4d70de9ed5e1445.json) — [versions/epsilon/art/previews/round-59-bandana-masters/artifact-checks-v1.json](../../versions/epsilon/art/previews/round-59-bandana-masters/artifact-checks-v1.json)
- [artifact-checks-v2.json](../assets/19/195facdfa906e54fdbc11e351020d49fcdf1602605b67cc87f1d85b2a862f623.json) — [versions/epsilon/art/previews/round-59-bandana-masters/artifact-checks-v2.json](../../versions/epsilon/art/previews/round-59-bandana-masters/artifact-checks-v2.json)
- [calibration-checks-v1.json](../assets/63/63822309534eafa3661ff867bb7c634d65784a1c79047f354a5bb4b959494a7c.json) — [versions/epsilon/art/previews/round-59-bandana-masters/calibration-checks-v1.json](../../versions/epsilon/art/previews/round-59-bandana-masters/calibration-checks-v1.json)
- [calibration-checks-v2.json](../assets/a2/a2c1de127a35a149269dc888f30021912c8130411d1e29b4368832bd8c616961.json) — [versions/epsilon/art/previews/round-59-bandana-masters/calibration-checks-v2.json](../../versions/epsilon/art/previews/round-59-bandana-masters/calibration-checks-v2.json)
- [calibration-v2.log](../assets/c5/c527f0050ef8ad17114bd637cf1195f4506825776c4a828ae1e5dc6dd2705957.log) — [versions/epsilon/art/previews/round-59-bandana-masters/calibration-v2.log](../../versions/epsilon/art/previews/round-59-bandana-masters/calibration-v2.log)
- [calibration.log](../assets/44/442e9fea7be68630cc94f194d2018a6597764da7746a4799a0816fd515b0857e.log) — [versions/epsilon/art/previews/round-59-bandana-masters/calibration.log](../../versions/epsilon/art/previews/round-59-bandana-masters/calibration.log)
- [independent-review-v1.txt](../assets/28/28ef56e82bc62117b93172f7a7e11d4021b808f60955e492ee11c5acf61f7b8f.txt) — [versions/epsilon/art/previews/round-59-bandana-masters/independent-review-v1.txt](../../versions/epsilon/art/previews/round-59-bandana-masters/independent-review-v1.txt)
- [placement-options-calibration.log](../assets/d4/d4d2cc40210d1fe66c8749d6bf24b503ae3a02ba2b715d72d6df09c826fe9a59.log) — [versions/epsilon/art/previews/round-59-bandana-masters/placement-options-calibration.log](../../versions/epsilon/art/previews/round-59-bandana-masters/placement-options-calibration.log)
- [reference-capture.log](../assets/47/477f6ff1bfe2c004e802a7ecd8f8dabed4e4111b312d919bfdc5e2ad1130c25b.log) — [versions/epsilon/art/previews/round-59-bandana-masters/reference-capture.log](../../versions/epsilon/art/previews/round-59-bandana-masters/reference-capture.log)
- [calibration-v2.gd.txt](../assets/64/644eeb80316205653900a8a4c7959e0eeb0290e0bd285acc1c030b004afb4639.txt) — [versions/epsilon/art/source/round-59-bandana-masters/calibration-v2.gd.txt](../../versions/epsilon/art/source/round-59-bandana-masters/calibration-v2.gd.txt)
- [calibration.gd.txt](../assets/aa/aa949ad5f1763788ed55d855753f5011090ef7f4c2bbf681d26c923dd37f626a.txt) — [versions/epsilon/art/source/round-59-bandana-masters/calibration.gd.txt](../../versions/epsilon/art/source/round-59-bandana-masters/calibration.gd.txt)
- [generation-manifest.json](../assets/e8/e8a8649c9810fca016d1345d3fa5880047498cd0f14c7559a6844b1c294e8e2c.json) — [versions/epsilon/art/source/round-59-bandana-masters/generation-manifest.json](../../versions/epsilon/art/source/round-59-bandana-masters/generation-manifest.json)
- [overview-reference.gd.txt](../assets/df/df8a6fd438ce56dd51e4d683878100d2e6a2a640252cfda6e04cbb381ded4a03.txt) — [versions/epsilon/art/source/round-59-bandana-masters/overview-reference.gd.txt](../../versions/epsilon/art/source/round-59-bandana-masters/overview-reference.gd.txt)
- [placement-options-calibration.gd.txt](../assets/f0/f0c68e389813402dd6284be2bc31abc7e441ce8032fd3526000930fc6cb88b55.txt) — [versions/epsilon/art/source/round-59-bandana-masters/placement-options-calibration.gd.txt](../../versions/epsilon/art/source/round-59-bandana-masters/placement-options-calibration.gd.txt)
- [placement-options-reference.gd.txt](../assets/ec/ec5e85c5051cad65fdbf61d47be2d872ec32a170f29015e60e47cba79b6b8cf6.txt) — [versions/epsilon/art/source/round-59-bandana-masters/placement-options-reference.gd.txt](../../versions/epsilon/art/source/round-59-bandana-masters/placement-options-reference.gd.txt)
- [prompt-masters-01-v1.txt](../assets/64/64cb42eada6713d88687c91ad1385ed7917aa7fcb8f5b8880c267950dcfc8436.txt) — [versions/epsilon/art/source/round-59-bandana-masters/prompt-masters-01-v1.txt](../../versions/epsilon/art/source/round-59-bandana-masters/prompt-masters-01-v1.txt)
- [prompt-masters-02-v1.txt](../assets/a5/a51338f3e122df5ad34651464a5f73eb79c7bf3198697ddbb31c36cf90252275.txt) — [versions/epsilon/art/source/round-59-bandana-masters/prompt-masters-02-v1.txt](../../versions/epsilon/art/source/round-59-bandana-masters/prompt-masters-02-v1.txt)
- [prompt-masters-03-v1.txt](../assets/b5/b551ca7fe53df1141a52d5166785bd46978f0a594d4fb82d8628991981e86ac6.txt) — [versions/epsilon/art/source/round-59-bandana-masters/prompt-masters-03-v1.txt](../../versions/epsilon/art/source/round-59-bandana-masters/prompt-masters-03-v1.txt)
- [prompt-masters-03-v2.txt](../assets/c5/c5a74bcb9dc9138a062bc72941d30e10514169e8da7336f17cad949d64858c6a.txt) — [versions/epsilon/art/source/round-59-bandana-masters/prompt-masters-03-v2.txt](../../versions/epsilon/art/source/round-59-bandana-masters/prompt-masters-03-v2.txt)
- [prompt-masters-04-v1.txt](../assets/dd/dd49592f61568cc4747d81c6852b3a5679bd916cbda702415c35604715d185ee.txt) — [versions/epsilon/art/source/round-59-bandana-masters/prompt-masters-04-v1.txt](../../versions/epsilon/art/source/round-59-bandana-masters/prompt-masters-04-v1.txt)
- [prompt-overview-v1.txt](../assets/9d/9d591bf6cf37500145208c1cddfaf135d3f0f3e66e084347cb68590b1e368a39.txt) — [versions/epsilon/art/source/round-59-bandana-masters/prompt-overview-v1.txt](../../versions/epsilon/art/source/round-59-bandana-masters/prompt-overview-v1.txt)
- [prompt-placement-options-v1.txt](../assets/0e/0ec7e153c15c9e3d52f8fe60658d3c68ce647df6cca144f024986a07ddbcb732.txt) — [versions/epsilon/art/source/round-59-bandana-masters/prompt-placement-options-v1.txt](../../versions/epsilon/art/source/round-59-bandana-masters/prompt-placement-options-v1.txt)
- [reference-capture.gd.txt](../assets/53/53981b996de7a76224578b1382016ab5ebd04368979b853e43f79be3211082ed.txt) — [versions/epsilon/art/source/round-59-bandana-masters/reference-capture.gd.txt](../../versions/epsilon/art/source/round-59-bandana-masters/reference-capture.gd.txt)
- [reference-manifest.json](../assets/c3/c39e69d6155641fcabaa172f953ed94e54b89a4a112d840aa76e07bb9c17c045.json) — [versions/epsilon/art/source/round-59-bandana-masters/reference-manifest.json](../../versions/epsilon/art/source/round-59-bandana-masters/reference-manifest.json)

## Related documentation

- [Upper-back triangle / fixed-flank triangle comparison](../../versions/epsilon/art/previews/round-59-bandana-masters/placement-options-nearest2x-v1.png)
- [Concept review and exact prompts](../../versions/epsilon/art/previews/round-59-bandana-masters/README.md)
- [Earlier 32 hanging-bib concept slots](../../versions/epsilon/art/previews/round-59-bandana-masters/all32-concepts-native-density-v2.png)

## Archive record

68 source files, 66 distinct file contents. [Entry metadata](../entries/r24-30-bandana-assembled-concepts-v3.json) · [Snapshot hashes and provenance](../index.json)
