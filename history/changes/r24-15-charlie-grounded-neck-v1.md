# Charlie grounded body with a short gameplay-reference head rise

[Main changelog](../../CHANGELOG.md) · [History guide](../README.md) · [Previous change](r24-14-charlie-higher-posture-v1.md) · [Next change](r24-16-charlie-artwork-cohesion-v1.md)

Keep the body on the floor and concentrate a modest six-pixel head lift in the final32pixels, matching the gameplay-board reference rather than the taller character previews.

Status: review pending. Change date: 2026-11-29.

Files first archived on 2026-11-29. This page displays immutable snapshots; source links open working files.

## What changed

Alexandre rejected the levitating body created by the broad higher-head profile and clarified that the intended reference is the snake inside the same original artwork's gameplay board. The final default is6px with a short32px local neck rise, retaining original head pixels, corrected yaw order, subtle motion and adaptive tail. No bandana or new bitmap artwork is present. An independent agent owned geometry/native review; the coordinator owned runtime, docs, media archival and delivery.

Height integrates a trapezoidal slope with quadratic transitions. Rise=min(32,body_length*0.75); effective lift=min(requested,12,body_length*0.25). All earlier samples stay at exactly zero elevation, including112px of a three-cell body. Cross-section widths retain the ground normal under vertical lift instead of following amplified projected curvature. Ground head position, turn timing and yaw remain unchanged, and the ribbon reaches the elevated skull exactly. UI compares0/6/10/12, default6.

Native v5 compares only the original gameplay-board crop to the final prototype at similar head width. Its six/ten/twelve detail,32heading stress sheet,ninebends,full workshop and eight-second double-turn/tight-S movie remain reviewable. Movie is768×384/24fps with6px left/12px right, native above/4× below; both use the final local rise. All five192-frame iterations are archived with CRC/sourceSHA checks. Taller24/60 and40/36 attempts based on the wrong character preview, including v3 projected overlaps and the v1 reference-composition format error, are explicitly retained as superseded/rejected evidence.

Independent final geometry passes7,685,533 checks/7,566poses/3,134,424triangles with zero projected/ground folds and exact0px ground/attachment/tip/effective-height errors. Native v5 verifies final runtime hashes, pause, headings, bends and six-pixel default UI. All18 required suites pass;73 protected artwork/path/shader/tail states remain byte-identical to the baseline. Both encoded review movies pass decoded proof/duration/dimensions; final macOS Godot4.6.3 Compatibility/M1Pro workshop process83852 and clean log were observed. Final default-only change to6px does not alter the geometry implementation swept at6/10/12.

Artistic approval remains open. Exact all-angle artwork likeness, source tip-paint extraction, production texture joins, raised-head collision/feeding clearance, arena lighting and Web/phone behavior remain separate. No commit,push,deployment or external messages were performed.

## Verification

PASS:7,685,533 assertions/7,566poses/3,134,424triangles, zero projected and ground folds, exact ground/attachment/tip/effectiveheight; native v5,18requiredsuites,73protectedfiles, both movie decoded proofs and all960 source frame CRC/SHA checks pass. Native macOS workshop restarted and process83852 verified. History build/scoped factory PASS:129pages,4511immutablefiles,all164changedmaintainedstates covered. Final artistic approval, exact all-angle likeness, collision/feeding, lighting and Web/phone acceptance remain open.

```sh
python3 tools/factory.py start charlie-grounded-neck-v1 --scope (declared owned runtime/tests/tools/media/docs/history paths)
epsilon/tools/godot.sh --headless --path epsilon --script res://tests/test_grounded_neck.gd -- --revision=v4
epsilon/tools/godot.sh --path epsilon --script res://tests/capture_grounded_neck.gd -- --revision=v5
SINAPS_CHECK_REPORT_DIR=epsilon/art/previews/round-48-charlie-grounded-neck/engine-checks-v4 epsilon/tools/check_godot.sh
swift -module-cache-path /tmp/sinaps-2d-swift-cache epsilon/tools/encode_coordination_video.swift /tmp/sinaps-grounded-neck-v5 epsilon/art/previews/round-48-charlie-grounded-neck/grounded-neck-v5.mp4 24
python3 epsilon/tools/charlie_grounded_neck_archive.py v1 (and v2/v3/v4/v5)
Baseline SHA256 comparison:73 protected files
epsilon/tools/launchers/Launch-charlie-2d.command; ps and clean native launcher log verified process83852
python3 history/tools/history.py build
python3 tools/factory.py verify --session charlie-grounded-neck-v1
```

## Videos

### grounded-neck-v4.mp4

<video controls preload="metadata" src="../assets/23/231df30180585bae82484078656ec7cfc22e31d271c11783da0c794fef216507.mp4" poster="../assets/1d/1d100f58e7c519de28c6974f378246b70cb6718e8dc6ac3ec5b1c1bb6c9dc0d1.png"></video>

[Open video](../assets/23/231df30180585bae82484078656ec7cfc22e31d271c11783da0c794fef216507.mp4)

Live source: [versions/epsilon/art/previews/round-48-charlie-grounded-neck/grounded-neck-v4.mp4](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/grounded-neck-v4.mp4)

### grounded-neck-v5.mp4

<video controls preload="metadata" src="../assets/e6/e695fbbce5ef3a64e2df65f33298307456134fd9d407bd714cfcc6e3931c1fba.mp4" poster="../assets/1d/1d100f58e7c519de28c6974f378246b70cb6718e8dc6ac3ec5b1c1bb6c9dc0d1.png"></video>

[Open video](../assets/e6/e695fbbce5ef3a64e2df65f33298307456134fd9d407bd714cfcc6e3931c1fba.mp4)

Live source: [versions/epsilon/art/previews/round-48-charlie-grounded-neck/grounded-neck-v5.mp4](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/grounded-neck-v5.mp4)

## Images and artwork

### a-twilight-v1.png

![a-twilight-v1.png](../assets/13/13ea6033583156e4d2b97cab6efbfc752c7ca1fb31840b5f005def7e02923fc1.png)

Live source: [versions/epsilon/art/previews/round-01/a-twilight-v1.png](../../versions/epsilon/art/previews/round-01/a-twilight-v1.png)

### grounded-neck-v4.proof.png

![grounded-neck-v4.proof.png](../assets/1d/1d100f58e7c519de28c6974f378246b70cb6718e8dc6ac3ec5b1c1bb6c9dc0d1.png)

Live source: [versions/epsilon/art/previews/round-48-charlie-grounded-neck/grounded-neck-v4.proof.png](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/grounded-neck-v4.proof.png) · [versions/epsilon/art/previews/round-48-charlie-grounded-neck/grounded-neck-v5.proof.png](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/grounded-neck-v5.proof.png)

### review-directions-v1.png

![review-directions-v1.png](../assets/cc/cc1129e309c7a5d69f30899f1bd398b25df138b3849e8dd84d7cd07ce00cac3d.png)

Live source: [versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-directions-v1.png](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-directions-v1.png) · [versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-directions-v2.png](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-directions-v2.png)

### review-directions-v3.png

![review-directions-v3.png](../assets/5f/5fe7365de75c99503f0b97ed0a06d7e58464f231ae0a3b424ed0cd6222208932.png)

Live source: [versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-directions-v3.png](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-directions-v3.png)

### review-directions-v4.png

![review-directions-v4.png](../assets/6e/6ec79f9d22b49e40e61f9e54810ae16b19287eef9cbff832173ce4b81b3830e2.png)

Live source: [versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-directions-v4.png](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-directions-v4.png) · [versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-directions-v5.png](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-directions-v5.png)

### review-height-10-diagonal-v4.png

![review-height-10-diagonal-v4.png](../assets/3d/3d901233ce8b0bbf45d7dc4a8b9b724755bc53acb8f4c4d639d53f4e8ae9363c.png)

Live source: [versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-height-10-diagonal-v4.png](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-height-10-diagonal-v4.png) · [versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-height-10-diagonal-v5.png](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-height-10-diagonal-v5.png)

### review-height-10-east-v4.png

![review-height-10-east-v4.png](../assets/11/11e7cc3c739301a33e2480015da6b6808436fa147601f5f1303b1d738dd397bb.png)

Live source: [versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-height-10-east-v4.png](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-height-10-east-v4.png) · [versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-height-10-east-v5.png](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-height-10-east-v5.png)

### review-height-12-diagonal-v1.png

![review-height-12-diagonal-v1.png](../assets/11/11cc2622cd989c768a799361ec87432c3427775947a2255dc1308e78e4857f4f.png)

Live source: [versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-height-12-diagonal-v1.png](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-height-12-diagonal-v1.png) · [versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-height-12-diagonal-v2.png](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-height-12-diagonal-v2.png)

### review-height-12-diagonal-v4.png

![review-height-12-diagonal-v4.png](../assets/c3/c3a21bb622d76c087ffee22fc65014ebcc20e971c1860f9a0728a1db49f4bc6c.png)

Live source: [versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-height-12-diagonal-v4.png](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-height-12-diagonal-v4.png) · [versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-height-12-diagonal-v5.png](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-height-12-diagonal-v5.png)

### review-height-12-east-v1.png

![review-height-12-east-v1.png](../assets/06/065a11d1b974e8ae20d736ab5dacd8be9411496aee407779727117fdd1f90c21.png)

Live source: [versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-height-12-east-v1.png](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-height-12-east-v1.png) · [versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-height-12-east-v2.png](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-height-12-east-v2.png)

### review-height-12-east-v4.png

![review-height-12-east-v4.png](../assets/5b/5b027d3c90a5cebc66ab19d0cd990166102d63dda0ca1b3e01c64908b94d185e.png)

Live source: [versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-height-12-east-v4.png](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-height-12-east-v4.png) · [versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-height-12-east-v5.png](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-height-12-east-v5.png)

### review-height-18-diagonal-v1.png

![review-height-18-diagonal-v1.png](../assets/e4/e4bd9c2ada1eb15bdb26e2485bcf2c34a7e77664d26c70866af4c9f009516d5d.png)

Live source: [versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-height-18-diagonal-v1.png](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-height-18-diagonal-v1.png) · [versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-height-18-diagonal-v2.png](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-height-18-diagonal-v2.png)

### review-height-18-east-v1.png

![review-height-18-east-v1.png](../assets/10/1003e42e8224b2e835fc4a1b2300032816db6d5bc9767418e9ccbfc37e7df8b2.png)

Live source: [versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-height-18-east-v1.png](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-height-18-east-v1.png) · [versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-height-18-east-v2.png](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-height-18-east-v2.png)

### review-height-24-diagonal-v1.png

![review-height-24-diagonal-v1.png](../assets/79/79f3302300399469e2dfe1a6302657311323210ccca1e41f1b8979554b02a91d.png)

Live source: [versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-height-24-diagonal-v1.png](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-height-24-diagonal-v1.png) · [versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-height-24-diagonal-v2.png](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-height-24-diagonal-v2.png)

### review-height-24-diagonal-v3.png

![review-height-24-diagonal-v3.png](../assets/46/46dd29c4ed41724b63d85e90ff46c54bc5823812faa66a7dbc1bc8666166051f.png)

Live source: [versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-height-24-diagonal-v3.png](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-height-24-diagonal-v3.png)

### review-height-24-east-v1.png

![review-height-24-east-v1.png](../assets/73/730344347998c43f936429a852d274b5d92b4671994e7926b8bb162a9449900e.png)

Live source: [versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-height-24-east-v1.png](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-height-24-east-v1.png) · [versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-height-24-east-v2.png](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-height-24-east-v2.png)

### review-height-24-east-v3.png

![review-height-24-east-v3.png](../assets/89/89e0799dd31d3c57921c36bff363b9b9d43c63f1fa3ac76c3e7b46986e38aa82.png)

Live source: [versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-height-24-east-v3.png](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-height-24-east-v3.png)

### review-height-32-diagonal-v3.png

![review-height-32-diagonal-v3.png](../assets/88/88a95093049d868d2c88b7a9474f84f5b800286e62f64af0b704c3250090fbbe.png)

Live source: [versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-height-32-diagonal-v3.png](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-height-32-diagonal-v3.png)

### review-height-32-east-v3.png

![review-height-32-east-v3.png](../assets/79/791136c645a8c56ca812c53da8917151b12d92cea34f5f81c38bed182661762d.png)

Live source: [versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-height-32-east-v3.png](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-height-32-east-v3.png)

### review-height-40-diagonal-v3.png

![review-height-40-diagonal-v3.png](../assets/f0/f087e1c8e6988f7befe4ffbb9b9f3515aff95d7ca4d16fd4291edec0a530dfd9.png)

Live source: [versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-height-40-diagonal-v3.png](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-height-40-diagonal-v3.png)

### review-height-40-east-v3.png

![review-height-40-east-v3.png](../assets/91/910d743b797c2a947c8a3e9295c1093d7997852e6fe6a972f4dac8d8dafeb6d2.png)

Live source: [versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-height-40-east-v3.png](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-height-40-east-v3.png)

### review-height-6-diagonal-v4.png

![review-height-6-diagonal-v4.png](../assets/08/0801081ce06d320345805a83ef49a8946dca280f69c30634e9c9f68eb0f183f4.png)

Live source: [versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-height-6-diagonal-v4.png](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-height-6-diagonal-v4.png) · [versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-height-6-diagonal-v5.png](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-height-6-diagonal-v5.png)

### review-height-6-east-v4.png

![review-height-6-east-v4.png](../assets/69/696991d8cd9d783bd965e806a714626c3f3a0ed8e97c3257c6f0ddb4bef9c9c2.png)

Live source: [versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-height-6-east-v4.png](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-height-6-east-v4.png) · [versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-height-6-east-v5.png](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-height-6-east-v5.png)

### review-height-comparison-v1.png

![review-height-comparison-v1.png](../assets/bb/bb7934e07b2fa489a7729afdf89c4bafc2fd9b4679230168980001f9c08792c4.png)

Live source: [versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-height-comparison-v1.png](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-height-comparison-v1.png) · [versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-height-comparison-v2.png](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-height-comparison-v2.png)

### review-height-comparison-v3.png

![review-height-comparison-v3.png](../assets/63/636610c7b6403f8e48038d7673500ced4d62e2fb848b2ce2b621ef4904b0bf58.png)

Live source: [versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-height-comparison-v3.png](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-height-comparison-v3.png)

### review-height-comparison-v4.png

![review-height-comparison-v4.png](../assets/e9/e9223fe88d63775c59c69880d9137faef96c4e38fd89b07ed6b24ad40f0776da.png)

Live source: [versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-height-comparison-v4.png](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-height-comparison-v4.png) · [versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-height-comparison-v5.png](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-height-comparison-v5.png)

### review-height-detail-4x-v1.png

![review-height-detail-4x-v1.png](../assets/67/674cb7be075baa8c75d46a2b0773a69bc61da21c8c7adef6a4981fb6613e90c2.png)

Live source: [versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-height-detail-4x-v1.png](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-height-detail-4x-v1.png) · [versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-height-detail-4x-v2.png](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-height-detail-4x-v2.png)

### review-height-detail-4x-v3.png

![review-height-detail-4x-v3.png](../assets/85/85b2a083a2a7400a533b4d1ad15de36c549658db4ebfb4838cc8f00f3cfcdfc1.png)

Live source: [versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-height-detail-4x-v3.png](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-height-detail-4x-v3.png)

### review-height-detail-4x-v4.png

![review-height-detail-4x-v4.png](../assets/f8/f805184fb5439905724615a94bb85bfa66740d8cb614c381f960a5ea5093018f.png)

Live source: [versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-height-detail-4x-v4.png](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-height-detail-4x-v4.png) · [versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-height-detail-4x-v5.png](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-height-detail-4x-v5.png)

### review-original-reference-v1.png

![review-original-reference-v1.png](../assets/da/dad3537a62ffa02066a090c476e2774f02f7fb63a84344484017da6497d20892.png)

Live source: [versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-original-reference-v1.png](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-original-reference-v1.png)

### review-original-reference-v2.png

![review-original-reference-v2.png](../assets/95/95fe2f09248d58a1625247cd7bba9c400978d5e1ee749d08976f7d47a9dcd060.png)

Live source: [versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-original-reference-v2.png](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-original-reference-v2.png)

### review-original-reference-v3.png

![review-original-reference-v3.png](../assets/ee/eea6187665ce0dce062fe86b0721ffcc48b593c258a1ab6b65b2a6c9961e90fa.png)

Live source: [versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-original-reference-v3.png](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-original-reference-v3.png)

### review-original-reference-v4.png

![review-original-reference-v4.png](../assets/c9/c93d54d07a62d3bde46e7082baffecf2f57431ba119263b52043bd224085ba98.png)

Live source: [versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-original-reference-v4.png](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-original-reference-v4.png)

### review-original-reference-v5.png

![review-original-reference-v5.png](../assets/5b/5bef0a74999340648cc9d320dc363457729aabc4f201c6842ce629bcec4c36e4.png)

Live source: [versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-original-reference-v5.png](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-original-reference-v5.png)

### review-short-lengths-v1.png

![review-short-lengths-v1.png](../assets/59/59153fd3cd39287a610908d5f6926f827c11b2892ef728166d7ea73506efc09d.png)

Live source: [versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-short-lengths-v1.png](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-short-lengths-v1.png) · [versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-short-lengths-v2.png](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-short-lengths-v2.png)

### review-short-lengths-v3.png

![review-short-lengths-v3.png](../assets/18/18f376f41ea0d92efbec91604b8444f91a8ff04227988e8d2e34aa624dff5f67.png)

Live source: [versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-short-lengths-v3.png](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-short-lengths-v3.png)

### review-short-lengths-v4.png

![review-short-lengths-v4.png](../assets/bf/bf7deaf633391357b9e78ee28854aaeb3ca915419df03ff739db0d122b1b4c62.png)

Live source: [versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-short-lengths-v4.png](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-short-lengths-v4.png) · [versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-short-lengths-v5.png](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-short-lengths-v5.png)

### review-tight-bends-v1.png

![review-tight-bends-v1.png](../assets/7a/7a10fb03fa24f67e6b203271094b50c7aeacd87ad79dfbda527e20bb8599352d.png)

Live source: [versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-tight-bends-v1.png](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-tight-bends-v1.png) · [versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-tight-bends-v2.png](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-tight-bends-v2.png)

### review-tight-bends-v3.png

![review-tight-bends-v3.png](../assets/0b/0b1869587a45be37efeaa6fa217ae38b63573cc628e93e1e0f85d091592db084.png)

Live source: [versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-tight-bends-v3.png](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-tight-bends-v3.png)

### review-tight-bends-v4.png

![review-tight-bends-v4.png](../assets/46/46a517ba4e40c6e1c559b809033e03ba4dac68d35cea098267aca487ab125295.png)

Live source: [versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-tight-bends-v4.png](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-tight-bends-v4.png) · [versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-tight-bends-v5.png](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-tight-bends-v5.png)

### review-workshop-v1.png

![review-workshop-v1.png](../assets/92/92a88e91e048f4e07a3a6be7e0e53898a662c0e8e8d5ec5029babf5c8f7d9540.png)

Live source: [versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-workshop-v1.png](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-workshop-v1.png) · [versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-workshop-v2.png](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-workshop-v2.png)

### review-workshop-v3.png

![review-workshop-v3.png](../assets/1d/1dfe8026521b7679b106f16c6a4d33e4f35644380cd9f98b0e7949960ce6bfe3.png)

Live source: [versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-workshop-v3.png](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-workshop-v3.png)

### review-workshop-v4.png

![review-workshop-v4.png](../assets/e6/e6df84607598a155762253857db418591c06891911d9d08fcc67785922401629.png)

Live source: [versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-workshop-v4.png](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-workshop-v4.png)

### review-workshop-v5.png

![review-workshop-v5.png](../assets/d4/d4bf11f993d29a75dc2a9db10c49c233107c6e86f2600e4ff56aaf5d5878bfc8.png)

Live source: [versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-workshop-v5.png](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-workshop-v5.png)

## Sources, prompts and reports

- [ART-DIRECTION.md](../assets/04/0425c86bbd1490e3b6add361aebdb601d5500bd34e9d1f500937ba3ae8344eff.md.txt) — [versions/epsilon/ART-DIRECTION.md](../../versions/epsilon/ART-DIRECTION.md)
- [COORDINATION.md](../assets/50/50c4c199735a81f49b8149204190fdf8172375149124a0c5e4d1db9fadfe0828.md.txt) — [versions/epsilon/COORDINATION.md](../../versions/epsilon/COORDINATION.md)
- [PLAN.md](../assets/6d/6d98037e97f128772146cb4134a75ad05ac8780fe8e42a27267bfef578b6877e.md.txt) — [versions/epsilon/PLAN.md](../../versions/epsilon/PLAN.md)
- [PRODUCTION.md](../assets/f5/f53c3c75daf0cdc9906b9ec9e7120d546fe7976187f1c9cd07c0a602f223260e.md.txt) — [versions/epsilon/PRODUCTION.md](../../versions/epsilon/PRODUCTION.md)
- [README.md](../assets/de/de9692c662ae4eb2777282e0995a8d7cb31ab3dbe374c4c90403bd2ec3311825.md.txt) — [versions/epsilon/README.md](../../versions/epsilon/README.md)
- [README.md](../assets/5b/5b22743447d34450a0631450baad78d88d2b3bb10e81e41fab83e96749b2da9a.md.txt) — [versions/epsilon/art/previews/round-48-charlie-grounded-neck/README.md](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/README.md)
- [test_sprite_lab.txt](../assets/68/68f3c74ef0ab0c1d44f9d90bccf8bf13f3f3734957213d0d60e3e47261fb18d3.txt) — [versions/epsilon/art/previews/round-48-charlie-grounded-neck/engine-checks-v1/test_sprite_lab.txt](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/engine-checks-v1/test_sprite_lab.txt) · [versions/epsilon/art/previews/round-48-charlie-grounded-neck/suites-v1-restricted.txt](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/suites-v1-restricted.txt)
- [test_arena_motion_path.txt](../assets/35/35ff28e33ff0a9ca2ac198e6a8c2f5d39f747606d49454ee13008151159e4b85.txt) — [versions/epsilon/art/previews/round-48-charlie-grounded-neck/engine-checks-v2/test_arena_motion_path.txt](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/engine-checks-v2/test_arena_motion_path.txt)
- [test_arena_motion_review.txt](../assets/39/39e337ab54cf871db2a073e756acb23acc76f89e80c93c2a2946262c97bed746.txt) — [versions/epsilon/art/previews/round-48-charlie-grounded-neck/engine-checks-v2/test_arena_motion_review.txt](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/engine-checks-v2/test_arena_motion_review.txt)
- [test_arena_review.txt](../assets/e8/e8582432fc2e45d5a0883d7ccfe96d6885a0463ec4f857e6dbf6444e11e171b5.txt) — [versions/epsilon/art/previews/round-48-charlie-grounded-neck/engine-checks-v2/test_arena_review.txt](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/engine-checks-v2/test_arena_review.txt)
- [test_arena_review_v2.txt](../assets/b6/b63c084ee015fc6ae1d3fbe098319a688964b7b3fcfc99ba9e10b19e90d9c885.txt) — [versions/epsilon/art/previews/round-48-charlie-grounded-neck/engine-checks-v2/test_arena_review_v2.txt](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/engine-checks-v2/test_arena_review_v2.txt)
- [test_arena_review_v3.txt](../assets/cd/cd6470bd723e4c376763487808718067d8c80580b9be7a4e2426208763631024.txt) — [versions/epsilon/art/previews/round-48-charlie-grounded-neck/engine-checks-v2/test_arena_review_v3.txt](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/engine-checks-v2/test_arena_review_v3.txt)
- [test_arena_review_v4.txt](../assets/8f/8f658d41d27a5c66cc8e3c47626fa691faa3802894aae5a95e023dd004c21c8a.txt) — [versions/epsilon/art/previews/round-48-charlie-grounded-neck/engine-checks-v2/test_arena_review_v4.txt](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/engine-checks-v2/test_arena_review_v4.txt)
- [test_coordinated_head.txt](../assets/6d/6db23d01f608d716914448734d4515f7d1fdee2172326141aa444e16d8f42d7e.txt) — [versions/epsilon/art/previews/round-48-charlie-grounded-neck/engine-checks-v2/test_coordinated_head.txt](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/engine-checks-v2/test_coordinated_head.txt)
- [test_coordination.txt](../assets/9c/9c209ae6b6ed69fa79daeb29c3b111a25518afce0c7674e83a868618268e4cb9.txt) — [versions/epsilon/art/previews/round-48-charlie-grounded-neck/engine-checks-v2/test_coordination.txt](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/engine-checks-v2/test_coordination.txt)
- [test_directional_review.txt](../assets/09/09d1d694f839342f9ebaa1bf49d20d17e3a722c049ff71e2b946c97ca3dfe011.txt) — [versions/epsilon/art/previews/round-48-charlie-grounded-neck/engine-checks-v2/test_directional_review.txt](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/engine-checks-v2/test_directional_review.txt)
- [test_food_library.txt](../assets/2e/2ea6f2fc4f18375b9692e522bc4bb0d7d4e0919e9335f42cb8520d8a9a6ff64b.txt) — [versions/epsilon/art/previews/round-48-charlie-grounded-neck/engine-checks-v2/test_food_library.txt](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/engine-checks-v2/test_food_library.txt)
- [test_neck_shoulder.txt](../assets/a7/a737e10af05aac8c7fef68587b04899c2ea47ff70f1c49cc94925c4f5a7643ed.txt) — [versions/epsilon/art/previews/round-48-charlie-grounded-neck/engine-checks-v2/test_neck_shoulder.txt](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/engine-checks-v2/test_neck_shoulder.txt)
- [test_reference_scene.txt](../assets/33/334e0ad7ab92ee5184653f4b3e10ff24930d3947f995a740f9341a4f2836221c.txt) — [versions/epsilon/art/previews/round-48-charlie-grounded-neck/engine-checks-v2/test_reference_scene.txt](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/engine-checks-v2/test_reference_scene.txt)
- [test_snake_approved_head.txt](../assets/ca/cab1d4d57c25ee34fbe4f2acca02272290f643b3441a94d566c8dee2205ccdb7.txt) — [versions/epsilon/art/previews/round-48-charlie-grounded-neck/engine-checks-v2/test_snake_approved_head.txt](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/engine-checks-v2/test_snake_approved_head.txt)
- [test_snake_motion_path.txt](../assets/0a/0a6a6d23c0d177d1b8db789b01a6eb4daa05098bca4d430aa130be8ebb712dd3.txt) — [versions/epsilon/art/previews/round-48-charlie-grounded-neck/engine-checks-v2/test_snake_motion_path.txt](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/engine-checks-v2/test_snake_motion_path.txt)
- [test_snake_rig.txt](../assets/ab/abeceb20cf842737e28a99b3b5a9bc2241ed73937ba4c7cc023688929c7f5ad7.txt) — [versions/epsilon/art/previews/round-48-charlie-grounded-neck/engine-checks-v2/test_snake_rig.txt](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/engine-checks-v2/test_snake_rig.txt)
- [test_snake_skin_cloth.txt](../assets/a5/a55c5cfe2b019ecb3bb35be2c30a8bdd75184f6f30f82a579b17d4ecc1bebf4d.txt) — [versions/epsilon/art/previews/round-48-charlie-grounded-neck/engine-checks-v2/test_snake_skin_cloth.txt](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/engine-checks-v2/test_snake_skin_cloth.txt)
- [test_sprite_lab.txt](../assets/66/662eb2c3e722540f56e884b2ef3fcabfa535a16eab14e4ad30b77b7660d16a91.txt) — [versions/epsilon/art/previews/round-48-charlie-grounded-neck/engine-checks-v2/test_sprite_lab.txt](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/engine-checks-v2/test_sprite_lab.txt)
- [test_web_review.txt](../assets/25/25d7213cb394265f50441d018107e6354437acd99bd37fa7f74fe7f103495611.txt) — [versions/epsilon/art/previews/round-48-charlie-grounded-neck/engine-checks-v2/test_web_review.txt](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/engine-checks-v2/test_web_review.txt)
- [test_arena_motion_path.txt](../assets/d5/d5a9a3a8b1baa841de446f8bce2418623f084f99dd96c4656d6144b36573ee5d.txt) — [versions/epsilon/art/previews/round-48-charlie-grounded-neck/engine-checks-v4/test_arena_motion_path.txt](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/engine-checks-v4/test_arena_motion_path.txt)
- [test_arena_motion_review.txt](../assets/ac/ace6d5c33c265aa3ddff30d6cc432170b31588a1635550ea1eab449bb69230f3.txt) — [versions/epsilon/art/previews/round-48-charlie-grounded-neck/engine-checks-v4/test_arena_motion_review.txt](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/engine-checks-v4/test_arena_motion_review.txt)
- [test_arena_review.txt](../assets/41/41ee538bb029eecb84a9116e7eb044bcab906101cc1d2c159b56966c8ebcf900.txt) — [versions/epsilon/art/previews/round-48-charlie-grounded-neck/engine-checks-v4/test_arena_review.txt](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/engine-checks-v4/test_arena_review.txt)
- [test_arena_review_v2.txt](../assets/09/0950e7307dbe87f7463f75afc44082468b75728f1503dbff1814869e868c4b8e.txt) — [versions/epsilon/art/previews/round-48-charlie-grounded-neck/engine-checks-v4/test_arena_review_v2.txt](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/engine-checks-v4/test_arena_review_v2.txt)
- [test_arena_review_v3.txt](../assets/da/da7169d493f42aa8a81bf79bb4797557936c6a2825f7c8805097c01faf7b6885.txt) — [versions/epsilon/art/previews/round-48-charlie-grounded-neck/engine-checks-v4/test_arena_review_v3.txt](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/engine-checks-v4/test_arena_review_v3.txt)
- [test_arena_review_v4.txt](../assets/73/731bbf7479b4c0b898f2f4a41bad0c9645b64dae3806082ad768f9e990eb46da.txt) — [versions/epsilon/art/previews/round-48-charlie-grounded-neck/engine-checks-v4/test_arena_review_v4.txt](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/engine-checks-v4/test_arena_review_v4.txt)
- [test_coordinated_head.txt](../assets/dd/dd85eb3a18c97694348b99d103239212627c7e5563df0033814e3e12f78c1955.txt) — [versions/epsilon/art/previews/round-48-charlie-grounded-neck/engine-checks-v4/test_coordinated_head.txt](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/engine-checks-v4/test_coordinated_head.txt)
- [test_coordination.txt](../assets/4a/4a93f3d82639aa9f3b4f3dad8677a332c25ec24848230d158cf2ed950a53abef.txt) — [versions/epsilon/art/previews/round-48-charlie-grounded-neck/engine-checks-v4/test_coordination.txt](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/engine-checks-v4/test_coordination.txt)
- [test_directional_review.txt](../assets/44/44870ff222eef3c7b70a45de3865b490c6cc5c54d9c96e21eab0b4b538ce7ec1.txt) — [versions/epsilon/art/previews/round-48-charlie-grounded-neck/engine-checks-v4/test_directional_review.txt](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/engine-checks-v4/test_directional_review.txt)
- [test_food_library.txt](../assets/47/47bf85ca76b6dc2a28a58c7d4000628dd5a9acbe05d617b911f9ab988c40a9f6.txt) — [versions/epsilon/art/previews/round-48-charlie-grounded-neck/engine-checks-v4/test_food_library.txt](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/engine-checks-v4/test_food_library.txt)
- [test_neck_shoulder.txt](../assets/fc/fc667137979f778ef42ef6b1b6bc0219209514a766f48e72f44f79bc9e7048db.txt) — [versions/epsilon/art/previews/round-48-charlie-grounded-neck/engine-checks-v4/test_neck_shoulder.txt](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/engine-checks-v4/test_neck_shoulder.txt)
- [test_reference_scene.txt](../assets/fe/fe1c9b09416766350b6be5e498380ab27a5cd0377d6389fce61bde8334675199.txt) — [versions/epsilon/art/previews/round-48-charlie-grounded-neck/engine-checks-v4/test_reference_scene.txt](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/engine-checks-v4/test_reference_scene.txt)
- [test_snake_approved_head.txt](../assets/cb/cb66aedb028657cbf10e99aaafab68ca3c933f9e9bb29bec273053b8a64cf6ad.txt) — [versions/epsilon/art/previews/round-48-charlie-grounded-neck/engine-checks-v4/test_snake_approved_head.txt](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/engine-checks-v4/test_snake_approved_head.txt)
- [test_snake_motion_path.txt](../assets/01/013b167852e69f39a3a7b619b4f4254c690d14dbac151fc95ad5f727d0432d9d.txt) — [versions/epsilon/art/previews/round-48-charlie-grounded-neck/engine-checks-v4/test_snake_motion_path.txt](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/engine-checks-v4/test_snake_motion_path.txt)
- [test_snake_rig.txt](../assets/36/36d4755c48dbf9de1a6ad8e98fd6b9caa48d7c8bc38e161e226c075cfed8345c.txt) — [versions/epsilon/art/previews/round-48-charlie-grounded-neck/engine-checks-v4/test_snake_rig.txt](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/engine-checks-v4/test_snake_rig.txt)
- [test_snake_skin_cloth.txt](../assets/a7/a7d22052a48a89b5cbe947c1b492ad6df33bf916b0a5a9608dd91586bf9acbdc.txt) — [versions/epsilon/art/previews/round-48-charlie-grounded-neck/engine-checks-v4/test_snake_skin_cloth.txt](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/engine-checks-v4/test_snake_skin_cloth.txt)
- [test_sprite_lab.txt](../assets/46/46174a8bd72a86eaa55cf963a88bc5cbd488320441f07df1148740a6a8763f28.txt) — [versions/epsilon/art/previews/round-48-charlie-grounded-neck/engine-checks-v4/test_sprite_lab.txt](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/engine-checks-v4/test_sprite_lab.txt)
- [test_web_review.txt](../assets/14/142c971317e7e43125452c05685c424ad7c20d88f1abdb240c9ecf8c5706e247.txt) — [versions/epsilon/art/previews/round-48-charlie-grounded-neck/engine-checks-v4/test_web_review.txt](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/engine-checks-v4/test_web_review.txt)
- [frame-archive-v1.json](../assets/28/2835532eacc8aad0a1594471da7b28421cd5ecff4eecb981f81f8459ffc4974e.json) — [versions/epsilon/art/previews/round-48-charlie-grounded-neck/frame-archive-v1.json](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/frame-archive-v1.json)
- [frame-archive-v2.json](../assets/e9/e9de84911cab9103f31779c4591f65b75bff38f74743e5b0a4bc4d499f0d392e.json) — [versions/epsilon/art/previews/round-48-charlie-grounded-neck/frame-archive-v2.json](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/frame-archive-v2.json)
- [frame-archive-v3.json](../assets/7d/7d19c5af04ef12b2615b14a8d74b40bf0340d497898fd7f70714fde61f1dcb65.json) — [versions/epsilon/art/previews/round-48-charlie-grounded-neck/frame-archive-v3.json](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/frame-archive-v3.json)
- [frame-archive-v4.json](../assets/f3/f3152c4410398d1ca87dfc6cfe54c0494880d414a1e52f7def35b5fb24f7dfdf.json) — [versions/epsilon/art/previews/round-48-charlie-grounded-neck/frame-archive-v4.json](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/frame-archive-v4.json)
- [frame-archive-v5.json](../assets/98/98117944de53e1bd2821cbf1c7a4b312af5c3d65f276b7d7ce4093ec49fcab20.json) — [versions/epsilon/art/previews/round-48-charlie-grounded-neck/frame-archive-v5.json](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/frame-archive-v5.json)
- [grounded-neck-v4.json](../assets/3f/3ffa37ad10c3bc2e9b7d3181fc4b7d69312887f6d15aa1d145fb0964c5a1dd90.json) — [versions/epsilon/art/previews/round-48-charlie-grounded-neck/grounded-neck-v4.json](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/grounded-neck-v4.json)
- [grounded-neck-v5.json](../assets/a9/a9ad648e4c998fc6f707abd98e6e98cae4c95e37a0cea23ee95347ac05d6b1f8.json) — [versions/epsilon/art/previews/round-48-charlie-grounded-neck/grounded-neck-v5.json](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/grounded-neck-v5.json)
- [interactive-v5.txt](../assets/38/3824eb686606c16ccb8ff79df69fde48a230c6e86d5798b98c26c2341e0ec98e.txt) — [versions/epsilon/art/previews/round-48-charlie-grounded-neck/interactive-v5.txt](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/interactive-v5.txt)
- [native-frames-v1.zip](../assets/63/63d68299c1a055fb6670be006329287989136bad03ce94a2d7e7b966b3dc45af.zip) — [versions/epsilon/art/previews/round-48-charlie-grounded-neck/native-frames-v1.zip](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/native-frames-v1.zip)
- [native-frames-v2.zip](../assets/5d/5d0312c3fc3e24e3270e7dd63a8b273d5fb11b63b08aab449a0454bba99d8802.zip) — [versions/epsilon/art/previews/round-48-charlie-grounded-neck/native-frames-v2.zip](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/native-frames-v2.zip)
- [native-frames-v3.zip](../assets/a6/a66fa0c31ed8682375f1cd921d3a8bbe1c90d915ced8868c1d0857bee34ded27.zip) — [versions/epsilon/art/previews/round-48-charlie-grounded-neck/native-frames-v3.zip](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/native-frames-v3.zip)
- [native-frames-v4.zip](../assets/f7/f728e914b3a9640ccec91a5c88d6215ec7df2c126cc731ff4423f1ce2e5d1e74.zip) — [versions/epsilon/art/previews/round-48-charlie-grounded-neck/native-frames-v4.zip](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/native-frames-v4.zip)
- [native-frames-v5.zip](../assets/af/afde5f8f376aa4f7df71fbf59f5d2c3af23feb6c92d2abdaebfee06b333feaf1.zip) — [versions/epsilon/art/previews/round-48-charlie-grounded-neck/native-frames-v5.zip](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/native-frames-v5.zip)
- [preservation-v5.json](../assets/8a/8a31abcdae244ed1d93f8fb0b39000afa33fe5e5c06de1afbc26962715ece088.json) — [versions/epsilon/art/previews/round-48-charlie-grounded-neck/preservation-v5.json](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/preservation-v5.json)
- [review-checks-v1.json](../assets/cc/cc9175f3dbdba62f619629b6be6bca725f6460b8e472d361f2cedc2b360df68b.json) — [versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-checks-v1.json](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-checks-v1.json) · [versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-checks-v2.json](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-checks-v2.json)
- [review-checks-v3.json](../assets/fa/fab27f124901b19b7905fed973999f6c28e7246f6901aa50166d13078a7099e3.json) — [versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-checks-v3.json](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-checks-v3.json)
- [review-checks-v4.json](../assets/a4/a4486c7fab3978283b225c4f90a7be678983bc4a95ea7890de1d4bbc7ec65a05.json) — [versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-checks-v4.json](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-checks-v4.json)
- [review-native-run-v1.txt](../assets/3d/3d58deb7dd2c4b86cbf32b847d98872d24c60a55bb3937d9bec8d8aaa43efcc4.txt) — [versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-native-run-v1.txt](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-native-run-v1.txt)
- [review-native-run-v2.txt](../assets/37/3739aede3fb6fa064c8208b85ccea260755b1b62f809c76a9ee4c8241dd272fa.txt) — [versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-native-run-v2.txt](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-native-run-v2.txt)
- [review-native-run-v3.txt](../assets/e7/e77bdb65270ea7074bb64eb083f1fa203b77ca1e6c94cf9c9498d7825fb1cedf.txt) — [versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-native-run-v3.txt](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-native-run-v3.txt)
- [review-native-run-v4.txt](../assets/a3/a381189dbf1e2fcbb5705b86898ae9160cc3b85c8e2b49e9afe73b148181e542.txt) — [versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-native-run-v4.txt](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-native-run-v4.txt)
- [review-native-run-v5.txt](../assets/e2/e21dc6348762b6c94a0942367524157641311f54edfec3b4a05640606a879427.txt) — [versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-native-run-v5.txt](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-native-run-v5.txt)
- [review-native-v1.json](../assets/68/68b3dd3548dcf15b1537f8f33d220553db1ce1d7649c2e96a77a6085ee7593a9.json) — [versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-native-v1.json](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-native-v1.json) · [versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-native-v2.json](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-native-v2.json)
- [review-native-v3.json](../assets/14/14952d9eb0e17b454eed3114d0a8e4e0ecfcc41734578377b9ec2de13adc3bb8.json) — [versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-native-v3.json](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-native-v3.json)
- [review-native-v4.json](../assets/e5/e5194ba8401231ae9cb0adfc178b60c68a3f58d1473fd989c58d1e06d5c25aeb.json) — [versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-native-v4.json](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-native-v4.json)
- [review-native-v5.json](../assets/91/91aa9b78ba922cbc72f2e8705483033ce93ff19f0d72d7461598ac4c6d27405a.json) — [versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-native-v5.json](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-native-v5.json)
- [review-run-v1.txt](../assets/ce/cece47300fb0c93b324d8b5a7568acba8a7c2c9ac1c07656593ad3e978a7045c.txt) — [versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-run-v1.txt](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-run-v1.txt)
- [review-run-v2.txt](../assets/28/28b272d48100c18f362ecbddbf87a2ac595caabe5d026b3e86a368d5c5ddd2d9.txt) — [versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-run-v2.txt](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-run-v2.txt)
- [review-run-v3.txt](../assets/db/db1b63ecbfa13c4f6ce783c464b65bd9bc485df9c7302f45ad5cdaa7be1b9580.txt) — [versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-run-v3.txt](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-run-v3.txt)
- [review-run-v4.txt](../assets/38/38e727809b7ad62c94ae519efe778d1f9d297036798a44e8c81351111808f16c.txt) — [versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-run-v4.txt](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-run-v4.txt)
- [review-safe-capture-v2.gd](../assets/13/13662547503674f22d1b8fe389dbc64b08c743137c6bc3c0be93684fc35e225e.gd) — [versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-safe-capture-v2.gd](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-safe-capture-v2.gd)
- [review-safe-test-v1.gd](../assets/b6/b661166c29b7fd8a5bc822a67e3f6fcfb4b5d1c6a78e1fd722617836bde275ba.gd) — [versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-safe-test-v1.gd](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-safe-test-v1.gd)
- [review-tall-trial-capture-v3.gd](../assets/61/61c3bcb78ee5784cff8c473076f74b1ae0c13bb6ea4e03aebdc9257786c043ce.gd) — [versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-tall-trial-capture-v3.gd](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-tall-trial-capture-v3.gd)
- [review-tall-trial-test-v3.gd](../assets/28/283d2b6b79fa7a1fee613704a97ba5598aa3f19b7f7ae5b7d84d126bf481b91f.gd) — [versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-tall-trial-test-v3.gd](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-tall-trial-test-v3.gd)
- [review-visual-v5.json](../assets/85/8572c488929f16196323f096ff8a9ec2906b213140e4e74b2fb1b52a768f7fb7.json) — [versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-visual-v5.json](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-visual-v5.json)
- [safe-intermediate-v1-head_led_height_profile.gd](../assets/0c/0cd186c98b548b1831478ee1797d34327465cf82fda8ecb5430a0d8b0f171ba7.gd) — [versions/epsilon/art/previews/round-48-charlie-grounded-neck/safe-intermediate-v1-head_led_height_profile.gd](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/safe-intermediate-v1-head_led_height_profile.gd)
- [safe-intermediate-v1-head_led_rig.gd](../assets/5f/5f2812df5cfd99e9c6a616fc3983c6b69f419f4363fbe1566e4596c2382e178d.gd) — [versions/epsilon/art/previews/round-48-charlie-grounded-neck/safe-intermediate-v1-head_led_rig.gd](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/safe-intermediate-v1-head_led_rig.gd)
- [safe-intermediate-v1-head_led_workshop.gd](../assets/d0/d044b211f830efd35d648ebf79523ad76a9cf7433baddd18bbe400821d8dbda2.gd) — [versions/epsilon/art/previews/round-48-charlie-grounded-neck/safe-intermediate-v1-head_led_workshop.gd](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/safe-intermediate-v1-head_led_workshop.gd)
- [suites-v2.txt](../assets/39/39d2f4fb00581d35f93be19f1003b83e5575704340101141f6aa65307390f5ad.txt) — [versions/epsilon/art/previews/round-48-charlie-grounded-neck/suites-v2.txt](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/suites-v2.txt)
- [suites-v4.txt](../assets/d0/d07e71a433e9cbfce01291e22d37682a42346a7d02e73e746cf0fc6bfa2adc8c.txt) — [versions/epsilon/art/previews/round-48-charlie-grounded-neck/suites-v4.txt](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/suites-v4.txt)
- [wrong-reference-trial-v3-head_led_height_profile.gd](../assets/c2/c2ad23805e018a42c49b6e44d324a259d3d94da5b1815b78f15ac9ad375a3633.gd) — [versions/epsilon/art/previews/round-48-charlie-grounded-neck/wrong-reference-trial-v3-head_led_height_profile.gd](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/wrong-reference-trial-v3-head_led_height_profile.gd)
- [wrong-reference-trial-v3-head_led_rig.gd](../assets/00/00d48bdefd291e7e372e687ee38a7257f098835257f53e5fc28854ddd9237735.gd) — [versions/epsilon/art/previews/round-48-charlie-grounded-neck/wrong-reference-trial-v3-head_led_rig.gd](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/wrong-reference-trial-v3-head_led_rig.gd)
- [wrong-reference-trial-v3-head_led_workshop.gd](../assets/64/64e03e464575288935f8fe3bec0f76720751537a7a39a25aa9e84900a0710b7f.gd) — [versions/epsilon/art/previews/round-48-charlie-grounded-neck/wrong-reference-trial-v3-head_led_workshop.gd](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/wrong-reference-trial-v3-head_led_workshop.gd)
- [head_led_height_profile.gd](../assets/ae/aea186f6588dd8ba1f754ae1092e7ae0127b01f969ddd0f7bf5edc08145cc25e.gd) — [versions/epsilon/presentation/charlie2d/head_led_height_profile.gd](../../versions/epsilon/presentation/charlie2d/head_led_height_profile.gd)
- [head_led_rig.gd](../assets/31/3140af0ebd7a8e250ddb5f873eb9870480f1ed623581b7feed1aca19f10fca07.gd) — [versions/epsilon/presentation/charlie2d/head_led_rig.gd](../../versions/epsilon/presentation/charlie2d/head_led_rig.gd)
- [head_led_workshop.gd](../assets/94/943b8a317f8265632b91dee5e84fb638846162898fee80200eb7e02029cc3125.gd) — [versions/epsilon/presentation/charlie2d/head_led_workshop.gd](../../versions/epsilon/presentation/charlie2d/head_led_workshop.gd)
- [capture_grounded_neck.gd](../assets/62/624209cff817f81d02713a4a818d748193d59b12d55ef2536543a205c0477dd2.gd) — [versions/epsilon/tests/capture_grounded_neck.gd](../../versions/epsilon/tests/capture_grounded_neck.gd)
- [test_grounded_neck.gd](../assets/96/962e170271dd4ddb71214886e142810f5d69cab8b37183e54d8f4d448974efcc.gd) — [versions/epsilon/tests/test_grounded_neck.gd](../../versions/epsilon/tests/test_grounded_neck.gd)
- [charlie_grounded_neck_archive.py](../assets/8c/8c03d690046c54e1a370eb144aee33dfed551163f98ff7278a862f900c440ce7.py) — [versions/epsilon/tools/charlie_grounded_neck_archive.py](../../versions/epsilon/tools/charlie_grounded_neck_archive.py)

## Related documentation

- [Gameplay-only reference comparison](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/review-original-reference-v5.png)
- [Final turn video](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/grounded-neck-v5.mp4)
- [Controls,evidence and limits](../../versions/epsilon/art/previews/round-48-charlie-grounded-neck/README.md)

## Archive record

165 source files, 138 distinct file contents. [Entry metadata](../entries/r24-15-charlie-grounded-neck-v1.json) · [Snapshot hashes and provenance](../index.json)
