# Snake v14: author the bandana with the head and repair the bare throat join

[Main changelog](../../CHANGELOG.md) · [History guide](../README.md) · [Previous change](r21-14-snake-bandana-head-lock-v13.md) · [Next change](r21-16-snake-neck-shoulder-v15.md)

Split 32 assembled head/neck/bandana masters into registered layers, select clear authored frames, and fit the belly light into the throat.

Status: review pending. Change date: 2026-11-29.

Files first archived on 2026-11-29. This page displays immutable snapshots; source links open working files.

## What changed

Alexandre rejected v13 and supplied examples of fabric crossing the skull, poor neck wrapping, a pale patch beneath the bare rear skull and misaligned belly/throat light. V13 is now marked rejected; its frozen snapshots remain unchanged. Passing numeric attachment checks had not established a good-looking garment.

The built-in ImageGen tool dressed a registered sheet of all 32 head-and-short-neck poses as assembled paintings. The exact prompt, input templates, original generated output and supplied feedback screenshots are retained. Because generation changed the heads' scale slightly, the exporter registers each assembled source head to its original head canvas before extracting the coral fabric, dark outline and gold embroidery. The original head pixels are retained. Raw canonical masters are reconstructed from those original heads and the extracted cloth; visual fit after calibration remains a separate review.

Every cloth pose shares the matching head ID, 160 x 160 canvas, pivot and transform. The independent collar geometry, socket offsets, width fitting, rim deformation and sway are removed. The renderer selects one authored directional frame while socket/muzzle geometry and residual rotation stay continuous. A retained alpha-crossfade trial made intermediate painted heads muddy; artwork blending is disabled in the final review. The shader still assembles skin and fabric per pose before its optional neighboring blend, with native GPU checks for source order, partial alpha and cloth color protection.

The body ribbon remains the exposed neck, retaining its longitudinal UV phase and alpha silhouette. A local dorsal projection removes the pale rear U without changing the established projection elsewhere on the body. A local transverse profile remap broadens the existing belly band toward the throat. Native East body cream spans y66-77 versus throat y64-77: the lower edge matches exactly and centers differ by 1 px. West spans y70-75 versus y68-73: boundaries and centers differ by 2 px. The strict check requires both boundaries and center within 2 px, so the remaining difference is explicit rather than presented as a perfect join.

All 17 Godot suites pass, including 1,944 shared-pose states, 752 view boundaries, 408 garment visibility states, 183 joins, 819,200 reconstructed RGBA pixels within one byte, 1,081 rig states and 2,018 exact approved East pixels. Five native GPU composition cases pass. Final native captures cover 64 authored/midpoint headings and 123 curved, feeding and short-body states; every state has visible cloth and a bare skull/body overlap, with zero changes across 128,873 protected face/muzzle samples. A separate bare-neck capture covers 32 headings.

Native direction and curved-path sheets, the decoded movie proof and representative final replay frames were inspected. The final replay records both turn orders with feeding, growth and the stopped hold. Directional frame transitions remain discrete, cloth has no secondary sway, and visual approval, live steering/collision integration, packaged Web and phone acceptance remain open. Temporary PNG movie frames are encoding intermediates; native sheets, both encoded replays, decoded proofs and reports are retained. The earlier extraction, shader and crossfade trials are preserved separately. A mistaken capture into the old v11 working folder was copied into this revision's early-native files and the old working files were restored byte-for-byte from their pre-task archived hashes.

Independent workers reviewed and implemented distinct runtime/test and bare-neck shader lots; the coordinator integrated them, reviewed native evidence, ran the full suite, updated design guides and owns this history entry. No commit, push or deployment was requested or performed.

## Verification

All 17 Godot suites, 187 final native combined poses, 32 bare-neck headings, five native GPU compositor cases and 27 history/factory tooling tests passed. Final and rejected-trial H.264 replays each contain 876 frames at 640 x 320, 24 fps and 36.5 seconds, with duration/dimensions/decoded proof verified. Original approved East pixels remain exact. Native profile cream boundaries and center are within 2 px; this is not perfect all-pose alignment or artistic approval. Directional artwork changes discretely without crossfade or secondary cloth sway. Native checks ran on macOS Godot 4.6.3 outside the restricted sandbox at the approved 48 px cell scale. History build and the scoped factory gate passed; live steering, packaged Web and real-phone validation remain open.

```sh
epsilon/tools/godot.sh --path epsilon --script res://tools/prepare_bandana_master.gd --audio-driver Dummy
epsilon/tools/godot.sh --headless --path epsilon --script res://tools/pack_bandana_master.gd
SINAPS_CHECK_REPORT_DIR=epsilon/art/previews/round-33-bandana-master/engine-checks epsilon/tools/check_godot.sh > /tmp/sinaps-bandana-master-final-suite-v14.txt 2>&1
epsilon/tools/godot.sh --path epsilon --script res://tests/capture_bandana_master_blend.gd --audio-driver Dummy
SINAPS_NECK_CAPTURE_REVISION=verified-v14 epsilon/tools/godot.sh --path epsilon --script res://tests/capture_bandana_master_neck.gd --audio-driver Dummy
epsilon/tools/godot.sh --path epsilon --script res://tests/capture_bandana_master.gd --audio-driver Dummy -- --record
SWIFT_MODULECACHE_PATH=/tmp/sinaps-bandana-swift-cache swift -module-cache-path /tmp/sinaps-bandana-swift-cache epsilon/tools/encode_coordination_video.swift /tmp/sinaps-bandana-master-v14 epsilon/art/previews/round-33-bandana-master/bandana-turns-v14.mp4 24
python3 -m unittest discover -s history/tools -p 'test_*.py' > epsilon/art/previews/round-33-bandana-master/history-tool-tests.txt 2>&1
python3 -m unittest discover -s tools -p 'test_*.py' > epsilon/art/previews/round-33-bandana-master/factory-tool-tests.txt 2>&1
python3 history/tools/history.py build
python3 tools/factory.py verify --session bandana-shared-master-v14
```

## Videos

### bandana-turns-v14.mp4

<video controls preload="metadata" src="../assets/b1/b114fdf841c070a5a72cb129c1cad7435ea263cd227fd71caf370dbf0172d235.mp4" poster="../assets/a7/a72f66225793441210ccc96ef0079c8cd2dec7283d120eb8b3f00e74df2f0edc.png"></video>

[Open video](../assets/b1/b114fdf841c070a5a72cb129c1cad7435ea263cd227fd71caf370dbf0172d235.mp4)

Live source: [versions/epsilon/art/previews/round-33-bandana-master/bandana-turns-v14.mp4](../../versions/epsilon/art/previews/round-33-bandana-master/bandana-turns-v14.mp4)

### bandana-blended-trial-v14.mp4

<video controls preload="metadata" src="../assets/53/53b6a4d1b7808e9a911bef07cd2d57955c2ff373c9478d2476986a65bb144b90.mp4" poster="../assets/a7/a72f66225793441210ccc96ef0079c8cd2dec7283d120eb8b3f00e74df2f0edc.png"></video>

[Open video](../assets/53/53b6a4d1b7808e9a911bef07cd2d57955c2ff373c9478d2476986a65bb144b90.mp4)

Live source: [versions/epsilon/art/previews/round-33-bandana-master/trial-blended/bandana-blended-trial-v14.mp4](../../versions/epsilon/art/previews/round-33-bandana-master/trial-blended/bandana-blended-trial-v14.mp4)

## Images and artwork

### cloth-e.png

![cloth-e.png](../assets/a2/a26d7b32642c5a5b154352ee68adc29b6911d3e306fa596bd1d2d47ef2e769b1.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v14/cloth-e.png](../../versions/epsilon/art/exports/snake-bandana-v14/cloth-e.png)

### cloth-view-030.png

![cloth-view-030.png](../assets/11/110c8cc52fb40656658f88debe866ac7b672e57aa94a525b9e8afe2882960092.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v14/cloth-view-030.png](../../versions/epsilon/art/exports/snake-bandana-v14/cloth-view-030.png)

### cloth-view-060.png

![cloth-view-060.png](../assets/89/892ff26b1c17e5b3c6c35b526483e42f11d3fc436a2bad0bc1007d7e8100a51a.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v14/cloth-view-060.png](../../versions/epsilon/art/exports/snake-bandana-v14/cloth-view-060.png)

### cloth-view-090.png

![cloth-view-090.png](../assets/54/54b1a5839406f03875bf979165e000c8150905207793982f642cde13c8030d64.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v14/cloth-view-090.png](../../versions/epsilon/art/exports/snake-bandana-v14/cloth-view-090.png)

### cloth-view-105.png

![cloth-view-105.png](../assets/64/64b3ad53eab08b88af57f4dc3d98212a653115de8e6ad882c1b8c7a7cc6fc1b3.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v14/cloth-view-105.png](../../versions/epsilon/art/exports/snake-bandana-v14/cloth-view-105.png)

### cloth-view-120.png

![cloth-view-120.png](../assets/00/001afdabd357b9c360efef352e06da8b8df6688697df3dd57948d619cb92091c.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v14/cloth-view-120.png](../../versions/epsilon/art/exports/snake-bandana-v14/cloth-view-120.png)

### cloth-view-135.png

![cloth-view-135.png](../assets/be/be3729059bf591d2af807ceaf82fe1307bf5bd04ca390afe66dc7727b6e0dac2.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v14/cloth-view-135.png](../../versions/epsilon/art/exports/snake-bandana-v14/cloth-view-135.png)

### cloth-view-150.png

![cloth-view-150.png](../assets/b5/b5c9509126c2e0c30d236a539a244cf9bc2071f8e3f4288bfff794fce8f2130b.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v14/cloth-view-150.png](../../versions/epsilon/art/exports/snake-bandana-v14/cloth-view-150.png)

### cloth-view-180.png

![cloth-view-180.png](../assets/86/86850f63b36fd0dbffc978ad82469c17a2bf36def98e6f18011ce9343c6c4aca.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v14/cloth-view-180.png](../../versions/epsilon/art/exports/snake-bandana-v14/cloth-view-180.png)

### cloth-view-195.png

![cloth-view-195.png](../assets/d4/d4d4b2a6be2fbc2985651342dfbaedd458ed1338a1e86331ec46026a4977346e.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v14/cloth-view-195.png](../../versions/epsilon/art/exports/snake-bandana-v14/cloth-view-195.png)

### cloth-view-210.png

![cloth-view-210.png](../assets/f8/f8100997d96e79f0db679ca9a5bbb640bdfe37fc816b64c00ae33a6dd93a2860.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v14/cloth-view-210.png](../../versions/epsilon/art/exports/snake-bandana-v14/cloth-view-210.png)

### cloth-view-240.png

![cloth-view-240.png](../assets/c0/c017ae18f7306b66f56e5b45b8614a40f0170d79af0e297a1c33b3eeed3158b2.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v14/cloth-view-240.png](../../versions/epsilon/art/exports/snake-bandana-v14/cloth-view-240.png)

### cloth-view-255.png

![cloth-view-255.png](../assets/71/71c7b1d9c106106f488c95b6ed6c02452e612260c9be8e413c4dc7ac12f8da62.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v14/cloth-view-255.png](../../versions/epsilon/art/exports/snake-bandana-v14/cloth-view-255.png)

### cloth-view-270.png

![cloth-view-270.png](../assets/69/6937e2582ad59c95ef3b7a0f3b5c87f3814e5cd90ec9e7a49fe50aa5efc31742.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v14/cloth-view-270.png](../../versions/epsilon/art/exports/snake-bandana-v14/cloth-view-270.png)

### cloth-view-300.png

![cloth-view-300.png](../assets/d6/d64a21b307b2a474e198d5b4f596547d1fff7edad60ff3eee862c32e3f73f3b6.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v14/cloth-view-300.png](../../versions/epsilon/art/exports/snake-bandana-v14/cloth-view-300.png)

### cloth-view-330.png

![cloth-view-330.png](../assets/c3/c3c43f24ba13ea66e5d1d1c0d963bf137017c2ed31c0a20411acc5c92b988113.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v14/cloth-view-330.png](../../versions/epsilon/art/exports/snake-bandana-v14/cloth-view-330.png)

### cloth-view-360.png

![cloth-view-360.png](../assets/6f/6f198cbea7079927f4937281706c305af718a1669844c1383e77a2024c643463.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v14/cloth-view-360.png](../../versions/epsilon/art/exports/snake-bandana-v14/cloth-view-360.png)

### cloth-view-390.png

![cloth-view-390.png](../assets/77/77f4da18348cc3abe46b532f479178d330a499b497f32207c5ebe5b396f2c449.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v14/cloth-view-390.png](../../versions/epsilon/art/exports/snake-bandana-v14/cloth-view-390.png)

### cloth-view-420.png

![cloth-view-420.png](../assets/f5/f5ff97d7957dbb6682db8c1729555b4baff92c83da00b9e7aac45bd650804815.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v14/cloth-view-420.png](../../versions/epsilon/art/exports/snake-bandana-v14/cloth-view-420.png)

### cloth-view-450.png

![cloth-view-450.png](../assets/09/09e686577a8cbaf92083fdaab9d1220a9a34ad9ecb4b152c62e8070a6922c8c0.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v14/cloth-view-450.png](../../versions/epsilon/art/exports/snake-bandana-v14/cloth-view-450.png)

### cloth-view-465.png

![cloth-view-465.png](../assets/00/006bff83039c925d6e7277333d7195c749ade58e30c1f7c095bc970a3310eeed.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v14/cloth-view-465.png](../../versions/epsilon/art/exports/snake-bandana-v14/cloth-view-465.png)

### cloth-view-480.png

![cloth-view-480.png](../assets/fa/fae55f9f348ac91baba94cbfc0e900d14e499169c0d117fbf5c2048fd26b7809.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v14/cloth-view-480.png](../../versions/epsilon/art/exports/snake-bandana-v14/cloth-view-480.png)

### cloth-view-495.png

![cloth-view-495.png](../assets/b8/b82943287e6694a13c88ee0c8fa22768db5cce9527e6106a8a74ada2ac04d412.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v14/cloth-view-495.png](../../versions/epsilon/art/exports/snake-bandana-v14/cloth-view-495.png)

### cloth-view-510.png

![cloth-view-510.png](../assets/86/86416769df45a87055e950cefe38fcb390770b7908fb30db6b1842c6b1f59628.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v14/cloth-view-510.png](../../versions/epsilon/art/exports/snake-bandana-v14/cloth-view-510.png)

### cloth-view-540.png

![cloth-view-540.png](../assets/23/23ffa61d925831ef07ecdce6fa86cfe0c45836b81e0ccda31d714cf2970e97ab.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v14/cloth-view-540.png](../../versions/epsilon/art/exports/snake-bandana-v14/cloth-view-540.png)

### cloth-view-570.png

![cloth-view-570.png](../assets/bb/bb745c6f738061290e9f17af416d0aaeaad8928977e89266ae64ab953e62e9b6.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v14/cloth-view-570.png](../../versions/epsilon/art/exports/snake-bandana-v14/cloth-view-570.png)

### cloth-view-585.png

![cloth-view-585.png](../assets/9d/9d069e10155c1936257e7b389a4dc0eab60a28092835b3936d2d3279246ff8c4.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v14/cloth-view-585.png](../../versions/epsilon/art/exports/snake-bandana-v14/cloth-view-585.png)

### cloth-view-600.png

![cloth-view-600.png](../assets/5d/5d1cf7f623de0959d2fff8c3fa62e5a81e88c99a9b6171aedff24688fd52f7cf.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v14/cloth-view-600.png](../../versions/epsilon/art/exports/snake-bandana-v14/cloth-view-600.png)

### cloth-view-615.png

![cloth-view-615.png](../assets/ff/ff916987c455891d1b5b1bcf8e99c12f8335a135900f28e01e340285bc85c88d.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v14/cloth-view-615.png](../../versions/epsilon/art/exports/snake-bandana-v14/cloth-view-615.png)

### cloth-view-630.png

![cloth-view-630.png](../assets/7f/7ff5b39023b686fd0ecc7c34f87a5b8b6b71047ff440cf8a14d5550f193f29d1.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v14/cloth-view-630.png](../../versions/epsilon/art/exports/snake-bandana-v14/cloth-view-630.png)

### cloth-view-660.png

![cloth-view-660.png](../assets/5c/5c77750b45d7bc7175f29801cb35ea17ad1170e49ae1c8ba0efe27940025e1c3.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v14/cloth-view-660.png](../../versions/epsilon/art/exports/snake-bandana-v14/cloth-view-660.png)

### cloth-view-690.png

![cloth-view-690.png](../assets/5a/5a61661a64ba04c02fe4ed35af4e2c146e63bcef38f84028cc98b7c200eff059.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v14/cloth-view-690.png](../../versions/epsilon/art/exports/snake-bandana-v14/cloth-view-690.png)

### master-e.png

![master-e.png](../assets/c3/c3cb2e8a77533dfb5e437b7c266879696ec4d8e7278d099bc000d7329849ad80.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v14/master-e.png](../../versions/epsilon/art/exports/snake-bandana-v14/master-e.png)

### master-view-030.png

![master-view-030.png](../assets/e4/e453bd62d431058bcd14a00b8ac244beb4b3248f79fa04d7023a0c12b409db29.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v14/master-view-030.png](../../versions/epsilon/art/exports/snake-bandana-v14/master-view-030.png)

### master-view-060.png

![master-view-060.png](../assets/72/722c1faadc1d617269d7887db6a9a6c24129c5e6176926b1ed93b8f1128741b1.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v14/master-view-060.png](../../versions/epsilon/art/exports/snake-bandana-v14/master-view-060.png)

### master-view-090.png

![master-view-090.png](../assets/84/8478ec879ea2b4ff1a895792af8ae015926dd2e6acb22963aab91fdf7695429e.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v14/master-view-090.png](../../versions/epsilon/art/exports/snake-bandana-v14/master-view-090.png)

### master-view-105.png

![master-view-105.png](../assets/d3/d3a1687eba7c8aadb5cdb94201fdb3c03b9a9203607277a537f7d849ed87de4c.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v14/master-view-105.png](../../versions/epsilon/art/exports/snake-bandana-v14/master-view-105.png)

### master-view-120.png

![master-view-120.png](../assets/f4/f4aba416ec41c9a0108dc8d6dd11625aa65849026601827d67e2096bde4c1d07.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v14/master-view-120.png](../../versions/epsilon/art/exports/snake-bandana-v14/master-view-120.png)

### master-view-135.png

![master-view-135.png](../assets/ae/aec18952f72ab9b31b629e154e26c0c942a1c5318cfb70adb30bfd64ad6ecca9.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v14/master-view-135.png](../../versions/epsilon/art/exports/snake-bandana-v14/master-view-135.png)

### master-view-150.png

![master-view-150.png](../assets/14/14e9f8f6e704f66b8504b85d5f3b79a9baf11445f8a418763786eb97cacfbf52.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v14/master-view-150.png](../../versions/epsilon/art/exports/snake-bandana-v14/master-view-150.png)

### master-view-180.png

![master-view-180.png](../assets/d6/d6a6fad7c1de440065db0be23a5573011220451afb284ed952726e317161c0e3.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v14/master-view-180.png](../../versions/epsilon/art/exports/snake-bandana-v14/master-view-180.png)

### master-view-195.png

![master-view-195.png](../assets/cd/cd3b4d98b9a09451e00c7c9400150d7001035bf42e674c5c51260c1dc52a9151.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v14/master-view-195.png](../../versions/epsilon/art/exports/snake-bandana-v14/master-view-195.png)

### master-view-210.png

![master-view-210.png](../assets/d4/d48968b8cb3cf9e9856ac0fad81e9db4c1393f647761b76b70569da831d6e2aa.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v14/master-view-210.png](../../versions/epsilon/art/exports/snake-bandana-v14/master-view-210.png)

### master-view-240.png

![master-view-240.png](../assets/58/58457184cf4322600ea32d9cab66d393ec122c79c534309e919fdf24f5d18737.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v14/master-view-240.png](../../versions/epsilon/art/exports/snake-bandana-v14/master-view-240.png)

### master-view-255.png

![master-view-255.png](../assets/b1/b1f4a0c26093be10cbc19fa657dff64606196086687d98e0e4ba94c970c56319.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v14/master-view-255.png](../../versions/epsilon/art/exports/snake-bandana-v14/master-view-255.png)

### master-view-270.png

![master-view-270.png](../assets/8a/8a8d67f9abb215d44f2f054ec2ffb7c29267ee701aeb4c7576f6e3a3515be451.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v14/master-view-270.png](../../versions/epsilon/art/exports/snake-bandana-v14/master-view-270.png)

### master-view-300.png

![master-view-300.png](../assets/8d/8df6c68c6363c93e965bb19c7c223fa1b14b386a19b89429fd36695c9853e088.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v14/master-view-300.png](../../versions/epsilon/art/exports/snake-bandana-v14/master-view-300.png)

### master-view-330.png

![master-view-330.png](../assets/6f/6fba14c9a1cb0b0b1194b12c8c82a256d428308ce0458c5a36c0795160df9fa5.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v14/master-view-330.png](../../versions/epsilon/art/exports/snake-bandana-v14/master-view-330.png)

### master-view-360.png

![master-view-360.png](../assets/1e/1e8b1106de33de7e847a598e763f983440b052afec5eba7b7bdfd76e85d71993.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v14/master-view-360.png](../../versions/epsilon/art/exports/snake-bandana-v14/master-view-360.png)

### master-view-390.png

![master-view-390.png](../assets/cf/cf5f88f6b03dda51ab4636db8bd23858beced4a5ee38a4f831dbabb873490f64.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v14/master-view-390.png](../../versions/epsilon/art/exports/snake-bandana-v14/master-view-390.png)

### master-view-420.png

![master-view-420.png](../assets/75/75af6120d127609d2d726451edf6e5455142e12a80ce0d639f79019503177d78.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v14/master-view-420.png](../../versions/epsilon/art/exports/snake-bandana-v14/master-view-420.png)

### master-view-450.png

![master-view-450.png](../assets/2f/2febb1f2e4adfd6d3f517ed0db2f4d4353874aac4385fc12ad2f271e4609e628.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v14/master-view-450.png](../../versions/epsilon/art/exports/snake-bandana-v14/master-view-450.png)

### master-view-465.png

![master-view-465.png](../assets/89/890b9d96f59d8ea42004ab4cd54c794c63b1c1656509d7e6dd0c630780c2fd14.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v14/master-view-465.png](../../versions/epsilon/art/exports/snake-bandana-v14/master-view-465.png)

### master-view-480.png

![master-view-480.png](../assets/84/842d51709f53af7a9b890a114823cf38a40083569dc82680e64503117aa31bc2.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v14/master-view-480.png](../../versions/epsilon/art/exports/snake-bandana-v14/master-view-480.png)

### master-view-495.png

![master-view-495.png](../assets/72/7235407f9155057f36171222c6f136ed920fe67d44f358e24b825233742b13ff.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v14/master-view-495.png](../../versions/epsilon/art/exports/snake-bandana-v14/master-view-495.png)

### master-view-510.png

![master-view-510.png](../assets/0f/0f11c6a8b04d0160dcb26f00f3993509e9563a35495383798746ae1e08d862d9.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v14/master-view-510.png](../../versions/epsilon/art/exports/snake-bandana-v14/master-view-510.png)

### master-view-540.png

![master-view-540.png](../assets/d9/d93ae0a13f74d9634c29573249b23f6ab21a3ee411c4ae9d0f73b4ebf590e074.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v14/master-view-540.png](../../versions/epsilon/art/exports/snake-bandana-v14/master-view-540.png)

### master-view-570.png

![master-view-570.png](../assets/81/812a68c1c7b06aa704d217a0adeaa6e9a646ebabf7812c8a1d5444cb9f2c56c5.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v14/master-view-570.png](../../versions/epsilon/art/exports/snake-bandana-v14/master-view-570.png)

### master-view-585.png

![master-view-585.png](../assets/24/249e48cfb282d5d6e393d9e089b3213c262c48411033d2e8e577a5ce3bb88323.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v14/master-view-585.png](../../versions/epsilon/art/exports/snake-bandana-v14/master-view-585.png)

### master-view-600.png

![master-view-600.png](../assets/82/827fb68b1ef4f05e516c56c465d8479eec1e74dec6ac0ec9ac5c862920a75d36.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v14/master-view-600.png](../../versions/epsilon/art/exports/snake-bandana-v14/master-view-600.png)

### master-view-615.png

![master-view-615.png](../assets/48/48ac460295d15be898886d5dd926f47b3fbf181b59b6cdfd6c81a66998975fb4.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v14/master-view-615.png](../../versions/epsilon/art/exports/snake-bandana-v14/master-view-615.png)

### master-view-630.png

![master-view-630.png](../assets/92/92058ef1cba4251e1fc88d06b80b0ea721e266c732b9801c3fa9fdb111fbb7bf.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v14/master-view-630.png](../../versions/epsilon/art/exports/snake-bandana-v14/master-view-630.png)

### master-view-660.png

![master-view-660.png](../assets/40/40fe0244e608f7cc0fc6a64dc29882aa8b67aa134cc3f4c4923c045cd6f518bb.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v14/master-view-660.png](../../versions/epsilon/art/exports/snake-bandana-v14/master-view-660.png)

### master-view-690.png

![master-view-690.png](../assets/29/29d37b0bb9a52c82e2df341f74b31f515a5e9cefbcf86b62aa82f8400b9ebf8a.png)

Live source: [versions/epsilon/art/exports/snake-bandana-v14/master-view-690.png](../../versions/epsilon/art/exports/snake-bandana-v14/master-view-690.png)

### bandana-turns-v14.proof.png

![bandana-turns-v14.proof.png](../assets/a7/a72f66225793441210ccc96ef0079c8cd2dec7283d120eb8b3f00e74df2f0edc.png)

Live source: [versions/epsilon/art/previews/round-33-bandana-master/bandana-turns-v14.proof.png](../../versions/epsilon/art/previews/round-33-bandana-master/bandana-turns-v14.proof.png) · [versions/epsilon/art/previews/round-33-bandana-master/trial-blended/bandana-blended-trial-v14.proof.png](../../versions/epsilon/art/previews/round-33-bandana-master/trial-blended/bandana-blended-trial-v14.proof.png)

### early-native-directions-bandana-v14.png

![early-native-directions-bandana-v14.png](../assets/fd/fd6e7446760c45cd40dacb1065b294122b970a1702798282543ceedd9f35be40.png)

Live source: [versions/epsilon/art/previews/round-33-bandana-master/early-native-directions-bandana-v14.png](../../versions/epsilon/art/previews/round-33-bandana-master/early-native-directions-bandana-v14.png)

### early-native-directions-bare-v14.png

![early-native-directions-bare-v14.png](../assets/2e/2e0758d0a151a3e74dd1c3b56009f11d5cacb9e65eeba84bd507de4801ebae7f.png)

Live source: [versions/epsilon/art/previews/round-33-bandana-master/early-native-directions-bare-v14.png](../../versions/epsilon/art/previews/round-33-bandana-master/early-native-directions-bare-v14.png)

### early-native-rear-neck-fit-v14.png

![early-native-rear-neck-fit-v14.png](../assets/17/171a8c97f8fedc6729698ff025bc21e9c68ad504240211d32e0a4b5c662257d5.png)

Live source: [versions/epsilon/art/previews/round-33-bandana-master/early-native-rear-neck-fit-v14.png](../../versions/epsilon/art/previews/round-33-bandana-master/early-native-rear-neck-fit-v14.png)

### early-native-route-0-turns-v14.png

![early-native-route-0-turns-v14.png](../assets/0a/0aedd09e0b108bd5dd480d5177ae259970446c5aeb175e4028bac3bb8f633b15.png)

Live source: [versions/epsilon/art/previews/round-33-bandana-master/early-native-route-0-turns-v14.png](../../versions/epsilon/art/previews/round-33-bandana-master/early-native-route-0-turns-v14.png)

### early-native-route-1-turns-v14.png

![early-native-route-1-turns-v14.png](../assets/82/827bc987428b8f5b8512d2d7b0dcdfd0c3d57011969623c91842b91338b0fade.png)

Live source: [versions/epsilon/art/previews/round-33-bandana-master/early-native-route-1-turns-v14.png](../../versions/epsilon/art/previews/round-33-bandana-master/early-native-route-1-turns-v14.png)

### native-bare-v14.png

![native-bare-v14.png](../assets/38/382077d890ff2a8fb076c274b6c93427619d97bed5e9405bab5ce46bf10039a3.png)

Live source: [versions/epsilon/art/previews/round-33-bandana-master/native-bare-v14.png](../../versions/epsilon/art/previews/round-33-bandana-master/native-bare-v14.png)

### native-dressed-v14.png

![native-dressed-v14.png](../assets/ab/ababc8585ce5e275e07df23647a4ca8605b502270123594330e90d5ed1e7aa0c.png)

Live source: [versions/epsilon/art/previews/round-33-bandana-master/native-dressed-v14.png](../../versions/epsilon/art/previews/round-33-bandana-master/native-dressed-v14.png)

### neck-body-0-after-v14.png

![neck-body-0-after-v14.png](../assets/bc/bc47d7f1cfecdcf9d5299a1eb4900dfc676252e29baa7c17df295c3423aea76a.png)

Live source: [versions/epsilon/art/previews/round-33-bandana-master/neck-body-0-after-v14.png](../../versions/epsilon/art/previews/round-33-bandana-master/neck-body-0-after-v14.png) · [versions/epsilon/art/previews/round-33-bandana-master/neck-body-0-before-v14.png](../../versions/epsilon/art/previews/round-33-bandana-master/neck-body-0-before-v14.png)

### neck-body-0-final-v14.png

![neck-body-0-final-v14.png](../assets/62/62f5e229d4ef2f4b1a1d9bce23b05126bceff71c9ee99585142889cf072d3ca4.png)

Live source: [versions/epsilon/art/previews/round-33-bandana-master/neck-body-0-final-v14.png](../../versions/epsilon/art/previews/round-33-bandana-master/neck-body-0-final-v14.png) · [versions/epsilon/art/previews/round-33-bandana-master/neck-body-0-fitted-v14.png](../../versions/epsilon/art/previews/round-33-bandana-master/neck-body-0-fitted-v14.png) · [versions/epsilon/art/previews/round-33-bandana-master/neck-body-0-throat-v14.png](../../versions/epsilon/art/previews/round-33-bandana-master/neck-body-0-throat-v14.png)

### neck-body-0-lower-edge-v14.png

![neck-body-0-lower-edge-v14.png](../assets/ea/ea76ed37ea17cb141eb5747c8448664448ba6de69f0d68d05ea3788f39e7893c.png)

Live source: [versions/epsilon/art/previews/round-33-bandana-master/neck-body-0-lower-edge-v14.png](../../versions/epsilon/art/previews/round-33-bandana-master/neck-body-0-lower-edge-v14.png) · [versions/epsilon/art/previews/round-33-bandana-master/neck-body-0-verified-v14.png](../../versions/epsilon/art/previews/round-33-bandana-master/neck-body-0-verified-v14.png)

### neck-body-16-final-v14.png

![neck-body-16-final-v14.png](../assets/ef/eff084f2a58d55f9c4c86dcf7bbe36f704ad239f19d7206fe1de1bf9178ad0c3.png)

Live source: [versions/epsilon/art/previews/round-33-bandana-master/neck-body-16-final-v14.png](../../versions/epsilon/art/previews/round-33-bandana-master/neck-body-16-final-v14.png) · [versions/epsilon/art/previews/round-33-bandana-master/neck-body-16-fitted-v14.png](../../versions/epsilon/art/previews/round-33-bandana-master/neck-body-16-fitted-v14.png)

### neck-body-16-lower-edge-v14.png

![neck-body-16-lower-edge-v14.png](../assets/e0/e0ec74b0f25e3802c5181147a55110ba5bb179b3cb390cad1f7f9a5d5323a92b.png)

Live source: [versions/epsilon/art/previews/round-33-bandana-master/neck-body-16-lower-edge-v14.png](../../versions/epsilon/art/previews/round-33-bandana-master/neck-body-16-lower-edge-v14.png) · [versions/epsilon/art/previews/round-33-bandana-master/neck-body-16-verified-v14.png](../../versions/epsilon/art/previews/round-33-bandana-master/neck-body-16-verified-v14.png)

### neck-body-24-after-v14.png

![neck-body-24-after-v14.png](../assets/5c/5c7a4341268e1d1297c1d510e1ed735cbac6abeeadd3e78a5f526b1cbeeb56d6.png)

Live source: [versions/epsilon/art/previews/round-33-bandana-master/neck-body-24-after-v14.png](../../versions/epsilon/art/previews/round-33-bandana-master/neck-body-24-after-v14.png) · [versions/epsilon/art/previews/round-33-bandana-master/neck-body-24-throat-v14.png](../../versions/epsilon/art/previews/round-33-bandana-master/neck-body-24-throat-v14.png)

### neck-body-24-before-v14.png

![neck-body-24-before-v14.png](../assets/fc/fc4caf07af3a0cd71087aaff5f6f2a27059daf07856002c9c615e3ff90d2bc81.png)

Live source: [versions/epsilon/art/previews/round-33-bandana-master/neck-body-24-before-v14.png](../../versions/epsilon/art/previews/round-33-bandana-master/neck-body-24-before-v14.png)

### neck-body-24-final-v14.png

![neck-body-24-final-v14.png](../assets/68/68be57006f6e5cb778e9de75f0d00672664a3a541554dd4d0d1035988c3076e6.png)

Live source: [versions/epsilon/art/previews/round-33-bandana-master/neck-body-24-final-v14.png](../../versions/epsilon/art/previews/round-33-bandana-master/neck-body-24-final-v14.png) · [versions/epsilon/art/previews/round-33-bandana-master/neck-body-24-fitted-v14.png](../../versions/epsilon/art/previews/round-33-bandana-master/neck-body-24-fitted-v14.png) · [versions/epsilon/art/previews/round-33-bandana-master/neck-body-24-lower-edge-v14.png](../../versions/epsilon/art/previews/round-33-bandana-master/neck-body-24-lower-edge-v14.png) · [versions/epsilon/art/previews/round-33-bandana-master/neck-body-24-verified-v14.png](../../versions/epsilon/art/previews/round-33-bandana-master/neck-body-24-verified-v14.png)

### neck-directions-after-v14.png

![neck-directions-after-v14.png](../assets/e2/e28fbe7ae335577af7e7042d2c68bff7b23620f09013ea6d4ca4786d12f2110d.png)

Live source: [versions/epsilon/art/previews/round-33-bandana-master/neck-directions-after-v14.png](../../versions/epsilon/art/previews/round-33-bandana-master/neck-directions-after-v14.png)

### neck-directions-before-v14.png

![neck-directions-before-v14.png](../assets/0b/0bf6875488267af8f1be126033547793ea8068b7ba0440e32e67e87337fa0ea2.png)

Live source: [versions/epsilon/art/previews/round-33-bandana-master/neck-directions-before-v14.png](../../versions/epsilon/art/previews/round-33-bandana-master/neck-directions-before-v14.png)

### neck-directions-final-v14.png

![neck-directions-final-v14.png](../assets/0f/0f1b8d83f0f3b0436c749d484812ceddbaceb247c54a4e65d79b0282f28378b1.png)

Live source: [versions/epsilon/art/previews/round-33-bandana-master/neck-directions-final-v14.png](../../versions/epsilon/art/previews/round-33-bandana-master/neck-directions-final-v14.png) · [versions/epsilon/art/previews/round-33-bandana-master/neck-directions-fitted-v14.png](../../versions/epsilon/art/previews/round-33-bandana-master/neck-directions-fitted-v14.png)

### neck-directions-lower-edge-v14.png

![neck-directions-lower-edge-v14.png](../assets/9f/9f9eb28fcf1a8babcd77d1c5ee11f4194b13d8fa36b2e0a66aa49e05ba0c6884.png)

Live source: [versions/epsilon/art/previews/round-33-bandana-master/neck-directions-lower-edge-v14.png](../../versions/epsilon/art/previews/round-33-bandana-master/neck-directions-lower-edge-v14.png) · [versions/epsilon/art/previews/round-33-bandana-master/neck-directions-verified-v14.png](../../versions/epsilon/art/previews/round-33-bandana-master/neck-directions-verified-v14.png)

### neck-directions-throat-v14.png

![neck-directions-throat-v14.png](../assets/48/48c51c23927835e82f7142db4f92ab70d1709ea24cb10200a9d77aa40cc8e181.png)

Live source: [versions/epsilon/art/previews/round-33-bandana-master/neck-directions-throat-v14.png](../../versions/epsilon/art/previews/round-33-bandana-master/neck-directions-throat-v14.png)

### neck-head-0-after-v14.png

![neck-head-0-after-v14.png](../assets/31/31aaa8822afbcdb0959f4558d87bf04a63d5d298c45d18757460bea28f6868b2.png)

Live source: [versions/epsilon/art/previews/round-33-bandana-master/neck-head-0-after-v14.png](../../versions/epsilon/art/previews/round-33-bandana-master/neck-head-0-after-v14.png) · [versions/epsilon/art/previews/round-33-bandana-master/neck-head-0-before-v14.png](../../versions/epsilon/art/previews/round-33-bandana-master/neck-head-0-before-v14.png) · [versions/epsilon/art/previews/round-33-bandana-master/neck-head-0-final-v14.png](../../versions/epsilon/art/previews/round-33-bandana-master/neck-head-0-final-v14.png) · [versions/epsilon/art/previews/round-33-bandana-master/neck-head-0-fitted-v14.png](../../versions/epsilon/art/previews/round-33-bandana-master/neck-head-0-fitted-v14.png) · [versions/epsilon/art/previews/round-33-bandana-master/neck-head-0-lower-edge-v14.png](../../versions/epsilon/art/previews/round-33-bandana-master/neck-head-0-lower-edge-v14.png) · [versions/epsilon/art/previews/round-33-bandana-master/neck-head-0-throat-v14.png](../../versions/epsilon/art/previews/round-33-bandana-master/neck-head-0-throat-v14.png) · [versions/epsilon/art/previews/round-33-bandana-master/neck-head-0-verified-v14.png](../../versions/epsilon/art/previews/round-33-bandana-master/neck-head-0-verified-v14.png)

### neck-head-16-final-v14.png

![neck-head-16-final-v14.png](../assets/71/71efd3969be84f9570ecfd8e9e6efa2841c36da283a582cdf3d0788971b79c88.png)

Live source: [versions/epsilon/art/previews/round-33-bandana-master/neck-head-16-final-v14.png](../../versions/epsilon/art/previews/round-33-bandana-master/neck-head-16-final-v14.png) · [versions/epsilon/art/previews/round-33-bandana-master/neck-head-16-fitted-v14.png](../../versions/epsilon/art/previews/round-33-bandana-master/neck-head-16-fitted-v14.png) · [versions/epsilon/art/previews/round-33-bandana-master/neck-head-16-lower-edge-v14.png](../../versions/epsilon/art/previews/round-33-bandana-master/neck-head-16-lower-edge-v14.png) · [versions/epsilon/art/previews/round-33-bandana-master/neck-head-16-verified-v14.png](../../versions/epsilon/art/previews/round-33-bandana-master/neck-head-16-verified-v14.png)

### neck-head-24-after-v14.png

![neck-head-24-after-v14.png](../assets/1e/1e33f29d99e65828481f9690b5ae07563396bd54daaa5d9912752c22d40e1dec.png)

Live source: [versions/epsilon/art/previews/round-33-bandana-master/neck-head-24-after-v14.png](../../versions/epsilon/art/previews/round-33-bandana-master/neck-head-24-after-v14.png) · [versions/epsilon/art/previews/round-33-bandana-master/neck-head-24-final-v14.png](../../versions/epsilon/art/previews/round-33-bandana-master/neck-head-24-final-v14.png) · [versions/epsilon/art/previews/round-33-bandana-master/neck-head-24-fitted-v14.png](../../versions/epsilon/art/previews/round-33-bandana-master/neck-head-24-fitted-v14.png) · [versions/epsilon/art/previews/round-33-bandana-master/neck-head-24-lower-edge-v14.png](../../versions/epsilon/art/previews/round-33-bandana-master/neck-head-24-lower-edge-v14.png) · [versions/epsilon/art/previews/round-33-bandana-master/neck-head-24-throat-v14.png](../../versions/epsilon/art/previews/round-33-bandana-master/neck-head-24-throat-v14.png) · [versions/epsilon/art/previews/round-33-bandana-master/neck-head-24-verified-v14.png](../../versions/epsilon/art/previews/round-33-bandana-master/neck-head-24-verified-v14.png)

### neck-head-24-before-v14.png

![neck-head-24-before-v14.png](../assets/fb/fb0d28061b2a792dfa291cb0306e834caf6ac1e1bbde220c1fb1791312dc1f15.png)

Live source: [versions/epsilon/art/previews/round-33-bandana-master/neck-head-24-before-v14.png](../../versions/epsilon/art/previews/round-33-bandana-master/neck-head-24-before-v14.png)

### neck-source-body-v14.png

![neck-source-body-v14.png](../assets/9e/9ee8e6e42b88e7c092f99f4d0bffece70c88d6193d2d55209254a83dfb62bf84.png)

Live source: [versions/epsilon/art/previews/round-33-bandana-master/neck-source-body-v14.png](../../versions/epsilon/art/previews/round-33-bandana-master/neck-source-body-v14.png)

### registered-masters-v14.png

![registered-masters-v14.png](../assets/ca/ca26278185d20d0d8ee6874677c824a36465fd18f0c9980990f5662f19dd5f1f.png)

Live source: [versions/epsilon/art/previews/round-33-bandana-master/registered-masters-v14.png](../../versions/epsilon/art/previews/round-33-bandana-master/registered-masters-v14.png)

### route-0-paired-v14.png

![route-0-paired-v14.png](../assets/22/2263f6cafbd0171bb2ae4e02c71e5af61e3055506c56ad3e3d82488edd68783d.png)

Live source: [versions/epsilon/art/previews/round-33-bandana-master/route-0-paired-v14.png](../../versions/epsilon/art/previews/round-33-bandana-master/route-0-paired-v14.png)

### route-1-paired-v14.png

![route-1-paired-v14.png](../assets/e2/e2240959eaf8c5d5f40d284c836cb385d5db470fbfae4370f1adf5915f836706.png)

Live source: [versions/epsilon/art/previews/round-33-bandana-master/route-1-paired-v14.png](../../versions/epsilon/art/previews/round-33-bandana-master/route-1-paired-v14.png)

### route-2-paired-v14.png

![route-2-paired-v14.png](../assets/f6/f61f306188e77beec8608fe778bc6f16f1424121c9ce59c46969b13f6c4b5b64.png)

Live source: [versions/epsilon/art/previews/round-33-bandana-master/route-2-paired-v14.png](../../versions/epsilon/art/previews/round-33-bandana-master/route-2-paired-v14.png)

### split-cloth-v14.png

![split-cloth-v14.png](../assets/7c/7c453151ce018f51deabe9748fc88f12bd00f9f3e0f5d2d5a03e4f7300c9aed5.png)

Live source: [versions/epsilon/art/previews/round-33-bandana-master/split-cloth-v14.png](../../versions/epsilon/art/previews/round-33-bandana-master/split-cloth-v14.png)

### trial-a-registered-masters-v14.png

![trial-a-registered-masters-v14.png](../assets/7b/7b3b0e98e87df9df7542980f7f2e445d4f664f7f58699972b142b8f55b9ad4d9.png)

Live source: [versions/epsilon/art/previews/round-33-bandana-master/trial-a-registered-masters-v14.png](../../versions/epsilon/art/previews/round-33-bandana-master/trial-a-registered-masters-v14.png)

### trial-a-split-cloth-v14.png

![trial-a-split-cloth-v14.png](../assets/52/5214864978a0ef0c6105f15e58b81fe290a9bcf8a97d469c885c5ed1d4303549.png)

Live source: [versions/epsilon/art/previews/round-33-bandana-master/trial-a-split-cloth-v14.png](../../versions/epsilon/art/previews/round-33-bandana-master/trial-a-split-cloth-v14.png)

### trial-blended-native-bare-v14.png

![trial-blended-native-bare-v14.png](../assets/e1/e1fa1860e16ea9e7ddf85318cd18df97203c44c5b6b14734562afa208a6618ed.png)

Live source: [versions/epsilon/art/previews/round-33-bandana-master/trial-blended-native-bare-v14.png](../../versions/epsilon/art/previews/round-33-bandana-master/trial-blended-native-bare-v14.png)

### trial-blended-native-dressed-v14.png

![trial-blended-native-dressed-v14.png](../assets/f8/f83af51e88c602f713c48effe4e76510e8f3f067dad90ebcb57c14c9c98039f6.png)

Live source: [versions/epsilon/art/previews/round-33-bandana-master/trial-blended-native-dressed-v14.png](../../versions/epsilon/art/previews/round-33-bandana-master/trial-blended-native-dressed-v14.png)

### trial-blended-route-0-paired-v14.png

![trial-blended-route-0-paired-v14.png](../assets/dd/ddcfa4a44e4218e6a15f5e916e16c9058253a88ecdc0fb62d6e8833571801653.png)

Live source: [versions/epsilon/art/previews/round-33-bandana-master/trial-blended-route-0-paired-v14.png](../../versions/epsilon/art/previews/round-33-bandana-master/trial-blended-route-0-paired-v14.png)

### trial-blended-route-1-paired-v14.png

![trial-blended-route-1-paired-v14.png](../assets/5d/5dbe6f57af146bb14860ccf14db9d9c4d8e42f1667955effaafad76f24b31dd2.png)

Live source: [versions/epsilon/art/previews/round-33-bandana-master/trial-blended-route-1-paired-v14.png](../../versions/epsilon/art/previews/round-33-bandana-master/trial-blended-route-1-paired-v14.png)

### trial-blended-route-2-paired-v14.png

![trial-blended-route-2-paired-v14.png](../assets/e2/e249d133218b1d2ac118940ce0105cc50e49d8f1e273fb0d23bf3e7aef123ea5.png)

Live source: [versions/epsilon/art/previews/round-33-bandana-master/trial-blended-route-2-paired-v14.png](../../versions/epsilon/art/previews/round-33-bandana-master/trial-blended-route-2-paired-v14.png)

### cloth-e.png

![cloth-e.png](../assets/af/af87ca80b0ff78d98c12c410248f4487b7772dfa61d95528968e556043066336.png)

Live source: [versions/epsilon/art/previews/round-33-bandana-master/trial-registration-a/cloth-e.png](../../versions/epsilon/art/previews/round-33-bandana-master/trial-registration-a/cloth-e.png)

### cloth-view-030.png

![cloth-view-030.png](../assets/29/29162e91280e1da618d3e1130b98a81009ee8d20229e27609bf66e9cc40e1f22.png)

Live source: [versions/epsilon/art/previews/round-33-bandana-master/trial-registration-a/cloth-view-030.png](../../versions/epsilon/art/previews/round-33-bandana-master/trial-registration-a/cloth-view-030.png)

### cloth-view-060.png

![cloth-view-060.png](../assets/3b/3bf3083f606655bf5b41992b164714cd18c3f3bc8f22d39674367b19b4f1509f.png)

Live source: [versions/epsilon/art/previews/round-33-bandana-master/trial-registration-a/cloth-view-060.png](../../versions/epsilon/art/previews/round-33-bandana-master/trial-registration-a/cloth-view-060.png)

### cloth-view-090.png

![cloth-view-090.png](../assets/d9/d92a71ebefca03f5348e1e53de0908de1995328eed3a98e3fed4bf0833fc4a75.png)

Live source: [versions/epsilon/art/previews/round-33-bandana-master/trial-registration-a/cloth-view-090.png](../../versions/epsilon/art/previews/round-33-bandana-master/trial-registration-a/cloth-view-090.png)

### cloth-view-105.png

![cloth-view-105.png](../assets/0d/0db1d7ede2c927b56dcdedc095a0e4295a823b67459f942ecb87e2d4e3eef60a.png)

Live source: [versions/epsilon/art/previews/round-33-bandana-master/trial-registration-a/cloth-view-105.png](../../versions/epsilon/art/previews/round-33-bandana-master/trial-registration-a/cloth-view-105.png)

### cloth-view-120.png

![cloth-view-120.png](../assets/93/93a37e49b82ed1944bf27fe609e1dcfa8996ef531c1bf0d429b269a74e6005c1.png)

Live source: [versions/epsilon/art/previews/round-33-bandana-master/trial-registration-a/cloth-view-120.png](../../versions/epsilon/art/previews/round-33-bandana-master/trial-registration-a/cloth-view-120.png)

### cloth-view-135.png

![cloth-view-135.png](../assets/19/19c204a2b68a67a27df0869be31d42b04a8b5fbad016448a582901e871401ebc.png)

Live source: [versions/epsilon/art/previews/round-33-bandana-master/trial-registration-a/cloth-view-135.png](../../versions/epsilon/art/previews/round-33-bandana-master/trial-registration-a/cloth-view-135.png)

### cloth-view-150.png

![cloth-view-150.png](../assets/25/2593026855dfff8a3636c41a8f1ae391324f2e699c1e1af5c155b6fa830256cb.png)

Live source: [versions/epsilon/art/previews/round-33-bandana-master/trial-registration-a/cloth-view-150.png](../../versions/epsilon/art/previews/round-33-bandana-master/trial-registration-a/cloth-view-150.png)

### cloth-view-180.png

![cloth-view-180.png](../assets/7b/7b528231458df44e498ab91248d667cedb5ef0480c6ada93519de0ed6c2352fa.png)

Live source: [versions/epsilon/art/previews/round-33-bandana-master/trial-registration-a/cloth-view-180.png](../../versions/epsilon/art/previews/round-33-bandana-master/trial-registration-a/cloth-view-180.png)

### cloth-view-195.png

![cloth-view-195.png](../assets/7b/7b68ae329cde26291f012ddb5128a05db4c7d7dbcfecdfc3e53e1ef34789fde7.png)

Live source: [versions/epsilon/art/previews/round-33-bandana-master/trial-registration-a/cloth-view-195.png](../../versions/epsilon/art/previews/round-33-bandana-master/trial-registration-a/cloth-view-195.png)

### cloth-view-210.png

![cloth-view-210.png](../assets/6d/6ddb051418dc2dc5458abaae375fc086ea3c9e93666228387ae6eb3a639c957a.png)

Live source: [versions/epsilon/art/previews/round-33-bandana-master/trial-registration-a/cloth-view-210.png](../../versions/epsilon/art/previews/round-33-bandana-master/trial-registration-a/cloth-view-210.png)

### cloth-view-240.png

![cloth-view-240.png](../assets/a2/a266e11a612c3e9362051e55f74eda7268640cf0b5a4ea45c2f655995cc49559.png)

Live source: [versions/epsilon/art/previews/round-33-bandana-master/trial-registration-a/cloth-view-240.png](../../versions/epsilon/art/previews/round-33-bandana-master/trial-registration-a/cloth-view-240.png)

### cloth-view-255.png

![cloth-view-255.png](../assets/35/353d1bedb986c6f916c6c90177a60213fedc156158b3ee13ba87b8c08ec8e26b.png)

Live source: [versions/epsilon/art/previews/round-33-bandana-master/trial-registration-a/cloth-view-255.png](../../versions/epsilon/art/previews/round-33-bandana-master/trial-registration-a/cloth-view-255.png)

### cloth-view-270.png

![cloth-view-270.png](../assets/9f/9f3b6d99ecee2a4bb7107a9f2c8ff8f8ad477fb37ab807312ffdbeca9bac54fb.png)

Live source: [versions/epsilon/art/previews/round-33-bandana-master/trial-registration-a/cloth-view-270.png](../../versions/epsilon/art/previews/round-33-bandana-master/trial-registration-a/cloth-view-270.png)

### cloth-view-300.png

![cloth-view-300.png](../assets/92/92d89842a820ee32fa7839eadc2410f4fd9471f909553dcd7f9325c79abdaad9.png)

Live source: [versions/epsilon/art/previews/round-33-bandana-master/trial-registration-a/cloth-view-300.png](../../versions/epsilon/art/previews/round-33-bandana-master/trial-registration-a/cloth-view-300.png)

### cloth-view-330.png

![cloth-view-330.png](../assets/8a/8a1e59779f19eada8873b41055e758f350573d71d62f353375fe05b33da94dae.png)

Live source: [versions/epsilon/art/previews/round-33-bandana-master/trial-registration-a/cloth-view-330.png](../../versions/epsilon/art/previews/round-33-bandana-master/trial-registration-a/cloth-view-330.png)

### cloth-view-360.png

![cloth-view-360.png](../assets/a6/a67f80a7af6bf29a4da7ea26aabc0edb32c7c59271da196eac2a277b8db5a90b.png)

Live source: [versions/epsilon/art/previews/round-33-bandana-master/trial-registration-a/cloth-view-360.png](../../versions/epsilon/art/previews/round-33-bandana-master/trial-registration-a/cloth-view-360.png)

### cloth-view-390.png

![cloth-view-390.png](../assets/61/618e2e5e7895f7d551f9d0080780a93955323f7369e7e5413c7099d3190b97e9.png)

Live source: [versions/epsilon/art/previews/round-33-bandana-master/trial-registration-a/cloth-view-390.png](../../versions/epsilon/art/previews/round-33-bandana-master/trial-registration-a/cloth-view-390.png)

### cloth-view-420.png

![cloth-view-420.png](../assets/34/34bac364d4d30806ffe3c00a9a63b97343443a24c3f7fdaa3be75191a336d959.png)

Live source: [versions/epsilon/art/previews/round-33-bandana-master/trial-registration-a/cloth-view-420.png](../../versions/epsilon/art/previews/round-33-bandana-master/trial-registration-a/cloth-view-420.png)

### cloth-view-450.png

![cloth-view-450.png](../assets/89/890a138a8f770565f975e57c876fc8fde1532e6f31a6a48c576be463c72a70ba.png)

Live source: [versions/epsilon/art/previews/round-33-bandana-master/trial-registration-a/cloth-view-450.png](../../versions/epsilon/art/previews/round-33-bandana-master/trial-registration-a/cloth-view-450.png)

### cloth-view-465.png

![cloth-view-465.png](../assets/8c/8c9edf6cb4fca43455456c448f2913a739960eb91553806251269ec4a95653d5.png)

Live source: [versions/epsilon/art/previews/round-33-bandana-master/trial-registration-a/cloth-view-465.png](../../versions/epsilon/art/previews/round-33-bandana-master/trial-registration-a/cloth-view-465.png)

### cloth-view-480.png

![cloth-view-480.png](../assets/61/611e4a405ca7bf7ba08b702481a81f31344ead524a5f710a9d630be9ef2d32ef.png)

Live source: [versions/epsilon/art/previews/round-33-bandana-master/trial-registration-a/cloth-view-480.png](../../versions/epsilon/art/previews/round-33-bandana-master/trial-registration-a/cloth-view-480.png)

### cloth-view-495.png

![cloth-view-495.png](../assets/70/70d8c9a53636ed577a304cd9774c78930099de79311828465d5315825536673d.png)

Live source: [versions/epsilon/art/previews/round-33-bandana-master/trial-registration-a/cloth-view-495.png](../../versions/epsilon/art/previews/round-33-bandana-master/trial-registration-a/cloth-view-495.png)

### cloth-view-510.png

![cloth-view-510.png](../assets/e7/e71507dccfbe4828c5743a69ffad0bc37ba7075e9680c528b1d6bd11fe8e553c.png)

Live source: [versions/epsilon/art/previews/round-33-bandana-master/trial-registration-a/cloth-view-510.png](../../versions/epsilon/art/previews/round-33-bandana-master/trial-registration-a/cloth-view-510.png)

### cloth-view-540.png

![cloth-view-540.png](../assets/82/82f0ec70434eac76a8be5d6ddd002fce33d2aa7d2f8a5ffe97118e1eeb3021e0.png)

Live source: [versions/epsilon/art/previews/round-33-bandana-master/trial-registration-a/cloth-view-540.png](../../versions/epsilon/art/previews/round-33-bandana-master/trial-registration-a/cloth-view-540.png)

### cloth-view-570.png

![cloth-view-570.png](../assets/83/83d1c304250b56878c6ebe8506f0edfa475bc8b434e03232d5c0254332a1f00e.png)

Live source: [versions/epsilon/art/previews/round-33-bandana-master/trial-registration-a/cloth-view-570.png](../../versions/epsilon/art/previews/round-33-bandana-master/trial-registration-a/cloth-view-570.png)

### cloth-view-585.png

![cloth-view-585.png](../assets/b2/b28c61d60a9fb043bc201d283d6c2cc6e9c5f6c51d42efcf6feb0b3d1ee94e47.png)

Live source: [versions/epsilon/art/previews/round-33-bandana-master/trial-registration-a/cloth-view-585.png](../../versions/epsilon/art/previews/round-33-bandana-master/trial-registration-a/cloth-view-585.png)

### cloth-view-600.png

![cloth-view-600.png](../assets/52/5231ea696c9bf0d7b81eaeeb1b08ab70ed19838e3073517307289759960cf0c8.png)

Live source: [versions/epsilon/art/previews/round-33-bandana-master/trial-registration-a/cloth-view-600.png](../../versions/epsilon/art/previews/round-33-bandana-master/trial-registration-a/cloth-view-600.png)

### cloth-view-615.png

![cloth-view-615.png](../assets/19/192c415d151fbe225556399244be69be46da813bc203182efd0002a3cb4ceb60.png)

Live source: [versions/epsilon/art/previews/round-33-bandana-master/trial-registration-a/cloth-view-615.png](../../versions/epsilon/art/previews/round-33-bandana-master/trial-registration-a/cloth-view-615.png)

### cloth-view-630.png

![cloth-view-630.png](../assets/87/875ebb32ae121c48fdc24bee5dbb52acc6c2ba8d6956073d23229853c001f4e2.png)

Live source: [versions/epsilon/art/previews/round-33-bandana-master/trial-registration-a/cloth-view-630.png](../../versions/epsilon/art/previews/round-33-bandana-master/trial-registration-a/cloth-view-630.png)

### cloth-view-660.png

![cloth-view-660.png](../assets/5b/5bc2c9fc89d1004667559717ea4ba7b4a83ab49f0dab7b7f5886f30bf6e08a3d.png)

Live source: [versions/epsilon/art/previews/round-33-bandana-master/trial-registration-a/cloth-view-660.png](../../versions/epsilon/art/previews/round-33-bandana-master/trial-registration-a/cloth-view-660.png)

### cloth-view-690.png

![cloth-view-690.png](../assets/4c/4c017723332187aa9c75e04b33f4ef132ebda6b01324f55d2748fef5fa1c3ceb.png)

Live source: [versions/epsilon/art/previews/round-33-bandana-master/trial-registration-a/cloth-view-690.png](../../versions/epsilon/art/previews/round-33-bandana-master/trial-registration-a/cloth-view-690.png)

### master-e.png

![master-e.png](../assets/1f/1ff79c2e7b63670851e96f711ba0063d3c77916433a801eb818b5eb1e2cf93df.png)

Live source: [versions/epsilon/art/previews/round-33-bandana-master/trial-registration-a/master-e.png](../../versions/epsilon/art/previews/round-33-bandana-master/trial-registration-a/master-e.png)

### master-view-030.png

![master-view-030.png](../assets/4e/4e71bbbb3abb8e5005e7ce9d97c905663e43a5bdbe244174df75f6db2b7a8f70.png)

Live source: [versions/epsilon/art/previews/round-33-bandana-master/trial-registration-a/master-view-030.png](../../versions/epsilon/art/previews/round-33-bandana-master/trial-registration-a/master-view-030.png)

### master-view-060.png

![master-view-060.png](../assets/27/275187849436c6a2d96c41dd932aa1b6f782db80d294f79663cd1d397fe8b324.png)

Live source: [versions/epsilon/art/previews/round-33-bandana-master/trial-registration-a/master-view-060.png](../../versions/epsilon/art/previews/round-33-bandana-master/trial-registration-a/master-view-060.png)

### master-view-090.png

![master-view-090.png](../assets/72/72e208e75ac695820073395c8a0a69a32201563f352267230dc6a332300e8f5d.png)

Live source: [versions/epsilon/art/previews/round-33-bandana-master/trial-registration-a/master-view-090.png](../../versions/epsilon/art/previews/round-33-bandana-master/trial-registration-a/master-view-090.png)

### master-view-105.png

![master-view-105.png](../assets/b5/b567e915e437df2be10de25e3be08b3bc78e167a40106bafe3b06b9a68fcc42f.png)

Live source: [versions/epsilon/art/previews/round-33-bandana-master/trial-registration-a/master-view-105.png](../../versions/epsilon/art/previews/round-33-bandana-master/trial-registration-a/master-view-105.png)

### master-view-120.png

![master-view-120.png](../assets/fc/fc7110b6977a84407b1414796b37fd2ed3d3abaa51e281641e88ec263b722544.png)

Live source: [versions/epsilon/art/previews/round-33-bandana-master/trial-registration-a/master-view-120.png](../../versions/epsilon/art/previews/round-33-bandana-master/trial-registration-a/master-view-120.png)

### master-view-135.png

![master-view-135.png](../assets/71/713c1b41361f86cb78402550159a61ce51b4df1a458e0f38a135c70e4337fd3d.png)

Live source: [versions/epsilon/art/previews/round-33-bandana-master/trial-registration-a/master-view-135.png](../../versions/epsilon/art/previews/round-33-bandana-master/trial-registration-a/master-view-135.png)

### master-view-150.png

![master-view-150.png](../assets/20/20a14f345a9378c47abde1800e40d6b83e43a735135fb44dd90a21cd490c15b3.png)

Live source: [versions/epsilon/art/previews/round-33-bandana-master/trial-registration-a/master-view-150.png](../../versions/epsilon/art/previews/round-33-bandana-master/trial-registration-a/master-view-150.png)

### master-view-180.png

![master-view-180.png](../assets/1a/1a3d997b181180aaf68bc73013ee96ec02cbfea4371315d6ad178bcf7ac0019e.png)

Live source: [versions/epsilon/art/previews/round-33-bandana-master/trial-registration-a/master-view-180.png](../../versions/epsilon/art/previews/round-33-bandana-master/trial-registration-a/master-view-180.png)

### master-view-195.png

![master-view-195.png](../assets/14/149bf9e6b12a61f54032cf83319a43dccbfdbd27ed46da664604bc213fa9180a.png)

Live source: [versions/epsilon/art/previews/round-33-bandana-master/trial-registration-a/master-view-195.png](../../versions/epsilon/art/previews/round-33-bandana-master/trial-registration-a/master-view-195.png)

### master-view-210.png

![master-view-210.png](../assets/69/69e3cb580198fb65807b0ff851b77e048e927c540332aa05716bc4a616567296.png)

Live source: [versions/epsilon/art/previews/round-33-bandana-master/trial-registration-a/master-view-210.png](../../versions/epsilon/art/previews/round-33-bandana-master/trial-registration-a/master-view-210.png)

### master-view-240.png

![master-view-240.png](../assets/a2/a28aeb1d01c962280a54da7d9fcb35fc8a244d3de134eb505e7b062750b6617e.png)

Live source: [versions/epsilon/art/previews/round-33-bandana-master/trial-registration-a/master-view-240.png](../../versions/epsilon/art/previews/round-33-bandana-master/trial-registration-a/master-view-240.png)

### master-view-255.png

![master-view-255.png](../assets/ab/ab1e71971aaeeb522226bc815a4dc56f4bcf6260315e9fe67f08eda70b5a1287.png)

Live source: [versions/epsilon/art/previews/round-33-bandana-master/trial-registration-a/master-view-255.png](../../versions/epsilon/art/previews/round-33-bandana-master/trial-registration-a/master-view-255.png)

### master-view-270.png

![master-view-270.png](../assets/3d/3db8e434e4ded7560205ade459990a7ddf2b196f0d27ebc652d2159a4dfb17bd.png)

Live source: [versions/epsilon/art/previews/round-33-bandana-master/trial-registration-a/master-view-270.png](../../versions/epsilon/art/previews/round-33-bandana-master/trial-registration-a/master-view-270.png)

### master-view-300.png

![master-view-300.png](../assets/7a/7aaec126caf178c28dc60b2a1242ca9c0b6ae52200834753c0c5fab72ba0a0b8.png)

Live source: [versions/epsilon/art/previews/round-33-bandana-master/trial-registration-a/master-view-300.png](../../versions/epsilon/art/previews/round-33-bandana-master/trial-registration-a/master-view-300.png)

### master-view-330.png

![master-view-330.png](../assets/d2/d2e3556e3577aad2e1d18c75abbee35175d233d7a806021b2e1392ea10d142b3.png)

Live source: [versions/epsilon/art/previews/round-33-bandana-master/trial-registration-a/master-view-330.png](../../versions/epsilon/art/previews/round-33-bandana-master/trial-registration-a/master-view-330.png)

### master-view-360.png

![master-view-360.png](../assets/8d/8dc1068f00172e54643f7ff88a6b4b9112b3e2b60c2b8103d8a5983a324e327f.png)

Live source: [versions/epsilon/art/previews/round-33-bandana-master/trial-registration-a/master-view-360.png](../../versions/epsilon/art/previews/round-33-bandana-master/trial-registration-a/master-view-360.png)

### master-view-390.png

![master-view-390.png](../assets/1c/1c318a6cf7b8b5b65a21e45d09326688488128e2aa5380057d34b3df68031bd8.png)

Live source: [versions/epsilon/art/previews/round-33-bandana-master/trial-registration-a/master-view-390.png](../../versions/epsilon/art/previews/round-33-bandana-master/trial-registration-a/master-view-390.png)

### master-view-420.png

![master-view-420.png](../assets/e7/e7a1f3e9dffb6a2f948683169b7a5a3833922da0ec8cc22b913a2813e0d2c03f.png)

Live source: [versions/epsilon/art/previews/round-33-bandana-master/trial-registration-a/master-view-420.png](../../versions/epsilon/art/previews/round-33-bandana-master/trial-registration-a/master-view-420.png)

### master-view-450.png

![master-view-450.png](../assets/60/60885a6e0bd3af900d064281e1950fee0c54289179351254516e430112f51f65.png)

Live source: [versions/epsilon/art/previews/round-33-bandana-master/trial-registration-a/master-view-450.png](../../versions/epsilon/art/previews/round-33-bandana-master/trial-registration-a/master-view-450.png)

### master-view-465.png

![master-view-465.png](../assets/c6/c6e63d703b7f94f805ffcad35dea37bcbedb43e1dc0dc90cf16fc3716c13d18b.png)

Live source: [versions/epsilon/art/previews/round-33-bandana-master/trial-registration-a/master-view-465.png](../../versions/epsilon/art/previews/round-33-bandana-master/trial-registration-a/master-view-465.png)

### master-view-480.png

![master-view-480.png](../assets/53/534092b3bb4613ac2640d08a7bcbd7f92ccd8f3af1ef4a52215acab337a59150.png)

Live source: [versions/epsilon/art/previews/round-33-bandana-master/trial-registration-a/master-view-480.png](../../versions/epsilon/art/previews/round-33-bandana-master/trial-registration-a/master-view-480.png)

### master-view-495.png

![master-view-495.png](../assets/9f/9fa400ca9ec289d40539c166ded0593ef7a0aaf71786dc011ee4ed73210a8c30.png)

Live source: [versions/epsilon/art/previews/round-33-bandana-master/trial-registration-a/master-view-495.png](../../versions/epsilon/art/previews/round-33-bandana-master/trial-registration-a/master-view-495.png)

### master-view-510.png

![master-view-510.png](../assets/e0/e08fb16c5d15f2344a7a983ea5287e235267243e956bb6ffd7461af6c2386d2e.png)

Live source: [versions/epsilon/art/previews/round-33-bandana-master/trial-registration-a/master-view-510.png](../../versions/epsilon/art/previews/round-33-bandana-master/trial-registration-a/master-view-510.png)

### master-view-540.png

![master-view-540.png](../assets/79/791b355995663d0fbe8cd8a45c6ef5829d90e752081a66c5df72220debc0043b.png)

Live source: [versions/epsilon/art/previews/round-33-bandana-master/trial-registration-a/master-view-540.png](../../versions/epsilon/art/previews/round-33-bandana-master/trial-registration-a/master-view-540.png)

### master-view-570.png

![master-view-570.png](../assets/7c/7cd9d66277c7065f0eae02956f76605adc3152a549176ac40e07e0dcc45922e5.png)

Live source: [versions/epsilon/art/previews/round-33-bandana-master/trial-registration-a/master-view-570.png](../../versions/epsilon/art/previews/round-33-bandana-master/trial-registration-a/master-view-570.png)

### master-view-585.png

![master-view-585.png](../assets/33/334ab2c874fda964064238bd48966e4f1b5fbc1574ae2155de1e12b3289605a2.png)

Live source: [versions/epsilon/art/previews/round-33-bandana-master/trial-registration-a/master-view-585.png](../../versions/epsilon/art/previews/round-33-bandana-master/trial-registration-a/master-view-585.png)

### master-view-600.png

![master-view-600.png](../assets/25/254a323ecca7679e26aff4589fd80e09f738f21c3d764109d07c1fe0b22ce4aa.png)

Live source: [versions/epsilon/art/previews/round-33-bandana-master/trial-registration-a/master-view-600.png](../../versions/epsilon/art/previews/round-33-bandana-master/trial-registration-a/master-view-600.png)

### master-view-615.png

![master-view-615.png](../assets/e1/e1da28a2e73cf02ca0c0145342ba34740e8006657059a412fce9d454544596c4.png)

Live source: [versions/epsilon/art/previews/round-33-bandana-master/trial-registration-a/master-view-615.png](../../versions/epsilon/art/previews/round-33-bandana-master/trial-registration-a/master-view-615.png)

### master-view-630.png

![master-view-630.png](../assets/51/510a91a131f6f518e04be52c9f8ae39188124dc471232996f25c16eb08dc880d.png)

Live source: [versions/epsilon/art/previews/round-33-bandana-master/trial-registration-a/master-view-630.png](../../versions/epsilon/art/previews/round-33-bandana-master/trial-registration-a/master-view-630.png)

### master-view-660.png

![master-view-660.png](../assets/ed/ed86ac42b6056e1f7044bf9a78a8f9d844225a21611fc8723a047d0bd5d47bdd.png)

Live source: [versions/epsilon/art/previews/round-33-bandana-master/trial-registration-a/master-view-660.png](../../versions/epsilon/art/previews/round-33-bandana-master/trial-registration-a/master-view-660.png)

### master-view-690.png

![master-view-690.png](../assets/45/45a6bcb50a54e70a3704570859ce65f2005aaea9c4d655ff285419cca8b1b500.png)

Live source: [versions/epsilon/art/previews/round-33-bandana-master/trial-registration-a/master-view-690.png](../../versions/epsilon/art/previews/round-33-bandana-master/trial-registration-a/master-view-690.png)

### assembled-32-v14.png

![assembled-32-v14.png](../assets/da/daa8ee5dbe86f8000852fc4e7c6d7da7231c766e750b77ef4864f19bb9b0992b.png)

Live source: [versions/epsilon/art/source/round-33-bandana-master/assembled-32-v14.png](../../versions/epsilon/art/source/round-33-bandana-master/assembled-32-v14.png)

### head-neck-template-clean-v14.png

![head-neck-template-clean-v14.png](../assets/fa/fad864da2b5bc1ce6d1e86274a1a01444edb96842f97c2bde020fe30b08eabe2.png)

Live source: [versions/epsilon/art/source/round-33-bandana-master/head-neck-template-clean-v14.png](../../versions/epsilon/art/source/round-33-bandana-master/head-neck-template-clean-v14.png)

### head-neck-template-v14.png

![head-neck-template-v14.png](../assets/71/7118ef0ff74e9faec23a26c4ee84cf67a39ee557381c4ea92e265d5d3b4a9045.png)

Live source: [versions/epsilon/art/source/round-33-bandana-master/head-neck-template-v14.png](../../versions/epsilon/art/source/round-33-bandana-master/head-neck-template-v14.png)

### rejected-4-05-33.png

![rejected-4-05-33.png](../assets/ea/ea1195590f1b5fb6ae3cf99032b6492feb4e0f6f0ca1aad95c8417adcd0573d2.png)

Live source: [versions/epsilon/art/source/round-33-bandana-master/user-feedback/rejected-4-05-33.png](../../versions/epsilon/art/source/round-33-bandana-master/user-feedback/rejected-4-05-33.png)

### rejected-4-10-48.png

![rejected-4-10-48.png](../assets/7e/7ed65fe7885b3812969c09cbfd85f236cc85fc6cb96d906a0d194330ec4a7316.png)

Live source: [versions/epsilon/art/source/round-33-bandana-master/user-feedback/rejected-4-10-48.png](../../versions/epsilon/art/source/round-33-bandana-master/user-feedback/rejected-4-10-48.png)

### rejected-4-10-57.png

![rejected-4-10-57.png](../assets/5b/5b98efe0effe96aeea3b930ebc66f80d0b56ec0853b40098fc0fe5fd6a4b249e.png)

Live source: [versions/epsilon/art/source/round-33-bandana-master/user-feedback/rejected-4-10-57.png](../../versions/epsilon/art/source/round-33-bandana-master/user-feedback/rejected-4-10-57.png)

### rejected-4-11-03.png

![rejected-4-11-03.png](../assets/81/81fdf92d36c87e119a7b77a6ec966f1d8b992a0d991e90aab4df5426ecd5e768.png)

Live source: [versions/epsilon/art/source/round-33-bandana-master/user-feedback/rejected-4-11-03.png](../../versions/epsilon/art/source/round-33-bandana-master/user-feedback/rejected-4-11-03.png)

### rejected-4-14-40.png

![rejected-4-14-40.png](../assets/a5/a5477c693255112a576fdac46f6cb6bf2c15e2c99e1256306561119ea6eb1233.png)

Live source: [versions/epsilon/art/source/round-33-bandana-master/user-feedback/rejected-4-14-40.png](../../versions/epsilon/art/source/round-33-bandana-master/user-feedback/rejected-4-14-40.png)

### rejected-4-14-43.png

![rejected-4-14-43.png](../assets/a6/a6708346d15f3220dd4842f91b3e8d39a92ece6f4111761f5c3112c501ee88da.png)

Live source: [versions/epsilon/art/source/round-33-bandana-master/user-feedback/rejected-4-14-43.png](../../versions/epsilon/art/source/round-33-bandana-master/user-feedback/rejected-4-14-43.png)

## Sources, prompts and reports

- [0002-shared-charlie-poses.md](../assets/b3/b330f3c3a01da68cde7dd0bec97006eaafbbb670e3ffaae8dca5dfc39e70930b.md.txt) — [docs/decisions/0002-shared-charlie-poses.md](../../docs/decisions/0002-shared-charlie-poses.md)
- [ART-DIRECTION.md](../assets/03/038bb7f17d29351633bb732a6fc2a0c7c5bf04318ee199a3cbe5292b073d54dc.md.txt) — [versions/epsilon/ART-DIRECTION.md](../../versions/epsilon/ART-DIRECTION.md)
- [COORDINATION.md](../assets/e6/e696902e2a2e950f4d3ec113f7eb9574e6e4ebdb073ffcbd8fcd5fa1755558df.md.txt) — [versions/epsilon/COORDINATION.md](../../versions/epsilon/COORDINATION.md)
- [PLAN.md](../assets/7d/7d7e310fac1d45f75547f6d34c3a69b2de22f8f47e5d95ef37c4a532327e8920.md.txt) — [versions/epsilon/PLAN.md](../../versions/epsilon/PLAN.md)
- [PRODUCTION.md](../assets/cf/cfdd98bebc95ec7cbba4a5a38e450a7f8c7d4d6414471436034a485975930fa3.md.txt) — [versions/epsilon/PRODUCTION.md](../../versions/epsilon/PRODUCTION.md)
- [README.md](../assets/0d/0d186b17af701e264b206433cb7bd9ede54230cc06435c8c48c3ffa4036cb8df.md.txt) — [versions/epsilon/README.md](../../versions/epsilon/README.md)
- [manifest.json](../assets/f4/f497b807f2c379f3aa8467d4f283f9d2e7c063caaad5a0d900fcc702f19f783e.json) — [versions/epsilon/art/exports/snake-bandana-v14/manifest.json](../../versions/epsilon/art/exports/snake-bandana-v14/manifest.json) · [versions/epsilon/art/previews/round-33-bandana-master/trial-registration-a/manifest.json](../../versions/epsilon/art/previews/round-33-bandana-master/trial-registration-a/manifest.json)
- [README.md](../assets/85/85aa7c360c9b1e91b50f42663b0584dadb7e1f19d758e9c2e49e835c7fec427a.md.txt) — [versions/epsilon/art/previews/round-33-bandana-master/README.md](../../versions/epsilon/art/previews/round-33-bandana-master/README.md)
- [bandana-turns-v14.json](../assets/6b/6b18e0d02d1a5585a07ec5429ad8a4cbc4412423566b0cd56df2673c30f5418f.json) — [versions/epsilon/art/previews/round-33-bandana-master/bandana-turns-v14.json](../../versions/epsilon/art/previews/round-33-bandana-master/bandana-turns-v14.json)
- [composite-blend-check-v14.json](../assets/3d/3d9f4f38f1f93506e5d4babb1aed287658fcd563f761f93da9a3289b68f61e64.json) — [versions/epsilon/art/previews/round-33-bandana-master/composite-blend-check-v14.json](../../versions/epsilon/art/previews/round-33-bandana-master/composite-blend-check-v14.json)
- [early-native-native-checks-v14.json](../assets/be/bebb616d00228003068951e6d10f505176856b5a408b0c593ac9ab5d31f4f6d1.json) — [versions/epsilon/art/previews/round-33-bandana-master/early-native-native-checks-v14.json](../../versions/epsilon/art/previews/round-33-bandana-master/early-native-native-checks-v14.json)
- [test_arena_motion_path.txt](../assets/ca/caad46270db45f71650b29822af27de4b883e50029fbbf6bc62da581f39d679f.txt) — [versions/epsilon/art/previews/round-33-bandana-master/engine-checks/test_arena_motion_path.txt](../../versions/epsilon/art/previews/round-33-bandana-master/engine-checks/test_arena_motion_path.txt)
- [test_arena_motion_review.txt](../assets/4c/4c21a9c6754c268f35033987e9d7eeb2c96b61ab5d4305f765cdda228561a7dc.txt) — [versions/epsilon/art/previews/round-33-bandana-master/engine-checks/test_arena_motion_review.txt](../../versions/epsilon/art/previews/round-33-bandana-master/engine-checks/test_arena_motion_review.txt)
- [test_arena_review.txt](../assets/a1/a1118e21c6e43a264aa5b9200fd3f350014f7e4c919492d0343af90528767e53.txt) — [versions/epsilon/art/previews/round-33-bandana-master/engine-checks/test_arena_review.txt](../../versions/epsilon/art/previews/round-33-bandana-master/engine-checks/test_arena_review.txt)
- [test_arena_review_v2.txt](../assets/8b/8b1512c2e251f06738cbd6c7520a4b4aaff6a406f0c8c6dce44ec97ef335b435.txt) — [versions/epsilon/art/previews/round-33-bandana-master/engine-checks/test_arena_review_v2.txt](../../versions/epsilon/art/previews/round-33-bandana-master/engine-checks/test_arena_review_v2.txt)
- [test_arena_review_v3.txt](../assets/a1/a15d8583b790961dbd65196274357156e58bde244a398b418c2e86e25fff700a.txt) — [versions/epsilon/art/previews/round-33-bandana-master/engine-checks/test_arena_review_v3.txt](../../versions/epsilon/art/previews/round-33-bandana-master/engine-checks/test_arena_review_v3.txt)
- [test_arena_review_v4.txt](../assets/69/69eb863d9e09ed5b0895a81e3320a12dcad7d7d3939954b20df251f8fc96f114.txt) — [versions/epsilon/art/previews/round-33-bandana-master/engine-checks/test_arena_review_v4.txt](../../versions/epsilon/art/previews/round-33-bandana-master/engine-checks/test_arena_review_v4.txt)
- [test_coordinated_head.txt](../assets/9b/9b21b7d066a2d46b3c1bc2df1ba5ddadc433d7abada4d9c5c93c9dbd9136de40.txt) — [versions/epsilon/art/previews/round-33-bandana-master/engine-checks/test_coordinated_head.txt](../../versions/epsilon/art/previews/round-33-bandana-master/engine-checks/test_coordinated_head.txt)
- [test_coordination.txt](../assets/31/3151a7317a6f532c72dd9129239b4557decf43704ae16a98cb4e4e8f93f26a3d.txt) — [versions/epsilon/art/previews/round-33-bandana-master/engine-checks/test_coordination.txt](../../versions/epsilon/art/previews/round-33-bandana-master/engine-checks/test_coordination.txt)
- [test_directional_review.txt](../assets/45/45fd29b435eb259aeb74dbb6de5fd55ddf949cd75eac180a0b613e1eee01e07b.txt) — [versions/epsilon/art/previews/round-33-bandana-master/engine-checks/test_directional_review.txt](../../versions/epsilon/art/previews/round-33-bandana-master/engine-checks/test_directional_review.txt)
- [test_food_library.txt](../assets/93/9384668ef34e892b94735256b173762aa7276664a18475c2ac096f00a0d0127e.txt) — [versions/epsilon/art/previews/round-33-bandana-master/engine-checks/test_food_library.txt](../../versions/epsilon/art/previews/round-33-bandana-master/engine-checks/test_food_library.txt)
- [test_reference_scene.txt](../assets/a3/a3ce54de4bbe7a5f2250dc8a21430e5ca91f95b38f9bb520bb47f5dc38f65999.txt) — [versions/epsilon/art/previews/round-33-bandana-master/engine-checks/test_reference_scene.txt](../../versions/epsilon/art/previews/round-33-bandana-master/engine-checks/test_reference_scene.txt)
- [test_snake_approved_head.txt](../assets/f4/f48bade6fb5e5fb8e06f2a141c9dd179f03fddfcc425282a6fe05827b7fee516.txt) — [versions/epsilon/art/previews/round-33-bandana-master/engine-checks/test_snake_approved_head.txt](../../versions/epsilon/art/previews/round-33-bandana-master/engine-checks/test_snake_approved_head.txt)
- [test_snake_motion_path.txt](../assets/52/525fb66bfac6bf9298052e20ace8e1f16e9007360552ced5ee50f2f75e1cab35.txt) — [versions/epsilon/art/previews/round-33-bandana-master/engine-checks/test_snake_motion_path.txt](../../versions/epsilon/art/previews/round-33-bandana-master/engine-checks/test_snake_motion_path.txt)
- [test_snake_rig.txt](../assets/96/963ec603399883d9575fd246b5e48610cc03a5ed616d92f1311fe23b040a4788.txt) — [versions/epsilon/art/previews/round-33-bandana-master/engine-checks/test_snake_rig.txt](../../versions/epsilon/art/previews/round-33-bandana-master/engine-checks/test_snake_rig.txt)
- [test_snake_skin_cloth.txt](../assets/aa/aab240db511ff3282b650135380ccc1c447afad554a29dc8c8938e9d7262ef2b.txt) — [versions/epsilon/art/previews/round-33-bandana-master/engine-checks/test_snake_skin_cloth.txt](../../versions/epsilon/art/previews/round-33-bandana-master/engine-checks/test_snake_skin_cloth.txt)
- [test_sprite_lab.txt](../assets/a5/a5dfde1f1b25a3209ae9b017d299fcfd8d1ffb3c32f3d3df568bc746242511e8.txt) — [versions/epsilon/art/previews/round-33-bandana-master/engine-checks/test_sprite_lab.txt](../../versions/epsilon/art/previews/round-33-bandana-master/engine-checks/test_sprite_lab.txt)
- [test_web_review.txt](../assets/41/419c2c8d40088c74a76ea351cc0acdf98fcda4deb533c7e6c4787d6aa8b40c49.txt) — [versions/epsilon/art/previews/round-33-bandana-master/engine-checks/test_web_review.txt](../../versions/epsilon/art/previews/round-33-bandana-master/engine-checks/test_web_review.txt)
- [export-checks-v14.json](../assets/4a/4a3e28fbc55915d4ebdb78ba9b8fac25e6fd759236891403dac98f7e17aa6061.json) — [versions/epsilon/art/previews/round-33-bandana-master/export-checks-v14.json](../../versions/epsilon/art/previews/round-33-bandana-master/export-checks-v14.json)
- [factory-tool-tests.txt](../assets/38/389fe55f9869994c60968b17b0dfe33c97f660c1699c2de56a7f93f3edc122de.txt) — [versions/epsilon/art/previews/round-33-bandana-master/factory-tool-tests.txt](../../versions/epsilon/art/previews/round-33-bandana-master/factory-tool-tests.txt)
- [history-tool-tests.txt](../assets/9d/9d605036133295df320c55d25207790bd7275ad8707742a36b99346d2ef5bfd9.txt) — [versions/epsilon/art/previews/round-33-bandana-master/history-tool-tests.txt](../../versions/epsilon/art/previews/round-33-bandana-master/history-tool-tests.txt)
- [native-checks-v14.json](../assets/b6/b6c3d259fc6965074c0bc7c4a41873d4502cc2ee64a75f66314300132fed556c.json) — [versions/epsilon/art/previews/round-33-bandana-master/native-checks-v14.json](../../versions/epsilon/art/previews/round-33-bandana-master/native-checks-v14.json)
- [neck-checks-after-v14.json](../assets/57/5760ac679ba0bf3feee102111b2581dd22fa84580708b63cf3d2e91d089d7611.json) — [versions/epsilon/art/previews/round-33-bandana-master/neck-checks-after-v14.json](../../versions/epsilon/art/previews/round-33-bandana-master/neck-checks-after-v14.json) · [versions/epsilon/art/previews/round-33-bandana-master/neck-checks-before-v14.json](../../versions/epsilon/art/previews/round-33-bandana-master/neck-checks-before-v14.json) · [versions/epsilon/art/previews/round-33-bandana-master/neck-checks-throat-v14.json](../../versions/epsilon/art/previews/round-33-bandana-master/neck-checks-throat-v14.json)
- [neck-checks-final-v14.json](../assets/27/27c90c60623abba8341bf231886e8cef9a5e2c77ad96e8b0edc609844cb5dc3e.json) — [versions/epsilon/art/previews/round-33-bandana-master/neck-checks-final-v14.json](../../versions/epsilon/art/previews/round-33-bandana-master/neck-checks-final-v14.json)
- [neck-checks-fitted-v14.json](../assets/1f/1f19b8618921e40bb171d0c0170cbf17971ab70935559135b869c6c4bb73cd38.json) — [versions/epsilon/art/previews/round-33-bandana-master/neck-checks-fitted-v14.json](../../versions/epsilon/art/previews/round-33-bandana-master/neck-checks-fitted-v14.json)
- [neck-checks-lower-edge-v14.json](../assets/f2/f2296cd2cb302484a51234890c78e51d1b9140f2344142db0746e5f17af5cebb.json) — [versions/epsilon/art/previews/round-33-bandana-master/neck-checks-lower-edge-v14.json](../../versions/epsilon/art/previews/round-33-bandana-master/neck-checks-lower-edge-v14.json)
- [neck-checks-verified-v14.json](../assets/ee/ee3b4c4af1e6726643c1aa28feca9dfc4214463a72c787a99dd07a4b2f29d6e3.json) — [versions/epsilon/art/previews/round-33-bandana-master/neck-checks-verified-v14.json](../../versions/epsilon/art/previews/round-33-bandana-master/neck-checks-verified-v14.json)
- [trial-a-export-checks-v14.json](../assets/d6/d6a3ee4b572cc30dd896618b7c8b8b6286a2a78743fdfde9bc14aa486cf68f10.json) — [versions/epsilon/art/previews/round-33-bandana-master/trial-a-export-checks-v14.json](../../versions/epsilon/art/previews/round-33-bandana-master/trial-a-export-checks-v14.json)
- [test_arena_motion_path.txt](../assets/e1/e12344943ed291bd6e0e68ffbd01208f7f829fb623e8b3b7919623a22af1f1bd.txt) — [versions/epsilon/art/previews/round-33-bandana-master/trial-blended-engine-checks/test_arena_motion_path.txt](../../versions/epsilon/art/previews/round-33-bandana-master/trial-blended-engine-checks/test_arena_motion_path.txt)
- [test_arena_motion_review.txt](../assets/9d/9d1f0216139019cba9fa1bccab193b14b3669d8af273146e795b9dd3dbbffba7.txt) — [versions/epsilon/art/previews/round-33-bandana-master/trial-blended-engine-checks/test_arena_motion_review.txt](../../versions/epsilon/art/previews/round-33-bandana-master/trial-blended-engine-checks/test_arena_motion_review.txt)
- [test_arena_review.txt](../assets/f5/f5f5fdf8af16fd44b4fb02debc239cb09cf4d95d65ecfc8802302c79fc0165d9.txt) — [versions/epsilon/art/previews/round-33-bandana-master/trial-blended-engine-checks/test_arena_review.txt](../../versions/epsilon/art/previews/round-33-bandana-master/trial-blended-engine-checks/test_arena_review.txt)
- [test_arena_review_v2.txt](../assets/9d/9d44bb253897ea2e1dd2bb4790f176bd39b7bde025315304e4d0be57411c7b9b.txt) — [versions/epsilon/art/previews/round-33-bandana-master/trial-blended-engine-checks/test_arena_review_v2.txt](../../versions/epsilon/art/previews/round-33-bandana-master/trial-blended-engine-checks/test_arena_review_v2.txt)
- [test_arena_review_v3.txt](../assets/f4/f4c2078e9eb38a40999d4b111efc174cb90bd791c42d197c763b32e022ac9db2.txt) — [versions/epsilon/art/previews/round-33-bandana-master/trial-blended-engine-checks/test_arena_review_v3.txt](../../versions/epsilon/art/previews/round-33-bandana-master/trial-blended-engine-checks/test_arena_review_v3.txt)
- [test_arena_review_v4.txt](../assets/91/91ed790cff20bf5366472186fd2a9b717b909e69da17b4fbd9daa9a24cdafb78.txt) — [versions/epsilon/art/previews/round-33-bandana-master/trial-blended-engine-checks/test_arena_review_v4.txt](../../versions/epsilon/art/previews/round-33-bandana-master/trial-blended-engine-checks/test_arena_review_v4.txt)
- [test_coordinated_head.txt](../assets/1a/1a0ca1fed7ce493e338bf373ef692a9e172b1070e20165f84c60dd131b27a98e.txt) — [versions/epsilon/art/previews/round-33-bandana-master/trial-blended-engine-checks/test_coordinated_head.txt](../../versions/epsilon/art/previews/round-33-bandana-master/trial-blended-engine-checks/test_coordinated_head.txt)
- [test_coordination.txt](../assets/57/57a3a8082a2c58594a899669e922fdc91f8ed6d47d1eb65312f9d1e5b79c6c5f.txt) — [versions/epsilon/art/previews/round-33-bandana-master/trial-blended-engine-checks/test_coordination.txt](../../versions/epsilon/art/previews/round-33-bandana-master/trial-blended-engine-checks/test_coordination.txt)
- [test_directional_review.txt](../assets/ae/aeba08d00459c4094069040e4789a1cde1916256baf507e301af49d6584605a0.txt) — [versions/epsilon/art/previews/round-33-bandana-master/trial-blended-engine-checks/test_directional_review.txt](../../versions/epsilon/art/previews/round-33-bandana-master/trial-blended-engine-checks/test_directional_review.txt)
- [test_food_library.txt](../assets/84/84fac069fe0d847e492b4475aafed5565dc3c4e5339f8a60b55f77b64f8d229a.txt) — [versions/epsilon/art/previews/round-33-bandana-master/trial-blended-engine-checks/test_food_library.txt](../../versions/epsilon/art/previews/round-33-bandana-master/trial-blended-engine-checks/test_food_library.txt)
- [test_reference_scene.txt](../assets/69/69f77257a0c01121b0aab13fb258f07ea5a170a60bd878c9ab95f3c3cc804643.txt) — [versions/epsilon/art/previews/round-33-bandana-master/trial-blended-engine-checks/test_reference_scene.txt](../../versions/epsilon/art/previews/round-33-bandana-master/trial-blended-engine-checks/test_reference_scene.txt)
- [test_snake_approved_head.txt](../assets/52/52ad5718642905539489d50313f58e0fb9b7e983b249acd40422ae5744d1002e.txt) — [versions/epsilon/art/previews/round-33-bandana-master/trial-blended-engine-checks/test_snake_approved_head.txt](../../versions/epsilon/art/previews/round-33-bandana-master/trial-blended-engine-checks/test_snake_approved_head.txt)
- [test_snake_motion_path.txt](../assets/75/75fd7ec38246b8d40b5b11d427f7030c982fe535cc17eb01854732222aca605c.txt) — [versions/epsilon/art/previews/round-33-bandana-master/trial-blended-engine-checks/test_snake_motion_path.txt](../../versions/epsilon/art/previews/round-33-bandana-master/trial-blended-engine-checks/test_snake_motion_path.txt)
- [test_snake_rig.txt](../assets/e2/e259e3e2b8af316fd1c71c25571556fefd1cb3fec4853ae4f8f21ae081811091.txt) — [versions/epsilon/art/previews/round-33-bandana-master/trial-blended-engine-checks/test_snake_rig.txt](../../versions/epsilon/art/previews/round-33-bandana-master/trial-blended-engine-checks/test_snake_rig.txt)
- [test_snake_skin_cloth.txt](../assets/e6/e68f06758e895cbbfbf2fe02e52069a33f8c4053440ac97e8e1016b523e8d69b.txt) — [versions/epsilon/art/previews/round-33-bandana-master/trial-blended-engine-checks/test_snake_skin_cloth.txt](../../versions/epsilon/art/previews/round-33-bandana-master/trial-blended-engine-checks/test_snake_skin_cloth.txt)
- [test_sprite_lab.txt](../assets/fa/fac93916339d4d4d6d2be38255e7a538b7a07586bc32fcaf135c605f7ce12b05.txt) — [versions/epsilon/art/previews/round-33-bandana-master/trial-blended-engine-checks/test_sprite_lab.txt](../../versions/epsilon/art/previews/round-33-bandana-master/trial-blended-engine-checks/test_sprite_lab.txt)
- [test_web_review.txt](../assets/fe/fea56337620e71c5608460454e4001ff8f2b84a56b50a1e9d9bc841309bcfb81.txt) — [versions/epsilon/art/previews/round-33-bandana-master/trial-blended-engine-checks/test_web_review.txt](../../versions/epsilon/art/previews/round-33-bandana-master/trial-blended-engine-checks/test_web_review.txt)
- [trial-blended-native-checks-v14.json](../assets/70/705f6204191b1f182d8098dd6206ba86983a7275d4e2f6489aeeb369cb4851f5.json) — [versions/epsilon/art/previews/round-33-bandana-master/trial-blended-native-checks-v14.json](../../versions/epsilon/art/previews/round-33-bandana-master/trial-blended-native-checks-v14.json)
- [bandana-blended-trial-v14.json](../assets/f4/f4e9b4db1c3490df353216ec7cdbb9be64607db4b5861ea3d5257f1fa163dd49.json) — [versions/epsilon/art/previews/round-33-bandana-master/trial-blended/bandana-blended-trial-v14.json](../../versions/epsilon/art/previews/round-33-bandana-master/trial-blended/bandana-blended-trial-v14.json)
- [master-v14.prompt.txt](../assets/bb/bb7f6b636d5069b7205557b68a230da1d42cba7d3580cdded89e25cd96132f1a.txt) — [versions/epsilon/art/source/round-33-bandana-master/master-v14.prompt.txt](../../versions/epsilon/art/source/round-33-bandana-master/master-v14.prompt.txt)
- [template-v14.json](../assets/21/21c30d72437cf158705ab0d5708444ca39332d481c074a6f67e13e8e64edce71.json) — [versions/epsilon/art/source/round-33-bandana-master/template-v14.json](../../versions/epsilon/art/source/round-33-bandana-master/template-v14.json)
- [snake_neck.gdshader](../assets/9a/9a8fd289202e0f083c05217193b45006956a839294fc8990ba0d15dc718f48a2.gdshader) — [versions/epsilon/presentation/snake_neck.gdshader](../../versions/epsilon/presentation/snake_neck.gdshader)
- [snake_rig.gd](../assets/98/9852e8f5b8eedd9b52b3bca8f6d424fcc471211098a7b2147c6e8c486275b1f6.gd) — [versions/epsilon/presentation/snake_rig.gd](../../versions/epsilon/presentation/snake_rig.gd)
- [snake_skin.gdshader](../assets/a5/a54030fb9777154aa501db25949a574afab16ddc5af020074bb3add1ac8211eb.gdshader) — [versions/epsilon/presentation/snake_skin.gdshader](../../versions/epsilon/presentation/snake_skin.gdshader)
- [snake_skin_palette.gdshaderinc](../assets/df/dfc98ff878b064b1ca008f6410d914e9c01bcbc7481548de5d23a9f5b0eac22d.gdshaderinc) — [versions/epsilon/presentation/snake_skin_palette.gdshaderinc](../../versions/epsilon/presentation/snake_skin_palette.gdshaderinc)
- [capture_bandana_master.gd](../assets/4f/4f72fe458f41e0aebb34bae930ede231f4a8da531031ada63f89c3714ae19af9.gd) — [versions/epsilon/tests/capture_bandana_master.gd](../../versions/epsilon/tests/capture_bandana_master.gd)
- [capture_bandana_master_blend.gd](../assets/69/6928c3e16886516ba5419adf48052a9bbdbe6deea6f99b1868d60a452910c3d5.gd) — [versions/epsilon/tests/capture_bandana_master_blend.gd](../../versions/epsilon/tests/capture_bandana_master_blend.gd)
- [capture_bandana_master_neck.gd](../assets/bc/bc5bdf73b9536c4c05fa585283d99ee86a1b5ae7e3df22f418324e50ab059475.gd) — [versions/epsilon/tests/capture_bandana_master_neck.gd](../../versions/epsilon/tests/capture_bandana_master_neck.gd)
- [test_snake_approved_head.gd](../assets/9a/9aa116d1d146ac95841f414820fcd4070c0613981eef05e5133cf9091e8b7e50.gd) — [versions/epsilon/tests/test_snake_approved_head.gd](../../versions/epsilon/tests/test_snake_approved_head.gd)
- [test_snake_rig.gd](../assets/28/28fc4f45fe5e35803da5fadc4acf0ddb026d166ba5b5f3a84e1d797e17959e67.gd) — [versions/epsilon/tests/test_snake_rig.gd](../../versions/epsilon/tests/test_snake_rig.gd)
- [test_snake_skin_cloth.gd](../assets/13/13689e340ecfb6260ff86bfa4c88975574e40da6f533912a0b7a5b74ae6892d6.gd) — [versions/epsilon/tests/test_snake_skin_cloth.gd](../../versions/epsilon/tests/test_snake_skin_cloth.gd)
- [pack_bandana_master.gd](../assets/62/62362e26c14b77a85480ce4f7b40811a8f820e0d3219e452ec53b65aceaf4050.gd) — [versions/epsilon/tools/pack_bandana_master.gd](../../versions/epsilon/tools/pack_bandana_master.gd)
- [prepare_bandana_master.gd](../assets/b1/b141e19666ffcc692458a5047b757b8173e85af5f3adf021bddb07fe72a69357.gd) — [versions/epsilon/tools/prepare_bandana_master.gd](../../versions/epsilon/tools/prepare_bandana_master.gd)
- [r21-14-snake-bandana-head-lock-v13.json](../assets/a3/a34cf76ba5b4f3af753fd46db2a6f088572963ab833f94f16569ce5328c0560c.json) — [history/entries/r21-14-snake-bandana-head-lock-v13.json](../entries/r21-14-snake-bandana-head-lock-v13.json)

## Related documentation

- [Current shared-pose review and reproduction](../../versions/epsilon/art/previews/round-33-bandana-master/README.md)
- [Shared-pose architecture decision](../../docs/decisions/0002-shared-charlie-poses.md)

## Archive record

279 source files, 249 distinct file contents. [Entry metadata](../entries/r21-15-snake-shared-bandana-master-v14.json) · [Snapshot hashes and provenance](../index.json)
