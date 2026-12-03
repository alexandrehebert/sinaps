# Snake v18: continue the full-width body and cream belly beneath the jaw

[Main changelog](../../CHANGELOG.md) · [History guide](../README.md) · [Previous change](r21-18-belly-jaw-paint-study-v17.md) · [Next change](r22-01-player-journey-concepts.md)

Apply the right/up paint target to the native renderer, removing the early neck notch and connecting the cream belly to the painted jaw.

Status: review pending. Change date: 2026-11-29.

Files first archived on 2026-11-29. This page displays immutable snapshots; source links open working files.

## What changed

Alexandre asked to apply the corrected v17 image study to the actual runtime. The intended result retains the substantial body beneath the head, with a continuous pale underside aligned into the white jaw, within the remaining right/up-facing turn defect.

The source landmark and early skull-alpha tuck had cut the body away before the jaw root. In the steep 300 and 307.5 degree paintings, the covered body seat now continues 12 px ahead of the original landmark and toward that section's ventral edge. The local mask begins at the covered seat. At 300 degrees the four native body sections 12, 8, 4 and 2 px behind the painted jaw root change from 29, 15, 26 and 27.5 px to 28.5, 28.5, 29.5 and 29.5 px. The 315 degree 18 px notch returns to 30 px. Existing inner-bend compression remains; constant projected width through every tight curve is not claimed.

The body material keeps a ventral cream band visible where these head paintings still expose a cream jaw. The band fits the painted jaw's rear cream region and palette, using the same body scutes and longitudinal texture phase. Its ribbon coordinate follows the continuous positive normal rather than the profile-row sign switch at a vertical tangent. Its blend grows over the last 68-50 px, clamped ahead of the held tail/body join. Full correction covers 300-345 degrees, with smooth fades from 285 degrees and toward East. No bitmap artwork was generated or replaced in this runtime task.

An initial native sliver trial did not extend the belly far enough, and a second trial exposed the remaining steep-pose geometric gap. Native layer measurements guided the forward covered seat. An initial existing regression also caught the new blend reaching a short snake's held material join; the ramp was clamped and the focused test and full suite passed. Original trial images, partial interrupted motion evidence and the failed test report are retained separately from final results.

Independent review found that the older fold test still assumed the former clipping origin. A new regression uses the actual GPU shoulder_socket uniform and inspects the newly exposed slab. It passes 1212 poses, 30006 width sections, 1212 held joins and 379 frame/growth pairs with zero exposed folds; seven geometric folds remain covered beneath the head. Nearby-time maximum geometry position/width changes are 0.012723 px and 0.000606; active ventral-boundary parameter change is 0.015561 px. Review also identified the profile side-switch risk, fixed using the continuous ribbon coordinate.

All 18 existing Godot suites pass, retaining the 2018 exact approved East source pixels, head-turn timing, shared cloth transform and material-growth contracts. Native static readback covers 64 authored/midpoint headings. In the corrected 296.25-345 degree samples, exposed cream connects to the painted jaw for over 20 px behind its root; the five main poses reach about 23.1-24.0 px. Connectivity permits a one-pixel scute/outline shadow and uses a warm-cream classifier, so visual review remains separate from this numerical regression. All four native layers through 285 degrees have zero changed RGBA pixels.

A focused curved-turn investigation found that the posterior head outline could still separate the cream surfaces in tight bends, despite static alignment passing. The final head shader uses the actual final body triangles to fit the same moving cream material across this internal dark rim, only where body coverage and the ventral band support it. It preserves head alpha exactly. Native on/off checks in four tight-turn cases change 17, 18, 12 and 12 posterior head pixels, all supported by body alpha above 0.9; East changes zero. Composed alpha changes zero pixels across the full viewport in every case. The earlier candidate is preserved under trial-e-motion, along with the unsuccessful rim coverage and shader-helper trials; those investigations are not passing final results.

Native composition checks cover 64 authored/midpoint headings and 123 curved, feeding and short-body poses, with zero changes to 128922 protected face/muzzle samples between dressed and bare. Runtime hashes remain fixed throughout capture. The 876 original replay PNGs are retained without edits in a ZIP archive; representative frames, the 640 x 320, 24 fps, 36.5 second H.264 replay, encoder readback and decoded proof are preserved. H.264 is lossy.

A focused turn check initially counted only body cream projected behind the posterior jaw. Four near-343-degree curved poses put the real cream contact ahead of that projection, so the old region selected unrelated warm green-scale highlights instead. Pixel and color inspection showed this was a measurement-region problem, not grounds for whitening more artwork. The curved contact assertion now uses exposed body cream within 24 px of the actual body socket, connected to the anterior jaw component, with the same strict color classification and one-pixel outline tolerance. Projected rear extent remains diagnostic for curved poses. The failed region check, threshold investigation, source crops and corrected check are retained.

The final focused native sweep checks 40 poses: five right/up headings, both turn orders and one-, two-, three- and six-cell lengths. All pass the actual-socket cream-contact assertion, with at least 33 exposed body-cream pixels connected to the anterior jaw; all 36493 protected face samples remain unchanged. This contact criterion keeps the original hue and one-pixel shadow tolerance. The final internal-rim proof also protects all sampled opaque cloth and face pixels while preserving composed alpha exactly.

The runtime implementation and desktop evidence are delivered for visual review. Artistic approval, arbitrary live steering/collision integration, packaged Web and real-phone checks remain open. The coordinator integrated the independent tooling and review lots, updated current guides and owns history generation. No commit, push or deployment was requested or performed.

## Verification

All 18 existing Godot suites and the independent actual-mask/held-material regression pass. Native static cream connection and unaffected-RGBA assertions pass; 187 native composed states retain contact, cloth and protected facial pixels. Movie encoding/readback and original-frame ZIP integrity pass. Images and decoded proof were visually inspected. History build and the scoped factory delivery gate passed. This establishes the desktop runtime correction and retained evidence, not artistic approval, arbitrary live steering/collision, packaged Web or phone verification.

```sh
SINAPS_BELLY_CAPTURE_REVISION=before-v18 epsilon/tools/godot.sh --path epsilon --script res://tests/capture_belly_jaw.gd --audio-driver Dummy
SINAPS_CHECK_REPORT_DIR=epsilon/art/previews/round-37-belly-jaw/engine-checks epsilon/tools/check_godot.sh
epsilon/tools/godot.sh --headless --path epsilon --script res://tests/test_belly_jaw.gd
epsilon/tools/godot.sh --path epsilon --script res://tests/test_belly_jaw_rim.gd --audio-driver Dummy
epsilon/tools/godot.sh --path epsilon --script res://tests/capture_belly_jaw.gd --audio-driver Dummy
epsilon/tools/godot.sh --headless --path epsilon --script res://tests/analyze_belly_jaw.gd
epsilon/tools/godot.sh --headless --path epsilon --script res://tools/compare_belly_jaw.gd
epsilon/tools/godot.sh --path epsilon --script res://tests/capture_belly_jaw_motion.gd --audio-driver Dummy -- --record
SWIFT_MODULECACHE_PATH=/tmp/sinaps-bandana-swift-cache swift -module-cache-path /tmp/sinaps-bandana-swift-cache epsilon/tools/encode_coordination_video.swift /tmp/sinaps-belly-jaw-v18 epsilon/art/previews/round-37-belly-jaw/belly-jaw-turns-v18.mp4 24
epsilon/tools/godot.sh --path epsilon --script res://tests/capture_belly_jaw_focused.gd --audio-driver Dummy
Python zipfile: preserve 876 original native PNGs; testzip() integrity and SHA-256 archive report
python3 history/tools/history.py build
python3 tools/factory.py verify --session belly-jaw-rim-v18
python3 tools/factory.py verify --session belly-jaw-runtime-v18
```

## Videos

### belly-jaw-turns-v18.mp4

<video controls preload="metadata" src="../assets/09/09a2338af0f79388993f7b998177fb5cec901c6a4442e0f151facee2e4bbd114.mp4" poster="../assets/86/86da4844a5b9b78e3810de5c2b3b3eefa530dd5c381982086247c1448d363477.png"></video>

[Open video](../assets/09/09a2338af0f79388993f7b998177fb5cec901c6a4442e0f151facee2e4bbd114.mp4)

Live source: [versions/epsilon/art/previews/round-37-belly-jaw/belly-jaw-turns-v18.mp4](../../versions/epsilon/art/previews/round-37-belly-jaw/belly-jaw-turns-v18.mp4)

### belly-jaw-turns-v18.mp4

<video controls preload="metadata" src="../assets/b7/b76426af1d646f043b66aa551668e2a1db93fcb87a9fad6a9ecc2143df6e66fb.mp4" poster="../assets/86/86da4844a5b9b78e3810de5c2b3b3eefa530dd5c381982086247c1448d363477.png"></video>

[Open video](../assets/b7/b76426af1d646f043b66aa551668e2a1db93fcb87a9fad6a9ecc2143df6e66fb.mp4)

Live source: [versions/epsilon/art/previews/round-37-belly-jaw/trial-e-motion/belly-jaw-turns-v18.mp4](../../versions/epsilon/art/previews/round-37-belly-jaw/trial-e-motion/belly-jaw-turns-v18.mp4)

## Images and artwork

### bare-before-v18.png

![bare-before-v18.png](../assets/e0/e033013fed76c3258af7f926ff4777236ef0b7ebbd5805cd97c0ad56726fc6a7.png)

Live source: [versions/epsilon/art/previews/round-37-belly-jaw/bare-before-v18.png](../../versions/epsilon/art/previews/round-37-belly-jaw/bare-before-v18.png)

### bare-trial-a-v18.png

![bare-trial-a-v18.png](../assets/43/43a8bf1a8931c4abdbcf8dd6861de615032d2f9da3dc49fecfd4da8021337b62.png)

Live source: [versions/epsilon/art/previews/round-37-belly-jaw/bare-trial-a-v18.png](../../versions/epsilon/art/previews/round-37-belly-jaw/bare-trial-a-v18.png)

### bare-trial-b-v18.png

![bare-trial-b-v18.png](../assets/ad/ad3eb8d786497e84bf1708ebace8b9a24aebe34cb3a96f569a6c1d8512719aca.png)

Live source: [versions/epsilon/art/previews/round-37-belly-jaw/bare-trial-b-v18.png](../../versions/epsilon/art/previews/round-37-belly-jaw/bare-trial-b-v18.png)

### bare-trial-c-v18.png

![bare-trial-c-v18.png](../assets/6f/6f7e66a09fbc8681b0cd03e7c4a53fe9ae6ba3fd6d4c9dfaaa9a1c66b604112f.png)

Live source: [versions/epsilon/art/previews/round-37-belly-jaw/bare-trial-c-v18.png](../../versions/epsilon/art/previews/round-37-belly-jaw/bare-trial-c-v18.png)

### bare-trial-d-v18.png

![bare-trial-d-v18.png](../assets/b7/b7b173d4f28f407202bf0ca4832bbf71ac3fa053dff6b114f65185c52881244f.png)

Live source: [versions/epsilon/art/previews/round-37-belly-jaw/bare-trial-d-v18.png](../../versions/epsilon/art/previews/round-37-belly-jaw/bare-trial-d-v18.png)

### bare-v18.png

![bare-v18.png](../assets/e7/e7ced09dfe410768f09bb84734fe2db40ca1468c2d352d204b9bcee2f28530d6.png)

Live source: [versions/epsilon/art/previews/round-37-belly-jaw/bare-v18.png](../../versions/epsilon/art/previews/round-37-belly-jaw/bare-v18.png)

### before-after-bare-v18.png

![before-after-bare-v18.png](../assets/12/12bfec3b6367a53709d2e8b9161631a0dba51d0e72b19a01f04d53251c43b843.png)

Live source: [versions/epsilon/art/previews/round-37-belly-jaw/before-after-bare-v18.png](../../versions/epsilon/art/previews/round-37-belly-jaw/before-after-bare-v18.png)

### before-after-dressed-v18.png

![before-after-dressed-v18.png](../assets/c0/c03cdaedef27c4a8c7e70c13474952c9cc888a3f22dc0b3338bc21b69f6276e0.png)

Live source: [versions/epsilon/art/previews/round-37-belly-jaw/before-after-dressed-v18.png](../../versions/epsilon/art/previews/round-37-belly-jaw/before-after-dressed-v18.png)

### belly-jaw-turns-v18.proof.png

![belly-jaw-turns-v18.proof.png](../assets/86/86da4844a5b9b78e3810de5c2b3b3eefa530dd5c381982086247c1448d363477.png)

Live source: [versions/epsilon/art/previews/round-37-belly-jaw/belly-jaw-turns-v18.proof.png](../../versions/epsilon/art/previews/round-37-belly-jaw/belly-jaw-turns-v18.proof.png) · [versions/epsilon/art/previews/round-37-belly-jaw/trial-e-motion/belly-jaw-turns-v18.proof.png](../../versions/epsilon/art/previews/round-37-belly-jaw/trial-e-motion/belly-jaw-turns-v18.proof.png)

### body-before-v18.png

![body-before-v18.png](../assets/fa/fa3bd9d0022b58b1f33e32e34f4a803dc0c572f849a380c8131e6ab9351ee1a9.png)

Live source: [versions/epsilon/art/previews/round-37-belly-jaw/body-before-v18.png](../../versions/epsilon/art/previews/round-37-belly-jaw/body-before-v18.png)

### body-trial-a-v18.png

![body-trial-a-v18.png](../assets/90/90635d4e1a9e26a233ee40b9c10fed501a548ae14ab527bbb4518f96aedacc3c.png)

Live source: [versions/epsilon/art/previews/round-37-belly-jaw/body-trial-a-v18.png](../../versions/epsilon/art/previews/round-37-belly-jaw/body-trial-a-v18.png)

### body-trial-b-v18.png

![body-trial-b-v18.png](../assets/41/416eab74550026f47e19fdd593024724ad4239a6ef1ac7d6a8ff86c680a6459d.png)

Live source: [versions/epsilon/art/previews/round-37-belly-jaw/body-trial-b-v18.png](../../versions/epsilon/art/previews/round-37-belly-jaw/body-trial-b-v18.png)

### body-trial-c-v18.png

![body-trial-c-v18.png](../assets/20/205c08e2f278b36e8d2b250c50ba2028799b005e13783ce0e340d8401fc2149c.png)

Live source: [versions/epsilon/art/previews/round-37-belly-jaw/body-trial-c-v18.png](../../versions/epsilon/art/previews/round-37-belly-jaw/body-trial-c-v18.png)

### body-trial-d-v18.png

![body-trial-d-v18.png](../assets/71/7178d795057d35d752161ead7383d7f233ddcfaa905d7b30ba82d0b191746a85.png)

Live source: [versions/epsilon/art/previews/round-37-belly-jaw/body-trial-d-v18.png](../../versions/epsilon/art/previews/round-37-belly-jaw/body-trial-d-v18.png)

### body-v18.png

![body-v18.png](../assets/d5/d55b8bdfcf699a36a24f68778285eb3fd8c55711dd27263e0cbd2c7093ca5d9b.png)

Live source: [versions/epsilon/art/previews/round-37-belly-jaw/body-v18.png](../../versions/epsilon/art/previews/round-37-belly-jaw/body-v18.png) · [versions/epsilon/art/previews/round-37-belly-jaw/trial-e-motion/body-v18.png](../../versions/epsilon/art/previews/round-37-belly-jaw/trial-e-motion/body-v18.png)

### dressed-before-v18.png

![dressed-before-v18.png](../assets/7d/7dc259fb42b18007a0d310c47290bcbe3518b00cc2f7a8f8193c3108885d82f3.png)

Live source: [versions/epsilon/art/previews/round-37-belly-jaw/dressed-before-v18.png](../../versions/epsilon/art/previews/round-37-belly-jaw/dressed-before-v18.png)

### dressed-trial-a-v18.png

![dressed-trial-a-v18.png](../assets/0f/0f7d35e7d9575d5e8acd3bb382fd12187de34c77f4b3a6a4d155508a99b8352e.png)

Live source: [versions/epsilon/art/previews/round-37-belly-jaw/dressed-trial-a-v18.png](../../versions/epsilon/art/previews/round-37-belly-jaw/dressed-trial-a-v18.png)

### dressed-trial-b-v18.png

![dressed-trial-b-v18.png](../assets/93/93fa07833c107117f80fe6334d2808fe9222403b18a79fbdb24f45c57b930f72.png)

Live source: [versions/epsilon/art/previews/round-37-belly-jaw/dressed-trial-b-v18.png](../../versions/epsilon/art/previews/round-37-belly-jaw/dressed-trial-b-v18.png)

### dressed-trial-c-v18.png

![dressed-trial-c-v18.png](../assets/a8/a8d21a7bb2be4c5118119c04cd5c9a1c692a821adc7cdf4d281ace9ec022af5b.png)

Live source: [versions/epsilon/art/previews/round-37-belly-jaw/dressed-trial-c-v18.png](../../versions/epsilon/art/previews/round-37-belly-jaw/dressed-trial-c-v18.png)

### dressed-trial-d-v18.png

![dressed-trial-d-v18.png](../assets/d5/d5f3230cad3ff96cfe249018f3f7d776eef21cfc48cd3b8732d36653900dd206.png)

Live source: [versions/epsilon/art/previews/round-37-belly-jaw/dressed-trial-d-v18.png](../../versions/epsilon/art/previews/round-37-belly-jaw/dressed-trial-d-v18.png)

### dressed-v18.png

![dressed-v18.png](../assets/84/84e6389cfdc2c05c722005b34a9ab5f7cf1574de97d1f5674c7b85b29b2e111d.png)

Live source: [versions/epsilon/art/previews/round-37-belly-jaw/dressed-v18.png](../../versions/epsilon/art/previews/round-37-belly-jaw/dressed-v18.png)

### focused-diagnostic-v18.png

![focused-diagnostic-v18.png](../assets/95/959b42ef5fdd3cc790d782f991f35e346cd217e723a3bee4cac2a7a2dabfe49f.png)

Live source: [versions/epsilon/art/previews/round-37-belly-jaw/focused-diagnostic-v18.png](../../versions/epsilon/art/previews/round-37-belly-jaw/focused-diagnostic-v18.png) · [versions/epsilon/art/previews/round-37-belly-jaw/trial-precontact-metric/focused-diagnostic-v18.png](../../versions/epsilon/art/previews/round-37-belly-jaw/trial-precontact-metric/focused-diagnostic-v18.png)

### focused-turns-v18.png

![focused-turns-v18.png](../assets/8f/8fa51ad7eca641c1c58f738eedf742c209cbe6a8908f808138caa109c56c759f.png)

Live source: [versions/epsilon/art/previews/round-37-belly-jaw/focused-turns-v18.png](../../versions/epsilon/art/previews/round-37-belly-jaw/focused-turns-v18.png) · [versions/epsilon/art/previews/round-37-belly-jaw/trial-precontact-metric/focused-turns-v18.png](../../versions/epsilon/art/previews/round-37-belly-jaw/trial-precontact-metric/focused-turns-v18.png)

### head-before-v18.png

![head-before-v18.png](../assets/8b/8bb5b86a717a3ef145dec5287ad4e075a11155cf0974daffacde9c0ed1daf632.png)

Live source: [versions/epsilon/art/previews/round-37-belly-jaw/head-before-v18.png](../../versions/epsilon/art/previews/round-37-belly-jaw/head-before-v18.png)

### head-trial-a-v18.png

![head-trial-a-v18.png](../assets/74/74fb965c8cbc227733e89e5c679fe86df95394006ab1c2c73a14a3a8e0b0f048.png)

Live source: [versions/epsilon/art/previews/round-37-belly-jaw/head-trial-a-v18.png](../../versions/epsilon/art/previews/round-37-belly-jaw/head-trial-a-v18.png) · [versions/epsilon/art/previews/round-37-belly-jaw/head-trial-b-v18.png](../../versions/epsilon/art/previews/round-37-belly-jaw/head-trial-b-v18.png) · [versions/epsilon/art/previews/round-37-belly-jaw/head-trial-c-v18.png](../../versions/epsilon/art/previews/round-37-belly-jaw/head-trial-c-v18.png)

### head-trial-d-v18.png

![head-trial-d-v18.png](../assets/9a/9a215fce4a458c65d3cead151081680ee7b119fdc791696d4b0a83133c6d2833.png)

Live source: [versions/epsilon/art/previews/round-37-belly-jaw/head-trial-d-v18.png](../../versions/epsilon/art/previews/round-37-belly-jaw/head-trial-d-v18.png) · [versions/epsilon/art/previews/round-37-belly-jaw/trial-e-motion/head-v18.png](../../versions/epsilon/art/previews/round-37-belly-jaw/trial-e-motion/head-v18.png)

### head-v18.png

![head-v18.png](../assets/35/35ae0e045efdd4951c60be04dbdae35738b3cd22bf523894cb0cccf87fa61e46.png)

Live source: [versions/epsilon/art/previews/round-37-belly-jaw/head-v18.png](../../versions/epsilon/art/previews/round-37-belly-jaw/head-v18.png)

### native-bare-v18.png

![native-bare-v18.png](../assets/16/16bbc9f6870f82751ca9ace53ca4fcbc7346f62d114a076afcba5f9653fec700.png)

Live source: [versions/epsilon/art/previews/round-37-belly-jaw/native-bare-v18.png](../../versions/epsilon/art/previews/round-37-belly-jaw/native-bare-v18.png)

### native-dressed-v18.png

![native-dressed-v18.png](../assets/6e/6e0b8d827129f8e8c9183dfb140afb82eeab8116f0b8c6d8df042c56809e89ba.png)

Live source: [versions/epsilon/art/previews/round-37-belly-jaw/native-dressed-v18.png](../../versions/epsilon/art/previews/round-37-belly-jaw/native-dressed-v18.png)

### replay-frame-0000.png

![replay-frame-0000.png](../assets/45/459fc347be73ae48a19f2a3fba876a6405d22a6bf77b29745e2e8a95d0de71c9.png)

Live source: [versions/epsilon/art/previews/round-37-belly-jaw/replay-frame-0000.png](../../versions/epsilon/art/previews/round-37-belly-jaw/replay-frame-0000.png) · [versions/epsilon/art/previews/round-37-belly-jaw/trial-e-motion/replay-frame-0000.png](../../versions/epsilon/art/previews/round-37-belly-jaw/trial-e-motion/replay-frame-0000.png)

### replay-frame-0210.png

![replay-frame-0210.png](../assets/b1/b18846ccb4a96d3093ca88fd6f2ae5426b1f6f93df3db26e2ced1a2cf17530a0.png)

Live source: [versions/epsilon/art/previews/round-37-belly-jaw/replay-frame-0210.png](../../versions/epsilon/art/previews/round-37-belly-jaw/replay-frame-0210.png) · [versions/epsilon/art/previews/round-37-belly-jaw/trial-e-motion/replay-frame-0210.png](../../versions/epsilon/art/previews/round-37-belly-jaw/trial-e-motion/replay-frame-0210.png)

### replay-frame-0420.png

![replay-frame-0420.png](../assets/5d/5d5af62c181a298f5296505e2af67ab666efc60a537a6c37516a6f502975cc68.png)

Live source: [versions/epsilon/art/previews/round-37-belly-jaw/replay-frame-0420.png](../../versions/epsilon/art/previews/round-37-belly-jaw/replay-frame-0420.png) · [versions/epsilon/art/previews/round-37-belly-jaw/trial-e-motion/replay-frame-0420.png](../../versions/epsilon/art/previews/round-37-belly-jaw/trial-e-motion/replay-frame-0420.png)

### replay-frame-0630.png

![replay-frame-0630.png](../assets/9c/9cc269631fd499defef7a49ca555bfd957f75e3480f8e3489bc817287cff8cb1.png)

Live source: [versions/epsilon/art/previews/round-37-belly-jaw/replay-frame-0630.png](../../versions/epsilon/art/previews/round-37-belly-jaw/replay-frame-0630.png) · [versions/epsilon/art/previews/round-37-belly-jaw/trial-e-motion/replay-frame-0630.png](../../versions/epsilon/art/previews/round-37-belly-jaw/trial-e-motion/replay-frame-0630.png)

### replay-frame-0875.png

![replay-frame-0875.png](../assets/e4/e48864d838dc9f28cfa1d487d8579cfaf1191bdc4198a9ce070781d4879bdcd0.png)

Live source: [versions/epsilon/art/previews/round-37-belly-jaw/replay-frame-0875.png](../../versions/epsilon/art/previews/round-37-belly-jaw/replay-frame-0875.png) · [versions/epsilon/art/previews/round-37-belly-jaw/trial-e-motion/replay-frame-0875.png](../../versions/epsilon/art/previews/round-37-belly-jaw/trial-e-motion/replay-frame-0875.png)

### right-turn-before-v18.png

![right-turn-before-v18.png](../assets/48/48275b15767a44513d5fd31dc67bb546606164db6bfcc34dabe7042fdfadb83f.png)

Live source: [versions/epsilon/art/previews/round-37-belly-jaw/right-turn-before-v18.png](../../versions/epsilon/art/previews/round-37-belly-jaw/right-turn-before-v18.png)

### right-turn-trial-a-v18.png

![right-turn-trial-a-v18.png](../assets/1a/1a76fc6c353ce17ed4b7b9402355ce90e9f0c0e61b9ab8f65653fa27361a12b5.png)

Live source: [versions/epsilon/art/previews/round-37-belly-jaw/right-turn-trial-a-v18.png](../../versions/epsilon/art/previews/round-37-belly-jaw/right-turn-trial-a-v18.png)

### right-turn-trial-b-v18.png

![right-turn-trial-b-v18.png](../assets/76/7619b26df757afc7b6a14f79b84415151feccced50e424670232ccaf82b4dce9.png)

Live source: [versions/epsilon/art/previews/round-37-belly-jaw/right-turn-trial-b-v18.png](../../versions/epsilon/art/previews/round-37-belly-jaw/right-turn-trial-b-v18.png)

### right-turn-trial-c-v18.png

![right-turn-trial-c-v18.png](../assets/14/1425b30386fc79c589f0f6e5e465ce85d691f719ffb8706f6cb45df99c05bd83.png)

Live source: [versions/epsilon/art/previews/round-37-belly-jaw/right-turn-trial-c-v18.png](../../versions/epsilon/art/previews/round-37-belly-jaw/right-turn-trial-c-v18.png)

### right-turn-trial-d-v18.png

![right-turn-trial-d-v18.png](../assets/17/17b6e5c8ead870551cf0cfb1dab4f119c78bdeed5747d1fd405c5143883ea442.png)

Live source: [versions/epsilon/art/previews/round-37-belly-jaw/right-turn-trial-d-v18.png](../../versions/epsilon/art/previews/round-37-belly-jaw/right-turn-trial-d-v18.png)

### right-turn-v18.png

![right-turn-v18.png](../assets/b9/b9310ac9c4a33d8555e5311d11ec8dda865ee2eb5bc22b46f2c482be1c15a5a6.png)

Live source: [versions/epsilon/art/previews/round-37-belly-jaw/right-turn-v18.png](../../versions/epsilon/art/previews/round-37-belly-jaw/right-turn-v18.png)

### rim-proof-debug-h-v18.png

![rim-proof-debug-h-v18.png](../assets/d8/d8cb69a5ec36a8889e71705e58e4176a6d66a7b89efbd581afd7423374da5cda.png)

Live source: [versions/epsilon/art/previews/round-37-belly-jaw/rim-proof-debug-h-v18.png](../../versions/epsilon/art/previews/round-37-belly-jaw/rim-proof-debug-h-v18.png) · [versions/epsilon/art/previews/round-37-belly-jaw/rim-proof-failed-shader-v18.png](../../versions/epsilon/art/previews/round-37-belly-jaw/rim-proof-failed-shader-v18.png) · [versions/epsilon/art/previews/round-37-belly-jaw/rim-proof-trial-g-v18.png](../../versions/epsilon/art/previews/round-37-belly-jaw/rim-proof-trial-g-v18.png)

### rim-proof-trial-i-v18.png

![rim-proof-trial-i-v18.png](../assets/a6/a68ac78eba68c18bdfb1ce7b946988a6884eb35e62f00fbbb5811469cd3b19b5.png)

Live source: [versions/epsilon/art/previews/round-37-belly-jaw/rim-proof-trial-i-v18.png](../../versions/epsilon/art/previews/round-37-belly-jaw/rim-proof-trial-i-v18.png) · [versions/epsilon/art/previews/round-37-belly-jaw/rim-proof-v18.png](../../versions/epsilon/art/previews/round-37-belly-jaw/rim-proof-v18.png)

### rim-shadow-0-bare-v18.png

![rim-shadow-0-bare-v18.png](../assets/4e/4e1b0ff63454172f28aba16767a07fb62cbfc8ceaf137493b3b3edce28fb369b.png)

Live source: [versions/epsilon/art/previews/round-37-belly-jaw/rim-shadow-0-bare-v18.png](../../versions/epsilon/art/previews/round-37-belly-jaw/rim-shadow-0-bare-v18.png)

### rim-shadow-0-body-v18.png

![rim-shadow-0-body-v18.png](../assets/c1/c1a407007a71bb44342d295a679a7773d30925cde195fa2c06d86c8656bc6ea3.png)

Live source: [versions/epsilon/art/previews/round-37-belly-jaw/rim-shadow-0-body-v18.png](../../versions/epsilon/art/previews/round-37-belly-jaw/rim-shadow-0-body-v18.png)

### rim-shadow-0-head-v18.png

![rim-shadow-0-head-v18.png](../assets/6d/6d8b0790a5c06e6bd9e025fe6f6e1e49533bb68c2465755b2119de040e159ec0.png)

Live source: [versions/epsilon/art/previews/round-37-belly-jaw/rim-shadow-0-head-v18.png](../../versions/epsilon/art/previews/round-37-belly-jaw/rim-shadow-0-head-v18.png)

### rim-shadow-1-bare-v18.png

![rim-shadow-1-bare-v18.png](../assets/d7/d78f3f3925c113cd276bc698b32be43943137fa6ab6a0e0bf3ab48a5e882709c.png)

Live source: [versions/epsilon/art/previews/round-37-belly-jaw/rim-shadow-1-bare-v18.png](../../versions/epsilon/art/previews/round-37-belly-jaw/rim-shadow-1-bare-v18.png)

### rim-shadow-1-body-v18.png

![rim-shadow-1-body-v18.png](../assets/dd/dd75df533cc478a382d8dbf9734a77a90fa38e22d631d9c83c7820da07dd8e22.png)

Live source: [versions/epsilon/art/previews/round-37-belly-jaw/rim-shadow-1-body-v18.png](../../versions/epsilon/art/previews/round-37-belly-jaw/rim-shadow-1-body-v18.png)

### rim-shadow-1-head-v18.png

![rim-shadow-1-head-v18.png](../assets/0e/0e70a88ce4d0d91b5de33603da55986cddb8d7f35b6a082a71e5de994c87bcaf.png)

Live source: [versions/epsilon/art/previews/round-37-belly-jaw/rim-shadow-1-head-v18.png](../../versions/epsilon/art/previews/round-37-belly-jaw/rim-shadow-1-head-v18.png)

### rim-shadow-2-bare-v18.png

![rim-shadow-2-bare-v18.png](../assets/2d/2d761c8c1f230d8cff6f5e912a974678814e2fd59a28726e1ac1afafc41930c5.png)

Live source: [versions/epsilon/art/previews/round-37-belly-jaw/rim-shadow-2-bare-v18.png](../../versions/epsilon/art/previews/round-37-belly-jaw/rim-shadow-2-bare-v18.png)

### rim-shadow-2-body-v18.png

![rim-shadow-2-body-v18.png](../assets/b4/b41f212e8e7bc7a8a93b60599e9b58561d6b9714eef0335f23c83d64d5c7eb07.png)

Live source: [versions/epsilon/art/previews/round-37-belly-jaw/rim-shadow-2-body-v18.png](../../versions/epsilon/art/previews/round-37-belly-jaw/rim-shadow-2-body-v18.png)

### rim-shadow-2-head-v18.png

![rim-shadow-2-head-v18.png](../assets/36/36838a197f389b25fae1dc21af91243e8ccb34502814b0cc2da18bbdb5435dba.png)

Live source: [versions/epsilon/art/previews/round-37-belly-jaw/rim-shadow-2-head-v18.png](../../versions/epsilon/art/previews/round-37-belly-jaw/rim-shadow-2-head-v18.png)

### rim-shadow-3-bare-v18.png

![rim-shadow-3-bare-v18.png](../assets/ca/ca2bd27fc906361c6258bd65b9ac59159a893f780a326a2501e7af5532cc99f6.png)

Live source: [versions/epsilon/art/previews/round-37-belly-jaw/rim-shadow-3-bare-v18.png](../../versions/epsilon/art/previews/round-37-belly-jaw/rim-shadow-3-bare-v18.png)

### rim-shadow-3-body-v18.png

![rim-shadow-3-body-v18.png](../assets/ee/ee3a72b2d3a483784424b0af96de553f8dd9a4e53325ec97c2542cafa9670dc1.png)

Live source: [versions/epsilon/art/previews/round-37-belly-jaw/rim-shadow-3-body-v18.png](../../versions/epsilon/art/previews/round-37-belly-jaw/rim-shadow-3-body-v18.png)

### rim-shadow-3-head-v18.png

![rim-shadow-3-head-v18.png](../assets/dd/ddd3317698a01b6d10bf3a716dbcdd6e6cfc86895066965e6bd428960c34c1c4.png)

Live source: [versions/epsilon/art/previews/round-37-belly-jaw/rim-shadow-3-head-v18.png](../../versions/epsilon/art/previews/round-37-belly-jaw/rim-shadow-3-head-v18.png)

### route-0-paired-v18.png

![route-0-paired-v18.png](../assets/17/176d7fceba67c7a6b35547c6325c2093329f093079f14e685884c8d2afc602dd.png)

Live source: [versions/epsilon/art/previews/round-37-belly-jaw/route-0-paired-v18.png](../../versions/epsilon/art/previews/round-37-belly-jaw/route-0-paired-v18.png) · [versions/epsilon/art/previews/round-37-belly-jaw/trial-e-motion/route-0-paired-v18.png](../../versions/epsilon/art/previews/round-37-belly-jaw/trial-e-motion/route-0-paired-v18.png)

### route-1-paired-v18.png

![route-1-paired-v18.png](../assets/d4/d4fb6c2bd958449772001a988eda12c8e51327af799576ff28150239d6e4947e.png)

Live source: [versions/epsilon/art/previews/round-37-belly-jaw/route-1-paired-v18.png](../../versions/epsilon/art/previews/round-37-belly-jaw/route-1-paired-v18.png)

### route-2-paired-v18.png

![route-2-paired-v18.png](../assets/60/60afcd8093baa07ed2535f4123f94e2d53a89983ddaef81606a66886889fd2a1.png)

Live source: [versions/epsilon/art/previews/round-37-belly-jaw/route-2-paired-v18.png](../../versions/epsilon/art/previews/round-37-belly-jaw/route-2-paired-v18.png)

### native-bare-v18.png

![native-bare-v18.png](../assets/19/1996e86c1c7c0d063018cbacfe9038070b5d8a1f40754a3cbf64b8bf8333e0b0.png)

Live source: [versions/epsilon/art/previews/round-37-belly-jaw/trial-d-partial-motion/native-bare-v18.png](../../versions/epsilon/art/previews/round-37-belly-jaw/trial-d-partial-motion/native-bare-v18.png)

### native-dressed-v18.png

![native-dressed-v18.png](../assets/63/634316799c0ba37149a81b404e4a2548cbe7180aa1b4df0923a68d96ef8864a7.png)

Live source: [versions/epsilon/art/previews/round-37-belly-jaw/trial-d-partial-motion/native-dressed-v18.png](../../versions/epsilon/art/previews/round-37-belly-jaw/trial-d-partial-motion/native-dressed-v18.png)

### route-0-paired-v18.png

![route-0-paired-v18.png](../assets/81/812c569e518ecee9a664fe7f2f77585ea5f70560986d4144d377007c61100e13.png)

Live source: [versions/epsilon/art/previews/round-37-belly-jaw/trial-d-partial-motion/route-0-paired-v18.png](../../versions/epsilon/art/previews/round-37-belly-jaw/trial-d-partial-motion/route-0-paired-v18.png)

### route-1-paired-v18.png

![route-1-paired-v18.png](../assets/6c/6ccf6c11ec87ba11da29ad04a354caa607f8358c79c4624007f441d7ce7b09e4.png)

Live source: [versions/epsilon/art/previews/round-37-belly-jaw/trial-d-partial-motion/route-1-paired-v18.png](../../versions/epsilon/art/previews/round-37-belly-jaw/trial-d-partial-motion/route-1-paired-v18.png)

### route-2-paired-v18.png

![route-2-paired-v18.png](../assets/cb/cbf05451929ac406dae463958a2015ab0d21fc938ea79f92f3d966c98af9beae.png)

Live source: [versions/epsilon/art/previews/round-37-belly-jaw/trial-d-partial-motion/route-2-paired-v18.png](../../versions/epsilon/art/previews/round-37-belly-jaw/trial-d-partial-motion/route-2-paired-v18.png)

### bare-v18.png

![bare-v18.png](../assets/c1/c1e246c6cf4b18af30603dcda6bd23fd5f6dfeecb15b1437fc8f036fbaff7937.png)

Live source: [versions/epsilon/art/previews/round-37-belly-jaw/trial-e-motion/bare-v18.png](../../versions/epsilon/art/previews/round-37-belly-jaw/trial-e-motion/bare-v18.png)

### before-after-bare-v18.png

![before-after-bare-v18.png](../assets/20/204b88345d171fc4f9c0032684251d20e5e87ac62583620980bffbb6d0cf99fb.png)

Live source: [versions/epsilon/art/previews/round-37-belly-jaw/trial-e-motion/before-after-bare-v18.png](../../versions/epsilon/art/previews/round-37-belly-jaw/trial-e-motion/before-after-bare-v18.png)

### before-after-dressed-v18.png

![before-after-dressed-v18.png](../assets/4c/4cff07448b43f890a789fbb8000c376420fd4e7a7ae9e1d0258dc33807956b88.png)

Live source: [versions/epsilon/art/previews/round-37-belly-jaw/trial-e-motion/before-after-dressed-v18.png](../../versions/epsilon/art/previews/round-37-belly-jaw/trial-e-motion/before-after-dressed-v18.png)

### dressed-v18.png

![dressed-v18.png](../assets/75/75150c5bac1fe44b52a575a10e4b19bb9ba9bf7e8a35a4ec16ab76028217fe19.png)

Live source: [versions/epsilon/art/previews/round-37-belly-jaw/trial-e-motion/dressed-v18.png](../../versions/epsilon/art/previews/round-37-belly-jaw/trial-e-motion/dressed-v18.png)

### focused-diagnostic-v18.png

![focused-diagnostic-v18.png](../assets/8c/8c01a19c89a35bc71ba73f79ccf6e8bd9e652ddcc0b02539b88fb04b4f53038d.png)

Live source: [versions/epsilon/art/previews/round-37-belly-jaw/trial-e-motion/focused-diagnostic-v18.png](../../versions/epsilon/art/previews/round-37-belly-jaw/trial-e-motion/focused-diagnostic-v18.png)

### focused-turns-v18.png

![focused-turns-v18.png](../assets/e5/e5ec03bd27c487b963066151415b487f3f32ff57ae390946b8342f231280b7da.png)

Live source: [versions/epsilon/art/previews/round-37-belly-jaw/trial-e-motion/focused-turns-v18.png](../../versions/epsilon/art/previews/round-37-belly-jaw/trial-e-motion/focused-turns-v18.png)

### native-bare-v18.png

![native-bare-v18.png](../assets/a1/a16c773142b24860412d11fadbe9d42cf512f2adf9bcfc973548fb2760c394f5.png)

Live source: [versions/epsilon/art/previews/round-37-belly-jaw/trial-e-motion/native-bare-v18.png](../../versions/epsilon/art/previews/round-37-belly-jaw/trial-e-motion/native-bare-v18.png)

### native-dressed-v18.png

![native-dressed-v18.png](../assets/09/0955b81c3a6e69ef4f9c009ef855cb46547c4f1e5dd5ddd72f461a9b4281e710.png)

Live source: [versions/epsilon/art/previews/round-37-belly-jaw/trial-e-motion/native-dressed-v18.png](../../versions/epsilon/art/previews/round-37-belly-jaw/trial-e-motion/native-dressed-v18.png)

### right-turn-v18.png

![right-turn-v18.png](../assets/36/361e3f6c30863e2376ca8457276e5c8105bb0a7ab35bf127e5b2e8c7e0bb3df4.png)

Live source: [versions/epsilon/art/previews/round-37-belly-jaw/trial-e-motion/right-turn-v18.png](../../versions/epsilon/art/previews/round-37-belly-jaw/trial-e-motion/right-turn-v18.png)

### route-1-paired-v18.png

![route-1-paired-v18.png](../assets/5a/5a36ecd923b7c1bd8ca400a10544ce21143d1ca6f64948ac91bd98cd1160a554.png)

Live source: [versions/epsilon/art/previews/round-37-belly-jaw/trial-e-motion/route-1-paired-v18.png](../../versions/epsilon/art/previews/round-37-belly-jaw/trial-e-motion/route-1-paired-v18.png)

### route-2-paired-v18.png

![route-2-paired-v18.png](../assets/a9/a91b2a719c0e2b90772acc510a0ead235942e3e5e89d498b79c22b2fe8291254.png)

Live source: [versions/epsilon/art/previews/round-37-belly-jaw/trial-e-motion/route-2-paired-v18.png](../../versions/epsilon/art/previews/round-37-belly-jaw/trial-e-motion/route-2-paired-v18.png)

## Sources, prompts and reports

- [COORDINATION.md](../assets/4c/4caf9add55f66141bc6d5fe33770077a0ba6cb693e9e3018f6416007e4ffc192.md.txt) — [versions/epsilon/COORDINATION.md](../../versions/epsilon/COORDINATION.md)
- [PLAN.md](../assets/aa/aa5fd74d353eb407266ba06378ebe0dfea042d948c41dd2bffb5d1cbb3c58ccb.md.txt) — [versions/epsilon/PLAN.md](../../versions/epsilon/PLAN.md)
- [PRODUCTION.md](../assets/22/22275bc8de052d37a532dc53b074172273392fd605dce05f73e358d8e6bb2a69.md.txt) — [versions/epsilon/PRODUCTION.md](../../versions/epsilon/PRODUCTION.md)
- [README.md](../assets/80/809ef64fd9c708662f1170a3517320e2ecafe45e262821a54cae6d45bcd26798.md.txt) — [versions/epsilon/README.md](../../versions/epsilon/README.md)
- [README.md](../assets/63/63ce9fe089b292fe0c20eb95f8a90f4362a2e266bcee3c6eb9c1609389611fa4.md.txt) — [versions/epsilon/art/previews/round-37-belly-jaw/README.md](../../versions/epsilon/art/previews/round-37-belly-jaw/README.md)
- [belly-jaw-native-frames-v18.zip](../assets/e5/e5612cc1ae752cefcbe9cf39a718ec589c9938d61c5457dfcc6ef5ee2dccc71b.zip) — [versions/epsilon/art/previews/round-37-belly-jaw/belly-jaw-native-frames-v18.zip](../../versions/epsilon/art/previews/round-37-belly-jaw/belly-jaw-native-frames-v18.zip)
- [belly-jaw-turns-v18.json](../assets/a0/a0cd4416b157988d5d1cc3dd646607fca6c0d901ccf77c876dd6cd24cfd31a59.json) — [versions/epsilon/art/previews/round-37-belly-jaw/belly-jaw-turns-v18.json](../../versions/epsilon/art/previews/round-37-belly-jaw/belly-jaw-turns-v18.json) · [versions/epsilon/art/previews/round-37-belly-jaw/trial-e-motion/belly-jaw-turns-v18.json](../../versions/epsilon/art/previews/round-37-belly-jaw/trial-e-motion/belly-jaw-turns-v18.json)
- [connections-trial-b-v18.json](../assets/e4/e4872f1fe3c49766efbc3b03491004278fe5140c1c13239b3856eed52a0eda9a.json) — [versions/epsilon/art/previews/round-37-belly-jaw/connections-trial-b-v18.json](../../versions/epsilon/art/previews/round-37-belly-jaw/connections-trial-b-v18.json)
- [connections-v18.json](../assets/4a/4a9e346412370a89620dc54bd2c8cfcfb8a82bbb660910f6dc7cace917b3948c.json) — [versions/epsilon/art/previews/round-37-belly-jaw/connections-v18.json](../../versions/epsilon/art/previews/round-37-belly-jaw/connections-v18.json)
- [test_arena_motion_path.txt](../assets/ec/ec7e15b984cce726d3d0bac33270e892f6ab8f0fb1152f54ed54737d32cfc929.txt) — [versions/epsilon/art/previews/round-37-belly-jaw/engine-checks/test_arena_motion_path.txt](../../versions/epsilon/art/previews/round-37-belly-jaw/engine-checks/test_arena_motion_path.txt)
- [test_arena_motion_review.txt](../assets/61/6122de6c1a76c39aeef7609f4e0d7e1abd6a8ac3153793efc27b43c042404d3d.txt) — [versions/epsilon/art/previews/round-37-belly-jaw/engine-checks/test_arena_motion_review.txt](../../versions/epsilon/art/previews/round-37-belly-jaw/engine-checks/test_arena_motion_review.txt)
- [test_arena_review.txt](../assets/1c/1c22367031e9f3441b50e71b00477d23fa0035604e74d76f29b0b757c2c61be0.txt) — [versions/epsilon/art/previews/round-37-belly-jaw/engine-checks/test_arena_review.txt](../../versions/epsilon/art/previews/round-37-belly-jaw/engine-checks/test_arena_review.txt)
- [test_arena_review_v2.txt](../assets/e9/e957f28dd19a9f862867891d8dade7b6ecd66d9a1d561e16830d3b1c037f9a5c.txt) — [versions/epsilon/art/previews/round-37-belly-jaw/engine-checks/test_arena_review_v2.txt](../../versions/epsilon/art/previews/round-37-belly-jaw/engine-checks/test_arena_review_v2.txt)
- [test_arena_review_v3.txt](../assets/dc/dcf320378abc33fb600c273fd6f0b0e4ed9f9ad673d803cb264fe8dedc6c755f.txt) — [versions/epsilon/art/previews/round-37-belly-jaw/engine-checks/test_arena_review_v3.txt](../../versions/epsilon/art/previews/round-37-belly-jaw/engine-checks/test_arena_review_v3.txt)
- [test_arena_review_v4.txt](../assets/99/9939ec9407c406ad0e6484d577cb135ad7c4922dc383ab4c0e61e72954681096.txt) — [versions/epsilon/art/previews/round-37-belly-jaw/engine-checks/test_arena_review_v4.txt](../../versions/epsilon/art/previews/round-37-belly-jaw/engine-checks/test_arena_review_v4.txt)
- [test_belly_jaw.txt](../assets/90/906164c2b550fc9288ce49dab40129f1c3e968f6fe2bfa98bb0716f8f9ba113a.txt) — [versions/epsilon/art/previews/round-37-belly-jaw/engine-checks/test_belly_jaw.txt](../../versions/epsilon/art/previews/round-37-belly-jaw/engine-checks/test_belly_jaw.txt)
- [test_coordinated_head.txt](../assets/51/51ab17b5fd39d96eafaaa91bf7e58668f0c5e4cc87ca2bea6c20cb38a18602b7.txt) — [versions/epsilon/art/previews/round-37-belly-jaw/engine-checks/test_coordinated_head.txt](../../versions/epsilon/art/previews/round-37-belly-jaw/engine-checks/test_coordinated_head.txt)
- [test_coordination.txt](../assets/1f/1fab3aef1fa34f192264e0729ef5af7b444661a6ba9ffebb5dad95da3c42858f.txt) — [versions/epsilon/art/previews/round-37-belly-jaw/engine-checks/test_coordination.txt](../../versions/epsilon/art/previews/round-37-belly-jaw/engine-checks/test_coordination.txt)
- [test_directional_review.txt](../assets/55/55f02c85b64b96f4bf6bbaed76c2ee2507fd9cf59695e3b33e33158abaebe132.txt) — [versions/epsilon/art/previews/round-37-belly-jaw/engine-checks/test_directional_review.txt](../../versions/epsilon/art/previews/round-37-belly-jaw/engine-checks/test_directional_review.txt)
- [test_food_library.txt](../assets/f9/f94b93a65f2398fb5b439b8191f8dc917e0d0f09a61987fafdbdc0f6461b9c27.txt) — [versions/epsilon/art/previews/round-37-belly-jaw/engine-checks/test_food_library.txt](../../versions/epsilon/art/previews/round-37-belly-jaw/engine-checks/test_food_library.txt)
- [test_neck_shoulder.txt](../assets/54/549b6a834fd956146ff71b51e77194ff0274f130c81a29d55eba78b0d417d50d.txt) — [versions/epsilon/art/previews/round-37-belly-jaw/engine-checks/test_neck_shoulder.txt](../../versions/epsilon/art/previews/round-37-belly-jaw/engine-checks/test_neck_shoulder.txt)
- [test_reference_scene.txt](../assets/7a/7a99c792f9d7174502a36b5f292af2e01c901b3fd5392febb9b5dc3bc96de390.txt) — [versions/epsilon/art/previews/round-37-belly-jaw/engine-checks/test_reference_scene.txt](../../versions/epsilon/art/previews/round-37-belly-jaw/engine-checks/test_reference_scene.txt)
- [test_snake_approved_head.txt](../assets/a4/a4b87446da5bb925056a65153d1570c4e3982435d0376ddeab80654e60c51775.txt) — [versions/epsilon/art/previews/round-37-belly-jaw/engine-checks/test_snake_approved_head.txt](../../versions/epsilon/art/previews/round-37-belly-jaw/engine-checks/test_snake_approved_head.txt)
- [test_snake_motion_path.txt](../assets/b0/b092e9c80d46f18b7679ea4c892b80874dfca1e7b7ac177f17452af709d8b612.txt) — [versions/epsilon/art/previews/round-37-belly-jaw/engine-checks/test_snake_motion_path.txt](../../versions/epsilon/art/previews/round-37-belly-jaw/engine-checks/test_snake_motion_path.txt)
- [test_snake_rig.txt](../assets/5d/5d8c26c6547c0c6f020f56cbdb558ce900148640e13766219649eafb85bf8dbb.txt) — [versions/epsilon/art/previews/round-37-belly-jaw/engine-checks/test_snake_rig.txt](../../versions/epsilon/art/previews/round-37-belly-jaw/engine-checks/test_snake_rig.txt)
- [test_snake_skin_cloth.txt](../assets/d1/d1a445094ab85e822a04f2c713accc853c97526a7829321880bf6c374085e1ce.txt) — [versions/epsilon/art/previews/round-37-belly-jaw/engine-checks/test_snake_skin_cloth.txt](../../versions/epsilon/art/previews/round-37-belly-jaw/engine-checks/test_snake_skin_cloth.txt)
- [test_sprite_lab.txt](../assets/d0/d03bdfbe502d61045a97667476710cfd5cc16253ea98c55f15faa1e2b954709d.txt) — [versions/epsilon/art/previews/round-37-belly-jaw/engine-checks/test_sprite_lab.txt](../../versions/epsilon/art/previews/round-37-belly-jaw/engine-checks/test_sprite_lab.txt)
- [test_web_review.txt](../assets/5f/5f9b1f9bb82c474a46cd8c0631229b34ef2ee559d654ec4de1a0b6f6f27f26c8.txt) — [versions/epsilon/art/previews/round-37-belly-jaw/engine-checks/test_web_review.txt](../../versions/epsilon/art/previews/round-37-belly-jaw/engine-checks/test_web_review.txt)
- [engine-suite-v18.txt](../assets/2a/2afc662e9cb77d4bf2bac7f5a1b3c8ef75558e8bb75401b30cfc814d6dfd6326.txt) — [versions/epsilon/art/previews/round-37-belly-jaw/engine-suite-v18.txt](../../versions/epsilon/art/previews/round-37-belly-jaw/engine-suite-v18.txt)
- [focused-checks-v18.json](../assets/f5/f5872dd662aaf67325d23d2b45df1a364b81ca3c0ed932fd39d25f795366c3ce.json) — [versions/epsilon/art/previews/round-37-belly-jaw/focused-checks-v18.json](../../versions/epsilon/art/previews/round-37-belly-jaw/focused-checks-v18.json)
- [held-growth-first-failure-v18.txt](../assets/6e/6e5546babd54ada23d1b9840c651aa2df74f1856d60cd9d0dba63b6f33420a98.txt) — [versions/epsilon/art/previews/round-37-belly-jaw/held-growth-first-failure-v18.txt](../../versions/epsilon/art/previews/round-37-belly-jaw/held-growth-first-failure-v18.txt)
- [held-growth-recheck-v18.txt](../assets/e4/e4a38657e3222492572a1e5c66ba264906a80a35ee118d56ebb24902c259f02f.txt) — [versions/epsilon/art/previews/round-37-belly-jaw/held-growth-recheck-v18.txt](../../versions/epsilon/art/previews/round-37-belly-jaw/held-growth-recheck-v18.txt)
- [native-checks-v18.json](../assets/30/30d268855b6a69fa4c5b0665a13f3093aa876875238b2ef8feeae0cf14685958.json) — [versions/epsilon/art/previews/round-37-belly-jaw/native-checks-v18.json](../../versions/epsilon/art/previews/round-37-belly-jaw/native-checks-v18.json)
- [native-frame-archive-v18.json](../assets/50/50f19bbc88df986181149706e6f4cdda73b9b391964db19a132e26e24e73c8d5.json) — [versions/epsilon/art/previews/round-37-belly-jaw/native-frame-archive-v18.json](../../versions/epsilon/art/previews/round-37-belly-jaw/native-frame-archive-v18.json)
- [rim-failed-shader-v18.txt](../assets/0e/0e9b002d12be85889238a047a697496206b8d047cf0f53b3135530a4c5a8fca0.txt) — [versions/epsilon/art/previews/round-37-belly-jaw/rim-failed-shader-v18.txt](../../versions/epsilon/art/previews/round-37-belly-jaw/rim-failed-shader-v18.txt)
- [rim-headless-sampler-failure-v18.txt](../assets/33/336d5c46f23ab65b3432a08a3ba8fb65107235e48fc2fcee70de656c34224c06.txt) — [versions/epsilon/art/previews/round-37-belly-jaw/rim-headless-sampler-failure-v18.txt](../../versions/epsilon/art/previews/round-37-belly-jaw/rim-headless-sampler-failure-v18.txt)
- [rim-headless-sampler-recheck-v18.txt](../assets/0f/0f2786edf0b073dfa43200f6b632e7ff5b36559ccd1062c7191d2f7eddb57943.txt) — [versions/epsilon/art/previews/round-37-belly-jaw/rim-headless-sampler-recheck-v18.txt](../../versions/epsilon/art/previews/round-37-belly-jaw/rim-headless-sampler-recheck-v18.txt)
- [rim-native-proof-v18.txt](../assets/13/13d811c12a177574629e50439ab998c036e6427258bc02404a445c7edaa6f7c5.txt) — [versions/epsilon/art/previews/round-37-belly-jaw/rim-native-proof-v18.txt](../../versions/epsilon/art/previews/round-37-belly-jaw/rim-native-proof-v18.txt)
- [rim-proof-debug-h-v18.json](../assets/21/217687dd9b8d223558e6aa47a30f2b31051b340448c90c9717e8c7b7c0634cf5.json) — [versions/epsilon/art/previews/round-37-belly-jaw/rim-proof-debug-h-v18.json](../../versions/epsilon/art/previews/round-37-belly-jaw/rim-proof-debug-h-v18.json) · [versions/epsilon/art/previews/round-37-belly-jaw/rim-proof-failed-shader-v18.json](../../versions/epsilon/art/previews/round-37-belly-jaw/rim-proof-failed-shader-v18.json) · [versions/epsilon/art/previews/round-37-belly-jaw/rim-proof-trial-g-v18.json](../../versions/epsilon/art/previews/round-37-belly-jaw/rim-proof-trial-g-v18.json)
- [rim-proof-trial-i-v18.json](../assets/ea/ea18cc338a4867425a4f7fa667df0e972a42089a31d86339b88545119542b6b8.json) — [versions/epsilon/art/previews/round-37-belly-jaw/rim-proof-trial-i-v18.json](../../versions/epsilon/art/previews/round-37-belly-jaw/rim-proof-trial-i-v18.json)
- [rim-proof-v18.json](../assets/1f/1facd221b0fa6ee0ad377ea19727d1af56c6307282e50de85d8fedc1d940373a.json) — [versions/epsilon/art/previews/round-37-belly-jaw/rim-proof-v18.json](../../versions/epsilon/art/previews/round-37-belly-jaw/rim-proof-v18.json)
- [rim-shadow-diagnosis-v18.json](../assets/be/be90b98f9990d869b1e3fb327960bcd54ae6f2e1024d934d3495c05c0ae02883.json) — [versions/epsilon/art/previews/round-37-belly-jaw/rim-shadow-diagnosis-v18.json](../../versions/epsilon/art/previews/round-37-belly-jaw/rim-shadow-diagnosis-v18.json)
- [rim-shadow-gap-colors-v18.json](../assets/da/dabb1254f5063c759a1f86bd347b347fa398767d7e84f8d1d4b0b83519e432f4.json) — [versions/epsilon/art/previews/round-37-belly-jaw/rim-shadow-gap-colors-v18.json](../../versions/epsilon/art/previews/round-37-belly-jaw/rim-shadow-gap-colors-v18.json)
- [source-cream-root-v18.json](../assets/2e/2e5ff4771ce22cb1310be67ec39fafafec59c42640ac376d2b571566699118c2.json) — [versions/epsilon/art/previews/round-37-belly-jaw/source-cream-root-v18.json](../../versions/epsilon/art/previews/round-37-belly-jaw/source-cream-root-v18.json)
- [surface-before-v18.json](../assets/20/20d0c5667a017ccda3befff3398c63096e66dd33612a0f8372df26ff94c581e1.json) — [versions/epsilon/art/previews/round-37-belly-jaw/surface-before-v18.json](../../versions/epsilon/art/previews/round-37-belly-jaw/surface-before-v18.json)
- [surface-trial-a-v18.json](../assets/d4/d470ffdc9820f963ec1adfe44317f760bfbf0a602b25b7b490e1d37712d075a3.json) — [versions/epsilon/art/previews/round-37-belly-jaw/surface-trial-a-v18.json](../../versions/epsilon/art/previews/round-37-belly-jaw/surface-trial-a-v18.json)
- [surface-trial-b-v18.json](../assets/45/45470fb5bbab5b929616fb5cec44f959f3a4fc6fa3f80b79735200a4a6bd9cde.json) — [versions/epsilon/art/previews/round-37-belly-jaw/surface-trial-b-v18.json](../../versions/epsilon/art/previews/round-37-belly-jaw/surface-trial-b-v18.json)
- [surface-trial-c-v18.json](../assets/7c/7c5a703d3db7d31b3fb04f898dc7bf29d0a82808af53f3449c8d6ff8541da1a4.json) — [versions/epsilon/art/previews/round-37-belly-jaw/surface-trial-c-v18.json](../../versions/epsilon/art/previews/round-37-belly-jaw/surface-trial-c-v18.json)
- [surface-trial-d-v18.json](../assets/c3/c3cc05de015eacdf4b4cb00c8c5d918e075c96bfc25a3e0aa855188d01aa6158.json) — [versions/epsilon/art/previews/round-37-belly-jaw/surface-trial-d-v18.json](../../versions/epsilon/art/previews/round-37-belly-jaw/surface-trial-d-v18.json)
- [surface-v18.json](../assets/0f/0f9b18dedccc50f91739596ed7a36bbdc8d9241ff54b45a3e3fd2ff6c8b0fd60.json) — [versions/epsilon/art/previews/round-37-belly-jaw/surface-v18.json](../../versions/epsilon/art/previews/round-37-belly-jaw/surface-v18.json)
- [belly-jaw-native-frames-v18.zip](../assets/26/2606aeab524c5836ad02473ff630857e5ac11859f11ee2bb839510110a7804c8.zip) — [versions/epsilon/art/previews/round-37-belly-jaw/trial-e-motion/belly-jaw-native-frames-v18.zip](../../versions/epsilon/art/previews/round-37-belly-jaw/trial-e-motion/belly-jaw-native-frames-v18.zip)
- [connections-v18.json](../assets/c2/c227f9c28b920c578f7cc3a24ca9d3a4bd6b5803bcad8c88c0ea68df2f9e9b76.json) — [versions/epsilon/art/previews/round-37-belly-jaw/trial-e-motion/connections-v18.json](../../versions/epsilon/art/previews/round-37-belly-jaw/trial-e-motion/connections-v18.json)
- [test_arena_motion_path.txt](../assets/13/13915030a22d261954a6e3b6e022ac0bf58835768cc47ef48352e108554ad0c6.txt) — [versions/epsilon/art/previews/round-37-belly-jaw/trial-e-motion/engine-checks/test_arena_motion_path.txt](../../versions/epsilon/art/previews/round-37-belly-jaw/trial-e-motion/engine-checks/test_arena_motion_path.txt)
- [test_arena_motion_review.txt](../assets/d3/d3671d98a453b32183228849f8e1fa1d357c18b791e12a45338b60a85fbb243a.txt) — [versions/epsilon/art/previews/round-37-belly-jaw/trial-e-motion/engine-checks/test_arena_motion_review.txt](../../versions/epsilon/art/previews/round-37-belly-jaw/trial-e-motion/engine-checks/test_arena_motion_review.txt)
- [test_arena_review.txt](../assets/0d/0d3db8c3f6ac0832d0e09c36358ede72a6fc858283ed41411027b6994f4bd82a.txt) — [versions/epsilon/art/previews/round-37-belly-jaw/trial-e-motion/engine-checks/test_arena_review.txt](../../versions/epsilon/art/previews/round-37-belly-jaw/trial-e-motion/engine-checks/test_arena_review.txt)
- [test_arena_review_v2.txt](../assets/52/525210041bfd95443d39e46e96014a88de377ef477e9f6c1734f0a61ea6a4f2a.txt) — [versions/epsilon/art/previews/round-37-belly-jaw/trial-e-motion/engine-checks/test_arena_review_v2.txt](../../versions/epsilon/art/previews/round-37-belly-jaw/trial-e-motion/engine-checks/test_arena_review_v2.txt)
- [test_arena_review_v3.txt](../assets/87/8797e31d771166fc8cefbff1c5059cd6c850fa11e648408f6540cdfb41d09a2e.txt) — [versions/epsilon/art/previews/round-37-belly-jaw/trial-e-motion/engine-checks/test_arena_review_v3.txt](../../versions/epsilon/art/previews/round-37-belly-jaw/trial-e-motion/engine-checks/test_arena_review_v3.txt)
- [test_arena_review_v4.txt](../assets/45/45710af42d32eb644a2981cc373281ec7ac46c3ec664bc13dbc0876bf4de35fd.txt) — [versions/epsilon/art/previews/round-37-belly-jaw/trial-e-motion/engine-checks/test_arena_review_v4.txt](../../versions/epsilon/art/previews/round-37-belly-jaw/trial-e-motion/engine-checks/test_arena_review_v4.txt)
- [test_belly_jaw.txt](../assets/8d/8d786099696238ac96a1d5f8fb529968c166e6a3edd32944f76c10c1441a47c0.txt) — [versions/epsilon/art/previews/round-37-belly-jaw/trial-e-motion/engine-checks/test_belly_jaw.txt](../../versions/epsilon/art/previews/round-37-belly-jaw/trial-e-motion/engine-checks/test_belly_jaw.txt)
- [test_coordinated_head.txt](../assets/1c/1c0aac15bc2020bc64fcecde91dde85129a29f12cef43addf9157eaa0f8a9c86.txt) — [versions/epsilon/art/previews/round-37-belly-jaw/trial-e-motion/engine-checks/test_coordinated_head.txt](../../versions/epsilon/art/previews/round-37-belly-jaw/trial-e-motion/engine-checks/test_coordinated_head.txt)
- [test_coordination.txt](../assets/ac/acaf93633d71cefa99707776a06da0b84dcbb6e4dc70624bb3eac1b9ce6a39c4.txt) — [versions/epsilon/art/previews/round-37-belly-jaw/trial-e-motion/engine-checks/test_coordination.txt](../../versions/epsilon/art/previews/round-37-belly-jaw/trial-e-motion/engine-checks/test_coordination.txt)
- [test_directional_review.txt](../assets/9c/9c95a520500e78911a4a16a4f85ea77322d33d8f96ebe5bc53a724755cf86800.txt) — [versions/epsilon/art/previews/round-37-belly-jaw/trial-e-motion/engine-checks/test_directional_review.txt](../../versions/epsilon/art/previews/round-37-belly-jaw/trial-e-motion/engine-checks/test_directional_review.txt)
- [test_food_library.txt](../assets/ee/eee2da4e4052576eab710ce3fecc5f6496c72203a74dfb70dd151261a8432b46.txt) — [versions/epsilon/art/previews/round-37-belly-jaw/trial-e-motion/engine-checks/test_food_library.txt](../../versions/epsilon/art/previews/round-37-belly-jaw/trial-e-motion/engine-checks/test_food_library.txt)
- [test_neck_shoulder.txt](../assets/ce/cebe16522e638b2c01a2f478ead1d1b724ce126fa9cdaf886c41ac48c6ccde7f.txt) — [versions/epsilon/art/previews/round-37-belly-jaw/trial-e-motion/engine-checks/test_neck_shoulder.txt](../../versions/epsilon/art/previews/round-37-belly-jaw/trial-e-motion/engine-checks/test_neck_shoulder.txt)
- [test_reference_scene.txt](../assets/34/34f71e958eeef94ce22c49aa284db0cde124924b93bf1ba0537e992d6bcccd1a.txt) — [versions/epsilon/art/previews/round-37-belly-jaw/trial-e-motion/engine-checks/test_reference_scene.txt](../../versions/epsilon/art/previews/round-37-belly-jaw/trial-e-motion/engine-checks/test_reference_scene.txt)
- [test_snake_approved_head.txt](../assets/24/2468602d55210bd5c8855f920a4f3b44740fc4b3ab7f5dbc54da3eff13f80f3d.txt) — [versions/epsilon/art/previews/round-37-belly-jaw/trial-e-motion/engine-checks/test_snake_approved_head.txt](../../versions/epsilon/art/previews/round-37-belly-jaw/trial-e-motion/engine-checks/test_snake_approved_head.txt)
- [test_snake_motion_path.txt](../assets/51/5197d29461a41451cd42c60bd6f7b2409a4de884f97d4a7c4b12a9154b5f923d.txt) — [versions/epsilon/art/previews/round-37-belly-jaw/trial-e-motion/engine-checks/test_snake_motion_path.txt](../../versions/epsilon/art/previews/round-37-belly-jaw/trial-e-motion/engine-checks/test_snake_motion_path.txt)
- [test_snake_rig.txt](../assets/98/98a1ae23f2c6988d83865c47d95132754625770ac2de486f1d7c20cf58ef4b98.txt) — [versions/epsilon/art/previews/round-37-belly-jaw/trial-e-motion/engine-checks/test_snake_rig.txt](../../versions/epsilon/art/previews/round-37-belly-jaw/trial-e-motion/engine-checks/test_snake_rig.txt)
- [test_snake_skin_cloth.txt](../assets/90/903c46bd726d49122bc5dd308e7d825f6bdd0e28b7c5114a75e27263d6a4ebd7.txt) — [versions/epsilon/art/previews/round-37-belly-jaw/trial-e-motion/engine-checks/test_snake_skin_cloth.txt](../../versions/epsilon/art/previews/round-37-belly-jaw/trial-e-motion/engine-checks/test_snake_skin_cloth.txt)
- [test_sprite_lab.txt](../assets/c5/c51f6379281043ed582e35671364a9d5828ea43d1e4d99f0586ef6b0d3a0b2f6.txt) — [versions/epsilon/art/previews/round-37-belly-jaw/trial-e-motion/engine-checks/test_sprite_lab.txt](../../versions/epsilon/art/previews/round-37-belly-jaw/trial-e-motion/engine-checks/test_sprite_lab.txt)
- [test_web_review.txt](../assets/c8/c894576483c02e5ca5e07c91c28cd44e164c44490a63092e363036557e3a8a4c.txt) — [versions/epsilon/art/previews/round-37-belly-jaw/trial-e-motion/engine-checks/test_web_review.txt](../../versions/epsilon/art/previews/round-37-belly-jaw/trial-e-motion/engine-checks/test_web_review.txt)
- [engine-suite-v18.txt](../assets/5f/5f3ad9a91d391682b5a8c2675a1d4ac9e32bf8b009ce36a32da6fdd5684196d5.txt) — [versions/epsilon/art/previews/round-37-belly-jaw/trial-e-motion/engine-suite-v18.txt](../../versions/epsilon/art/previews/round-37-belly-jaw/trial-e-motion/engine-suite-v18.txt)
- [focused-checks-v18.json](../assets/ef/ef336de6b800a847cc5e6b2b9f42eaef064e0640cdabfcaf9f74e4c66e2ecd41.json) — [versions/epsilon/art/previews/round-37-belly-jaw/trial-e-motion/focused-checks-v18.json](../../versions/epsilon/art/previews/round-37-belly-jaw/trial-e-motion/focused-checks-v18.json)
- [native-checks-v18.json](../assets/92/9208c5e24f359a67064cb89bfe52643a696255a08dbbef907a23d19e35c93d2b.json) — [versions/epsilon/art/previews/round-37-belly-jaw/trial-e-motion/native-checks-v18.json](../../versions/epsilon/art/previews/round-37-belly-jaw/trial-e-motion/native-checks-v18.json)
- [native-frame-archive-v18.json](../assets/12/127ec8eb61f4dd074b8f56821821d85dae5b2b7352f75e115b714e4c9d9ff330.json) — [versions/epsilon/art/previews/round-37-belly-jaw/trial-e-motion/native-frame-archive-v18.json](../../versions/epsilon/art/previews/round-37-belly-jaw/trial-e-motion/native-frame-archive-v18.json)
- [surface-v18.json](../assets/4f/4fc9d78f8f0887336ce0db254adc969336d0f3a2e57e76bdf1698874705ac116.json) — [versions/epsilon/art/previews/round-37-belly-jaw/trial-e-motion/surface-v18.json](../../versions/epsilon/art/previews/round-37-belly-jaw/trial-e-motion/surface-v18.json)
- [focused-checks-v18.json](../assets/c2/c25d07fb7ecdd617841f49112bcae475b6575a6a1e1f67755959803daf241719.json) — [versions/epsilon/art/previews/round-37-belly-jaw/trial-precontact-metric/focused-checks-v18.json](../../versions/epsilon/art/previews/round-37-belly-jaw/trial-precontact-metric/focused-checks-v18.json)
- [snake_neck.gdshader](../assets/5e/5ef75071164d09b76c12f407f2d29432c99bc844e25fcb5dd4095af49b67b8b5.gdshader) — [versions/epsilon/presentation/snake_neck.gdshader](../../versions/epsilon/presentation/snake_neck.gdshader)
- [snake_rig.gd](../assets/c7/c79e6492397888d8051594cddb0303455f19d87833ad88466533425929edccd5.gd) — [versions/epsilon/presentation/snake_rig.gd](../../versions/epsilon/presentation/snake_rig.gd)
- [snake_skin.gdshader](../assets/83/832d446ca90fe6965f3c0f81f79dba4a36deb0eb0285b852ce77520be487643f.gdshader) — [versions/epsilon/presentation/snake_skin.gdshader](../../versions/epsilon/presentation/snake_skin.gdshader)
- [analyze_belly_jaw.gd](../assets/c2/c2ee8c71b47a40409449437bb07595ccc79277872703658aa5f4a0ae20da2351.gd) — [versions/epsilon/tests/analyze_belly_jaw.gd](../../versions/epsilon/tests/analyze_belly_jaw.gd)
- [capture_belly_jaw.gd](../assets/21/21dba085d6dc217d50cc8461938a93a535f422d03ab1f7810c638a42a4e26434.gd) — [versions/epsilon/tests/capture_belly_jaw.gd](../../versions/epsilon/tests/capture_belly_jaw.gd)
- [capture_belly_jaw_focused.gd](../assets/69/69d38c0c058cbc86820b1bc090fa933333f134b91d6413a717f4830be7daf33d.gd) — [versions/epsilon/tests/capture_belly_jaw_focused.gd](../../versions/epsilon/tests/capture_belly_jaw_focused.gd)
- [capture_belly_jaw_motion.gd](../assets/d9/d9673695cc4620812b2c20f025d48c776f35a5f1747bf077aac77dbe7b731181.gd) — [versions/epsilon/tests/capture_belly_jaw_motion.gd](../../versions/epsilon/tests/capture_belly_jaw_motion.gd)
- [test_belly_jaw.gd](../assets/35/35b7583d89e51f4c012cf0999869cd1adad716339f9ee00a21f410212bec1682.gd) — [versions/epsilon/tests/test_belly_jaw.gd](../../versions/epsilon/tests/test_belly_jaw.gd)
- [test_belly_jaw_rim.gd](../assets/8c/8c51f11e551aba16bd043ddc3477f34206687e84372533c591162d731185d48a.gd) — [versions/epsilon/tests/test_belly_jaw_rim.gd](../../versions/epsilon/tests/test_belly_jaw_rim.gd)
- [test_belly_jaw_shadow.gd](../assets/20/20242042730b94dadd17bb3e32b8497a61bbecf7d2115f4d47e561cc2125e56f.gd) — [versions/epsilon/tests/test_belly_jaw_shadow.gd](../../versions/epsilon/tests/test_belly_jaw_shadow.gd)
- [compare_belly_jaw.gd](../assets/ec/ec5a3453da8161274efa0f3fec31405d56613e2ddacb766953b008ca879a5e4b.gd) — [versions/epsilon/tools/compare_belly_jaw.gd](../../versions/epsilon/tools/compare_belly_jaw.gd)
- [inspect_belly_jaw.gd](../assets/58/582d2527ad6c0b6019e29e0626b222c69ed352eaf7e98c73816e8f1e1d336a6b.gd) — [versions/epsilon/tools/inspect_belly_jaw.gd](../../versions/epsilon/tools/inspect_belly_jaw.gd)
- [inspect_belly_jaw_motion.gd](../assets/e9/e93d3a367724bfa42434bb3db438c8a94daf2c63ec740d30a3d597ba85407979.gd) — [versions/epsilon/tools/inspect_belly_jaw_motion.gd](../../versions/epsilon/tools/inspect_belly_jaw_motion.gd)

## Related documentation

- [Native correction, comparisons and verification](../../versions/epsilon/art/previews/round-37-belly-jaw/README.md)

## Archive record

184 source files, 165 distinct file contents. [Entry metadata](../entries/r21-19-belly-jaw-runtime-v18.json) · [Snapshot hashes and provenance](../index.json)
