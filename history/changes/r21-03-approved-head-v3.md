# Snake v3: restore the approved head and fit the bandana closer

[Main changelog](../../CHANGELOG.md) · [History guide](../README.md) · [Previous change](r21-02-snake-cloth-skin-v2.md) · [Next change](r21-04-snake-turn-fit-v4.md)

Restore the complete approved East skull at native size, protect it from neck deformation and clipping, and place the continuous bandana just behind it.

Status: review pending. Change date: 2026-11-29.

Files first archived on 2026-11-29. This page displays immutable snapshots; source links open working files.

## What changed

Alexandre identified that the moving head no longer matched the approved design and suggested placing the bandana closer. The independent audit found that the approved face is 64 by 43 px and extends 45 px behind its near-nose ground pivot. V2 clipped it at 14–16 px and deformed it within 8–18 px, retaining an apparent source envelope of only 48 by 44 px. This was a clipping and anatomy problem, not a reason to apply an overall size factor.

Restore the neutral East head directly from the approved source using an integer translation. Preserve all 2,018 protected RGBA pixels and both lower-alpha fringe pixels exactly. Keep a 48 px rigid mesh guard, a 52 px calibrated rear socket, and the complete visible head forward of a 46 px cut. Extend the continuous body ribbon underneath to 12 px behind the pivot so the long rigid skull remains connected through rounded turns. The visible neck retains one moving surface with the bandana hidden.

Fit the existing canonical collar 56 px behind the restored pivot, with its forward edge meeting the posterior skull, about 3 px forward of the original collar center. Preserve its exact fabric PNG bytes, continuous path attachment, separate tip roots, pause and reduced-motion behavior. A one-cell initial pose uses a fixed 16 px forward visual lead to keep the full-sized head and room for the collar and short tail; longer initial lengths need no lead. This lead does not change during growth, and logical occupancy stays on the original path.

The other seven directional views retain their original pixel scale and aspect ratio and use integer translations to the same near-nose pivot convention. Mat out six residual coral edge pixels from the South collar without changing its source artwork. The East open mouth is a calibrated lower-jaw insert from existing v2 artwork; its upper cranium remains original. No new generated painting or prompt was used. The calibrated feeding insert, other directions and short poses remain distinct from the approved neutral reference.

All seventeen Godot 4.6.3 suites pass. The independent approved-head suite checks 2,018 exact RGBA pixels, both fringes, the 64 by 43 px envelope and 462 actual GPU face samples across short lengths and a residual turn, with maximum rigid-position error 0.000063 px. Existing cloth/skin, growth, pause, stopped-state and directional regressions remain active. Native macOS captures pass 42 states and compare 1,939 high-alpha reference pixels within three RGB byte values after compositing and rounding. Twelve exposed-neck pixels stay byte-identical through held-tail growth; all 1,360 sampled neck pixels across 16 bisected view changes pass the 0.025 RGB tolerance.

Save a native approved/previous/current comparison aligned to the same ground anchor and pixel scale. Record two 438-frame H.264 videos at 24 fps for 18.250 seconds: a 744 by 764 arena view and an 896 by 448 synchronized dressed/bare close-up using 2x nearest-neighbor crops. Both completed videos are reopened to verify dimensions, frame rate, duration and a decoded proof. Update current animation, art, production and plan guides while preserving historical art and unrelated work.

The approved neutral East source is restored exactly. The revised moving composition, closer garment, other directional artwork and feeding insert still await visual review. These native presentation checks do not establish gameplay collision envelopes or real-phone behavior.

## Verification

PASS: Swift export/readback and 2,018 exact reference RGBA pixels plus both fringe pixels; seventeen Godot 4.6.3 suites; 462 independent rigid GPU samples and native 64 by 43 face envelope; 42 native states with 1,939 high-alpha face samples within compositing tolerance, 12 exact held-growth neck pixels and 1,360 view-change skin samples; both 438-frame H.264 recordings verified at 24 fps and 18.250 seconds. History build and scoped factory gate pass. Animated composition, other directions, feeding insert, short-pose collision clearance and phone behavior remain unapproved or unverified.

```sh
# Working directory: epsilon
swiftc -O -module-cache-path /tmp/sinaps-swift-module-cache tools/pack_snake_v3.swift -o /tmp/sinaps-pack-snake-v3
/tmp/sinaps-pack-snake-v3
epsilon/tools/godot.sh --headless --path epsilon --quit-after 600 --script res://tests/test_snake_approved_head.gd
SINAPS_CHECK_REPORT_DIR=epsilon/art/exports/engine-validation/snake-v3 epsilon/tools/check_godot.sh > /tmp/sinaps-approved-head-v3-checks.txt 2>&1
SINAPS_SNAKE_FRAMES=/tmp/sinaps-approved-head-v3-final epsilon/tools/godot.sh --path epsilon --resolution 1200x900 --script res://tests/capture_snake_approved_head.gd --audio-driver Dummy -- --record
# Working directory: epsilon
swift -module-cache-path /tmp/sinaps-swift-module-cache tools/encode_coordination_video.swift /tmp/sinaps-approved-head-v3-final art/previews/round-21-snake-v3/snake-motion-v3.mp4 24
# Working directory: epsilon
swift -module-cache-path /tmp/sinaps-swift-module-cache tools/encode_coordination_video.swift /tmp/sinaps-approved-head-v3-final-comparison art/previews/round-21-snake-v3/skin-cloth-comparison-v3.mp4 24
python3 history/tools/history.py build
python3 tools/factory.py verify --session snake-approved-head-v3
```

## Videos

### skin-cloth-comparison-v3.mp4

<video controls preload="metadata" src="../assets/4a/4a37aa2382a3427a9a7b9dcf4c54aad45a4c3d4d689af7d581211ee2937d3bdd.mp4" poster="../assets/cb/cbe205c78d9507e7001433e4baaf5554ab6352fc1562c808569ab0b4ac3290cf.png"></video>

[Open video](../assets/4a/4a37aa2382a3427a9a7b9dcf4c54aad45a4c3d4d689af7d581211ee2937d3bdd.mp4)

Live source: [versions/epsilon/art/previews/round-21-snake-v3/skin-cloth-comparison-v3.mp4](../../versions/epsilon/art/previews/round-21-snake-v3/skin-cloth-comparison-v3.mp4)

### snake-motion-v3.mp4

<video controls preload="metadata" src="../assets/e7/e7fd5f3aaf15269c358619a759f5ab266f93f3e9cde096d5c78bba45e03b6a83.mp4" poster="../assets/c7/c7f69e8b7800ab962c7ed2d3a0cd6c888718ee900e45f8dd0f56f72630f00324.png"></video>

[Open video](../assets/e7/e7fd5f3aaf15269c358619a759f5ab266f93f3e9cde096d5c78bba45e03b6a83.mp4)

Live source: [versions/epsilon/art/previews/round-21-snake-v3/snake-motion-v3.mp4](../../versions/epsilon/art/previews/round-21-snake-v3/snake-motion-v3.mp4)

## Images and artwork

### charlie-east-finish-v1.png

![charlie-east-finish-v1.png](../assets/4b/4b77a23aee972aad109d8777123b31e840c363747df6acb647198c861cae45e1.png)

Live source: [versions/epsilon/art/exports/arena-review-v4/charlie-east-finish-v1.png](../../versions/epsilon/art/exports/arena-review-v4/charlie-east-finish-v1.png)

### approved-face-mask.png

![approved-face-mask.png](../assets/7d/7d0339f4da81153be661b38237177e5c28463386ea87cd8d174a66fbc65a703c.png)

Live source: [versions/epsilon/art/exports/snake-rig-v3/approved-face-mask.png](../../versions/epsilon/art/exports/snake-rig-v3/approved-face-mask.png)

### bandana-collar.png

![bandana-collar.png](../assets/c0/c0d787d03f395a2dd64f9df65ec8c2e2b3ed52814c861a5906a34ed2dfd363cc.png)

Live source: [versions/epsilon/art/exports/snake-rig-v3/bandana-collar.png](../../versions/epsilon/art/exports/snake-rig-v3/bandana-collar.png)

### bandana-master.png

![bandana-master.png](../assets/fa/faf81df6cef17eebb9a523922affd9e540b44fda5c3b6e80a629610b029c3ff0.png)

Live source: [versions/epsilon/art/exports/snake-rig-v3/bandana-master.png](../../versions/epsilon/art/exports/snake-rig-v3/bandana-master.png)

### bandana-tip-0.png

![bandana-tip-0.png](../assets/e0/e0bd6118c0a49347b72286b315930a77acd13e36b8bba9c154ccbb49d24a8023.png)

Live source: [versions/epsilon/art/exports/snake-rig-v3/bandana-tip-0.png](../../versions/epsilon/art/exports/snake-rig-v3/bandana-tip-0.png)

### bandana-tip-1.png

![bandana-tip-1.png](../assets/4b/4b255ee0f66da4e409752db56f50eccad55266cfcd9c0421de6f6d476fe72db4.png)

Live source: [versions/epsilon/art/exports/snake-rig-v3/bandana-tip-1.png](../../versions/epsilon/art/exports/snake-rig-v3/bandana-tip-1.png)

### flow-e.png

![flow-e.png](../assets/cd/cd80bd7ad5dc639dad965048244b97cb834ed9250a41e24634d425be42d3d95e.png)

Live source: [versions/epsilon/art/exports/snake-rig-v3/flow-e.png](../../versions/epsilon/art/exports/snake-rig-v3/flow-e.png)

### flow-n.png

![flow-n.png](../assets/4f/4f1f6b692c972d2ec3be256d42bd6c1543a06625ff1d6d774d138cf4d80b7b1b.png)

Live source: [versions/epsilon/art/exports/snake-rig-v3/flow-n.png](../../versions/epsilon/art/exports/snake-rig-v3/flow-n.png)

### flow-ne.png

![flow-ne.png](../assets/bf/bf01788c55b398373dc6f2d15c3e9a74e186cc080451cf72ef9107d7d6820714.png)

Live source: [versions/epsilon/art/exports/snake-rig-v3/flow-ne.png](../../versions/epsilon/art/exports/snake-rig-v3/flow-ne.png)

### flow-nw.png

![flow-nw.png](../assets/25/2547c9d44f021fbc4617f4c4dd9041ab750a7696a678dd49e4f7a1ad14de3975.png)

Live source: [versions/epsilon/art/exports/snake-rig-v3/flow-nw.png](../../versions/epsilon/art/exports/snake-rig-v3/flow-nw.png)

### flow-s.png

![flow-s.png](../assets/29/294a374325579d7683008fc0435cc99f38066916975e24753b3a85fd8950c31c.png)

Live source: [versions/epsilon/art/exports/snake-rig-v3/flow-s.png](../../versions/epsilon/art/exports/snake-rig-v3/flow-s.png)

### flow-se.png

![flow-se.png](../assets/fa/fa0367c326e806a52374535cc7b873aa8e60d9e6634374fff69bc90a9c58a129.png)

Live source: [versions/epsilon/art/exports/snake-rig-v3/flow-se.png](../../versions/epsilon/art/exports/snake-rig-v3/flow-se.png)

### flow-sw.png

![flow-sw.png](../assets/3f/3fc13b226d0bfefa85a80259cccd53790dcc0515cdc5b62a904e95ab971626b6.png)

Live source: [versions/epsilon/art/exports/snake-rig-v3/flow-sw.png](../../versions/epsilon/art/exports/snake-rig-v3/flow-sw.png)

### flow-w.png

![flow-w.png](../assets/f4/f4adaaf7f17dd5e8f920882a59bd2c9ca80a30b2e834ad228810efe297641a64.png)

Live source: [versions/epsilon/art/exports/snake-rig-v3/flow-w.png](../../versions/epsilon/art/exports/snake-rig-v3/flow-w.png)

### head-e-closed.png

![head-e-closed.png](../assets/23/23ab037f635e458ae2dbcb1bf01a61d15d509804dae2995be569bd7d116c0f82.png)

Live source: [versions/epsilon/art/exports/snake-rig-v3/head-e-closed.png](../../versions/epsilon/art/exports/snake-rig-v3/head-e-closed.png)

### head-e-open.png

![head-e-open.png](../assets/ba/baeaf0a07b0580f079c9ceacd330d412a1b51a0fd2243c5e3c547d8ddcd135f9.png)

Live source: [versions/epsilon/art/exports/snake-rig-v3/head-e-open.png](../../versions/epsilon/art/exports/snake-rig-v3/head-e-open.png)

### head-n-closed.png

![head-n-closed.png](../assets/fa/fa86c11e640bd8e02362913f5907b44a1f1e552480ba68f6e901f17a47b16d5e.png)

Live source: [versions/epsilon/art/exports/snake-rig-v3/head-n-closed.png](../../versions/epsilon/art/exports/snake-rig-v3/head-n-closed.png) · [versions/epsilon/art/exports/snake-rig-v3/head-n-open.png](../../versions/epsilon/art/exports/snake-rig-v3/head-n-open.png)

### head-ne-closed.png

![head-ne-closed.png](../assets/95/951180006b0e23c950f29e9c2d825b7fc32b615846acb0c01181713418260ee9.png)

Live source: [versions/epsilon/art/exports/snake-rig-v3/head-ne-closed.png](../../versions/epsilon/art/exports/snake-rig-v3/head-ne-closed.png)

### head-ne-open.png

![head-ne-open.png](../assets/d6/d6daf63ea5c0ae36f031165a883b66880ca50426b9f48d44fabb19e79254c7d0.png)

Live source: [versions/epsilon/art/exports/snake-rig-v3/head-ne-open.png](../../versions/epsilon/art/exports/snake-rig-v3/head-ne-open.png)

### head-nw-closed.png

![head-nw-closed.png](../assets/c3/c31830c706620e4818d31215a26c50599c510f1f3f21a973dbfe046cb4c600dc.png)

Live source: [versions/epsilon/art/exports/snake-rig-v3/head-nw-closed.png](../../versions/epsilon/art/exports/snake-rig-v3/head-nw-closed.png)

### head-nw-open.png

![head-nw-open.png](../assets/7d/7d6e26a789567aac346aa819b4df9a4f2e766c263a94c04ac3e605e66f58765b.png)

Live source: [versions/epsilon/art/exports/snake-rig-v3/head-nw-open.png](../../versions/epsilon/art/exports/snake-rig-v3/head-nw-open.png)

### head-s-closed.png

![head-s-closed.png](../assets/b6/b64625c4b8413f659ee14d2c3dd572bcb52759ab234ce963af0d8bb1fc864203.png)

Live source: [versions/epsilon/art/exports/snake-rig-v3/head-s-closed.png](../../versions/epsilon/art/exports/snake-rig-v3/head-s-closed.png)

### head-s-open.png

![head-s-open.png](../assets/17/173cc74f4eeda8403995aa477010239f393727d0528bf8f0f79eccb314a8cfc1.png)

Live source: [versions/epsilon/art/exports/snake-rig-v3/head-s-open.png](../../versions/epsilon/art/exports/snake-rig-v3/head-s-open.png)

### head-se-closed.png

![head-se-closed.png](../assets/ac/ac8fc158ba11cd4894f3cf9e90f4c663ca629e95dcc0068743d925d4e0c2c1a7.png)

Live source: [versions/epsilon/art/exports/snake-rig-v3/head-se-closed.png](../../versions/epsilon/art/exports/snake-rig-v3/head-se-closed.png)

### head-se-open.png

![head-se-open.png](../assets/4e/4e4b4109c5f3e38446b7f17e78c99045d3282734487111893ffc77547d73d0ab.png)

Live source: [versions/epsilon/art/exports/snake-rig-v3/head-se-open.png](../../versions/epsilon/art/exports/snake-rig-v3/head-se-open.png)

### head-sw-closed.png

![head-sw-closed.png](../assets/8f/8fb4aa24b09119fe759438db502892deac1ca272f7a2393acff3adfe61e06a72.png)

Live source: [versions/epsilon/art/exports/snake-rig-v3/head-sw-closed.png](../../versions/epsilon/art/exports/snake-rig-v3/head-sw-closed.png)

### head-sw-open.png

![head-sw-open.png](../assets/f7/f786060fee95bf9478993b714cf16491aed6e171674fdd0d29fab17aa0fd0c12.png)

Live source: [versions/epsilon/art/exports/snake-rig-v3/head-sw-open.png](../../versions/epsilon/art/exports/snake-rig-v3/head-sw-open.png)

### head-w-closed.png

![head-w-closed.png](../assets/cb/cb04c569c75238607baa36e96a194cc03da71296bc3992a8a3c0324b4ce44387.png)

Live source: [versions/epsilon/art/exports/snake-rig-v3/head-w-closed.png](../../versions/epsilon/art/exports/snake-rig-v3/head-w-closed.png)

### head-w-open.png

![head-w-open.png](../assets/84/8408bf7aed6261ff2c866fcce3df9a33bea0d69eca4cdbcb1646344fefdf91b3.png)

Live source: [versions/epsilon/art/exports/snake-rig-v3/head-w-open.png](../../versions/epsilon/art/exports/snake-rig-v3/head-w-open.png)

### mouth-e.png

![mouth-e.png](../assets/d6/d67d23a2422c85f9153471b04b196ed62ccb363fb621292616897762d3fd8c20.png)

Live source: [versions/epsilon/art/exports/snake-rig-v3/mouth-e.png](../../versions/epsilon/art/exports/snake-rig-v3/mouth-e.png)

### mouth-n.png

![mouth-n.png](../assets/06/0623b78e930870d5a1af17ada4f54ecddcf2f6fa849aec602a7cc60515c1254d.png)

Live source: [versions/epsilon/art/exports/snake-rig-v3/mouth-n.png](../../versions/epsilon/art/exports/snake-rig-v3/mouth-n.png)

### mouth-ne.png

![mouth-ne.png](../assets/b5/b570a140f2c9e3c82cccee3181cc4f3542667e9cf4a5b67e388eb9c88ff729bd.png)

Live source: [versions/epsilon/art/exports/snake-rig-v3/mouth-ne.png](../../versions/epsilon/art/exports/snake-rig-v3/mouth-ne.png)

### mouth-nw.png

![mouth-nw.png](../assets/87/87d85ec7ce92bc27a0558c0e021006ea0b04368b80fb59b37c755976b71cd906.png)

Live source: [versions/epsilon/art/exports/snake-rig-v3/mouth-nw.png](../../versions/epsilon/art/exports/snake-rig-v3/mouth-nw.png)

### mouth-s.png

![mouth-s.png](../assets/d6/d6a1ced01ca40d8d4974de05e28672e692f804f3a0ecb4ef78b125289844bbd6.png)

Live source: [versions/epsilon/art/exports/snake-rig-v3/mouth-s.png](../../versions/epsilon/art/exports/snake-rig-v3/mouth-s.png)

### mouth-se.png

![mouth-se.png](../assets/16/16fcda15b5dee9242219b0328617a9575a862cf833890a53570a7c39e8c40829.png)

Live source: [versions/epsilon/art/exports/snake-rig-v3/mouth-se.png](../../versions/epsilon/art/exports/snake-rig-v3/mouth-se.png)

### mouth-sw.png

![mouth-sw.png](../assets/5a/5a96e8340c629dfcb7b502b2bad74d280b5440f61f5c455501b5f9dfaf45b6b3.png)

Live source: [versions/epsilon/art/exports/snake-rig-v3/mouth-sw.png](../../versions/epsilon/art/exports/snake-rig-v3/mouth-sw.png)

### mouth-w.png

![mouth-w.png](../assets/ce/ce892d855b8a8113e351e9ae5822957a9c5f3295d25c5c184ca4c30d2dbe9f72.png)

Live source: [versions/epsilon/art/exports/snake-rig-v3/mouth-w.png](../../versions/epsilon/art/exports/snake-rig-v3/mouth-w.png)

### anticipation-v3.png

![anticipation-v3.png](../assets/95/950257f03573d266d4e1810ef8cdb9b07dcc047581a1843c7c7fe0ca37fcd007.png)

Live source: [versions/epsilon/art/previews/round-21-snake-v3/anticipation-v3.png](../../versions/epsilon/art/previews/round-21-snake-v3/anticipation-v3.png)

### approved-v2-v3-comparison.png

![approved-v2-v3-comparison.png](../assets/c2/c2beb9876837bc5afc30b3ce47ebe1ec5cd1a9f488155ea05575ccf06bf55be8.png)

Live source: [versions/epsilon/art/previews/round-21-snake-v3/approved-v2-v3-comparison.png](../../versions/epsilon/art/previews/round-21-snake-v3/approved-v2-v3-comparison.png)

### atlas-directions-v3.png

![atlas-directions-v3.png](../assets/58/58fc3e8f93e5bfce45f9c5822e95b9401e29add3637b7973e423021415edaf7f.png)

Live source: [versions/epsilon/art/previews/round-21-snake-v3/atlas-directions-v3.png](../../versions/epsilon/art/previews/round-21-snake-v3/atlas-directions-v3.png)

### atlas-head-reference-v3.png

![atlas-head-reference-v3.png](../assets/63/63dfa260d87cdee11b0d416d8cf39e4be4903734c46aa2672355fb219baf46e8.png)

Live source: [versions/epsilon/art/previews/round-21-snake-v3/atlas-head-reference-v3.png](../../versions/epsilon/art/previews/round-21-snake-v3/atlas-head-reference-v3.png)

### bite-v3.png

![bite-v3.png](../assets/b8/b8a68a45ff6d7261d3d3f5e5a686caa6f8011df5a268cbdaef18b30eb2e162ba.png)

Live source: [versions/epsilon/art/previews/round-21-snake-v3/bite-v3.png](../../versions/epsilon/art/previews/round-21-snake-v3/bite-v3.png) · [versions/epsilon/art/previews/round-21-snake-v3/route-0-feeding-0-v3.png](../../versions/epsilon/art/previews/round-21-snake-v3/route-0-feeding-0-v3.png)

### growth-v3.png

![growth-v3.png](../assets/37/375c0c403b36cd6499ba98e24a74401dfb4ac9c63f35107435efc7947066748c.png)

Live source: [versions/epsilon/art/previews/round-21-snake-v3/growth-v3.png](../../versions/epsilon/art/previews/round-21-snake-v3/growth-v3.png)

### length-1-turn-bare-v3.png

![length-1-turn-bare-v3.png](../assets/62/62578ff4249a7beda5b117e75be2116cb44c3e461ebe00f3c202591fc652ab43.png)

Live source: [versions/epsilon/art/previews/round-21-snake-v3/length-1-turn-bare-v3.png](../../versions/epsilon/art/previews/round-21-snake-v3/length-1-turn-bare-v3.png)

### length-1-turn-v3.png

![length-1-turn-v3.png](../assets/c6/c6d81e329d3eabb8aa81e72f42e56e6b8a7f58716eac27ee9d8115dea0dc3d3e.png)

Live source: [versions/epsilon/art/previews/round-21-snake-v3/length-1-turn-v3.png](../../versions/epsilon/art/previews/round-21-snake-v3/length-1-turn-v3.png)

### length-2-turn-bare-v3.png

![length-2-turn-bare-v3.png](../assets/1f/1f363d2997009bb2a33904b8d9fbbc65a2f8cbe795207cba2d046c99c41c2518.png)

Live source: [versions/epsilon/art/previews/round-21-snake-v3/length-2-turn-bare-v3.png](../../versions/epsilon/art/previews/round-21-snake-v3/length-2-turn-bare-v3.png)

### length-2-turn-v3.png

![length-2-turn-v3.png](../assets/17/17941f9e42d3fc892d9a4acad4baa0e8e553c95f70e67203d1320aa811df18a0.png)

Live source: [versions/epsilon/art/previews/round-21-snake-v3/length-2-turn-v3.png](../../versions/epsilon/art/previews/round-21-snake-v3/length-2-turn-v3.png)

### length-3-turn-bare-v3.png

![length-3-turn-bare-v3.png](../assets/6b/6bbb7e0dec48eaca4d04e2e826e341a684a8f079bc85204b9643d520717aa448.png)

Live source: [versions/epsilon/art/previews/round-21-snake-v3/length-3-turn-bare-v3.png](../../versions/epsilon/art/previews/round-21-snake-v3/length-3-turn-bare-v3.png)

### length-3-turn-v3.png

![length-3-turn-v3.png](../assets/52/5275cb0ee53368afc179d1c455bc6afc8f5ca8ff73a69f40eee733da705729ca.png)

Live source: [versions/epsilon/art/previews/round-21-snake-v3/length-3-turn-v3.png](../../versions/epsilon/art/previews/round-21-snake-v3/length-3-turn-v3.png)

### length-6-turn-bare-v3.png

![length-6-turn-bare-v3.png](../assets/69/69215597dd088461249584414c3ae650a6261303e18be55fd050f617ecd06930.png)

Live source: [versions/epsilon/art/previews/round-21-snake-v3/length-6-turn-bare-v3.png](../../versions/epsilon/art/previews/round-21-snake-v3/length-6-turn-bare-v3.png)

### length-6-turn-v3.png

![length-6-turn-v3.png](../assets/72/7299799c22540b36e60a9aa03c107b4033833f085c822e4a14fc512185635035.png)

Live source: [versions/epsilon/art/previews/round-21-snake-v3/length-6-turn-v3.png](../../versions/epsilon/art/previews/round-21-snake-v3/length-6-turn-v3.png)

### neck-growth-early-bare-v3.png

![neck-growth-early-bare-v3.png](../assets/25/259a59a90b224b2e5daf2e5e3f76f524d1eca8297e6dcf9cfbe163ef66158e88.png)

Live source: [versions/epsilon/art/previews/round-21-snake-v3/neck-growth-early-bare-v3.png](../../versions/epsilon/art/previews/round-21-snake-v3/neck-growth-early-bare-v3.png)

### neck-growth-late-bare-v3.png

![neck-growth-late-bare-v3.png](../assets/60/609493062f3261057c5164eac24795e08f75b2ab8b67760d9161d104bd5e5fc5.png)

Live source: [versions/epsilon/art/previews/round-21-snake-v3/neck-growth-late-bare-v3.png](../../versions/epsilon/art/previews/round-21-snake-v3/neck-growth-late-bare-v3.png)

### recovery-v3.png

![recovery-v3.png](../assets/c8/c862d8a5b66e89e12d01b5519672c36d5378dfad4f5cc3efc9599ae965499f2e.png)

Live source: [versions/epsilon/art/previews/round-21-snake-v3/recovery-v3.png](../../versions/epsilon/art/previews/round-21-snake-v3/recovery-v3.png)

### route-0-feeding-1-v3.png

![route-0-feeding-1-v3.png](../assets/88/88882f605d41181b8fda657a2440b38675818a5f2a9151965de2e8a04e2943b2.png)

Live source: [versions/epsilon/art/previews/round-21-snake-v3/route-0-feeding-1-v3.png](../../versions/epsilon/art/previews/round-21-snake-v3/route-0-feeding-1-v3.png)

### route-0-feeding-2-v3.png

![route-0-feeding-2-v3.png](../assets/c7/c7452f733a7c6a9ace6ca471f2966ceae288dda3b0ac67ed47bb47b97baf02f9.png)

Live source: [versions/epsilon/art/previews/round-21-snake-v3/route-0-feeding-2-v3.png](../../versions/epsilon/art/previews/round-21-snake-v3/route-0-feeding-2-v3.png)

### route-0-feeding-3-v3.png

![route-0-feeding-3-v3.png](../assets/b4/b44769abe2918b25c029e3cce866af1135a5763b030924fd49a1661474edfb0d.png)

Live source: [versions/epsilon/art/previews/round-21-snake-v3/route-0-feeding-3-v3.png](../../versions/epsilon/art/previews/round-21-snake-v3/route-0-feeding-3-v3.png)

### route-0-turn-0-bare-v3.png

![route-0-turn-0-bare-v3.png](../assets/c0/c024d45cdddf7a749fd3e9a4e00881a32032a04999f97675e48890726933b23e.png)

Live source: [versions/epsilon/art/previews/round-21-snake-v3/route-0-turn-0-bare-v3.png](../../versions/epsilon/art/previews/round-21-snake-v3/route-0-turn-0-bare-v3.png)

### route-0-turn-0-v3.png

![route-0-turn-0-v3.png](../assets/4d/4da5bd2e187df0c689396805c7b437fd9563f97c03cf9977afdb3b080356d73d.png)

Live source: [versions/epsilon/art/previews/round-21-snake-v3/route-0-turn-0-v3.png](../../versions/epsilon/art/previews/round-21-snake-v3/route-0-turn-0-v3.png)

### route-0-turn-1-bare-v3.png

![route-0-turn-1-bare-v3.png](../assets/e9/e93be9ac77785c70142c3ff8d63b86059bd4af511aaf68274e33bea230ec38cf.png)

Live source: [versions/epsilon/art/previews/round-21-snake-v3/route-0-turn-1-bare-v3.png](../../versions/epsilon/art/previews/round-21-snake-v3/route-0-turn-1-bare-v3.png)

### route-0-turn-1-v3.png

![route-0-turn-1-v3.png](../assets/92/922b445d4442d798c7593e7354f86f7297a5dce8b77db659ad40155dfc1ac41e.png)

Live source: [versions/epsilon/art/previews/round-21-snake-v3/route-0-turn-1-v3.png](../../versions/epsilon/art/previews/round-21-snake-v3/route-0-turn-1-v3.png)

### route-0-turn-2-bare-v3.png

![route-0-turn-2-bare-v3.png](../assets/55/558c9ada535720cd9d628916cd2d5c3f408c9040f989121eaf692f4c0426417d.png)

Live source: [versions/epsilon/art/previews/round-21-snake-v3/route-0-turn-2-bare-v3.png](../../versions/epsilon/art/previews/round-21-snake-v3/route-0-turn-2-bare-v3.png)

### route-0-turn-2-v3.png

![route-0-turn-2-v3.png](../assets/fb/fb1f7dc2e1507cae04151168a591587bb3518b9315e53f0dcfaae00cf8c3adb6.png)

Live source: [versions/epsilon/art/previews/round-21-snake-v3/route-0-turn-2-v3.png](../../versions/epsilon/art/previews/round-21-snake-v3/route-0-turn-2-v3.png)

### route-0-turn-3-bare-v3.png

![route-0-turn-3-bare-v3.png](../assets/18/18c6e90f68b547664bd00aa0174143f6f30b7797014be2555b659dc9b6ab68f4.png)

Live source: [versions/epsilon/art/previews/round-21-snake-v3/route-0-turn-3-bare-v3.png](../../versions/epsilon/art/previews/round-21-snake-v3/route-0-turn-3-bare-v3.png)

### route-0-turn-3-v3.png

![route-0-turn-3-v3.png](../assets/dc/dc0199da5721cd6690f601f90e62b2f20abeb4caf2b87b4676d2a6d80d64dfba.png)

Live source: [versions/epsilon/art/previews/round-21-snake-v3/route-0-turn-3-v3.png](../../versions/epsilon/art/previews/round-21-snake-v3/route-0-turn-3-v3.png)

### route-1-feeding-0-v3.png

![route-1-feeding-0-v3.png](../assets/bd/bd911b49cde0b3b21e0d296a395dfc9a15adc6d220836e53662e925ddecef7fd.png)

Live source: [versions/epsilon/art/previews/round-21-snake-v3/route-1-feeding-0-v3.png](../../versions/epsilon/art/previews/round-21-snake-v3/route-1-feeding-0-v3.png)

### route-1-feeding-1-v3.png

![route-1-feeding-1-v3.png](../assets/42/42bae3d3cec9d4669b55500233cb001907932eab0bd6f79a47c16f5a951b1023.png)

Live source: [versions/epsilon/art/previews/round-21-snake-v3/route-1-feeding-1-v3.png](../../versions/epsilon/art/previews/round-21-snake-v3/route-1-feeding-1-v3.png)

### route-1-feeding-2-v3.png

![route-1-feeding-2-v3.png](../assets/36/36218aac1da5f2e790dd8243659260bc295d899cb1fa60926a203834d795c346.png)

Live source: [versions/epsilon/art/previews/round-21-snake-v3/route-1-feeding-2-v3.png](../../versions/epsilon/art/previews/round-21-snake-v3/route-1-feeding-2-v3.png)

### route-1-feeding-3-v3.png

![route-1-feeding-3-v3.png](../assets/67/673c1e65fc6902341df13206ff95d5516d417bb8b2baa58b367a022f0d7a595d.png)

Live source: [versions/epsilon/art/previews/round-21-snake-v3/route-1-feeding-3-v3.png](../../versions/epsilon/art/previews/round-21-snake-v3/route-1-feeding-3-v3.png)

### route-1-turn-0-bare-v3.png

![route-1-turn-0-bare-v3.png](../assets/92/92b15a949aa533b4f40caa4247e1dd7e87b1954081302b429c18fadd91c21953.png)

Live source: [versions/epsilon/art/previews/round-21-snake-v3/route-1-turn-0-bare-v3.png](../../versions/epsilon/art/previews/round-21-snake-v3/route-1-turn-0-bare-v3.png)

### route-1-turn-0-v3.png

![route-1-turn-0-v3.png](../assets/40/40eac22535e238de763ce9d6a1bb9d48ccb2bc9a83c783615e38973d3202e9b4.png)

Live source: [versions/epsilon/art/previews/round-21-snake-v3/route-1-turn-0-v3.png](../../versions/epsilon/art/previews/round-21-snake-v3/route-1-turn-0-v3.png)

### route-1-turn-1-bare-v3.png

![route-1-turn-1-bare-v3.png](../assets/65/65c836586dc39706e1f1ff22e54dda2f11d1c2c4c9ce7136444dc025c46c164f.png)

Live source: [versions/epsilon/art/previews/round-21-snake-v3/route-1-turn-1-bare-v3.png](../../versions/epsilon/art/previews/round-21-snake-v3/route-1-turn-1-bare-v3.png)

### route-1-turn-1-v3.png

![route-1-turn-1-v3.png](../assets/86/86c2dec5654527be2482643e5cf055f6a74bca3379567c7f8077c2f86efe4dd4.png)

Live source: [versions/epsilon/art/previews/round-21-snake-v3/route-1-turn-1-v3.png](../../versions/epsilon/art/previews/round-21-snake-v3/route-1-turn-1-v3.png)

### route-1-turn-2-bare-v3.png

![route-1-turn-2-bare-v3.png](../assets/b0/b066dbeadd6fffb6820ec83555becdc4231d881a52bc63bf01974fce05aa4574.png)

Live source: [versions/epsilon/art/previews/round-21-snake-v3/route-1-turn-2-bare-v3.png](../../versions/epsilon/art/previews/round-21-snake-v3/route-1-turn-2-bare-v3.png)

### route-1-turn-2-v3.png

![route-1-turn-2-v3.png](../assets/bc/bca9f19a88d3d372b567fa936734caf9849853c0dd66fa72c6c3fe7f3500dab3.png)

Live source: [versions/epsilon/art/previews/round-21-snake-v3/route-1-turn-2-v3.png](../../versions/epsilon/art/previews/round-21-snake-v3/route-1-turn-2-v3.png)

### route-1-turn-3-bare-v3.png

![route-1-turn-3-bare-v3.png](../assets/aa/aa1b020b89a84bd2906c46d9e24bbc3f06aacdd94a1e0c00681c49f182bf9340.png)

Live source: [versions/epsilon/art/previews/round-21-snake-v3/route-1-turn-3-bare-v3.png](../../versions/epsilon/art/previews/round-21-snake-v3/route-1-turn-3-bare-v3.png)

### route-1-turn-3-v3.png

![route-1-turn-3-v3.png](../assets/9e/9eedf2a7fa06514cd7a68e5aa4824e3dcd7451d0294c35099e90c002e8ac990c.png)

Live source: [versions/epsilon/art/previews/round-21-snake-v3/route-1-turn-3-v3.png](../../versions/epsilon/art/previews/round-21-snake-v3/route-1-turn-3-v3.png)

### skin-cloth-comparison-v3.proof.png

![skin-cloth-comparison-v3.proof.png](../assets/cb/cbe205c78d9507e7001433e4baaf5554ab6352fc1562c808569ab0b4ac3290cf.png)

Live source: [versions/epsilon/art/previews/round-21-snake-v3/skin-cloth-comparison-v3.proof.png](../../versions/epsilon/art/previews/round-21-snake-v3/skin-cloth-comparison-v3.proof.png)

### snake-motion-v3.proof.png

![snake-motion-v3.proof.png](../assets/c7/c7f69e8b7800ab962c7ed2d3a0cd6c888718ee900e45f8dd0f56f72630f00324.png)

Live source: [versions/epsilon/art/previews/round-21-snake-v3/snake-motion-v3.proof.png](../../versions/epsilon/art/previews/round-21-snake-v3/snake-motion-v3.proof.png)

### start-bare-v3.png

![start-bare-v3.png](../assets/cd/cdb4f9e9dfc63da34067a97854e33d99d7e5a48bd84c2c2ddedf91437169ba53.png)

Live source: [versions/epsilon/art/previews/round-21-snake-v3/start-bare-v3.png](../../versions/epsilon/art/previews/round-21-snake-v3/start-bare-v3.png)

### start-v3.png

![start-v3.png](../assets/21/21843b2e76a296e5156d70f0d40319e8662a99bf1bac0c892d0b4db2c3d77ad3.png)

Live source: [versions/epsilon/art/previews/round-21-snake-v3/start-v3.png](../../versions/epsilon/art/previews/round-21-snake-v3/start-v3.png)

### stopped-early-v3.png

![stopped-early-v3.png](../assets/ec/ecfa3aa8dcf4f1ed391534922436b6293dd5f536e90fb34247db71f5c9faca67.png)

Live source: [versions/epsilon/art/previews/round-21-snake-v3/stopped-early-v3.png](../../versions/epsilon/art/previews/round-21-snake-v3/stopped-early-v3.png) · [versions/epsilon/art/previews/round-21-snake-v3/stopped-late-v3.png](../../versions/epsilon/art/previews/round-21-snake-v3/stopped-late-v3.png)

## Sources, prompts and reports

- [ART-DIRECTION.md](../assets/25/253e79d247d2eebdba298d36b6d1dfaf9d9bb7ab397e004a225e7b5d6a64b7bf.md.txt) — [versions/epsilon/ART-DIRECTION.md](../../versions/epsilon/ART-DIRECTION.md)
- [COORDINATION.md](../assets/d2/d2c9a5fa555c9968159c557306468219223f7e15b87bc7579df21906524e1bc0.md.txt) — [versions/epsilon/COORDINATION.md](../../versions/epsilon/COORDINATION.md)
- [PLAN.md](../assets/56/562da9f42b1297f3d181368b590d4c9e5d007b58174b5b0e96bd565e23655fd3.md.txt) — [versions/epsilon/PLAN.md](../../versions/epsilon/PLAN.md)
- [PRODUCTION.md](../assets/0d/0d927f00b0c1bb93eba987064404e0af672ba6d5acbbe6d9bd7ed64033172698.md.txt) — [versions/epsilon/PRODUCTION.md](../../versions/epsilon/PRODUCTION.md)
- [README.md](../assets/39/3977c18cc03de337b87077986f8cda36fe9d4ff50b28507c500acfaf484e0e7a.md.txt) — [versions/epsilon/README.md](../../versions/epsilon/README.md)
- [README.md](../assets/80/80233ec6fc6f4dffd86bbc40f603903e0ae81bc41a7c6befe46ec0d164436550.md.txt) — [versions/epsilon/art/README.md](../../versions/epsilon/art/README.md)
- [charlie-east.json](../assets/ef/ef0bfd1c953560607aab64e694eff4e7a8456d5bee732092fb9b0f8a7c7de5a5.json) — [versions/epsilon/art/exports/arena-review-v1/charlie-east.json](../../versions/epsilon/art/exports/arena-review-v1/charlie-east.json)
- [head-reference-audit.json](../assets/45/45ffab9ce6491b4828bf64ab774a867abeaae98a7da67638549d34a53c918975.json) — [versions/epsilon/art/exports/engine-validation/snake-v3/head-reference-audit.json](../../versions/epsilon/art/exports/engine-validation/snake-v3/head-reference-audit.json)
- [native-capture.txt](../assets/63/63cb756f81e8a511ba40c3ae6148512825141e7a740830ad8154ce570b7a1c5e.txt) — [versions/epsilon/art/exports/engine-validation/snake-v3/native-capture.txt](../../versions/epsilon/art/exports/engine-validation/snake-v3/native-capture.txt)
- [test_arena_motion_path.txt](../assets/2c/2c0e68e7314414f3ca0e8171bfb90137c3f416fd3120d789a0274a63921debd2.txt) — [versions/epsilon/art/exports/engine-validation/snake-v3/test_arena_motion_path.txt](../../versions/epsilon/art/exports/engine-validation/snake-v3/test_arena_motion_path.txt)
- [test_arena_motion_review.txt](../assets/31/319a5e5b35bbc9d4ad4876ce45f3a388196c5797ee1632996a34e4d33c83810a.txt) — [versions/epsilon/art/exports/engine-validation/snake-v3/test_arena_motion_review.txt](../../versions/epsilon/art/exports/engine-validation/snake-v3/test_arena_motion_review.txt)
- [test_arena_review.txt](../assets/b4/b4daa596dbee1fd5e86e2e960c2d280ad8fba5dd14b48f0e842b8a2870bbdf8d.txt) — [versions/epsilon/art/exports/engine-validation/snake-v3/test_arena_review.txt](../../versions/epsilon/art/exports/engine-validation/snake-v3/test_arena_review.txt)
- [test_arena_review_v2.txt](../assets/54/5433eec0ebf78f7befd2d3a8acb8d431ade2221886053847316d929685231d30.txt) — [versions/epsilon/art/exports/engine-validation/snake-v3/test_arena_review_v2.txt](../../versions/epsilon/art/exports/engine-validation/snake-v3/test_arena_review_v2.txt)
- [test_arena_review_v3.txt](../assets/bd/bd55da7e990c7b0e86720dc53528345e01b0a899db218ed681acd4756954570d.txt) — [versions/epsilon/art/exports/engine-validation/snake-v3/test_arena_review_v3.txt](../../versions/epsilon/art/exports/engine-validation/snake-v3/test_arena_review_v3.txt)
- [test_arena_review_v4.txt](../assets/ec/ec2742c9a2a8ab6cbbd4aa299932547bb4ff26329a557909a8704cafb456554e.txt) — [versions/epsilon/art/exports/engine-validation/snake-v3/test_arena_review_v4.txt](../../versions/epsilon/art/exports/engine-validation/snake-v3/test_arena_review_v4.txt)
- [test_coordinated_head.txt](../assets/09/09cb1fa99ee21915116e487be300fbd195e053eb4b65f7a8bd7a03588e27f193.txt) — [versions/epsilon/art/exports/engine-validation/snake-v3/test_coordinated_head.txt](../../versions/epsilon/art/exports/engine-validation/snake-v3/test_coordinated_head.txt)
- [test_coordination.txt](../assets/ff/ff8a0db6c8fecd356c219ad258a2252fae83895bc882ec36866e8fd7641da3ad.txt) — [versions/epsilon/art/exports/engine-validation/snake-v3/test_coordination.txt](../../versions/epsilon/art/exports/engine-validation/snake-v3/test_coordination.txt)
- [test_directional_review.txt](../assets/da/da7e0ae898b9163062bbf61ede8aa7ee40873d48d781c2eee88eab02e843ad89.txt) — [versions/epsilon/art/exports/engine-validation/snake-v3/test_directional_review.txt](../../versions/epsilon/art/exports/engine-validation/snake-v3/test_directional_review.txt)
- [test_food_library.txt](../assets/dd/ddbb274ce6f62a4d71c702caaeaa2ab31385a43d80a3e4f1baca89de81e76131.txt) — [versions/epsilon/art/exports/engine-validation/snake-v3/test_food_library.txt](../../versions/epsilon/art/exports/engine-validation/snake-v3/test_food_library.txt)
- [test_reference_scene.txt](../assets/03/03a24e13cb243e66657360a0ea26f0461c54aa543e84a8cc424113e51d3bf32a.txt) — [versions/epsilon/art/exports/engine-validation/snake-v3/test_reference_scene.txt](../../versions/epsilon/art/exports/engine-validation/snake-v3/test_reference_scene.txt)
- [test_snake_approved_head.txt](../assets/79/792e47bf534f882d0f6f3174878e49420b29d340d7283b75be192ba312b1a50c.txt) — [versions/epsilon/art/exports/engine-validation/snake-v3/test_snake_approved_head.txt](../../versions/epsilon/art/exports/engine-validation/snake-v3/test_snake_approved_head.txt)
- [test_snake_motion_path.txt](../assets/26/265a2b48f0094c55ea62735bbd780b5e6fc4ee2a9eaac993632180a99d1e7ca5.txt) — [versions/epsilon/art/exports/engine-validation/snake-v3/test_snake_motion_path.txt](../../versions/epsilon/art/exports/engine-validation/snake-v3/test_snake_motion_path.txt)
- [test_snake_rig.txt](../assets/49/49196e829e5703a9908deeac16c74cd6b9f69fd9b78fbee51a4ae580184f7149.txt) — [versions/epsilon/art/exports/engine-validation/snake-v3/test_snake_rig.txt](../../versions/epsilon/art/exports/engine-validation/snake-v3/test_snake_rig.txt)
- [test_snake_skin_cloth.txt](../assets/3e/3ef2b084d55cccaec97969c1069310d178a729a0c818192b6510ccaa3e9d474e.txt) — [versions/epsilon/art/exports/engine-validation/snake-v3/test_snake_skin_cloth.txt](../../versions/epsilon/art/exports/engine-validation/snake-v3/test_snake_skin_cloth.txt)
- [test_sprite_lab.txt](../assets/c8/c86cb88e0685fe6c0981bcba1248a0bf93b9ac055506248a10171edcf66a4dce.txt) — [versions/epsilon/art/exports/engine-validation/snake-v3/test_sprite_lab.txt](../../versions/epsilon/art/exports/engine-validation/snake-v3/test_sprite_lab.txt)
- [test_web_review.txt](../assets/74/74faf8db5f1f52d9f0dc2ed228af9ffdcea58dda04fc030a6e5b3371b94e8c91.txt) — [versions/epsilon/art/exports/engine-validation/snake-v3/test_web_review.txt](../../versions/epsilon/art/exports/engine-validation/snake-v3/test_web_review.txt)
- [manifest.json](../assets/df/df7e619b91897f50aa31fa1374044c1c6a93607520f4d152b6507df03dee13d0.json) — [versions/epsilon/art/exports/snake-rig-v3/manifest.json](../../versions/epsilon/art/exports/snake-rig-v3/manifest.json)
- [validation.json](../assets/6b/6bd1d1271b28a9fa5685cf4895958e63046cfd997c82221138ad3d61bdf30890.json) — [versions/epsilon/art/exports/snake-rig-v3/validation.json](../../versions/epsilon/art/exports/snake-rig-v3/validation.json) · [versions/epsilon/art/source/round-21-snake-v3/packing-v3.json](../../versions/epsilon/art/source/round-21-snake-v3/packing-v3.json)
- [README.md](../assets/61/61ebc549d0d1eb6a469b341369f6a82234452361e316a10baba56b7ad1592367.md.txt) — [versions/epsilon/art/previews/round-21-snake-v3/README.md](../../versions/epsilon/art/previews/round-21-snake-v3/README.md)
- [native-checks-v3.json](../assets/cc/cc8506dc5bb3f2b980ec41d3f94a64c072289325e7e7c944bb23b5df444e4786.json) — [versions/epsilon/art/previews/round-21-snake-v3/native-checks-v3.json](../../versions/epsilon/art/previews/round-21-snake-v3/native-checks-v3.json)
- [skin-cloth-comparison-v3.json](../assets/60/60eb55648b5e639cafe233102751e55b623a70ca3adab3c5fc48643617714938.json) — [versions/epsilon/art/previews/round-21-snake-v3/skin-cloth-comparison-v3.json](../../versions/epsilon/art/previews/round-21-snake-v3/skin-cloth-comparison-v3.json)
- [snake-motion-v3.json](../assets/79/7954029b3cd95ccb832515d1d9be554fb85f5c09a2b265bfb3365eaa0839047c.json) — [versions/epsilon/art/previews/round-21-snake-v3/snake-motion-v3.json](../../versions/epsilon/art/previews/round-21-snake-v3/snake-motion-v3.json)
- [snake_neck.gdshader](../assets/9f/9fb21a084130843430f4ea9ef41f17af21fdd525104a8b0f89d69fa65bdbeb55.gdshader) — [versions/epsilon/presentation/snake_neck.gdshader](../../versions/epsilon/presentation/snake_neck.gdshader)
- [snake_rig.gd](../assets/1a/1a081bd0b7dca02572ac46ae444ee408b1ba902fbd1b1400405f0d70fca642d1.gd) — [versions/epsilon/presentation/snake_rig.gd](../../versions/epsilon/presentation/snake_rig.gd)
- [capture_snake_approved_head.gd](../assets/99/99ae8baca90951f5cefc04b16c8ae992ea42e05e2364e2de35559567736daeea.gd) — [versions/epsilon/tests/capture_snake_approved_head.gd](../../versions/epsilon/tests/capture_snake_approved_head.gd)
- [test_snake_approved_head.gd](../assets/c3/c325e03c6b7d0e69871e71a5417b70f5e6b96226ae907fb0c7d3a35e71a0ed47.gd) — [versions/epsilon/tests/test_snake_approved_head.gd](../../versions/epsilon/tests/test_snake_approved_head.gd)
- [test_snake_skin_cloth.gd](../assets/f7/f745b183f8a97b9f263576e5c0b7b7781e28ddc7f733373289a784d23656867b.gd) — [versions/epsilon/tests/test_snake_skin_cloth.gd](../../versions/epsilon/tests/test_snake_skin_cloth.gd)
- [check_godot.sh](../assets/96/962e6775b89c5be38f7b0655f2edf32b3cefdcbf40340aa9fbb8b53399d62d32.sh) — [versions/epsilon/tools/check_godot.sh](../../versions/epsilon/tools/check_godot.sh)
- [pack_snake_v3.swift](../assets/30/307ca8558888b639101684d0bf67a9b74da579bfa83ffcf85a91a336b4f783c4.swift) — [versions/epsilon/tools/pack_snake_v3.swift](../../versions/epsilon/tools/pack_snake_v3.swift)

## Related documentation

- [Approved / previous / current comparison](../../versions/epsilon/art/previews/round-21-snake-v3/approved-v2-v3-comparison.png)
- [Current review and reproduction](../../versions/epsilon/art/previews/round-21-snake-v3/README.md)
- [Previous skin correction](r21-02-snake-cloth-skin-v2.md)
- [Coordination contract](../../versions/epsilon/COORDINATION.md)

## Archive record

127 source files, 123 distinct file contents. [Entry metadata](../entries/r21-03-approved-head-v3.json) · [Snapshot hashes and provenance](../index.json)
