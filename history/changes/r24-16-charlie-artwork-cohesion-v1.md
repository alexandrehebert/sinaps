# Charlie gameplay-art body proportions, rounded scales and stronger subtle motion

[Main changelog](../../CHANGELOG.md) · [History guide](../README.md) · [Previous change](r24-15-charlie-grounded-neck-v1.md) · [Next change](r24-17-charlie-east-turn-join-v1.md)

Thicken the body at unchanged head scale, reuse the actual gameplay-board scale paint, soften the rear-skull join and increase deterministic texture/body wobble.

Status: review pending. Change date: 2026-11-29.

Files first archived on 2026-11-29. This page displays immutable snapshots; source links open working files.

## What changed

Alexandre identified that the prototype body was thinner than the same original artwork's in-game snake, making the head appear oversized, over-elevated and disconnected. Normal body diameter increases22.5→26px at unchanged48px head width and6px/32px local head rise. The gameplay reference is compared1:1 at similar head size; the source body measures approximately25px. No bandana, head rotation, rigid neck or gameplay path change is introduced. Two independent agents owned texture/motion and geometry/native review; the coordinator integrated runtime/head material, docs, archival and delivery.

The first thicker-body trial still showed broad stripes from the retained profile strip. Final v2 instead crops the original gameplay-board body at(1290,419,48,28), samples green rows4.5–23.5 and cream25.5–27.5, and repeats over48px. This retains the source rounded diamond pattern without painting new artwork. A private head-led skin shader preserves previous renderer materials. A green-only body-pigment feather at the rear skull softens the join while preserving original alpha, amber eyes, cream jaw and dark ink. Original source artwork remains byte-identical.

The deterministic body/tail wave increases to0.55px plus0.20tailpx with0.7%width variation; measured maximum0.723px. The tip and final24px beneath the skull remain anchored. Body green pigment shifts are bounded0.50sourcepx longitudinal/0.30crosswise; crown elasticity rises0.35→0.60sourcepx times its bounded turn/wave envelope. All phases derive from travelled distance, with exact pause/seek and no wall-clockTIME. Ground timing, yaw correction, local lift and adaptive tail contract remain intact.

Final native before/after uses an exact frozen previous-round runtime. Eight-second768×384/24fps movie shows previous left/current right, native above/4× below through double-left and tight-S routes. Independent geometry passes7,685,533assertions/7,566poses/3,134,424triangles with zero projected and ground folds and exact ground/attachment/tip/effectiveheight errors. Native final v2 covers32headings,ninebends,fullUI,exactpause/sourcehashes,zeroalphaerrors and8,671GPU-classifiedprotectedfacepixels with zero differences. Screenshot-RGB and CPU-alignment diagnostics initially misclassified semi-transparent pixels; retained GPU-mask probes establish source-feature protection without waiving those pixels.

Pure motion checks pass105,516assertions; all18requiredEpsilon suites pass after final integration.72protected artwork/path/height/tail/shared-material states match the starting baseline. H264duration/dimensions/decodedproof and all384sourcePNGCRC/SHA checks pass. Native macOSGodot4.6.3Compatibility/M1Pro workshop process88887 and clean startup were observed. Earlier strip trial, tile studies, component diagnostic failures and all media are retained separately from final evidence. An independent native texture-only probe changes851pigmentpixels while vertices remain identical and alpha unchanged.

Final artistic approval remains open. The head still reads darker/finer in some yaw views; the rear feather improves rather than perfectly eliminates that stylistic difference. The48px body tile repeats visibly at enlargement. Exact all-angle likeness, production material flow, original tail-tip paint, collision/feeding clearance, arena lighting and Web/phone acceptance remain separate. No commit,push,deployment or external messages were performed.

## Verification

PASS:7,685,533geometryassertions/7,566poses/3,134,424triangles with zero folds and exact attachment/ground errors;105,516motionassertions;8671GPUprotectedfacepixels and alpha unchanged;851texture-onlypixelchanges with fixed geometry;32headings/ninebends/pause/sourcehashes;18requiredsuites;72protectedstates;H264decodedproof and384frameCRC/SHAchecks. Native macOS workshop process88887 and clean log verified. History/scopedfactoryPASS:130pages,4650immutablefiles,all150changedmaintainedstates covered. Final artistic approval, someyawhead/bodypigmentdifference,48pxrepeat,collision/feeding and Web/phone acceptance remain open.

```sh
python3 tools/factory.py start charlie-artwork-cohesion-v1 --scope (declared runtime/tests/tools/media/docs/history paths)
epsilon/tools/godot.sh --headless --path epsilon --script res://tests/test_artwork_cohesion.gd -- --revision=v1
epsilon/tools/godot.sh --path epsilon --script res://tests/capture_artwork_cohesion.gd -- --revision=v2
epsilon/tools/godot.sh --headless --path epsilon --script res://art/previews/round-49-charlie-artwork-cohesion/motion-check-v5.gd
GPU source-predicate feature mask probes retained in review-feature-probe-*
Native frozen-geometry texture probe: review-texture-only-v1.gd/json
SINAPS_CHECK_REPORT_DIR=epsilon/art/previews/round-49-charlie-artwork-cohesion/engine-checks-v2 epsilon/tools/check_godot.sh
swift -module-cache-path /tmp/sinaps-2d-swift-cache epsilon/tools/encode_coordination_video.swift /tmp/sinaps-artwork-cohesion-v2 epsilon/art/previews/round-49-charlie-artwork-cohesion/artwork-cohesion-v2.mp4 24
python3 epsilon/tools/charlie_artwork_cohesion_archive.py v1; python3 epsilon/tools/charlie_artwork_cohesion_archive.py v2
SHA256comparison72protectedstates to originalfactorybaseline
epsilon/tools/launchers/Launch-charlie-2d.command; clean log and process88887 verified
python3 history/tools/history.py build
python3 tools/factory.py verify --session charlie-artwork-cohesion-v1
```

## Videos

### artwork-cohesion-v2.mp4

<video controls preload="metadata" src="../assets/99/99b75e8a2be6c452633e5eaddd30ba378cc50b7c4c19f9d40742f64ae28460cc.mp4" poster="../assets/cc/cc1e9e8e873facf9fcc8f9e0a05f9768899269c11a9f7ffef4a6944b80a64224.png"></video>

[Open video](../assets/99/99b75e8a2be6c452633e5eaddd30ba378cc50b7c4c19f9d40742f64ae28460cc.mp4)

Live source: [versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/artwork-cohesion-v2.mp4](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/artwork-cohesion-v2.mp4)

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

### artwork-cohesion-v2.proof.png

![artwork-cohesion-v2.proof.png](../assets/cc/cc1e9e8e873facf9fcc8f9e0a05f9768899269c11a9f7ffef4a6944b80a64224.png)

Live source: [versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/artwork-cohesion-v2.proof.png](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/artwork-cohesion-v2.proof.png)

### motion-tile-horizontal-v1.png

![motion-tile-horizontal-v1.png](../assets/27/27f2b1ceaa946539aeeec1d8cff1ec7cd416a91126de2c5c9eb4a8a8e4f01db3.png)

Live source: [versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/motion-tile-horizontal-v1.png](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/motion-tile-horizontal-v1.png)

### motion-tile-study-v1.png

![motion-tile-study-v1.png](../assets/70/70778efe24575717ff564f29805de573f6695b284fdeeb95666d27ecb5b0e7dd.png)

Live source: [versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/motion-tile-study-v1.png](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/motion-tile-study-v1.png)

### motion-tile-vertical-v1.png

![motion-tile-vertical-v1.png](../assets/12/12080ba6f6e5d71c83fa49206531c09bdb525646e67ddcd183810e94d91fe17e.png)

Live source: [versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/motion-tile-vertical-v1.png](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/motion-tile-vertical-v1.png)

### review-before-after-detail-4x-v1.png

![review-before-after-detail-4x-v1.png](../assets/80/80734f82930eac70879d6225339e02d9abf803ce75f755326f365a78208a2182.png)

Live source: [versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/review-before-after-detail-4x-v1.png](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/review-before-after-detail-4x-v1.png)

### review-before-after-detail-4x-v2.png

![review-before-after-detail-4x-v2.png](../assets/a6/a65a99ff8bf6683748c7f8b2dc981bc6dd1802ec7dfc606a66293c5a815b4c09.png)

Live source: [versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/review-before-after-detail-4x-v2.png](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/review-before-after-detail-4x-v2.png)

### review-directions-v1.png

![review-directions-v1.png](../assets/fb/fbb54967c855f85765bdcbde383257a128eb902cda642eb39be59624349dc9f0.png)

Live source: [versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/review-directions-v1.png](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/review-directions-v1.png)

### review-directions-v2.png

![review-directions-v2.png](../assets/9d/9d0ac6d3cd9289a2791716e13029521019fbb6c6c90b5a9cd0741cf6f91cb2b6.png)

Live source: [versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/review-directions-v2.png](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/review-directions-v2.png)

### review-height-10-diagonal-v1.png

![review-height-10-diagonal-v1.png](../assets/0f/0ffb7a0352c117a92a2781857c7ae25bc266ec6c9e8499870821803bc694beb4.png)

Live source: [versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/review-height-10-diagonal-v1.png](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/review-height-10-diagonal-v1.png)

### review-height-10-diagonal-v2.png

![review-height-10-diagonal-v2.png](../assets/a6/a68f9106080a7e024e945b297129f1c8c96247151a8e7e1ff012fc5500f7812d.png)

Live source: [versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/review-height-10-diagonal-v2.png](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/review-height-10-diagonal-v2.png)

### review-height-10-east-v1.png

![review-height-10-east-v1.png](../assets/1c/1c54aec093bf994d4e5350a5edc31adf32a78445dd0255b834517fe2ad187416.png)

Live source: [versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/review-height-10-east-v1.png](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/review-height-10-east-v1.png)

### review-height-10-east-v2.png

![review-height-10-east-v2.png](../assets/81/81f306ce00e4c367ba0012c190e5c300de77b3d312475e4dfc408e7baff2ad05.png)

Live source: [versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/review-height-10-east-v2.png](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/review-height-10-east-v2.png)

### review-height-12-diagonal-v1.png

![review-height-12-diagonal-v1.png](../assets/8f/8ff1ef0791ee5abaff9e60979133e8f885b23b2a30782002f5e2891f3dd33cc4.png)

Live source: [versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/review-height-12-diagonal-v1.png](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/review-height-12-diagonal-v1.png)

### review-height-12-diagonal-v2.png

![review-height-12-diagonal-v2.png](../assets/75/75feddc9b66259991e81078cfd16aed7868f4879425326bbf8585ab9e8aa8104.png)

Live source: [versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/review-height-12-diagonal-v2.png](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/review-height-12-diagonal-v2.png)

### review-height-12-east-v1.png

![review-height-12-east-v1.png](../assets/f4/f4b0317d09d994945847a4b46f45e0f17ccee8c41418094e9bf777c1e880b1cb.png)

Live source: [versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/review-height-12-east-v1.png](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/review-height-12-east-v1.png)

### review-height-12-east-v2.png

![review-height-12-east-v2.png](../assets/9e/9e96fd091c25b3c3aabfee5d17e67e1b49dc1c62c436c53c9afcc19f23f8c3d1.png)

Live source: [versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/review-height-12-east-v2.png](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/review-height-12-east-v2.png)

### review-height-6-diagonal-v1.png

![review-height-6-diagonal-v1.png](../assets/e5/e5df09419b373d9bccaaadba317de07e128cb46b9553aef8342e782ea57cc787.png)

Live source: [versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/review-height-6-diagonal-v1.png](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/review-height-6-diagonal-v1.png)

### review-height-6-diagonal-v2.png

![review-height-6-diagonal-v2.png](../assets/72/72a5558d35c05b98de161930eede7132eedb1e7a4419b410382369f2154c7c94.png)

Live source: [versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/review-height-6-diagonal-v2.png](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/review-height-6-diagonal-v2.png)

### review-height-6-east-v1.png

![review-height-6-east-v1.png](../assets/06/06f96b7dd4be67ea01c6214d81835beb5fba9997c86da21b669db566120980dd.png)

Live source: [versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/review-height-6-east-v1.png](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/review-height-6-east-v1.png)

### review-height-6-east-v2.png

![review-height-6-east-v2.png](../assets/a6/a68f9fc8d72a9d958249338a614a181d7e5b0eb8262c9d4aa123a6c03deb75f5.png)

Live source: [versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/review-height-6-east-v2.png](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/review-height-6-east-v2.png)

### review-height-comparison-v1.png

![review-height-comparison-v1.png](../assets/f1/f17fd6dfe0c600cbeaff3dcbeafac03423ed4a246ec840705518c0f36ee74f59.png)

Live source: [versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/review-height-comparison-v1.png](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/review-height-comparison-v1.png)

### review-height-comparison-v2.png

![review-height-comparison-v2.png](../assets/a6/a6ea986295017c43734ecb80e772d0fa716c46f51b04480eea4510d5088aa4d8.png)

Live source: [versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/review-height-comparison-v2.png](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/review-height-comparison-v2.png)

### review-height-detail-4x-v1.png

![review-height-detail-4x-v1.png](../assets/e2/e2adbbdbb8cb84bc33e8aa828e723086cbb01929f3bce82ef06d0667f784965c.png)

Live source: [versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/review-height-detail-4x-v1.png](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/review-height-detail-4x-v1.png)

### review-height-detail-4x-v2.png

![review-height-detail-4x-v2.png](../assets/85/857424d5f331e9f3401d521066fc88f5dbe7b1f1fb9eabab1aa32bca71155f2b.png)

Live source: [versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/review-height-detail-4x-v2.png](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/review-height-detail-4x-v2.png)

### review-original-reference-v1.png

![review-original-reference-v1.png](../assets/6f/6f2bc1cdeab7ec872e49169cce5d2ff6b992373890759070366869b630813c76.png)

Live source: [versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/review-original-reference-v1.png](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/review-original-reference-v1.png)

### review-original-reference-v2.png

![review-original-reference-v2.png](../assets/07/076b91ae55772b31a2e38d4033ab7a89e241b1ebba02bfd20c6107af937fb391.png)

Live source: [versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/review-original-reference-v2.png](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/review-original-reference-v2.png)

### review-short-lengths-v1.png

![review-short-lengths-v1.png](../assets/6d/6d218bfcd2311cbf00862c99a5589821cda828448edbde5ee09226f3e36ffec9.png)

Live source: [versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/review-short-lengths-v1.png](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/review-short-lengths-v1.png)

### review-short-lengths-v2.png

![review-short-lengths-v2.png](../assets/18/1824e1e690ca8951d79a438aa17ba4e048d2fb07216037f0c135976f3adc51e6.png)

Live source: [versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/review-short-lengths-v2.png](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/review-short-lengths-v2.png)

### review-texture-only-detail-v1.png

![review-texture-only-detail-v1.png](../assets/0d/0de335d10311ec70f5c083c08b23f337527a71e41515c1ee68d991568e995310.png)

Live source: [versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/review-texture-only-detail-v1.png](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/review-texture-only-detail-v1.png)

### review-tight-bends-v1.png

![review-tight-bends-v1.png](../assets/e8/e882f26991a18f381befdde3909a11c4a7a5c1b9acca3553159e55b796429f1c.png)

Live source: [versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/review-tight-bends-v1.png](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/review-tight-bends-v1.png)

### review-tight-bends-v2.png

![review-tight-bends-v2.png](../assets/71/718346765d78c1c847ba4c25f19b525770c06e8863f7e699b4895c00009b559b.png)

Live source: [versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/review-tight-bends-v2.png](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/review-tight-bends-v2.png)

### review-workshop-v1.png

![review-workshop-v1.png](../assets/39/39b7c6d992a4a6d07430dfe5395f9c81ff0caf3d5aa1fea35901a6b29a490826.png)

Live source: [versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/review-workshop-v1.png](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/review-workshop-v1.png)

### review-workshop-v2.png

![review-workshop-v2.png](../assets/51/51427c41cd7e979fc0f8b30c3d6131158d0913c45199e3785f6115c99ca76070.png)

Live source: [versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/review-workshop-v2.png](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/review-workshop-v2.png)

## Sources, prompts and reports

- [ART-DIRECTION.md](../assets/b2/b20114795d089cf95302068389ecc65cd7e7317ca56aabb58e7c1201278ded2d.md.txt) — [versions/epsilon/ART-DIRECTION.md](../../versions/epsilon/ART-DIRECTION.md)
- [COORDINATION.md](../assets/3f/3f7d30d0714f20565dfff368323cb5f51425f77dc8ce84fbada8a143a6d1e09f.md.txt) — [versions/epsilon/COORDINATION.md](../../versions/epsilon/COORDINATION.md)
- [PLAN.md](../assets/1d/1dcf93598cdd81f15664e01135c2644c3e88e1194ddc7dda377e9a3082f2aaaa.md.txt) — [versions/epsilon/PLAN.md](../../versions/epsilon/PLAN.md)
- [PRODUCTION.md](../assets/62/626fa8b4520826410ffddeb1f55c96e49e1df5398463bb25e9f1a753985f41cf.md.txt) — [versions/epsilon/PRODUCTION.md](../../versions/epsilon/PRODUCTION.md)
- [README.md](../assets/1e/1e2649d74e759d85478192961c72c17dae91d7540764d63a3b5b208e52f6b413.md.txt) — [versions/epsilon/README.md](../../versions/epsilon/README.md)
- [manifest.json](../assets/67/67bc46c1502515398aa3dc4546178ce486a3d95962d657fa0a65cb73bb96b7c1.json) — [versions/epsilon/art/exports/snake-rig-v7/manifest.json](../../versions/epsilon/art/exports/snake-rig-v7/manifest.json)
- [README.md](../assets/40/40950e3ba90eff234e37f79b24ee642f4eaa83c3716e20aef383d36eef18f5d6.md.txt) — [versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/README.md](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/README.md)
- [artwork-cohesion-v2.json](../assets/29/2962ebb48926cf09c1cc148c15a81750f8b8c6df507a2048085905dad7568afd.json) — [versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/artwork-cohesion-v2.json](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/artwork-cohesion-v2.json)
- [test_arena_motion_path.txt](../assets/bd/bdc20d0d8d22284419c9383ec6f0fc74a76f61051569f4a3b798db94c1424a76.txt) — [versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/engine-checks-v1/test_arena_motion_path.txt](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/engine-checks-v1/test_arena_motion_path.txt)
- [test_arena_motion_review.txt](../assets/00/0058dc972193c0ccf0d66fd5b6f7cfdf962467c103d2468cbf1bf3e8d38a00db.txt) — [versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/engine-checks-v1/test_arena_motion_review.txt](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/engine-checks-v1/test_arena_motion_review.txt)
- [test_arena_review.txt](../assets/e2/e21941ae26639dda79f6f5c44ed690e079fb2b861033f986109cbbac0ce39f3d.txt) — [versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/engine-checks-v1/test_arena_review.txt](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/engine-checks-v1/test_arena_review.txt)
- [test_arena_review_v2.txt](../assets/df/dfaa13d85d48476d0723855cf64a9d4c415e0347e1d2e978b18eea609edfc16c.txt) — [versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/engine-checks-v1/test_arena_review_v2.txt](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/engine-checks-v1/test_arena_review_v2.txt)
- [test_arena_review_v3.txt](../assets/7f/7f38ff1e57c9001f15f28ab72c5340196425a0616476b03358acfddfa730a36b.txt) — [versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/engine-checks-v1/test_arena_review_v3.txt](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/engine-checks-v1/test_arena_review_v3.txt)
- [test_arena_review_v4.txt](../assets/fe/fed515d71d93d900bf5ebc0f4be28808d7e56593a7f32618585baff722a40b17.txt) — [versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/engine-checks-v1/test_arena_review_v4.txt](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/engine-checks-v1/test_arena_review_v4.txt)
- [test_coordinated_head.txt](../assets/a2/a232908de55a1af17f6adc8a10752ab121fc54b905594131682ded1f4692802c.txt) — [versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/engine-checks-v1/test_coordinated_head.txt](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/engine-checks-v1/test_coordinated_head.txt)
- [test_coordination.txt](../assets/8a/8aac28811089fd1c8eaa6e811058055e0b8e5885945d2e92f46edd3c7f65b059.txt) — [versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/engine-checks-v1/test_coordination.txt](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/engine-checks-v1/test_coordination.txt)
- [test_directional_review.txt](../assets/48/48a09e277410510ada44d0ecf7bda886cabb9ef62f3d15985c171b626a12a7f7.txt) — [versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/engine-checks-v1/test_directional_review.txt](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/engine-checks-v1/test_directional_review.txt)
- [test_food_library.txt](../assets/1d/1d5f7ea0ec7e01ca26d3cfd788ad9e9f003d6f18539d4257f199f2e4106166b0.txt) — [versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/engine-checks-v1/test_food_library.txt](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/engine-checks-v1/test_food_library.txt)
- [test_neck_shoulder.txt](../assets/9c/9c708fba793837250fc40fdb7c566643226efaff1664f9b20525fe614f847d28.txt) — [versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/engine-checks-v1/test_neck_shoulder.txt](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/engine-checks-v1/test_neck_shoulder.txt)
- [test_reference_scene.txt](../assets/c0/c09d0b79fc749725e5f531176fc329a42e300c418d6f6d3411ae40e6bd14fa4d.txt) — [versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/engine-checks-v1/test_reference_scene.txt](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/engine-checks-v1/test_reference_scene.txt)
- [test_snake_approved_head.txt](../assets/50/50ae6dff9407de80cb5bc8746d951ab44741cf4de169beb0630db522df478828.txt) — [versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/engine-checks-v1/test_snake_approved_head.txt](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/engine-checks-v1/test_snake_approved_head.txt)
- [test_snake_motion_path.txt](../assets/95/95e68ae68d51dc38a0a1f53d88f271c8d475e5bfca221390f08be865f92aabc4.txt) — [versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/engine-checks-v1/test_snake_motion_path.txt](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/engine-checks-v1/test_snake_motion_path.txt)
- [test_snake_rig.txt](../assets/54/54426205ddd819f78d1c31be3a6f7895069eb15a31f680acd91e73a217b50079.txt) — [versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/engine-checks-v1/test_snake_rig.txt](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/engine-checks-v1/test_snake_rig.txt)
- [test_snake_skin_cloth.txt](../assets/5b/5beb0c1c3666e0fa3a263b21e5fb64aeebfd31502c92c68d000e2d98682ac5a4.txt) — [versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/engine-checks-v1/test_snake_skin_cloth.txt](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/engine-checks-v1/test_snake_skin_cloth.txt)
- [test_sprite_lab.txt](../assets/a2/a26df3a85ea12aa7f2dcb136322d1012c3beac7d44e582ea2868d0b428a0010d.txt) — [versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/engine-checks-v1/test_sprite_lab.txt](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/engine-checks-v1/test_sprite_lab.txt)
- [test_web_review.txt](../assets/14/141e39eb242d6a852390337ce476e7638999980c13bd11ff4c7b73811724904e.txt) — [versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/engine-checks-v1/test_web_review.txt](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/engine-checks-v1/test_web_review.txt)
- [test_arena_motion_path.txt](../assets/01/015860c6d27b48bd71bdb2c5535752b6bd1229c1b522a8e605abf9d332c29611.txt) — [versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/engine-checks-v2/test_arena_motion_path.txt](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/engine-checks-v2/test_arena_motion_path.txt)
- [test_arena_motion_review.txt](../assets/b3/b3791adc32c877b8b200693d37fa8795bf50470d02b0cbb9251eac39f55b34d2.txt) — [versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/engine-checks-v2/test_arena_motion_review.txt](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/engine-checks-v2/test_arena_motion_review.txt)
- [test_arena_review.txt](../assets/f9/f981b5174a1f7d9431a43ea9b41bd63dcfae089eb4a65b32345fa15bd46f4915.txt) — [versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/engine-checks-v2/test_arena_review.txt](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/engine-checks-v2/test_arena_review.txt)
- [test_arena_review_v2.txt](../assets/57/571f057d89cfff00f2a6ec086c74871cb5a06b9cb3f1d9f46e8f5d0902f0af7e.txt) — [versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/engine-checks-v2/test_arena_review_v2.txt](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/engine-checks-v2/test_arena_review_v2.txt)
- [test_arena_review_v3.txt](../assets/09/09e3014cd7bf8601bd7ebf96ff4e1998b4eb765dd50d1780b0dd91e4f524caae.txt) — [versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/engine-checks-v2/test_arena_review_v3.txt](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/engine-checks-v2/test_arena_review_v3.txt)
- [test_arena_review_v4.txt](../assets/b8/b8d98076b15ad7cf13e78deae48c5733ca7e0180d88d2bf5b2304ae5da898ada.txt) — [versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/engine-checks-v2/test_arena_review_v4.txt](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/engine-checks-v2/test_arena_review_v4.txt)
- [test_coordinated_head.txt](../assets/b8/b875f9dacb5c706f0faab84d586ade11233377317cf400649ab0f0702b02dd04.txt) — [versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/engine-checks-v2/test_coordinated_head.txt](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/engine-checks-v2/test_coordinated_head.txt)
- [test_coordination.txt](../assets/97/972345e8cf10e27f2f8eddda1658f5689b024288a787688bfa5543cf5ff39695.txt) — [versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/engine-checks-v2/test_coordination.txt](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/engine-checks-v2/test_coordination.txt)
- [test_directional_review.txt](../assets/89/89e784923c618d80fba37f1292beea98292ff254e3dd58b6ce3d8f71acaa8547.txt) — [versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/engine-checks-v2/test_directional_review.txt](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/engine-checks-v2/test_directional_review.txt)
- [test_food_library.txt](../assets/4a/4add639778451b4d802b4fe5da67a56b126537d2ea4284281741702bb71e9031.txt) — [versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/engine-checks-v2/test_food_library.txt](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/engine-checks-v2/test_food_library.txt)
- [test_neck_shoulder.txt](../assets/73/739cfd5735dfd692904558789ea87930ed713bd1aa3cfe55f2466ffc0af5bca0.txt) — [versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/engine-checks-v2/test_neck_shoulder.txt](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/engine-checks-v2/test_neck_shoulder.txt)
- [test_reference_scene.txt](../assets/42/4282e417313cd3ab6d52878427fd8bd9cb37441c8d9669c7b468c725b665bbf1.txt) — [versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/engine-checks-v2/test_reference_scene.txt](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/engine-checks-v2/test_reference_scene.txt)
- [test_snake_approved_head.txt](../assets/d4/d461959e1f7d98dc04ea93fe7a95977377ef53230784c90b29894f65711b6d77.txt) — [versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/engine-checks-v2/test_snake_approved_head.txt](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/engine-checks-v2/test_snake_approved_head.txt)
- [test_snake_motion_path.txt](../assets/75/75456d82a59b41b4d803a0bc89389ae65d3b33ed043920eefdd1414d873f8ae2.txt) — [versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/engine-checks-v2/test_snake_motion_path.txt](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/engine-checks-v2/test_snake_motion_path.txt)
- [test_snake_rig.txt](../assets/1f/1f1c4a82ca0732795122759f07b6c2a459652d32f8ed56ac066d4f57930ea0a6.txt) — [versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/engine-checks-v2/test_snake_rig.txt](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/engine-checks-v2/test_snake_rig.txt)
- [test_snake_skin_cloth.txt](../assets/f8/f871120c854a33c86b0a6207be94f2cbf4771ac3642fbf858cef6ba6535255a9.txt) — [versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/engine-checks-v2/test_snake_skin_cloth.txt](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/engine-checks-v2/test_snake_skin_cloth.txt)
- [test_sprite_lab.txt](../assets/d4/d4102b95456a292582b0a1d671dd91c097deccf1243fed440988aff0c81622d5.txt) — [versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/engine-checks-v2/test_sprite_lab.txt](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/engine-checks-v2/test_sprite_lab.txt)
- [test_web_review.txt](../assets/f5/f5e26080f7d808510398069fd6d165e65732214a998c88a6bd4493f355ec9edc.txt) — [versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/engine-checks-v2/test_web_review.txt](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/engine-checks-v2/test_web_review.txt)
- [frame-archive-v1.json](../assets/73/736ec9e1dc1c7c46ceab48135d2269d80b0bf8dde6505fbbc5c2b1f589168421.json) — [versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/frame-archive-v1.json](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/frame-archive-v1.json)
- [frame-archive-v2.json](../assets/7d/7d36a42e48be89a14d22762c821f919ef259ac68e902d1cef62175dfe1621469.json) — [versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/frame-archive-v2.json](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/frame-archive-v2.json)
- [interactive-v2.txt](../assets/8a/8a9bb79fadca4b49bc794965ce841f897297ee85adbde2932d429fce528f997a.txt) — [versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/interactive-v2.txt](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/interactive-v2.txt)
- [motion-check-v1.gd](../assets/b4/b43650afe635cfd10aac0e344abd8fe7969230383e5335aead40ec25fe0b1c68.gd) — [versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/motion-check-v1.gd](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/motion-check-v1.gd)
- [motion-check-v1.txt](../assets/85/85b40f9012085d2a60174242e3788e910fe705892092554f22a3eec33977ae89.txt) — [versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/motion-check-v1.txt](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/motion-check-v1.txt)
- [motion-check-v2.gd](../assets/0f/0f29b3ab5bd7c1eda06289290aab53e5f3505c5051740eeb035706208235aef5.gd) — [versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/motion-check-v2.gd](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/motion-check-v2.gd)
- [motion-check-v2.txt](../assets/e3/e39386f90607433e14ef4952082f3756030ce971839dcb7e633a6ddd193f689e.txt) — [versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/motion-check-v2.txt](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/motion-check-v2.txt)
- [motion-check-v3.gd](../assets/42/42134b72bf4307a0854a8ca173d761e9bb865c26b133aa6a4991ee04c282115f.gd) — [versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/motion-check-v3.gd](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/motion-check-v3.gd)
- [motion-check-v3.json](../assets/d6/d6288762802446e5733107724be21b88b71817dca980f304b60ea8acff85531b.json) — [versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/motion-check-v3.json](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/motion-check-v3.json)
- [motion-check-v3.txt](../assets/f9/f9caaa36bf952c79d7bbf5a8b58aa3057603ffc2f8237ac34d107d11e55a5ff0.txt) — [versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/motion-check-v3.txt](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/motion-check-v3.txt)
- [motion-check-v4.gd](../assets/0b/0b3809cc5adf17cb85d9680bf4731c97f9221c81b0d90b3a4b73497becff6231.gd) — [versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/motion-check-v4.gd](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/motion-check-v4.gd)
- [motion-check-v4.json](../assets/f1/f13027202baf736b6c6ff994fa424be222d74ac8d5580311c4549b1bb3dded3d.json) — [versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/motion-check-v4.json](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/motion-check-v4.json)
- [motion-check-v4.txt](../assets/2c/2ca8cdf99283db148ff1622ff3c6f5390dc0fa792f659a915dc37e158d524307.txt) — [versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/motion-check-v4.txt](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/motion-check-v4.txt)
- [motion-check-v5.gd](../assets/f5/f59847481504ba6cc437456a1054c48de64777b04d0bcddaa8899b7530206ceb.gd) — [versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/motion-check-v5.gd](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/motion-check-v5.gd)
- [motion-check-v5.json](../assets/83/834aeae8b936cd92ce0de8e8da0eba4b1f95283c2507335e4d514cf14eeb82bb.json) — [versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/motion-check-v5.json](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/motion-check-v5.json)
- [motion-check-v5.txt](../assets/1a/1a243a8ccf1dec9cf04dc394813c0abbb5881a4754281e8aa4d43e02346cda80.txt) — [versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/motion-check-v5.txt](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/motion-check-v5.txt)
- [motion-source-rows-v1.gd](../assets/64/64d7871acc9653ff3091c3e9775122365936f3c72525cf210af8d65ae0e23d90.gd) — [versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/motion-source-rows-v1.gd](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/motion-source-rows-v1.gd)
- [motion-source-rows-v1.json](../assets/9e/9e22023ddcaad92df16dc1e7a93204ea9f088bc51b29ef5eaaa09cdb52e97baa.json) — [versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/motion-source-rows-v1.json](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/motion-source-rows-v1.json)
- [motion-tile-rows-v1.gd](../assets/e7/e753998e6ddf618f879f5b3736289c9a2d1a761a9291de4750f1453a0e744968.gd) — [versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/motion-tile-rows-v1.gd](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/motion-tile-rows-v1.gd)
- [motion-tile-rows-v1.json](../assets/df/df501f788ced34fdd641ae769c0f9c66c545861c60ba6575c453c7b2fc7bc4f8.json) — [versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/motion-tile-rows-v1.json](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/motion-tile-rows-v1.json)
- [motion-tile-rows-v1.txt](../assets/25/258f7e3717b35ccd30c6e43c17af72714483f10c3a206bf45f029d4ccd3711cf.txt) — [versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/motion-tile-rows-v1.txt](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/motion-tile-rows-v1.txt)
- [motion-tile-study-v1.gd](../assets/7a/7aa6ae2009ea4e99cc2e9a6d32d20a15ff6d2e960d3826e71b215457366888c5.gd) — [versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/motion-tile-study-v1.gd](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/motion-tile-study-v1.gd)
- [motion-tile-study-v1.txt](../assets/86/86c1f0f8c6ff8fc017c5b88df2c5ca1d19ea4a2de10d83ea103fead0f80534d8.txt) — [versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/motion-tile-study-v1.txt](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/motion-tile-study-v1.txt)
- [native-frames-v1.zip](../assets/1b/1b069b204185d527ea4c134556f706d7fde03f70a300acdbfb29db9ff6adec55.zip) — [versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/native-frames-v1.zip](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/native-frames-v1.zip)
- [native-frames-v2.zip](../assets/44/4483c1f55171c16c8ef5092a9a28b34d541b252f55cac7cb89bf42424a057a40.zip) — [versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/native-frames-v2.zip](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/native-frames-v2.zip)
- [preservation-v2.json](../assets/5a/5a6a42b13782d1db447b61821c5c3ad4aaffca8b8b039b3472fdfb2a61e5182c.json) — [versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/preservation-v2.json](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/preservation-v2.json)
- [review-baseline-head_led_heading_views.gd](../assets/56/5692433145e995df566492e854d3b06638caa0d449b432148989661fa1020486.gd) — [versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/review-baseline-head_led_heading_views.gd](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/review-baseline-head_led_heading_views.gd)
- [review-baseline-head_led_height_profile.gd](../assets/ae/aea186f6588dd8ba1f754ae1092e7ae0127b01f969ddd0f7bf5edc08145cc25e.gd) — [versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/review-baseline-head_led_height_profile.gd](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/review-baseline-head_led_height_profile.gd) · [versions/epsilon/presentation/charlie2d/head_led_height_profile.gd](../../versions/epsilon/presentation/charlie2d/head_led_height_profile.gd)
- [review-baseline-head_led_organic_motion.gd](../assets/47/470d72f09bf50ba2ad7aa0eb971c80046c428fd3e4af34ea4cf7f585e4302ca7.gd) — [versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/review-baseline-head_led_organic_motion.gd](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/review-baseline-head_led_organic_motion.gd)
- [review-baseline-head_led_palette.gd](../assets/79/794dee464e30dbb4207c9caa3e54bebeb355c75865043c75b95502b66f22f44a.gd) — [versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/review-baseline-head_led_palette.gd](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/review-baseline-head_led_palette.gd)
- [review-baseline-head_led_palette.gdshader](../assets/b3/b3129c38e1d320f0be90dcc7800419f140ff77afa50cf81655eed60c7eb3bd8f.gdshader) — [versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/review-baseline-head_led_palette.gdshader](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/review-baseline-head_led_palette.gdshader)
- [review-baseline-head_led_rig.gd](../assets/33/33010a3a8daa132a35a91ced28e665e847a9506a4368fafb6a7e8a2c6d399df1.gd) — [versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/review-baseline-head_led_rig.gd](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/review-baseline-head_led_rig.gd)
- [review-baseline-head_led_tail_profile.gd](../assets/0f/0fe6881c1fe5465e04e3f8d21abad5950493a6bcfaed716e4dff54de354fe502.gd) — [versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/review-baseline-head_led_tail_profile.gd](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/review-baseline-head_led_tail_profile.gd) · [versions/epsilon/presentation/charlie2d/head_led_tail_profile.gd](../../versions/epsilon/presentation/charlie2d/head_led_tail_profile.gd)
- [review-baseline-perspective_skin.gdshader](../assets/e5/e599ae82afe940918c6eedfdcc02af793949273a651bafb9e0307ada3da9864b.gdshader) — [versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/review-baseline-perspective_skin.gdshader](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/review-baseline-perspective_skin.gdshader)
- [review-checks-v1.json](../assets/66/66de6a37a15d38fc0d30eacc6cdda11a41b5ed4cb883c0b2c0365d2220ebc0a4.json) — [versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/review-checks-v1.json](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/review-checks-v1.json)
- [review-feature-mask-v1.gdshader](../assets/f0/f04bab781b1aba9caf06b269857b224dd862f966b381dfcaab621c3820a258bd.gdshader) — [versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/review-feature-mask-v1.gdshader](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/review-feature-mask-v1.gdshader)
- [review-feature-probe-v1.gd](../assets/04/0472713bb6785dfadd9113467437810eafc2e557c609d5087223755f49432863.gd) — [versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/review-feature-probe-v1.gd](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/review-feature-probe-v1.gd)
- [review-feature-probe-v1.json](../assets/46/4608a450b4506c75191ec21fa014a6719ca0e1e01dc26a4b6f024ae872bc12a7.json) — [versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/review-feature-probe-v1.json](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/review-feature-probe-v1.json)
- [review-feature-probe-v1.txt](../assets/b3/b3464ec431109178ea5eb37d35eeda91aa6df0ca6b1b815685b00a976bac9e5c.txt) — [versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/review-feature-probe-v1.txt](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/review-feature-probe-v1.txt)
- [review-feature-probe-v2.gd](../assets/f8/f8e796f4dc2600cf549e1798ce7b2f9b3385441d0505360b0d69f22e6c2ad216.gd) — [versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/review-feature-probe-v2.gd](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/review-feature-probe-v2.gd)
- [review-feature-probe-v2.json](../assets/5b/5b79beedf22c35695bd7d5359bc95cbcc1826d774227cb2bbe0e9382aa08ce76.json) — [versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/review-feature-probe-v2.json](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/review-feature-probe-v2.json)
- [review-feature-probe-v2.txt](../assets/cd/cd78c2d0bbbe1f8941a95f3da754c09e36a189fee895e547c4d4fce6054c8451.txt) — [versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/review-feature-probe-v2.txt](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/review-feature-probe-v2.txt)
- [review-feature-probe-v3.gd](../assets/85/85e531af39c5b42e854fae05a830f461c763123cb1b6297010d7aa8ad40123f7.gd) — [versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/review-feature-probe-v3.gd](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/review-feature-probe-v3.gd)
- [review-feature-probe-v3.json](../assets/14/14e815a153394cf02610a564540272a2c0096cbb2c2944e596731baad7ad2bef.json) — [versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/review-feature-probe-v3.json](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/review-feature-probe-v3.json)
- [review-feature-probe-v3.txt](../assets/4a/4a3f4ffce9d6c2cb26e8061100bfa2727205ee22ef8d689f9e284763b5cafa50.txt) — [versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/review-feature-probe-v3.txt](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/review-feature-probe-v3.txt)
- [review-feature-probe-v4.gd](../assets/89/898d3173cd833aa6267cc287e79b4169e61a03b4af3265ec1ff036a7264ec40e.gd) — [versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/review-feature-probe-v4.gd](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/review-feature-probe-v4.gd)
- [review-feature-probe-v4.json](../assets/da/dabd89886bd55b350b6027499ea8d7ddfe242339ad6198cf6e6182c59c7f8272.json) — [versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/review-feature-probe-v4.json](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/review-feature-probe-v4.json)
- [review-feature-probe-v4.txt](../assets/b7/b7ef759922a61810dff691e78e91686e6053bb038ba45d358096cdd5cac15add.txt) — [versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/review-feature-probe-v4.txt](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/review-feature-probe-v4.txt)
- [review-intermediate-v1-head_led_organic_motion.gd](../assets/22/22e435b5c7ba42398e0caf0ee0f1b8a1858ade173660618bc1fd20e44986f8b2.gd) — [versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/review-intermediate-v1-head_led_organic_motion.gd](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/review-intermediate-v1-head_led_organic_motion.gd) · [versions/epsilon/presentation/charlie2d/head_led_organic_motion.gd](../../versions/epsilon/presentation/charlie2d/head_led_organic_motion.gd)
- [review-intermediate-v1-head_led_palette.gdshader](../assets/51/513987b784cbe21bcc77e9ad110799ce3d85e81e383e6e0a0cc953e88fda09c3.gdshader) — [versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/review-intermediate-v1-head_led_palette.gdshader](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/review-intermediate-v1-head_led_palette.gdshader) · [versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/trial-v1-head_led_palette.gdshader](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/trial-v1-head_led_palette.gdshader)
- [review-intermediate-v1-head_led_rig.gd](../assets/28/288bfd8fbff9f61ab7d313a4107f02cb3c402196241f27d253da82d7aaef34aa.gd) — [versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/review-intermediate-v1-head_led_rig.gd](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/review-intermediate-v1-head_led_rig.gd) · [versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/trial-v1-head_led_rig.gd](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/trial-v1-head_led_rig.gd)
- [review-intermediate-v1-head_led_skin.gdshader](../assets/7b/7ba101e7a2121ee1f2c08ed4033185d9cd08b3fb12d1e10a65670fc1b819751d.gdshader) — [versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/review-intermediate-v1-head_led_skin.gdshader](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/review-intermediate-v1-head_led_skin.gdshader) · [versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/trial-v1-head_led_skin.gdshader](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/trial-v1-head_led_skin.gdshader)
- [review-native-run-v1.txt](../assets/4c/4ce4bfe20c29adf934fc19b62a4f8287a32bbcf8a725d157c8f6b5e1b01f5fa9.txt) — [versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/review-native-run-v1.txt](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/review-native-run-v1.txt)
- [review-native-run-v2.txt](../assets/74/7448532f022414affbd4d22321a5327353392471598088c33fd9011e544cf23f.txt) — [versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/review-native-run-v2.txt](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/review-native-run-v2.txt)
- [review-native-v1.json](../assets/ea/eabf3b88c438fe3c55cbaf290edaa605e409200bb050e7bba874e8efc3c661cb.json) — [versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/review-native-v1.json](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/review-native-v1.json)
- [review-native-v2.json](../assets/fb/fb94a1b40be11ab11897c33880963b77acaabdc08c0373cf22c210a6e74e204e.json) — [versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/review-native-v2.json](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/review-native-v2.json)
- [review-run-v1.txt](../assets/21/21b5655c717eca4a7214f31385b5f1eca8969957ba0b8e707cf00c1605cd72e8.txt) — [versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/review-run-v1.txt](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/review-run-v1.txt)
- [review-texture-only-v1.json](../assets/01/016a18fe210315c0d00a71cd5cfcb0b91448f4d8be4030f80c88c3e0e751668d.json) — [versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/review-texture-only-v1.json](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/review-texture-only-v1.json)
- [review-texture-only-v1.txt](../assets/bd/bd191ee7114aa95934ba5b007e07a6425257f993c1deeb34e44f3cffeccdd93e.txt) — [versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/review-texture-only-v1.txt](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/review-texture-only-v1.txt)
- [review-texture-probe-v1.gd](../assets/4c/4c23b80b11bfb3e227ff7ee4e5bf56eced90c5a118ecbc3018feeaca317c8826.gd) — [versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/review-texture-probe-v1.gd](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/review-texture-probe-v1.gd)
- [review-visual-v2.json](../assets/11/1128617728fcc50d9085c3e284167d84c88341c80bd4a624f36b3b1203056566.json) — [versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/review-visual-v2.json](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/review-visual-v2.json)
- [suites-v1.txt](../assets/61/61acc36612902553fac2d4d57668c063b90de84eaa46195939e5fd849ca5bf29.txt) — [versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/suites-v1.txt](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/suites-v1.txt)
- [suites-v2.txt](../assets/20/20fe1288277592615c712badac0b1e4e0c3a20ec889b50e1a98380c652b183d5.txt) — [versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/suites-v2.txt](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/suites-v2.txt)
- [head_led_palette.gdshader](../assets/78/784e98e770eeabd8b67e6fb76850d64bed6922fbe420bf635cb9ae99ef1e5e64.gdshader) — [versions/epsilon/presentation/charlie2d/head_led_palette.gdshader](../../versions/epsilon/presentation/charlie2d/head_led_palette.gdshader)
- [head_led_path.gd](../assets/b7/b7fdfd332cd41cbad28d72f789c0c12ef8dd65f50c2097a7793a38875d988d5e.gd) — [versions/epsilon/presentation/charlie2d/head_led_path.gd](../../versions/epsilon/presentation/charlie2d/head_led_path.gd)
- [head_led_rig.gd](../assets/91/91285af52d2e4f854d431942b4be88a16d2a8277206e4a6c9600e671b9ac873e.gd) — [versions/epsilon/presentation/charlie2d/head_led_rig.gd](../../versions/epsilon/presentation/charlie2d/head_led_rig.gd)
- [head_led_skin.gdshader](../assets/56/56f947100716bcd8bdcaea0d64d600f20533bdfdbf9740711bddfb8405af8aca.gdshader) — [versions/epsilon/presentation/charlie2d/head_led_skin.gdshader](../../versions/epsilon/presentation/charlie2d/head_led_skin.gdshader)
- [capture_artwork_cohesion.gd](../assets/9a/9a41321398af0b50780ebd592c64bddd84c494d9c6b1a4aeab38c2af0ae8a834.gd) — [versions/epsilon/tests/capture_artwork_cohesion.gd](../../versions/epsilon/tests/capture_artwork_cohesion.gd)
- [test_artwork_cohesion.gd](../assets/f8/f8c22bfe1230fff4708a9a627a7760327ac0e94db06a4054ebf38ead02e83d2a.gd) — [versions/epsilon/tests/test_artwork_cohesion.gd](../../versions/epsilon/tests/test_artwork_cohesion.gd)
- [charlie_artwork_cohesion_archive.py](../assets/98/987106e3d51979d593c308c6e140efec3fed8fe997fb379d35ee93b7550338c9.py) — [versions/epsilon/tools/charlie_artwork_cohesion_archive.py](../../versions/epsilon/tools/charlie_artwork_cohesion_archive.py)

## Related documentation

- [Original gameplay reference and final proportions](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/review-original-reference-v2.png)
- [Before/after texture and proportions](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/review-before-after-detail-4x-v2.png)
- [Before/after motion](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/artwork-cohesion-v2.mp4)
- [Controls,evidence and limitations](../../versions/epsilon/art/previews/round-49-charlie-artwork-cohesion/README.md)

## Archive record

187 source files, 181 distinct file contents. [Entry metadata](../entries/r24-16-charlie-artwork-cohesion-v1.json) · [Snapshot hashes and provenance](../index.json)
