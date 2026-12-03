# Snake v2: continuous bandana turns and exposed neck skin

[Main changelog](../../CHANGELOG.md) · [History guide](../README.md) · [Previous change](r21-01-directional-snake-feeding-v1.md) · [Next change](r21-03-approved-head-v3.md)

Remove the bandana teleports at head-view changes and make neck texture flow continuous with the body, with a matched bandana-on/off review.

Status: review pending. Change date: 2026-11-29.

Files first archived on 2026-11-29. This page displays immutable snapshots; source links open working files.

## What changed

Alexandre identified visible bandana glitches during turns and asked that body/neck texture motion look good with or without clothing. Independent v1 measurements found 11.35–14.84 px cloth-root jumps while the head moved about 0.00016 px at view boundaries. Per-view neck lengths also moved the body cut, and source-space neck UVs disagreed with locally deformed geometry.

Replace those view-dependent attachments with a fixed 22 px calibrated skull socket and a continuous body ribbon through the visible neck to 12 px behind the skull. The head layer fades in between 16 and 14 px. Fully flowing skin follows the path completely by 18 px; actual mesh vertices carry material distance, profile row and local dorsal visibility. Body and neck share one palette sampler and a symmetric vertical-back treatment. The visible neck remains owned by one surface through authored head-view changes.

Extract one canonical coral collar and two tips from the existing East artwork. Sample the garment continuously 36 px behind the head, capped for short initial lengths. Give each tip its own measured opaque root overlap and a fixed root neighborhood before small secondary motion and shared path deformation. The Bandana toggle changes garment visibility only, leaving all skin meshes, attributes, head pose and event state unchanged. Pause, reduced motion and stopping retain coherent cloth and skin.

Use the built-in image-generation tool to restore anatomy previously hidden by cloth, retaining the exact prompt and untouched output. The new deterministic Swift packer copies only measured restoration regions and preserves v1 face pixels elsewhere. Export bare jaw pairs, continuous-skin masks, calibrated cross-sections, complete canonical fabric and its separate collar/tips. Preserve every v1 source, export, preview and immutable history binding.

The full sixteen-suite Godot 4.6.3 gate passes, including the 1081-state directional rig regression. The independent suite checks 188 view-boundary states, 408 exact dressed/bare comparisons and 183 actual GPU material joins. The largest complete cloth vertex step at a 4-microsecond view crossing is 0.00095 px, and the socket step is 0.00037 px. Native macOS captures pass 42 states, including both turn orders, bare/dressed pairs, feeding and actual short bodies. Twelve tracked neck pixels remain byte-identical as neck becomes body during held-tail growth. Sixteen bisected view boundaries check 1,360 naked-neck pixels, 1,355 within 0.025 RGB delta and at most 3 changed samples at any crossing under subpixel movement.

Record two synchronized 438-frame native H.264 videos at 24 fps for 18.250 seconds: a 744 by 764 arena crop and an 896 by 448 close-up with bandana on at left and bare neck at right. The close-up is composed from matched 224 px square native crops enlarged 2x with nearest sampling. Both completed files are reopened to check dimensions, frame rate, duration and a decoded proof. Updated guides and the plan describe the correction and preserve concurrent project work.

Artistic approval of the revised garment, skull transition and eight authored face changes remains pending. The two-pose jaw cycle, live gameplay/collision integration, customization and real-phone verification remain separate work. Geometry and raster checks are evidence for the tested continuity, not artistic acceptance.

## Verification

PASS: Swift export/readback, original-face preservation outside restoration regions, mouth-only changes, exact fabric recomposition and opaque root overlaps; sixteen Godot 4.6.3 suites; independent 188 boundary/408 visibility/183 material-join states; 42 native captures, 16 naked-neck view crossings and 12 byte-identical held-growth neck samples; 17 French messages and placeholder parity; two 438-frame H.264 recordings, dimensions/fps/duration and decoded proofs. History build and the scoped factory gate pass. Artistic review, complete jaw inbetweens, live gameplay integration and real-phone behavior remain pending.

```sh
# Working directory: epsilon
swiftc -O -module-cache-path /tmp/sinaps-swift-module-cache tools/pack_snake_v2.swift -o /tmp/sinaps-pack-snake-v2
/tmp/sinaps-pack-snake-v2
epsilon/tools/godot.sh --headless --path epsilon --quit-after 600 --script res://tests/test_snake_skin_cloth.gd
SINAPS_CHECK_REPORT_DIR=epsilon/art/exports/engine-validation/snake-v2 epsilon/tools/check_godot.sh > /tmp/sinaps-snake-v2-final-checks.txt 2>&1
SINAPS_SNAKE_FRAMES=/tmp/sinaps-snake-cloth-v2-final epsilon/tools/godot.sh --path epsilon --resolution 1200x900 --script res://tests/capture_snake_skin_cloth.gd --audio-driver Dummy -- --record
# Working directory: epsilon
swift -module-cache-path /tmp/sinaps-swift-module-cache tools/encode_coordination_video.swift /tmp/sinaps-snake-cloth-v2-final art/previews/round-21-snake-v2/snake-motion-v2.mp4 24
# Working directory: epsilon
swift -module-cache-path /tmp/sinaps-swift-module-cache tools/encode_coordination_video.swift /tmp/sinaps-snake-cloth-v2-final-comparison art/previews/round-21-snake-v2/skin-cloth-comparison-v2.mp4 24
python3 history/tools/history.py build
python3 tools/factory.py verify --session snake-cloth-skin-v2
```

## Videos

### skin-cloth-comparison-v2.mp4

<video controls preload="metadata" src="../assets/dd/dd23d9290d260f2b74b085b53cf55d4790a26bcaa81bccaedb89bf6e2fc0bff4.mp4" poster="../assets/9d/9dd47651c0a8d214acac173136bde5273123714a4f05be5a8b4cf467256e47bc.png"></video>

[Open video](../assets/dd/dd23d9290d260f2b74b085b53cf55d4790a26bcaa81bccaedb89bf6e2fc0bff4.mp4)

Live source: [versions/epsilon/art/previews/round-21-snake-v2/skin-cloth-comparison-v2.mp4](../../versions/epsilon/art/previews/round-21-snake-v2/skin-cloth-comparison-v2.mp4)

### snake-motion-v2.mp4

<video controls preload="metadata" src="../assets/bd/bdd2f679f731896731939e801d80f4612f1a44b47cbd7037338d89c54bc218fd.mp4" poster="../assets/21/21eda6a31f764e67aea2edc7cbee2ab3b486eebace32ec83451d2c0f3bf06019.png"></video>

[Open video](../assets/bd/bdd2f679f731896731939e801d80f4612f1a44b47cbd7037338d89c54bc218fd.mp4)

Live source: [versions/epsilon/art/previews/round-21-snake-v2/snake-motion-v2.mp4](../../versions/epsilon/art/previews/round-21-snake-v2/snake-motion-v2.mp4)

## Images and artwork

### bandana-collar.png

![bandana-collar.png](../assets/c0/c0d787d03f395a2dd64f9df65ec8c2e2b3ed52814c861a5906a34ed2dfd363cc.png)

Live source: [versions/epsilon/art/exports/snake-rig-v2/bandana-collar.png](../../versions/epsilon/art/exports/snake-rig-v2/bandana-collar.png)

### bandana-master.png

![bandana-master.png](../assets/fa/faf81df6cef17eebb9a523922affd9e540b44fda5c3b6e80a629610b029c3ff0.png)

Live source: [versions/epsilon/art/exports/snake-rig-v2/bandana-master.png](../../versions/epsilon/art/exports/snake-rig-v2/bandana-master.png)

### bandana-tip-0.png

![bandana-tip-0.png](../assets/e0/e0bd6118c0a49347b72286b315930a77acd13e36b8bba9c154ccbb49d24a8023.png)

Live source: [versions/epsilon/art/exports/snake-rig-v2/bandana-tip-0.png](../../versions/epsilon/art/exports/snake-rig-v2/bandana-tip-0.png)

### bandana-tip-1.png

![bandana-tip-1.png](../assets/4b/4b255ee0f66da4e409752db56f50eccad55266cfcd9c0421de6f6d476fe72db4.png)

Live source: [versions/epsilon/art/exports/snake-rig-v2/bandana-tip-1.png](../../versions/epsilon/art/exports/snake-rig-v2/bandana-tip-1.png)

### flow-e.png

![flow-e.png](../assets/60/602bbc77aba68640c425594b49c1d35f89d0b1173592f203532fecd02ba02c60.png)

Live source: [versions/epsilon/art/exports/snake-rig-v2/flow-e.png](../../versions/epsilon/art/exports/snake-rig-v2/flow-e.png)

### flow-n.png

![flow-n.png](../assets/4f/4f9ac0ac2039dfb58dcc1c48afc1d3f1d646129b793490d33b178acf91066993.png)

Live source: [versions/epsilon/art/exports/snake-rig-v2/flow-n.png](../../versions/epsilon/art/exports/snake-rig-v2/flow-n.png)

### flow-ne.png

![flow-ne.png](../assets/85/858af2e2fb4327233cf75d0a50b1d4b75d527189a200a7ba78128728216eb45a.png)

Live source: [versions/epsilon/art/exports/snake-rig-v2/flow-ne.png](../../versions/epsilon/art/exports/snake-rig-v2/flow-ne.png)

### flow-nw.png

![flow-nw.png](../assets/ca/cab0a281cf963557fbbc6881bd1377e3e1f684f772f391bfac945c9ae26fe5ec.png)

Live source: [versions/epsilon/art/exports/snake-rig-v2/flow-nw.png](../../versions/epsilon/art/exports/snake-rig-v2/flow-nw.png)

### flow-s.png

![flow-s.png](../assets/24/24ff3ac191fcce61d92eea92bc540b42d06d243eeba075744321ab655ac16ace.png)

Live source: [versions/epsilon/art/exports/snake-rig-v2/flow-s.png](../../versions/epsilon/art/exports/snake-rig-v2/flow-s.png)

### flow-se.png

![flow-se.png](../assets/39/39c32ea411bd0496dd2d32e5701462aff82e194199b2b834eb2b6e0146c09401.png)

Live source: [versions/epsilon/art/exports/snake-rig-v2/flow-se.png](../../versions/epsilon/art/exports/snake-rig-v2/flow-se.png)

### flow-sw.png

![flow-sw.png](../assets/89/897e3f93b0b349a445ae01c2783d5c5ed708255c0906474c09315b1e50176679.png)

Live source: [versions/epsilon/art/exports/snake-rig-v2/flow-sw.png](../../versions/epsilon/art/exports/snake-rig-v2/flow-sw.png)

### flow-w.png

![flow-w.png](../assets/c5/c569e7b8c3e8efe21297e4e40452e6e510bf21067fe0f0e1901de8645a7adf45.png)

Live source: [versions/epsilon/art/exports/snake-rig-v2/flow-w.png](../../versions/epsilon/art/exports/snake-rig-v2/flow-w.png)

### head-e-closed.png

![head-e-closed.png](../assets/84/8453b97c617d26d15883b2f9740c0b1575682550137023bb83b636feb99046a6.png)

Live source: [versions/epsilon/art/exports/snake-rig-v2/head-e-closed.png](../../versions/epsilon/art/exports/snake-rig-v2/head-e-closed.png)

### head-e-open.png

![head-e-open.png](../assets/3c/3c78ce42bbb0f8b1a11bb50f08ba91d0b0a27bd49563e0570425fee6d2d60ebf.png)

Live source: [versions/epsilon/art/exports/snake-rig-v2/head-e-open.png](../../versions/epsilon/art/exports/snake-rig-v2/head-e-open.png)

### head-n-closed.png

![head-n-closed.png](../assets/80/806000eda1859b5c084dba0e0e7af12a1be2b462f6305b9970b8e6b7f0374325.png)

Live source: [versions/epsilon/art/exports/snake-rig-v2/head-n-closed.png](../../versions/epsilon/art/exports/snake-rig-v2/head-n-closed.png) · [versions/epsilon/art/exports/snake-rig-v2/head-n-open.png](../../versions/epsilon/art/exports/snake-rig-v2/head-n-open.png)

### head-ne-closed.png

![head-ne-closed.png](../assets/8a/8a0c1fa260f540bd5916e811a4e96f068d24a556893a7d3b47031f6ca681a7e6.png)

Live source: [versions/epsilon/art/exports/snake-rig-v2/head-ne-closed.png](../../versions/epsilon/art/exports/snake-rig-v2/head-ne-closed.png)

### head-ne-open.png

![head-ne-open.png](../assets/6f/6fca68beb31c8fd82b16dadec1934b1a7587fc3e0317f9f0e98ad82fee5ce9b6.png)

Live source: [versions/epsilon/art/exports/snake-rig-v2/head-ne-open.png](../../versions/epsilon/art/exports/snake-rig-v2/head-ne-open.png)

### head-nw-closed.png

![head-nw-closed.png](../assets/56/56823a11ab26068d930ec1c0f67da15dafcaa26b50807c38e811838a55c00e9c.png)

Live source: [versions/epsilon/art/exports/snake-rig-v2/head-nw-closed.png](../../versions/epsilon/art/exports/snake-rig-v2/head-nw-closed.png)

### head-nw-open.png

![head-nw-open.png](../assets/06/0696e8eb4aa766c964b9c6f5f9ad245f49e45bd685660c202490ac8027ac31db.png)

Live source: [versions/epsilon/art/exports/snake-rig-v2/head-nw-open.png](../../versions/epsilon/art/exports/snake-rig-v2/head-nw-open.png)

### head-s-closed.png

![head-s-closed.png](../assets/ac/acdc2ca7c59254ab82526fb57eb8fdfccde3d2e228963af19e5edf0915e36fe4.png)

Live source: [versions/epsilon/art/exports/snake-rig-v2/head-s-closed.png](../../versions/epsilon/art/exports/snake-rig-v2/head-s-closed.png)

### head-s-open.png

![head-s-open.png](../assets/fe/fed0c1f3028ab35d609fa51568ba6af499c679b43a103c1d9695e376fb926f79.png)

Live source: [versions/epsilon/art/exports/snake-rig-v2/head-s-open.png](../../versions/epsilon/art/exports/snake-rig-v2/head-s-open.png)

### head-se-closed.png

![head-se-closed.png](../assets/1e/1e97946cdf13226819a642f9fcd20533ed10424e61cf1a0dd653e67bb1975ed3.png)

Live source: [versions/epsilon/art/exports/snake-rig-v2/head-se-closed.png](../../versions/epsilon/art/exports/snake-rig-v2/head-se-closed.png)

### head-se-open.png

![head-se-open.png](../assets/36/366703ccfc9047114ea9a97b948980567dca3b2c8183068344528c8ec27d0ec5.png)

Live source: [versions/epsilon/art/exports/snake-rig-v2/head-se-open.png](../../versions/epsilon/art/exports/snake-rig-v2/head-se-open.png)

### head-sw-closed.png

![head-sw-closed.png](../assets/7b/7b162fa11ffe49819d1a91386bec770945b16a796eefbdfded9a4912a5a014fc.png)

Live source: [versions/epsilon/art/exports/snake-rig-v2/head-sw-closed.png](../../versions/epsilon/art/exports/snake-rig-v2/head-sw-closed.png)

### head-sw-open.png

![head-sw-open.png](../assets/bd/bd4e202085f5948d9a62427f74d6c04e506e7b9cbc7171812060be64cfed3307.png)

Live source: [versions/epsilon/art/exports/snake-rig-v2/head-sw-open.png](../../versions/epsilon/art/exports/snake-rig-v2/head-sw-open.png)

### head-w-closed.png

![head-w-closed.png](../assets/45/4552e732e17c914929122de4bb5ed66b4346331ed079dbdcbe6e9e81736ef462.png)

Live source: [versions/epsilon/art/exports/snake-rig-v2/head-w-closed.png](../../versions/epsilon/art/exports/snake-rig-v2/head-w-closed.png)

### head-w-open.png

![head-w-open.png](../assets/ae/ae115350e243f9219efbfef595ca6bc81e372bc8b87a4e41e175ba50508bffd8.png)

Live source: [versions/epsilon/art/exports/snake-rig-v2/head-w-open.png](../../versions/epsilon/art/exports/snake-rig-v2/head-w-open.png)

### mouth-e.png

![mouth-e.png](../assets/a1/a12e3fbeeb5cbefa884c9c475eb6eae296da4f5af6d64f5205acd5745b57083c.png)

Live source: [versions/epsilon/art/exports/snake-rig-v2/mouth-e.png](../../versions/epsilon/art/exports/snake-rig-v2/mouth-e.png)

### mouth-n.png

![mouth-n.png](../assets/ff/ff93fa749db6e810a4df2991937a0571b06e4fc341245286b2b00e517e4911ae.png)

Live source: [versions/epsilon/art/exports/snake-rig-v2/mouth-n.png](../../versions/epsilon/art/exports/snake-rig-v2/mouth-n.png)

### mouth-ne.png

![mouth-ne.png](../assets/a9/a9fe60974b4d7a09ce501ceee24f49ab5c0ec2f0a98ca48c04a941efd1d2c457.png)

Live source: [versions/epsilon/art/exports/snake-rig-v2/mouth-ne.png](../../versions/epsilon/art/exports/snake-rig-v2/mouth-ne.png)

### mouth-nw.png

![mouth-nw.png](../assets/7b/7bf13af5721a1dde20402f0e4e77d008c46f09702ca3161b17c4e6d45de315e0.png)

Live source: [versions/epsilon/art/exports/snake-rig-v2/mouth-nw.png](../../versions/epsilon/art/exports/snake-rig-v2/mouth-nw.png)

### mouth-s.png

![mouth-s.png](../assets/0b/0b6959af7d2fbfbda0e33d7902a239d9662087e38c7e339a780a9998034cb7bf.png)

Live source: [versions/epsilon/art/exports/snake-rig-v2/mouth-s.png](../../versions/epsilon/art/exports/snake-rig-v2/mouth-s.png)

### mouth-se.png

![mouth-se.png](../assets/5b/5b62c2cbc8171c8cc5d439a0c6efcd2707cbd4f52fc7abdc3939d2378dbb2f27.png)

Live source: [versions/epsilon/art/exports/snake-rig-v2/mouth-se.png](../../versions/epsilon/art/exports/snake-rig-v2/mouth-se.png)

### mouth-sw.png

![mouth-sw.png](../assets/d9/d9b0de99e7fbd7f20627ad2efe875e812ffba00825ff36d04d6d257a9d0ff4d5.png)

Live source: [versions/epsilon/art/exports/snake-rig-v2/mouth-sw.png](../../versions/epsilon/art/exports/snake-rig-v2/mouth-sw.png)

### mouth-w.png

![mouth-w.png](../assets/a6/a62999356c5264f97026db11eb2ec0250868c70521cdacd5fc15072bf31dcc8f.png)

Live source: [versions/epsilon/art/exports/snake-rig-v2/mouth-w.png](../../versions/epsilon/art/exports/snake-rig-v2/mouth-w.png)

### restoration-e.png

![restoration-e.png](../assets/16/1676f02a74a5846b0fe027995adb9aaf1f801c6b98a6c790bb7fb5bfcabd3bd2.png)

Live source: [versions/epsilon/art/exports/snake-rig-v2/restoration-e.png](../../versions/epsilon/art/exports/snake-rig-v2/restoration-e.png)

### restoration-n.png

![restoration-n.png](../assets/04/0427aeb2b6173c2be5231d4164662768987adfa6cbdf1441b27dca8495d62faa.png)

Live source: [versions/epsilon/art/exports/snake-rig-v2/restoration-n.png](../../versions/epsilon/art/exports/snake-rig-v2/restoration-n.png)

### restoration-ne.png

![restoration-ne.png](../assets/84/84e5ffaf43154c89bb4730219fb7d7d0b55c52d6afbbcae1bcc85ac55c5e772e.png)

Live source: [versions/epsilon/art/exports/snake-rig-v2/restoration-ne.png](../../versions/epsilon/art/exports/snake-rig-v2/restoration-ne.png)

### restoration-nw.png

![restoration-nw.png](../assets/88/88cbdf1aafd439b0256d1b458989a262cbb4993b955631e321c05a09f423384d.png)

Live source: [versions/epsilon/art/exports/snake-rig-v2/restoration-nw.png](../../versions/epsilon/art/exports/snake-rig-v2/restoration-nw.png)

### restoration-s.png

![restoration-s.png](../assets/0a/0a61abb996301c8c3ef92d98471a7ec38bd61831cd6d06df7eb378952bb9485c.png)

Live source: [versions/epsilon/art/exports/snake-rig-v2/restoration-s.png](../../versions/epsilon/art/exports/snake-rig-v2/restoration-s.png)

### restoration-se.png

![restoration-se.png](../assets/56/56e26d2cf7d189b358fad667f93d7696dc6e6e166fb9c6f328088df10a9433f6.png)

Live source: [versions/epsilon/art/exports/snake-rig-v2/restoration-se.png](../../versions/epsilon/art/exports/snake-rig-v2/restoration-se.png)

### restoration-sw.png

![restoration-sw.png](../assets/ee/ee3b5731d6ffc033833c82ca64ba60fdd66b0cfec38d60f6675e707377257ffc.png)

Live source: [versions/epsilon/art/exports/snake-rig-v2/restoration-sw.png](../../versions/epsilon/art/exports/snake-rig-v2/restoration-sw.png)

### restoration-w.png

![restoration-w.png](../assets/e2/e26bd2861969e164aee0bbe637c524495e555a0c7100f016424f8a832a4e44cd.png)

Live source: [versions/epsilon/art/exports/snake-rig-v2/restoration-w.png](../../versions/epsilon/art/exports/snake-rig-v2/restoration-w.png)

### anticipation-v2.png

![anticipation-v2.png](../assets/1e/1e98429e6773b6dfb55d60c5f273c95d3f70587b56f5dd44c287c1cbaa214865.png)

Live source: [versions/epsilon/art/previews/round-21-snake-v2/anticipation-v2.png](../../versions/epsilon/art/previews/round-21-snake-v2/anticipation-v2.png)

### atlas-bare-directions-v2.png

![atlas-bare-directions-v2.png](../assets/42/420471066bc277b1645a72098e0318ade1ba4be4f74cb71f22a4c5ee4d5347ac.png)

Live source: [versions/epsilon/art/previews/round-21-snake-v2/atlas-bare-directions-v2.png](../../versions/epsilon/art/previews/round-21-snake-v2/atlas-bare-directions-v2.png)

### atlas-canonical-bandana-v2.png

![atlas-canonical-bandana-v2.png](../assets/82/82f37b27c6b33e411b2f1cdb30c11b36050ddcd99ac7417be0c8d2ce78467dc6.png)

Live source: [versions/epsilon/art/previews/round-21-snake-v2/atlas-canonical-bandana-v2.png](../../versions/epsilon/art/previews/round-21-snake-v2/atlas-canonical-bandana-v2.png)

### bite-v2.png

![bite-v2.png](../assets/33/337c19ac0694f8506bcca2c791dc61a525b7b9e0e5a853b1fd50625c1dfc0930.png)

Live source: [versions/epsilon/art/previews/round-21-snake-v2/bite-v2.png](../../versions/epsilon/art/previews/round-21-snake-v2/bite-v2.png) · [versions/epsilon/art/previews/round-21-snake-v2/route-0-feeding-0-v2.png](../../versions/epsilon/art/previews/round-21-snake-v2/route-0-feeding-0-v2.png)

### growth-v2.png

![growth-v2.png](../assets/cb/cb8e42b919e476019af7e3f735548a3670363460f6e3572bd23ce2af00f3fb8b.png)

Live source: [versions/epsilon/art/previews/round-21-snake-v2/growth-v2.png](../../versions/epsilon/art/previews/round-21-snake-v2/growth-v2.png)

### length-1-turn-bare-v2.png

![length-1-turn-bare-v2.png](../assets/dc/dc4043275af11697499a7652c1fda4ba811562bfc91f8d612793e5752b4a09ef.png)

Live source: [versions/epsilon/art/previews/round-21-snake-v2/length-1-turn-bare-v2.png](../../versions/epsilon/art/previews/round-21-snake-v2/length-1-turn-bare-v2.png)

### length-1-turn-v2.png

![length-1-turn-v2.png](../assets/bf/bff0eb13a359436243fa149a606d5dd43ef7e10807acf236cf8a0ecb14b7b865.png)

Live source: [versions/epsilon/art/previews/round-21-snake-v2/length-1-turn-v2.png](../../versions/epsilon/art/previews/round-21-snake-v2/length-1-turn-v2.png)

### length-2-turn-bare-v2.png

![length-2-turn-bare-v2.png](../assets/52/52e7c5b2cf41188d4dd7d5f1d7f7d8261909a11895078476d52a57659481efbb.png)

Live source: [versions/epsilon/art/previews/round-21-snake-v2/length-2-turn-bare-v2.png](../../versions/epsilon/art/previews/round-21-snake-v2/length-2-turn-bare-v2.png)

### length-2-turn-v2.png

![length-2-turn-v2.png](../assets/20/200c0399c5d58c4c57f93185bfb071084445e500447d4d99c407ca52918fbace.png)

Live source: [versions/epsilon/art/previews/round-21-snake-v2/length-2-turn-v2.png](../../versions/epsilon/art/previews/round-21-snake-v2/length-2-turn-v2.png)

### length-3-turn-bare-v2.png

![length-3-turn-bare-v2.png](../assets/d6/d6bebba79e7bd702b3c8694f343b46e74815ecc0141eb8676cfb5d303dc74b2d.png)

Live source: [versions/epsilon/art/previews/round-21-snake-v2/length-3-turn-bare-v2.png](../../versions/epsilon/art/previews/round-21-snake-v2/length-3-turn-bare-v2.png)

### length-3-turn-v2.png

![length-3-turn-v2.png](../assets/6f/6fea995c32ed3efdb18bd60f63921fb4f91520f06ff79b4a241848a3705eb53d.png)

Live source: [versions/epsilon/art/previews/round-21-snake-v2/length-3-turn-v2.png](../../versions/epsilon/art/previews/round-21-snake-v2/length-3-turn-v2.png)

### length-6-turn-bare-v2.png

![length-6-turn-bare-v2.png](../assets/87/87a6e6aebb39cc2f1ecf1f9500dc1a49a17d102eb7eaf823972539e3cf8c0aae.png)

Live source: [versions/epsilon/art/previews/round-21-snake-v2/length-6-turn-bare-v2.png](../../versions/epsilon/art/previews/round-21-snake-v2/length-6-turn-bare-v2.png)

### length-6-turn-v2.png

![length-6-turn-v2.png](../assets/d9/d9c86653721bc0505fb46b9250edae68b758a53c84e3248c588b7bdfc49ca4a9.png)

Live source: [versions/epsilon/art/previews/round-21-snake-v2/length-6-turn-v2.png](../../versions/epsilon/art/previews/round-21-snake-v2/length-6-turn-v2.png)

### neck-growth-early-bare-v2.png

![neck-growth-early-bare-v2.png](../assets/59/596ca59b39506a7da4a93b957cf420f8f3ec3b5b51f85f9449b3cd2b69b1ccad.png)

Live source: [versions/epsilon/art/previews/round-21-snake-v2/neck-growth-early-bare-v2.png](../../versions/epsilon/art/previews/round-21-snake-v2/neck-growth-early-bare-v2.png)

### neck-growth-late-bare-v2.png

![neck-growth-late-bare-v2.png](../assets/a8/a8b9e618b69156fc94584554565af8b61e137278c578cdff21a376a2f9e73970.png)

Live source: [versions/epsilon/art/previews/round-21-snake-v2/neck-growth-late-bare-v2.png](../../versions/epsilon/art/previews/round-21-snake-v2/neck-growth-late-bare-v2.png)

### recovery-v2.png

![recovery-v2.png](../assets/34/345254cd03a19cb2e06c3da15a9caa2a38e40bbca6a5226942350fd206fb1f82.png)

Live source: [versions/epsilon/art/previews/round-21-snake-v2/recovery-v2.png](../../versions/epsilon/art/previews/round-21-snake-v2/recovery-v2.png)

### route-0-feeding-1-v2.png

![route-0-feeding-1-v2.png](../assets/a7/a7157e1740351a2cce5ab6c7f3d7bc7ecb86e00598df35e5857c031dc65824db.png)

Live source: [versions/epsilon/art/previews/round-21-snake-v2/route-0-feeding-1-v2.png](../../versions/epsilon/art/previews/round-21-snake-v2/route-0-feeding-1-v2.png)

### route-0-feeding-2-v2.png

![route-0-feeding-2-v2.png](../assets/ad/ad49afc4e53030d3f894bff3b24d18c29b3e1877a22197e48e68db99879c7e9f.png)

Live source: [versions/epsilon/art/previews/round-21-snake-v2/route-0-feeding-2-v2.png](../../versions/epsilon/art/previews/round-21-snake-v2/route-0-feeding-2-v2.png)

### route-0-feeding-3-v2.png

![route-0-feeding-3-v2.png](../assets/d9/d9ef5d054acb35328df5f672f6a61da52acc0297181e38e7cdc6fed64ef174cd.png)

Live source: [versions/epsilon/art/previews/round-21-snake-v2/route-0-feeding-3-v2.png](../../versions/epsilon/art/previews/round-21-snake-v2/route-0-feeding-3-v2.png)

### route-0-turn-0-bare-v2.png

![route-0-turn-0-bare-v2.png](../assets/18/1825a0ee34c2cf0b89e91de0b8b25c6cc703ef111fd9abb304fab70fd4541714.png)

Live source: [versions/epsilon/art/previews/round-21-snake-v2/route-0-turn-0-bare-v2.png](../../versions/epsilon/art/previews/round-21-snake-v2/route-0-turn-0-bare-v2.png)

### route-0-turn-0-v2.png

![route-0-turn-0-v2.png](../assets/43/43475008d3357afc8dc16e2c671df660ae6bf09b08f230da94b2aae2d3d603ff.png)

Live source: [versions/epsilon/art/previews/round-21-snake-v2/route-0-turn-0-v2.png](../../versions/epsilon/art/previews/round-21-snake-v2/route-0-turn-0-v2.png)

### route-0-turn-1-bare-v2.png

![route-0-turn-1-bare-v2.png](../assets/4c/4c0068fcc134e2dd1ab77ffc497f22a62c117c559d5924eec78e7fc1323db2f3.png)

Live source: [versions/epsilon/art/previews/round-21-snake-v2/route-0-turn-1-bare-v2.png](../../versions/epsilon/art/previews/round-21-snake-v2/route-0-turn-1-bare-v2.png)

### route-0-turn-1-v2.png

![route-0-turn-1-v2.png](../assets/8e/8e2abaad87c57f6a4cc2be4e5f11a070a2e0895c837c5bf4e838933d6c106a90.png)

Live source: [versions/epsilon/art/previews/round-21-snake-v2/route-0-turn-1-v2.png](../../versions/epsilon/art/previews/round-21-snake-v2/route-0-turn-1-v2.png)

### route-0-turn-2-bare-v2.png

![route-0-turn-2-bare-v2.png](../assets/c8/c83650b820a511be63e99aed72b9eb6786f7ca6e20e905642bbacf213120e5f6.png)

Live source: [versions/epsilon/art/previews/round-21-snake-v2/route-0-turn-2-bare-v2.png](../../versions/epsilon/art/previews/round-21-snake-v2/route-0-turn-2-bare-v2.png)

### route-0-turn-2-v2.png

![route-0-turn-2-v2.png](../assets/5e/5ef66efe7a15642f372a498343025885a36579849632d54f86413cf6aaefcc88.png)

Live source: [versions/epsilon/art/previews/round-21-snake-v2/route-0-turn-2-v2.png](../../versions/epsilon/art/previews/round-21-snake-v2/route-0-turn-2-v2.png)

### route-0-turn-3-bare-v2.png

![route-0-turn-3-bare-v2.png](../assets/73/737b5c137078432ad4f63f702ac3606deefa04c2f044d61ab1904b6c6667a179.png)

Live source: [versions/epsilon/art/previews/round-21-snake-v2/route-0-turn-3-bare-v2.png](../../versions/epsilon/art/previews/round-21-snake-v2/route-0-turn-3-bare-v2.png)

### route-0-turn-3-v2.png

![route-0-turn-3-v2.png](../assets/16/16a3eb87aa10391f78e9208c74716fbe406fe52aaaafb1c22205b1968199965f.png)

Live source: [versions/epsilon/art/previews/round-21-snake-v2/route-0-turn-3-v2.png](../../versions/epsilon/art/previews/round-21-snake-v2/route-0-turn-3-v2.png)

### route-1-feeding-0-v2.png

![route-1-feeding-0-v2.png](../assets/88/882abf71eaea593f597398b8a5a162adca1b89f39d0a85e1846ccedcb8e4c2ab.png)

Live source: [versions/epsilon/art/previews/round-21-snake-v2/route-1-feeding-0-v2.png](../../versions/epsilon/art/previews/round-21-snake-v2/route-1-feeding-0-v2.png)

### route-1-feeding-1-v2.png

![route-1-feeding-1-v2.png](../assets/55/55422072ceed712fa4a2ebf5930e2d5f0d4a2a9eff91ec4fe395d974905de23d.png)

Live source: [versions/epsilon/art/previews/round-21-snake-v2/route-1-feeding-1-v2.png](../../versions/epsilon/art/previews/round-21-snake-v2/route-1-feeding-1-v2.png)

### route-1-feeding-2-v2.png

![route-1-feeding-2-v2.png](../assets/bf/bf4b1d96b581c35039929968001c800c044f761e6492a465267f160527021033.png)

Live source: [versions/epsilon/art/previews/round-21-snake-v2/route-1-feeding-2-v2.png](../../versions/epsilon/art/previews/round-21-snake-v2/route-1-feeding-2-v2.png)

### route-1-feeding-3-v2.png

![route-1-feeding-3-v2.png](../assets/19/19e9b7cfd0b007a0b3854bfc74eb5c825cbed07c1ffb1d3c115aba50f4470de7.png)

Live source: [versions/epsilon/art/previews/round-21-snake-v2/route-1-feeding-3-v2.png](../../versions/epsilon/art/previews/round-21-snake-v2/route-1-feeding-3-v2.png)

### route-1-turn-0-bare-v2.png

![route-1-turn-0-bare-v2.png](../assets/31/31eb76234d1c22969c61dcf72d16c8e12a6ddf46ee3b07802b52bc16d65ca0b8.png)

Live source: [versions/epsilon/art/previews/round-21-snake-v2/route-1-turn-0-bare-v2.png](../../versions/epsilon/art/previews/round-21-snake-v2/route-1-turn-0-bare-v2.png)

### route-1-turn-0-v2.png

![route-1-turn-0-v2.png](../assets/29/29fd075f30f039445874eb7a0eb0874a0ecd778b81ebd5429d8a6962dfb20e18.png)

Live source: [versions/epsilon/art/previews/round-21-snake-v2/route-1-turn-0-v2.png](../../versions/epsilon/art/previews/round-21-snake-v2/route-1-turn-0-v2.png)

### route-1-turn-1-bare-v2.png

![route-1-turn-1-bare-v2.png](../assets/59/592ee01d0e61d2d956d9bc7af190447156db8f03aba4c31dd7de6a61c65351fa.png)

Live source: [versions/epsilon/art/previews/round-21-snake-v2/route-1-turn-1-bare-v2.png](../../versions/epsilon/art/previews/round-21-snake-v2/route-1-turn-1-bare-v2.png)

### route-1-turn-1-v2.png

![route-1-turn-1-v2.png](../assets/95/95d708a21e7fb87bb117534f1856566a4d1413ca2f24dbcfb971da51c987b96e.png)

Live source: [versions/epsilon/art/previews/round-21-snake-v2/route-1-turn-1-v2.png](../../versions/epsilon/art/previews/round-21-snake-v2/route-1-turn-1-v2.png)

### route-1-turn-2-bare-v2.png

![route-1-turn-2-bare-v2.png](../assets/45/45397ffab16310da411813b381b6178eb79b8f6f9b8ec1d9613099f21e494bdc.png)

Live source: [versions/epsilon/art/previews/round-21-snake-v2/route-1-turn-2-bare-v2.png](../../versions/epsilon/art/previews/round-21-snake-v2/route-1-turn-2-bare-v2.png)

### route-1-turn-2-v2.png

![route-1-turn-2-v2.png](../assets/9d/9d677f6c7f84e4b1082ce8e6333c2fa7988ab8b237962af8aa5d0c2081c21e85.png)

Live source: [versions/epsilon/art/previews/round-21-snake-v2/route-1-turn-2-v2.png](../../versions/epsilon/art/previews/round-21-snake-v2/route-1-turn-2-v2.png)

### route-1-turn-3-bare-v2.png

![route-1-turn-3-bare-v2.png](../assets/78/7896aaaac46bfffcbedff6eceaa6a75fdd33beb44319475cbeda727fb83dcbff.png)

Live source: [versions/epsilon/art/previews/round-21-snake-v2/route-1-turn-3-bare-v2.png](../../versions/epsilon/art/previews/round-21-snake-v2/route-1-turn-3-bare-v2.png)

### route-1-turn-3-v2.png

![route-1-turn-3-v2.png](../assets/99/99a8e56d76d700d27c340b9b576b9391e70bb0c9d0fc50a251414a63550816fe.png)

Live source: [versions/epsilon/art/previews/round-21-snake-v2/route-1-turn-3-v2.png](../../versions/epsilon/art/previews/round-21-snake-v2/route-1-turn-3-v2.png)

### skin-cloth-comparison-v2.proof.png

![skin-cloth-comparison-v2.proof.png](../assets/9d/9dd47651c0a8d214acac173136bde5273123714a4f05be5a8b4cf467256e47bc.png)

Live source: [versions/epsilon/art/previews/round-21-snake-v2/skin-cloth-comparison-v2.proof.png](../../versions/epsilon/art/previews/round-21-snake-v2/skin-cloth-comparison-v2.proof.png)

### snake-motion-v2.proof.png

![snake-motion-v2.proof.png](../assets/21/21eda6a31f764e67aea2edc7cbee2ab3b486eebace32ec83451d2c0f3bf06019.png)

Live source: [versions/epsilon/art/previews/round-21-snake-v2/snake-motion-v2.proof.png](../../versions/epsilon/art/previews/round-21-snake-v2/snake-motion-v2.proof.png)

### start-bare-v2.png

![start-bare-v2.png](../assets/1d/1d24816051093482a9e4e16b3ebd07d02760f2e60a0eb6fb042025fc091c5722.png)

Live source: [versions/epsilon/art/previews/round-21-snake-v2/start-bare-v2.png](../../versions/epsilon/art/previews/round-21-snake-v2/start-bare-v2.png)

### start-v2.png

![start-v2.png](../assets/d5/d5a9d2ee03d07363f914117df27b8cb18811fa4db368791683b522962f413ece.png)

Live source: [versions/epsilon/art/previews/round-21-snake-v2/start-v2.png](../../versions/epsilon/art/previews/round-21-snake-v2/start-v2.png)

### stopped-early-v2.png

![stopped-early-v2.png](../assets/56/568348578bc523901874797b6e68caae670d95ae4b8f37ae9ce4cf55a9598673.png)

Live source: [versions/epsilon/art/previews/round-21-snake-v2/stopped-early-v2.png](../../versions/epsilon/art/previews/round-21-snake-v2/stopped-early-v2.png) · [versions/epsilon/art/previews/round-21-snake-v2/stopped-late-v2.png](../../versions/epsilon/art/previews/round-21-snake-v2/stopped-late-v2.png)

### bare-neck-v2.png

![bare-neck-v2.png](../assets/71/7189bd0f33809f506865fed4d16e415d5d86197842c884f5f825fd677f634bd2.png)

Live source: [versions/epsilon/art/source/round-21-snake-v2/bare-neck-v2.png](../../versions/epsilon/art/source/round-21-snake-v2/bare-neck-v2.png)

## Sources, prompts and reports

- [ART-DIRECTION.md](../assets/4f/4f403a5c17d8d679e58d861c155e03eb221efd599c3a25ef76ab591a5daf7d15.md.txt) — [versions/epsilon/ART-DIRECTION.md](../../versions/epsilon/ART-DIRECTION.md)
- [COORDINATION.md](../assets/4a/4ac8a5910d892ed34151ac69058b4301d764c602b55f3c8e3ed1bf727a0923ad.md.txt) — [versions/epsilon/COORDINATION.md](../../versions/epsilon/COORDINATION.md)
- [PLAN.md](../assets/31/310123f891675c49000c207336aa7585f8fcda74d16055b41a4141802e30b2e7.md.txt) — [versions/epsilon/PLAN.md](../../versions/epsilon/PLAN.md)
- [PRODUCTION.md](../assets/7e/7ed06a51536ce2a9329212785c2ee736aa33310ac9005b52e4828406a5c236db.md.txt) — [versions/epsilon/PRODUCTION.md](../../versions/epsilon/PRODUCTION.md)
- [README.md](../assets/2c/2c07d9179d058528cd36d4a33a198957627cac04689c5a6dfe42df05cee437aa.md.txt) — [versions/epsilon/README.md](../../versions/epsilon/README.md)
- [README.md](../assets/e8/e8d51335e39e6c8208c334a559b5de7ae91acd81d76dc6344ac4c87fdd56a24d.md.txt) — [versions/epsilon/art/README.md](../../versions/epsilon/art/README.md)
- [independent-skin-cloth-v2.json](../assets/82/82ed93929a7667f4327cbadf65d2f323f4173768a5d886274e39b819030aad8a.json) — [versions/epsilon/art/exports/engine-validation/snake-v2/independent-skin-cloth-v2.json](../../versions/epsilon/art/exports/engine-validation/snake-v2/independent-skin-cloth-v2.json)
- [localization.json](../assets/41/41c250987476f2d021d416214014f0f35aba357d523158a5e8564dac64149da1.json) — [versions/epsilon/art/exports/engine-validation/snake-v2/localization.json](../../versions/epsilon/art/exports/engine-validation/snake-v2/localization.json)
- [native-capture.txt](../assets/5b/5b15b87a0b626d7a38da5bf495473f7a57b220963050c7db1dfa5c143cf49782.txt) — [versions/epsilon/art/exports/engine-validation/snake-v2/native-capture.txt](../../versions/epsilon/art/exports/engine-validation/snake-v2/native-capture.txt)
- [test_arena_motion_path.txt](../assets/60/60957d6bf0263e73db5da05055652ffcda2d038802394deed4839b00843d5a5f.txt) — [versions/epsilon/art/exports/engine-validation/snake-v2/test_arena_motion_path.txt](../../versions/epsilon/art/exports/engine-validation/snake-v2/test_arena_motion_path.txt)
- [test_arena_motion_review.txt](../assets/d1/d19c5b389df2bc7feb4af820a1e8385853f694fe42dfcf794b064307cbccebb5.txt) — [versions/epsilon/art/exports/engine-validation/snake-v2/test_arena_motion_review.txt](../../versions/epsilon/art/exports/engine-validation/snake-v2/test_arena_motion_review.txt)
- [test_arena_review.txt](../assets/f8/f8f00637afdc674c70989ba11d8c23b6bc37411099a13e71d3f5b475f4b9d956.txt) — [versions/epsilon/art/exports/engine-validation/snake-v2/test_arena_review.txt](../../versions/epsilon/art/exports/engine-validation/snake-v2/test_arena_review.txt)
- [test_arena_review_v2.txt](../assets/dc/dc0e73b9a8cd1f835ce4e5eccd3786a666167bfabda2699743eb215e990f13a8.txt) — [versions/epsilon/art/exports/engine-validation/snake-v2/test_arena_review_v2.txt](../../versions/epsilon/art/exports/engine-validation/snake-v2/test_arena_review_v2.txt)
- [test_arena_review_v3.txt](../assets/6a/6a6b907cc8164cca0da0f9b62375395ba458147ae7d7d2fe310531728358d23e.txt) — [versions/epsilon/art/exports/engine-validation/snake-v2/test_arena_review_v3.txt](../../versions/epsilon/art/exports/engine-validation/snake-v2/test_arena_review_v3.txt)
- [test_arena_review_v4.txt](../assets/ec/ec449cd0a13b44a878840c3d98fd2722c84870a55be442c3f4a69c3fa82846dd.txt) — [versions/epsilon/art/exports/engine-validation/snake-v2/test_arena_review_v4.txt](../../versions/epsilon/art/exports/engine-validation/snake-v2/test_arena_review_v4.txt)
- [test_coordinated_head.txt](../assets/d2/d23ad44ca8272360ecbf88d658ae3897b42041014a8bad2fea26608e0f168754.txt) — [versions/epsilon/art/exports/engine-validation/snake-v2/test_coordinated_head.txt](../../versions/epsilon/art/exports/engine-validation/snake-v2/test_coordinated_head.txt)
- [test_coordination.txt](../assets/94/94b9234179edbdad7ca4406e1efa185c9b7a34e1f754fa46da99354cbd084000.txt) — [versions/epsilon/art/exports/engine-validation/snake-v2/test_coordination.txt](../../versions/epsilon/art/exports/engine-validation/snake-v2/test_coordination.txt)
- [test_directional_review.txt](../assets/d8/d8ca8cbcdd8745c5ac335e092e7c28ab1b6ba8e896ccd99956e2a965fa822f44.txt) — [versions/epsilon/art/exports/engine-validation/snake-v2/test_directional_review.txt](../../versions/epsilon/art/exports/engine-validation/snake-v2/test_directional_review.txt)
- [test_food_library.txt](../assets/54/54da95ba7c24683773ad87cd81e1c5a42d76a85f24ebed27747ce56c15dcf6a7.txt) — [versions/epsilon/art/exports/engine-validation/snake-v2/test_food_library.txt](../../versions/epsilon/art/exports/engine-validation/snake-v2/test_food_library.txt)
- [test_reference_scene.txt](../assets/54/544f6ee87ac3206c7eb8b94c7dda7af03d14476c3c5811616d21e8432c07062b.txt) — [versions/epsilon/art/exports/engine-validation/snake-v2/test_reference_scene.txt](../../versions/epsilon/art/exports/engine-validation/snake-v2/test_reference_scene.txt)
- [test_snake_motion_path.txt](../assets/29/2952a9381edf10c31d93b1149d6359c6539bd81948af46d830cac6010bdf1eb7.txt) — [versions/epsilon/art/exports/engine-validation/snake-v2/test_snake_motion_path.txt](../../versions/epsilon/art/exports/engine-validation/snake-v2/test_snake_motion_path.txt)
- [test_snake_rig.txt](../assets/03/03b45db839c9888a4101ed891a1893a7870f8ebbe3a03260d5550a723ecf64bf.txt) — [versions/epsilon/art/exports/engine-validation/snake-v2/test_snake_rig.txt](../../versions/epsilon/art/exports/engine-validation/snake-v2/test_snake_rig.txt)
- [test_snake_skin_cloth.txt](../assets/11/113d69256db9ef63d9fa0946c26605eb600361b0dbf6a4c4f3af40660bdc0e9d.txt) — [versions/epsilon/art/exports/engine-validation/snake-v2/test_snake_skin_cloth.txt](../../versions/epsilon/art/exports/engine-validation/snake-v2/test_snake_skin_cloth.txt)
- [test_sprite_lab.txt](../assets/84/8460411cad05f07c3a1a8e668c1b7d1572cd7c82dd0232482f1fd81f056a4b96.txt) — [versions/epsilon/art/exports/engine-validation/snake-v2/test_sprite_lab.txt](../../versions/epsilon/art/exports/engine-validation/snake-v2/test_sprite_lab.txt)
- [test_web_review.txt](../assets/db/dbc6cf5f5fca4fab165c6a5e5f9118a7cf9531835188869471e648a8a3ad9428.txt) — [versions/epsilon/art/exports/engine-validation/snake-v2/test_web_review.txt](../../versions/epsilon/art/exports/engine-validation/snake-v2/test_web_review.txt)
- [manifest.json](../assets/ad/ad5f155eb6571fb0d14bf2bcf641ee189de6e17d6609bd9c127f3818d99a94eb.json) — [versions/epsilon/art/exports/snake-rig-v2/manifest.json](../../versions/epsilon/art/exports/snake-rig-v2/manifest.json)
- [validation.json](../assets/54/5467ca204d9567e865487fcdc1fd750231a5bfb4e4ac3221ba5bfed9e59dacdc.json) — [versions/epsilon/art/exports/snake-rig-v2/validation.json](../../versions/epsilon/art/exports/snake-rig-v2/validation.json) · [versions/epsilon/art/source/round-21-snake-v2/packing-v2.json](../../versions/epsilon/art/source/round-21-snake-v2/packing-v2.json)
- [README.md](../assets/7f/7f09cb6f1822e4201bf5ff6f138d7a84bfd7cc78c69a0972cc9362f3b00ae8ec.md.txt) — [versions/epsilon/art/previews/round-21-snake-v2/README.md](../../versions/epsilon/art/previews/round-21-snake-v2/README.md)
- [native-checks-v2.json](../assets/08/0809112199f2e5bbc8bbcff1db2cecc257536d63c78037cb2c9eafa298e38e7b.json) — [versions/epsilon/art/previews/round-21-snake-v2/native-checks-v2.json](../../versions/epsilon/art/previews/round-21-snake-v2/native-checks-v2.json)
- [skin-cloth-comparison-v2.json](../assets/b5/b5a6bd4b14c2aee190769f8bf09de55ebb6ff90ea62a701bdd66c553b76b898d.json) — [versions/epsilon/art/previews/round-21-snake-v2/skin-cloth-comparison-v2.json](../../versions/epsilon/art/previews/round-21-snake-v2/skin-cloth-comparison-v2.json)
- [snake-motion-v2.json](../assets/60/6080b6a5330b7b9bd587fbcc80649e104ede86b0981c4aa724813d1d1af6da81.json) — [versions/epsilon/art/previews/round-21-snake-v2/snake-motion-v2.json](../../versions/epsilon/art/previews/round-21-snake-v2/snake-motion-v2.json)
- [bare-neck-v2.prompt.txt](../assets/61/6161dd5ccf01f682cac4ff25d4433bb5739de023e49767a7efe1f02543da0384.txt) — [versions/epsilon/art/source/round-21-snake-v2/bare-neck-v2.prompt.txt](../../versions/epsilon/art/source/round-21-snake-v2/bare-neck-v2.prompt.txt)
- [fr.po](../assets/69/69ade72e98f1f112241defc62d3473724f78d7b6355d6b2b8f29cc96777127f7.po) — [versions/epsilon/localization/fr.po](../../versions/epsilon/localization/fr.po)
- [snake_neck.gdshader](../assets/c7/c783d1bf8ac5a6440c36cf5d886f17d286f07c402ab21377eb99baa07ac4f5fe.gdshader) — [versions/epsilon/presentation/snake_neck.gdshader](../../versions/epsilon/presentation/snake_neck.gdshader)
- [snake_review.gd](../assets/29/298818a3f31be02f02619465409d7876ff22dd1876ee1d6e4a6431f41f7e8c6a.gd) — [versions/epsilon/presentation/snake_review.gd](../../versions/epsilon/presentation/snake_review.gd)
- [snake_rig.gd](../assets/77/77cbeec483a8b807d3958cef9a47ab826a9c365077908571ec339c26eb305b22.gd) — [versions/epsilon/presentation/snake_rig.gd](../../versions/epsilon/presentation/snake_rig.gd)
- [snake_skin.gdshader](../assets/f4/f49ec86b58f2ad09866387a33816517eea2ddf7a52c07af8b7ed9fb32f02743e.gdshader) — [versions/epsilon/presentation/snake_skin.gdshader](../../versions/epsilon/presentation/snake_skin.gdshader)
- [snake_skin_palette.gdshaderinc](../assets/9c/9c03161ce78ea7a74f8f665e158af950ee66d2d5f9f378ddbd1431c5356af76a.gdshaderinc) — [versions/epsilon/presentation/snake_skin_palette.gdshaderinc](../../versions/epsilon/presentation/snake_skin_palette.gdshaderinc)
- [capture_snake_skin_cloth.gd](../assets/c5/c51984ef9e95b2e1896ade7a783e15b111c64cc8f340d664ddb847168792e205.gd) — [versions/epsilon/tests/capture_snake_skin_cloth.gd](../../versions/epsilon/tests/capture_snake_skin_cloth.gd)
- [test_snake_rig.gd](../assets/1a/1a63791c2634268cb76f1dd970cc16579cdbbd8a9a0aafa86c270a3a2c3d7ea8.gd) — [versions/epsilon/tests/test_snake_rig.gd](../../versions/epsilon/tests/test_snake_rig.gd)
- [test_snake_skin_cloth.gd](../assets/ce/cebbb8333c63f80e84d2d97064d90e157f3ab5d14edf72dcfb252b9b88ecdfab.gd) — [versions/epsilon/tests/test_snake_skin_cloth.gd](../../versions/epsilon/tests/test_snake_skin_cloth.gd)
- [check_godot.sh](../assets/fc/fc53db453f62d3b4121efe65722e07d7512eea69ee096e17a10c55367d393e30.sh) — [versions/epsilon/tools/check_godot.sh](../../versions/epsilon/tools/check_godot.sh)
- [pack_snake_v2.swift](../assets/02/0206d990b9082e69a81cdb59cc601d0e98fbc9583006a904423a662ba1f63124.swift) — [versions/epsilon/tools/pack_snake_v2.swift](../../versions/epsilon/tools/pack_snake_v2.swift)

## Related documentation

- [Matched video and native evidence](../../versions/epsilon/art/previews/round-21-snake-v2/README.md)
- [Current coordination contract](../../versions/epsilon/COORDINATION.md)
- [Previous directional rig](r21-01-directional-snake-feeding-v1.md)

## Archive record

137 source files, 133 distinct file contents. [Entry metadata](../entries/r21-02-snake-cloth-skin-v2.json) · [Snapshot hashes and provenance](../index.json)
