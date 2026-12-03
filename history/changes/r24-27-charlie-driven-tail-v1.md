# Charlie tail lags behind body bends and catches up with a soft recoil

[Main changelog](../../CHANGELOG.md) · [History guide](../README.md) · [Previous change](r24-26-food-style-snake-outline-v3.md) · [Next change](r24-28-charlie-bandana-v1.md)

Replace the self-propelled irregular swing with a causal damped response to the occupied body, retaining the rounded floor-seated tip.

Status: review pending. Change date: 2026-11-29.

Files first archived on 2026-11-29. This page displays immutable snapshots; source links open working files.

## What changed

Alexandre found that the independently phased tail swing looked as if the tail moved by itself. The new presentation follows the body like a soft slingshot: resist a bend briefly, catch up, recoil gently and settle. Remove the tail noise and independent sinusoid while retaining the quiet body wave, source artwork, rounded cap, logical rail and exact head timing. No new bitmap artwork or prompts were used.

A new tail-dynamics module samples the occupied body at its adaptive taper root. A clamped 24 px body chord supplies heading; the body-only organic sample supplies lateral offset and slope. Historical accepted growth is reconstructed without seeking or mutating the path. Changes in heading/offset feed the residual of a damped spring (11/s angular frequency, damping0.52, heading lever at most14px). Fixed60Hz elapsed-time reconstruction gives causal lag/recoil and frame-order-independent pause/seek; a stopped driver decays during the route-end hold. Three seconds of history bounds work, omitting only exponentially negligible residuals. No tail-response feedback or per-frame RNG is used.

The response is calculated once per rig refresh, smoothly limited to7px and distributed from the free tip into the adaptive taper, with existing length/corner attenuation and the complete final24px skull overlap fixed. The lateral displacement stays on the floor, and the shared shadow consumes that same offset. Logical occupancy and growth holds remain unchanged. This is a damped visual response rather than full mass-chain physics or accepted production collision clearance.

Final actual-mesh verification passes12,091,441 checks over7,566 poses and3,062,874 triangles, zero reversed/degenerate triangles and exact ground/head attachment. It covers12 routes, five lengths, eight ordered cardinal turns,0/6/12px lift, organic-on/off tight bends, pause and seek. Map integration passes226,887checks/495poses/204,435triangles; all18 required Godot suites pass.

The final causal math check passes1,882 assertions: no anticipation before the occupied root section bends, mirrored turn response, peaklag−3.898px/recoil+0.637px, straightdriver below0.284px, maximum60Hzstep0.259px, stopped settling, exact seek/pause, fixed skull overlap and spatial derivative error below0.000016. Growth/toggle checks pass; all72 protected artwork/head/path/profile/shader states match the starting hashes. Independent read-only source/native review passes. Its separate dense mathematical reproduction supports continuity but is not another engine/device execution.

The initial instantaneous-tangent/18px-lever trial exceeded the chosen0.7px60Hz step limit at0.880px. Exact trial sources, failed math log/report, native frames and passing trial geometry are retained. Smoothing the driver to the occupied chord and reducing its lever to14px lowers the measured maximum step to0.258px without relaxing the threshold. Intermediate nativeafter-v2 footage acquired a yellow grid overlay; retained alongside its composite, it is superseded by clean after-v3 with desktop/GUI input disabled and per-frame grid/guide assertions.

The final ten-second native movie places previous motion left and body-driven motion right, with actual-speed native map crops above and fixed-ground-reference nearest2x tail details below. Two matched five-second segments show a straight start into a bend and the opposite turn. Tail displacement ranges approximately−4.00..+4.04px, height remains0, and pause/seek are pixel-exact. All1,680 before/intermediate/final/composite PNGs are CRC/SHA256 archived. H264 dimensions768×384,24fps,10.000s and independent decoded proof pass. Native platform: macOS Godot4.6.3 Compatibility/AppleM1Pro.

Maintained guides and plan now describe body-driven lag and supersede the independent irregular swing. Unrelated bandana/shadow/outline work and immutable older assets remain preserved. Artistic naturalness, exact original artwork likeness, live gameplay steering/feeding/clearance and Web/phone verification remain separate. No commit, push, deployment or external message was performed.

## Verification

PASS final engine/geometry/map/causality/growth/toggle/source checks; all18 required Godot suites; independent read-only review; clean native240-frame before/after capture, exactpause/seek, zero tail height; all1680 PNGs CRC/SHA256 archived; ten-second H264 dimensions/fps/duration/decodedproof pass. Initial temporal-step failure and contaminated intermediate media retained. Native macOS only; artistic approval, live gameplay and Web/phone remain open. History build and scoped factory gate verify delivery.

```sh
python3 tools/factory.py start charlie-driven-tail-v1 --scope 'epsilon/presentation/charlie2d/head_led_organic_motion.gd' --scope 'epsilon/presentation/charlie2d/head_led_rig.gd' --scope 'epsilon/presentation/charlie2d/head_led_tail_dynamics.gd*' --scope 'epsilon/tests/*driven_tail*' --scope 'epsilon/art/previews/round-57-charlie-driven-tail/**' --scope 'epsilon/README.md' --scope 'epsilon/PLAN.md' --scope 'epsilon/ART-DIRECTION.md' --scope 'epsilon/COORDINATION.md' --scope 'history/entries/r24-27-charlie-driven-tail-v1.json'
epsilon/tools/godot.sh --path epsilon --script res://tests/capture_driven_tail.gd -- --revision=before-v1 (also after-v1, after-v2, final clean after-v3)
epsilon/tools/godot.sh --headless --path epsilon --script res://tests/test_driven_tail.gd -- --revision=v1 (trial) and --revision=v2 (final)
epsilon/tools/godot.sh --headless --path epsilon --script res://art/previews/round-57-charlie-driven-tail/check-drive.gd (trial v1 fails temporal-step limit; corrected v2 passes)
epsilon/tools/godot.sh --headless --path epsilon --script res://art/previews/round-57-charlie-driven-tail/check-growth.gd
epsilon/tools/godot.sh --headless --path epsilon --script res://art/previews/round-57-charlie-driven-tail/map-integration-check.gd -- --revision=map-v1
SINAPS_CHECK_REPORT_DIR=epsilon/art/previews/round-57-charlie-driven-tail/engine-checks-v1 epsilon/tools/check_godot.sh
epsilon/tools/godot.sh --headless --path epsilon --script res://art/previews/round-57-charlie-driven-tail/assemble-motion.gd (also assemble-motion-v2.gd and final assemble-motion-v3.gd)
python3 epsilon/art/previews/round-57-charlie-driven-tail/archive-frames.py
swift -module-cache-path /tmp/sinaps-driven-tail-swift-cache epsilon/tools/encode_coordination_video.swift /tmp/sinaps-driven-tail-comparison-v3 epsilon/art/previews/round-57-charlie-driven-tail/tail-driven-before-after-v1.mp4 24 (outside sandbox)
Python SHA256 comparison of72 protected source states to task starting hashes; parsed final JSON reports and verified all18 suite logs clean
python3 history/tools/history.py build
python3 tools/factory.py verify --session charlie-driven-tail-v1
```

## Videos

### tail-driven-before-after-v1.mp4

<video controls preload="metadata" src="../assets/94/949b9163bdeff14a04a07bb680b63619eb72ac2ab04f056c38879e50701d50b4.mp4" poster="../assets/8c/8c135f685fec7ce06f946edc0c857fae6ed48e06cd6782b812556ca9d6aa5fa8.png"></video>

[Open video](../assets/94/949b9163bdeff14a04a07bb680b63619eb72ac2ab04f056c38879e50701d50b4.mp4)

Live source: [versions/epsilon/art/previews/round-57-charlie-driven-tail/tail-driven-before-after-v1.mp4](../../versions/epsilon/art/previews/round-57-charlie-driven-tail/tail-driven-before-after-v1.mp4)

## Images and artwork

### comparison-frame-048-v1.png

![comparison-frame-048-v1.png](../assets/d4/d49c1bddf30cd8470f662054a34c907299576d501ac1a3652dfc6f93546c1e12.png)

Live source: [versions/epsilon/art/previews/round-57-charlie-driven-tail/comparison-frame-048-v1.png](../../versions/epsilon/art/previews/round-57-charlie-driven-tail/comparison-frame-048-v1.png)

### comparison-frame-048-v2.png

![comparison-frame-048-v2.png](../assets/9e/9e1e67cc1c22439d50cf351cc3750c6c83cbfd46245c91ad48d471c9680f2adc.png)

Live source: [versions/epsilon/art/previews/round-57-charlie-driven-tail/comparison-frame-048-v2.png](../../versions/epsilon/art/previews/round-57-charlie-driven-tail/comparison-frame-048-v2.png)

### comparison-frame-048-v3.png

![comparison-frame-048-v3.png](../assets/4b/4b4f992010cf957634ad68ce42890687cd3d01eacdfd2196e570b3a9787630ce.png)

Live source: [versions/epsilon/art/previews/round-57-charlie-driven-tail/comparison-frame-048-v3.png](../../versions/epsilon/art/previews/round-57-charlie-driven-tail/comparison-frame-048-v3.png)

### comparison-motion-strip-v1.png

![comparison-motion-strip-v1.png](../assets/e2/e24aefef52e4a7500611636b05a11e14b035418edefa2c2881008ca3c8ba97cc.png)

Live source: [versions/epsilon/art/previews/round-57-charlie-driven-tail/comparison-motion-strip-v1.png](../../versions/epsilon/art/previews/round-57-charlie-driven-tail/comparison-motion-strip-v1.png)

### comparison-motion-strip-v2.png

![comparison-motion-strip-v2.png](../assets/b4/b45448cf6dbc903ccc758aa7c82480d92d7e4beb25b1c92972727eb94188b507.png)

Live source: [versions/epsilon/art/previews/round-57-charlie-driven-tail/comparison-motion-strip-v2.png](../../versions/epsilon/art/previews/round-57-charlie-driven-tail/comparison-motion-strip-v2.png)

### comparison-motion-strip-v3.png

![comparison-motion-strip-v3.png](../assets/02/027dda3256ba1d0998abaf84e42305a92a9e3cc3f9493ab0e69329f9ae539f2d.png)

Live source: [versions/epsilon/art/previews/round-57-charlie-driven-tail/comparison-motion-strip-v3.png](../../versions/epsilon/art/previews/round-57-charlie-driven-tail/comparison-motion-strip-v3.png)

### map-clean-after-v1.png

![map-clean-after-v1.png](../assets/0c/0c58dffb30b6ef300da2bffeba6fc423b9f0242e33db7f7bb373c7512d9ac5d5.png)

Live source: [versions/epsilon/art/previews/round-57-charlie-driven-tail/map-clean-after-v1.png](../../versions/epsilon/art/previews/round-57-charlie-driven-tail/map-clean-after-v1.png)

### map-clean-after-v2.png

![map-clean-after-v2.png](../assets/ea/ea0fe1f855a922f500f2cbd838e6ef7baae9116865185d0bf06ad536afdfad68.png)

Live source: [versions/epsilon/art/previews/round-57-charlie-driven-tail/map-clean-after-v2.png](../../versions/epsilon/art/previews/round-57-charlie-driven-tail/map-clean-after-v2.png)

### map-clean-after-v3.png

![map-clean-after-v3.png](../assets/e0/e05163af1a073f234a2d551c0e73b904e9b97f86f8704229d405d0a539b61232.png)

Live source: [versions/epsilon/art/previews/round-57-charlie-driven-tail/map-clean-after-v3.png](../../versions/epsilon/art/previews/round-57-charlie-driven-tail/map-clean-after-v3.png)

### map-clean-before-v1.png

![map-clean-before-v1.png](../assets/de/de0e986b8cac559b47e12645c98e2d77a9a7125de265dac721317c130e7b7860.png)

Live source: [versions/epsilon/art/previews/round-57-charlie-driven-tail/map-clean-before-v1.png](../../versions/epsilon/art/previews/round-57-charlie-driven-tail/map-clean-before-v1.png)

### map-guides-after-v1.png

![map-guides-after-v1.png](../assets/69/690094d40ef7bac20e75d497a0d3f68b5bddad6a59b7dcc5bc00883427937760.png)

Live source: [versions/epsilon/art/previews/round-57-charlie-driven-tail/map-guides-after-v1.png](../../versions/epsilon/art/previews/round-57-charlie-driven-tail/map-guides-after-v1.png)

### map-guides-after-v2.png

![map-guides-after-v2.png](../assets/12/124bd94e71c3cbd4d1f764375ef7785e2693ac9f46cee2a04ca9d4359c434e91.png)

Live source: [versions/epsilon/art/previews/round-57-charlie-driven-tail/map-guides-after-v2.png](../../versions/epsilon/art/previews/round-57-charlie-driven-tail/map-guides-after-v2.png) · [versions/epsilon/art/previews/round-57-charlie-driven-tail/map-guides-after-v3.png](../../versions/epsilon/art/previews/round-57-charlie-driven-tail/map-guides-after-v3.png)

### map-guides-before-v1.png

![map-guides-before-v1.png](../assets/62/62020c9da0d43124444630e4f255b464cfb850cc3256d885dccd11adfe6ca199.png)

Live source: [versions/epsilon/art/previews/round-57-charlie-driven-tail/map-guides-before-v1.png](../../versions/epsilon/art/previews/round-57-charlie-driven-tail/map-guides-before-v1.png)

### native-detail-after-v1.png

![native-detail-after-v1.png](../assets/88/8816792acc6f14a1f94df562674d2a36a7ae66bdec7f813879c577b2b5307778.png)

Live source: [versions/epsilon/art/previews/round-57-charlie-driven-tail/native-detail-after-v1.png](../../versions/epsilon/art/previews/round-57-charlie-driven-tail/native-detail-after-v1.png)

### native-detail-after-v2.png

![native-detail-after-v2.png](../assets/e6/e6cc35029bdb04e1b695311d57854a0126f7a42c9c3e54316ca9e246ba8768ab.png)

Live source: [versions/epsilon/art/previews/round-57-charlie-driven-tail/native-detail-after-v2.png](../../versions/epsilon/art/previews/round-57-charlie-driven-tail/native-detail-after-v2.png)

### native-detail-after-v3.png

![native-detail-after-v3.png](../assets/ef/ef00352879f2121c5779e5ac915bc41f1ff7d526efb5308612d799194c2a2927.png)

Live source: [versions/epsilon/art/previews/round-57-charlie-driven-tail/native-detail-after-v3.png](../../versions/epsilon/art/previews/round-57-charlie-driven-tail/native-detail-after-v3.png)

### native-detail-before-v1.png

![native-detail-before-v1.png](../assets/fb/fb7e7b6072daa2b4cc1ba2f81e46405e27757f3781bcdc42d91d628eff24811f.png)

Live source: [versions/epsilon/art/previews/round-57-charlie-driven-tail/native-detail-before-v1.png](../../versions/epsilon/art/previews/round-57-charlie-driven-tail/native-detail-before-v1.png)

### tail-driven-before-after-v1.proof.png

![tail-driven-before-after-v1.proof.png](../assets/8c/8c135f685fec7ce06f946edc0c857fae6ed48e06cd6782b812556ca9d6aa5fa8.png)

Live source: [versions/epsilon/art/previews/round-57-charlie-driven-tail/tail-driven-before-after-v1.proof.png](../../versions/epsilon/art/previews/round-57-charlie-driven-tail/tail-driven-before-after-v1.proof.png)

### tail-motion-strip-after-v1.png

![tail-motion-strip-after-v1.png](../assets/52/52847a71e78a10185b1d9bd5c47c4725630c73b371eb8761235731cbcb201242.png)

Live source: [versions/epsilon/art/previews/round-57-charlie-driven-tail/tail-motion-strip-after-v1.png](../../versions/epsilon/art/previews/round-57-charlie-driven-tail/tail-motion-strip-after-v1.png)

### tail-motion-strip-after-v2.png

![tail-motion-strip-after-v2.png](../assets/81/81ba68dbe88e3cae8c6c773c42bb9a3ceebc0a684d69c8561d0a90b95a9deb03.png)

Live source: [versions/epsilon/art/previews/round-57-charlie-driven-tail/tail-motion-strip-after-v2.png](../../versions/epsilon/art/previews/round-57-charlie-driven-tail/tail-motion-strip-after-v2.png)

### tail-motion-strip-after-v3.png

![tail-motion-strip-after-v3.png](../assets/1a/1a2f2480f0c4ba6da3f9090053ec051941b862aa3864bcf294ebf6a4999653e1.png)

Live source: [versions/epsilon/art/previews/round-57-charlie-driven-tail/tail-motion-strip-after-v3.png](../../versions/epsilon/art/previews/round-57-charlie-driven-tail/tail-motion-strip-after-v3.png)

### tail-motion-strip-before-v1.png

![tail-motion-strip-before-v1.png](../assets/a5/a5e987fc6732e0aeb7821f23d97c5b0b70810fc882e8b0647c10318ddb548dbe.png)

Live source: [versions/epsilon/art/previews/round-57-charlie-driven-tail/tail-motion-strip-before-v1.png](../../versions/epsilon/art/previews/round-57-charlie-driven-tail/tail-motion-strip-before-v1.png)

## Sources, prompts and reports

- [ART-DIRECTION.md](../assets/16/162aee2773a5308b6d1cdc6daa2246125775e07350ac8f50b9d473560141426d.md.txt) — [versions/epsilon/ART-DIRECTION.md](../../versions/epsilon/ART-DIRECTION.md)
- [COORDINATION.md](../assets/a8/a8cb143133e6a87dee2829440d3f736a640932c572411496862e9e39b0531fa8.md.txt) — [versions/epsilon/COORDINATION.md](../../versions/epsilon/COORDINATION.md)
- [PLAN.md](../assets/3a/3a9785bbb5fe0023484f4693e015b74e851b25cfa5d0f303a097039f9262a464.md.txt) — [versions/epsilon/PLAN.md](../../versions/epsilon/PLAN.md)
- [README.md](../assets/61/610ca70c40f65c0cb56e2c6407a6792fce830d5a3c6a0667d49516e71249ad38.md.txt) — [versions/epsilon/README.md](../../versions/epsilon/README.md)
- [README.md](../assets/c1/c166f43e55b04cb24053d658b0503f2855a383fbdefbe25fcf70ccb0758d3b70.md.txt) — [versions/epsilon/art/previews/round-57-charlie-driven-tail/README.md](../../versions/epsilon/art/previews/round-57-charlie-driven-tail/README.md)
- [archive-frames.py](../assets/f9/f922565f5f26e8fd42af200c4515927841b1fb73aa8e4371d5f63b2f78b35415.py) — [versions/epsilon/art/previews/round-57-charlie-driven-tail/archive-frames.py](../../versions/epsilon/art/previews/round-57-charlie-driven-tail/archive-frames.py)
- [assemble-motion-v2.gd](../assets/18/1847d1f23f70345c0d6f5929af624727c79053668e2e2e3700427d24cb059f48.gd) — [versions/epsilon/art/previews/round-57-charlie-driven-tail/assemble-motion-v2.gd](../../versions/epsilon/art/previews/round-57-charlie-driven-tail/assemble-motion-v2.gd)
- [assemble-motion-v3.gd](../assets/89/891eccae4be9963abffa208738aea9cd3db8abc8d4e6df00686e53be3a19c5d7.gd) — [versions/epsilon/art/previews/round-57-charlie-driven-tail/assemble-motion-v3.gd](../../versions/epsilon/art/previews/round-57-charlie-driven-tail/assemble-motion-v3.gd)
- [assemble-motion.gd](../assets/7a/7a81fac7f6fae37f4a665cc5161941e8091623c298d9f88f6af78034c50cd207.gd) — [versions/epsilon/art/previews/round-57-charlie-driven-tail/assemble-motion.gd](../../versions/epsilon/art/previews/round-57-charlie-driven-tail/assemble-motion.gd)
- [assembly-v1.txt](../assets/0c/0c1437117c1d3b19bfdb6bf7690f0af6b7e08781beae73fa4e32667e6014d62d.txt) — [versions/epsilon/art/previews/round-57-charlie-driven-tail/assembly-v1.txt](../../versions/epsilon/art/previews/round-57-charlie-driven-tail/assembly-v1.txt)
- [assembly-v2.txt](../assets/76/766eac65d2a8139f1df7bbc295c934ce72f66fd692fdd0d0b13d925c98876452.txt) — [versions/epsilon/art/previews/round-57-charlie-driven-tail/assembly-v2.txt](../../versions/epsilon/art/previews/round-57-charlie-driven-tail/assembly-v2.txt)
- [assembly-v3.txt](../assets/7d/7d163f8cf114395ebc699c3515ff39b530820c4af0b62b09608b9d5b56b180f0.txt) — [versions/epsilon/art/previews/round-57-charlie-driven-tail/assembly-v3.txt](../../versions/epsilon/art/previews/round-57-charlie-driven-tail/assembly-v3.txt)
- [check-drive.gd](../assets/1c/1c942fd425661314e7e440a254c0c7a7a56b4c15fa1b89ca37d299e7d13036f7.gd) — [versions/epsilon/art/previews/round-57-charlie-driven-tail/check-drive.gd](../../versions/epsilon/art/previews/round-57-charlie-driven-tail/check-drive.gd)
- [check-growth.gd](../assets/8c/8cabe78ddb623cd2db03a610fe0093202b26db67fb4c322ba1cc28a60c39a42e.gd) — [versions/epsilon/art/previews/round-57-charlie-driven-tail/check-growth.gd](../../versions/epsilon/art/previews/round-57-charlie-driven-tail/check-growth.gd)
- [checks-v1.txt](../assets/2f/2f728a75bf319f2d2d8a20cbb17f87920e77b0f8d42a8729ec34e29fcf3f42c4.txt) — [versions/epsilon/art/previews/round-57-charlie-driven-tail/checks-v1.txt](../../versions/epsilon/art/previews/round-57-charlie-driven-tail/checks-v1.txt)
- [checks-v2.txt](../assets/3c/3c3f7ab5d3ee2f1c77af3102efca18df47cf113f56710f298708e24859a2540c.txt) — [versions/epsilon/art/previews/round-57-charlie-driven-tail/checks-v2.txt](../../versions/epsilon/art/previews/round-57-charlie-driven-tail/checks-v2.txt)
- [drive-check-v1.json](../assets/00/00c9e576b5733ab4a05ec6ce041a4f9772298a3797c44a4ab68fae48ea806d29.json) — [versions/epsilon/art/previews/round-57-charlie-driven-tail/drive-check-v1.json](../../versions/epsilon/art/previews/round-57-charlie-driven-tail/drive-check-v1.json)
- [drive-check-v1.txt](../assets/c4/c4a0270bdc1f840736515b39cb6d82107f3eb37edcacd063d0f0069ef15b629f.txt) — [versions/epsilon/art/previews/round-57-charlie-driven-tail/drive-check-v1.txt](../../versions/epsilon/art/previews/round-57-charlie-driven-tail/drive-check-v1.txt)
- [drive-check-v2.json](../assets/c4/c44ab54c5dc019b8249a24304a48dffc6799fe1aba4ffe46f4adce39d6c5dc6d.json) — [versions/epsilon/art/previews/round-57-charlie-driven-tail/drive-check-v2.json](../../versions/epsilon/art/previews/round-57-charlie-driven-tail/drive-check-v2.json)
- [drive-check-v2.txt](../assets/26/26d38daa8079152dda0ecaa62585bfba5fea747ee54511f7b90cbb2bf7b07615.txt) — [versions/epsilon/art/previews/round-57-charlie-driven-tail/drive-check-v2.txt](../../versions/epsilon/art/previews/round-57-charlie-driven-tail/drive-check-v2.txt)
- [encode-v1.txt](../assets/e4/e4c829fcde0897535783d7fa3016b468f66aabaa1eea5a9ce558353ba58cdc0e.txt) — [versions/epsilon/art/previews/round-57-charlie-driven-tail/encode-v1.txt](../../versions/epsilon/art/previews/round-57-charlie-driven-tail/encode-v1.txt)
- [test_arena_motion_path.txt](../assets/3a/3a94d84b794507a2dd4232a5ba222c4618e04c29f5aa9e0191258fa0a047e4b1.txt) — [versions/epsilon/art/previews/round-57-charlie-driven-tail/engine-checks-v1/test_arena_motion_path.txt](../../versions/epsilon/art/previews/round-57-charlie-driven-tail/engine-checks-v1/test_arena_motion_path.txt)
- [test_arena_motion_review.txt](../assets/9f/9fa82274748f3625a1b5b31a6a52937a0e7977a943d0bb1ebbc93b579bf3693a.txt) — [versions/epsilon/art/previews/round-57-charlie-driven-tail/engine-checks-v1/test_arena_motion_review.txt](../../versions/epsilon/art/previews/round-57-charlie-driven-tail/engine-checks-v1/test_arena_motion_review.txt)
- [test_arena_review.txt](../assets/0c/0c4cd3c770c4a2110d4dcdb81925d039e963a88657ca9297351b1febd307cb72.txt) — [versions/epsilon/art/previews/round-57-charlie-driven-tail/engine-checks-v1/test_arena_review.txt](../../versions/epsilon/art/previews/round-57-charlie-driven-tail/engine-checks-v1/test_arena_review.txt)
- [test_arena_review_v2.txt](../assets/3a/3a56d4af71db7265f5b92f0fbc06e941a7e45ae898be3cc7413ec07c8070b8c3.txt) — [versions/epsilon/art/previews/round-57-charlie-driven-tail/engine-checks-v1/test_arena_review_v2.txt](../../versions/epsilon/art/previews/round-57-charlie-driven-tail/engine-checks-v1/test_arena_review_v2.txt)
- [test_arena_review_v3.txt](../assets/e1/e1e894a0706411e6b25767ec27926d217d816849a05f51dfccd7f1c7635480d2.txt) — [versions/epsilon/art/previews/round-57-charlie-driven-tail/engine-checks-v1/test_arena_review_v3.txt](../../versions/epsilon/art/previews/round-57-charlie-driven-tail/engine-checks-v1/test_arena_review_v3.txt)
- [test_arena_review_v4.txt](../assets/0e/0e3a1c4f1e8b71730722b1e10f7b2f403935b4d8732b6531dedae57704c690cd.txt) — [versions/epsilon/art/previews/round-57-charlie-driven-tail/engine-checks-v1/test_arena_review_v4.txt](../../versions/epsilon/art/previews/round-57-charlie-driven-tail/engine-checks-v1/test_arena_review_v4.txt)
- [test_coordinated_head.txt](../assets/32/32f461af6ad4f81a3fd29d19595538cdf8036f7e49d5fa81945100958064c5a2.txt) — [versions/epsilon/art/previews/round-57-charlie-driven-tail/engine-checks-v1/test_coordinated_head.txt](../../versions/epsilon/art/previews/round-57-charlie-driven-tail/engine-checks-v1/test_coordinated_head.txt)
- [test_coordination.txt](../assets/93/93f3b2c6aa349a4a0d54b27c75a744e3d3e1ef6ab73f80a6d1223d622399fb90.txt) — [versions/epsilon/art/previews/round-57-charlie-driven-tail/engine-checks-v1/test_coordination.txt](../../versions/epsilon/art/previews/round-57-charlie-driven-tail/engine-checks-v1/test_coordination.txt)
- [test_directional_review.txt](../assets/7b/7bb21d368ff8a5f57329f7db164a0d2b64ce4971a49d55be45ad373d74408dc1.txt) — [versions/epsilon/art/previews/round-57-charlie-driven-tail/engine-checks-v1/test_directional_review.txt](../../versions/epsilon/art/previews/round-57-charlie-driven-tail/engine-checks-v1/test_directional_review.txt)
- [test_food_library.txt](../assets/7d/7d550036a8b5117bee0cd4d7b09ac03587b7bde531f16c015dbc48582675f623.txt) — [versions/epsilon/art/previews/round-57-charlie-driven-tail/engine-checks-v1/test_food_library.txt](../../versions/epsilon/art/previews/round-57-charlie-driven-tail/engine-checks-v1/test_food_library.txt)
- [test_neck_shoulder.txt](../assets/b0/b001558d4f28900b4182b4f61f5f051c3381412e15b58ada7046c765ee12d8b4.txt) — [versions/epsilon/art/previews/round-57-charlie-driven-tail/engine-checks-v1/test_neck_shoulder.txt](../../versions/epsilon/art/previews/round-57-charlie-driven-tail/engine-checks-v1/test_neck_shoulder.txt)
- [test_reference_scene.txt](../assets/81/81f5c0aac0147f82bba4a875416d75f8766979159ae0988cbc6e61d66b364672.txt) — [versions/epsilon/art/previews/round-57-charlie-driven-tail/engine-checks-v1/test_reference_scene.txt](../../versions/epsilon/art/previews/round-57-charlie-driven-tail/engine-checks-v1/test_reference_scene.txt)
- [test_snake_approved_head.txt](../assets/6b/6bff7aeafd21568193e60a17703dc4245b124af43ba74e68a603782774f7e78b.txt) — [versions/epsilon/art/previews/round-57-charlie-driven-tail/engine-checks-v1/test_snake_approved_head.txt](../../versions/epsilon/art/previews/round-57-charlie-driven-tail/engine-checks-v1/test_snake_approved_head.txt)
- [test_snake_motion_path.txt](../assets/77/7706dfc0ee4a17f2fe888d576af556db6924579ffed24e4ce5e2474ec69a2298.txt) — [versions/epsilon/art/previews/round-57-charlie-driven-tail/engine-checks-v1/test_snake_motion_path.txt](../../versions/epsilon/art/previews/round-57-charlie-driven-tail/engine-checks-v1/test_snake_motion_path.txt)
- [test_snake_rig.txt](../assets/54/54ee456c5076a0927d5a5e894d7a26da4071f5cff67f0936914e55864dd13fa3.txt) — [versions/epsilon/art/previews/round-57-charlie-driven-tail/engine-checks-v1/test_snake_rig.txt](../../versions/epsilon/art/previews/round-57-charlie-driven-tail/engine-checks-v1/test_snake_rig.txt)
- [test_snake_skin_cloth.txt](../assets/6f/6fc69091be4eafe28a066f6aa45aae30c111b67acee8d9caaaba84b301d7d2f5.txt) — [versions/epsilon/art/previews/round-57-charlie-driven-tail/engine-checks-v1/test_snake_skin_cloth.txt](../../versions/epsilon/art/previews/round-57-charlie-driven-tail/engine-checks-v1/test_snake_skin_cloth.txt)
- [test_sprite_lab.txt](../assets/04/04d1331bfacd61c2e97761201a7632062b8a8337858d9a4eb041ec75418c3247.txt) — [versions/epsilon/art/previews/round-57-charlie-driven-tail/engine-checks-v1/test_sprite_lab.txt](../../versions/epsilon/art/previews/round-57-charlie-driven-tail/engine-checks-v1/test_sprite_lab.txt)
- [test_web_review.txt](../assets/00/0063ad39947b153b10b5e26b33320e10045a6480d5c44e13fa9a66873397fdce.txt) — [versions/epsilon/art/previews/round-57-charlie-driven-tail/engine-checks-v1/test_web_review.txt](../../versions/epsilon/art/previews/round-57-charlie-driven-tail/engine-checks-v1/test_web_review.txt)
- [frame-archives-v1.json](../assets/31/31e9647975d3706985259a2e18d202160a871eb5facb0281928e8eed309d2aa6.json) — [versions/epsilon/art/previews/round-57-charlie-driven-tail/frame-archives-v1.json](../../versions/epsilon/art/previews/round-57-charlie-driven-tail/frame-archives-v1.json)
- [growth-and-toggle-v1.json](../assets/d8/d818cb8fdf9b20904fb2834a57de1659e3b853369df1802918ea188d93e55681.json) — [versions/epsilon/art/previews/round-57-charlie-driven-tail/growth-and-toggle-v1.json](../../versions/epsilon/art/previews/round-57-charlie-driven-tail/growth-and-toggle-v1.json)
- [growth-and-toggle-v1.txt](../assets/54/5457656fcd221069a560416b97c3e7cf5fb2e60621649b37f7696c374f4dcc89.txt) — [versions/epsilon/art/previews/round-57-charlie-driven-tail/growth-and-toggle-v1.txt](../../versions/epsilon/art/previews/round-57-charlie-driven-tail/growth-and-toggle-v1.txt)
- [independent-review-v1.txt](../assets/cf/cf479983e5e02149d88b032634153dbd096b5f8e0ab26daa60b98cf5e5a965ab.txt) — [versions/epsilon/art/previews/round-57-charlie-driven-tail/independent-review-v1.txt](../../versions/epsilon/art/previews/round-57-charlie-driven-tail/independent-review-v1.txt)
- [map-checks-v1.txt](../assets/b5/b5bda635b09fcfbd0dc720e264950357f9d0c17962819d369fc402cf63621dde.txt) — [versions/epsilon/art/previews/round-57-charlie-driven-tail/map-checks-v1.txt](../../versions/epsilon/art/previews/round-57-charlie-driven-tail/map-checks-v1.txt)
- [map-integration-check.gd](../assets/fa/fab727e1c0b94f33dd6fb449b8e38abbde5b7fd86fbd8941be3b89aa4b91484c.gd) — [versions/epsilon/art/previews/round-57-charlie-driven-tail/map-integration-check.gd](../../versions/epsilon/art/previews/round-57-charlie-driven-tail/map-integration-check.gd)
- [native-after-v1.json](../assets/65/65a2fab3583e56cb69bf15881177d2f7e6c8af768c22c1068d36811849cf1532.json) — [versions/epsilon/art/previews/round-57-charlie-driven-tail/native-after-v1.json](../../versions/epsilon/art/previews/round-57-charlie-driven-tail/native-after-v1.json)
- [native-after-v1.txt](../assets/4d/4d6d1f5bd728d15a6eb7b4ea7cbf80d3c2c4b54a3b20165d6d2ef2e66e047a50.txt) — [versions/epsilon/art/previews/round-57-charlie-driven-tail/native-after-v1.txt](../../versions/epsilon/art/previews/round-57-charlie-driven-tail/native-after-v1.txt)
- [native-after-v2.json](../assets/38/3877011121be5a8918922ea5aaaf93e3064eab924224220638caeac72cd486d5.json) — [versions/epsilon/art/previews/round-57-charlie-driven-tail/native-after-v2.json](../../versions/epsilon/art/previews/round-57-charlie-driven-tail/native-after-v2.json) · [versions/epsilon/art/previews/round-57-charlie-driven-tail/native-after-v3.json](../../versions/epsilon/art/previews/round-57-charlie-driven-tail/native-after-v3.json)
- [native-after-v2.txt](../assets/62/6244c2b4785b59e8bf1b107aa63b900a94a215f13f3112a352a19a4fc9e9b4cd.txt) — [versions/epsilon/art/previews/round-57-charlie-driven-tail/native-after-v2.txt](../../versions/epsilon/art/previews/round-57-charlie-driven-tail/native-after-v2.txt)
- [native-after-v3.txt](../assets/7e/7e340007fd312da9138c52ec9da12324405a2d5316fc6eae09d52d960f4cc412.txt) — [versions/epsilon/art/previews/round-57-charlie-driven-tail/native-after-v3.txt](../../versions/epsilon/art/previews/round-57-charlie-driven-tail/native-after-v3.txt)
- [native-before-v1.json](../assets/39/396325db4cfe417e58ec7a54e735c5bce7e65cdedcd26f89b8db3aa56db59157.json) — [versions/epsilon/art/previews/round-57-charlie-driven-tail/native-before-v1.json](../../versions/epsilon/art/previews/round-57-charlie-driven-tail/native-before-v1.json)
- [native-before-v1.txt](../assets/34/344dbb3d2be37322dc87f1fba35c68a7195a50a2042fba097c589c2dddee218f.txt) — [versions/epsilon/art/previews/round-57-charlie-driven-tail/native-before-v1.txt](../../versions/epsilon/art/previews/round-57-charlie-driven-tail/native-before-v1.txt)
- [native-frames-after-v1.zip](../assets/c7/c73229e3c362cc0ce85037576b4fb8a87c01a095b922e6e7268b7bece8798837.zip) — [versions/epsilon/art/previews/round-57-charlie-driven-tail/native-frames-after-v1.zip](../../versions/epsilon/art/previews/round-57-charlie-driven-tail/native-frames-after-v1.zip)
- [native-frames-after-v2.zip](../assets/1d/1d40cf0e37e31d411f22042312c6037d018038dd0dc70c63c8580f7e1a09b28f.zip) — [versions/epsilon/art/previews/round-57-charlie-driven-tail/native-frames-after-v2.zip](../../versions/epsilon/art/previews/round-57-charlie-driven-tail/native-frames-after-v2.zip)
- [native-frames-after-v3.zip](../assets/b2/b2b727acb50ad24b0f3951d7271f5ff823bc2f2cf07b8078054d0d9ab2514c79.zip) — [versions/epsilon/art/previews/round-57-charlie-driven-tail/native-frames-after-v3.zip](../../versions/epsilon/art/previews/round-57-charlie-driven-tail/native-frames-after-v3.zip)
- [native-frames-before-v1.zip](../assets/50/50a7a6ca78472c03531e0d520e09a07aad8c3a6886064925217acec6140aedab.zip) — [versions/epsilon/art/previews/round-57-charlie-driven-tail/native-frames-before-v1.zip](../../versions/epsilon/art/previews/round-57-charlie-driven-tail/native-frames-before-v1.zip)
- [native-frames-comparison-v1.zip](../assets/9c/9c0d72cdeb96ecab23763426759e0758644f1319dfe33bb6324d778af3a06feb.zip) — [versions/epsilon/art/previews/round-57-charlie-driven-tail/native-frames-comparison-v1.zip](../../versions/epsilon/art/previews/round-57-charlie-driven-tail/native-frames-comparison-v1.zip)
- [native-frames-comparison-v2.zip](../assets/31/319a5ec814c65087398738a067bd36c18e065d59016da0aa5227b9168eb9d3eb.zip) — [versions/epsilon/art/previews/round-57-charlie-driven-tail/native-frames-comparison-v2.zip](../../versions/epsilon/art/previews/round-57-charlie-driven-tail/native-frames-comparison-v2.zip)
- [native-frames-comparison-v3.zip](../assets/d0/d0575e7c31f011c08b09dd3c35dfaf432bdc656ca3f1f9f185867c6be7a4664d.zip) — [versions/epsilon/art/previews/round-57-charlie-driven-tail/native-frames-comparison-v3.zip](../../versions/epsilon/art/previews/round-57-charlie-driven-tail/native-frames-comparison-v3.zip)
- [protected-source-v1.json](../assets/7c/7c671e918ddf4df14fca45771016be57a8c550f0c1818d7a865d380afaa4e86c.json) — [versions/epsilon/art/previews/round-57-charlie-driven-tail/protected-source-v1.json](../../versions/epsilon/art/previews/round-57-charlie-driven-tail/protected-source-v1.json)
- [review-checks-map-v1.json](../assets/91/910cea28d045cd60cd4661ce59d2785b04bca3912c3b339ac0e3e2e112375d01.json) — [versions/epsilon/art/previews/round-57-charlie-driven-tail/review-checks-map-v1.json](../../versions/epsilon/art/previews/round-57-charlie-driven-tail/review-checks-map-v1.json)
- [review-checks-v1.json](../assets/f9/f9890f8d7778df3b8a6f430bb1d01208a6f3d856a721a782712a86864faf409e.json) — [versions/epsilon/art/previews/round-57-charlie-driven-tail/review-checks-v1.json](../../versions/epsilon/art/previews/round-57-charlie-driven-tail/review-checks-v1.json) · [versions/epsilon/art/previews/round-57-charlie-driven-tail/review-checks-v2.json](../../versions/epsilon/art/previews/round-57-charlie-driven-tail/review-checks-v2.json)
- [suites-v1.txt](../assets/9f/9f7abfe7be67baab70826b21c48638dcc305c09c0cfd8d735ac068cd17b762bb.txt) — [versions/epsilon/art/previews/round-57-charlie-driven-tail/suites-v1.txt](../../versions/epsilon/art/previews/round-57-charlie-driven-tail/suites-v1.txt)
- [tail-driven-before-after-v1.json](../assets/67/674736805ca68fcf76255a7f7796fe7dc04bb08fc4f41c8293e12e32a32c6325.json) — [versions/epsilon/art/previews/round-57-charlie-driven-tail/tail-driven-before-after-v1.json](../../versions/epsilon/art/previews/round-57-charlie-driven-tail/tail-driven-before-after-v1.json)
- [check-drive.gd.txt](../assets/cd/cdfd4fb4d63e9e25b60c1cc57792cef0b12e4c6927b4fff741911588cd75530a.txt) — [versions/epsilon/art/previews/round-57-charlie-driven-tail/trial-v1/check-drive.gd.txt](../../versions/epsilon/art/previews/round-57-charlie-driven-tail/trial-v1/check-drive.gd.txt)
- [head_led_organic_motion.gd](../assets/bd/bda19de578adad2c582a7583ce11af5004c4a9a4548096741d89268f97eac1ae.gd) — [versions/epsilon/art/previews/round-57-charlie-driven-tail/trial-v1/head_led_organic_motion.gd](../../versions/epsilon/art/previews/round-57-charlie-driven-tail/trial-v1/head_led_organic_motion.gd) · [versions/epsilon/presentation/charlie2d/head_led_organic_motion.gd](../../versions/epsilon/presentation/charlie2d/head_led_organic_motion.gd)
- [head_led_rig.gd](../assets/bc/bc7f8357dc08128011d01ab4550a10eef29ef009f42ed06ded629db6df9d3c8e.gd) — [versions/epsilon/art/previews/round-57-charlie-driven-tail/trial-v1/head_led_rig.gd](../../versions/epsilon/art/previews/round-57-charlie-driven-tail/trial-v1/head_led_rig.gd) · [versions/epsilon/presentation/charlie2d/head_led_rig.gd](../../versions/epsilon/presentation/charlie2d/head_led_rig.gd)
- [head_led_tail_dynamics.gd](../assets/57/57d6fab283d9bc0277f2110f670441b5eaf506a65f9fe0e65913096223b65d47.gd) — [versions/epsilon/art/previews/round-57-charlie-driven-tail/trial-v1/head_led_tail_dynamics.gd](../../versions/epsilon/art/previews/round-57-charlie-driven-tail/trial-v1/head_led_tail_dynamics.gd)
- [head_led_tail_dynamics.gd](../assets/63/6304ae372ee57c1eaae0d23a945eb904f0d95e20643b638e64a3f420d85e4bf6.gd) — [versions/epsilon/presentation/charlie2d/head_led_tail_dynamics.gd](../../versions/epsilon/presentation/charlie2d/head_led_tail_dynamics.gd)
- [capture_driven_tail.gd](../assets/da/da61a0632ca4541b8aef12e43c09c15564ee3082d95b1b3795586ad267ff9676.gd) — [versions/epsilon/tests/capture_driven_tail.gd](../../versions/epsilon/tests/capture_driven_tail.gd)
- [test_driven_tail.gd](../assets/32/32ca80d7e5becd4001a6f7328a031b427d31b1fbb860b318234844e3c94ee5cc.gd) — [versions/epsilon/tests/test_driven_tail.gd](../../versions/epsilon/tests/test_driven_tail.gd)

## Related documentation

- [Previous left / body-driven right: native movie](../../versions/epsilon/art/previews/round-57-charlie-driven-tail/tail-driven-before-after-v1.mp4)
- [Clean matched comparison](../../versions/epsilon/art/previews/round-57-charlie-driven-tail/comparison-frame-048-v3.png)
- [Review and verification](../../versions/epsilon/art/previews/round-57-charlie-driven-tail/README.md)

## Archive record

99 source files, 94 distinct file contents. [Entry metadata](../entries/r24-27-charlie-driven-tail-v1.json) · [Snapshot hashes and provenance](../index.json)
