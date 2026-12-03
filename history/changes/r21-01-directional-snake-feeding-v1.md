# Directional snake v1: eight views, opening jaws and connected motion

[Main changelog](../../CHANGELOG.md) · [History guide](../README.md) · [Previous change](r21-01-biome-mechanism-preproduction.md) · [Next change](r21-02-snake-cloth-skin-v2.md)

Extend Charlie beyond the East-only study with eight painted head views, registered feeding poses, a deforming neck, rooted cloth tips, short bodies, queued growth and concurrent fixed digestive bulges.

Status: review pending. Change date: 2026-11-28.

Files first archived on 2026-11-28. This page displays immutable snapshots; source links open working files.

## What changed

Produce a new transparent directional and feeding source sheet with the built-in image-generation tool, preserving the exact prompt and untouched output. A deterministic Swift packer registers eight 144 by 144 head canvases, isolates seven opening jaws while protecting each upper head and fitted collar, retains the naturally occluded North crown, and extracts visible cloth tips, skin masks, mouth masks and measured sockets. New generated artwork is a continuation for review; the approved fixed East artwork remains untouched.

Add a general ordered cardinal route model and a separate native snake review. Three routes cover both turn orders and S bends, with initial one-, two-, three- and six-cell lengths and optional feeding. The rig maps each rear neck onto the common body path, corrects measured socket offsets and widths, moves cloth tips around their shared knot root, preserves tail material through growth and view changes, keeps the lower belly on West profiles and projects shadows south in world space. A 12 px hidden body overlap closes a diagonal extraction gap; quantizing the profile sign removes a transverse interpolation spike.

Accepted scripted food contacts remove each meal once, add 48 px by holding the tail while the head continues, queue overlapping growth holds and retain digestive bulges at distinct ordered rail occurrences. Pause, restart, seek, reduced motion and the stationary final hold share the same presentation state. Extend the English/French controls and update the plan and animation guides while preserving concurrent Web-proof and art-preparation documentation.

Independent review found and corrected unstable short-tail material coordinates, displaced diagonal sockets and the interpolated profile-sign spike. The full shared fifteen-suite Godot check passes on 4.6.3, and a targeted final rig rerun passes 1,081 actual mesh states. Native macOS evidence passes 27 states with no sampled centerline gaps or checked envelope spikes, including true short bodies without feeding, all turn midpoints, cardinal feeding and identical paused/stopped pixels. The final native recording contains 438 frames at 744 by 764 pixels and 24 fps for 18.250 seconds; the H.264 encoder reopens and verifies the file and decoded proof.

This implements a reviewable directional animation rig on deterministic presentation routes. Artistic approval, consistency at authored view boundaries, a fully inbetweened jaw cycle, arbitrary live steering, collision and wall clearance, portal breaks, impact/death art, bandana customization and real-phone validation remain open. The separate representative Web task is not replaced or claimed by this delivery. A restricted encoder run could not access H.264 services; rerunning the existing encoder outside the sandbox succeeded.

## Verification

PASS: registered art export/readback and protected pixels; fifteen Godot 4.6.3 suites; final 1,081-state rig regression; 27 native captures with continuous sampled coverage, no checked body-envelope spikes and identical paused/stopped pixels; French catalogue/placeholder coverage for 16 messages; 438-frame H.264 file dimensions, 24 fps, 18.250 s duration and decoded proof. New artistic approval, fully inbetweened jaws, live gameplay/collision/portal integration, customization and phone verification remain pending. PASS: history build and scoped factory gate, including global immutable snapshots, generated documents and documentation links. The initial gate was temporarily blocked by the concurrent Web guide link; it passes after that task supplied its guide.

```sh
# Working directory: epsilon
swiftc -O -module-cache-path /tmp/sinaps-swift-module-cache tools/pack_snake_rig.swift -o /tmp/sinaps-pack-snake-rig
# Working directory: epsilon
/tmp/sinaps-pack-snake-rig
SINAPS_CHECK_REPORT_DIR=epsilon/art/exports/engine-validation/snake-v1 epsilon/tools/check_godot.sh
epsilon/tools/godot.sh --headless --path epsilon --quit-after 600 --script res://tests/test_snake_rig.gd > epsilon/art/exports/engine-validation/snake-v1/test_snake_rig.txt 2>&1
SINAPS_SNAKE_FRAMES=/tmp/sinaps-snake-motion-v1-final epsilon/tools/godot.sh --path epsilon --resolution 1200x900 --script res://tests/capture_snake_review.gd --audio-driver Dummy -- --record
# Working directory: epsilon
swift -module-cache-path /tmp/sinaps-swift-module-cache tools/encode_coordination_video.swift /tmp/sinaps-snake-motion-v1-final art/previews/round-21-snake/snake-motion-v1.mp4 24
python3 history/tools/history.py build
python3 tools/factory.py verify --session snake-directional-motion-v1
```

## Videos

### snake-motion-v1.mp4

<video controls preload="metadata" src="../assets/00/0056468d25305428bedc45db902032b3dc4a0d73caf674795f0911d5b891260a.mp4" poster="../assets/b8/b8ff0bd57d1c30a22bd7593d01403d94a258f2a27d27a9b18104a13e53991723.png"></video>

[Open video](../assets/00/0056468d25305428bedc45db902032b3dc4a0d73caf674795f0911d5b891260a.mp4)

Live source: [versions/epsilon/art/previews/round-21-snake/snake-motion-v1.mp4](../../versions/epsilon/art/previews/round-21-snake/snake-motion-v1.mp4)

## Images and artwork

### cloth-e.png

![cloth-e.png](../assets/cd/cd1325528a20a2be0002577abc1f109aa179e21cd97a1a5377805067036c9965.png)

Live source: [versions/epsilon/art/exports/snake-rig-v1/cloth-e.png](../../versions/epsilon/art/exports/snake-rig-v1/cloth-e.png)

### cloth-n.png

![cloth-n.png](../assets/e8/e8b5b594da3e92675e8200aaae1616b2d32b322d361ccc5d2ea795632f0fd410.png)

Live source: [versions/epsilon/art/exports/snake-rig-v1/cloth-n.png](../../versions/epsilon/art/exports/snake-rig-v1/cloth-n.png)

### cloth-ne.png

![cloth-ne.png](../assets/ff/ff3959453a66aacc72d3a5e15d60cd7864e4bf9dbb8d5a130e6bd9bbd6e8eda1.png)

Live source: [versions/epsilon/art/exports/snake-rig-v1/cloth-ne.png](../../versions/epsilon/art/exports/snake-rig-v1/cloth-ne.png)

### cloth-nw.png

![cloth-nw.png](../assets/7f/7faaf9bd5c3a00efc542983da8d348a975a6c21ec9059ad9a3acbde29fb6f26c.png)

Live source: [versions/epsilon/art/exports/snake-rig-v1/cloth-nw.png](../../versions/epsilon/art/exports/snake-rig-v1/cloth-nw.png)

### cloth-s.png

![cloth-s.png](../assets/78/7805f8b89d9f45a9a7116cc14e108532b7cf50b59be39035777f84b8f7d8172c.png)

Live source: [versions/epsilon/art/exports/snake-rig-v1/cloth-s.png](../../versions/epsilon/art/exports/snake-rig-v1/cloth-s.png)

### cloth-se.png

![cloth-se.png](../assets/22/22afe44e7d292e16247799679e894d241e8aef2cd588479516cbd45151ef2755.png)

Live source: [versions/epsilon/art/exports/snake-rig-v1/cloth-se.png](../../versions/epsilon/art/exports/snake-rig-v1/cloth-se.png)

### cloth-sw.png

![cloth-sw.png](../assets/5e/5e265ebbca3213f366ff4e81aa8c25cc27bc195bfb8a396253c173fc46ed4ac2.png)

Live source: [versions/epsilon/art/exports/snake-rig-v1/cloth-sw.png](../../versions/epsilon/art/exports/snake-rig-v1/cloth-sw.png)

### cloth-w.png

![cloth-w.png](../assets/e5/e55b619da8f20069ca550bdb66846da6f6c48b02775159b1faff2d6f04f4be8f.png)

Live source: [versions/epsilon/art/exports/snake-rig-v1/cloth-w.png](../../versions/epsilon/art/exports/snake-rig-v1/cloth-w.png)

### head-e-closed.png

![head-e-closed.png](../assets/5b/5ba2c556d99876193dc5a344cc6c67d98c5e7210c81f519c999b5c69b12a3c55.png)

Live source: [versions/epsilon/art/exports/snake-rig-v1/head-e-closed.png](../../versions/epsilon/art/exports/snake-rig-v1/head-e-closed.png)

### head-e-open.png

![head-e-open.png](../assets/82/82b1b847d78f3a0d12d13765114d7eeddbbeb31a9427bd1177b26cb1c5f82b48.png)

Live source: [versions/epsilon/art/exports/snake-rig-v1/head-e-open.png](../../versions/epsilon/art/exports/snake-rig-v1/head-e-open.png)

### head-n-closed.png

![head-n-closed.png](../assets/48/484278535996d3f38b9a8cb8f23d0da15dfa9481125544d533dbaa0719fb51ab.png)

Live source: [versions/epsilon/art/exports/snake-rig-v1/head-n-closed.png](../../versions/epsilon/art/exports/snake-rig-v1/head-n-closed.png) · [versions/epsilon/art/exports/snake-rig-v1/head-n-open.png](../../versions/epsilon/art/exports/snake-rig-v1/head-n-open.png)

### head-ne-closed.png

![head-ne-closed.png](../assets/87/87da67c39d44c04ff057cbafdb4efb47d31da29fd24ce162064a86bff17a0c80.png)

Live source: [versions/epsilon/art/exports/snake-rig-v1/head-ne-closed.png](../../versions/epsilon/art/exports/snake-rig-v1/head-ne-closed.png)

### head-ne-open.png

![head-ne-open.png](../assets/1f/1f9821c1030e185240ad83f601be67f5907b19bba649d08f8518a0701dd45b95.png)

Live source: [versions/epsilon/art/exports/snake-rig-v1/head-ne-open.png](../../versions/epsilon/art/exports/snake-rig-v1/head-ne-open.png)

### head-nw-closed.png

![head-nw-closed.png](../assets/1c/1cc5c3f5ebbddc3a00ea0050af2bb4c5d28fa0619622fc1c1e21f8b0b47e862b.png)

Live source: [versions/epsilon/art/exports/snake-rig-v1/head-nw-closed.png](../../versions/epsilon/art/exports/snake-rig-v1/head-nw-closed.png)

### head-nw-open.png

![head-nw-open.png](../assets/2e/2ed4106569b9cf5dd0dcac2ef766d5dea281f15acb2cbe6fb0e73acfbc67d537.png)

Live source: [versions/epsilon/art/exports/snake-rig-v1/head-nw-open.png](../../versions/epsilon/art/exports/snake-rig-v1/head-nw-open.png)

### head-s-closed.png

![head-s-closed.png](../assets/c7/c70cc1ffce365c4ac681ccddc3044b4f883e01b6078cb3195783c6771e810969.png)

Live source: [versions/epsilon/art/exports/snake-rig-v1/head-s-closed.png](../../versions/epsilon/art/exports/snake-rig-v1/head-s-closed.png)

### head-s-open.png

![head-s-open.png](../assets/94/942cf5ade07e08ccf458e45154521a7d03632ad0338b8a7d5af785872d284181.png)

Live source: [versions/epsilon/art/exports/snake-rig-v1/head-s-open.png](../../versions/epsilon/art/exports/snake-rig-v1/head-s-open.png)

### head-se-closed.png

![head-se-closed.png](../assets/c3/c3d16f983853028c35779792bf04d0416d57a8995a96991d6d57ee3ebc3ec6b4.png)

Live source: [versions/epsilon/art/exports/snake-rig-v1/head-se-closed.png](../../versions/epsilon/art/exports/snake-rig-v1/head-se-closed.png)

### head-se-open.png

![head-se-open.png](../assets/b6/b6c8e2bb59a681ca8533ff1dc9ce31d953c4062cd4d49de2ee26059bad0b3292.png)

Live source: [versions/epsilon/art/exports/snake-rig-v1/head-se-open.png](../../versions/epsilon/art/exports/snake-rig-v1/head-se-open.png)

### head-sw-closed.png

![head-sw-closed.png](../assets/a7/a7e44d4aea7913c4ca6acea706b46f4b63242480186438b3805ae75b3a907333.png)

Live source: [versions/epsilon/art/exports/snake-rig-v1/head-sw-closed.png](../../versions/epsilon/art/exports/snake-rig-v1/head-sw-closed.png)

### head-sw-open.png

![head-sw-open.png](../assets/3e/3e344b92cb9769ec0af3d4c77998e7e6766b4220ddc831e407f5fdaece0dc820.png)

Live source: [versions/epsilon/art/exports/snake-rig-v1/head-sw-open.png](../../versions/epsilon/art/exports/snake-rig-v1/head-sw-open.png)

### head-w-closed.png

![head-w-closed.png](../assets/3a/3a9bbc635b01790c6cb8b57b0ddaea3e0b49ccbd0e5dc8cb873d439c8883b0f9.png)

Live source: [versions/epsilon/art/exports/snake-rig-v1/head-w-closed.png](../../versions/epsilon/art/exports/snake-rig-v1/head-w-closed.png)

### head-w-open.png

![head-w-open.png](../assets/76/76c1a012dbac5c7fea1a70599c1271ac795d355eb16d56b6e2c8f935cd682d76.png)

Live source: [versions/epsilon/art/exports/snake-rig-v1/head-w-open.png](../../versions/epsilon/art/exports/snake-rig-v1/head-w-open.png)

### mouth-e.png

![mouth-e.png](../assets/6f/6f4cdd9e60286cabfb0468129e7b40c6f5c9e0f1a0a899a70395816306e3acb0.png)

Live source: [versions/epsilon/art/exports/snake-rig-v1/mouth-e.png](../../versions/epsilon/art/exports/snake-rig-v1/mouth-e.png)

### mouth-n.png

![mouth-n.png](../assets/ff/ff93fa749db6e810a4df2991937a0571b06e4fc341245286b2b00e517e4911ae.png)

Live source: [versions/epsilon/art/exports/snake-rig-v1/mouth-n.png](../../versions/epsilon/art/exports/snake-rig-v1/mouth-n.png)

### mouth-ne.png

![mouth-ne.png](../assets/8f/8feb87d952d6d60ebe4d060558313571efef572d05b6ae85daa7e920999655f4.png)

Live source: [versions/epsilon/art/exports/snake-rig-v1/mouth-ne.png](../../versions/epsilon/art/exports/snake-rig-v1/mouth-ne.png)

### mouth-nw.png

![mouth-nw.png](../assets/d5/d56fc89a0487eae5ce6519ff7a4ade11e0584e1a0cef672ac879a78e03859796.png)

Live source: [versions/epsilon/art/exports/snake-rig-v1/mouth-nw.png](../../versions/epsilon/art/exports/snake-rig-v1/mouth-nw.png)

### mouth-s.png

![mouth-s.png](../assets/0b/0b6959af7d2fbfbda0e33d7902a239d9662087e38c7e339a780a9998034cb7bf.png)

Live source: [versions/epsilon/art/exports/snake-rig-v1/mouth-s.png](../../versions/epsilon/art/exports/snake-rig-v1/mouth-s.png)

### mouth-se.png

![mouth-se.png](../assets/f9/f981089773c64289c5f34b5aaca57785062a754de60b13d70f6d0f5dffd4680d.png)

Live source: [versions/epsilon/art/exports/snake-rig-v1/mouth-se.png](../../versions/epsilon/art/exports/snake-rig-v1/mouth-se.png)

### mouth-sw.png

![mouth-sw.png](../assets/e8/e8af150182e4d53636d09466bed9f2f6cb77c3461cee5809a89a2b8755596fa8.png)

Live source: [versions/epsilon/art/exports/snake-rig-v1/mouth-sw.png](../../versions/epsilon/art/exports/snake-rig-v1/mouth-sw.png)

### mouth-w.png

![mouth-w.png](../assets/6e/6ee7aa78ade23f599fea2e0a762dd496f0d2c6ad416d331dddda4422f8429ca8.png)

Live source: [versions/epsilon/art/exports/snake-rig-v1/mouth-w.png](../../versions/epsilon/art/exports/snake-rig-v1/mouth-w.png)

### skin-e.png

![skin-e.png](../assets/ff/ff35f60b0e0c2bd0cda0773a7b449de14aaf3d91f92338899de6c8477fd73698.png)

Live source: [versions/epsilon/art/exports/snake-rig-v1/skin-e.png](../../versions/epsilon/art/exports/snake-rig-v1/skin-e.png)

### skin-n.png

![skin-n.png](../assets/b7/b7abbd5c1633a024243846f5eec74e2115c85294c9ed9af5aa70e015ddaf880b.png)

Live source: [versions/epsilon/art/exports/snake-rig-v1/skin-n.png](../../versions/epsilon/art/exports/snake-rig-v1/skin-n.png)

### skin-ne.png

![skin-ne.png](../assets/b5/b5473e4d872d38db1999dea8791795c197fcb38ea1908851e9d659f878431b65.png)

Live source: [versions/epsilon/art/exports/snake-rig-v1/skin-ne.png](../../versions/epsilon/art/exports/snake-rig-v1/skin-ne.png)

### skin-nw.png

![skin-nw.png](../assets/81/81ffe31d589f3469ce4c79fab4ae36f9fb4a4465b123dda96225956dd819689b.png)

Live source: [versions/epsilon/art/exports/snake-rig-v1/skin-nw.png](../../versions/epsilon/art/exports/snake-rig-v1/skin-nw.png)

### skin-s.png

![skin-s.png](../assets/7e/7e88171e777739d6fc2a65c8754ea87c65fb31cd2ff686cd50b1d370c067c18a.png)

Live source: [versions/epsilon/art/exports/snake-rig-v1/skin-s.png](../../versions/epsilon/art/exports/snake-rig-v1/skin-s.png)

### skin-se.png

![skin-se.png](../assets/bb/bb30b3fe9a73651dd9af5bfb78df926ec39d1922c9d1c9263cfcaad059c92052.png)

Live source: [versions/epsilon/art/exports/snake-rig-v1/skin-se.png](../../versions/epsilon/art/exports/snake-rig-v1/skin-se.png)

### skin-sw.png

![skin-sw.png](../assets/66/6625ee7876e64857d36099d82c9e21bc855cdf6b7919f7d2d2561b60364d51b1.png)

Live source: [versions/epsilon/art/exports/snake-rig-v1/skin-sw.png](../../versions/epsilon/art/exports/snake-rig-v1/skin-sw.png)

### skin-w.png

![skin-w.png](../assets/a7/a7ebe373e7177679ddf9f700f28cb8c44da426f1ea3e571b2aaef08e929ad2ff.png)

Live source: [versions/epsilon/art/exports/snake-rig-v1/skin-w.png](../../versions/epsilon/art/exports/snake-rig-v1/skin-w.png)

### anticipation-v1.png

![anticipation-v1.png](../assets/24/24cb9a3dee6b5ec7d9ea78c4f6e6ec8e1842f0800a065a989f5004be8526bb64.png)

Live source: [versions/epsilon/art/previews/round-21-snake/anticipation-v1.png](../../versions/epsilon/art/previews/round-21-snake/anticipation-v1.png)

### atlas-directions-v1.png

![atlas-directions-v1.png](../assets/3a/3ae58111258d805924f63e7de4691d52666b4b46157e6fa3e8fc8e02df895d0c.png)

Live source: [versions/epsilon/art/previews/round-21-snake/atlas-directions-v1.png](../../versions/epsilon/art/previews/round-21-snake/atlas-directions-v1.png)

### bite-v1.png

![bite-v1.png](../assets/9d/9ddbf3e9271bf6e48055fbdd4d5fc3de4c8da9d3e6c7f27c87456626f8730333.png)

Live source: [versions/epsilon/art/previews/round-21-snake/bite-v1.png](../../versions/epsilon/art/previews/round-21-snake/bite-v1.png) · [versions/epsilon/art/previews/round-21-snake/route-0-feeding-0-v1.png](../../versions/epsilon/art/previews/round-21-snake/route-0-feeding-0-v1.png)

### growth-v1.png

![growth-v1.png](../assets/bb/bbae2ff487ba447fb88cb202a386a8a88c77431e5fd11a91e52f7741c3b70876.png)

Live source: [versions/epsilon/art/previews/round-21-snake/growth-v1.png](../../versions/epsilon/art/previews/round-21-snake/growth-v1.png)

### length-1-turn-v1.png

![length-1-turn-v1.png](../assets/1a/1a6dfdbd76b1c65ef1ea4802ee0fedd5edfeb43d78c7784bd15ee0e53c183d6c.png)

Live source: [versions/epsilon/art/previews/round-21-snake/length-1-turn-v1.png](../../versions/epsilon/art/previews/round-21-snake/length-1-turn-v1.png)

### length-2-turn-v1.png

![length-2-turn-v1.png](../assets/49/49ac31027d6325d7fd6d5f6f67301fb252146f329709eccf7e236a2f34f137e3.png)

Live source: [versions/epsilon/art/previews/round-21-snake/length-2-turn-v1.png](../../versions/epsilon/art/previews/round-21-snake/length-2-turn-v1.png)

### length-3-turn-v1.png

![length-3-turn-v1.png](../assets/ea/ea30c8ab3bb5d52c2bdf98c6d62b5247778b70a615d0916381e45886d29a99ec.png)

Live source: [versions/epsilon/art/previews/round-21-snake/length-3-turn-v1.png](../../versions/epsilon/art/previews/round-21-snake/length-3-turn-v1.png)

### length-6-turn-v1.png

![length-6-turn-v1.png](../assets/61/6141b24575c6b50d7139546b4965870279c9330529ec1a88130a0baab6bd1b53.png)

Live source: [versions/epsilon/art/previews/round-21-snake/length-6-turn-v1.png](../../versions/epsilon/art/previews/round-21-snake/length-6-turn-v1.png)

### recovery-v1.png

![recovery-v1.png](../assets/6c/6cf069b3527f0257d172e1ee5db422c4a412efa4a40f2cd3ab581a231e995953.png)

Live source: [versions/epsilon/art/previews/round-21-snake/recovery-v1.png](../../versions/epsilon/art/previews/round-21-snake/recovery-v1.png)

### route-0-feeding-1-v1.png

![route-0-feeding-1-v1.png](../assets/fa/fa83d3d9e7460c7c0cb31f0e840ea4dbd7e7fce067a385b8cfa7903021ef41c4.png)

Live source: [versions/epsilon/art/previews/round-21-snake/route-0-feeding-1-v1.png](../../versions/epsilon/art/previews/round-21-snake/route-0-feeding-1-v1.png)

### route-0-feeding-2-v1.png

![route-0-feeding-2-v1.png](../assets/bc/bcfb122ff54a5154201cd786ed3758b56f9e9467c71bffa459042460381d9cc0.png)

Live source: [versions/epsilon/art/previews/round-21-snake/route-0-feeding-2-v1.png](../../versions/epsilon/art/previews/round-21-snake/route-0-feeding-2-v1.png)

### route-0-feeding-3-v1.png

![route-0-feeding-3-v1.png](../assets/07/07b68afc3e1c4971066920595b22a83c8be95ae06cf258531a874a3b9f6e93c1.png)

Live source: [versions/epsilon/art/previews/round-21-snake/route-0-feeding-3-v1.png](../../versions/epsilon/art/previews/round-21-snake/route-0-feeding-3-v1.png)

### route-0-turn-0-v1.png

![route-0-turn-0-v1.png](../assets/f8/f87a0916d0cc21f61ec27789ba57da9837469a6ff86b40f518381dcd422fc942.png)

Live source: [versions/epsilon/art/previews/round-21-snake/route-0-turn-0-v1.png](../../versions/epsilon/art/previews/round-21-snake/route-0-turn-0-v1.png)

### route-0-turn-1-v1.png

![route-0-turn-1-v1.png](../assets/84/84a6a67bdc95241e77b6ce35ff60ed77d53594348db462aef3f25b9e320706f9.png)

Live source: [versions/epsilon/art/previews/round-21-snake/route-0-turn-1-v1.png](../../versions/epsilon/art/previews/round-21-snake/route-0-turn-1-v1.png)

### route-0-turn-2-v1.png

![route-0-turn-2-v1.png](../assets/52/525aaa6497d796156f4de15998d2d1eea850a7f18e20c7ebb6777c4e5b334faa.png)

Live source: [versions/epsilon/art/previews/round-21-snake/route-0-turn-2-v1.png](../../versions/epsilon/art/previews/round-21-snake/route-0-turn-2-v1.png)

### route-0-turn-3-v1.png

![route-0-turn-3-v1.png](../assets/ce/ce57b2f33671695672a2b2159cdf25654925dc450e565ea7775d2c4706f4f8be.png)

Live source: [versions/epsilon/art/previews/round-21-snake/route-0-turn-3-v1.png](../../versions/epsilon/art/previews/round-21-snake/route-0-turn-3-v1.png)

### route-1-feeding-0-v1.png

![route-1-feeding-0-v1.png](../assets/0d/0d9ee3d9f5dc214df50f47dd7ac21dd895fbb953d3ca712861705fea767663c5.png)

Live source: [versions/epsilon/art/previews/round-21-snake/route-1-feeding-0-v1.png](../../versions/epsilon/art/previews/round-21-snake/route-1-feeding-0-v1.png)

### route-1-feeding-1-v1.png

![route-1-feeding-1-v1.png](../assets/2e/2eb0f18e740810b065424db71f751f966b6ba6b223333fa4fb820e40a3545926.png)

Live source: [versions/epsilon/art/previews/round-21-snake/route-1-feeding-1-v1.png](../../versions/epsilon/art/previews/round-21-snake/route-1-feeding-1-v1.png)

### route-1-feeding-2-v1.png

![route-1-feeding-2-v1.png](../assets/f6/f68dcbd5bd12025f7599b5b8061e60f095e1c6c3f37ed7acf86c59e721aa3b73.png)

Live source: [versions/epsilon/art/previews/round-21-snake/route-1-feeding-2-v1.png](../../versions/epsilon/art/previews/round-21-snake/route-1-feeding-2-v1.png)

### route-1-feeding-3-v1.png

![route-1-feeding-3-v1.png](../assets/0c/0c3392982d971d8df1d416a6daa5ba1b45d594930526d268478a3a4a3631ba50.png)

Live source: [versions/epsilon/art/previews/round-21-snake/route-1-feeding-3-v1.png](../../versions/epsilon/art/previews/round-21-snake/route-1-feeding-3-v1.png)

### route-1-turn-0-v1.png

![route-1-turn-0-v1.png](../assets/75/7575297129be8ec3e6795bbc777a2285d962e742d2837c1d7f73d90e6ad51447.png)

Live source: [versions/epsilon/art/previews/round-21-snake/route-1-turn-0-v1.png](../../versions/epsilon/art/previews/round-21-snake/route-1-turn-0-v1.png)

### route-1-turn-1-v1.png

![route-1-turn-1-v1.png](../assets/3b/3bac6846e5faa60cd93a9cc2152031a670088300c239b3527961d8c2489010a7.png)

Live source: [versions/epsilon/art/previews/round-21-snake/route-1-turn-1-v1.png](../../versions/epsilon/art/previews/round-21-snake/route-1-turn-1-v1.png)

### route-1-turn-2-v1.png

![route-1-turn-2-v1.png](../assets/d9/d95d88ad6ef7270e1242bec2ab790859fe60ecd40a0237a00377401180b07881.png)

Live source: [versions/epsilon/art/previews/round-21-snake/route-1-turn-2-v1.png](../../versions/epsilon/art/previews/round-21-snake/route-1-turn-2-v1.png)

### route-1-turn-3-v1.png

![route-1-turn-3-v1.png](../assets/77/77c3e8017b088e880fba1229536a755eac59061eeb4b304fdbde431072bedf27.png)

Live source: [versions/epsilon/art/previews/round-21-snake/route-1-turn-3-v1.png](../../versions/epsilon/art/previews/round-21-snake/route-1-turn-3-v1.png)

### snake-motion-v1.proof.png

![snake-motion-v1.proof.png](../assets/b8/b8ff0bd57d1c30a22bd7593d01403d94a258f2a27d27a9b18104a13e53991723.png)

Live source: [versions/epsilon/art/previews/round-21-snake/snake-motion-v1.proof.png](../../versions/epsilon/art/previews/round-21-snake/snake-motion-v1.proof.png)

### start-v1.png

![start-v1.png](../assets/24/24fe311b28cd0da9d431609daff8b486664edbb28b7839582a6632de2af32364.png)

Live source: [versions/epsilon/art/previews/round-21-snake/start-v1.png](../../versions/epsilon/art/previews/round-21-snake/start-v1.png)

### stopped-early-v1.png

![stopped-early-v1.png](../assets/f7/f7616b60f5d42eb1bab0abbfc6871b7b54f3d1a7d4c1ef5889ed9f93e6f3f4ad.png)

Live source: [versions/epsilon/art/previews/round-21-snake/stopped-early-v1.png](../../versions/epsilon/art/previews/round-21-snake/stopped-early-v1.png) · [versions/epsilon/art/previews/round-21-snake/stopped-late-v1.png](../../versions/epsilon/art/previews/round-21-snake/stopped-late-v1.png)

### directional-feeding-v1.png

![directional-feeding-v1.png](../assets/a1/a172194e4172680bab27305df2baef0537c23ec02da2e1ab7c343a7a7217fedc.png)

Live source: [versions/epsilon/art/source/round-21-snake/directional-feeding-v1.png](../../versions/epsilon/art/source/round-21-snake/directional-feeding-v1.png)

## Sources, prompts and reports

- [ART-DIRECTION.md](../assets/2f/2f407c34102c8fd6f4f8bb6380e022328153b75d4095cac613fc08099b9b4872.md.txt) — [versions/epsilon/ART-DIRECTION.md](../../versions/epsilon/ART-DIRECTION.md)
- [COORDINATION.md](../assets/0a/0a7578c4615836299db6876969e2d70d4cfe405066d9fa3ffd058c6ec3c332c6.md.txt) — [versions/epsilon/COORDINATION.md](../../versions/epsilon/COORDINATION.md)
- [PLAN.md](../assets/dc/dc962b10deece707f9ece7d2ba776e6377b1c5cd11e37b6e2d4fb68e7710948b.md.txt) — [versions/epsilon/PLAN.md](../../versions/epsilon/PLAN.md)
- [PRODUCTION.md](../assets/f6/f6b4fc678b2de0bc1675d6fb7af8200f446f3894ad2696a9d03fc47b7c9259f5.md.txt) — [versions/epsilon/PRODUCTION.md](../../versions/epsilon/PRODUCTION.md)
- [README.md](../assets/6e/6ea56fce10a852d0d04b7522fe4b656c402f0a14e10606f9eb078b0352ebb7ab.md.txt) — [versions/epsilon/README.md](../../versions/epsilon/README.md)
- [README.md](../assets/45/45e979c73066c58d0ff8121f9ed963bc2841094799b88ff49e9d8ce30b2fa50c.md.txt) — [versions/epsilon/art/README.md](../../versions/epsilon/art/README.md)
- [localization.json](../assets/3e/3e84c4815fb73f9e08be7e0f52a2988afaba59bdf34a5b686a4641faba099513.json) — [versions/epsilon/art/exports/engine-validation/snake-v1/localization.json](../../versions/epsilon/art/exports/engine-validation/snake-v1/localization.json)
- [native-capture.txt](../assets/85/856d72b9d8dfab5019254112cdb7ccc4e332ebda94ef4e9bbc0fc2ed6c422eda.txt) — [versions/epsilon/art/exports/engine-validation/snake-v1/native-capture.txt](../../versions/epsilon/art/exports/engine-validation/snake-v1/native-capture.txt)
- [test_arena_motion_path.txt](../assets/cd/cd0984986adb383e0691739d6a9a8538cacd0355dc4d2f977ddc89c31f32e738.txt) — [versions/epsilon/art/exports/engine-validation/snake-v1/test_arena_motion_path.txt](../../versions/epsilon/art/exports/engine-validation/snake-v1/test_arena_motion_path.txt)
- [test_arena_motion_review.txt](../assets/c6/c6a8b1409c00fdc862eb5a84aef21fd2aa510a18d28d9d45b82cf6e509f4c73c.txt) — [versions/epsilon/art/exports/engine-validation/snake-v1/test_arena_motion_review.txt](../../versions/epsilon/art/exports/engine-validation/snake-v1/test_arena_motion_review.txt)
- [test_arena_review.txt](../assets/42/424dfc58f0c7eb0713b545a9e2c4925bb925e3f8cac56a3f4cb071e755a2e136.txt) — [versions/epsilon/art/exports/engine-validation/snake-v1/test_arena_review.txt](../../versions/epsilon/art/exports/engine-validation/snake-v1/test_arena_review.txt)
- [test_arena_review_v2.txt](../assets/18/183606677423f6064c099fbe3f3633b2c99b5478a47667046999ec9d36d80993.txt) — [versions/epsilon/art/exports/engine-validation/snake-v1/test_arena_review_v2.txt](../../versions/epsilon/art/exports/engine-validation/snake-v1/test_arena_review_v2.txt)
- [test_arena_review_v3.txt](../assets/80/80a2179efb071308314560a027d9204ce5e9bdf676f0ea620fc4d75e5bdb9f41.txt) — [versions/epsilon/art/exports/engine-validation/snake-v1/test_arena_review_v3.txt](../../versions/epsilon/art/exports/engine-validation/snake-v1/test_arena_review_v3.txt)
- [test_arena_review_v4.txt](../assets/95/959741b9fbe83b598cc6332dda30009da772a211a26ba0d2708806e69d67387d.txt) — [versions/epsilon/art/exports/engine-validation/snake-v1/test_arena_review_v4.txt](../../versions/epsilon/art/exports/engine-validation/snake-v1/test_arena_review_v4.txt)
- [test_coordinated_head.txt](../assets/26/260e640eb3b27c6ce852cdc90e5f78d278840ee24aa542011ea38f7a14c556dd.txt) — [versions/epsilon/art/exports/engine-validation/snake-v1/test_coordinated_head.txt](../../versions/epsilon/art/exports/engine-validation/snake-v1/test_coordinated_head.txt)
- [test_coordination.txt](../assets/30/30fa3c21d24caeb1bab5daee2e55ba2b1ec32d56e01527f95401ebd76d455d1f.txt) — [versions/epsilon/art/exports/engine-validation/snake-v1/test_coordination.txt](../../versions/epsilon/art/exports/engine-validation/snake-v1/test_coordination.txt)
- [test_directional_review.txt](../assets/dc/dc31fa6c9242de3169c874f00c878d6c696080d6e1c555a0941b7d9f8f3570ae.txt) — [versions/epsilon/art/exports/engine-validation/snake-v1/test_directional_review.txt](../../versions/epsilon/art/exports/engine-validation/snake-v1/test_directional_review.txt)
- [test_food_library.txt](../assets/cc/cc99c429f0d5207c99c221b9e6f8b8c7a0afb52fce4a89be3fed0a28811f6273.txt) — [versions/epsilon/art/exports/engine-validation/snake-v1/test_food_library.txt](../../versions/epsilon/art/exports/engine-validation/snake-v1/test_food_library.txt)
- [test_reference_scene.txt](../assets/2a/2a1579d2653f3f6906b141db29c7444ada846c036f7db4e96cb7fec6133e36c9.txt) — [versions/epsilon/art/exports/engine-validation/snake-v1/test_reference_scene.txt](../../versions/epsilon/art/exports/engine-validation/snake-v1/test_reference_scene.txt)
- [test_snake_motion_path.txt](../assets/f2/f2113f0aaa9c0e4ce9f7e6bd9031e3e8a2a00267ec430183af8d6441c4deff66.txt) — [versions/epsilon/art/exports/engine-validation/snake-v1/test_snake_motion_path.txt](../../versions/epsilon/art/exports/engine-validation/snake-v1/test_snake_motion_path.txt)
- [test_snake_rig.txt](../assets/a1/a1481c5ce8e0d40a16faf6cc2b5c756bd89c9f699eba3e1a45938c8ab5b18a7e.txt) — [versions/epsilon/art/exports/engine-validation/snake-v1/test_snake_rig.txt](../../versions/epsilon/art/exports/engine-validation/snake-v1/test_snake_rig.txt)
- [test_sprite_lab.txt](../assets/58/584b787ead74ddf8c3b444981ff28608faf554a59ec3b8975d1f52ae899debc0.txt) — [versions/epsilon/art/exports/engine-validation/snake-v1/test_sprite_lab.txt](../../versions/epsilon/art/exports/engine-validation/snake-v1/test_sprite_lab.txt)
- [test_web_review.txt](../assets/c4/c41f148e0cc3825d9c92304661f63da2619e2cdec56ce98cd761fb41c01b0ebf.txt) — [versions/epsilon/art/exports/engine-validation/snake-v1/test_web_review.txt](../../versions/epsilon/art/exports/engine-validation/snake-v1/test_web_review.txt)
- [manifest.json](../assets/ed/ed4cad71cf3abdb445b37daada46b4747f985a87fee4c61d7cffe0f2d7cf3fad.json) — [versions/epsilon/art/exports/snake-rig-v1/manifest.json](../../versions/epsilon/art/exports/snake-rig-v1/manifest.json)
- [validation.json](../assets/a8/a872804bd1fb0980e251cbbf1ef4be6e4522bd661b114420b67543ac6215889d.json) — [versions/epsilon/art/exports/snake-rig-v1/validation.json](../../versions/epsilon/art/exports/snake-rig-v1/validation.json) · [versions/epsilon/art/source/round-21-snake/packing-v1.json](../../versions/epsilon/art/source/round-21-snake/packing-v1.json)
- [README.md](../assets/17/17b7eea586a4bb6d5998080d091b638888980a0f86c2b9f77a3d078984a2fad7.md.txt) — [versions/epsilon/art/previews/round-21-snake/README.md](../../versions/epsilon/art/previews/round-21-snake/README.md)
- [native-checks-v1.json](../assets/36/36bc8840e9b6e99bd31f52f5343a172b5df97f6c78f632b6c30aa86708348465.json) — [versions/epsilon/art/previews/round-21-snake/native-checks-v1.json](../../versions/epsilon/art/previews/round-21-snake/native-checks-v1.json)
- [snake-motion-v1.json](../assets/c5/c53e7a93412431de6e319d5a08b2c772efa1ec7e5e39604ab5ebf3ba1532d3c0.json) — [versions/epsilon/art/previews/round-21-snake/snake-motion-v1.json](../../versions/epsilon/art/previews/round-21-snake/snake-motion-v1.json)
- [directional-feeding-v1.prompt.txt](../assets/73/732ad90ffb9c27ecf933fbf4a11925bd5b9a741b9a8459aee65ad38251123f3f.txt) — [versions/epsilon/art/source/round-21-snake/directional-feeding-v1.prompt.txt](../../versions/epsilon/art/source/round-21-snake/directional-feeding-v1.prompt.txt)
- [fr.po](../assets/7f/7f480ecda5f4619b7fbb3bc43a6c86db86d900cf7c44bb509c189427386d7c59.po) — [versions/epsilon/localization/fr.po](../../versions/epsilon/localization/fr.po)
- [snake_motion_path.gd](../assets/b5/b50e550bba238164a5fcaa30152b875e39bdbea0151986ffb6deb7008d93f096.gd) — [versions/epsilon/presentation/motion/snake_motion_path.gd](../../versions/epsilon/presentation/motion/snake_motion_path.gd)
- [snake_review_routes.gd](../assets/37/376ce6774ac4df624bf1ea57478a76c5ed15cbbc65ee5e14a49d28db609d38fb.gd) — [versions/epsilon/presentation/motion/snake_review_routes.gd](../../versions/epsilon/presentation/motion/snake_review_routes.gd)
- [snake_neck.gdshader](../assets/94/94ef0cbf8a6f518dbdac3f8962fef1d12c1c33ef95e504775cd4d0e76b915f2c.gdshader) — [versions/epsilon/presentation/snake_neck.gdshader](../../versions/epsilon/presentation/snake_neck.gdshader)
- [snake_review.gd](../assets/52/52a7f8a80dfcad17c0a6df14a5f67753c943db1ce7c23420e886d6619cdd8629.gd) — [versions/epsilon/presentation/snake_review.gd](../../versions/epsilon/presentation/snake_review.gd)
- [snake_review.tscn](../assets/da/da8c41ee324bc999588dad2608bab3ce6ff9c131c3f03bd7039dfabb9be33d80.tscn) — [versions/epsilon/presentation/snake_review.tscn](../../versions/epsilon/presentation/snake_review.tscn)
- [snake_rig.gd](../assets/95/9596b7901fa3358704b367fcb5c63543d63f319fae40273fd47f2a7beadda5a6.gd) — [versions/epsilon/presentation/snake_rig.gd](../../versions/epsilon/presentation/snake_rig.gd)
- [snake_shadow.gdshader](../assets/f9/f9d09f89022bf3741d7ff531ee345e4164ee8ed67dc49ba403b747a1046558bb.gdshader) — [versions/epsilon/presentation/snake_shadow.gdshader](../../versions/epsilon/presentation/snake_shadow.gdshader)
- [snake_skin.gdshader](../assets/11/11bcc3ee381929d8dd5a9ca59cc5777721b966267356faf5c6ace017838f666f.gdshader) — [versions/epsilon/presentation/snake_skin.gdshader](../../versions/epsilon/presentation/snake_skin.gdshader)
- [capture_snake_review.gd](../assets/80/80cd1c6205ba3cbc0617e0bdc9c3c73202cd060c837767c1f4472f24bba0b6e1.gd) — [versions/epsilon/tests/capture_snake_review.gd](../../versions/epsilon/tests/capture_snake_review.gd)
- [test_snake_motion_path.gd](../assets/5b/5b5238c1e7d1f5aae38cc3c052c0c78f3b15d8729d3c98e9e14f1f5ccfbf2c9b.gd) — [versions/epsilon/tests/test_snake_motion_path.gd](../../versions/epsilon/tests/test_snake_motion_path.gd)
- [test_snake_rig.gd](../assets/92/92701f66d8f042664149a89ed26dca36f05c913838e9808da4cccdaad26e93e3.gd) — [versions/epsilon/tests/test_snake_rig.gd](../../versions/epsilon/tests/test_snake_rig.gd)
- [check_godot.sh](../assets/13/13b123da333bab12ccd675e4cbdad656baa032b7b98fa9e1902cfac05b0f48bb.sh) — [versions/epsilon/tools/check_godot.sh](../../versions/epsilon/tools/check_godot.sh)
- [Launch-snake-review.command](../assets/22/22d8b038b8854da761b032a594f39e129fe3f2a2f25e095d8cf53e9bc17091d1.command) — [versions/epsilon/tools/launchers/Launch-snake-review.command](../../versions/epsilon/tools/launchers/Launch-snake-review.command)
- [pack_snake_rig.swift](../assets/e9/e9c193a62b262a4fbce6b6d43c96448b7d32997d84d0df5f8eb6ca494c181ff6.swift) — [versions/epsilon/tools/pack_snake_rig.swift](../../versions/epsilon/tools/pack_snake_rig.swift)

## Related documentation

- [Directional review and reproduction](../../versions/epsilon/art/previews/round-21-snake/README.md)
- [Current plan](../../versions/epsilon/PLAN.md)
- [Animation contracts](../../versions/epsilon/COORDINATION.md)

## Archive record

116 source files, 112 distinct file contents. [Entry metadata](../entries/r21-01-directional-snake-feeding-v1.json) · [Snapshot hashes and provenance](../index.json)
