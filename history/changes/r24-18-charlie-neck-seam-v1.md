# Charlie posterior outline and registered cream neck contact

[Main changelog](../../CHANGELOG.md) · [History guide](../README.md) · [Previous change](r24-17-charlie-east-turn-join-v1.md) · [Next change](r24-19-charlie-map-integration-v1.md)

Remove the internal painted head collar only inside actual body overlap and fit a bounded local cream transition to the selected jaw.

Status: review pending. Change date: 2026-11-29.

Files first archived on 2026-11-29. This page displays immutable snapshots; source links open working files.

## What changed

Alexandre reported a black pixel collar and misaligned jaw/belly cream. The posterior head silhouette was drawn over the continuous body, while the previous green-only feather deliberately preserved that dark ink and cream boundary. The supplied screenshot is preserved.

Pass the last34 exact projected body cross sections into the head shader. Barycentric triangle coverage gates posterior-only alpha feathering, with a1px body-rim inset and forward −0.80 to −0.12 skull-half-axis bounds. Covered internal head ink fades to reveal the actual flexible ribbon; front face and exposed combined silhouette stay unchanged. No rigid neck, source repaint, face rotation or alternative motion path is introduced.

Register eligible rear jaw cream samples to nearby ribbon sections. Smooth only the fitted excess over±4 samples, cap it at0.08×head-profile visibility and confine it to the final44px. COLOR.b carries only the excess, quantized downward for RGBA8; actual max20/255≈2.04px on the26px body. Baseline ventral occlusion still follows ground yaw; only the immediate visible-jaw contact can extend into a vertical neck.

Five native passes are retained. v1 collar-only still misaligns cream; v2 makes an overly broad beige patch; v3 review catches baseline smoothing away from the head; v4 material gate catches RGBA8 rounding of the duplicated baseline despite safe geometry/native face checks. v5 excess-only encoding passes. Truev4 snapshots were restored after a concurrent copy race and verified against recorded native hashes. All960authoritativePNGframes are CRC/SHA-archived; final8second24fps768×384H264 compares actual frozen round50 left/current right, native above/4×below.

Final independent actual-mesh checks pass14,110,027assertions/7,566poses/3,134,424triangles, zero projected/ground folds, exact ground/attachment/tip/height and zero excess outside44px or with vertical head. Native32headings/13bent focus states/6tight bends,6/12lift and1/2/3lengths pass15,970anterior pixels0RGBA/alpha differences, composite join-region alpha0differences, exactpause/sourcehashes. All18required engine suites pass;80protected baseline states remain unchanged.

Final prototype refreshed on native macOSGodot4.6.3Compatibility/M1Pro. Residual warm-body versus shaded-jaw pigment and finite authored pose changes remain for artistic review. Exact original all-angle likeness, gameplay collision/feeding and Web/phone acceptance are not established. No commit,push or deployment.

## Verification

PASS: finalv5 14,110,027checks/7,566poses/3,134,424triangles with0folds/exactgroundattachmentheight and0distant/vertical belly excess;15,970anteriornativepixels0errors/compositejoinalpha0errors/pausehashstable;18requiredsuites;80protectedstates;960CRC/SHAarchivedframes;finalH264decodedproof. Native macOSGodot4.6.3Compatibility/M1Pro workshop process5712 and cleanstartup verified. History/factory PASS:132pages,4913immutablefiles,all180changedmaintainedstatescovered. Artistic approval,exacttonalmatch,gameplay/Web/phone remain open.

```sh
python3 tools/factory.py start charlie-neck-seam-v1 --scope (owned runtime/tests/tools/media/docs/history paths)
epsilon/tools/godot.sh --headless --path epsilon --script res://tests/test_neck_seam.gd -- --revision=v5
epsilon/tools/godot.sh --path epsilon --script res://tests/capture_neck_seam.gd -- --revision=v5
SINAPS_CHECK_REPORT_DIR=epsilon/art/previews/round-51-charlie-neck-seam/engine-checks-v5 epsilon/tools/check_godot.sh
swift -module-cache-path /tmp/sinaps-2d-swift-cache epsilon/tools/encode_coordination_video.swift /tmp/sinaps-neck-seam-v5 epsilon/art/previews/round-51-charlie-neck-seam/neck-seam-v5.mp4 24
python3 epsilon/tools/charlie_neck_seam_archive.py v1/v2/v3/v4/v5 (separate invocations)
80protected source SHA256 comparisons against original task baseline
epsilon/tools/launchers/Launch-charlie-2d.command; live process/clean log verified
python3 history/tools/history.py build
python3 tools/factory.py verify --session charlie-neck-seam-v1
```

## Videos

### neck-seam-v4.mp4

<video controls preload="metadata" src="../assets/a4/a4e17186bae2dab35fc9b9ba839afca386318d2e9a01959051397535a47a37b2.mp4" poster="../assets/44/444372be1a1bc9524575174895d54f1bfee7ebd9491e3b32550b45a5d38cb708.png"></video>

[Open video](../assets/a4/a4e17186bae2dab35fc9b9ba839afca386318d2e9a01959051397535a47a37b2.mp4)

Live source: [versions/epsilon/art/previews/round-51-charlie-neck-seam/neck-seam-v4.mp4](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/neck-seam-v4.mp4)

### neck-seam-v5.mp4

<video controls preload="metadata" src="../assets/f7/f7913b6196ca609ccd365aa9a84778785a8e33da8c44b91c507d4b6069399ec7.mp4" poster="../assets/d1/d1ed160d8cd5fee1c6f76fdd760e4dd3468ebf9f8be9658718ede17e6bf2754a.png"></video>

[Open video](../assets/f7/f7913b6196ca609ccd365aa9a84778785a8e33da8c44b91c507d4b6069399ec7.mp4)

Live source: [versions/epsilon/art/previews/round-51-charlie-neck-seam/neck-seam-v5.mp4](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/neck-seam-v5.mp4)

## Images and artwork

### neck-seam-v4.proof.png

![neck-seam-v4.proof.png](../assets/44/444372be1a1bc9524575174895d54f1bfee7ebd9491e3b32550b45a5d38cb708.png)

Live source: [versions/epsilon/art/previews/round-51-charlie-neck-seam/neck-seam-v4.proof.png](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/neck-seam-v4.proof.png)

### neck-seam-v5.proof.png

![neck-seam-v5.proof.png](../assets/d1/d1ed160d8cd5fee1c6f76fdd760e4dd3468ebf9f8be9658718ede17e6bf2754a.png)

Live source: [versions/epsilon/art/previews/round-51-charlie-neck-seam/neck-seam-v5.proof.png](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/neck-seam-v5.proof.png)

### review-bent-diagonal-3x-v1.png

![review-bent-diagonal-3x-v1.png](../assets/eb/ebef60425a453966888e45c8cf0d99e93994f0a93461d08111794e2228986c12.png)

Live source: [versions/epsilon/art/previews/round-51-charlie-neck-seam/review-bent-diagonal-3x-v1.png](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/review-bent-diagonal-3x-v1.png)

### review-bent-diagonal-3x-v2.png

![review-bent-diagonal-3x-v2.png](../assets/0a/0a228fd5a82dc45abcf93ee166676eccde57234f426b1d1036407596927ed956.png)

Live source: [versions/epsilon/art/previews/round-51-charlie-neck-seam/review-bent-diagonal-3x-v2.png](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/review-bent-diagonal-3x-v2.png)

### review-bent-diagonal-3x-v3.png

![review-bent-diagonal-3x-v3.png](../assets/83/8339993f67a96202e782796345b63abbe8bf82a48f117c522a06c1cc8b0c6d8a.png)

Live source: [versions/epsilon/art/previews/round-51-charlie-neck-seam/review-bent-diagonal-3x-v3.png](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/review-bent-diagonal-3x-v3.png)

### review-bent-diagonal-3x-v4.png

![review-bent-diagonal-3x-v4.png](../assets/49/499bc72d7f393ab1761f4278ecbfa4fa0324c6212fa5f7fe05fc19f5beab6e3b.png)

Live source: [versions/epsilon/art/previews/round-51-charlie-neck-seam/review-bent-diagonal-3x-v4.png](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/review-bent-diagonal-3x-v4.png)

### review-bent-diagonal-3x-v5.png

![review-bent-diagonal-3x-v5.png](../assets/3e/3e6b8293530c353ad954f29ef113298c5af8b2f5a6bd0900b17cb76a73fe885d.png)

Live source: [versions/epsilon/art/previews/round-51-charlie-neck-seam/review-bent-diagonal-3x-v5.png](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/review-bent-diagonal-3x-v5.png)

### review-bent-transitions-v1.png

![review-bent-transitions-v1.png](../assets/f7/f7f2c22987e9f02dfabf656ccaca30a8ce033ea89731985f91b750e061fe0c23.png)

Live source: [versions/epsilon/art/previews/round-51-charlie-neck-seam/review-bent-transitions-v1.png](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/review-bent-transitions-v1.png)

### review-bent-transitions-v2.png

![review-bent-transitions-v2.png](../assets/dd/dd1cbcbb8a96395bd8c4a3f54aae7024f870a619b13cf61bf1c1a7b8243ec57a.png)

Live source: [versions/epsilon/art/previews/round-51-charlie-neck-seam/review-bent-transitions-v2.png](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/review-bent-transitions-v2.png)

### review-bent-transitions-v3.png

![review-bent-transitions-v3.png](../assets/94/94373cb6792cfb3594c8d92bbc4071c27470389015e6512b29c95ed5b4ebd80f.png)

Live source: [versions/epsilon/art/previews/round-51-charlie-neck-seam/review-bent-transitions-v3.png](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/review-bent-transitions-v3.png)

### review-bent-transitions-v4.png

![review-bent-transitions-v4.png](../assets/60/6082ddc8e22a446c15114c29ab0daae93f2bd7b740916e6cfe797086f290e9aa.png)

Live source: [versions/epsilon/art/previews/round-51-charlie-neck-seam/review-bent-transitions-v4.png](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/review-bent-transitions-v4.png)

### review-bent-transitions-v5.png

![review-bent-transitions-v5.png](../assets/78/78b89ae11529aec18e35748c478d8a7213303816ea3e39171de2dc8cda0b6738.png)

Live source: [versions/epsilon/art/previews/round-51-charlie-neck-seam/review-bent-transitions-v5.png](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/review-bent-transitions-v5.png)

### review-cardinals-4x-v1.png

![review-cardinals-4x-v1.png](../assets/82/825d40ec1ae99165ecbab47caa2a50f1a51968726a10096f4a88426462f3eb90.png)

Live source: [versions/epsilon/art/previews/round-51-charlie-neck-seam/review-cardinals-4x-v1.png](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/review-cardinals-4x-v1.png)

### review-cardinals-4x-v2.png

![review-cardinals-4x-v2.png](../assets/84/84e37e1877629445c24d209f5d91c93c847ac8fa7dcc8f282b15bec7ac6d84a0.png)

Live source: [versions/epsilon/art/previews/round-51-charlie-neck-seam/review-cardinals-4x-v2.png](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/review-cardinals-4x-v2.png)

### review-cardinals-4x-v3.png

![review-cardinals-4x-v3.png](../assets/32/32d9d0660023206048c99d8cde719ff31134f4ff2b73207ad028d0f1f4edfeb5.png)

Live source: [versions/epsilon/art/previews/round-51-charlie-neck-seam/review-cardinals-4x-v3.png](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/review-cardinals-4x-v3.png) · [versions/epsilon/art/previews/round-51-charlie-neck-seam/review-cardinals-4x-v4.png](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/review-cardinals-4x-v4.png) · [versions/epsilon/art/previews/round-51-charlie-neck-seam/review-cardinals-4x-v5.png](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/review-cardinals-4x-v5.png)

### review-directions-v1.png

![review-directions-v1.png](../assets/e5/e5015a8f875d4b6e14a9a72f6090403f3ac65a9e3cfae02b01ed8742f2bffd5f.png)

Live source: [versions/epsilon/art/previews/round-51-charlie-neck-seam/review-directions-v1.png](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/review-directions-v1.png)

### review-directions-v2.png

![review-directions-v2.png](../assets/93/93a6088a6cb1b39cbee1470c2fc828b2772a1619c9ce8d9e4721bb03129c649a.png)

Live source: [versions/epsilon/art/previews/round-51-charlie-neck-seam/review-directions-v2.png](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/review-directions-v2.png)

### review-directions-v3.png

![review-directions-v3.png](../assets/1a/1a0bacb0a823fc57ee69032fbf7d8486be88ce2039a91f576a1dbc6c27675631.png)

Live source: [versions/epsilon/art/previews/round-51-charlie-neck-seam/review-directions-v3.png](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/review-directions-v3.png) · [versions/epsilon/art/previews/round-51-charlie-neck-seam/review-directions-v4.png](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/review-directions-v4.png)

### review-directions-v5.png

![review-directions-v5.png](../assets/6b/6b9b7222ed9326de199d411500bf7e591b944304fdb5b62f97512313393535a6.png)

Live source: [versions/epsilon/art/previews/round-51-charlie-neck-seam/review-directions-v5.png](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/review-directions-v5.png)

### review-east-diagonal-4x-v1.png

![review-east-diagonal-4x-v1.png](../assets/2c/2c970de9dea3d8d235b3fa03e5471e22421d969da3992e98b33ddbd4eacab8b2.png)

Live source: [versions/epsilon/art/previews/round-51-charlie-neck-seam/review-east-diagonal-4x-v1.png](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/review-east-diagonal-4x-v1.png)

### review-east-diagonal-4x-v2.png

![review-east-diagonal-4x-v2.png](../assets/b0/b04c9b6ef8866a3ef86133ce7833a1a0082c0c6643d65649e6d38a72f7e0a3f1.png)

Live source: [versions/epsilon/art/previews/round-51-charlie-neck-seam/review-east-diagonal-4x-v2.png](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/review-east-diagonal-4x-v2.png)

### review-east-diagonal-4x-v3.png

![review-east-diagonal-4x-v3.png](../assets/0b/0bf2cdd87d9ad93a748ae1c3e6292c473d2ccc2e5b33c26c712b73c89ade341f.png)

Live source: [versions/epsilon/art/previews/round-51-charlie-neck-seam/review-east-diagonal-4x-v3.png](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/review-east-diagonal-4x-v3.png) · [versions/epsilon/art/previews/round-51-charlie-neck-seam/review-east-diagonal-4x-v4.png](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/review-east-diagonal-4x-v4.png)

### review-east-diagonal-4x-v5.png

![review-east-diagonal-4x-v5.png](../assets/d9/d96f037e6a37a152042e11361b7ff6193c6a17e4141f5190b1636588c08c23d0.png)

Live source: [versions/epsilon/art/previews/round-51-charlie-neck-seam/review-east-diagonal-4x-v5.png](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/review-east-diagonal-4x-v5.png)

### review-east-down-4x-v1.png

![review-east-down-4x-v1.png](../assets/a9/a97df7e372f0f708d9be2604ad31776d0a3903c9abebbaf432f0078d007790b7.png)

Live source: [versions/epsilon/art/previews/round-51-charlie-neck-seam/review-east-down-4x-v1.png](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/review-east-down-4x-v1.png)

### review-east-down-4x-v2.png

![review-east-down-4x-v2.png](../assets/ee/eedcecc66931bdc9ef29d690e68d3549910ec0bb866306d156ad06a314302a20.png)

Live source: [versions/epsilon/art/previews/round-51-charlie-neck-seam/review-east-down-4x-v2.png](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/review-east-down-4x-v2.png)

### review-east-down-4x-v3.png

![review-east-down-4x-v3.png](../assets/10/10050dd0e3f2b10d2a6e865f7c3ff79a500d449e69586e72f919e5621e18815e.png)

Live source: [versions/epsilon/art/previews/round-51-charlie-neck-seam/review-east-down-4x-v3.png](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/review-east-down-4x-v3.png) · [versions/epsilon/art/previews/round-51-charlie-neck-seam/review-east-down-4x-v4.png](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/review-east-down-4x-v4.png)

### review-east-down-4x-v5.png

![review-east-down-4x-v5.png](../assets/9d/9d0dc026273779218bd61ae8d8f3da3c650b05b36a8147266a0d88c9d6d042fe.png)

Live source: [versions/epsilon/art/previews/round-51-charlie-neck-seam/review-east-down-4x-v5.png](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/review-east-down-4x-v5.png)

### review-height12-4x-v1.png

![review-height12-4x-v1.png](../assets/e1/e18bbc1147746810acb767ea89f41f1105cfa189859de44dc6cd5dd4e98ca9d7.png)

Live source: [versions/epsilon/art/previews/round-51-charlie-neck-seam/review-height12-4x-v1.png](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/review-height12-4x-v1.png)

### review-height12-4x-v2.png

![review-height12-4x-v2.png](../assets/e1/e1bfd2ee1dd7fc1f0970822cb1b22fa0f238e112585963fdb2efd0730de0783f.png)

Live source: [versions/epsilon/art/previews/round-51-charlie-neck-seam/review-height12-4x-v2.png](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/review-height12-4x-v2.png)

### review-height12-4x-v3.png

![review-height12-4x-v3.png](../assets/c7/c7903a0a1e734e329eeea0cd585279572e06dc0e2d4a3bbd9c07bfe2ea15df44.png)

Live source: [versions/epsilon/art/previews/round-51-charlie-neck-seam/review-height12-4x-v3.png](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/review-height12-4x-v3.png) · [versions/epsilon/art/previews/round-51-charlie-neck-seam/review-height12-4x-v4.png](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/review-height12-4x-v4.png)

### review-height12-4x-v5.png

![review-height12-4x-v5.png](../assets/b8/b8d359ebf179ab201abebc8b3069a7f0acc5301d331fe8ed6879d77c4740464c.png)

Live source: [versions/epsilon/art/previews/round-51-charlie-neck-seam/review-height12-4x-v5.png](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/review-height12-4x-v5.png)

### review-length1-4x-v1.png

![review-length1-4x-v1.png](../assets/24/24b63468f5bec10a1fb1f2fb4f82eabc3e8f3c515cb2154d80b47a340109368b.png)

Live source: [versions/epsilon/art/previews/round-51-charlie-neck-seam/review-length1-4x-v1.png](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/review-length1-4x-v1.png)

### review-length1-4x-v2.png

![review-length1-4x-v2.png](../assets/6f/6f48f2d9692e67928a1a8971d25fb7d1f3bc14f51065b97cb2d2b3b2abaf1e1c.png)

Live source: [versions/epsilon/art/previews/round-51-charlie-neck-seam/review-length1-4x-v2.png](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/review-length1-4x-v2.png)

### review-length1-4x-v3.png

![review-length1-4x-v3.png](../assets/c7/c7925993cec04ae30366242f7713832056e155fbd63da0eb25395d5c5019b6ce.png)

Live source: [versions/epsilon/art/previews/round-51-charlie-neck-seam/review-length1-4x-v3.png](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/review-length1-4x-v3.png) · [versions/epsilon/art/previews/round-51-charlie-neck-seam/review-length1-4x-v4.png](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/review-length1-4x-v4.png)

### review-length1-4x-v5.png

![review-length1-4x-v5.png](../assets/c6/c60fa57a44a1954e8507bceb67a15d576f34f0616cd1141e150a0a5415e1623a.png)

Live source: [versions/epsilon/art/previews/round-51-charlie-neck-seam/review-length1-4x-v5.png](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/review-length1-4x-v5.png)

### review-length2-4x-v1.png

![review-length2-4x-v1.png](../assets/8a/8ac66bd873fff4867b3a67592843d480bb4f2bde51170bff284e8b99f6ae8a9a.png)

Live source: [versions/epsilon/art/previews/round-51-charlie-neck-seam/review-length2-4x-v1.png](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/review-length2-4x-v1.png)

### review-length2-4x-v2.png

![review-length2-4x-v2.png](../assets/de/de3bb5809b44a95bec419e3ef21ea269e936fcbfaf97eff35533ac1ac442b9db.png)

Live source: [versions/epsilon/art/previews/round-51-charlie-neck-seam/review-length2-4x-v2.png](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/review-length2-4x-v2.png)

### review-length2-4x-v3.png

![review-length2-4x-v3.png](../assets/1a/1a42937232bae6abbfacc737457b0d45e19fca783a1054b942a2b7fbd55671f0.png)

Live source: [versions/epsilon/art/previews/round-51-charlie-neck-seam/review-length2-4x-v3.png](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/review-length2-4x-v3.png) · [versions/epsilon/art/previews/round-51-charlie-neck-seam/review-length2-4x-v4.png](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/review-length2-4x-v4.png)

### review-length2-4x-v5.png

![review-length2-4x-v5.png](../assets/7e/7e37f0b89f5943427f58cfc3bc7eaac55df23044b895e087d8ecdfd302c489e0.png)

Live source: [versions/epsilon/art/previews/round-51-charlie-neck-seam/review-length2-4x-v5.png](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/review-length2-4x-v5.png)

### review-length3-4x-v1.png

![review-length3-4x-v1.png](../assets/03/03afb9c4c1cd6982bdf5ae5a771748406f4232db0cb4c4c9cccf21f893c3d4c5.png)

Live source: [versions/epsilon/art/previews/round-51-charlie-neck-seam/review-length3-4x-v1.png](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/review-length3-4x-v1.png)

### review-length3-4x-v2.png

![review-length3-4x-v2.png](../assets/b0/b0fe1a05888fd6c4fc67890dc68bd51b127d60c59b0a4a25380e250714838e5c.png)

Live source: [versions/epsilon/art/previews/round-51-charlie-neck-seam/review-length3-4x-v2.png](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/review-length3-4x-v2.png)

### review-length3-4x-v3.png

![review-length3-4x-v3.png](../assets/2b/2b202be9788f53c777e31bd6716fc6b9bec02954ce8a2d7e9c3d06043582a6b0.png)

Live source: [versions/epsilon/art/previews/round-51-charlie-neck-seam/review-length3-4x-v3.png](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/review-length3-4x-v3.png) · [versions/epsilon/art/previews/round-51-charlie-neck-seam/review-length3-4x-v4.png](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/review-length3-4x-v4.png)

### review-length3-4x-v5.png

![review-length3-4x-v5.png](../assets/a8/a80daaa18b9241770b6b280b3bfe5107ac6f5aeb08c57d0dd479aff23d54d241.png)

Live source: [versions/epsilon/art/previews/round-51-charlie-neck-seam/review-length3-4x-v5.png](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/review-length3-4x-v5.png)

### review-tight-bends-v1.png

![review-tight-bends-v1.png](../assets/fa/fa16e349d30b92daaa44f92725d7e42a22743fddd86f5787800de73953a27fc2.png)

Live source: [versions/epsilon/art/previews/round-51-charlie-neck-seam/review-tight-bends-v1.png](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/review-tight-bends-v1.png)

### review-tight-bends-v2.png

![review-tight-bends-v2.png](../assets/06/0638bbff4d7f5226775d3234fb2dd1c202681aa96120e806d5acbbc4cd7dbf57.png)

Live source: [versions/epsilon/art/previews/round-51-charlie-neck-seam/review-tight-bends-v2.png](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/review-tight-bends-v2.png)

### review-tight-bends-v3.png

![review-tight-bends-v3.png](../assets/74/746f41c8884dd70d93086989ca1351106d9baa12f5d43b777dc8f4258228a9f7.png)

Live source: [versions/epsilon/art/previews/round-51-charlie-neck-seam/review-tight-bends-v3.png](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/review-tight-bends-v3.png)

### review-tight-bends-v4.png

![review-tight-bends-v4.png](../assets/90/9080f4687aaa0c38757e4205515f9926233c2bda6c4147d1f22140d8be603325.png)

Live source: [versions/epsilon/art/previews/round-51-charlie-neck-seam/review-tight-bends-v4.png](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/review-tight-bends-v4.png)

### review-tight-bends-v5.png

![review-tight-bends-v5.png](../assets/31/3191bdf97d84d62ffb5d7715d5ff7a450efd839494229cc14f1fc69d360ae1af.png)

Live source: [versions/epsilon/art/previews/round-51-charlie-neck-seam/review-tight-bends-v5.png](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/review-tight-bends-v5.png)

### user-neck-seam.png

![user-neck-seam.png](../assets/f5/f50c423422b841153c3ea53cfc0915847198669aea45a8ffe9a51f449b470da6.png)

Live source: [versions/epsilon/art/previews/round-51-charlie-neck-seam/user-neck-seam.png](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/user-neck-seam.png)

## Sources, prompts and reports

- [ART-DIRECTION.md](../assets/56/5676d050702918ee83d72e1efe2ee066f7ca802319973715adb07af4e918dbcf.md.txt) — [versions/epsilon/ART-DIRECTION.md](../../versions/epsilon/ART-DIRECTION.md)
- [COORDINATION.md](../assets/67/67015b56af2a97f1992416ce90140d520e4ec9585f82035b2784578330d602c5.md.txt) — [versions/epsilon/COORDINATION.md](../../versions/epsilon/COORDINATION.md)
- [PLAN.md](../assets/41/410cf19576682304a3039a1f2c3202e0caeee28ede138687de1c5a76ccc69849.md.txt) — [versions/epsilon/PLAN.md](../../versions/epsilon/PLAN.md)
- [PRODUCTION.md](../assets/a9/a9f0ede4449333ee9c37196bb0acab69e4983017f44bcd69602f19b2280babf8.md.txt) — [versions/epsilon/PRODUCTION.md](../../versions/epsilon/PRODUCTION.md)
- [README.md](../assets/e9/e95d479a06924d0f797afbfa48b26b2d2df03bd23f52cf224f94929ae443564d.md.txt) — [versions/epsilon/README.md](../../versions/epsilon/README.md)
- [README.md](../assets/90/90deba306b2a1edc85c065473af47f39135c2541281560bedabe8e8f6173bacd.md.txt) — [versions/epsilon/art/previews/round-51-charlie-neck-seam/README.md](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/README.md)
- [baseline-head_led_palette.gdshader](../assets/68/6818df405accc6ca6510a3d827527e298baca0f7ace0e40dcbacf2d7a5fc4dfb.gdshader) — [versions/epsilon/art/previews/round-51-charlie-neck-seam/baseline-head_led_palette.gdshader](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/baseline-head_led_palette.gdshader)
- [baseline-head_led_rig.gd](../assets/19/19621b6e600df6db509b0ae24f55af6e1820b9364dcbf10a6d5c0998a502c94a.gd) — [versions/epsilon/art/previews/round-51-charlie-neck-seam/baseline-head_led_rig.gd](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/baseline-head_led_rig.gd)
- [baseline-head_led_skin.gdshader](../assets/56/56f947100716bcd8bdcaea0d64d600f20533bdfdbf9740711bddfb8405af8aca.gdshader) — [versions/epsilon/art/previews/round-51-charlie-neck-seam/baseline-head_led_skin.gdshader](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/baseline-head_led_skin.gdshader) · [versions/epsilon/art/previews/round-51-charlie-neck-seam/review-trial-v1-head_led_skin.gdshader](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/review-trial-v1-head_led_skin.gdshader)
- [test_arena_motion_path.txt](../assets/fa/fae1574f404f536abf7c90ec51885b40a7bc732f98d1a7ab9eaff5f29cffcf5e.txt) — [versions/epsilon/art/previews/round-51-charlie-neck-seam/engine-checks-v1/test_arena_motion_path.txt](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/engine-checks-v1/test_arena_motion_path.txt)
- [test_arena_motion_review.txt](../assets/37/37dee4c0ece9152430aaedad60c98ef07681b38b7ab31a5b3f8a5216df9e9762.txt) — [versions/epsilon/art/previews/round-51-charlie-neck-seam/engine-checks-v1/test_arena_motion_review.txt](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/engine-checks-v1/test_arena_motion_review.txt)
- [test_arena_review.txt](../assets/54/5487f3bc938ff236c3e03630f4dbe29561bd5f80c27d1f9a36cafc9a92b96111.txt) — [versions/epsilon/art/previews/round-51-charlie-neck-seam/engine-checks-v1/test_arena_review.txt](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/engine-checks-v1/test_arena_review.txt)
- [test_arena_review_v2.txt](../assets/e8/e8e740963c40eff6d10de0d9b5874916309f002a86d7e2046627a40ed111005f.txt) — [versions/epsilon/art/previews/round-51-charlie-neck-seam/engine-checks-v1/test_arena_review_v2.txt](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/engine-checks-v1/test_arena_review_v2.txt)
- [test_arena_review_v3.txt](../assets/3d/3dc6c69ba906b529faccc0cdc6617a84ba784573a77e3fa274c0d2b2b9dfe15e.txt) — [versions/epsilon/art/previews/round-51-charlie-neck-seam/engine-checks-v1/test_arena_review_v3.txt](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/engine-checks-v1/test_arena_review_v3.txt)
- [test_arena_review_v4.txt](../assets/24/24fc6a3546ad33e199198bca95827a539619138ebfcf18dd9460ea84121cb763.txt) — [versions/epsilon/art/previews/round-51-charlie-neck-seam/engine-checks-v1/test_arena_review_v4.txt](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/engine-checks-v1/test_arena_review_v4.txt)
- [test_coordinated_head.txt](../assets/fd/fda462acfb61ad5b889e7b71039a4b338d08f9ab50efae08e7a4e4aff2a16514.txt) — [versions/epsilon/art/previews/round-51-charlie-neck-seam/engine-checks-v1/test_coordinated_head.txt](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/engine-checks-v1/test_coordinated_head.txt)
- [test_coordination.txt](../assets/b1/b142cec91eded16267a5282aa96d0b128c83571850e03d10ea43821ccd54bc3b.txt) — [versions/epsilon/art/previews/round-51-charlie-neck-seam/engine-checks-v1/test_coordination.txt](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/engine-checks-v1/test_coordination.txt)
- [test_directional_review.txt](../assets/d3/d37d8a626169c64921f9b3df72f2a9cea83db89c001bb9c2ccc1f96b3c73b916.txt) — [versions/epsilon/art/previews/round-51-charlie-neck-seam/engine-checks-v1/test_directional_review.txt](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/engine-checks-v1/test_directional_review.txt)
- [test_food_library.txt](../assets/97/9761bcf6149346ba15a70a8719a1dd10921266b260c66dde7515c250228df5ca.txt) — [versions/epsilon/art/previews/round-51-charlie-neck-seam/engine-checks-v1/test_food_library.txt](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/engine-checks-v1/test_food_library.txt)
- [test_neck_shoulder.txt](../assets/f4/f4fd2b80fe3b3d50975a050c0263a84a73c003ed4ca3cb4836d0e92f770599e7.txt) — [versions/epsilon/art/previews/round-51-charlie-neck-seam/engine-checks-v1/test_neck_shoulder.txt](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/engine-checks-v1/test_neck_shoulder.txt)
- [test_reference_scene.txt](../assets/69/690bbd8a12ee7c04b6c933e2adab168800b726eeaa34812fbf968a10352ac386.txt) — [versions/epsilon/art/previews/round-51-charlie-neck-seam/engine-checks-v1/test_reference_scene.txt](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/engine-checks-v1/test_reference_scene.txt)
- [test_snake_approved_head.txt](../assets/29/29da78c05245ece68ce6962883e1dc72bb105cd475a2a0dbd18e6ea4c590625a.txt) — [versions/epsilon/art/previews/round-51-charlie-neck-seam/engine-checks-v1/test_snake_approved_head.txt](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/engine-checks-v1/test_snake_approved_head.txt)
- [test_snake_motion_path.txt](../assets/42/422289b76fa105c4ea249166a74657981f616c7f45fccb96a9020469b12968cf.txt) — [versions/epsilon/art/previews/round-51-charlie-neck-seam/engine-checks-v1/test_snake_motion_path.txt](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/engine-checks-v1/test_snake_motion_path.txt)
- [test_snake_rig.txt](../assets/6a/6afd46a5f033793426f2d209d6a6ef3ebf13eca41eeea215a63f3a6528f73bc0.txt) — [versions/epsilon/art/previews/round-51-charlie-neck-seam/engine-checks-v1/test_snake_rig.txt](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/engine-checks-v1/test_snake_rig.txt)
- [test_snake_skin_cloth.txt](../assets/ba/ba9de02dd8d45c39ad957dce48f717d53a39a9235afe6cc1b271f7a10e2aa824.txt) — [versions/epsilon/art/previews/round-51-charlie-neck-seam/engine-checks-v1/test_snake_skin_cloth.txt](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/engine-checks-v1/test_snake_skin_cloth.txt)
- [test_sprite_lab.txt](../assets/85/854aef861571e1bc3fd9a88f16cefd1aa33199313a8a7a8670fe7946fd0017b4.txt) — [versions/epsilon/art/previews/round-51-charlie-neck-seam/engine-checks-v1/test_sprite_lab.txt](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/engine-checks-v1/test_sprite_lab.txt)
- [test_web_review.txt](../assets/03/035d7eab14f5f6778c3a344d98579eb958524b56d3ba46fc1c64f935496c5b7a.txt) — [versions/epsilon/art/previews/round-51-charlie-neck-seam/engine-checks-v1/test_web_review.txt](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/engine-checks-v1/test_web_review.txt)
- [test_arena_motion_path.txt](../assets/5c/5cbc673b070d69f78e9b3c90fae6c4de439287c3fa8683e01d712ca4078a607d.txt) — [versions/epsilon/art/previews/round-51-charlie-neck-seam/engine-checks-v4/test_arena_motion_path.txt](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/engine-checks-v4/test_arena_motion_path.txt)
- [test_arena_motion_review.txt](../assets/c5/c5a6f560c1946e15b7b1551484151d3bf0b701e6a3ccfad651d4ff9b0d5e2ae0.txt) — [versions/epsilon/art/previews/round-51-charlie-neck-seam/engine-checks-v4/test_arena_motion_review.txt](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/engine-checks-v4/test_arena_motion_review.txt)
- [test_arena_review.txt](../assets/46/464ae1b4f6793e0cab0669aba5f0adc7a5313ab526fccb9374ee1fb97e743335.txt) — [versions/epsilon/art/previews/round-51-charlie-neck-seam/engine-checks-v4/test_arena_review.txt](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/engine-checks-v4/test_arena_review.txt)
- [test_arena_review_v2.txt](../assets/89/89fa0ce553bd785a7ea1cc20365fa54d984442fedfe8f53295c02b84a02f23cb.txt) — [versions/epsilon/art/previews/round-51-charlie-neck-seam/engine-checks-v4/test_arena_review_v2.txt](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/engine-checks-v4/test_arena_review_v2.txt)
- [test_arena_review_v3.txt](../assets/ab/abf1a4be23635946d6d185a8a1c925dc87a3254d51a09196b176086c630ae817.txt) — [versions/epsilon/art/previews/round-51-charlie-neck-seam/engine-checks-v4/test_arena_review_v3.txt](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/engine-checks-v4/test_arena_review_v3.txt)
- [test_arena_review_v4.txt](../assets/64/6461e2f3692df16cf22fedf905c522e6be59eb001c9496496959adacec19a82e.txt) — [versions/epsilon/art/previews/round-51-charlie-neck-seam/engine-checks-v4/test_arena_review_v4.txt](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/engine-checks-v4/test_arena_review_v4.txt)
- [test_coordinated_head.txt](../assets/38/38276a35e31bd69590146d2d61e256c0aebdd9dafdce7561991b0490038bd862.txt) — [versions/epsilon/art/previews/round-51-charlie-neck-seam/engine-checks-v4/test_coordinated_head.txt](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/engine-checks-v4/test_coordinated_head.txt)
- [test_coordination.txt](../assets/2a/2a0367988000e9cf284176ea9a36f4b30e23c87af32ceeeeb54d8640b72a2685.txt) — [versions/epsilon/art/previews/round-51-charlie-neck-seam/engine-checks-v4/test_coordination.txt](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/engine-checks-v4/test_coordination.txt)
- [test_directional_review.txt](../assets/ec/ecf0374d69e81e5b31882af4700319cd62cad5a5aafee2b569335c49a2a95172.txt) — [versions/epsilon/art/previews/round-51-charlie-neck-seam/engine-checks-v4/test_directional_review.txt](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/engine-checks-v4/test_directional_review.txt)
- [test_food_library.txt](../assets/36/365f9e8198d23c477248c4abf469cec861a6c2d02c871bb372528ef7fc60252d.txt) — [versions/epsilon/art/previews/round-51-charlie-neck-seam/engine-checks-v4/test_food_library.txt](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/engine-checks-v4/test_food_library.txt)
- [test_neck_shoulder.txt](../assets/91/91c5e6f53c18a1850022ad7e67a75743d874a12c6e6bbc6e95555058b7de5ba7.txt) — [versions/epsilon/art/previews/round-51-charlie-neck-seam/engine-checks-v4/test_neck_shoulder.txt](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/engine-checks-v4/test_neck_shoulder.txt)
- [test_reference_scene.txt](../assets/bb/bb6e081825f1c873442781415aa5e6c689c62cb9ab0e15018dfa47c6f4ccd3d5.txt) — [versions/epsilon/art/previews/round-51-charlie-neck-seam/engine-checks-v4/test_reference_scene.txt](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/engine-checks-v4/test_reference_scene.txt)
- [test_snake_approved_head.txt](../assets/48/48dc0745b6275a3bd920dc0262e90e6ea34fdfac24bcb30ae20b6a1bc3a0b860.txt) — [versions/epsilon/art/previews/round-51-charlie-neck-seam/engine-checks-v4/test_snake_approved_head.txt](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/engine-checks-v4/test_snake_approved_head.txt)
- [test_snake_motion_path.txt](../assets/7b/7bdbabc71d98283be42466583a909c8d4c03d4382a093b05025b64cc99197968.txt) — [versions/epsilon/art/previews/round-51-charlie-neck-seam/engine-checks-v4/test_snake_motion_path.txt](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/engine-checks-v4/test_snake_motion_path.txt)
- [test_snake_rig.txt](../assets/76/764bdb74d023efba62cdfa8451a30e341d51701877b3cd2336238588fb761405.txt) — [versions/epsilon/art/previews/round-51-charlie-neck-seam/engine-checks-v4/test_snake_rig.txt](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/engine-checks-v4/test_snake_rig.txt)
- [test_snake_skin_cloth.txt](../assets/1e/1e0460f05714c0f71582962ddbf749b43ca59555541dd369300d19b447d35bc8.txt) — [versions/epsilon/art/previews/round-51-charlie-neck-seam/engine-checks-v4/test_snake_skin_cloth.txt](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/engine-checks-v4/test_snake_skin_cloth.txt)
- [test_sprite_lab.txt](../assets/5e/5e444908d4a304eb5ed38d243876d1229aa8681e23b60507ce8e4e2a5e3cfee7.txt) — [versions/epsilon/art/previews/round-51-charlie-neck-seam/engine-checks-v4/test_sprite_lab.txt](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/engine-checks-v4/test_sprite_lab.txt)
- [test_web_review.txt](../assets/ac/acfbedeb220871dbeea985c1e5633a2865cf07a5ad802f2a5472290877f79df7.txt) — [versions/epsilon/art/previews/round-51-charlie-neck-seam/engine-checks-v4/test_web_review.txt](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/engine-checks-v4/test_web_review.txt)
- [test_arena_motion_path.txt](../assets/0a/0a8854e2b9daa55a033a7fa083a0d6ed4a8079ca3f6a7922f859feb5f02ac305.txt) — [versions/epsilon/art/previews/round-51-charlie-neck-seam/engine-checks-v5/test_arena_motion_path.txt](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/engine-checks-v5/test_arena_motion_path.txt)
- [test_arena_motion_review.txt](../assets/c7/c76a7c6cb1e6668a1c45812ed9a77417bdfaefb3622d3e31340b066694d4af42.txt) — [versions/epsilon/art/previews/round-51-charlie-neck-seam/engine-checks-v5/test_arena_motion_review.txt](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/engine-checks-v5/test_arena_motion_review.txt)
- [test_arena_review.txt](../assets/6a/6a33b05f03064d5aa9d50b43db38c1128d1ba247bcc9415031c88b939d272eea.txt) — [versions/epsilon/art/previews/round-51-charlie-neck-seam/engine-checks-v5/test_arena_review.txt](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/engine-checks-v5/test_arena_review.txt)
- [test_arena_review_v2.txt](../assets/c5/c511433407a0129ed4c32617dd93250d8391b73237c5bdb3b7641f446e018b52.txt) — [versions/epsilon/art/previews/round-51-charlie-neck-seam/engine-checks-v5/test_arena_review_v2.txt](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/engine-checks-v5/test_arena_review_v2.txt)
- [test_arena_review_v3.txt](../assets/a1/a197e293a770150c842fd63a766da766e951f35b1ccb7ebb0b5ea868fc464d75.txt) — [versions/epsilon/art/previews/round-51-charlie-neck-seam/engine-checks-v5/test_arena_review_v3.txt](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/engine-checks-v5/test_arena_review_v3.txt)
- [test_arena_review_v4.txt](../assets/2e/2e867aae93ce7eb7cbeb81a414c144f8034a19af2ee752912dce52e030e6901e.txt) — [versions/epsilon/art/previews/round-51-charlie-neck-seam/engine-checks-v5/test_arena_review_v4.txt](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/engine-checks-v5/test_arena_review_v4.txt)
- [test_coordinated_head.txt](../assets/f7/f7af9e7ed43869f4a36a98876157b4a993c0ee2d5b621507dcab98778fd87e30.txt) — [versions/epsilon/art/previews/round-51-charlie-neck-seam/engine-checks-v5/test_coordinated_head.txt](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/engine-checks-v5/test_coordinated_head.txt)
- [test_coordination.txt](../assets/9e/9e636edfe2bdbd9fd96816726bae1e58a83f97943522c91ad4064a551954779a.txt) — [versions/epsilon/art/previews/round-51-charlie-neck-seam/engine-checks-v5/test_coordination.txt](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/engine-checks-v5/test_coordination.txt)
- [test_directional_review.txt](../assets/33/33c26181cb79a46aa8214bdd9c5081934b2a047bdbcd12e5d7b75288130cc012.txt) — [versions/epsilon/art/previews/round-51-charlie-neck-seam/engine-checks-v5/test_directional_review.txt](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/engine-checks-v5/test_directional_review.txt)
- [test_food_library.txt](../assets/86/86863979f39ccb63507471515d8dcc8aacb42c22e54b6dbf57c6f9ba78563981.txt) — [versions/epsilon/art/previews/round-51-charlie-neck-seam/engine-checks-v5/test_food_library.txt](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/engine-checks-v5/test_food_library.txt)
- [test_neck_shoulder.txt](../assets/7e/7e5836a59f8bfb651f90fe963c3d542e7fc99844f0707836b2ec393f21454624.txt) — [versions/epsilon/art/previews/round-51-charlie-neck-seam/engine-checks-v5/test_neck_shoulder.txt](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/engine-checks-v5/test_neck_shoulder.txt)
- [test_reference_scene.txt](../assets/81/81f16a058e25ccbf016a04a8599165483ce0f06057a93b33f235f129c9f574d4.txt) — [versions/epsilon/art/previews/round-51-charlie-neck-seam/engine-checks-v5/test_reference_scene.txt](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/engine-checks-v5/test_reference_scene.txt)
- [test_snake_approved_head.txt](../assets/6f/6fe07a05456c2a2d1e7e2cf93f423fb755371ba239931b58ef3148de047fe2af.txt) — [versions/epsilon/art/previews/round-51-charlie-neck-seam/engine-checks-v5/test_snake_approved_head.txt](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/engine-checks-v5/test_snake_approved_head.txt)
- [test_snake_motion_path.txt](../assets/9b/9b13c4c7add9c308466c92f3ab2b9103cf23bf93fd79fbc2a5105e260ec80c52.txt) — [versions/epsilon/art/previews/round-51-charlie-neck-seam/engine-checks-v5/test_snake_motion_path.txt](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/engine-checks-v5/test_snake_motion_path.txt)
- [test_snake_rig.txt](../assets/bd/bd7bd743508f7be33b5a7505e3da50a343c67bff7ea2f0ac47dbfe21e7ec9fbe.txt) — [versions/epsilon/art/previews/round-51-charlie-neck-seam/engine-checks-v5/test_snake_rig.txt](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/engine-checks-v5/test_snake_rig.txt)
- [test_snake_skin_cloth.txt](../assets/de/de5b4be58e0ff50bfbbaeef8312663aec32e8dd9328f2db4aa50778ee4fe46bf.txt) — [versions/epsilon/art/previews/round-51-charlie-neck-seam/engine-checks-v5/test_snake_skin_cloth.txt](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/engine-checks-v5/test_snake_skin_cloth.txt)
- [test_sprite_lab.txt](../assets/8f/8f6253aacf3e58797ca392b9761b673366920edde91ecfc64703dd73e448921f.txt) — [versions/epsilon/art/previews/round-51-charlie-neck-seam/engine-checks-v5/test_sprite_lab.txt](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/engine-checks-v5/test_sprite_lab.txt)
- [test_web_review.txt](../assets/47/47369cb86bad58c819ad2422c9e2572649c9aca406f47ae2b565d35c639e022f.txt) — [versions/epsilon/art/previews/round-51-charlie-neck-seam/engine-checks-v5/test_web_review.txt](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/engine-checks-v5/test_web_review.txt)
- [frame-archive-v1.json](../assets/04/04a319b0bcfc347c7fa309e9ab690f0d69ba81f385668852d94c00cce3a5f1f3.json) — [versions/epsilon/art/previews/round-51-charlie-neck-seam/frame-archive-v1.json](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/frame-archive-v1.json)
- [frame-archive-v2.json](../assets/8d/8d3b3192e1607b51b4e62564e2328802b4b73021ceaac817eb7a0f7712a61cc2.json) — [versions/epsilon/art/previews/round-51-charlie-neck-seam/frame-archive-v2.json](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/frame-archive-v2.json)
- [frame-archive-v3.json](../assets/94/946418d80784382a1ef6209689c81c12e540e4e6fd052b5ade5f68aa5ec3d130.json) — [versions/epsilon/art/previews/round-51-charlie-neck-seam/frame-archive-v3.json](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/frame-archive-v3.json)
- [frame-archive-v4.json](../assets/f4/f4d0a6cc16b22f758c7becd2877f12576cd1dead398afeec6a261c79c8748ba9.json) — [versions/epsilon/art/previews/round-51-charlie-neck-seam/frame-archive-v4.json](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/frame-archive-v4.json)
- [frame-archive-v5.json](../assets/5c/5c37f4b894b7bfe697f49d6d6a9e25f900654694d6db060579d20498344556fb.json) — [versions/epsilon/art/previews/round-51-charlie-neck-seam/frame-archive-v5.json](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/frame-archive-v5.json)
- [native-frames-v1.zip](../assets/b3/b38fb7f38dbb51d3231852e9d49168b779ab94a6b08f071cb18a0cde0380f548.zip) — [versions/epsilon/art/previews/round-51-charlie-neck-seam/native-frames-v1.zip](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/native-frames-v1.zip)
- [native-frames-v2.zip](../assets/86/862a0958e49f44a9b54bc66f91033eaf5a93471188fa0b88a7abec77c9bf140e.zip) — [versions/epsilon/art/previews/round-51-charlie-neck-seam/native-frames-v2.zip](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/native-frames-v2.zip)
- [native-frames-v3.zip](../assets/ce/ce359b177cf9f30a7993754e09c20db57c1a6bda04f288a107daa8a8dcd5ab1b.zip) — [versions/epsilon/art/previews/round-51-charlie-neck-seam/native-frames-v3.zip](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/native-frames-v3.zip)
- [native-frames-v4.zip](../assets/89/89fb994243f31550282706aac1de237e4794e738f32b2ac5139cfc37358c62f2.zip) — [versions/epsilon/art/previews/round-51-charlie-neck-seam/native-frames-v4.zip](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/native-frames-v4.zip)
- [native-frames-v5.zip](../assets/ab/ab19e89d4099550da7bf3de06216e1cbad939191e7cbed78b47d07ce997f9cf3.zip) — [versions/epsilon/art/previews/round-51-charlie-neck-seam/native-frames-v5.zip](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/native-frames-v5.zip)
- [neck-seam-v4.json](../assets/b1/b1848fa4579aa64e44161965c082a4ec24fc9c2d6cbed1b709709034c3e7c4ed.json) — [versions/epsilon/art/previews/round-51-charlie-neck-seam/neck-seam-v4.json](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/neck-seam-v4.json)
- [neck-seam-v5.json](../assets/69/694b45119f9e9f6fdfd94662ba503225c6cbd4a56c68ce81c926f8a03aacc4eb.json) — [versions/epsilon/art/previews/round-51-charlie-neck-seam/neck-seam-v5.json](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/neck-seam-v5.json)
- [preservation-v1.json](../assets/eb/eba12b41a9f981ec09a3617c5b48b51c7ca126fbe515abafed1c1ec645bb398f.json) — [versions/epsilon/art/previews/round-51-charlie-neck-seam/preservation-v1.json](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/preservation-v1.json)
- [review-checks-v1.json](../assets/66/66de6a37a15d38fc0d30eacc6cdda11a41b5ed4cb883c0b2c0365d2220ebc0a4.json) — [versions/epsilon/art/previews/round-51-charlie-neck-seam/review-checks-v1.json](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/review-checks-v1.json)
- [review-checks-v1.txt](../assets/26/26ad19b338d2217e796751525a74279e030c3737f3b0e4e12cb0656d4070296d.txt) — [versions/epsilon/art/previews/round-51-charlie-neck-seam/review-checks-v1.txt](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/review-checks-v1.txt)
- [review-checks-v4.json](../assets/d1/d1ba9f1e15c19b9ba3339c751e57923e9ae1d1a94141328555cae6892969f585.json) — [versions/epsilon/art/previews/round-51-charlie-neck-seam/review-checks-v4.json](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/review-checks-v4.json)
- [review-checks-v4.txt](../assets/e3/e3754588461d357cc6985a26be0a723e12774a98a97e678cf8013c4918ea6b36.txt) — [versions/epsilon/art/previews/round-51-charlie-neck-seam/review-checks-v4.txt](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/review-checks-v4.txt)
- [review-checks-v5.json](../assets/e6/e67de433d404e54adfd3e50b8393d4ae583d59a4ecc0c48adc44a903837d8607.json) — [versions/epsilon/art/previews/round-51-charlie-neck-seam/review-checks-v5.json](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/review-checks-v5.json)
- [review-checks-v5.txt](../assets/16/16035c5fedc1542d994e1e16a0f83f973e990cc0bd683bd331f4da175a783d93.txt) — [versions/epsilon/art/previews/round-51-charlie-neck-seam/review-checks-v5.txt](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/review-checks-v5.txt)
- [review-native-v1.json](../assets/e4/e4c03490b8f3e13190cc70d88ffa6404d1cb0644ea475faae6018f7abc1baca1.json) — [versions/epsilon/art/previews/round-51-charlie-neck-seam/review-native-v1.json](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/review-native-v1.json)
- [review-native-v1.txt](../assets/f2/f2755e05098463c0e044a17e7f6efe02ab6aeb785a31e443d546bac646abd3df.txt) — [versions/epsilon/art/previews/round-51-charlie-neck-seam/review-native-v1.txt](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/review-native-v1.txt)
- [review-native-v2.json](../assets/a2/a24933e52f63972b47391879daf5c170c44a01541147e3474d96353f2b477212.json) — [versions/epsilon/art/previews/round-51-charlie-neck-seam/review-native-v2.json](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/review-native-v2.json)
- [review-native-v2.txt](../assets/33/3395ec0fd37745f64b961a82201821fb26b8d124a3af6bb6f67a7cf36f986043.txt) — [versions/epsilon/art/previews/round-51-charlie-neck-seam/review-native-v2.txt](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/review-native-v2.txt)
- [review-native-v3.json](../assets/5a/5a33ad3739b1a651ca5332c4ca1458d5149b7233d2c8a11785eb0fc11bf20374.json) — [versions/epsilon/art/previews/round-51-charlie-neck-seam/review-native-v3.json](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/review-native-v3.json)
- [review-native-v3.txt](../assets/48/486b04ada81dbc1d09bddc3b6322ecc35fde36646c89f3b45665a77c48d8ce1c.txt) — [versions/epsilon/art/previews/round-51-charlie-neck-seam/review-native-v3.txt](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/review-native-v3.txt)
- [review-native-v4.json](../assets/db/db53e4255577876ab2541b1bf90fc7d5f1c86ca42f3d1209cb2347a9eb34c249.json) — [versions/epsilon/art/previews/round-51-charlie-neck-seam/review-native-v4.json](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/review-native-v4.json)
- [review-native-v4.txt](../assets/94/9487b11ae7b58e2f5a388e7ffb9b793db174d29bdff3d293e5d8bc51cc74e465.txt) — [versions/epsilon/art/previews/round-51-charlie-neck-seam/review-native-v4.txt](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/review-native-v4.txt)
- [review-native-v5.json](../assets/47/47e0d49a98494de0b6a66fbc85f2014fa7b7699dc497a878b11fbbcaf11760e6.json) — [versions/epsilon/art/previews/round-51-charlie-neck-seam/review-native-v5.json](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/review-native-v5.json)
- [review-native-v5.txt](../assets/d4/d4dcde2fa486a64e967a8020f1a52837c05a4c926c5bec8892c1d2401980b085.txt) — [versions/epsilon/art/previews/round-51-charlie-neck-seam/review-native-v5.txt](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/review-native-v5.txt)
- [review-trial-v1-head_led_palette.gdshader](../assets/8a/8a0143caabba2b36ba55c124d6fa42f6607c62dda5221a5479289c2190f4e61c.gdshader) — [versions/epsilon/art/previews/round-51-charlie-neck-seam/review-trial-v1-head_led_palette.gdshader](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/review-trial-v1-head_led_palette.gdshader) · [versions/epsilon/art/previews/round-51-charlie-neck-seam/review-trial-v2-head_led_palette.gdshader](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/review-trial-v2-head_led_palette.gdshader) · [versions/epsilon/art/previews/round-51-charlie-neck-seam/review-trial-v3-head_led_palette.gdshader](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/review-trial-v3-head_led_palette.gdshader)
- [review-trial-v1-head_led_rig.gd](../assets/43/43243c5a51886a4a1dacb0f4a578f5a89c62b8b95cf259e468e1c3c94a3f6734.gd) — [versions/epsilon/art/previews/round-51-charlie-neck-seam/review-trial-v1-head_led_rig.gd](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/review-trial-v1-head_led_rig.gd)
- [review-trial-v2-head_led_rig.gd](../assets/10/10106ff3b88461cf7c5050f485c0e82c0a9262467249ee9c58dba5b593e78e02.gd) — [versions/epsilon/art/previews/round-51-charlie-neck-seam/review-trial-v2-head_led_rig.gd](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/review-trial-v2-head_led_rig.gd)
- [review-trial-v2-head_led_skin.gdshader](../assets/cf/cf7eaaecec0dc71ecd0f247d4f1f871daf9fbdcc0bc72d2519c9d94c5dfcae78.gdshader) — [versions/epsilon/art/previews/round-51-charlie-neck-seam/review-trial-v2-head_led_skin.gdshader](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/review-trial-v2-head_led_skin.gdshader)
- [review-trial-v3-head_led_rig.gd](../assets/cc/ccc4ed41c9f835efdab5b2d7460af15df85973ce99b71c7b1a8cc9d11abadf9d.gd) — [versions/epsilon/art/previews/round-51-charlie-neck-seam/review-trial-v3-head_led_rig.gd](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/review-trial-v3-head_led_rig.gd)
- [review-trial-v3-head_led_skin.gdshader](../assets/92/92eaff34ea68df60599bc06b07e24b5b414a6177cce071d290463753ba46caf8.gdshader) — [versions/epsilon/art/previews/round-51-charlie-neck-seam/review-trial-v3-head_led_skin.gdshader](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/review-trial-v3-head_led_skin.gdshader)
- [review-trial-v4-head_led_palette.gdshader](../assets/15/15cc1aa2914a275b4c271f53d7341dd9283f15a8c8c0f5f52d311a6e3a3c2ae4.gdshader) — [versions/epsilon/art/previews/round-51-charlie-neck-seam/review-trial-v4-head_led_palette.gdshader](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/review-trial-v4-head_led_palette.gdshader) · [versions/epsilon/presentation/charlie2d/head_led_palette.gdshader](../../versions/epsilon/presentation/charlie2d/head_led_palette.gdshader)
- [review-trial-v4-head_led_rig.gd](../assets/d4/d4f814adda1c02ee996e07984d10704f39660918039c3d804d26dc4514cc00b6.gd) — [versions/epsilon/art/previews/round-51-charlie-neck-seam/review-trial-v4-head_led_rig.gd](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/review-trial-v4-head_led_rig.gd)
- [review-trial-v4-head_led_skin.gdshader](../assets/89/8998f0f7d51762deada4083f713efbe41b7121d651b151c2734e21fb049efc3a.gdshader) — [versions/epsilon/art/previews/round-51-charlie-neck-seam/review-trial-v4-head_led_skin.gdshader](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/review-trial-v4-head_led_skin.gdshader)
- [review-trial-v4-test_neck_seam.gd](../assets/43/43dbf371ae66c73510a4877c53e0c34cf9f488fd288fcb79821e58b3ba135771.gd) — [versions/epsilon/art/previews/round-51-charlie-neck-seam/review-trial-v4-test_neck_seam.gd](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/review-trial-v4-test_neck_seam.gd)
- [review-v4-quantization-diagnosis.json](../assets/06/06388637e92e2856061f3dc62464edce33e0ad21902f1f22fa2c05ab4aafbb67.json) — [versions/epsilon/art/previews/round-51-charlie-neck-seam/review-v4-quantization-diagnosis.json](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/review-v4-quantization-diagnosis.json)
- [review-visual-v1.json](../assets/0d/0d755f81a09a7e3d7c88269c6cb8c0289f3c92e78069d8c0d8d61bb22f42265a.json) — [versions/epsilon/art/previews/round-51-charlie-neck-seam/review-visual-v1.json](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/review-visual-v1.json)
- [review-visual-v2.json](../assets/24/24f00e466aa59eb98bfc9b361d41bdd88dc930f45610eb4a823f6cc66f58f0ae.json) — [versions/epsilon/art/previews/round-51-charlie-neck-seam/review-visual-v2.json](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/review-visual-v2.json)
- [review-visual-v3.json](../assets/4c/4c79d5e8a269e7c4b7e285cb4c549f24bf0c2e268d2ddc0947215e9464247a40.json) — [versions/epsilon/art/previews/round-51-charlie-neck-seam/review-visual-v3.json](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/review-visual-v3.json)
- [review-visual-v4.json](../assets/cb/cba216a0ac6b6cb2d48761b40ba298080f9ec936d1012d31a9ba18560ffb2d58.json) — [versions/epsilon/art/previews/round-51-charlie-neck-seam/review-visual-v4.json](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/review-visual-v4.json)
- [review-visual-v5.json](../assets/8a/8a30a5487832b7b3ca09791774571d621b398531468090ba23d333053f3d3b59.json) — [versions/epsilon/art/previews/round-51-charlie-neck-seam/review-visual-v5.json](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/review-visual-v5.json)
- [suites-v1.txt](../assets/70/706e9b0e640efe0dd14de5c539141d942c7b4e83b6f04ce02ad02b97b5450965.txt) — [versions/epsilon/art/previews/round-51-charlie-neck-seam/suites-v1.txt](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/suites-v1.txt)
- [suites-v4.txt](../assets/d4/d47af5037929c3cd8b92b5d79214abd0acf64803c1055067fc0b998b58250587.txt) — [versions/epsilon/art/previews/round-51-charlie-neck-seam/suites-v4.txt](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/suites-v4.txt)
- [suites-v5.txt](../assets/72/7229e46ad6abbcfabaaec48bfc3c600641bb7d8cc0a7c7e7f8f6d24d412e4054.txt) — [versions/epsilon/art/previews/round-51-charlie-neck-seam/suites-v5.txt](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/suites-v5.txt)
- [head_led_rig.gd](../assets/e9/e9c9c85002080d8ca59e3edc9a3c1c51d052b3b1cd27b0bb3c5c1d180382aaa1.gd) — [versions/epsilon/presentation/charlie2d/head_led_rig.gd](../../versions/epsilon/presentation/charlie2d/head_led_rig.gd)
- [head_led_skin.gdshader](../assets/c9/c9b1a095febbe4c30d9447d8359487cb2bfef172cf35cc66465b953c80767147.gdshader) — [versions/epsilon/presentation/charlie2d/head_led_skin.gdshader](../../versions/epsilon/presentation/charlie2d/head_led_skin.gdshader)
- [capture_neck_seam.gd](../assets/28/2851ad53a92ff5584090934b7e5ceae95e820cd98cd2f53e67a234285f2779fc.gd) — [versions/epsilon/tests/capture_neck_seam.gd](../../versions/epsilon/tests/capture_neck_seam.gd)
- [test_neck_seam.gd](../assets/21/215477382c2dc28f7d482cf0fc01c435dacb65b4d297fab669688ff359715dbd.gd) — [versions/epsilon/tests/test_neck_seam.gd](../../versions/epsilon/tests/test_neck_seam.gd)
- [charlie_neck_seam_archive.py](../assets/2d/2dd05d099cfcede1e30801ba3e0c87330bacabb2f6494ca1b1230d0330e3107c.py) — [versions/epsilon/tools/charlie_neck_seam_archive.py](../../versions/epsilon/tools/charlie_neck_seam_archive.py)

## Related documentation

- [Final native before/after turns](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/neck-seam-v5.mp4)
- [Diagonal join close-ups](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/review-east-diagonal-4x-v5.png)
- [Independent final visual review](../../versions/epsilon/art/previews/round-51-charlie-neck-seam/review-visual-v5.json)

## Archive record

180 source files, 167 distinct file contents. [Entry metadata](../entries/r24-18-charlie-neck-seam-v1.json) · [Snapshot hashes and provenance](../index.json)
