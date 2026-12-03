# Charlie consistent East turnaround source and gameplay head greens

[Main changelog](../../CHANGELOG.md) · [History guide](../README.md) · [Previous change](r24-16-charlie-artwork-cohesion-v1.md) · [Next change](r24-18-charlie-neck-seam-v1.md)

Replace the older approved profile exception in motion with the retained turnaround’s own East drawing and continuously match eligible head greens to the original gameplay artwork.

Status: review pending. Change date: 2026-11-29.

Files first archived on 2026-11-29. This page displays immutable snapshots; source links open working files.

## What changed

Alexandre supplied two screenshots showing a head-to-body pop and inconsistent greens during the return to East. Diagnosis identifies the exact −7.5°switch between view690(345°)from the drawn turnaround and e,the older approved profile. E has64×43bounds/2020opaque pixels versus62×37/1600for its neighbor; its extra lower-left cream lobe and different pigment make it look taller and disconnected. This is an intentional historical source exception in the packer, not random loader state. The user screenshots and source provenance are preserved.

Runtime East now derives from frame0 of the original24viewturnaround sheet, which the historical packer skipped when inserting the approved profile. Newhead_led_view_finish.gd uses the same0.55alpha trim and Lanczos64pxmaximum resampling convention as the existing exporter:source160×97becomes64×39 on160pxcanvas. The old approved East PNG,manifest,sourcesheets and source artwork are untouched. Neighboring drawings remain as before, with the earlier view255yaw-reversal omission preserved. No jaw clipping,face rotation,face crossfade or rigid painted neck is added.

Eligible green pigment receives a continuous per-view RGBgain targeting the actual gameplay head crop(1360,408,60,39),meanapproximately(.373,.505,.307). Target/viewmean ratios are clamped0.75–1.25 and blended85%toward target. This preserves shading variation without palette snapping and excludes alpha,amber eyes,cream jaw and dark ink. Existing crown elasticity and rear-skull body feather remain. Body26pxwidth,head48pxmax,6px/32pxlocalrise,travelledgroundmotion and subtlewobble remain unchanged. The new East drawing naturally differs from the former approved face; feature protection compares each current selected texture to itself before shader correction.

Native focused strips cover twelve actualbent-rail angles across both±7.5°East thresholds, including−7.51/−7.49°andbothreturnturns. A genuine frozen round49baseline left/current right eight-second768×384/24fps movie shows East→North→East and East→South→East, native above/4×below at0.65/0.4simulation speed. Independent visual review finds a much smaller silhouette pop and more consistent seated jaw. A source-GPUmask/unpremultiplied probe reduces the focused neighboringhead RGBmean distance0.059685→0.018682 and opaqueheightstep28→32px to28→29px. These are focusedpair diagnostics,not all-angle artistic scores.

Independent actualmesh review passes7,685,533checks/7,566poses/3,134,424triangles with zero projected/ground folds and exact ground/attachment/tip/effectiveheight errors. Native v2 passes32headings,ninebends,twelvefocusedstates,exactpause/runtimehashes,zeroalphaerrors and8,454GPUprotectedfacepixels with no correction differences. All18requiredGodot suites pass.75protected original artwork/export/path/bodymotion states match the taskbaseline; separate diagnosis verifies36originalsources. CPUsource-pigment predictions reduce average targetRGBmeanerror0.06416→0.00963 across32/32sourceviews, explicitly excluding rearfeather,UVdeformation and compositing.

The initial native capture helper stopped on a typedarray assignment after partialstaticcaptures; failedv1 is retained and v2 completes cleanly. An opaque-only colour diagnostic is retained as biased by differing alpha coverage; correctedGPUmaskprobe is the passing focusedmetric. H264duration/dimensions/decodedproof and all192frameCRC/sourceSHA checks pass. Native macOSGodot4.6.3Compatibility/M1Pro workshop process93495 and clean startup were observed. Independent agents owned source diagnosis and geometry/native review; coordinator owns runtime,docs,archive/history integration.

Final artistic approval and exact original all-angle likeness remain open. Small authored yaw steps,residual directional pigment/scale differences and48pxbodytile repetition remain. Original approved East remains preserved as reference/history,while moving East uses the consistent drawn family. Collision/feeding clearance,arena lighting and Web/phone acceptance remain separate. No commit,push,deployment or external messages were performed.

## Verification

PASS:7,685,533assertions/7,566poses/3,134,424triangles,zero folds and exactground/attachment/tip/effectiveheight; native32headings,ninebends,twelvefocusedstates,pause/hashstable,8454protectedfacepixels0differences/alpha0;18requiredsuites;75protectedstates/36sourcechecks;H264decodedproof and192frameCRC/SHAchecks. FocusedGPUcolourdistance.059685→.018682,heightstep28→32px becomes28→29px; sourceRGBpredictionimproves32/32views with documentedcompositinglimits. Native macOSworkshop process93495/cleanlog verified. History/scopedfactoryPASS:131pages,4749immutablefiles,all131changedmaintainedstatescovered. Artistic approval,exactall-anglelikeness,collision/feeding and Web/phone remain open.

```sh
python3 tools/factory.py start charlie-east-turn-join-v1 --scope (declared owned runtime/tests/tools/media/docs/history paths)
epsilon/tools/godot.sh --headless --path epsilon --script res://tests/test_east_turn_join.gd -- --revision=v1
epsilon/tools/godot.sh --path epsilon --script res://tests/capture_east_turn_join.gd -- --revision=v2
Source/frame0/colour diagnostics: diagnosis-source-v2.gd,diagnosis-frame0-v2.gd,diagnosis-finish-colors-v1.gd; exact logs retained
Native focused GPU-source-greenmask colour/height probes; review visual report links actual diagnostics
SINAPS_CHECK_REPORT_DIR=epsilon/art/previews/round-50-charlie-east-turn-join/engine-checks-v1 epsilon/tools/check_godot.sh
swift -module-cache-path /tmp/sinaps-2d-swift-cache epsilon/tools/encode_coordination_video.swift /tmp/sinaps-east-turn-join-v2 epsilon/art/previews/round-50-charlie-east-turn-join/east-turn-join-v2.mp4 24
python3 epsilon/tools/charlie_east_turn_join_archive.py v2
SHA256preservation75originalartwork/export/path/bodymotion states; separate36sourceprovenancecheck
epsilon/tools/launchers/Launch-charlie-2d.command; process93495 and clean log verified
python3 history/tools/history.py build
python3 tools/factory.py verify --session charlie-east-turn-join-v1
```

## Videos

### east-turn-join-v2.mp4

<video controls preload="metadata" src="../assets/f4/f44d57815cf49b7a7f5c56ebaab51b0fe1e2046cc831850f1b15eff0c7a85696.mp4" poster="../assets/52/525626958794882c05976aa1285a1fef672a1b5ca7d6ecb22f185e21fc7e69c5.png"></video>

[Open video](../assets/f4/f44d57815cf49b7a7f5c56ebaab51b0fe1e2046cc831850f1b15eff0c7a85696.mp4)

Live source: [versions/epsilon/art/previews/round-50-charlie-east-turn-join/east-turn-join-v2.mp4](../../versions/epsilon/art/previews/round-50-charlie-east-turn-join/east-turn-join-v2.mp4)

## Images and artwork

### e-closed.png

![e-closed.png](../assets/f4/f428ef2a66f6fdee21fb70a0507ad4e3fc8097480f0dda378727fedbb8f12dce.png)

Live source: [versions/epsilon/art/exports/snake-rig-v7/e-closed.png](../../versions/epsilon/art/exports/snake-rig-v7/e-closed.png)

### view-030-closed.png

![view-030-closed.png](../assets/08/08960069a82e79150914d45d311279bbab0805363f692598cba3a700da0687ca.png)

Live source: [versions/epsilon/art/exports/snake-rig-v7/view-030-closed.png](../../versions/epsilon/art/exports/snake-rig-v7/view-030-closed.png)

### view-060-closed.png

![view-060-closed.png](../assets/90/9065217db1f969c18b5291e74bf9ca703bc2a290a7ab1ea10466df1a6cae3617.png)

Live source: [versions/epsilon/art/exports/snake-rig-v7/view-060-closed.png](../../versions/epsilon/art/exports/snake-rig-v7/view-060-closed.png)

### view-090-closed.png

![view-090-closed.png](../assets/cb/cb5cdbae5304991e55cf9e7ea495db604501d4864e57e3c972e3ef3459136e39.png)

Live source: [versions/epsilon/art/exports/snake-rig-v7/view-090-closed.png](../../versions/epsilon/art/exports/snake-rig-v7/view-090-closed.png)

### view-105-closed.png

![view-105-closed.png](../assets/24/2475c682ee046c274b529340ff97fd181b8c8d51a1780b432cf526d483e17494.png)

Live source: [versions/epsilon/art/exports/snake-rig-v7/view-105-closed.png](../../versions/epsilon/art/exports/snake-rig-v7/view-105-closed.png)

### view-120-closed.png

![view-120-closed.png](../assets/d6/d6d6d6374081b863103dd5417af8d1042ecd06e0799e18461acc039b5eebe259.png)

Live source: [versions/epsilon/art/exports/snake-rig-v7/view-120-closed.png](../../versions/epsilon/art/exports/snake-rig-v7/view-120-closed.png)

### view-135-closed.png

![view-135-closed.png](../assets/8a/8ade181770b6ef1d9f330fbfb836f953077b04e14fb6caacc4e039f9d2a502e8.png)

Live source: [versions/epsilon/art/exports/snake-rig-v7/view-135-closed.png](../../versions/epsilon/art/exports/snake-rig-v7/view-135-closed.png)

### view-150-closed.png

![view-150-closed.png](../assets/4f/4ff8d2bad733aba470777b4cea67720fe0e5316a270ae3740d6265eec0feb07f.png)

Live source: [versions/epsilon/art/exports/snake-rig-v7/view-150-closed.png](../../versions/epsilon/art/exports/snake-rig-v7/view-150-closed.png)

### view-180-closed.png

![view-180-closed.png](../assets/a8/a800db5cc035672ca60af1c1ed5d3466211d4bfddc4de26d3c42435bbf69a177.png)

Live source: [versions/epsilon/art/exports/snake-rig-v7/view-180-closed.png](../../versions/epsilon/art/exports/snake-rig-v7/view-180-closed.png)

### view-195-closed.png

![view-195-closed.png](../assets/47/4728e42e2c408158f290431c1c2ecc0373476b1280164ae4ac16fe9b022bea49.png)

Live source: [versions/epsilon/art/exports/snake-rig-v7/view-195-closed.png](../../versions/epsilon/art/exports/snake-rig-v7/view-195-closed.png)

### view-210-closed.png

![view-210-closed.png](../assets/64/649b5b76a53230dee162a0dbf57e66f6d721f26afd214cdaa54a8d50ecb055dd.png)

Live source: [versions/epsilon/art/exports/snake-rig-v7/view-210-closed.png](../../versions/epsilon/art/exports/snake-rig-v7/view-210-closed.png)

### view-240-closed.png

![view-240-closed.png](../assets/54/54aeb075c5d890401be7074f93c79cd4e6c6054fc8bf2a33479f641fa068e812.png)

Live source: [versions/epsilon/art/exports/snake-rig-v7/view-240-closed.png](../../versions/epsilon/art/exports/snake-rig-v7/view-240-closed.png)

### view-255-closed.png

![view-255-closed.png](../assets/88/8873b4d17562b07a0b5e3c4da2d8113f868c0b3ac376ec3a3e4787dd0885f448.png)

Live source: [versions/epsilon/art/exports/snake-rig-v7/view-255-closed.png](../../versions/epsilon/art/exports/snake-rig-v7/view-255-closed.png)

### view-270-closed.png

![view-270-closed.png](../assets/26/264bf6c9f90d547642d3d2b02d4fed7d835aa03043a79bc6284ae2f5c4d4f068.png)

Live source: [versions/epsilon/art/exports/snake-rig-v7/view-270-closed.png](../../versions/epsilon/art/exports/snake-rig-v7/view-270-closed.png)

### view-300-closed.png

![view-300-closed.png](../assets/09/09bcb605b70fe595707eab463a397a8d72489e210a1ac710c46970ab68f071ca.png)

Live source: [versions/epsilon/art/exports/snake-rig-v7/view-300-closed.png](../../versions/epsilon/art/exports/snake-rig-v7/view-300-closed.png)

### view-330-closed.png

![view-330-closed.png](../assets/c0/c0f552d189356f79f3ddd6fe94c84002135fa65f3b0d83306cb8dac08878763d.png)

Live source: [versions/epsilon/art/exports/snake-rig-v7/view-330-closed.png](../../versions/epsilon/art/exports/snake-rig-v7/view-330-closed.png)

### view-360-closed.png

![view-360-closed.png](../assets/13/136c120c09e2342229aa063837202fb38de462e1a43c8199b9aafc0c3359e8c2.png)

Live source: [versions/epsilon/art/exports/snake-rig-v7/view-360-closed.png](../../versions/epsilon/art/exports/snake-rig-v7/view-360-closed.png)

### view-390-closed.png

![view-390-closed.png](../assets/be/bee4e16ff105d94c705b1c9b328e4f4e6e8040b37cf936372cec10c7625b2c6b.png)

Live source: [versions/epsilon/art/exports/snake-rig-v7/view-390-closed.png](../../versions/epsilon/art/exports/snake-rig-v7/view-390-closed.png)

### view-420-closed.png

![view-420-closed.png](../assets/c0/c0fc0f42af16343eaf1c1408e89435c6c28e75db0e67eb280e0a6eb576501bb3.png)

Live source: [versions/epsilon/art/exports/snake-rig-v7/view-420-closed.png](../../versions/epsilon/art/exports/snake-rig-v7/view-420-closed.png)

### view-450-closed.png

![view-450-closed.png](../assets/91/916bb5d422cf992fdc5d3f727f435793ba8bbcba08b0d45ba283dc5cc7abf0ee.png)

Live source: [versions/epsilon/art/exports/snake-rig-v7/view-450-closed.png](../../versions/epsilon/art/exports/snake-rig-v7/view-450-closed.png)

### view-465-closed.png

![view-465-closed.png](../assets/5f/5f0eaebb44505e40692f5749abd3d9fafb32a70f982d8d5688b4865e7d49edb8.png)

Live source: [versions/epsilon/art/exports/snake-rig-v7/view-465-closed.png](../../versions/epsilon/art/exports/snake-rig-v7/view-465-closed.png)

### view-480-closed.png

![view-480-closed.png](../assets/ef/efd5bc1c010f933a8ad602898968f077a87838ac153f1dd4a0ccfe400819084e.png)

Live source: [versions/epsilon/art/exports/snake-rig-v7/view-480-closed.png](../../versions/epsilon/art/exports/snake-rig-v7/view-480-closed.png)

### view-495-closed.png

![view-495-closed.png](../assets/57/57d027f2d58cf3df88c3f86c213193a15e656ed128836d97fe4bf8c5cfc28dcb.png)

Live source: [versions/epsilon/art/exports/snake-rig-v7/view-495-closed.png](../../versions/epsilon/art/exports/snake-rig-v7/view-495-closed.png)

### view-510-closed.png

![view-510-closed.png](../assets/d7/d75ddad1ce84919c5cd40b705583e4ba3e7b6aefd32f0fa885c895c58903a55e.png)

Live source: [versions/epsilon/art/exports/snake-rig-v7/view-510-closed.png](../../versions/epsilon/art/exports/snake-rig-v7/view-510-closed.png)

### view-540-closed.png

![view-540-closed.png](../assets/9a/9ae0e425510155c514fb91fa6e3ff7b158f180d1d5507367046d89b7b73d14db.png)

Live source: [versions/epsilon/art/exports/snake-rig-v7/view-540-closed.png](../../versions/epsilon/art/exports/snake-rig-v7/view-540-closed.png)

### view-570-closed.png

![view-570-closed.png](../assets/26/26da70f309585395eedf01270129159a10884c80702180e0d4ab0daccfd381cd.png)

Live source: [versions/epsilon/art/exports/snake-rig-v7/view-570-closed.png](../../versions/epsilon/art/exports/snake-rig-v7/view-570-closed.png)

### view-585-closed.png

![view-585-closed.png](../assets/f1/f157fdfac1c3ed9e5413a462cf486de867179017626291944b6c07cbd27c46f4.png)

Live source: [versions/epsilon/art/exports/snake-rig-v7/view-585-closed.png](../../versions/epsilon/art/exports/snake-rig-v7/view-585-closed.png)

### view-600-closed.png

![view-600-closed.png](../assets/59/59eec3ecdf71df7dc297320056106085ba3e1bdbc09efd164172072e9833e0d6.png)

Live source: [versions/epsilon/art/exports/snake-rig-v7/view-600-closed.png](../../versions/epsilon/art/exports/snake-rig-v7/view-600-closed.png)

### view-615-closed.png

![view-615-closed.png](../assets/f8/f85a19629cdc9b63530091cb5ab782806c45fcf34083021d918f232b70f9a46b.png)

Live source: [versions/epsilon/art/exports/snake-rig-v7/view-615-closed.png](../../versions/epsilon/art/exports/snake-rig-v7/view-615-closed.png)

### view-630-closed.png

![view-630-closed.png](../assets/20/20c476b731b384a783d3934b42493dcaea56819118e3ad31ddf2213a68a45dae.png)

Live source: [versions/epsilon/art/exports/snake-rig-v7/view-630-closed.png](../../versions/epsilon/art/exports/snake-rig-v7/view-630-closed.png)

### view-660-closed.png

![view-660-closed.png](../assets/f2/f21dcd2f128549e9cb545b8ceaca218cf465ac5651a716a5f6faa57ee124c968.png)

Live source: [versions/epsilon/art/exports/snake-rig-v7/view-660-closed.png](../../versions/epsilon/art/exports/snake-rig-v7/view-660-closed.png)

### view-690-closed.png

![view-690-closed.png](../assets/12/126369cc04d9b9c4f4e0a4b4183bbdfd78790c2be5db02ffcaf7276b91970a3c.png)

Live source: [versions/epsilon/art/exports/snake-rig-v7/view-690-closed.png](../../versions/epsilon/art/exports/snake-rig-v7/view-690-closed.png)

### a-twilight-v1.png

![a-twilight-v1.png](../assets/13/13ea6033583156e4d2b97cab6efbfc752c7ca1fb31840b5f005def7e02923fc1.png)

Live source: [versions/epsilon/art/previews/round-01/a-twilight-v1.png](../../versions/epsilon/art/previews/round-01/a-twilight-v1.png)

### diagnosis-frame0-comparison-v1.png

![diagnosis-frame0-comparison-v1.png](../assets/47/47747b002cba87f6c1f1f05a5bb6922f8bfcfe0104c314e15136d5add5e7a643.png)

Live source: [versions/epsilon/art/previews/round-50-charlie-east-turn-join/diagnosis-frame0-comparison-v1.png](../../versions/epsilon/art/previews/round-50-charlie-east-turn-join/diagnosis-frame0-comparison-v1.png) · [versions/epsilon/art/previews/round-50-charlie-east-turn-join/diagnosis-frame0-comparison-v2.png](../../versions/epsilon/art/previews/round-50-charlie-east-turn-join/diagnosis-frame0-comparison-v2.png)

### diagnosis-frame0-derived-v1.png

![diagnosis-frame0-derived-v1.png](../assets/00/0071238888ba7074b80952f9ca0bb9fc00b54842c4bc116b5b46fc065775f4b6.png)

Live source: [versions/epsilon/art/previews/round-50-charlie-east-turn-join/diagnosis-frame0-derived-v1.png](../../versions/epsilon/art/previews/round-50-charlie-east-turn-join/diagnosis-frame0-derived-v1.png) · [versions/epsilon/art/previews/round-50-charlie-east-turn-join/diagnosis-frame0-derived-v2.png](../../versions/epsilon/art/previews/round-50-charlie-east-turn-join/diagnosis-frame0-derived-v2.png)

### diagnosis-strip-v1.png

![diagnosis-strip-v1.png](../assets/ba/ba533c19d6a1ad80993ef7bda7bf259bdeb21a0d78bf627f17c7da7cc51a7c8c.png)

Live source: [versions/epsilon/art/previews/round-50-charlie-east-turn-join/diagnosis-strip-v1.png](../../versions/epsilon/art/previews/round-50-charlie-east-turn-join/diagnosis-strip-v1.png)

### diagnosis-strip-v2.png

![diagnosis-strip-v2.png](../assets/d9/d905a8a5c2bc66c57df426fcaf812651694ec010c411e12b607aeced68e70d10.png)

Live source: [versions/epsilon/art/previews/round-50-charlie-east-turn-join/diagnosis-strip-v2.png](../../versions/epsilon/art/previews/round-50-charlie-east-turn-join/diagnosis-strip-v2.png)

### diagnosis-user-first-v1.png

![diagnosis-user-first-v1.png](../assets/7a/7ae3a59c7b4047a0084ea1bbfa9e3010f35f563febb96bac04e393c3d07aa029.png)

Live source: [versions/epsilon/art/previews/round-50-charlie-east-turn-join/diagnosis-user-first-v1.png](../../versions/epsilon/art/previews/round-50-charlie-east-turn-join/diagnosis-user-first-v1.png) · [versions/epsilon/art/previews/round-50-charlie-east-turn-join/user-approved-profile-pop.png](../../versions/epsilon/art/previews/round-50-charlie-east-turn-join/user-approved-profile-pop.png)

### diagnosis-user-second-v1.png

![diagnosis-user-second-v1.png](../assets/71/71c0290d50ba473b6005077bf474e9afbd4777e3dad2c7373e024ed8f33c2308.png)

Live source: [versions/epsilon/art/previews/round-50-charlie-east-turn-join/diagnosis-user-second-v1.png](../../versions/epsilon/art/previews/round-50-charlie-east-turn-join/diagnosis-user-second-v1.png) · [versions/epsilon/art/previews/round-50-charlie-east-turn-join/user-neighbor-turn.png](../../versions/epsilon/art/previews/round-50-charlie-east-turn-join/user-neighbor-turn.png)

### east-turn-join-v2.proof.png

![east-turn-join-v2.proof.png](../assets/52/525626958794882c05976aa1285a1fef672a1b5ca7d6ecb22f185e21fc7e69c5.png)

Live source: [versions/epsilon/art/previews/round-50-charlie-east-turn-join/east-turn-join-v2.proof.png](../../versions/epsilon/art/previews/round-50-charlie-east-turn-join/east-turn-join-v2.proof.png)

### review-before-after-detail-4x-v1.png

![review-before-after-detail-4x-v1.png](../assets/c4/c40fb86e04f0cb8dcaab2655c1eabff3ba60f04b019a952d25149ee11a5d84c2.png)

Live source: [versions/epsilon/art/previews/round-50-charlie-east-turn-join/review-before-after-detail-4x-v1.png](../../versions/epsilon/art/previews/round-50-charlie-east-turn-join/review-before-after-detail-4x-v1.png) · [versions/epsilon/art/previews/round-50-charlie-east-turn-join/review-before-after-detail-4x-v2.png](../../versions/epsilon/art/previews/round-50-charlie-east-turn-join/review-before-after-detail-4x-v2.png)

### review-directions-v2.png

![review-directions-v2.png](../assets/cd/cd6af428b99a424846eb310a24b6fe9ab0e45822b9c987954e00e27de3fa069a.png)

Live source: [versions/epsilon/art/previews/round-50-charlie-east-turn-join/review-directions-v2.png](../../versions/epsilon/art/previews/round-50-charlie-east-turn-join/review-directions-v2.png)

### review-east-negative-threshold-3x-v2.png

![review-east-negative-threshold-3x-v2.png](../assets/65/65bbfc35f5ad2a2aecdcfcfb2dc049b66bd2fe46f0ed02f2c1c38d08a6ebaee2.png)

Live source: [versions/epsilon/art/previews/round-50-charlie-east-turn-join/review-east-negative-threshold-3x-v2.png](../../versions/epsilon/art/previews/round-50-charlie-east-turn-join/review-east-negative-threshold-3x-v2.png)

### review-east-transition-v2.png

![review-east-transition-v2.png](../assets/de/de782b1c3a425ef20a64abfc974ecd49fd96c0ebcdaae50c7cbdbf649d0da8cd.png)

Live source: [versions/epsilon/art/previews/round-50-charlie-east-turn-join/review-east-transition-v2.png](../../versions/epsilon/art/previews/round-50-charlie-east-turn-join/review-east-transition-v2.png)

### review-head-pair-metrics-v1.png

![review-head-pair-metrics-v1.png](../assets/7a/7aaf3da0286c7f7ac2e2ef0241cc416d46789771407a7ab2a3e5fee79883943d.png)

Live source: [versions/epsilon/art/previews/round-50-charlie-east-turn-join/review-head-pair-metrics-v1.png](../../versions/epsilon/art/previews/round-50-charlie-east-turn-join/review-head-pair-metrics-v1.png) · [versions/epsilon/art/previews/round-50-charlie-east-turn-join/review-head-pair-metrics-v2.png](../../versions/epsilon/art/previews/round-50-charlie-east-turn-join/review-head-pair-metrics-v2.png)

### review-height-10-diagonal-v1.png

![review-height-10-diagonal-v1.png](../assets/31/316344712ca190165c9a5b6132e856ca730e1227607fb019bfe086db04fa3303.png)

Live source: [versions/epsilon/art/previews/round-50-charlie-east-turn-join/review-height-10-diagonal-v1.png](../../versions/epsilon/art/previews/round-50-charlie-east-turn-join/review-height-10-diagonal-v1.png) · [versions/epsilon/art/previews/round-50-charlie-east-turn-join/review-height-10-diagonal-v2.png](../../versions/epsilon/art/previews/round-50-charlie-east-turn-join/review-height-10-diagonal-v2.png)

### review-height-10-east-v1.png

![review-height-10-east-v1.png](../assets/f7/f757a73b748c7099c86b9ca8df84247d20d1d48930893dbccd2a773796790ccf.png)

Live source: [versions/epsilon/art/previews/round-50-charlie-east-turn-join/review-height-10-east-v1.png](../../versions/epsilon/art/previews/round-50-charlie-east-turn-join/review-height-10-east-v1.png) · [versions/epsilon/art/previews/round-50-charlie-east-turn-join/review-height-10-east-v2.png](../../versions/epsilon/art/previews/round-50-charlie-east-turn-join/review-height-10-east-v2.png)

### review-height-12-diagonal-v1.png

![review-height-12-diagonal-v1.png](../assets/2b/2ba823c37215d68c2b15aa30cb5a0656ecbe5468a16eba9aff4854bc17fa6612.png)

Live source: [versions/epsilon/art/previews/round-50-charlie-east-turn-join/review-height-12-diagonal-v1.png](../../versions/epsilon/art/previews/round-50-charlie-east-turn-join/review-height-12-diagonal-v1.png) · [versions/epsilon/art/previews/round-50-charlie-east-turn-join/review-height-12-diagonal-v2.png](../../versions/epsilon/art/previews/round-50-charlie-east-turn-join/review-height-12-diagonal-v2.png)

### review-height-12-east-v1.png

![review-height-12-east-v1.png](../assets/9f/9f4396c61643d1c7fae0420d590a934e7a5835733cb8ca4a9c6e13ee4a415f9d.png)

Live source: [versions/epsilon/art/previews/round-50-charlie-east-turn-join/review-height-12-east-v1.png](../../versions/epsilon/art/previews/round-50-charlie-east-turn-join/review-height-12-east-v1.png) · [versions/epsilon/art/previews/round-50-charlie-east-turn-join/review-height-12-east-v2.png](../../versions/epsilon/art/previews/round-50-charlie-east-turn-join/review-height-12-east-v2.png)

### review-height-6-diagonal-v1.png

![review-height-6-diagonal-v1.png](../assets/2f/2fd51e06fbca460af438dd054885493fa8f7cd45b3271c445af415e10c7046ff.png)

Live source: [versions/epsilon/art/previews/round-50-charlie-east-turn-join/review-height-6-diagonal-v1.png](../../versions/epsilon/art/previews/round-50-charlie-east-turn-join/review-height-6-diagonal-v1.png) · [versions/epsilon/art/previews/round-50-charlie-east-turn-join/review-height-6-diagonal-v2.png](../../versions/epsilon/art/previews/round-50-charlie-east-turn-join/review-height-6-diagonal-v2.png)

### review-height-6-east-v1.png

![review-height-6-east-v1.png](../assets/dd/dd85d61dfa10f9f2654060d3b4b039e9ae761d3103f3332763be90664746a943.png)

Live source: [versions/epsilon/art/previews/round-50-charlie-east-turn-join/review-height-6-east-v1.png](../../versions/epsilon/art/previews/round-50-charlie-east-turn-join/review-height-6-east-v1.png) · [versions/epsilon/art/previews/round-50-charlie-east-turn-join/review-height-6-east-v2.png](../../versions/epsilon/art/previews/round-50-charlie-east-turn-join/review-height-6-east-v2.png)

### review-height-comparison-v1.png

![review-height-comparison-v1.png](../assets/27/27aebbd13fe1b5f64025a8155d3da7e180f6a630a6eb147041ac7e1b6401973b.png)

Live source: [versions/epsilon/art/previews/round-50-charlie-east-turn-join/review-height-comparison-v1.png](../../versions/epsilon/art/previews/round-50-charlie-east-turn-join/review-height-comparison-v1.png) · [versions/epsilon/art/previews/round-50-charlie-east-turn-join/review-height-comparison-v2.png](../../versions/epsilon/art/previews/round-50-charlie-east-turn-join/review-height-comparison-v2.png)

### review-height-detail-4x-v1.png

![review-height-detail-4x-v1.png](../assets/7b/7b22e7d468436cacd79980c9cca084cdc7b39c3cbaf08a35ddb6ea0d2463aae9.png)

Live source: [versions/epsilon/art/previews/round-50-charlie-east-turn-join/review-height-detail-4x-v1.png](../../versions/epsilon/art/previews/round-50-charlie-east-turn-join/review-height-detail-4x-v1.png) · [versions/epsilon/art/previews/round-50-charlie-east-turn-join/review-height-detail-4x-v2.png](../../versions/epsilon/art/previews/round-50-charlie-east-turn-join/review-height-detail-4x-v2.png)

### review-original-reference-v1.png

![review-original-reference-v1.png](../assets/3a/3a5289bc2ec1e981e21fbd8391351065669c8cd03c3899bd45c4b3977dcca7fe.png)

Live source: [versions/epsilon/art/previews/round-50-charlie-east-turn-join/review-original-reference-v1.png](../../versions/epsilon/art/previews/round-50-charlie-east-turn-join/review-original-reference-v1.png) · [versions/epsilon/art/previews/round-50-charlie-east-turn-join/review-original-reference-v2.png](../../versions/epsilon/art/previews/round-50-charlie-east-turn-join/review-original-reference-v2.png)

### review-short-lengths-v2.png

![review-short-lengths-v2.png](../assets/57/57f7737a88993d5444b4254a3fde9c916058ce912ead255195936b3c13f81b29.png)

Live source: [versions/epsilon/art/previews/round-50-charlie-east-turn-join/review-short-lengths-v2.png](../../versions/epsilon/art/previews/round-50-charlie-east-turn-join/review-short-lengths-v2.png)

### review-tight-bends-v2.png

![review-tight-bends-v2.png](../assets/6d/6d7a1dc97af9aca7e407cc01c54849baf7bfbe6e1d24fe167ee454cec7c16a89.png)

Live source: [versions/epsilon/art/previews/round-50-charlie-east-turn-join/review-tight-bends-v2.png](../../versions/epsilon/art/previews/round-50-charlie-east-turn-join/review-tight-bends-v2.png)

### review-workshop-v2.png

![review-workshop-v2.png](../assets/fc/fccb986697b62b76a19193b33621f858e9a18473eb39e8f6dabd5a40c1381dc9.png)

Live source: [versions/epsilon/art/previews/round-50-charlie-east-turn-join/review-workshop-v2.png](../../versions/epsilon/art/previews/round-50-charlie-east-turn-join/review-workshop-v2.png)

### occlusion-8-v1.png

![occlusion-8-v1.png](../assets/79/792958bd3608d5d07a030321b7c5d3338f1cd7c3bf7027247474a8f719c44aa5.png)

Live source: [versions/epsilon/art/source/round-26-snake-heads/occlusion-8-v1.png](../../versions/epsilon/art/source/round-26-snake-heads/occlusion-8-v1.png)

### turnaround-24-v1.png

![turnaround-24-v1.png](../assets/fc/fcdfff0082f4877141a36b3683606ee4752a5f9845a1eca27c7b210c8ce0f1b8.png)

Live source: [versions/epsilon/art/source/round-26-snake-heads/turnaround-24-v1.png](../../versions/epsilon/art/source/round-26-snake-heads/turnaround-24-v1.png)

## Sources, prompts and reports

- [ART-DIRECTION.md](../assets/8f/8ffb94e4105705bbdb11a688b513e0e281c84e79b18a6561af4248394e711e06.md.txt) — [versions/epsilon/ART-DIRECTION.md](../../versions/epsilon/ART-DIRECTION.md)
- [COORDINATION.md](../assets/9b/9ba008385f17af3091d45606af9fbbaba9f530522ca12311be7f89d1e4ed59a5.md.txt) — [versions/epsilon/COORDINATION.md](../../versions/epsilon/COORDINATION.md)
- [PLAN.md](../assets/af/afc06bf5c664d425ad5d3b2e6db117cd43a7a0ded1ee1b344e946f461a81b721.md.txt) — [versions/epsilon/PLAN.md](../../versions/epsilon/PLAN.md)
- [PRODUCTION.md](../assets/0d/0df255806bbb97ade74cf08f479eb715540e7478a8f00c967eba4aef4cedef10.md.txt) — [versions/epsilon/PRODUCTION.md](../../versions/epsilon/PRODUCTION.md)
- [README.md](../assets/e6/e61e607fc32405bbeb66d9263e6ae41619adad848ac1fee5ba1c56a0e56339de.md.txt) — [versions/epsilon/README.md](../../versions/epsilon/README.md)
- [manifest.json](../assets/67/67bc46c1502515398aa3dc4546178ce486a3d95962d657fa0a65cb73bb96b7c1.json) — [versions/epsilon/art/exports/snake-rig-v7/manifest.json](../../versions/epsilon/art/exports/snake-rig-v7/manifest.json)
- [README.md](../assets/0f/0f9236d9bea7ee94659fa1adf9b3be485eb07f1c463dfb3f47542f06ac1ee431.md.txt) — [versions/epsilon/art/previews/round-50-charlie-east-turn-join/README.md](../../versions/epsilon/art/previews/round-50-charlie-east-turn-join/README.md)
- [diagnosis-baseline-head_led_heading_views.gd](../assets/56/5692433145e995df566492e854d3b06638caa0d449b432148989661fa1020486.gd) — [versions/epsilon/art/previews/round-50-charlie-east-turn-join/diagnosis-baseline-head_led_heading_views.gd](../../versions/epsilon/art/previews/round-50-charlie-east-turn-join/diagnosis-baseline-head_led_heading_views.gd) · [versions/epsilon/art/previews/round-50-charlie-east-turn-join/review-baseline-head_led_heading_views.gd](../../versions/epsilon/art/previews/round-50-charlie-east-turn-join/review-baseline-head_led_heading_views.gd)
- [diagnosis-baseline-head_led_height_profile.gd](../assets/ae/aea186f6588dd8ba1f754ae1092e7ae0127b01f969ddd0f7bf5edc08145cc25e.gd) — [versions/epsilon/art/previews/round-50-charlie-east-turn-join/diagnosis-baseline-head_led_height_profile.gd](../../versions/epsilon/art/previews/round-50-charlie-east-turn-join/diagnosis-baseline-head_led_height_profile.gd) · [versions/epsilon/art/previews/round-50-charlie-east-turn-join/review-baseline-head_led_height_profile.gd](../../versions/epsilon/art/previews/round-50-charlie-east-turn-join/review-baseline-head_led_height_profile.gd)
- [diagnosis-baseline-head_led_organic_motion.gd](../assets/22/22e435b5c7ba42398e0caf0ee0f1b8a1858ade173660618bc1fd20e44986f8b2.gd) — [versions/epsilon/art/previews/round-50-charlie-east-turn-join/diagnosis-baseline-head_led_organic_motion.gd](../../versions/epsilon/art/previews/round-50-charlie-east-turn-join/diagnosis-baseline-head_led_organic_motion.gd) · [versions/epsilon/art/previews/round-50-charlie-east-turn-join/review-baseline-head_led_organic_motion.gd](../../versions/epsilon/art/previews/round-50-charlie-east-turn-join/review-baseline-head_led_organic_motion.gd)
- [diagnosis-baseline-head_led_palette.gd](../assets/79/794dee464e30dbb4207c9caa3e54bebeb355c75865043c75b95502b66f22f44a.gd) — [versions/epsilon/art/previews/round-50-charlie-east-turn-join/diagnosis-baseline-head_led_palette.gd](../../versions/epsilon/art/previews/round-50-charlie-east-turn-join/diagnosis-baseline-head_led_palette.gd) · [versions/epsilon/art/previews/round-50-charlie-east-turn-join/review-baseline-head_led_palette.gd](../../versions/epsilon/art/previews/round-50-charlie-east-turn-join/review-baseline-head_led_palette.gd)
- [diagnosis-baseline-head_led_palette.gdshader](../assets/78/784e98e770eeabd8b67e6fb76850d64bed6922fbe420bf635cb9ae99ef1e5e64.gdshader) — [versions/epsilon/art/previews/round-50-charlie-east-turn-join/diagnosis-baseline-head_led_palette.gdshader](../../versions/epsilon/art/previews/round-50-charlie-east-turn-join/diagnosis-baseline-head_led_palette.gdshader) · [versions/epsilon/art/previews/round-50-charlie-east-turn-join/review-baseline-head_led_palette.gdshader](../../versions/epsilon/art/previews/round-50-charlie-east-turn-join/review-baseline-head_led_palette.gdshader)
- [diagnosis-baseline-head_led_rig.gd](../assets/11/1174d2c676448ab1fdff38cc35cb316ca3ad1b4832c603d073633c90f81f94fa.gd) — [versions/epsilon/art/previews/round-50-charlie-east-turn-join/diagnosis-baseline-head_led_rig.gd](../../versions/epsilon/art/previews/round-50-charlie-east-turn-join/diagnosis-baseline-head_led_rig.gd)
- [diagnosis-baseline-head_led_skin.gdshader](../assets/56/56f947100716bcd8bdcaea0d64d600f20533bdfdbf9740711bddfb8405af8aca.gdshader) — [versions/epsilon/art/previews/round-50-charlie-east-turn-join/diagnosis-baseline-head_led_skin.gdshader](../../versions/epsilon/art/previews/round-50-charlie-east-turn-join/diagnosis-baseline-head_led_skin.gdshader) · [versions/epsilon/art/previews/round-50-charlie-east-turn-join/review-baseline-head_led_skin.gdshader](../../versions/epsilon/art/previews/round-50-charlie-east-turn-join/review-baseline-head_led_skin.gdshader)
- [diagnosis-baseline-head_led_tail_profile.gd](../assets/0f/0fe6881c1fe5465e04e3f8d21abad5950493a6bcfaed716e4dff54de354fe502.gd) — [versions/epsilon/art/previews/round-50-charlie-east-turn-join/diagnosis-baseline-head_led_tail_profile.gd](../../versions/epsilon/art/previews/round-50-charlie-east-turn-join/diagnosis-baseline-head_led_tail_profile.gd) · [versions/epsilon/art/previews/round-50-charlie-east-turn-join/review-baseline-head_led_tail_profile.gd](../../versions/epsilon/art/previews/round-50-charlie-east-turn-join/review-baseline-head_led_tail_profile.gd)
- [diagnosis-finish-colors-v1.gd](../assets/26/263b2d7999bf99be61fca7348c64b6a478fdce9fb555c9c7fb1ff100d43a9c51.gd) — [versions/epsilon/art/previews/round-50-charlie-east-turn-join/diagnosis-finish-colors-v1.gd](../../versions/epsilon/art/previews/round-50-charlie-east-turn-join/diagnosis-finish-colors-v1.gd)
- [diagnosis-finish-colors-v1.json](../assets/31/31267292092c3c95583e6584d6ed2acc8f8efaa699d619829ceca9bb60ab99d6.json) — [versions/epsilon/art/previews/round-50-charlie-east-turn-join/diagnosis-finish-colors-v1.json](../../versions/epsilon/art/previews/round-50-charlie-east-turn-join/diagnosis-finish-colors-v1.json)
- [diagnosis-finish-colors-v1.txt](../assets/b2/b28c79816a4e7b8f54834016c92fb792a6c95816978c0a0c0914813fba85bacd.txt) — [versions/epsilon/art/previews/round-50-charlie-east-turn-join/diagnosis-finish-colors-v1.txt](../../versions/epsilon/art/previews/round-50-charlie-east-turn-join/diagnosis-finish-colors-v1.txt)
- [diagnosis-frame0-v1.gd](../assets/86/8625ea087ac89dfa8c426ec64c5c8f33feca29558679ba1de2c4a5d6f69c50bf.gd) — [versions/epsilon/art/previews/round-50-charlie-east-turn-join/diagnosis-frame0-v1.gd](../../versions/epsilon/art/previews/round-50-charlie-east-turn-join/diagnosis-frame0-v1.gd)
- [diagnosis-frame0-v1.json](../assets/a7/a7ff1e253f83dbcbce18f666438e783e528815c79fb090424966af4114ce17ef.json) — [versions/epsilon/art/previews/round-50-charlie-east-turn-join/diagnosis-frame0-v1.json](../../versions/epsilon/art/previews/round-50-charlie-east-turn-join/diagnosis-frame0-v1.json) · [versions/epsilon/art/previews/round-50-charlie-east-turn-join/diagnosis-frame0-v2.json](../../versions/epsilon/art/previews/round-50-charlie-east-turn-join/diagnosis-frame0-v2.json)
- [diagnosis-frame0-v1.txt](../assets/3d/3dbbe143148cfb81d220797c9252f92e57b04dafc9399b10c087ff71d4af4b75.txt) — [versions/epsilon/art/previews/round-50-charlie-east-turn-join/diagnosis-frame0-v1.txt](../../versions/epsilon/art/previews/round-50-charlie-east-turn-join/diagnosis-frame0-v1.txt)
- [diagnosis-frame0-v2.gd](../assets/de/ded73088829bba0fe1cf482868bdbdaf26d2f3523fa2bf83875c110e561dfd2c.gd) — [versions/epsilon/art/previews/round-50-charlie-east-turn-join/diagnosis-frame0-v2.gd](../../versions/epsilon/art/previews/round-50-charlie-east-turn-join/diagnosis-frame0-v2.gd)
- [diagnosis-frame0-v2.txt](../assets/af/aff0f4f4a9ff5e493c7ba7ebf23a9f0e0a4c2e8a613cc42ebc901dce18dfcbcf.txt) — [versions/epsilon/art/previews/round-50-charlie-east-turn-join/diagnosis-frame0-v2.txt](../../versions/epsilon/art/previews/round-50-charlie-east-turn-join/diagnosis-frame0-v2.txt)
- [diagnosis-source-preservation-v1.json](../assets/af/afa37aa01f131404a015afaa43d19127d1d8ac5bdd0c33cb41618aa455cb04c6.json) — [versions/epsilon/art/previews/round-50-charlie-east-turn-join/diagnosis-source-preservation-v1.json](../../versions/epsilon/art/previews/round-50-charlie-east-turn-join/diagnosis-source-preservation-v1.json)
- [diagnosis-source-v1.gd](../assets/04/04d6d71c8b2d2a1b68e6c532471ee98acffbdee3b07d2e69cff9878950484cd0.gd) — [versions/epsilon/art/previews/round-50-charlie-east-turn-join/diagnosis-source-v1.gd](../../versions/epsilon/art/previews/round-50-charlie-east-turn-join/diagnosis-source-v1.gd)
- [diagnosis-source-v1.json](../assets/7a/7ab8896363f71d4bc2216d85eb5a401fcaaf9efea0e839ea01e81eda3ce1e2b0.json) — [versions/epsilon/art/previews/round-50-charlie-east-turn-join/diagnosis-source-v1.json](../../versions/epsilon/art/previews/round-50-charlie-east-turn-join/diagnosis-source-v1.json)
- [diagnosis-source-v1.txt](../assets/63/63afb0c010d917792da318296dfd0708096bf29f5a959bfd811c39e046fe1359.txt) — [versions/epsilon/art/previews/round-50-charlie-east-turn-join/diagnosis-source-v1.txt](../../versions/epsilon/art/previews/round-50-charlie-east-turn-join/diagnosis-source-v1.txt)
- [diagnosis-source-v2.gd](../assets/37/37286cead7d7b51175e41ec514f576ade4261e868c744167db3fd2d9339dd77e.gd) — [versions/epsilon/art/previews/round-50-charlie-east-turn-join/diagnosis-source-v2.gd](../../versions/epsilon/art/previews/round-50-charlie-east-turn-join/diagnosis-source-v2.gd)
- [diagnosis-source-v2.json](../assets/2a/2a22961ab48378d2565f397533d7b68e4a1c3928d7333400b6ffb005ccb8c9dd.json) — [versions/epsilon/art/previews/round-50-charlie-east-turn-join/diagnosis-source-v2.json](../../versions/epsilon/art/previews/round-50-charlie-east-turn-join/diagnosis-source-v2.json)
- [diagnosis-source-v2.txt](../assets/2c/2c10df10fed561b8bd8fb7b4a4d1265a4c0e3c2861241de4297aa7126e4d0d89.txt) — [versions/epsilon/art/previews/round-50-charlie-east-turn-join/diagnosis-source-v2.txt](../../versions/epsilon/art/previews/round-50-charlie-east-turn-join/diagnosis-source-v2.txt)
- [diagnosis-strip-v1.gd](../assets/94/949a6d8ff6c780c7645adab76db9e5a17740d6bc4fb3c5597587ef759948675b.gd) — [versions/epsilon/art/previews/round-50-charlie-east-turn-join/diagnosis-strip-v1.gd](../../versions/epsilon/art/previews/round-50-charlie-east-turn-join/diagnosis-strip-v1.gd)
- [diagnosis-strip-v1.json](../assets/3c/3c85b379b194e2e36ddcce4f7608d42b6f00805d970c327ea722b2019ce04814.json) — [versions/epsilon/art/previews/round-50-charlie-east-turn-join/diagnosis-strip-v1.json](../../versions/epsilon/art/previews/round-50-charlie-east-turn-join/diagnosis-strip-v1.json)
- [diagnosis-strip-v1.txt](../assets/b2/b2722c9d6226c9bffcfd79a0b4008627b159fb44413b3be85d5a73862d7d37f3.txt) — [versions/epsilon/art/previews/round-50-charlie-east-turn-join/diagnosis-strip-v1.txt](../../versions/epsilon/art/previews/round-50-charlie-east-turn-join/diagnosis-strip-v1.txt)
- [diagnosis-strip-v2.gd](../assets/cb/cb80ba6a44ed410e5de82110c49de2e2ac61a05edd201a4fc3b9c34956dda18f.gd) — [versions/epsilon/art/previews/round-50-charlie-east-turn-join/diagnosis-strip-v2.gd](../../versions/epsilon/art/previews/round-50-charlie-east-turn-join/diagnosis-strip-v2.gd)
- [diagnosis-strip-v2.json](../assets/60/60dd00126729dbd52e2f9150e6b55caed29a004aaebe4c38513cc123a3db4068.json) — [versions/epsilon/art/previews/round-50-charlie-east-turn-join/diagnosis-strip-v2.json](../../versions/epsilon/art/previews/round-50-charlie-east-turn-join/diagnosis-strip-v2.json)
- [diagnosis-strip-v2.txt](../assets/8e/8efbfbe073d6150c4b2e7ff4fcc81215b206c2bc8da7035399ae9e92e9727ff7.txt) — [versions/epsilon/art/previews/round-50-charlie-east-turn-join/diagnosis-strip-v2.txt](../../versions/epsilon/art/previews/round-50-charlie-east-turn-join/diagnosis-strip-v2.txt)
- [diagnosis-summary-v1.json](../assets/7e/7ede5ee33f505c8c58323d85ca982ed2333368753c9506ca53b07d971699c5da.json) — [versions/epsilon/art/previews/round-50-charlie-east-turn-join/diagnosis-summary-v1.json](../../versions/epsilon/art/previews/round-50-charlie-east-turn-join/diagnosis-summary-v1.json)
- [east-turn-join-v2.json](../assets/bb/bbf1500454ba661cdcb1002acce12679b321df4aa0cd901d359f57f2e31324a9.json) — [versions/epsilon/art/previews/round-50-charlie-east-turn-join/east-turn-join-v2.json](../../versions/epsilon/art/previews/round-50-charlie-east-turn-join/east-turn-join-v2.json)
- [test_arena_motion_path.txt](../assets/4a/4a4b1c48fc9a0a826626de000e133b709c1cca00c5a70ed88a353f9d90e6a2bc.txt) — [versions/epsilon/art/previews/round-50-charlie-east-turn-join/engine-checks-v1/test_arena_motion_path.txt](../../versions/epsilon/art/previews/round-50-charlie-east-turn-join/engine-checks-v1/test_arena_motion_path.txt)
- [test_arena_motion_review.txt](../assets/92/92338c5efe68be147a3128e4efee986012d551cb3883d9d369002341b7e0598f.txt) — [versions/epsilon/art/previews/round-50-charlie-east-turn-join/engine-checks-v1/test_arena_motion_review.txt](../../versions/epsilon/art/previews/round-50-charlie-east-turn-join/engine-checks-v1/test_arena_motion_review.txt)
- [test_arena_review.txt](../assets/37/372237247231dcc605db1eba743eb5b74147d30391060d513375d3c98ac28348.txt) — [versions/epsilon/art/previews/round-50-charlie-east-turn-join/engine-checks-v1/test_arena_review.txt](../../versions/epsilon/art/previews/round-50-charlie-east-turn-join/engine-checks-v1/test_arena_review.txt)
- [test_arena_review_v2.txt](../assets/57/570000937fdf3d33ed224945683207d43afa7675d5d0307ef62f2be0e4ef7e03.txt) — [versions/epsilon/art/previews/round-50-charlie-east-turn-join/engine-checks-v1/test_arena_review_v2.txt](../../versions/epsilon/art/previews/round-50-charlie-east-turn-join/engine-checks-v1/test_arena_review_v2.txt)
- [test_arena_review_v3.txt](../assets/c5/c5b525a599d514d25dec606f4e962b7a14d511e974d6d6259ff436e60c900ec1.txt) — [versions/epsilon/art/previews/round-50-charlie-east-turn-join/engine-checks-v1/test_arena_review_v3.txt](../../versions/epsilon/art/previews/round-50-charlie-east-turn-join/engine-checks-v1/test_arena_review_v3.txt)
- [test_arena_review_v4.txt](../assets/1b/1baba99724ea33216f72409c9a7269ddd444db861b5b9a8b221fd39e586535df.txt) — [versions/epsilon/art/previews/round-50-charlie-east-turn-join/engine-checks-v1/test_arena_review_v4.txt](../../versions/epsilon/art/previews/round-50-charlie-east-turn-join/engine-checks-v1/test_arena_review_v4.txt)
- [test_coordinated_head.txt](../assets/64/64c8c6197d435f5e02cc536f5d18d5221ec9f0632304b13ba35fc85f76a07640.txt) — [versions/epsilon/art/previews/round-50-charlie-east-turn-join/engine-checks-v1/test_coordinated_head.txt](../../versions/epsilon/art/previews/round-50-charlie-east-turn-join/engine-checks-v1/test_coordinated_head.txt)
- [test_coordination.txt](../assets/49/4937b7300568cae483734a0594d348598b761a7d4b9ece0b35610d3980a95351.txt) — [versions/epsilon/art/previews/round-50-charlie-east-turn-join/engine-checks-v1/test_coordination.txt](../../versions/epsilon/art/previews/round-50-charlie-east-turn-join/engine-checks-v1/test_coordination.txt)
- [test_directional_review.txt](../assets/fc/fc91edec4eb6cb82bfae3067291629316de86322b49a341a07f0f8f4f1d73d11.txt) — [versions/epsilon/art/previews/round-50-charlie-east-turn-join/engine-checks-v1/test_directional_review.txt](../../versions/epsilon/art/previews/round-50-charlie-east-turn-join/engine-checks-v1/test_directional_review.txt)
- [test_food_library.txt](../assets/aa/aa686000957fb50c992f99de07f9268a87a94b9b46e761bc4c50c3ea651acbc9.txt) — [versions/epsilon/art/previews/round-50-charlie-east-turn-join/engine-checks-v1/test_food_library.txt](../../versions/epsilon/art/previews/round-50-charlie-east-turn-join/engine-checks-v1/test_food_library.txt)
- [test_neck_shoulder.txt](../assets/fe/fe84ee403f6065879ee2197f61f5d5a743eeb324c910fc1e6aa1371703c96ca2.txt) — [versions/epsilon/art/previews/round-50-charlie-east-turn-join/engine-checks-v1/test_neck_shoulder.txt](../../versions/epsilon/art/previews/round-50-charlie-east-turn-join/engine-checks-v1/test_neck_shoulder.txt)
- [test_reference_scene.txt](../assets/a3/a3ed8b4b8e5063c1996d2f8f13c108415a481eaa1212becf964b26a0d61a2d70.txt) — [versions/epsilon/art/previews/round-50-charlie-east-turn-join/engine-checks-v1/test_reference_scene.txt](../../versions/epsilon/art/previews/round-50-charlie-east-turn-join/engine-checks-v1/test_reference_scene.txt)
- [test_snake_approved_head.txt](../assets/88/88004bef8d44bd5f5b8124ddfd2c880df074fd1834f9b32b65242adb41682fe7.txt) — [versions/epsilon/art/previews/round-50-charlie-east-turn-join/engine-checks-v1/test_snake_approved_head.txt](../../versions/epsilon/art/previews/round-50-charlie-east-turn-join/engine-checks-v1/test_snake_approved_head.txt)
- [test_snake_motion_path.txt](../assets/33/3337439543a22d4969abe512d17abda53a1bdf7d0e48aa09be7d3cbfd5d72915.txt) — [versions/epsilon/art/previews/round-50-charlie-east-turn-join/engine-checks-v1/test_snake_motion_path.txt](../../versions/epsilon/art/previews/round-50-charlie-east-turn-join/engine-checks-v1/test_snake_motion_path.txt)
- [test_snake_rig.txt](../assets/26/266c7b01a311d9bf2ee1e3b799a16b610c1aab1094210655e5679fc1f0137a66.txt) — [versions/epsilon/art/previews/round-50-charlie-east-turn-join/engine-checks-v1/test_snake_rig.txt](../../versions/epsilon/art/previews/round-50-charlie-east-turn-join/engine-checks-v1/test_snake_rig.txt)
- [test_snake_skin_cloth.txt](../assets/c0/c089372e9ed04ff7b9e1efa5503abf17160153d79faf9d6b8ce49bc986b61853.txt) — [versions/epsilon/art/previews/round-50-charlie-east-turn-join/engine-checks-v1/test_snake_skin_cloth.txt](../../versions/epsilon/art/previews/round-50-charlie-east-turn-join/engine-checks-v1/test_snake_skin_cloth.txt)
- [test_sprite_lab.txt](../assets/1c/1cdcf988ca66a10338d6ec81f1e0a54048086073a021ebda1cf22fec7050c89f.txt) — [versions/epsilon/art/previews/round-50-charlie-east-turn-join/engine-checks-v1/test_sprite_lab.txt](../../versions/epsilon/art/previews/round-50-charlie-east-turn-join/engine-checks-v1/test_sprite_lab.txt)
- [test_web_review.txt](../assets/e0/e041014c85844d8cd30ffe0f2ed3d529d1b11b503c89fab467a372b75fae6d45.txt) — [versions/epsilon/art/previews/round-50-charlie-east-turn-join/engine-checks-v1/test_web_review.txt](../../versions/epsilon/art/previews/round-50-charlie-east-turn-join/engine-checks-v1/test_web_review.txt)
- [frame-archive-v2.json](../assets/c0/c0664b09fec6a20ce17cde0e836e0ff90ebeafb1f1a9697b1341facb0ab0d1de.json) — [versions/epsilon/art/previews/round-50-charlie-east-turn-join/frame-archive-v2.json](../../versions/epsilon/art/previews/round-50-charlie-east-turn-join/frame-archive-v2.json)
- [interactive-v2.txt](../assets/9a/9a0099e63bbca1772590c04e09d180f3cc4c0c66ffbb7a987555b3985611bc5c.txt) — [versions/epsilon/art/previews/round-50-charlie-east-turn-join/interactive-v2.txt](../../versions/epsilon/art/previews/round-50-charlie-east-turn-join/interactive-v2.txt)
- [native-frames-v2.zip](../assets/20/208c538aad4f895e973e5aa88c06de62b62bc29d76d4ca7a00f839bb159e5b8f.zip) — [versions/epsilon/art/previews/round-50-charlie-east-turn-join/native-frames-v2.zip](../../versions/epsilon/art/previews/round-50-charlie-east-turn-join/native-frames-v2.zip)
- [preservation-v2.json](../assets/58/582841340f17ec1cce0ac99e1f16060a2efeabec29f49da630fa860d7348a4d4.json) — [versions/epsilon/art/previews/round-50-charlie-east-turn-join/preservation-v2.json](../../versions/epsilon/art/previews/round-50-charlie-east-turn-join/preservation-v2.json)
- [review-baseline-head_led_rig.gd](../assets/c3/c3afed09af7fd3eae6eaca17d6242b55f90fed84666f0b6bd02883ba6d9efa8b.gd) — [versions/epsilon/art/previews/round-50-charlie-east-turn-join/review-baseline-head_led_rig.gd](../../versions/epsilon/art/previews/round-50-charlie-east-turn-join/review-baseline-head_led_rig.gd)
- [review-capture-failed-v1.gd](../assets/e2/e23c86548e0f3379e32f202e3394b70ea933a5836986971d96284e136c91d45a.gd) — [versions/epsilon/art/previews/round-50-charlie-east-turn-join/review-capture-failed-v1.gd](../../versions/epsilon/art/previews/round-50-charlie-east-turn-join/review-capture-failed-v1.gd)
- [review-checks-v1.json](../assets/66/66de6a37a15d38fc0d30eacc6cdda11a41b5ed4cb883c0b2c0365d2220ebc0a4.json) — [versions/epsilon/art/previews/round-50-charlie-east-turn-join/review-checks-v1.json](../../versions/epsilon/art/previews/round-50-charlie-east-turn-join/review-checks-v1.json)
- [review-feature-mask-v1.gdshader](../assets/f0/f04bab781b1aba9caf06b269857b224dd862f966b381dfcaab621c3820a258bd.gdshader) — [versions/epsilon/art/previews/round-50-charlie-east-turn-join/review-feature-mask-v1.gdshader](../../versions/epsilon/art/previews/round-50-charlie-east-turn-join/review-feature-mask-v1.gdshader)
- [review-green-mask-v2.gdshader](../assets/cb/cba0089b34f71d4112c38b20a649742305cc62612c0e5387a1fbdebd6fda43e7.gdshader) — [versions/epsilon/art/previews/round-50-charlie-east-turn-join/review-green-mask-v2.gdshader](../../versions/epsilon/art/previews/round-50-charlie-east-turn-join/review-green-mask-v2.gdshader)
- [review-head-pair-metrics-v1.gd](../assets/09/09b2935708936c0513ba0219dae08bd1e955b4c9fe5cae517ba3b9e427facb9d.gd) — [versions/epsilon/art/previews/round-50-charlie-east-turn-join/review-head-pair-metrics-v1.gd](../../versions/epsilon/art/previews/round-50-charlie-east-turn-join/review-head-pair-metrics-v1.gd)
- [review-head-pair-metrics-v1.json](../assets/45/4503e4dfacfac0cba9a72f046a0d58b2a1944210c1bad9b20ed8c1e43766a8f6.json) — [versions/epsilon/art/previews/round-50-charlie-east-turn-join/review-head-pair-metrics-v1.json](../../versions/epsilon/art/previews/round-50-charlie-east-turn-join/review-head-pair-metrics-v1.json)
- [review-head-pair-metrics-v1.txt](../assets/c2/c22709c9de53abdfff26c0152bf000ebbbd9cba9e31d77c1c2050431d87d0a52.txt) — [versions/epsilon/art/previews/round-50-charlie-east-turn-join/review-head-pair-metrics-v1.txt](../../versions/epsilon/art/previews/round-50-charlie-east-turn-join/review-head-pair-metrics-v1.txt)
- [review-head-pair-metrics-v2.gd](../assets/9e/9eadeda89bcd5290366917c15f734218d4907902d847cce0ef38d50d8f2f0db7.gd) — [versions/epsilon/art/previews/round-50-charlie-east-turn-join/review-head-pair-metrics-v2.gd](../../versions/epsilon/art/previews/round-50-charlie-east-turn-join/review-head-pair-metrics-v2.gd)
- [review-head-pair-metrics-v2.json](../assets/cb/cb1a1cf24e52987478c7538ebea4e08f95298376ae1cde9885c065badb811719.json) — [versions/epsilon/art/previews/round-50-charlie-east-turn-join/review-head-pair-metrics-v2.json](../../versions/epsilon/art/previews/round-50-charlie-east-turn-join/review-head-pair-metrics-v2.json)
- [review-head-pair-metrics-v2.txt](../assets/c0/c06ae3231d3de33cc017248541a69b3a7b76788ade2c60aada4433a8ca78e15d.txt) — [versions/epsilon/art/previews/round-50-charlie-east-turn-join/review-head-pair-metrics-v2.txt](../../versions/epsilon/art/previews/round-50-charlie-east-turn-join/review-head-pair-metrics-v2.txt)
- [review-native-run-v1.txt](../assets/f8/f8d2335a62da7671120c31df9e107881bfc9c42887d485e3f1548bf4fa97e09e.txt) — [versions/epsilon/art/previews/round-50-charlie-east-turn-join/review-native-run-v1.txt](../../versions/epsilon/art/previews/round-50-charlie-east-turn-join/review-native-run-v1.txt)
- [review-native-run-v2.txt](../assets/d3/d3034f8a331dfb8f002ef8893d42668ccc37f370e761880e76e5c83f150f5520.txt) — [versions/epsilon/art/previews/round-50-charlie-east-turn-join/review-native-run-v2.txt](../../versions/epsilon/art/previews/round-50-charlie-east-turn-join/review-native-run-v2.txt)
- [review-native-v2.json](../assets/5f/5f7719b2aa32ac9f65f8cc76a3f5560808497d412c543e90b6f100b95912a0f9.json) — [versions/epsilon/art/previews/round-50-charlie-east-turn-join/review-native-v2.json](../../versions/epsilon/art/previews/round-50-charlie-east-turn-join/review-native-v2.json)
- [review-run-v1.txt](../assets/d9/d92f91a6ecd42498194547060001fd1beaa8c00d3c747a8ddf20f11f532dff25.txt) — [versions/epsilon/art/previews/round-50-charlie-east-turn-join/review-run-v1.txt](../../versions/epsilon/art/previews/round-50-charlie-east-turn-join/review-run-v1.txt)
- [review-visual-v2.json](../assets/11/11f0f356d7a572b692bef43b8d4c614768269f7599b4d334c01b37f55ca8aefb.json) — [versions/epsilon/art/previews/round-50-charlie-east-turn-join/review-visual-v2.json](../../versions/epsilon/art/previews/round-50-charlie-east-turn-join/review-visual-v2.json)
- [suites-v1.txt](../assets/9a/9a4e98f4b41889926d81d6aaaa6298ed6888a96cbf343062b6a6abcb5219f55b.txt) — [versions/epsilon/art/previews/round-50-charlie-east-turn-join/suites-v1.txt](../../versions/epsilon/art/previews/round-50-charlie-east-turn-join/suites-v1.txt)
- [user-reference-provenance-v1.json](../assets/98/9889690a8a3dc468eec6e273f0f31e8b738a8d97f03280fa0ad5962502d30c3d.json) — [versions/epsilon/art/previews/round-50-charlie-east-turn-join/user-reference-provenance-v1.json](../../versions/epsilon/art/previews/round-50-charlie-east-turn-join/user-reference-provenance-v1.json)
- [head_led_palette.gdshader](../assets/68/6818df405accc6ca6510a3d827527e298baca0f7ace0e40dcbacf2d7a5fc4dfb.gdshader) — [versions/epsilon/presentation/charlie2d/head_led_palette.gdshader](../../versions/epsilon/presentation/charlie2d/head_led_palette.gdshader)
- [head_led_rig.gd](../assets/e4/e4314fa2979ed89dbfeaf37b13365d4af7dd464fc3b58972a008c505e9774077.gd) — [versions/epsilon/presentation/charlie2d/head_led_rig.gd](../../versions/epsilon/presentation/charlie2d/head_led_rig.gd)
- [head_led_view_finish.gd](../assets/25/251ed5f34d2bc3f126a7142654313dcdedec8ffbfc23c376bfefd3d57090fdaf.gd) — [versions/epsilon/presentation/charlie2d/head_led_view_finish.gd](../../versions/epsilon/presentation/charlie2d/head_led_view_finish.gd)
- [capture_east_turn_join.gd](../assets/9a/9acfbef01db07aa94c97b0d684a7e781adebb5a289c7b3e3ea9361d45800edfd.gd) — [versions/epsilon/tests/capture_east_turn_join.gd](../../versions/epsilon/tests/capture_east_turn_join.gd)
- [test_east_turn_join.gd](../assets/89/893326a3311635e8696e1660df0591dc8546f057f1228b55e1b601bf4399daf6.gd) — [versions/epsilon/tests/test_east_turn_join.gd](../../versions/epsilon/tests/test_east_turn_join.gd)
- [charlie_east_turn_join_archive.py](../assets/24/242e8983cc2b0a6b1e23169e76915459055e8ab4488e73707a11bed0bd77b49e.py) — [versions/epsilon/tools/charlie_east_turn_join_archive.py](../../versions/epsilon/tools/charlie_east_turn_join_archive.py)

## Related documentation

- [Exact reported head transition, before/after](../../versions/epsilon/art/previews/round-50-charlie-east-turn-join/review-east-negative-threshold-3x-v2.png)
- [Both return-to-East turns in motion](../../versions/epsilon/art/previews/round-50-charlie-east-turn-join/east-turn-join-v2.mp4)
- [Source diagnosis and provenance](../../versions/epsilon/art/previews/round-50-charlie-east-turn-join/diagnosis-summary-v1.json)
- [Controls,evidence and limits](../../versions/epsilon/art/previews/round-50-charlie-east-turn-join/README.md)

## Archive record

167 source files, 144 distinct file contents. [Entry metadata](../entries/r24-17-charlie-east-turn-join-v1.json) · [Snapshot hashes and provenance](../index.json)
