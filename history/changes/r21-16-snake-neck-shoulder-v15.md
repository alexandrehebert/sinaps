# Snake v15: round the shoulder join beneath the head

[Main changelog](../../CHANGELOG.md) · [History guide](../README.md) · [Previous change](r21-15-snake-shared-bandana-master-v14.md) · [Next change](r21-17-right-neck-paint-study-v16.md)

Seat the neck in a covered skull section, tuck its ribbon under the painted contour, and retain bulk through tight bends.

Status: review pending. Change date: 2026-11-29.

Files first archived on 2026-11-29. This page displays immutable snapshots; source links open working files.

## What changed

Alexandre identified an angular neck below right/up-facing heads and green fragments beside the bandana. Static straight-rail reproduction ruled out turn speed as the cause of that shoulder shape. At 315 degrees the old landmark's skull section spanned transverse -21 to +1 px while the body spanned -14 to +15.5 px, exposing 45 opaque body pixels in the intended overlap. The opposite 150-degree pose had none.

Preserve the artwork landmark as authored_socket and derive a covered shoulder section 6-12 px farther inside the skull. Apply the smallest transverse correction that contains the neck width; centering the whole tall profile cranium would move the belly away from the throat. Exact authored head paintings remain in their original positions. A registered skull-alpha mask tucks the body under the posterior contour over the last four pixels before the original landmark. It is independent of bandana visibility.

The moving neck uses a cubic curve with a continuous analytic entrance handle and section frames derived from its nominal derivative. Its start is at most 68 px behind the head and never behind the held tail/body join; the existing skin-color calibration remains within the final 50 px. Tight bends compress only the inner half and shift the projected section outward, preserving outer bulk. Straight sections, the entrance, the covered seat and held join retain full width. Head direction timing, source distance, growth texture phase and approved source pixels are preserved.

Independent testing rejected several broader curve fixes: the first derivative-correct cubic folded exposed skin, symmetric curvature caps created thin necks, and candidate-handle searches risked temporal switching. The selected runtime has no discrete or soft per-frame winner search. The final full-opaque-edge audit finds zero exposed reversals, with seven reversed quads remaining at the masked skull port. The minimum tested exposed projected width is 0.739 of nominal, about 22 px, rather than the roughly 14-17 px of rejected symmetric candidates. Reports retain those distinctions.

V15 garment exports remove 510 green-hue/edge pixels and 122 disconnected non-gold pixels from the v14 extraction. All 975 original gold-class pixels and every kept fabric RGBA value are retained. No original head, cloth painting or prompt was redrawn. The first cleanup lost two disconnected gold pixels and is retained as a failed trial; the final cleanup preserves them. Raw layer reconstruction checks all 819,200 RGBA pixels within one byte.

All 18 Godot suites pass. The new regression checks 3,648 source-alpha samples, 1,212 poses, 29,972 width sections and 379 nearby-time frame/growth pairs. Maximum nominal frame/end-tangent errors are 0.130/0.124 degrees. Entrance width step is zero; the maximum sampled nominal point step is 0.013464 px and exposed width step 0.000990. A separate width reset at the masked port is explicitly covered. The full runner caught a typed-array fixture error despite Godot returning zero; the fixture was corrected and the complete suite rerun without script or engine errors.

Final native readback covers 187 combined authored/midpoint, curved, feeding and short-body poses, with no changes across 128,886 protected face/muzzle samples. Across 32 static headings, the same original authored overlap regions now contain zero protruding opaque body pixels, including the 315-degree reduction from 45 to zero. Profile cream boundaries and centers remain within 2 px. Matched right/left comparisons, isolated layers, four former worst bend states, representative replay frames and the decoded movie proof were inspected at the approved 48 px cell scale. The 876-frame replay covers both turn orders with feeding, growth and the stopped hold.

Independent workers handled garment provenance/cleanup and geometry regression, with a separate read-only review of the curve contract. The coordinator integrated the result, ran native and full-suite checks, and owns documentation/history. Two accessible feedback screenshots are retained; the third attachment's temporary path was unavailable by recording time. Temporary movie frames are encoding intermediates; source sheets, useful trial reports, final native PNGs, movie, proof and verification reports are retained. Artistic approval, arbitrary live steering/collision integration, packaged Web and real-phone validation remain open. No commit, push or deployment was requested or performed.

## Verification

All 18 Godot suites, 187 native combined poses, 32 static shoulder headings, 32 profile headings, four former worst-bend closeups and 27 history/factory tooling tests passed. The full-opaque-edge audit has zero exposed folds and seven covered-port geometric reversals, explicitly distinguished. Original overlap exposure is zero over all 32 headings; approved East source pixels and original head turn timing remain checked. Profile light boundaries/centers remain within 2 px. The 640 x 320 H.264 movie has 876 frames at 24 fps, 36.5 seconds, with dimensions/duration/decoded proof verified. Native checks ran on macOS Godot 4.6.3 at 48 px cells outside the sandbox. History build and the scoped factory gate passed. Artistic approval and gameplay/Web/phone acceptance remain open.

```sh
epsilon/tools/godot.sh --headless --path epsilon --script res://tools/clean_neck_shoulder_cloth.gd
epsilon/tools/godot.sh --headless --path epsilon --script res://tools/inspect_neck_shoulder_cloth.gd -- --verify-v15
epsilon/tools/godot.sh --headless --path epsilon --script res://tests/test_neck_shoulder.gd
SINAPS_CHECK_REPORT_DIR=epsilon/art/previews/round-34-neck-shoulder/engine-checks epsilon/tools/check_godot.sh > /tmp/sinaps-neck-shoulder-suite-v15.txt 2>&1
SINAPS_SHOULDER_REVISION=final-v15 epsilon/tools/godot.sh --path epsilon --script res://tests/capture_neck_shoulder_diagnosis.gd --audio-driver Dummy
SINAPS_NECK_CAPTURE_REVISION=final-v15 epsilon/tools/godot.sh --path epsilon --script res://tests/capture_neck_shoulder_profile.gd --audio-driver Dummy
epsilon/tools/godot.sh --path epsilon --script res://tests/capture_neck_shoulder_worst.gd --audio-driver Dummy
epsilon/tools/godot.sh --path epsilon --script res://tests/capture_neck_shoulder.gd --audio-driver Dummy -- --record
epsilon/tools/godot.sh --headless --path epsilon --script res://tools/compare_neck_shoulder.gd
SWIFT_MODULECACHE_PATH=/tmp/sinaps-bandana-swift-cache swift -module-cache-path /tmp/sinaps-bandana-swift-cache epsilon/tools/encode_coordination_video.swift /tmp/sinaps-neck-shoulder-v15 epsilon/art/previews/round-34-neck-shoulder/neck-shoulder-turns-v15.mp4 24
python3 -m unittest discover -s history/tools -p 'test_*.py' > epsilon/art/previews/round-34-neck-shoulder/history-tool-tests.txt 2>&1
python3 -m unittest discover -s tools -p 'test_*.py' > epsilon/art/previews/round-34-neck-shoulder/factory-tool-tests.txt 2>&1
python3 history/tools/history.py build
python3 tools/factory.py verify --session neck-shoulder-fit-v15
```

## Videos

### neck-shoulder-turns-v15.mp4

<video controls preload="metadata" src="../assets/c0/c0df30777d4aff43e7d7cc267eea5b0f92e238cf0e8ec7b4505de987e3687b92.mp4" poster="../assets/86/86da4844a5b9b78e3810de5c2b3b3eefa530dd5c381982086247c1448d363477.png"></video>

[Open video](../assets/c0/c0df30777d4aff43e7d7cc267eea5b0f92e238cf0e8ec7b4505de987e3687b92.mp4)

Live source: [versions/epsilon/art/previews/round-34-neck-shoulder/neck-shoulder-turns-v15.mp4](../../versions/epsilon/art/previews/round-34-neck-shoulder/neck-shoulder-turns-v15.mp4)

## Images and artwork

### cloth-e.png

![cloth-e.png](../assets/70/70a178f55239411ea9f07f8f3c61f63b42a6aa2b82f5481927033ac37a15f219.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v15/cloth-e.png](../../versions/epsilon/art/exports/snake-bandana-v15/cloth-e.png) · [versions/epsilon/art/previews/round-34-neck-shoulder/cloth-trial-a/cloth-e.png](../../versions/epsilon/art/previews/round-34-neck-shoulder/cloth-trial-a/cloth-e.png)

### cloth-view-030.png

![cloth-view-030.png](../assets/3a/3a1f407e9cf12b2edb9e322f4be7f4d6bb41998474d4c31970d91fdb34a0343e.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v15/cloth-view-030.png](../../versions/epsilon/art/exports/snake-bandana-v15/cloth-view-030.png) · [versions/epsilon/art/previews/round-34-neck-shoulder/cloth-trial-a/cloth-view-030.png](../../versions/epsilon/art/previews/round-34-neck-shoulder/cloth-trial-a/cloth-view-030.png)

### cloth-view-060.png

![cloth-view-060.png](../assets/41/4172d0e92d24218c7191940efc6035ea2f57ff947f6624226838bba32bc70aba.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v15/cloth-view-060.png](../../versions/epsilon/art/exports/snake-bandana-v15/cloth-view-060.png) · [versions/epsilon/art/previews/round-34-neck-shoulder/cloth-trial-a/cloth-view-060.png](../../versions/epsilon/art/previews/round-34-neck-shoulder/cloth-trial-a/cloth-view-060.png)

### cloth-view-090.png

![cloth-view-090.png](../assets/0e/0ef87481bc08bcbb9cdad6a3fad01391ae489d59670a39ea81239b194a9849e6.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v15/cloth-view-090.png](../../versions/epsilon/art/exports/snake-bandana-v15/cloth-view-090.png) · [versions/epsilon/art/previews/round-34-neck-shoulder/cloth-trial-a/cloth-view-090.png](../../versions/epsilon/art/previews/round-34-neck-shoulder/cloth-trial-a/cloth-view-090.png)

### cloth-view-105.png

![cloth-view-105.png](../assets/23/237f907a4c1c8321372722bd4a6d2eb76504ab4e53ac08fbce6ce2c9784026eb.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v15/cloth-view-105.png](../../versions/epsilon/art/exports/snake-bandana-v15/cloth-view-105.png) · [versions/epsilon/art/previews/round-34-neck-shoulder/cloth-trial-a/cloth-view-105.png](../../versions/epsilon/art/previews/round-34-neck-shoulder/cloth-trial-a/cloth-view-105.png)

### cloth-view-120.png

![cloth-view-120.png](../assets/6e/6ead29eeb024e0d13d5471a6c993a2824c791f7dbbb7c23f5c411036efda9eab.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v15/cloth-view-120.png](../../versions/epsilon/art/exports/snake-bandana-v15/cloth-view-120.png) · [versions/epsilon/art/previews/round-34-neck-shoulder/cloth-trial-a/cloth-view-120.png](../../versions/epsilon/art/previews/round-34-neck-shoulder/cloth-trial-a/cloth-view-120.png)

### cloth-view-135.png

![cloth-view-135.png](../assets/2b/2b840d8ccb9981b46cabf7bdbff3e73ed8d79a783e8646a9669e944ed653457a.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v15/cloth-view-135.png](../../versions/epsilon/art/exports/snake-bandana-v15/cloth-view-135.png) · [versions/epsilon/art/previews/round-34-neck-shoulder/cloth-trial-a/cloth-view-135.png](../../versions/epsilon/art/previews/round-34-neck-shoulder/cloth-trial-a/cloth-view-135.png)

### cloth-view-150.png

![cloth-view-150.png](../assets/b7/b7a6b56ae3ad4ea281108998514c865afe254af6e037260228ee8d74759ee3cb.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v15/cloth-view-150.png](../../versions/epsilon/art/exports/snake-bandana-v15/cloth-view-150.png) · [versions/epsilon/art/previews/round-34-neck-shoulder/cloth-trial-a/cloth-view-150.png](../../versions/epsilon/art/previews/round-34-neck-shoulder/cloth-trial-a/cloth-view-150.png)

### cloth-view-180.png

![cloth-view-180.png](../assets/e1/e1c19009c9e263a2229a0c6b0ecf960f24331a35a63810913f3dab1e5f4571d5.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v15/cloth-view-180.png](../../versions/epsilon/art/exports/snake-bandana-v15/cloth-view-180.png) · [versions/epsilon/art/previews/round-34-neck-shoulder/cloth-trial-a/cloth-view-180.png](../../versions/epsilon/art/previews/round-34-neck-shoulder/cloth-trial-a/cloth-view-180.png)

### cloth-view-195.png

![cloth-view-195.png](../assets/ad/ad0281a6a148326481e6f1558d4519ed1facaff19d32a2479b3f45e5c0632301.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v15/cloth-view-195.png](../../versions/epsilon/art/exports/snake-bandana-v15/cloth-view-195.png) · [versions/epsilon/art/previews/round-34-neck-shoulder/cloth-trial-a/cloth-view-195.png](../../versions/epsilon/art/previews/round-34-neck-shoulder/cloth-trial-a/cloth-view-195.png)

### cloth-view-210.png

![cloth-view-210.png](../assets/35/35263e37b90da7a7db91e49960a858208712f73c472410ae3864dfc0f24572e3.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v15/cloth-view-210.png](../../versions/epsilon/art/exports/snake-bandana-v15/cloth-view-210.png) · [versions/epsilon/art/previews/round-34-neck-shoulder/cloth-trial-a/cloth-view-210.png](../../versions/epsilon/art/previews/round-34-neck-shoulder/cloth-trial-a/cloth-view-210.png)

### cloth-view-240.png

![cloth-view-240.png](../assets/b1/b1ec8e7b1d00cff3067bf0d3444ff39dfab8b8fa146865c9deda4f435e03faf2.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v15/cloth-view-240.png](../../versions/epsilon/art/exports/snake-bandana-v15/cloth-view-240.png) · [versions/epsilon/art/previews/round-34-neck-shoulder/cloth-trial-a/cloth-view-240.png](../../versions/epsilon/art/previews/round-34-neck-shoulder/cloth-trial-a/cloth-view-240.png)

### cloth-view-255.png

![cloth-view-255.png](../assets/ed/edb64ee11661ac461348833632234d4b56c0c66706dbf83ceeebedcea14c0bf6.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v15/cloth-view-255.png](../../versions/epsilon/art/exports/snake-bandana-v15/cloth-view-255.png) · [versions/epsilon/art/previews/round-34-neck-shoulder/cloth-trial-a/cloth-view-255.png](../../versions/epsilon/art/previews/round-34-neck-shoulder/cloth-trial-a/cloth-view-255.png)

### cloth-view-270.png

![cloth-view-270.png](../assets/cd/cdb575718d626daf26cf0b7ba58fa7fd5504a50fb1b80696a642c022af94cb44.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v15/cloth-view-270.png](../../versions/epsilon/art/exports/snake-bandana-v15/cloth-view-270.png) · [versions/epsilon/art/previews/round-34-neck-shoulder/cloth-trial-a/cloth-view-270.png](../../versions/epsilon/art/previews/round-34-neck-shoulder/cloth-trial-a/cloth-view-270.png)

### cloth-view-300.png

![cloth-view-300.png](../assets/ee/eede205114e45e74f41ce517fea50ccaf8d2019d1a66c8b206218dfeeb1623c9.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v15/cloth-view-300.png](../../versions/epsilon/art/exports/snake-bandana-v15/cloth-view-300.png) · [versions/epsilon/art/previews/round-34-neck-shoulder/cloth-trial-a/cloth-view-300.png](../../versions/epsilon/art/previews/round-34-neck-shoulder/cloth-trial-a/cloth-view-300.png)

### cloth-view-330.png

![cloth-view-330.png](../assets/a9/a9f7771ddaa014e1f9ddb728f84309f8676402df2a112f5c36597e94958149f2.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v15/cloth-view-330.png](../../versions/epsilon/art/exports/snake-bandana-v15/cloth-view-330.png) · [versions/epsilon/art/previews/round-34-neck-shoulder/cloth-trial-a/cloth-view-330.png](../../versions/epsilon/art/previews/round-34-neck-shoulder/cloth-trial-a/cloth-view-330.png)

### cloth-view-360.png

![cloth-view-360.png](../assets/4e/4e19a1f63b02618b5063f0c6c9f37ce24dd3d8516b920f26f52e1506e0617376.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v15/cloth-view-360.png](../../versions/epsilon/art/exports/snake-bandana-v15/cloth-view-360.png) · [versions/epsilon/art/previews/round-34-neck-shoulder/cloth-trial-a/cloth-view-360.png](../../versions/epsilon/art/previews/round-34-neck-shoulder/cloth-trial-a/cloth-view-360.png)

### cloth-view-390.png

![cloth-view-390.png](../assets/97/972bf35ba14c5c803f349f40e71303f846cf4a74388059588cd0ea7f332933d3.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v15/cloth-view-390.png](../../versions/epsilon/art/exports/snake-bandana-v15/cloth-view-390.png) · [versions/epsilon/art/previews/round-34-neck-shoulder/cloth-trial-a/cloth-view-390.png](../../versions/epsilon/art/previews/round-34-neck-shoulder/cloth-trial-a/cloth-view-390.png)

### cloth-view-420.png

![cloth-view-420.png](../assets/fb/fbb979890f9fba9f37ca32cd447bdb6edf3b85c5534a2854d415a2b03cf09e67.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v15/cloth-view-420.png](../../versions/epsilon/art/exports/snake-bandana-v15/cloth-view-420.png)

### cloth-view-450.png

![cloth-view-450.png](../assets/64/64d158abfdfa912b9606bd6a9dbbd49e0332ec792b63d5c4e050d8518af7cf6b.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v15/cloth-view-450.png](../../versions/epsilon/art/exports/snake-bandana-v15/cloth-view-450.png) · [versions/epsilon/art/previews/round-34-neck-shoulder/cloth-trial-a/cloth-view-450.png](../../versions/epsilon/art/previews/round-34-neck-shoulder/cloth-trial-a/cloth-view-450.png)

### cloth-view-465.png

![cloth-view-465.png](../assets/30/308b4cbbfb3eec2997081a41d67045ad4be8f218a09e5a9807284dcd255478cb.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v15/cloth-view-465.png](../../versions/epsilon/art/exports/snake-bandana-v15/cloth-view-465.png) · [versions/epsilon/art/previews/round-34-neck-shoulder/cloth-trial-a/cloth-view-465.png](../../versions/epsilon/art/previews/round-34-neck-shoulder/cloth-trial-a/cloth-view-465.png)

### cloth-view-480.png

![cloth-view-480.png](../assets/f0/f07ac47a9420ccca3a964ebd42df4902d27f221317f05368c37ac9fe0fbbdfda.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v15/cloth-view-480.png](../../versions/epsilon/art/exports/snake-bandana-v15/cloth-view-480.png) · [versions/epsilon/art/previews/round-34-neck-shoulder/cloth-trial-a/cloth-view-480.png](../../versions/epsilon/art/previews/round-34-neck-shoulder/cloth-trial-a/cloth-view-480.png)

### cloth-view-495.png

![cloth-view-495.png](../assets/c1/c1465fa4f1daee74e1ebc25e04659d73332940fc51117d65fc7bc67c90396e31.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v15/cloth-view-495.png](../../versions/epsilon/art/exports/snake-bandana-v15/cloth-view-495.png) · [versions/epsilon/art/previews/round-34-neck-shoulder/cloth-trial-a/cloth-view-495.png](../../versions/epsilon/art/previews/round-34-neck-shoulder/cloth-trial-a/cloth-view-495.png)

### cloth-view-510.png

![cloth-view-510.png](../assets/34/3422e8cbb36bdfe256fb58bdc4e90249d247bc5ece651ed3668425f26c0d9ed6.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v15/cloth-view-510.png](../../versions/epsilon/art/exports/snake-bandana-v15/cloth-view-510.png) · [versions/epsilon/art/previews/round-34-neck-shoulder/cloth-trial-a/cloth-view-510.png](../../versions/epsilon/art/previews/round-34-neck-shoulder/cloth-trial-a/cloth-view-510.png)

### cloth-view-540.png

![cloth-view-540.png](../assets/67/67dfdd1f4a38cf6d3790f63ff71c2b1a6ec2c0123ed5749427dde8fd31201cb5.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v15/cloth-view-540.png](../../versions/epsilon/art/exports/snake-bandana-v15/cloth-view-540.png) · [versions/epsilon/art/previews/round-34-neck-shoulder/cloth-trial-a/cloth-view-540.png](../../versions/epsilon/art/previews/round-34-neck-shoulder/cloth-trial-a/cloth-view-540.png)

### cloth-view-570.png

![cloth-view-570.png](../assets/a7/a715dfbc417b50b317457ed5ef531626dad412f13e2564485d081e807cb63458.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v15/cloth-view-570.png](../../versions/epsilon/art/exports/snake-bandana-v15/cloth-view-570.png) · [versions/epsilon/art/previews/round-34-neck-shoulder/cloth-trial-a/cloth-view-570.png](../../versions/epsilon/art/previews/round-34-neck-shoulder/cloth-trial-a/cloth-view-570.png)

### cloth-view-585.png

![cloth-view-585.png](../assets/96/966f82d4876d4a5199ce07493f0af9ccde2340746621234eff8187fc50ee45e8.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v15/cloth-view-585.png](../../versions/epsilon/art/exports/snake-bandana-v15/cloth-view-585.png) · [versions/epsilon/art/previews/round-34-neck-shoulder/cloth-trial-a/cloth-view-585.png](../../versions/epsilon/art/previews/round-34-neck-shoulder/cloth-trial-a/cloth-view-585.png)

### cloth-view-600.png

![cloth-view-600.png](../assets/f1/f14036b7156fb107491cf220ad720e9af68f4a41e114afa7b3e9d4873f5718d6.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v15/cloth-view-600.png](../../versions/epsilon/art/exports/snake-bandana-v15/cloth-view-600.png) · [versions/epsilon/art/previews/round-34-neck-shoulder/cloth-trial-a/cloth-view-600.png](../../versions/epsilon/art/previews/round-34-neck-shoulder/cloth-trial-a/cloth-view-600.png)

### cloth-view-615.png

![cloth-view-615.png](../assets/40/402e1e5314f70c7e351794cea5e0bfed551365833262b3e7e8c1bdd49c7b6a28.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v15/cloth-view-615.png](../../versions/epsilon/art/exports/snake-bandana-v15/cloth-view-615.png) · [versions/epsilon/art/previews/round-34-neck-shoulder/cloth-trial-a/cloth-view-615.png](../../versions/epsilon/art/previews/round-34-neck-shoulder/cloth-trial-a/cloth-view-615.png)

### cloth-view-630.png

![cloth-view-630.png](../assets/28/28b4d6deb043ddb30b57316b273a9b592c8c4ab68ed420a0af3193ed40b423bd.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v15/cloth-view-630.png](../../versions/epsilon/art/exports/snake-bandana-v15/cloth-view-630.png) · [versions/epsilon/art/previews/round-34-neck-shoulder/cloth-trial-a/cloth-view-630.png](../../versions/epsilon/art/previews/round-34-neck-shoulder/cloth-trial-a/cloth-view-630.png)

### cloth-view-660.png

![cloth-view-660.png](../assets/15/15ea9c87956bd6ac26b631565b28f1a76cf96a1f090bae8d7626b937e651547a.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v15/cloth-view-660.png](../../versions/epsilon/art/exports/snake-bandana-v15/cloth-view-660.png)

### cloth-view-690.png

![cloth-view-690.png](../assets/ce/ce45a515fd32af9c0a098bd5b3299fd1a6ea9c985df0fb2b8fa59b9a85038466.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v15/cloth-view-690.png](../../versions/epsilon/art/exports/snake-bandana-v15/cloth-view-690.png) · [versions/epsilon/art/previews/round-34-neck-shoulder/cloth-trial-a/cloth-view-690.png](../../versions/epsilon/art/previews/round-34-neck-shoulder/cloth-trial-a/cloth-view-690.png)

### master-e.png

![master-e.png](../assets/9a/9a139fd797017202649e61f2c8ccd8a534d2e253dba1179dd0518b7f2105de34.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v15/master-e.png](../../versions/epsilon/art/exports/snake-bandana-v15/master-e.png) · [versions/epsilon/art/previews/round-34-neck-shoulder/cloth-trial-a/master-e.png](../../versions/epsilon/art/previews/round-34-neck-shoulder/cloth-trial-a/master-e.png)

### master-view-030.png

![master-view-030.png](../assets/f3/f3ca2a40d127fd1225799a77135ac1d824569b24c9f5aab8ee9f0c2d4281caa0.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v15/master-view-030.png](../../versions/epsilon/art/exports/snake-bandana-v15/master-view-030.png) · [versions/epsilon/art/previews/round-34-neck-shoulder/cloth-trial-a/master-view-030.png](../../versions/epsilon/art/previews/round-34-neck-shoulder/cloth-trial-a/master-view-030.png)

### master-view-060.png

![master-view-060.png](../assets/5c/5cd10c5868d17a9a188f8d20ec02ac4374c28ec3db00b0180611b78db43fbab4.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v15/master-view-060.png](../../versions/epsilon/art/exports/snake-bandana-v15/master-view-060.png) · [versions/epsilon/art/previews/round-34-neck-shoulder/cloth-trial-a/master-view-060.png](../../versions/epsilon/art/previews/round-34-neck-shoulder/cloth-trial-a/master-view-060.png)

### master-view-090.png

![master-view-090.png](../assets/e3/e3f32747c11facafec06c41a5a316cb430bf5516789db86d6b8d68845c16d8a9.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v15/master-view-090.png](../../versions/epsilon/art/exports/snake-bandana-v15/master-view-090.png) · [versions/epsilon/art/previews/round-34-neck-shoulder/cloth-trial-a/master-view-090.png](../../versions/epsilon/art/previews/round-34-neck-shoulder/cloth-trial-a/master-view-090.png)

### master-view-105.png

![master-view-105.png](../assets/df/df777f4803a5727664bf027e0dae097269d2c2ba86b0b4f203858afd6e6d5ee7.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v15/master-view-105.png](../../versions/epsilon/art/exports/snake-bandana-v15/master-view-105.png) · [versions/epsilon/art/previews/round-34-neck-shoulder/cloth-trial-a/master-view-105.png](../../versions/epsilon/art/previews/round-34-neck-shoulder/cloth-trial-a/master-view-105.png)

### master-view-120.png

![master-view-120.png](../assets/1f/1f4a818f1ea5f82ab5f95817fc8cb7a78b7e6f85bd9dbb43c757e160a7bf620e.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v15/master-view-120.png](../../versions/epsilon/art/exports/snake-bandana-v15/master-view-120.png) · [versions/epsilon/art/previews/round-34-neck-shoulder/cloth-trial-a/master-view-120.png](../../versions/epsilon/art/previews/round-34-neck-shoulder/cloth-trial-a/master-view-120.png)

### master-view-135.png

![master-view-135.png](../assets/14/1465899d19864e044b9c282dc33ebbd209bcc6f32f1dcc2ef7d55de4d8776c9e.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v15/master-view-135.png](../../versions/epsilon/art/exports/snake-bandana-v15/master-view-135.png) · [versions/epsilon/art/previews/round-34-neck-shoulder/cloth-trial-a/master-view-135.png](../../versions/epsilon/art/previews/round-34-neck-shoulder/cloth-trial-a/master-view-135.png)

### master-view-150.png

![master-view-150.png](../assets/4a/4aecb4599657139731b55e3afee9c60f7d1e449fc5d5495d7bb9da155c1115ef.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v15/master-view-150.png](../../versions/epsilon/art/exports/snake-bandana-v15/master-view-150.png) · [versions/epsilon/art/previews/round-34-neck-shoulder/cloth-trial-a/master-view-150.png](../../versions/epsilon/art/previews/round-34-neck-shoulder/cloth-trial-a/master-view-150.png)

### master-view-180.png

![master-view-180.png](../assets/13/1387718fe356c845d907ce9377746d9af7b45ea2cb7108c04f720fa0b73ddc70.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v15/master-view-180.png](../../versions/epsilon/art/exports/snake-bandana-v15/master-view-180.png) · [versions/epsilon/art/previews/round-34-neck-shoulder/cloth-trial-a/master-view-180.png](../../versions/epsilon/art/previews/round-34-neck-shoulder/cloth-trial-a/master-view-180.png)

### master-view-195.png

![master-view-195.png](../assets/41/414b4549713b9861aa92e17f16da5fa898d3e9fa58d8be5c8e0c3d458878147c.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v15/master-view-195.png](../../versions/epsilon/art/exports/snake-bandana-v15/master-view-195.png) · [versions/epsilon/art/previews/round-34-neck-shoulder/cloth-trial-a/master-view-195.png](../../versions/epsilon/art/previews/round-34-neck-shoulder/cloth-trial-a/master-view-195.png)

### master-view-210.png

![master-view-210.png](../assets/c1/c135c7a973a39966e018bc951563ed36333e4ff6ef1e9ce2bc97ceec993db9b1.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v15/master-view-210.png](../../versions/epsilon/art/exports/snake-bandana-v15/master-view-210.png) · [versions/epsilon/art/previews/round-34-neck-shoulder/cloth-trial-a/master-view-210.png](../../versions/epsilon/art/previews/round-34-neck-shoulder/cloth-trial-a/master-view-210.png)

### master-view-240.png

![master-view-240.png](../assets/6e/6efbb7510cd72a489cc28bc53d4dfb03aedb874397fd5d70284d454d5fa60a8a.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v15/master-view-240.png](../../versions/epsilon/art/exports/snake-bandana-v15/master-view-240.png) · [versions/epsilon/art/previews/round-34-neck-shoulder/cloth-trial-a/master-view-240.png](../../versions/epsilon/art/previews/round-34-neck-shoulder/cloth-trial-a/master-view-240.png)

### master-view-255.png

![master-view-255.png](../assets/d1/d16b2200a6a4268f80a54d5323af1992968f7dbc3de55bac9e4a8eb97f397006.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v15/master-view-255.png](../../versions/epsilon/art/exports/snake-bandana-v15/master-view-255.png) · [versions/epsilon/art/previews/round-34-neck-shoulder/cloth-trial-a/master-view-255.png](../../versions/epsilon/art/previews/round-34-neck-shoulder/cloth-trial-a/master-view-255.png)

### master-view-270.png

![master-view-270.png](../assets/f3/f36b3e52cd5384bc9a37f264d23516e9b83c64615e41383fe5ddbb37e8601cbd.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v15/master-view-270.png](../../versions/epsilon/art/exports/snake-bandana-v15/master-view-270.png) · [versions/epsilon/art/previews/round-34-neck-shoulder/cloth-trial-a/master-view-270.png](../../versions/epsilon/art/previews/round-34-neck-shoulder/cloth-trial-a/master-view-270.png)

### master-view-300.png

![master-view-300.png](../assets/9e/9e498eb7ec36397a6749cd3e66c4e9e6dabc587353339f8c86271e6abaf486b7.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v15/master-view-300.png](../../versions/epsilon/art/exports/snake-bandana-v15/master-view-300.png) · [versions/epsilon/art/previews/round-34-neck-shoulder/cloth-trial-a/master-view-300.png](../../versions/epsilon/art/previews/round-34-neck-shoulder/cloth-trial-a/master-view-300.png)

### master-view-330.png

![master-view-330.png](../assets/39/3981441bf771e860de149e53b81a495ceaf28d414e9fb5bf9536992b59d98c6b.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v15/master-view-330.png](../../versions/epsilon/art/exports/snake-bandana-v15/master-view-330.png) · [versions/epsilon/art/previews/round-34-neck-shoulder/cloth-trial-a/master-view-330.png](../../versions/epsilon/art/previews/round-34-neck-shoulder/cloth-trial-a/master-view-330.png)

### master-view-360.png

![master-view-360.png](../assets/ac/acb249bb1994eaf6f9ae69f257740523dd019e6db0dab52c590b2c7c980fba77.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v15/master-view-360.png](../../versions/epsilon/art/exports/snake-bandana-v15/master-view-360.png) · [versions/epsilon/art/previews/round-34-neck-shoulder/cloth-trial-a/master-view-360.png](../../versions/epsilon/art/previews/round-34-neck-shoulder/cloth-trial-a/master-view-360.png)

### master-view-390.png

![master-view-390.png](../assets/2d/2d02fd6a4434d93c9b8c750756c7e384d08d58a91c00cd10118dcc11bc01dfa4.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v15/master-view-390.png](../../versions/epsilon/art/exports/snake-bandana-v15/master-view-390.png) · [versions/epsilon/art/previews/round-34-neck-shoulder/cloth-trial-a/master-view-390.png](../../versions/epsilon/art/previews/round-34-neck-shoulder/cloth-trial-a/master-view-390.png)

### master-view-420.png

![master-view-420.png](../assets/73/7323cbbb37740a8400ee7961db3420d6ee0fb46f673a47333ebc0d32fa5c19e5.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v15/master-view-420.png](../../versions/epsilon/art/exports/snake-bandana-v15/master-view-420.png)

### master-view-450.png

![master-view-450.png](../assets/6d/6d934b603609ca7800323b39379cc6907ff9e18404947eeaad0aa99b291f3e65.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v15/master-view-450.png](../../versions/epsilon/art/exports/snake-bandana-v15/master-view-450.png) · [versions/epsilon/art/previews/round-34-neck-shoulder/cloth-trial-a/master-view-450.png](../../versions/epsilon/art/previews/round-34-neck-shoulder/cloth-trial-a/master-view-450.png)

### master-view-465.png

![master-view-465.png](../assets/b2/b2ed97320c3aa97570f4307242f516f48764c90b558f0ca1229eeb8d6f3f2258.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v15/master-view-465.png](../../versions/epsilon/art/exports/snake-bandana-v15/master-view-465.png) · [versions/epsilon/art/previews/round-34-neck-shoulder/cloth-trial-a/master-view-465.png](../../versions/epsilon/art/previews/round-34-neck-shoulder/cloth-trial-a/master-view-465.png)

### master-view-480.png

![master-view-480.png](../assets/47/47b161db306a11fd3164183d90211dc1f7583725976edec394e5c715238ae3b2.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v15/master-view-480.png](../../versions/epsilon/art/exports/snake-bandana-v15/master-view-480.png) · [versions/epsilon/art/previews/round-34-neck-shoulder/cloth-trial-a/master-view-480.png](../../versions/epsilon/art/previews/round-34-neck-shoulder/cloth-trial-a/master-view-480.png)

### master-view-495.png

![master-view-495.png](../assets/8d/8da7c90ad4d2e7e3ca56e0343c60d84246e9a6838d71211db055d387d008f5a0.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v15/master-view-495.png](../../versions/epsilon/art/exports/snake-bandana-v15/master-view-495.png) · [versions/epsilon/art/previews/round-34-neck-shoulder/cloth-trial-a/master-view-495.png](../../versions/epsilon/art/previews/round-34-neck-shoulder/cloth-trial-a/master-view-495.png)

### master-view-510.png

![master-view-510.png](../assets/0f/0f2584c73802a5d6df432a23ae31e09251c5cbeab4618fddc689e2229dcb6ac4.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v15/master-view-510.png](../../versions/epsilon/art/exports/snake-bandana-v15/master-view-510.png) · [versions/epsilon/art/previews/round-34-neck-shoulder/cloth-trial-a/master-view-510.png](../../versions/epsilon/art/previews/round-34-neck-shoulder/cloth-trial-a/master-view-510.png)

### master-view-540.png

![master-view-540.png](../assets/0d/0d66a30158bc40ccdd62f774bb00f0313fdcba02a82e42052939eee696fb796c.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v15/master-view-540.png](../../versions/epsilon/art/exports/snake-bandana-v15/master-view-540.png) · [versions/epsilon/art/previews/round-34-neck-shoulder/cloth-trial-a/master-view-540.png](../../versions/epsilon/art/previews/round-34-neck-shoulder/cloth-trial-a/master-view-540.png)

### master-view-570.png

![master-view-570.png](../assets/30/307bbf03deaec725946c23a15e0829b5a0593fc4a12fbc8320d9dc22400c25d1.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v15/master-view-570.png](../../versions/epsilon/art/exports/snake-bandana-v15/master-view-570.png) · [versions/epsilon/art/previews/round-34-neck-shoulder/cloth-trial-a/master-view-570.png](../../versions/epsilon/art/previews/round-34-neck-shoulder/cloth-trial-a/master-view-570.png)

### master-view-585.png

![master-view-585.png](../assets/45/45a487b66775e0fee9b3ff762ef959fc221c5fab206050736055e0fda775618d.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v15/master-view-585.png](../../versions/epsilon/art/exports/snake-bandana-v15/master-view-585.png) · [versions/epsilon/art/previews/round-34-neck-shoulder/cloth-trial-a/master-view-585.png](../../versions/epsilon/art/previews/round-34-neck-shoulder/cloth-trial-a/master-view-585.png)

### master-view-600.png

![master-view-600.png](../assets/b2/b2a22177c662a544b42dc65d471ab360c0273b40b7017af5d72d843476d0516b.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v15/master-view-600.png](../../versions/epsilon/art/exports/snake-bandana-v15/master-view-600.png) · [versions/epsilon/art/previews/round-34-neck-shoulder/cloth-trial-a/master-view-600.png](../../versions/epsilon/art/previews/round-34-neck-shoulder/cloth-trial-a/master-view-600.png)

### master-view-615.png

![master-view-615.png](../assets/79/79041308c55bebba1df37db1b4667f18ea84d02a879cb264e6456effdac5f5ce.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v15/master-view-615.png](../../versions/epsilon/art/exports/snake-bandana-v15/master-view-615.png) · [versions/epsilon/art/previews/round-34-neck-shoulder/cloth-trial-a/master-view-615.png](../../versions/epsilon/art/previews/round-34-neck-shoulder/cloth-trial-a/master-view-615.png)

### master-view-630.png

![master-view-630.png](../assets/c1/c13ca108de71a2f2db31ea221bc12b2d9775bdba8b8986b1d013d9883ba0b361.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v15/master-view-630.png](../../versions/epsilon/art/exports/snake-bandana-v15/master-view-630.png) · [versions/epsilon/art/previews/round-34-neck-shoulder/cloth-trial-a/master-view-630.png](../../versions/epsilon/art/previews/round-34-neck-shoulder/cloth-trial-a/master-view-630.png)

### master-view-660.png

![master-view-660.png](../assets/d8/d8db24d37da838e97fdee65cd1e6f7f72255484e3e3d7747e4b9865575351fab.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v15/master-view-660.png](../../versions/epsilon/art/exports/snake-bandana-v15/master-view-660.png)

### master-view-690.png

![master-view-690.png](../assets/69/696b26baf6b7be2b44bee240dcee82645b8a3451d7472de0e39c431c57b2780c.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v15/master-view-690.png](../../versions/epsilon/art/exports/snake-bandana-v15/master-view-690.png) · [versions/epsilon/art/previews/round-34-neck-shoulder/cloth-trial-a/master-view-690.png](../../versions/epsilon/art/previews/round-34-neck-shoulder/cloth-trial-a/master-view-690.png)

### cloth-before-after-v15.png

![cloth-before-after-v15.png](../assets/cd/cdaccbddd76cc3a1dc2739d5de019102e4b06fb1dd5b499e9118e5842c69803d.png)

Live source: [versions/epsilon/art/previews/round-34-neck-shoulder/cloth-before-after-v15.png](../../versions/epsilon/art/previews/round-34-neck-shoulder/cloth-before-after-v15.png)

### cloth-masters-v15.png

![cloth-masters-v15.png](../assets/9f/9fed856936413b282fb4722f3f3c62cff20ab5c85f3cbc74767916a9d1c646d6.png)

Live source: [versions/epsilon/art/previews/round-34-neck-shoulder/cloth-masters-v15.png](../../versions/epsilon/art/previews/round-34-neck-shoulder/cloth-masters-v15.png)

### cloth-provenance-v15.png

![cloth-provenance-v15.png](../assets/cd/cd5c778b92559e5ef6dbedcae850f722978a6f3b45c356c8d341dcfea6120f45.png)

Live source: [versions/epsilon/art/previews/round-34-neck-shoulder/cloth-provenance-v15.png](../../versions/epsilon/art/previews/round-34-neck-shoulder/cloth-provenance-v15.png)

### cloth-split-v15.png

![cloth-split-v15.png](../assets/92/920772206897d875aafbaea1fa50b326e529bf68316515353545fe0381ddb776.png)

Live source: [versions/epsilon/art/previews/round-34-neck-shoulder/cloth-split-v15.png](../../versions/epsilon/art/previews/round-34-neck-shoulder/cloth-split-v15.png)

### cloth-trial-a-cloth-before-after-v15.png

![cloth-trial-a-cloth-before-after-v15.png](../assets/53/53aca0699b5f27b88c9fd7877e174e5f838af6960fbea0b4988a30abfc37c08a.png)

Live source: [versions/epsilon/art/previews/round-34-neck-shoulder/cloth-trial-a-cloth-before-after-v15.png](../../versions/epsilon/art/previews/round-34-neck-shoulder/cloth-trial-a-cloth-before-after-v15.png)

### cloth-trial-a-cloth-masters-v15.png

![cloth-trial-a-cloth-masters-v15.png](../assets/73/73b47ae7453644eae1ed8032853023299d4cf3d58176ee46c30b84707b7d112f.png)

Live source: [versions/epsilon/art/previews/round-34-neck-shoulder/cloth-trial-a-cloth-masters-v15.png](../../versions/epsilon/art/previews/round-34-neck-shoulder/cloth-trial-a-cloth-masters-v15.png)

### cloth-trial-a-cloth-split-v15.png

![cloth-trial-a-cloth-split-v15.png](../assets/76/76b175e1098625d44e489bda7969812c3e0e75a90f421fd25f03910b5ab9610a.png)

Live source: [versions/epsilon/art/previews/round-34-neck-shoulder/cloth-trial-a-cloth-split-v15.png](../../versions/epsilon/art/previews/round-34-neck-shoulder/cloth-trial-a-cloth-split-v15.png)

### cloth-view-420.png

![cloth-view-420.png](../assets/05/05d206ecf3929995d755b9c9c91b3f267ca266e0990500b5761ec542041c173c.png)

Live source: [versions/epsilon/art/previews/round-34-neck-shoulder/cloth-trial-a/cloth-view-420.png](../../versions/epsilon/art/previews/round-34-neck-shoulder/cloth-trial-a/cloth-view-420.png)

### cloth-view-660.png

![cloth-view-660.png](../assets/65/65aa505178d2d0c5e176f4aaa37aaa535e80b296509c597abcc45612b17276ce.png)

Live source: [versions/epsilon/art/previews/round-34-neck-shoulder/cloth-trial-a/cloth-view-660.png](../../versions/epsilon/art/previews/round-34-neck-shoulder/cloth-trial-a/cloth-view-660.png)

### master-view-420.png

![master-view-420.png](../assets/10/1003f9a1e97ea27f0282c5ed3e029fe40284c307409930015833f26e495731fb.png)

Live source: [versions/epsilon/art/previews/round-34-neck-shoulder/cloth-trial-a/master-view-420.png](../../versions/epsilon/art/previews/round-34-neck-shoulder/cloth-trial-a/master-view-420.png)

### master-view-660.png

![master-view-660.png](../assets/4c/4c9070885be06c9b691b00bd82c8c69e85cc9bf458c76e91c676f257f917f50c.png)

Live source: [versions/epsilon/art/previews/round-34-neck-shoulder/cloth-trial-a/master-view-660.png](../../versions/epsilon/art/previews/round-34-neck-shoulder/cloth-trial-a/master-view-660.png)

### diagnosis-bare-calibrated-v15.png

![diagnosis-bare-calibrated-v15.png](../assets/73/7381f241860cddb0ad485bf9566da76592cf1d768089b1e25d3eab2a844171d8.png)

Live source: [versions/epsilon/art/previews/round-34-neck-shoulder/diagnosis-bare-calibrated-v15.png](../../versions/epsilon/art/previews/round-34-neck-shoulder/diagnosis-bare-calibrated-v15.png) · [versions/epsilon/art/previews/round-34-neck-shoulder/diagnosis-bare-v15.png](../../versions/epsilon/art/previews/round-34-neck-shoulder/diagnosis-bare-v15.png)

### diagnosis-bare-covered-v15.png

![diagnosis-bare-covered-v15.png](../assets/cd/cda1f148d42d1848462869b0821373784b2d39285ddabb0f466fab3a1ddeff87.png)

Live source: [versions/epsilon/art/previews/round-34-neck-shoulder/diagnosis-bare-covered-v15.png](../../versions/epsilon/art/previews/round-34-neck-shoulder/diagnosis-bare-covered-v15.png)

### diagnosis-bare-final-v15.png

![diagnosis-bare-final-v15.png](../assets/ce/ce5eb121fa3b52eaf3e42dcf49c5fbb04cba30eb40dace99cfdb38817e065ef8.png)

Live source: [versions/epsilon/art/previews/round-34-neck-shoulder/diagnosis-bare-final-v15.png](../../versions/epsilon/art/previews/round-34-neck-shoulder/diagnosis-bare-final-v15.png) · [versions/epsilon/art/previews/round-34-neck-shoulder/neck-directions-final-v15.png](../../versions/epsilon/art/previews/round-34-neck-shoulder/neck-directions-final-v15.png)

### diagnosis-bare-v14.png

![diagnosis-bare-v14.png](../assets/9f/9f9eb28fcf1a8babcd77d1c5ee11f4194b13d8fa36b2e0a66aa49e05ba0c6884.png)

Live source: [versions/epsilon/art/previews/round-34-neck-shoulder/diagnosis-bare-v14.png](../../versions/epsilon/art/previews/round-34-neck-shoulder/diagnosis-bare-v14.png)

### diagnosis-body-calibrated-v15.png

![diagnosis-body-calibrated-v15.png](../assets/58/5883d0c04a2255a127ae6ac9fbfaf8da3db4a5f8d71a8d618a09bd6ef2127293.png)

Live source: [versions/epsilon/art/previews/round-34-neck-shoulder/diagnosis-body-calibrated-v15.png](../../versions/epsilon/art/previews/round-34-neck-shoulder/diagnosis-body-calibrated-v15.png) · [versions/epsilon/art/previews/round-34-neck-shoulder/diagnosis-body-v15.png](../../versions/epsilon/art/previews/round-34-neck-shoulder/diagnosis-body-v15.png)

### diagnosis-body-covered-v15.png

![diagnosis-body-covered-v15.png](../assets/02/027f232b834fb2ccc57b0515697c63df5029fe2257997f59a1516824bc50224a.png)

Live source: [versions/epsilon/art/previews/round-34-neck-shoulder/diagnosis-body-covered-v15.png](../../versions/epsilon/art/previews/round-34-neck-shoulder/diagnosis-body-covered-v15.png)

### diagnosis-body-final-v15.png

![diagnosis-body-final-v15.png](../assets/e1/e14851b9a688b72d7295aa846b1a59825bae705dabab8ab83d326931693f2109.png)

Live source: [versions/epsilon/art/previews/round-34-neck-shoulder/diagnosis-body-final-v15.png](../../versions/epsilon/art/previews/round-34-neck-shoulder/diagnosis-body-final-v15.png)

### diagnosis-body-v14.png

![diagnosis-body-v14.png](../assets/2f/2fb1138f53989d00b9da4c58a798b528952f3d4b4b04db56bf92e45f130ee8d3.png)

Live source: [versions/epsilon/art/previews/round-34-neck-shoulder/diagnosis-body-v14.png](../../versions/epsilon/art/previews/round-34-neck-shoulder/diagnosis-body-v14.png)

### diagnosis-head-calibrated-v15.png

![diagnosis-head-calibrated-v15.png](../assets/83/8350ece24f26fbee99a6fb3514ec4352f93f834be47a5277e297373c612bfc04.png)

Live source: [versions/epsilon/art/previews/round-34-neck-shoulder/diagnosis-head-calibrated-v15.png](../../versions/epsilon/art/previews/round-34-neck-shoulder/diagnosis-head-calibrated-v15.png) · [versions/epsilon/art/previews/round-34-neck-shoulder/diagnosis-head-covered-v15.png](../../versions/epsilon/art/previews/round-34-neck-shoulder/diagnosis-head-covered-v15.png) · [versions/epsilon/art/previews/round-34-neck-shoulder/diagnosis-head-final-v15.png](../../versions/epsilon/art/previews/round-34-neck-shoulder/diagnosis-head-final-v15.png) · [versions/epsilon/art/previews/round-34-neck-shoulder/diagnosis-head-v15.png](../../versions/epsilon/art/previews/round-34-neck-shoulder/diagnosis-head-v15.png)

### diagnosis-head-v14.png

![diagnosis-head-v14.png](../assets/a3/a37c49aa26269919dd2066a9474493dbd034d0f5d2cff383a497c62eb2533c9d.png)

Live source: [versions/epsilon/art/previews/round-34-neck-shoulder/diagnosis-head-v14.png](../../versions/epsilon/art/previews/round-34-neck-shoulder/diagnosis-head-v14.png)

### left-shoulder-before-after-v15.png

![left-shoulder-before-after-v15.png](../assets/bd/bd3ddd512beb09540e7143625218a07c6b6c3f157fc839453dac72b26684c9f0.png)

Live source: [versions/epsilon/art/previews/round-34-neck-shoulder/left-shoulder-before-after-v15.png](../../versions/epsilon/art/previews/round-34-neck-shoulder/left-shoulder-before-after-v15.png)

### native-bare-v15.png

![native-bare-v15.png](../assets/f7/f77e4d40e5ab5e31f12ffbfe4783ce4b7f8f317cca93e8839c7d03df5fffffaa.png)

Live source: [versions/epsilon/art/previews/round-34-neck-shoulder/native-bare-v15.png](../../versions/epsilon/art/previews/round-34-neck-shoulder/native-bare-v15.png)

### native-dressed-v15.png

![native-dressed-v15.png](../assets/f8/f842864021eaf3fceb6eb1a41558c9367cc3359a1bac640dc972a11f196b8b8c.png)

Live source: [versions/epsilon/art/previews/round-34-neck-shoulder/native-dressed-v15.png](../../versions/epsilon/art/previews/round-34-neck-shoulder/native-dressed-v15.png)

### neck-body-0-final-v15.png

![neck-body-0-final-v15.png](../assets/4e/4ee2bcb10fed9229e207c0a97859e67d13fb310785b75ed6471427963d6993f0.png)

Live source: [versions/epsilon/art/previews/round-34-neck-shoulder/neck-body-0-final-v15.png](../../versions/epsilon/art/previews/round-34-neck-shoulder/neck-body-0-final-v15.png)

### neck-body-16-final-v15.png

![neck-body-16-final-v15.png](../assets/91/91590033c257f23cce5331fbe4da00a9f649a3863ab5343e8dce3b7a9fbb0032.png)

Live source: [versions/epsilon/art/previews/round-34-neck-shoulder/neck-body-16-final-v15.png](../../versions/epsilon/art/previews/round-34-neck-shoulder/neck-body-16-final-v15.png)

### neck-body-24-final-v15.png

![neck-body-24-final-v15.png](../assets/77/772379354f9fb8ac33c404cffd6af06a98e54270d143bfa85fa70654fde5a2cd.png)

Live source: [versions/epsilon/art/previews/round-34-neck-shoulder/neck-body-24-final-v15.png](../../versions/epsilon/art/previews/round-34-neck-shoulder/neck-body-24-final-v15.png)

### neck-head-0-final-v15.png

![neck-head-0-final-v15.png](../assets/31/31aaa8822afbcdb0959f4558d87bf04a63d5d298c45d18757460bea28f6868b2.png)

Live source: [versions/epsilon/art/previews/round-34-neck-shoulder/neck-head-0-final-v15.png](../../versions/epsilon/art/previews/round-34-neck-shoulder/neck-head-0-final-v15.png)

### neck-head-16-final-v15.png

![neck-head-16-final-v15.png](../assets/71/71efd3969be84f9570ecfd8e9e6efa2841c36da283a582cdf3d0788971b79c88.png)

Live source: [versions/epsilon/art/previews/round-34-neck-shoulder/neck-head-16-final-v15.png](../../versions/epsilon/art/previews/round-34-neck-shoulder/neck-head-16-final-v15.png)

### neck-head-24-final-v15.png

![neck-head-24-final-v15.png](../assets/f9/f926d19bdea989f7819625cd3fac4d903c9fa6547e8b25a1980b687d2c33e9ed.png)

Live source: [versions/epsilon/art/previews/round-34-neck-shoulder/neck-head-24-final-v15.png](../../versions/epsilon/art/previews/round-34-neck-shoulder/neck-head-24-final-v15.png)

### neck-shoulder-turns-v15.proof.png

![neck-shoulder-turns-v15.proof.png](../assets/86/86da4844a5b9b78e3810de5c2b3b3eefa530dd5c381982086247c1448d363477.png)

Live source: [versions/epsilon/art/previews/round-34-neck-shoulder/neck-shoulder-turns-v15.proof.png](../../versions/epsilon/art/previews/round-34-neck-shoulder/neck-shoulder-turns-v15.proof.png)

### neck-source-body-v15.png

![neck-source-body-v15.png](../assets/9e/9ee8e6e42b88e7c092f99f4d0bffece70c88d6193d2d55209254a83dfb62bf84.png)

Live source: [versions/epsilon/art/previews/round-34-neck-shoulder/neck-source-body-v15.png](../../versions/epsilon/art/previews/round-34-neck-shoulder/neck-source-body-v15.png)

### right-shoulder-before-after-v15.png

![right-shoulder-before-after-v15.png](../assets/a7/a753a1f3a8a9a38909f23b22404125bbe2bcd977324c0716fa3a713e9e6c3d20.png)

Live source: [versions/epsilon/art/previews/round-34-neck-shoulder/right-shoulder-before-after-v15.png](../../versions/epsilon/art/previews/round-34-neck-shoulder/right-shoulder-before-after-v15.png)

### route-0-paired-v15.png

![route-0-paired-v15.png](../assets/fa/fa32c932f0cff059cb65e891a2e3ecc4396520b868d28a08065537a08355768d.png)

Live source: [versions/epsilon/art/previews/round-34-neck-shoulder/route-0-paired-v15.png](../../versions/epsilon/art/previews/round-34-neck-shoulder/route-0-paired-v15.png)

### route-1-paired-v15.png

![route-1-paired-v15.png](../assets/7f/7fc11f101c509bc0a62416e970700515b887f74ef8d97d9b85aa0afcdf23b9dc.png)

Live source: [versions/epsilon/art/previews/round-34-neck-shoulder/route-1-paired-v15.png](../../versions/epsilon/art/previews/round-34-neck-shoulder/route-1-paired-v15.png)

### route-2-paired-v15.png

![route-2-paired-v15.png](../assets/d8/d805d8ab11ef6e4e6648fbe7ce901a124d6f456225a48e1e99ff126956aaa445.png)

Live source: [versions/epsilon/art/previews/round-34-neck-shoulder/route-2-paired-v15.png](../../versions/epsilon/art/previews/round-34-neck-shoulder/route-2-paired-v15.png)

### trial-covered-left-shoulder-before-after-v15.png

![trial-covered-left-shoulder-before-after-v15.png](../assets/e2/e265861fb117dd50b8acd7137692149992669dea1e9c9295d2ce51311c05b7c9.png)

Live source: [versions/epsilon/art/previews/round-34-neck-shoulder/trial-covered-left-shoulder-before-after-v15.png](../../versions/epsilon/art/previews/round-34-neck-shoulder/trial-covered-left-shoulder-before-after-v15.png)

### trial-covered-right-shoulder-before-after-v15.png

![trial-covered-right-shoulder-before-after-v15.png](../assets/fa/fa40eac3eca96b898e436892ba58c64833d6abefbb02f031b8555ac26cc49eaf.png)

Live source: [versions/epsilon/art/previews/round-34-neck-shoulder/trial-covered-right-shoulder-before-after-v15.png](../../versions/epsilon/art/previews/round-34-neck-shoulder/trial-covered-right-shoulder-before-after-v15.png)

### worst-bends-v15.png

![worst-bends-v15.png](../assets/92/925f5fc2a421efd320d28c3212e7636e020a6ad2b425f383dedef7a3fb458964.png)

Live source: [versions/epsilon/art/previews/round-34-neck-shoulder/worst-bends-v15.png](../../versions/epsilon/art/previews/round-34-neck-shoulder/worst-bends-v15.png)

### junction-4-24-07.png

![junction-4-24-07.png](../assets/0a/0a1d61edeacf9fec0eea7879e0ae4b5aac79948b7fe70767fb19ef9ca638c2f1.png)

Live source: [versions/epsilon/art/source/round-34-neck-shoulder/user-feedback/junction-4-24-07.png](../../versions/epsilon/art/source/round-34-neck-shoulder/user-feedback/junction-4-24-07.png)

### junction-4-24-21.png

![junction-4-24-21.png](../assets/80/80f8f4e1a1cb01a19478a9a4da23d96269d1860d4d5574446b45eea309dc4c54.png)

Live source: [versions/epsilon/art/source/round-34-neck-shoulder/user-feedback/junction-4-24-21.png](../../versions/epsilon/art/source/round-34-neck-shoulder/user-feedback/junction-4-24-21.png)

## Sources, prompts and reports

- [COORDINATION.md](../assets/38/38ee4ac55aa03a41bbb825fd9c25425f2585035b15a1de87cd500b9bfe904974.md.txt) — [versions/epsilon/COORDINATION.md](../../versions/epsilon/COORDINATION.md)
- [PLAN.md](../assets/a0/a0058ce8196c99d73c7784a3c96b7aad6af2110bd637267842a83e89e0320f8f.md.txt) — [versions/epsilon/PLAN.md](../../versions/epsilon/PLAN.md)
- [PRODUCTION.md](../assets/82/823dec295bcfce33e00fd11e9dba60337b3b158c13a5063699da3f68ed95de4a.md.txt) — [versions/epsilon/PRODUCTION.md](../../versions/epsilon/PRODUCTION.md)
- [README.md](../assets/38/380b2915d3f3ec2a25d68d02f4f0f9f3a2faba0fecebef9c7fb67d8c0eebeb3b.md.txt) — [versions/epsilon/README.md](../../versions/epsilon/README.md)
- [manifest.json](../assets/33/3308ee9211915e12b12b79d162b78047cb2e9b15280c3975b6338274680bcbc0.json) — [versions/epsilon/art/exports/snake-bandana-v15/manifest.json](../../versions/epsilon/art/exports/snake-bandana-v15/manifest.json)
- [README.md](../assets/72/723e83db3080707d4aa6bcb20afcbf6e7d03169bca2fae54ef3b56178afcb764.md.txt) — [versions/epsilon/art/previews/round-34-neck-shoulder/README.md](../../versions/epsilon/art/previews/round-34-neck-shoulder/README.md)
- [cloth-cleanup-v15.json](../assets/a6/a678de03438680646c1e33e82237e02420119f62a74be8946d7238b902cc3b31.json) — [versions/epsilon/art/previews/round-34-neck-shoulder/cloth-cleanup-v15.json](../../versions/epsilon/art/previews/round-34-neck-shoulder/cloth-cleanup-v15.json)
- [cloth-provenance-v15.json](../assets/22/22414928aef0a4f2c1aff77b108e1625193b03ad26cadd1618be0e66ce16db4f.json) — [versions/epsilon/art/previews/round-34-neck-shoulder/cloth-provenance-v15.json](../../versions/epsilon/art/previews/round-34-neck-shoulder/cloth-provenance-v15.json)
- [cloth-recomposition-v15.json](../assets/2c/2cebf7d74522b335768adb26812e0b6a4cb71e710a09a41eb1b895d5f91ba50d.json) — [versions/epsilon/art/previews/round-34-neck-shoulder/cloth-recomposition-v15.json](../../versions/epsilon/art/previews/round-34-neck-shoulder/cloth-recomposition-v15.json)
- [cloth-trial-a-cloth-cleanup-v15.json](../assets/89/897c78fbf0b6f2428b2d268f0bac759e853d82103f99bffc5b6a1f72b86b67b7.json) — [versions/epsilon/art/previews/round-34-neck-shoulder/cloth-trial-a-cloth-cleanup-v15.json](../../versions/epsilon/art/previews/round-34-neck-shoulder/cloth-trial-a-cloth-cleanup-v15.json)
- [manifest.json](../assets/96/96c94ce20d2834e9212fa7103f199fa7b0757d7e5b330c1c19d2c5f8c41506b1.json) — [versions/epsilon/art/previews/round-34-neck-shoulder/cloth-trial-a/manifest.json](../../versions/epsilon/art/previews/round-34-neck-shoulder/cloth-trial-a/manifest.json)
- [diagnosis-final-test_snake_approved_head.txt](../assets/1a/1adaa05bec3c35f62e3ba8248722945e3dbdf2a3bb88b8d3524a588f6352b9b0.txt) — [versions/epsilon/art/previews/round-34-neck-shoulder/diagnosis-final-test_snake_approved_head.txt](../../versions/epsilon/art/previews/round-34-neck-shoulder/diagnosis-final-test_snake_approved_head.txt)
- [diagnosis-final-test_snake_rig.txt](../assets/7e/7e16f9740136c86121cd7b7bad540bbb472e30916150c3a8a18e71d3fb8599bc.txt) — [versions/epsilon/art/previews/round-34-neck-shoulder/diagnosis-final-test_snake_rig.txt](../../versions/epsilon/art/previews/round-34-neck-shoulder/diagnosis-final-test_snake_rig.txt)
- [diagnosis-final-test_snake_skin_cloth.txt](../assets/e5/e5c62d5262d6b17c61b740cbfa98cc8119f43134f44088d2a9b1c13044ed0cbb.txt) — [versions/epsilon/art/previews/round-34-neck-shoulder/diagnosis-final-test_snake_skin_cloth.txt](../../versions/epsilon/art/previews/round-34-neck-shoulder/diagnosis-final-test_snake_skin_cloth.txt)
- [diagnosis-fixture-error-v15.txt](../assets/2f/2f24e2836eefa32198dcc8ef29632d4cb12ff0b17cbdedbbb8334b0e88f937ee.txt) — [versions/epsilon/art/previews/round-34-neck-shoulder/diagnosis-fixture-error-v15.txt](../../versions/epsilon/art/previews/round-34-neck-shoulder/diagnosis-fixture-error-v15.txt)
- [diagnosis-minimal-test_snake_approved_head.txt](../assets/06/06ed5aec5ca172da96fbfde4ae5a4f4aeca53d897c187f3d9ea5240090b112e7.txt) — [versions/epsilon/art/previews/round-34-neck-shoulder/diagnosis-minimal-test_snake_approved_head.txt](../../versions/epsilon/art/previews/round-34-neck-shoulder/diagnosis-minimal-test_snake_approved_head.txt)
- [diagnosis-minimal-test_snake_rig.txt](../assets/3a/3adeabedf93c8a4a1b8cf426c7a46e886ee79b49a911e1eed5e033f5050e9bf2.txt) — [versions/epsilon/art/previews/round-34-neck-shoulder/diagnosis-minimal-test_snake_rig.txt](../../versions/epsilon/art/previews/round-34-neck-shoulder/diagnosis-minimal-test_snake_rig.txt)
- [diagnosis-minimal-test_snake_skin_cloth.txt](../assets/22/22e558e9a7c748a7f974eeeb1518492b7cb0216578f929b2e8eac997abba6741.txt) — [versions/epsilon/art/previews/round-34-neck-shoulder/diagnosis-minimal-test_snake_skin_cloth.txt](../../versions/epsilon/art/previews/round-34-neck-shoulder/diagnosis-minimal-test_snake_skin_cloth.txt)
- [diagnosis-regression-asymmetric-v15.txt](../assets/19/192e0f2c298171eff1e7ef131dc38b39f3c40740fda24e330841114823772c5e.txt) — [versions/epsilon/art/previews/round-34-neck-shoulder/diagnosis-regression-asymmetric-v15.txt](../../versions/epsilon/art/previews/round-34-neck-shoulder/diagnosis-regression-asymmetric-v15.txt)
- [diagnosis-regression-continuous-plane-v15.txt](../assets/be/be83dbe9142ea37c0078ddc22f73d72ff303f0fe6a25405e98c7210f63f61435.txt) — [versions/epsilon/art/previews/round-34-neck-shoulder/diagnosis-regression-continuous-plane-v15.txt](../../versions/epsilon/art/previews/round-34-neck-shoulder/diagnosis-regression-continuous-plane-v15.txt)
- [diagnosis-regression-cubic-cap-step-v15.txt](../assets/9c/9c986e5e699f6b9b6b6632b56ea15ae4849ed4da68235d13f130a94a266169eb.txt) — [versions/epsilon/art/previews/round-34-neck-shoulder/diagnosis-regression-cubic-cap-step-v15.txt](../../versions/epsilon/art/previews/round-34-neck-shoulder/diagnosis-regression-cubic-cap-step-v15.txt) · [versions/epsilon/art/previews/round-34-neck-shoulder/diagnosis-regression-cubic-cap-v15.txt](../../versions/epsilon/art/previews/round-34-neck-shoulder/diagnosis-regression-cubic-cap-v15.txt)
- [diagnosis-regression-handles-v15.txt](../assets/e7/e763ed8d10e1a88e856fda9e7c48487791530444816f0adfd4c631ba532f1615.txt) — [versions/epsilon/art/previews/round-34-neck-shoulder/diagnosis-regression-handles-v15.txt](../../versions/epsilon/art/previews/round-34-neck-shoulder/diagnosis-regression-handles-v15.txt)
- [diagnosis-regression-hermite68-exposed-v15.txt](../assets/4a/4ae01dfd48b335f8a384af90b10fe5580d490a52433aebbb6cb913fcdbb11803.txt) — [versions/epsilon/art/previews/round-34-neck-shoulder/diagnosis-regression-hermite68-exposed-v15.txt](../../versions/epsilon/art/previews/round-34-neck-shoulder/diagnosis-regression-hermite68-exposed-v15.txt) · [versions/epsilon/art/previews/round-34-neck-shoulder/diagnosis-regression-hermite68-v15.txt](../../versions/epsilon/art/previews/round-34-neck-shoulder/diagnosis-regression-hermite68-v15.txt)
- [diagnosis-regression-minimal-v15.txt](../assets/7e/7e9d3cc82fffc41da320e0bce9aa468ac25d95dc030e6f4e9db340aa698b267a.txt) — [versions/epsilon/art/previews/round-34-neck-shoulder/diagnosis-regression-minimal-v15.txt](../../versions/epsilon/art/previews/round-34-neck-shoulder/diagnosis-regression-minimal-v15.txt)
- [diagnosis-regression-quintic-v15.txt](../assets/d8/d883b4ac0592a82c738f7466c4ccad1b6c05694943678a46ea343f319af6db91.txt) — [versions/epsilon/art/previews/round-34-neck-shoulder/diagnosis-regression-quintic-v15.txt](../../versions/epsilon/art/previews/round-34-neck-shoulder/diagnosis-regression-quintic-v15.txt)
- [diagnosis-regression-soft-handles-v15.txt](../assets/82/8272e702cf77dcd7dd824e807782d0aa8f9e4a9fb8410be43deaabb956d85cf0.txt) — [versions/epsilon/art/previews/round-34-neck-shoulder/diagnosis-regression-soft-handles-v15.txt](../../versions/epsilon/art/previews/round-34-neck-shoulder/diagnosis-regression-soft-handles-v15.txt)
- [diagnosis-regression-v15.txt](../assets/3b/3bceab710fe83a6035ad30a5482e7d34dfc6ac0551ca61c1d0beae3e05567a08.txt) — [versions/epsilon/art/previews/round-34-neck-shoulder/diagnosis-regression-v15.txt](../../versions/epsilon/art/previews/round-34-neck-shoulder/diagnosis-regression-v15.txt)
- [diagnosis-rig-cubic-cap-v15.gd.txt](../assets/11/1129d4515494b78d5f2eccaa715dee91c1474966a4d85629775a8e333b30ecd9.txt) — [versions/epsilon/art/previews/round-34-neck-shoulder/diagnosis-rig-cubic-cap-v15.gd.txt](../../versions/epsilon/art/previews/round-34-neck-shoulder/diagnosis-rig-cubic-cap-v15.gd.txt)
- [diagnosis-rig-hermite68-v15.gd.txt](../assets/77/77c770b8531c58ad413fcdd06a1f634d031a92384fde7f7ad17f5385bb6544ed.txt) — [versions/epsilon/art/previews/round-34-neck-shoulder/diagnosis-rig-hermite68-v15.gd.txt](../../versions/epsilon/art/previews/round-34-neck-shoulder/diagnosis-rig-hermite68-v15.gd.txt)
- [diagnosis-rig-minimal-v15.gd.txt](../assets/8e/8e61549dc44a8ae41d6354f392451a929c0591ec9d32eb500994d2fef7534123.txt) — [versions/epsilon/art/previews/round-34-neck-shoulder/diagnosis-rig-minimal-v15.gd.txt](../../versions/epsilon/art/previews/round-34-neck-shoulder/diagnosis-rig-minimal-v15.gd.txt)
- [diagnosis-rig-quintic-cap-v15.gd.txt](../assets/82/8271e4f94bb2a80148dfdb0b7e1d459f10425a67765b1810d65d750152766b2d.txt) — [versions/epsilon/art/previews/round-34-neck-shoulder/diagnosis-rig-quintic-cap-v15.gd.txt](../../versions/epsilon/art/previews/round-34-neck-shoulder/diagnosis-rig-quintic-cap-v15.gd.txt)
- [diagnosis-rig-soft-handles-v15.gd.txt](../assets/a4/a44d3158d0279ae4b5aded8851f14dd4c9ab067fbf7320ca3b533595fa0ff138.txt) — [versions/epsilon/art/previews/round-34-neck-shoulder/diagnosis-rig-soft-handles-v15.gd.txt](../../versions/epsilon/art/previews/round-34-neck-shoulder/diagnosis-rig-soft-handles-v15.gd.txt)
- [diagnosis-sections-calibrated-v15.json](../assets/0b/0be7d10494d004c97b8d4f450b8e3d67544fa6c941479aae3473119b336313ae.json) — [versions/epsilon/art/previews/round-34-neck-shoulder/diagnosis-sections-calibrated-v15.json](../../versions/epsilon/art/previews/round-34-neck-shoulder/diagnosis-sections-calibrated-v15.json)
- [diagnosis-sections-covered-v15.json](../assets/e2/e23f67fb500d48113b67eb63cb7f50d4264d78475c86143a8b8d917a2c8234d8.json) — [versions/epsilon/art/previews/round-34-neck-shoulder/diagnosis-sections-covered-v15.json](../../versions/epsilon/art/previews/round-34-neck-shoulder/diagnosis-sections-covered-v15.json)
- [diagnosis-sections-final-v15.json](../assets/94/94bdbf8b6c5ebee7e9f66951e89dcb7ccc8f6482b4ab592f280925012609cd81.json) — [versions/epsilon/art/previews/round-34-neck-shoulder/diagnosis-sections-final-v15.json](../../versions/epsilon/art/previews/round-34-neck-shoulder/diagnosis-sections-final-v15.json)
- [diagnosis-sections-v14.json](../assets/b2/b28badbe54384ce79e9f3100581046c2f18f2b24af107f2e8f4b4894edd4be75.json) — [versions/epsilon/art/previews/round-34-neck-shoulder/diagnosis-sections-v14.json](../../versions/epsilon/art/previews/round-34-neck-shoulder/diagnosis-sections-v14.json)
- [diagnosis-sections-v15.json](../assets/50/5048cc557885c031bdbed8cfe668d4345fd6be902de2e493e2bc0dbbcea3a1d9.json) — [versions/epsilon/art/previews/round-34-neck-shoulder/diagnosis-sections-v15.json](../../versions/epsilon/art/previews/round-34-neck-shoulder/diagnosis-sections-v15.json)
- [test_arena_motion_path.txt](../assets/11/11e8bd7b7ba1f1f0eed0debc709dfdc66d773ab70a601b01365b73fa0484775b.txt) — [versions/epsilon/art/previews/round-34-neck-shoulder/engine-checks/test_arena_motion_path.txt](../../versions/epsilon/art/previews/round-34-neck-shoulder/engine-checks/test_arena_motion_path.txt)
- [test_arena_motion_review.txt](../assets/38/3851fa5e509babf9452aa28afcf8c8cdd7b06554041a0c8001c391e48eb28313.txt) — [versions/epsilon/art/previews/round-34-neck-shoulder/engine-checks/test_arena_motion_review.txt](../../versions/epsilon/art/previews/round-34-neck-shoulder/engine-checks/test_arena_motion_review.txt)
- [test_arena_review.txt](../assets/1c/1cdc4a0d219b0fe517f254217e4df48e3440314e4955fcf1e732c85903b84809.txt) — [versions/epsilon/art/previews/round-34-neck-shoulder/engine-checks/test_arena_review.txt](../../versions/epsilon/art/previews/round-34-neck-shoulder/engine-checks/test_arena_review.txt)
- [test_arena_review_v2.txt](../assets/76/76842f39f909dd216b85c7c776c0e5334b8f7f2810c6b9add1740409a2015845.txt) — [versions/epsilon/art/previews/round-34-neck-shoulder/engine-checks/test_arena_review_v2.txt](../../versions/epsilon/art/previews/round-34-neck-shoulder/engine-checks/test_arena_review_v2.txt)
- [test_arena_review_v3.txt](../assets/8c/8c991395e4ee585efa353a003291818f4102355fe6b0b543734d16f81c7903b2.txt) — [versions/epsilon/art/previews/round-34-neck-shoulder/engine-checks/test_arena_review_v3.txt](../../versions/epsilon/art/previews/round-34-neck-shoulder/engine-checks/test_arena_review_v3.txt)
- [test_arena_review_v4.txt](../assets/04/0419d14d6d19a748faf2a2eccb00cd9b066d990aaf7091573da1b848baf50790.txt) — [versions/epsilon/art/previews/round-34-neck-shoulder/engine-checks/test_arena_review_v4.txt](../../versions/epsilon/art/previews/round-34-neck-shoulder/engine-checks/test_arena_review_v4.txt)
- [test_coordinated_head.txt](../assets/64/6414fefd1118dab08fbbdd1ad19207a4aa1147003d916eca408510431024adab.txt) — [versions/epsilon/art/previews/round-34-neck-shoulder/engine-checks/test_coordinated_head.txt](../../versions/epsilon/art/previews/round-34-neck-shoulder/engine-checks/test_coordinated_head.txt)
- [test_coordination.txt](../assets/fd/fd2cbd173cf73ad6ccb1aa4950aded201ba06776c94fc45846ec1b3049c4c6a1.txt) — [versions/epsilon/art/previews/round-34-neck-shoulder/engine-checks/test_coordination.txt](../../versions/epsilon/art/previews/round-34-neck-shoulder/engine-checks/test_coordination.txt)
- [test_directional_review.txt](../assets/9b/9b113362c2b5237d6eea4bfcecfaba387e132d5e051960c698b728baf6f09969.txt) — [versions/epsilon/art/previews/round-34-neck-shoulder/engine-checks/test_directional_review.txt](../../versions/epsilon/art/previews/round-34-neck-shoulder/engine-checks/test_directional_review.txt)
- [test_food_library.txt](../assets/a4/a4d60a61430a824daf3f68c3a1876fa19e268cbd88c0da7d157422a74df87d90.txt) — [versions/epsilon/art/previews/round-34-neck-shoulder/engine-checks/test_food_library.txt](../../versions/epsilon/art/previews/round-34-neck-shoulder/engine-checks/test_food_library.txt)
- [test_neck_shoulder.txt](../assets/ce/ce14708a87309c504de65a83968459260f3f5162d6467c037897906645ff2c95.txt) — [versions/epsilon/art/previews/round-34-neck-shoulder/engine-checks/test_neck_shoulder.txt](../../versions/epsilon/art/previews/round-34-neck-shoulder/engine-checks/test_neck_shoulder.txt)
- [test_reference_scene.txt](../assets/98/98a09c2f0b8d83316265cf523d529781e95a87708c1d9586e7220309b9339049.txt) — [versions/epsilon/art/previews/round-34-neck-shoulder/engine-checks/test_reference_scene.txt](../../versions/epsilon/art/previews/round-34-neck-shoulder/engine-checks/test_reference_scene.txt)
- [test_snake_approved_head.txt](../assets/3c/3c86ed6af974555e76432eb3dea526987ad6ae7362c5ac0b04b15ed3ea12d177.txt) — [versions/epsilon/art/previews/round-34-neck-shoulder/engine-checks/test_snake_approved_head.txt](../../versions/epsilon/art/previews/round-34-neck-shoulder/engine-checks/test_snake_approved_head.txt)
- [test_snake_motion_path.txt](../assets/55/55fb61d520aba95b59d13992e9bd8b582c856c2b256d7978e828b3e803e27968.txt) — [versions/epsilon/art/previews/round-34-neck-shoulder/engine-checks/test_snake_motion_path.txt](../../versions/epsilon/art/previews/round-34-neck-shoulder/engine-checks/test_snake_motion_path.txt)
- [test_snake_rig.txt](../assets/1c/1c8f7331fc65f821b3cbc7c4d3848fa4ab73bdd6b146e3d5ecc64870d35be34f.txt) — [versions/epsilon/art/previews/round-34-neck-shoulder/engine-checks/test_snake_rig.txt](../../versions/epsilon/art/previews/round-34-neck-shoulder/engine-checks/test_snake_rig.txt)
- [test_snake_skin_cloth.txt](../assets/0e/0e004e74bc2603931d6eb2b7a85c98a53b560d3266ffcdea50fe176ce8111e32.txt) — [versions/epsilon/art/previews/round-34-neck-shoulder/engine-checks/test_snake_skin_cloth.txt](../../versions/epsilon/art/previews/round-34-neck-shoulder/engine-checks/test_snake_skin_cloth.txt)
- [test_sprite_lab.txt](../assets/16/16f0e9a076b9c7cf4dc4723186b33ec35f609ea05b3eb9db9ce26b316f7d8a90.txt) — [versions/epsilon/art/previews/round-34-neck-shoulder/engine-checks/test_sprite_lab.txt](../../versions/epsilon/art/previews/round-34-neck-shoulder/engine-checks/test_sprite_lab.txt)
- [test_web_review.txt](../assets/ff/ffcb9d4dad55a51e26c7de1b650b35daf0e05c94c38fb472549502cabf0c61ec.txt) — [versions/epsilon/art/previews/round-34-neck-shoulder/engine-checks/test_web_review.txt](../../versions/epsilon/art/previews/round-34-neck-shoulder/engine-checks/test_web_review.txt)
- [factory-tool-tests.txt](../assets/90/90894984f73769fedefbae1fe244121240bae0cc9d025a02d19777a4c8128eb1.txt) — [versions/epsilon/art/previews/round-34-neck-shoulder/factory-tool-tests.txt](../../versions/epsilon/art/previews/round-34-neck-shoulder/factory-tool-tests.txt)
- [history-tool-tests.txt](../assets/9d/9d605036133295df320c55d25207790bd7275ad8707742a36b99346d2ef5bfd9.txt) — [versions/epsilon/art/previews/round-34-neck-shoulder/history-tool-tests.txt](../../versions/epsilon/art/previews/round-34-neck-shoulder/history-tool-tests.txt)
- [native-checks-v15.json](../assets/03/03ca3f01e27fcdf254d3a328669574f50c8ff7079af65a9a9d77d50a9f991061.json) — [versions/epsilon/art/previews/round-34-neck-shoulder/native-checks-v15.json](../../versions/epsilon/art/previews/round-34-neck-shoulder/native-checks-v15.json)
- [neck-checks-final-v15.json](../assets/cf/cf69bf9fe51957bd5a97d9ceb93905a0be14c94d5df234458dd5570aacf17924.json) — [versions/epsilon/art/previews/round-34-neck-shoulder/neck-checks-final-v15.json](../../versions/epsilon/art/previews/round-34-neck-shoulder/neck-checks-final-v15.json)
- [neck-shoulder-turns-v15.json](../assets/6c/6c5122461efb555e5e1e9eb20f167ed591c21c11d3c86de1e1f3f42e0d1acbf0.json) — [versions/epsilon/art/previews/round-34-neck-shoulder/neck-shoulder-turns-v15.json](../../versions/epsilon/art/previews/round-34-neck-shoulder/neck-shoulder-turns-v15.json)
- [snake_rig.gd](../assets/24/24c246bfba644193ec8d6ec0cbea582662448f05acdab6ee8d2f183549040417.gd) — [versions/epsilon/presentation/snake_rig.gd](../../versions/epsilon/presentation/snake_rig.gd)
- [snake_skin.gdshader](../assets/80/80ffe417c35fd44fc1a4eefd0331789dfda3644a2e1390ec393345d3d88a31f0.gdshader) — [versions/epsilon/presentation/snake_skin.gdshader](../../versions/epsilon/presentation/snake_skin.gdshader)
- [capture_neck_shoulder.gd](../assets/a9/a926b87e8fe3fc9e90d82dd13bb7f314ee6d9adea625b5c8cb8b31d0c176cf01.gd) — [versions/epsilon/tests/capture_neck_shoulder.gd](../../versions/epsilon/tests/capture_neck_shoulder.gd)
- [capture_neck_shoulder_diagnosis.gd](../assets/c7/c78a02ef715368845d21753350fdc89e977112f371fb8ada37cf1584583dd39e.gd) — [versions/epsilon/tests/capture_neck_shoulder_diagnosis.gd](../../versions/epsilon/tests/capture_neck_shoulder_diagnosis.gd)
- [capture_neck_shoulder_profile.gd](../assets/7b/7bef8177676ff84a67368d19222881fb7d97a50a87be9ba8b32a143253cd8863.gd) — [versions/epsilon/tests/capture_neck_shoulder_profile.gd](../../versions/epsilon/tests/capture_neck_shoulder_profile.gd)
- [capture_neck_shoulder_worst.gd](../assets/a3/a33ecee867ee554522824522844ea6d13e5df5389022390265794431c2d78c9a.gd) — [versions/epsilon/tests/capture_neck_shoulder_worst.gd](../../versions/epsilon/tests/capture_neck_shoulder_worst.gd)
- [test_neck_shoulder.gd](../assets/8f/8ffeabeca4eca55aba96fe4e39dbd5c8cf75b04dd868db3eb2786389a2604812.gd) — [versions/epsilon/tests/test_neck_shoulder.gd](../../versions/epsilon/tests/test_neck_shoulder.gd)
- [test_snake_skin_cloth.gd](../assets/23/2363eed60dab7013671b56fd75e22226f0ea105c0be99269147a513a671c34a0.gd) — [versions/epsilon/tests/test_snake_skin_cloth.gd](../../versions/epsilon/tests/test_snake_skin_cloth.gd)
- [check_godot.sh](../assets/f5/f53db5c6c7db94e04ec270bd0d664dfebe8ab567d2231865e67d190e0b0582f2.sh) — [versions/epsilon/tools/check_godot.sh](../../versions/epsilon/tools/check_godot.sh)
- [clean_neck_shoulder_cloth.gd](../assets/2e/2e80b8a38fb7b36883078c206e528197110ac62b5dafb2571dae64343b0548b2.gd) — [versions/epsilon/tools/clean_neck_shoulder_cloth.gd](../../versions/epsilon/tools/clean_neck_shoulder_cloth.gd)
- [compare_neck_shoulder.gd](../assets/ce/ceb3a94f903d354efe43afd497ca83a21a900a4c0ba3cf0b869be38dc68f4a26.gd) — [versions/epsilon/tools/compare_neck_shoulder.gd](../../versions/epsilon/tools/compare_neck_shoulder.gd)
- [inspect_neck_shoulder_cloth.gd](../assets/35/35ce9ea6df49d83f2fad6b973198bff0b4a6e5042ba9d36db3d2386c5e306b07.gd) — [versions/epsilon/tools/inspect_neck_shoulder_cloth.gd](../../versions/epsilon/tools/inspect_neck_shoulder_cloth.gd)

## Related documentation

- [Shoulder comparisons, commands and limits](../../versions/epsilon/art/previews/round-34-neck-shoulder/README.md)

## Archive record

246 source files, 178 distinct file contents. [Entry metadata](../entries/r21-16-snake-neck-shoulder-v15.json) · [Snapshot hashes and provenance](../index.json)
