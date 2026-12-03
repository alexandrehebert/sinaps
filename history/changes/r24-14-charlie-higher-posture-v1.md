# Charlie higher head posture with a longer flexible rise

[Main changelog](../../CHANGELOG.md) · [History guide](../README.md) · [Previous change](r24-13-charlie-organic-turn-v1.md) · [Next change](r24-15-charlie-grounded-neck-v1.md)

Raise the normal default head lift from six to twelve pixels using a gentler up-to-two-cell body rise, preserving the original artwork and exact ground path.

Status: review pending. Change date: 2026-11-29.

Files first archived on 2026-11-29. This page displays immutable snapshots; source links open working files.

## What changed

Alexandre again noted that Charlie carries its head higher above the floor in the original artwork. The current prototype now requests 12 px by default, with 0/6/10/12 comparison controls. Original head pixels, the corrected southwest pose sequence, tiny organic motion and adaptive tail are preserved. Separate agents owned the height-profile module and independent geometry/native review; the coordinator integrated rendering, requested/effective height, UI, documentation and recorded delivery. No bandana is present and no new raster artwork was generated.

The former shorter rise could fold at 10 px. The new helper spreads cubic height over min(96, body_length) px and limits actual lift to min(requested, 12, body_length*0.125). One-cell stress bodies therefore cap at 6 px; normal two-cell-and-longer snakes can reach 12 px. Maximum slope stays 0.1875, matching the steepest old 6-over-48 profile while spreading curvature and retaining at least 81.25% south-facing projected longitudinal speed before organic displacement. Ground head/heading and cell timing remain exact; only the continuous displayed body and skull projection change. There is no rigid neck or rotated face. The workshop shows requested versus effective lift when they differ.

All six/ten/twelve-pixel comparisons use the same new long-rise profile; the six-pixel column is not an exact replay of the former shorter rise. Native side/diagonal sheets, short bodies, 32 headings, nine tight bends and full 1360×920 workshop review support the higher posture. The eight-second 768×384 / 24 fps movie compares six left and twelve right through double-left and tight S routes, with native views above and 4× detail below. Simulation runs at 0.65/0.4 speed in its two four-second segments. H264 duration/dimensions/decoded proof pass; all 192 authoritative PNGs are retained in a CRC/source-SHA256-verified ZIP.

Profile math passes 34,972 assertions; the initial diagnostic type-annotation error/script remains separately retained. A renderer probe passes 2,272 poses/959,944 triangles at each requested 6/10/12 height with zero folds. Final independent integration passes 3,203,338 assertions across 7,566 poses and 3,134,424 actual triangles, zero reversed/degenerate triangles and exact 0 px ground/attachment/tail-height errors. Effective-height error is at most 0.00000446 px. Native pause and source hashes remain exact; 74 protected artwork/path/shader/tail files match the original task baseline. All 18 required Epsilon suites pass. Native macOS Godot 4.6.3 Compatibility / M1 Pro startup and process 78752 are verified.

This is a higher 2D presentation posture, not final artistic approval or changed collision height. The one-cell cap is a stress-case safety bound, not a new gameplay minimum. Full head/wall/self clearance, feeding contact at the elevated nose, exact original all-angle likeness, continuous head/body scale phase, original tip-paint extraction, arena lighting and Web/phone behavior remain open. Earlier short-rise failures and immutable source snapshots are preserved rather than relabeled. No commit, push, deployment or external message was performed.

## Verification

PASS: profile math 34,972 assertions; renderer probe 2,272 poses/959,944 triangles at each requested6/10/12 height; independent integration 3,203,338 checks/7,566 poses/3,134,424 triangles with zero folds/degeneracy and exact ground/attachment/tail-height errors, effective-height error<=0.00000446px. Native6/10/12 comparisons,32headings/ninetightbends, exact pause/source hashes and fullUI pass. All18existing Epsilon suites pass;74protected earlier states unchanged;8-second encoding duration/dimensions/decoded proof and all192frame CRC/SHA256 checks pass. Native macOS Godot4.6.3 Compatibility/M1Pro startup/process78752 verified. History build and scoped factory pass:128 pages,4374 immutable files and all64 changed maintained states covered, preserving original baseline and immutable bindings. Final artistic likeness, raised-silhouette collision/feeding clearance, lighting and Web/phone acceptance remain open.

```sh
python3 tools/factory.py start charlie-higher-posture-v1 --scope 'epsilon/presentation/charlie2d/head_led*' --scope 'epsilon/tests/*higher_posture*' --scope 'epsilon/tools/charlie_higher_posture*' --scope 'epsilon/art/previews/round-47-charlie-higher-posture/**' --scope 'epsilon/README.md' --scope 'epsilon/PLAN.md' --scope 'epsilon/ART-DIRECTION.md' --scope 'epsilon/COORDINATION.md' --scope 'epsilon/PRODUCTION.md' --scope 'history/entries/r24-14-charlie-higher-posture-v1.json'
epsilon/tools/godot.sh --headless --path epsilon --script res://art/previews/round-47-charlie-higher-posture/profile-math-check-v2.gd
epsilon/tools/godot.sh --headless --path epsilon --script res://art/previews/round-47-charlie-higher-posture/profile-mesh-check-v1.gd
epsilon/tools/godot.sh --headless --path epsilon --script res://tests/test_higher_posture.gd -- --revision=v1
epsilon/tools/godot.sh --path epsilon --script res://tests/capture_higher_posture.gd -- --revision=v1
SINAPS_CHECK_REPORT_DIR=epsilon/art/previews/round-47-charlie-higher-posture/engine-checks-v1 epsilon/tools/check_godot.sh > epsilon/art/previews/round-47-charlie-higher-posture/suites-v1.txt 2>&1
swift -module-cache-path /tmp/sinaps-2d-swift-cache epsilon/tools/encode_coordination_video.swift /tmp/sinaps-higher-posture-v1 epsilon/art/previews/round-47-charlie-higher-posture/higher-posture-v1.mp4 24
python3 epsilon/tools/charlie_higher_posture_archive.py
epsilon/tools/launchers/Launch-charlie-2d.command > epsilon/art/previews/round-47-charlie-higher-posture/interactive-v1.txt 2>&1
ps -axo pid,etime,args | rg head_led_workshop.tscn; process78752 and clean native startup verified
python3 history/tools/history.py build
python3 tools/factory.py verify --session charlie-higher-posture-v1
```

## Videos

### higher-posture-v1.mp4

<video controls preload="metadata" src="../assets/87/8708ed3ab7e990823a796685630b0f8e363c059e98d1dc99485bbf172b9ed167.mp4" poster="../assets/f7/f71fd4e66a3abf9fc1be40e1bb05fb10b2d5380dc34c3092bd464d8fa15c46e1.png"></video>

[Open video](../assets/87/8708ed3ab7e990823a796685630b0f8e363c059e98d1dc99485bbf172b9ed167.mp4)

Live source: [versions/epsilon/art/previews/round-47-charlie-higher-posture/higher-posture-v1.mp4](../../versions/epsilon/art/previews/round-47-charlie-higher-posture/higher-posture-v1.mp4)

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

### higher-posture-v1.proof.png

![higher-posture-v1.proof.png](../assets/f7/f71fd4e66a3abf9fc1be40e1bb05fb10b2d5380dc34c3092bd464d8fa15c46e1.png)

Live source: [versions/epsilon/art/previews/round-47-charlie-higher-posture/higher-posture-v1.proof.png](../../versions/epsilon/art/previews/round-47-charlie-higher-posture/higher-posture-v1.proof.png)

### review-directions-v1.png

![review-directions-v1.png](../assets/12/120201d51a370d12b196233adf377271f2320726a7867afad3ae1b0722aea771.png)

Live source: [versions/epsilon/art/previews/round-47-charlie-higher-posture/review-directions-v1.png](../../versions/epsilon/art/previews/round-47-charlie-higher-posture/review-directions-v1.png)

### review-height-10-diagonal-v1.png

![review-height-10-diagonal-v1.png](../assets/ba/bad9c35c0853f3e8ec0513ac85f6d984125d785528e8c548c5bf07f24f416545.png)

Live source: [versions/epsilon/art/previews/round-47-charlie-higher-posture/review-height-10-diagonal-v1.png](../../versions/epsilon/art/previews/round-47-charlie-higher-posture/review-height-10-diagonal-v1.png)

### review-height-10-east-v1.png

![review-height-10-east-v1.png](../assets/0a/0a2a135924c9959c1c72adfe1c70e910bf1caaefd033b65bd8d2d9e1a4639bde.png)

Live source: [versions/epsilon/art/previews/round-47-charlie-higher-posture/review-height-10-east-v1.png](../../versions/epsilon/art/previews/round-47-charlie-higher-posture/review-height-10-east-v1.png)

### review-height-12-diagonal-v1.png

![review-height-12-diagonal-v1.png](../assets/87/874724d89bfe1b56de39e6b98678f753793f1d8d6a52281cb18307f1a5964113.png)

Live source: [versions/epsilon/art/previews/round-47-charlie-higher-posture/review-height-12-diagonal-v1.png](../../versions/epsilon/art/previews/round-47-charlie-higher-posture/review-height-12-diagonal-v1.png)

### review-height-12-east-v1.png

![review-height-12-east-v1.png](../assets/28/280652374e88efa76634eaf08a611557169bb249c49cc153f03169396faf196c.png)

Live source: [versions/epsilon/art/previews/round-47-charlie-higher-posture/review-height-12-east-v1.png](../../versions/epsilon/art/previews/round-47-charlie-higher-posture/review-height-12-east-v1.png)

### review-height-6-diagonal-v1.png

![review-height-6-diagonal-v1.png](../assets/fa/faa6920e6e72824ed63d4e40266461bab18a4b56a2b39a8552e731fdda7f5a66.png)

Live source: [versions/epsilon/art/previews/round-47-charlie-higher-posture/review-height-6-diagonal-v1.png](../../versions/epsilon/art/previews/round-47-charlie-higher-posture/review-height-6-diagonal-v1.png)

### review-height-6-east-v1.png

![review-height-6-east-v1.png](../assets/14/14b8b8198dddb75469ae130411eb72f1b93f46982137ca0ea24b93279f9d96fb.png)

Live source: [versions/epsilon/art/previews/round-47-charlie-higher-posture/review-height-6-east-v1.png](../../versions/epsilon/art/previews/round-47-charlie-higher-posture/review-height-6-east-v1.png)

### review-height-comparison-v1.png

![review-height-comparison-v1.png](../assets/b4/b4b16ffcd3186cfff7a2abdb8c87197da7170ebd2f79fcf6be8143aaf904ca8b.png)

Live source: [versions/epsilon/art/previews/round-47-charlie-higher-posture/review-height-comparison-v1.png](../../versions/epsilon/art/previews/round-47-charlie-higher-posture/review-height-comparison-v1.png)

### review-height-detail-4x-v1.png

![review-height-detail-4x-v1.png](../assets/89/892ecb1672791789ff44fa6aa902612648aabe49c9144754b31d8e1ce9d523aa.png)

Live source: [versions/epsilon/art/previews/round-47-charlie-higher-posture/review-height-detail-4x-v1.png](../../versions/epsilon/art/previews/round-47-charlie-higher-posture/review-height-detail-4x-v1.png)

### review-short-lengths-v1.png

![review-short-lengths-v1.png](../assets/d3/d38585e2071c9dd975fd06a2a2575895b6181c63de134601a995b057cd613df3.png)

Live source: [versions/epsilon/art/previews/round-47-charlie-higher-posture/review-short-lengths-v1.png](../../versions/epsilon/art/previews/round-47-charlie-higher-posture/review-short-lengths-v1.png)

### review-tight-bends-v1.png

![review-tight-bends-v1.png](../assets/f2/f2722650a683561959936d8ae3551846bada7f277c845d29a842714d6f7d1f7a.png)

Live source: [versions/epsilon/art/previews/round-47-charlie-higher-posture/review-tight-bends-v1.png](../../versions/epsilon/art/previews/round-47-charlie-higher-posture/review-tight-bends-v1.png)

### review-workshop-v1.png

![review-workshop-v1.png](../assets/c4/c4e8eb20f8b69897d7f8daf49f05fb89fd6059851e5edfa2b42934abbc3d8af9.png)

Live source: [versions/epsilon/art/previews/round-47-charlie-higher-posture/review-workshop-v1.png](../../versions/epsilon/art/previews/round-47-charlie-higher-posture/review-workshop-v1.png)

## Sources, prompts and reports

- [ART-DIRECTION.md](../assets/7f/7f2f6ed3e8e68f837723d4b1d066e3a755cfacea968a3f2d930d99fc07a893e9.md.txt) — [versions/epsilon/ART-DIRECTION.md](../../versions/epsilon/ART-DIRECTION.md)
- [COORDINATION.md](../assets/21/2166a29b97ab5cdbbd157a93750216e24b21b5eaa053160decfa1e294eb6e047.md.txt) — [versions/epsilon/COORDINATION.md](../../versions/epsilon/COORDINATION.md)
- [PLAN.md](../assets/66/66da2793f3b060d68de809b30a192a6d3174d2a188a2d02835206752f20635fd.md.txt) — [versions/epsilon/PLAN.md](../../versions/epsilon/PLAN.md)
- [PRODUCTION.md](../assets/0c/0cdc098ec3ef1e7407d22c2c6b2d8ae621251668fc68516f5b7070fa9cda924c.md.txt) — [versions/epsilon/PRODUCTION.md](../../versions/epsilon/PRODUCTION.md)
- [README.md](../assets/9e/9e3c6521eb2a8126218a25bdfd7dfe9b0dd5cfde6b6f47660bd3816120e6ccee.md.txt) — [versions/epsilon/README.md](../../versions/epsilon/README.md)
- [manifest.json](../assets/67/67bc46c1502515398aa3dc4546178ce486a3d95962d657fa0a65cb73bb96b7c1.json) — [versions/epsilon/art/exports/snake-rig-v7/manifest.json](../../versions/epsilon/art/exports/snake-rig-v7/manifest.json)
- [README.md](../assets/6d/6de8878b9faa8697ccdea17eb31ed9257cd620add5119fecb74252d82507bcf0.md.txt) — [versions/epsilon/art/previews/round-47-charlie-higher-posture/README.md](../../versions/epsilon/art/previews/round-47-charlie-higher-posture/README.md)
- [test_arena_motion_path.txt](../assets/66/669180aa6dd87b2ac00a6cbb5340f98b509b629a96758c58aee4e44e435c9699.txt) — [versions/epsilon/art/previews/round-47-charlie-higher-posture/engine-checks-v1/test_arena_motion_path.txt](../../versions/epsilon/art/previews/round-47-charlie-higher-posture/engine-checks-v1/test_arena_motion_path.txt)
- [test_arena_motion_review.txt](../assets/2a/2a65a323009ff79124b41e84d04abba292e93c4b80075724f895575fba735aff.txt) — [versions/epsilon/art/previews/round-47-charlie-higher-posture/engine-checks-v1/test_arena_motion_review.txt](../../versions/epsilon/art/previews/round-47-charlie-higher-posture/engine-checks-v1/test_arena_motion_review.txt)
- [test_arena_review.txt](../assets/97/97ff9f9d2ac6e2121f60e819208574ad17693c936c7e36d2da5cefbd28358323.txt) — [versions/epsilon/art/previews/round-47-charlie-higher-posture/engine-checks-v1/test_arena_review.txt](../../versions/epsilon/art/previews/round-47-charlie-higher-posture/engine-checks-v1/test_arena_review.txt)
- [test_arena_review_v2.txt](../assets/4a/4a33c3a1d441122f482476f1fce6f384699a7d87e0eee9a41b4c38d0ac0e0107.txt) — [versions/epsilon/art/previews/round-47-charlie-higher-posture/engine-checks-v1/test_arena_review_v2.txt](../../versions/epsilon/art/previews/round-47-charlie-higher-posture/engine-checks-v1/test_arena_review_v2.txt)
- [test_arena_review_v3.txt](../assets/43/43b076b8411c1293fa18048a7eb1bdae00c822fb281e6032c63cdf62e398e073.txt) — [versions/epsilon/art/previews/round-47-charlie-higher-posture/engine-checks-v1/test_arena_review_v3.txt](../../versions/epsilon/art/previews/round-47-charlie-higher-posture/engine-checks-v1/test_arena_review_v3.txt)
- [test_arena_review_v4.txt](../assets/9f/9f18cb16245e20c0e652d36db9ef11becfcea20c5902b1c4a8b6fbc4a3889e02.txt) — [versions/epsilon/art/previews/round-47-charlie-higher-posture/engine-checks-v1/test_arena_review_v4.txt](../../versions/epsilon/art/previews/round-47-charlie-higher-posture/engine-checks-v1/test_arena_review_v4.txt)
- [test_coordinated_head.txt](../assets/ef/ef9855b6198802762d226f07c4d24898d719ac816b795e0e8ddab33aea07133d.txt) — [versions/epsilon/art/previews/round-47-charlie-higher-posture/engine-checks-v1/test_coordinated_head.txt](../../versions/epsilon/art/previews/round-47-charlie-higher-posture/engine-checks-v1/test_coordinated_head.txt)
- [test_coordination.txt](../assets/a3/a3786b08bc01942b56c89274f41e0e4deb80b99140ae64ba6e8f912d60bf4dbd.txt) — [versions/epsilon/art/previews/round-47-charlie-higher-posture/engine-checks-v1/test_coordination.txt](../../versions/epsilon/art/previews/round-47-charlie-higher-posture/engine-checks-v1/test_coordination.txt)
- [test_directional_review.txt](../assets/0d/0d39d927689122b524591eb1b4c1ca4787dc6ac2cf98d4b6207d265a62037859.txt) — [versions/epsilon/art/previews/round-47-charlie-higher-posture/engine-checks-v1/test_directional_review.txt](../../versions/epsilon/art/previews/round-47-charlie-higher-posture/engine-checks-v1/test_directional_review.txt)
- [test_food_library.txt](../assets/3d/3db8600df09c69552b00a266aaac2389e145424b8b0ea17b2502a8ac5c455ea1.txt) — [versions/epsilon/art/previews/round-47-charlie-higher-posture/engine-checks-v1/test_food_library.txt](../../versions/epsilon/art/previews/round-47-charlie-higher-posture/engine-checks-v1/test_food_library.txt)
- [test_neck_shoulder.txt](../assets/14/143cf0612954a22d13cee636b39f862bbb1be51abceb1f1248e66bceef4c9bea.txt) — [versions/epsilon/art/previews/round-47-charlie-higher-posture/engine-checks-v1/test_neck_shoulder.txt](../../versions/epsilon/art/previews/round-47-charlie-higher-posture/engine-checks-v1/test_neck_shoulder.txt)
- [test_reference_scene.txt](../assets/80/807516a59682ccbd642ed95b4998610e4d1973eea5efa6f916dd2a98aa586c0b.txt) — [versions/epsilon/art/previews/round-47-charlie-higher-posture/engine-checks-v1/test_reference_scene.txt](../../versions/epsilon/art/previews/round-47-charlie-higher-posture/engine-checks-v1/test_reference_scene.txt)
- [test_snake_approved_head.txt](../assets/a1/a145917afdaa08cb26555b636115954fb4b908d9e4b7dce56c7a83d39eade276.txt) — [versions/epsilon/art/previews/round-47-charlie-higher-posture/engine-checks-v1/test_snake_approved_head.txt](../../versions/epsilon/art/previews/round-47-charlie-higher-posture/engine-checks-v1/test_snake_approved_head.txt)
- [test_snake_motion_path.txt](../assets/e4/e47d7de80ec0d9c021c429f3e5b843f311f566a4bae8ae713b468d68d8663fff.txt) — [versions/epsilon/art/previews/round-47-charlie-higher-posture/engine-checks-v1/test_snake_motion_path.txt](../../versions/epsilon/art/previews/round-47-charlie-higher-posture/engine-checks-v1/test_snake_motion_path.txt)
- [test_snake_rig.txt](../assets/50/508334a8d3be28520b9038b8ca4d930f55caa9d263138528f36c55d387274bc3.txt) — [versions/epsilon/art/previews/round-47-charlie-higher-posture/engine-checks-v1/test_snake_rig.txt](../../versions/epsilon/art/previews/round-47-charlie-higher-posture/engine-checks-v1/test_snake_rig.txt)
- [test_snake_skin_cloth.txt](../assets/b6/b671773153dc684c10238aa1d6db81fd089b98db194434c9618c37e8550915d9.txt) — [versions/epsilon/art/previews/round-47-charlie-higher-posture/engine-checks-v1/test_snake_skin_cloth.txt](../../versions/epsilon/art/previews/round-47-charlie-higher-posture/engine-checks-v1/test_snake_skin_cloth.txt)
- [test_sprite_lab.txt](../assets/c7/c7300ab8a5eb6731340cb4226aa99ec2b7f0718fde66276a33e8e86f3429f8e4.txt) — [versions/epsilon/art/previews/round-47-charlie-higher-posture/engine-checks-v1/test_sprite_lab.txt](../../versions/epsilon/art/previews/round-47-charlie-higher-posture/engine-checks-v1/test_sprite_lab.txt)
- [test_web_review.txt](../assets/51/5156701bfecbda56504ede79b6a7ceb00289c089b4f69d85120d384b0e9eaa62.txt) — [versions/epsilon/art/previews/round-47-charlie-higher-posture/engine-checks-v1/test_web_review.txt](../../versions/epsilon/art/previews/round-47-charlie-higher-posture/engine-checks-v1/test_web_review.txt)
- [frame-archive-v1.json](../assets/84/841df3502b42f7b4cb92b442ff509b2edd1e7a3617dc78e625d6759da7b0f0a3.json) — [versions/epsilon/art/previews/round-47-charlie-higher-posture/frame-archive-v1.json](../../versions/epsilon/art/previews/round-47-charlie-higher-posture/frame-archive-v1.json)
- [higher-posture-v1.json](../assets/37/377be1e4c151f356d468043bbdb07c79fba0403f60f6263b3c693825a3e098a3.json) — [versions/epsilon/art/previews/round-47-charlie-higher-posture/higher-posture-v1.json](../../versions/epsilon/art/previews/round-47-charlie-higher-posture/higher-posture-v1.json)
- [interactive-process-v1.txt](../assets/bd/bd4cb09bf7ebb4d0a83f89b130cf4b03af1c7d89bc5798d3b2e789f06d4665b4.txt) — [versions/epsilon/art/previews/round-47-charlie-higher-posture/interactive-process-v1.txt](../../versions/epsilon/art/previews/round-47-charlie-higher-posture/interactive-process-v1.txt)
- [interactive-v1.txt](../assets/cc/cc070854de594703c0243b723f3a719c08169e01da9cf52b7489b4a46ea2eaa8.txt) — [versions/epsilon/art/previews/round-47-charlie-higher-posture/interactive-v1.txt](../../versions/epsilon/art/previews/round-47-charlie-higher-posture/interactive-v1.txt)
- [native-frames-v1.zip](../assets/3f/3ff439bf937f6c4083f15dda4018408fc2373d6f3091dd80a69d62970c51cc95.zip) — [versions/epsilon/art/previews/round-47-charlie-higher-posture/native-frames-v1.zip](../../versions/epsilon/art/previews/round-47-charlie-higher-posture/native-frames-v1.zip)
- [profile-math-check-v1.gd](../assets/2e/2eaf170a01bacf25e40e474ad345e3ae2e6b51322f2c9c074effd826be110403.gd) — [versions/epsilon/art/previews/round-47-charlie-higher-posture/profile-math-check-v1.gd](../../versions/epsilon/art/previews/round-47-charlie-higher-posture/profile-math-check-v1.gd)
- [profile-math-check-v1.txt](../assets/d3/d3579cf60aea08c6b5a59f8d296fc8f350a386e337d978dfb64b9d6a92a0eb14.txt) — [versions/epsilon/art/previews/round-47-charlie-higher-posture/profile-math-check-v1.txt](../../versions/epsilon/art/previews/round-47-charlie-higher-posture/profile-math-check-v1.txt)
- [profile-math-check-v2.gd](../assets/00/00df994300348e5bb8dbfb0f27a11e794472e1aa5d2557dd9afcd6c54c9e6063.gd) — [versions/epsilon/art/previews/round-47-charlie-higher-posture/profile-math-check-v2.gd](../../versions/epsilon/art/previews/round-47-charlie-higher-posture/profile-math-check-v2.gd)
- [profile-math-check-v2.json](../assets/52/52797a93a6bbc2e68f9d49b23ba38efeb42c447ec316ac81e62cee7815d72888.json) — [versions/epsilon/art/previews/round-47-charlie-higher-posture/profile-math-check-v2.json](../../versions/epsilon/art/previews/round-47-charlie-higher-posture/profile-math-check-v2.json)
- [profile-math-check-v2.txt](../assets/aa/aab70b7a62b1b04795d98b25110a7d64bc50779489e1e3238937bc0c39835949.txt) — [versions/epsilon/art/previews/round-47-charlie-higher-posture/profile-math-check-v2.txt](../../versions/epsilon/art/previews/round-47-charlie-higher-posture/profile-math-check-v2.txt)
- [profile-mesh-check-v1.gd](../assets/7e/7e589e4a16cdd2098b17136c99656c7fcd87e3c269399bf1523755b149ad3217.gd) — [versions/epsilon/art/previews/round-47-charlie-higher-posture/profile-mesh-check-v1.gd](../../versions/epsilon/art/previews/round-47-charlie-higher-posture/profile-mesh-check-v1.gd)
- [profile-mesh-check-v1.json](../assets/77/7740f1dac19110aa1c3cfb467247df827df806a431b3f92ec68fa1c0f5943f60.json) — [versions/epsilon/art/previews/round-47-charlie-higher-posture/profile-mesh-check-v1.json](../../versions/epsilon/art/previews/round-47-charlie-higher-posture/profile-mesh-check-v1.json)
- [profile-mesh-check-v1.txt](../assets/4a/4a1b09e6ecc4faf3bf4c168dc70a59d10f9dd1bc2b12ac04f469630cd85b107b.txt) — [versions/epsilon/art/previews/round-47-charlie-higher-posture/profile-mesh-check-v1.txt](../../versions/epsilon/art/previews/round-47-charlie-higher-posture/profile-mesh-check-v1.txt)
- [review-checks-v1.json](../assets/98/9815d85c8320736ef51aa16d9dd29a62495fdb3ca9fe22ae0429b66528f04337.json) — [versions/epsilon/art/previews/round-47-charlie-higher-posture/review-checks-v1.json](../../versions/epsilon/art/previews/round-47-charlie-higher-posture/review-checks-v1.json)
- [review-native-run-v1.txt](../assets/56/56e2b65d0cc2fd6e8e8183be15ddfeb883b5c17277a73d5e84ceaa70f58b434e.txt) — [versions/epsilon/art/previews/round-47-charlie-higher-posture/review-native-run-v1.txt](../../versions/epsilon/art/previews/round-47-charlie-higher-posture/review-native-run-v1.txt)
- [review-native-v1.json](../assets/71/716c7a1dfdadf817d6dcd6fd393fd228edd77380f96f076f9cc6b3f906044fe1.json) — [versions/epsilon/art/previews/round-47-charlie-higher-posture/review-native-v1.json](../../versions/epsilon/art/previews/round-47-charlie-higher-posture/review-native-v1.json)
- [review-preservation-v1.json](../assets/69/698752527bd2b84b50d73cf4ed77b348628dad00f8d453900381109e3a3ffdd0.json) — [versions/epsilon/art/previews/round-47-charlie-higher-posture/review-preservation-v1.json](../../versions/epsilon/art/previews/round-47-charlie-higher-posture/review-preservation-v1.json)
- [review-run-v1.txt](../assets/8e/8ec3f0d0290deaf15eab43c9cfd5e8e2733bf2591f27ead4762cf101645f7120.txt) — [versions/epsilon/art/previews/round-47-charlie-higher-posture/review-run-v1.txt](../../versions/epsilon/art/previews/round-47-charlie-higher-posture/review-run-v1.txt)
- [review-visual-v1.json](../assets/3d/3dde943a6f204b0a07da03db3a0b489baea99fafa75a13530bd4d27b44cd3ff3.json) — [versions/epsilon/art/previews/round-47-charlie-higher-posture/review-visual-v1.json](../../versions/epsilon/art/previews/round-47-charlie-higher-posture/review-visual-v1.json)
- [suites-v1.txt](../assets/9b/9be0a250ba23d9569d19d7c57240dddb2b7607d6d28a36cf2c8b7271661e86a1.txt) — [versions/epsilon/art/previews/round-47-charlie-higher-posture/suites-v1.txt](../../versions/epsilon/art/previews/round-47-charlie-higher-posture/suites-v1.txt)
- [head_led_heading_views.gd](../assets/56/5692433145e995df566492e854d3b06638caa0d449b432148989661fa1020486.gd) — [versions/epsilon/presentation/charlie2d/head_led_heading_views.gd](../../versions/epsilon/presentation/charlie2d/head_led_heading_views.gd)
- [head_led_height_profile.gd](../assets/cc/cc896bb9212b649d0f63ddc464c9a3cc45ad2248f37382706fe2649537d31efa.gd) — [versions/epsilon/presentation/charlie2d/head_led_height_profile.gd](../../versions/epsilon/presentation/charlie2d/head_led_height_profile.gd)
- [head_led_organic_motion.gd](../assets/47/470d72f09bf50ba2ad7aa0eb971c80046c428fd3e4af34ea4cf7f585e4302ca7.gd) — [versions/epsilon/presentation/charlie2d/head_led_organic_motion.gd](../../versions/epsilon/presentation/charlie2d/head_led_organic_motion.gd)
- [head_led_palette.gdshader](../assets/b3/b3129c38e1d320f0be90dcc7800419f140ff77afa50cf81655eed60c7eb3bd8f.gdshader) — [versions/epsilon/presentation/charlie2d/head_led_palette.gdshader](../../versions/epsilon/presentation/charlie2d/head_led_palette.gdshader)
- [head_led_path.gd](../assets/b7/b7fdfd332cd41cbad28d72f789c0c12ef8dd65f50c2097a7793a38875d988d5e.gd) — [versions/epsilon/presentation/charlie2d/head_led_path.gd](../../versions/epsilon/presentation/charlie2d/head_led_path.gd)
- [head_led_rig.gd](../assets/2f/2f9a22c64dc073924bf92e201b7e96e4798efa2454c170376f2cd11ba44de5c2.gd) — [versions/epsilon/presentation/charlie2d/head_led_rig.gd](../../versions/epsilon/presentation/charlie2d/head_led_rig.gd)
- [head_led_tail_profile.gd](../assets/0f/0fe6881c1fe5465e04e3f8d21abad5950493a6bcfaed716e4dff54de354fe502.gd) — [versions/epsilon/presentation/charlie2d/head_led_tail_profile.gd](../../versions/epsilon/presentation/charlie2d/head_led_tail_profile.gd)
- [head_led_workshop.gd](../assets/4b/4bfdfe43d319c02836c3e579d350516e50523210f26c6113ed4a511176b1796a.gd) — [versions/epsilon/presentation/charlie2d/head_led_workshop.gd](../../versions/epsilon/presentation/charlie2d/head_led_workshop.gd)
- [perspective_skin.gdshader](../assets/e5/e599ae82afe940918c6eedfdcc02af793949273a651bafb9e0307ada3da9864b.gdshader) — [versions/epsilon/presentation/charlie2d/perspective_skin.gdshader](../../versions/epsilon/presentation/charlie2d/perspective_skin.gdshader)
- [capture_higher_posture.gd](../assets/80/8090917e361064b6627aa9d4c038e95f9a83b3c389c421a628ad0614bf8bb435.gd) — [versions/epsilon/tests/capture_higher_posture.gd](../../versions/epsilon/tests/capture_higher_posture.gd)
- [test_higher_posture.gd](../assets/95/957720eafb7e7f5cabc1795699bd105f49af1d178d1add5fff6bb9452b0302e3.gd) — [versions/epsilon/tests/test_higher_posture.gd](../../versions/epsilon/tests/test_higher_posture.gd)
- [charlie_higher_posture_archive.py](../assets/1a/1a850470ad8149975fc361fdec73936756b749205f5c9ee41d80887539918bb7.py) — [versions/epsilon/tools/charlie_higher_posture_archive.py](../../versions/epsilon/tools/charlie_higher_posture_archive.py)
- [encode_coordination_video.swift](../assets/7e/7e2eee6058dfde2bd698382e8e92db60d3dfec93036bf1568685a28e257a1d5a.swift) — [versions/epsilon/tools/encode_coordination_video.swift](../../versions/epsilon/tools/encode_coordination_video.swift)

## Related documentation

- [Open higher-posture prototype](../../versions/epsilon/tools/launchers/Launch-charlie-2d.command)
- [Six/ten/twelve pixel posture comparison](../../versions/epsilon/art/previews/round-47-charlie-higher-posture/review-height-detail-4x-v1.png)
- [Six versus twelve in motion](../../versions/epsilon/art/previews/round-47-charlie-higher-posture/higher-posture-v1.mp4)
- [Controls, geometry, evidence and limits](../../versions/epsilon/art/previews/round-47-charlie-higher-posture/README.md)

## Archive record

105 source files, 105 distinct file contents. [Entry metadata](../entries/r24-14-charlie-higher-posture-v1.json) · [Snapshot hashes and provenance](../index.json)
