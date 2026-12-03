# Restore the original triangular bandana and pixel-art finish

[Main changelog](../../CHANGELOG.md) · [History guide](../README.md) · [Previous change](r24-28-charlie-bandana-v1.md) · [Next change](r24-29-charlie-slither-v1.md)

Replace the rejected red strip with the retained coral cloth, broad gold-bearing front triangle and native plum hem, preserving the stable neck attachment.

Status: rejected. Change date: 2026-11-29.

Files first archived on 2026-11-29. This page displays immutable snapshots; source links open working files.

## What changed

Alexandre rejected the directional placement after reviewing this revision: the triangular bib must remain under the neck and the knot over it. Requested next work is an assembled multi-view concept first, then individually fitted cloth for the retained head directions. The runtime and snapshot bytes in this entry are preserved; its numerical attachment checks do not establish the requested anatomical garment hierarchy.

Alexandre rejected v1’s appearance compared with the artwork: its pixelization/outline did not match and the triangular front flap was missing. V2 uses the retained artwork instead of generating new glossy cloth components. The original collar plus the lower gold-bearing triangular point form one bib; the upper tied flap remains separate. Decoded RGBA recomposes the original full master exactly. The assets are cropped without repainting or resampling, preserving coral folds, pixel clusters, plum edges and gold detail. No new image-generation prompt was used. The old v1 entry is marked rejected without changing its immutable artifact bindings.

The wrap and knot retain the current flexible-neck attachment, 25 native pixels behind the skull and on one negative local normal side. Uniform artwork scale maps the original 18.45px knot-to-collar spacing to the current neck half-width plus 0.5px thickness. The broad bib hangs screen-down and fades continuously out of the ventral view toward North; it never rotates upside down in West. The small upper flap follows the fixed knot. There is no full-garment mirror, attachment-side swap, heading-driven z-order switch or independent cloth clock. A native-pixel plum hem delineates wrap from skin; the current complete-snake outer contour and actual head-alpha occlusion remain in use.

Independent checks pass 789,588 assertions / 11,586 poses, with 563 full-rig updates, three routes, five lengths, 0/6/12px lift, all 31 actual head-frame boundaries and dense actual-garment turn samples. Center and knot errors are zero; the maximum tiny-boundary vertex step is 0.00013648px. The 278,064 inspected triangles are finite, nondegenerate and consistently wound within each mesh. Original source palette, 919 opaque bib pixels, 73 gold-class pixels, triangular point, downward hang, smooth visibility, pause/seek/toggle and actual map mode recreation pass.

Native macOS Godot 4.6.3 Compatibility / Apple M1 Pro captures cover 16 paired headings, three paired map turns, short/long lengths, exact pause and exact toggle restoration. A matched-scale comparison shows the original painting, rejected v1 and revised v2. Independent visual review confirms the restored profile triangle and stable short-body attachment. Down-facing views hide most of the bib beneath the skull, leaving upper folds and the bow; that appearance remains for artistic review rather than being called approved.

All 18 required Godot suites pass. The isolated exported map pack loads all three cloth textures and the hem shader, moves and toggles the garment and remembers preferences across mode changes. The final six-second 744×764 / 24fps turn film retains the approved 48px grid; all 144 source PNGs are CRC/SHA256 archived and H264 duration/dimensions/decoded proof pass. Earlier v1 assets and v2 trial captures remain intact. Final artistic approval, playable steering/collision/feeding and Web/phone verification remain separate. No commit, push, deployment or external message was performed.

## Verification

PASS: exact original-art RGBA recomposition; 789,588 checks / 11,586 poses, fixed root, 31 head-frame boundaries, 278,064 actual triangles, original palette/gold/triangle and controls; final native paired views/pause/toggle; all 18 required suites; isolated package; 144 archived PNGs and verified six-second movie. Final artistic and gameplay/Web/phone acceptance remain open. History/factory delivery gate reported separately.

```sh
epsilon/tools/godot.sh --headless --path epsilon --script res://tools/pack_charlie_bandana_v2.gd
epsilon/tools/godot.sh --headless --path epsilon --script res://tests/test_bandana_v2.gd --log-file /Users/axoune/Projects/axoon/sinaps/epsilon/art/previews/round-58-charlie-bandana/geometry-worker-v1.log -- --revision=worker-v1
epsilon/tools/godot.sh --path epsilon --script res://tests/capture_bandana_v2.gd -- --revision=trial-v1
epsilon/tools/godot.sh --path epsilon --script res://tests/capture_bandana_v2.gd -- --revision=final-v1 --record
SINAPS_CHECK_REPORT_DIR=epsilon/art/previews/round-58-charlie-bandana/engine-validation epsilon/tools/check_godot.sh
epsilon/tools/godot.sh --headless --path epsilon --script res://art/previews/round-58-charlie-bandana/assemble-review.gd
epsilon/tools/godot.sh --headless --path epsilon --export-pack "Web proof" /tmp/sinaps-charlie-bandana-art-v2.pck
epsilon/tools/godot.sh --headless --path /tmp/sinaps-bandana-art-pack-probe --quit-after 300 --script res://probe.gd
python3 epsilon/art/previews/round-58-charlie-bandana/archive-frames.py
swift -module-cache-path /tmp/sinaps-bandana-v1-swift-cache epsilon/tools/encode_coordination_video.swift /tmp/sinaps-charlie-bandana-v2-final-v1 epsilon/art/previews/round-58-charlie-bandana/bandana-triangle-v2.mp4 24
python3 history/tools/history.py build
python3 tools/factory.py verify --session charlie-bandana-triangle-v2
```

## Videos

### bandana-triangle-v2.mp4

<video controls preload="metadata" src="../assets/fb/fb4a963102b1dc943450a326c7278707dc4f765380dbd4858f6cb7baef28239c.mp4" poster="../assets/63/63dbcffb4097c8ae44b73f05cde9d37e4292ddea9d547337f0c073b365f8416e.png"></video>

[Open video](../assets/fb/fb4a963102b1dc943450a326c7278707dc4f765380dbd4858f6cb7baef28239c.mp4)

Live source: [versions/epsilon/art/previews/round-58-charlie-bandana/bandana-triangle-v2.mp4](../../versions/epsilon/art/previews/round-58-charlie-bandana/bandana-triangle-v2.mp4)

## Images and artwork

### bib.png

![bib.png](../assets/97/97857da8e3313ce1cd6356336215872c737090601efc517cd88d09f5d740129f.png)

Live source: [versions/epsilon/art/exports/charlie-bandana-v2/bib.png](../../versions/epsilon/art/exports/charlie-bandana-v2/bib.png)

### bow.png

![bow.png](../assets/fe/fe61e16acb8f4d8fc2d4e57a2dc53a6fb26e94388d02474ebba9bb7bdcce809f.png)

Live source: [versions/epsilon/art/exports/charlie-bandana-v2/bow.png](../../versions/epsilon/art/exports/charlie-bandana-v2/bow.png)

### wrap.png

![wrap.png](../assets/af/af46c7d697a90a5099c116018e10b6d162e36aba5c3fa5597c898a8ab6dfa568.png)

Live source: [versions/epsilon/art/exports/charlie-bandana-v2/wrap.png](../../versions/epsilon/art/exports/charlie-bandana-v2/wrap.png)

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

### bandana-triangle-v2.proof.png

![bandana-triangle-v2.proof.png](../assets/63/63dbcffb4097c8ae44b73f05cde9d37e4292ddea9d547337f0c073b365f8416e.png)

Live source: [versions/epsilon/art/previews/round-58-charlie-bandana/bandana-triangle-v2.proof.png](../../versions/epsilon/art/previews/round-58-charlie-bandana/bandana-triangle-v2.proof.png)

### desktop-bandana-control-final-v1.png

![desktop-bandana-control-final-v1.png](../assets/e2/e2773235b8ce70ca99c0d6b8c7bb8c4b882fb989965338fc00b9da2770510a89.png)

Live source: [versions/epsilon/art/previews/round-58-charlie-bandana/desktop-bandana-control-final-v1.png](../../versions/epsilon/art/previews/round-58-charlie-bandana/desktop-bandana-control-final-v1.png)

### desktop-bandana-control-trial-v1.png

![desktop-bandana-control-trial-v1.png](../assets/02/02eda0c668763c4501e52d89900d6ae5925ec98e4cda67269b18effa6e0ba9eb.png)

Live source: [versions/epsilon/art/previews/round-58-charlie-bandana/desktop-bandana-control-trial-v1.png](../../versions/epsilon/art/previews/round-58-charlie-bandana/desktop-bandana-control-trial-v1.png)

### east-detail-4x-v1.png

![east-detail-4x-v1.png](../assets/e3/e39b0ffb937ea4fca5cd1f27de665d3b19f756550ec26afcb5e3ef41670c2c5c.png)

Live source: [versions/epsilon/art/previews/round-58-charlie-bandana/east-detail-4x-v1.png](../../versions/epsilon/art/previews/round-58-charlie-bandana/east-detail-4x-v1.png)

### headings-dressed-above-bare-final-v1.png

![headings-dressed-above-bare-final-v1.png](../assets/2c/2c094250c55d39a6d1e7fc8e117cf88152f79fa5d29c463423b6c5f89732d4ef.png)

Live source: [versions/epsilon/art/previews/round-58-charlie-bandana/headings-dressed-above-bare-final-v1.png](../../versions/epsilon/art/previews/round-58-charlie-bandana/headings-dressed-above-bare-final-v1.png)

### headings-dressed-above-bare-trial-v1.png

![headings-dressed-above-bare-trial-v1.png](../assets/12/12a454f7512c3c88da0afdb5c50788e7f1e3d8adc6771004223b804fcbe79893.png)

Live source: [versions/epsilon/art/previews/round-58-charlie-bandana/headings-dressed-above-bare-trial-v1.png](../../versions/epsilon/art/previews/round-58-charlie-bandana/headings-dressed-above-bare-trial-v1.png)

### map-route-0-bare-final-v1.png

![map-route-0-bare-final-v1.png](../assets/f1/f1e4a2d9b4c7c29922aab45fd0c0c227ef84a8b654cb8b23a46d8545e7c62505.png)

Live source: [versions/epsilon/art/previews/round-58-charlie-bandana/map-route-0-bare-final-v1.png](../../versions/epsilon/art/previews/round-58-charlie-bandana/map-route-0-bare-final-v1.png) · [versions/epsilon/art/previews/round-58-charlie-bandana/map-route-0-bare-trial-v1.png](../../versions/epsilon/art/previews/round-58-charlie-bandana/map-route-0-bare-trial-v1.png)

### map-route-0-dressed-final-v1.png

![map-route-0-dressed-final-v1.png](../assets/78/78f37e8436aef932228c0088da8b3bd23523f55037b0bb437111690f724df785.png)

Live source: [versions/epsilon/art/previews/round-58-charlie-bandana/map-route-0-dressed-final-v1.png](../../versions/epsilon/art/previews/round-58-charlie-bandana/map-route-0-dressed-final-v1.png)

### map-route-0-dressed-trial-v1.png

![map-route-0-dressed-trial-v1.png](../assets/50/5050ca668d036afe1e9d9ffc8928013a4aca810997cc0f7061025ed155b4d419.png)

Live source: [versions/epsilon/art/previews/round-58-charlie-bandana/map-route-0-dressed-trial-v1.png](../../versions/epsilon/art/previews/round-58-charlie-bandana/map-route-0-dressed-trial-v1.png)

### map-route-1-bare-final-v1.png

![map-route-1-bare-final-v1.png](../assets/cd/cd47ae4d98a1acce7124a56a81723f9e02d611c609b8fa36292eec0acdb32f39.png)

Live source: [versions/epsilon/art/previews/round-58-charlie-bandana/map-route-1-bare-final-v1.png](../../versions/epsilon/art/previews/round-58-charlie-bandana/map-route-1-bare-final-v1.png) · [versions/epsilon/art/previews/round-58-charlie-bandana/map-route-1-bare-trial-v1.png](../../versions/epsilon/art/previews/round-58-charlie-bandana/map-route-1-bare-trial-v1.png)

### map-route-1-dressed-final-v1.png

![map-route-1-dressed-final-v1.png](../assets/00/002d2e0130ac420dfe91866a2a694d8d2b143cf3be774d54e1f938fc59eb629c.png)

Live source: [versions/epsilon/art/previews/round-58-charlie-bandana/map-route-1-dressed-final-v1.png](../../versions/epsilon/art/previews/round-58-charlie-bandana/map-route-1-dressed-final-v1.png)

### map-route-1-dressed-trial-v1.png

![map-route-1-dressed-trial-v1.png](../assets/56/56b054abe3176f2d85f157503a244657941085930f958e487f0cda1eea670f9e.png)

Live source: [versions/epsilon/art/previews/round-58-charlie-bandana/map-route-1-dressed-trial-v1.png](../../versions/epsilon/art/previews/round-58-charlie-bandana/map-route-1-dressed-trial-v1.png)

### map-route-2-bare-final-v1.png

![map-route-2-bare-final-v1.png](../assets/a9/a9b8aeb5756b1683e0bf7397528b3d4714a3880022d1923f9f29a3d165adfbad.png)

Live source: [versions/epsilon/art/previews/round-58-charlie-bandana/map-route-2-bare-final-v1.png](../../versions/epsilon/art/previews/round-58-charlie-bandana/map-route-2-bare-final-v1.png) · [versions/epsilon/art/previews/round-58-charlie-bandana/map-route-2-bare-trial-v1.png](../../versions/epsilon/art/previews/round-58-charlie-bandana/map-route-2-bare-trial-v1.png)

### map-route-2-dressed-final-v1.png

![map-route-2-dressed-final-v1.png](../assets/c8/c8c1f3a22cafc0937cfd7ea22a25ddb0e123e81beaece4d51a5585162515f493.png)

Live source: [versions/epsilon/art/previews/round-58-charlie-bandana/map-route-2-dressed-final-v1.png](../../versions/epsilon/art/previews/round-58-charlie-bandana/map-route-2-dressed-final-v1.png)

### map-route-2-dressed-trial-v1.png

![map-route-2-dressed-trial-v1.png](../assets/b9/b912958dafb52b5c4657b6a1d9569c33bd8485cad7df41c7fc7b3238405c95a1.png)

Live source: [versions/epsilon/art/previews/round-58-charlie-bandana/map-route-2-dressed-trial-v1.png](../../versions/epsilon/art/previews/round-58-charlie-bandana/map-route-2-dressed-trial-v1.png)

### map-tight-length-1-final-v1.png

![map-tight-length-1-final-v1.png](../assets/9a/9ae1fc8fb869d415c5fe25926267c6b445ed26e3d889988ba2a894fbcdeb3695.png)

Live source: [versions/epsilon/art/previews/round-58-charlie-bandana/map-tight-length-1-final-v1.png](../../versions/epsilon/art/previews/round-58-charlie-bandana/map-tight-length-1-final-v1.png)

### map-tight-length-1-trial-v1.png

![map-tight-length-1-trial-v1.png](../assets/d8/d8e3ffe7dac98604b1052f328193e4e970957e8e8f04c5842a0f330c7976afda.png)

Live source: [versions/epsilon/art/previews/round-58-charlie-bandana/map-tight-length-1-trial-v1.png](../../versions/epsilon/art/previews/round-58-charlie-bandana/map-tight-length-1-trial-v1.png)

### map-tight-length-10-final-v1.png

![map-tight-length-10-final-v1.png](../assets/c6/c64f52e0b1b60178d6ce541cff6fff28ef29ef77c8abdc26b3dd86895b8d1fde.png)

Live source: [versions/epsilon/art/previews/round-58-charlie-bandana/map-tight-length-10-final-v1.png](../../versions/epsilon/art/previews/round-58-charlie-bandana/map-tight-length-10-final-v1.png)

### map-tight-length-10-trial-v1.png

![map-tight-length-10-trial-v1.png](../assets/fe/febd450e708cf43d95c91cc99dd5a62c8d8f3cc34a260eca9af20a70018b9d53.png)

Live source: [versions/epsilon/art/previews/round-58-charlie-bandana/map-tight-length-10-trial-v1.png](../../versions/epsilon/art/previews/round-58-charlie-bandana/map-tight-length-10-trial-v1.png)

### map-tight-length-2-final-v1.png

![map-tight-length-2-final-v1.png](../assets/f0/f05406f7461c66178bbffc279b9e42e9a8495552160c5d27bb32bd87fc12dbe1.png)

Live source: [versions/epsilon/art/previews/round-58-charlie-bandana/map-tight-length-2-final-v1.png](../../versions/epsilon/art/previews/round-58-charlie-bandana/map-tight-length-2-final-v1.png)

### map-tight-length-2-trial-v1.png

![map-tight-length-2-trial-v1.png](../assets/8e/8e18efaaee8e85b6ea3488966334499c3e7216d4cf122142cd9cccecc208751f.png)

Live source: [versions/epsilon/art/previews/round-58-charlie-bandana/map-tight-length-2-trial-v1.png](../../versions/epsilon/art/previews/round-58-charlie-bandana/map-tight-length-2-trial-v1.png)

### map-tight-length-6-final-v1.png

![map-tight-length-6-final-v1.png](../assets/a0/a024643eb2f36772044bd9fa9496574a2329e1c11bee1d01e2b34f6af4203ab7.png)

Live source: [versions/epsilon/art/previews/round-58-charlie-bandana/map-tight-length-6-final-v1.png](../../versions/epsilon/art/previews/round-58-charlie-bandana/map-tight-length-6-final-v1.png)

### map-tight-length-6-trial-v1.png

![map-tight-length-6-trial-v1.png](../assets/5d/5d8ffdbada57b95171d57be65099324e5bc4c07689da356152ea1e17b6888348.png)

Live source: [versions/epsilon/art/previews/round-58-charlie-bandana/map-tight-length-6-trial-v1.png](../../versions/epsilon/art/previews/round-58-charlie-bandana/map-tight-length-6-trial-v1.png)

### reference-previous-revised-4x-v1.png

![reference-previous-revised-4x-v1.png](../assets/d2/d2c7ac99a1900abd321eaae4af0b4b8dfa7ed6fdcff63bd54c56b08aae042a28.png)

Live source: [versions/epsilon/art/previews/round-58-charlie-bandana/reference-previous-revised-4x-v1.png](../../versions/epsilon/art/previews/round-58-charlie-bandana/reference-previous-revised-4x-v1.png)

## Sources, prompts and reports

- [ART-DIRECTION.md](../assets/43/432b73843903a4b968b4955336de7f3b647b0f935b22a36595d659c8a542240d.md.txt) — [versions/epsilon/ART-DIRECTION.md](../../versions/epsilon/ART-DIRECTION.md)
- [COORDINATION.md](../assets/9d/9d61a739e968a057b9f371935d7b894d5cc99e2b60e3e15c64e8457c716ad673.md.txt) — [versions/epsilon/COORDINATION.md](../../versions/epsilon/COORDINATION.md)
- [PLAN.md](../assets/4e/4e325edb9d8aca8a5086d3e64f742d110da00d3a2e9b8ff6e4a81e8a569358ba.md.txt) — [versions/epsilon/PLAN.md](../../versions/epsilon/PLAN.md)
- [PRODUCTION.md](../assets/5e/5e434be0d7bb5722297b82243a8a0d63638124d58fbb604de358947f75a94afe.md.txt) — [versions/epsilon/PRODUCTION.md](../../versions/epsilon/PRODUCTION.md)
- [README.md](../assets/40/4094df2e2f178f3235b4f03fdab674e911d7e775cd13d1bfaa88136527e3d525.md.txt) — [versions/epsilon/README.md](../../versions/epsilon/README.md)
- [manifest.json](../assets/0e/0ee918b124a83f1bc2ac75075513e769f6e58173aa37d8eb13ab0069c5b334ed.json) — [versions/epsilon/art/exports/charlie-bandana-v2/manifest.json](../../versions/epsilon/art/exports/charlie-bandana-v2/manifest.json)
- [README.md](../assets/5d/5d75f45b5ef58e298e127ec15fd4d32ba643285f96d4be7c3939c9bbeb9a3e92.md.txt) — [versions/epsilon/art/previews/round-58-charlie-bandana/README.md](../../versions/epsilon/art/previews/round-58-charlie-bandana/README.md)
- [archive-frames.py](../assets/f2/f21a36bf6c2b73abb6e24a69ac5d758f582625cbfbc15df7eecf1f09e7e41065.py) — [versions/epsilon/art/previews/round-58-charlie-bandana/archive-frames.py](../../versions/epsilon/art/previews/round-58-charlie-bandana/archive-frames.py)
- [assemble-review.gd](../assets/e2/e24d29349cd4a14013b6e1b848f3c8428aeac4bc13cd5dcdecf0bc10ee8970b4.gd) — [versions/epsilon/art/previews/round-58-charlie-bandana/assemble-review.gd](../../versions/epsilon/art/previews/round-58-charlie-bandana/assemble-review.gd)
- [bandana-triangle-v2.json](../assets/71/71a361c4449efa1147449153c7fa609727665947c8790ebf5efb9546327ad30d.json) — [versions/epsilon/art/previews/round-58-charlie-bandana/bandana-triangle-v2.json](../../versions/epsilon/art/previews/round-58-charlie-bandana/bandana-triangle-v2.json)
- [encode-v2.log](../assets/6b/6b991658838c6b199049ecaee5c103aa09d9c266066c0d3f6558eaaf25fbfe9b.log) — [versions/epsilon/art/previews/round-58-charlie-bandana/encode-v2.log](../../versions/epsilon/art/previews/round-58-charlie-bandana/encode-v2.log)
- [engine-suite-v1.log](../assets/77/77bf3a91fa8bf0aa1a0c4b053bed367f0958de7b20023884b87c1b376498aa10.log) — [versions/epsilon/art/previews/round-58-charlie-bandana/engine-suite-v1.log](../../versions/epsilon/art/previews/round-58-charlie-bandana/engine-suite-v1.log)
- [test_arena_motion_path.txt](../assets/ff/ffd82d8abac8b46d1baf09a08fddc1bf0961a10de6428ff40f311e928f6335ab.txt) — [versions/epsilon/art/previews/round-58-charlie-bandana/engine-validation/test_arena_motion_path.txt](../../versions/epsilon/art/previews/round-58-charlie-bandana/engine-validation/test_arena_motion_path.txt)
- [test_arena_motion_review.txt](../assets/f7/f74bf816b404a1e837e9491723e47978fa09ce671b8c5b026d6e6d791dba41ab.txt) — [versions/epsilon/art/previews/round-58-charlie-bandana/engine-validation/test_arena_motion_review.txt](../../versions/epsilon/art/previews/round-58-charlie-bandana/engine-validation/test_arena_motion_review.txt)
- [test_arena_review.txt](../assets/c8/c89487bd1cf774e4fee90d1b4b6b6941d26feec6dfe7cab284aa4743729a9bc1.txt) — [versions/epsilon/art/previews/round-58-charlie-bandana/engine-validation/test_arena_review.txt](../../versions/epsilon/art/previews/round-58-charlie-bandana/engine-validation/test_arena_review.txt)
- [test_arena_review_v2.txt](../assets/a4/a4d830b2b258e7450dce5824b42498eb24f0873734e6d470b5065b56b8c9e1d8.txt) — [versions/epsilon/art/previews/round-58-charlie-bandana/engine-validation/test_arena_review_v2.txt](../../versions/epsilon/art/previews/round-58-charlie-bandana/engine-validation/test_arena_review_v2.txt)
- [test_arena_review_v3.txt](../assets/99/9960166702d29cb5d45fea52c79b797aeb37271287d5415a5728f0ff3f9c21d0.txt) — [versions/epsilon/art/previews/round-58-charlie-bandana/engine-validation/test_arena_review_v3.txt](../../versions/epsilon/art/previews/round-58-charlie-bandana/engine-validation/test_arena_review_v3.txt)
- [test_arena_review_v4.txt](../assets/91/9131057506fd251d5dff4c3a684aa21859662127ddc94aab1188617fa6d5239f.txt) — [versions/epsilon/art/previews/round-58-charlie-bandana/engine-validation/test_arena_review_v4.txt](../../versions/epsilon/art/previews/round-58-charlie-bandana/engine-validation/test_arena_review_v4.txt)
- [test_coordinated_head.txt](../assets/1f/1f06ace42b9cf5f52547c3150a1baea6d7b8cc7728db215f001b741fc0e9f0a3.txt) — [versions/epsilon/art/previews/round-58-charlie-bandana/engine-validation/test_coordinated_head.txt](../../versions/epsilon/art/previews/round-58-charlie-bandana/engine-validation/test_coordinated_head.txt)
- [test_coordination.txt](../assets/c3/c3ad0411545d2424283fda97baeff6830bb5b6303f188f2e1a5d34bb78193923.txt) — [versions/epsilon/art/previews/round-58-charlie-bandana/engine-validation/test_coordination.txt](../../versions/epsilon/art/previews/round-58-charlie-bandana/engine-validation/test_coordination.txt)
- [test_directional_review.txt](../assets/6d/6d0d013a2e4fc3441a3a10a26216476652a596438afb77392e06a723933efbd2.txt) — [versions/epsilon/art/previews/round-58-charlie-bandana/engine-validation/test_directional_review.txt](../../versions/epsilon/art/previews/round-58-charlie-bandana/engine-validation/test_directional_review.txt)
- [test_food_library.txt](../assets/54/543f7e9836db81654d5e50ef7883b7c3985c70d08cdbfbc385e96126b295614e.txt) — [versions/epsilon/art/previews/round-58-charlie-bandana/engine-validation/test_food_library.txt](../../versions/epsilon/art/previews/round-58-charlie-bandana/engine-validation/test_food_library.txt)
- [test_neck_shoulder.txt](../assets/27/2751c1896a98a5be8fe3a6d3dfaca64ea241c02766635736ae39ba7119c477c3.txt) — [versions/epsilon/art/previews/round-58-charlie-bandana/engine-validation/test_neck_shoulder.txt](../../versions/epsilon/art/previews/round-58-charlie-bandana/engine-validation/test_neck_shoulder.txt)
- [test_reference_scene.txt](../assets/db/dbe35645498158383b5d589ced6c3801204362cc6fa04a47c50d08bfdf18c1f8.txt) — [versions/epsilon/art/previews/round-58-charlie-bandana/engine-validation/test_reference_scene.txt](../../versions/epsilon/art/previews/round-58-charlie-bandana/engine-validation/test_reference_scene.txt)
- [test_snake_approved_head.txt](../assets/02/0219a5b91d5a2928b55e513567278e1a4e8fb83c982e72aba3a6fd45c5720db7.txt) — [versions/epsilon/art/previews/round-58-charlie-bandana/engine-validation/test_snake_approved_head.txt](../../versions/epsilon/art/previews/round-58-charlie-bandana/engine-validation/test_snake_approved_head.txt)
- [test_snake_motion_path.txt](../assets/d9/d94cc3565133511d4f130cd1f858fbda0f471a5e15f73ea60191f1bf4c717c02.txt) — [versions/epsilon/art/previews/round-58-charlie-bandana/engine-validation/test_snake_motion_path.txt](../../versions/epsilon/art/previews/round-58-charlie-bandana/engine-validation/test_snake_motion_path.txt)
- [test_snake_rig.txt](../assets/07/07348680ae3f9d66659a819e68182bdb86431071a5fa20ddb60ce921d337d357.txt) — [versions/epsilon/art/previews/round-58-charlie-bandana/engine-validation/test_snake_rig.txt](../../versions/epsilon/art/previews/round-58-charlie-bandana/engine-validation/test_snake_rig.txt)
- [test_snake_skin_cloth.txt](../assets/4d/4d017dabd2919af5f10c2a9eb59575be619b59276891da43fdae4ec9586bde43.txt) — [versions/epsilon/art/previews/round-58-charlie-bandana/engine-validation/test_snake_skin_cloth.txt](../../versions/epsilon/art/previews/round-58-charlie-bandana/engine-validation/test_snake_skin_cloth.txt)
- [test_sprite_lab.txt](../assets/9a/9a8303c1718ff7d38d101251105670d54f8b8a8de7394f3962f4f2068e521f0a.txt) — [versions/epsilon/art/previews/round-58-charlie-bandana/engine-validation/test_sprite_lab.txt](../../versions/epsilon/art/previews/round-58-charlie-bandana/engine-validation/test_sprite_lab.txt)
- [test_web_review.txt](../assets/ae/ae554a153ad767ad0a77978461aa62412f597214235b3f9c073dcfc918ea5dad.txt) — [versions/epsilon/art/previews/round-58-charlie-bandana/engine-validation/test_web_review.txt](../../versions/epsilon/art/previews/round-58-charlie-bandana/engine-validation/test_web_review.txt)
- [frame-archive-v1.json](../assets/97/97bed27e9f20523a79af3777f37c283cdf2361fba2962b1ed251bef909d3ceed.json) — [versions/epsilon/art/previews/round-58-charlie-bandana/frame-archive-v1.json](../../versions/epsilon/art/previews/round-58-charlie-bandana/frame-archive-v1.json)
- [geometry-checks-worker-v1.json](../assets/03/0363466b98b5839139153ac8b243508c2bc3f8c989df0e8693289070e97e592f.json) — [versions/epsilon/art/previews/round-58-charlie-bandana/geometry-checks-worker-v1.json](../../versions/epsilon/art/previews/round-58-charlie-bandana/geometry-checks-worker-v1.json)
- [geometry-worker-v1.log](../assets/c4/c4694cf18009a62dced53b5b9d04a570fd5413583b9d657f7ba828781febdedc.log) — [versions/epsilon/art/previews/round-58-charlie-bandana/geometry-worker-v1.log](../../versions/epsilon/art/previews/round-58-charlie-bandana/geometry-worker-v1.log)
- [native-checks-final-v1.json](../assets/46/46d968e30d488ff9ccaf1bcd804e859cc4d011845279e9956614ecae8bfa0529.json) — [versions/epsilon/art/previews/round-58-charlie-bandana/native-checks-final-v1.json](../../versions/epsilon/art/previews/round-58-charlie-bandana/native-checks-final-v1.json)
- [native-checks-trial-v1.json](../assets/3c/3c6ca30530abe18638268842a9cd8aad416149e891357787d156b348f1495b1e.json) — [versions/epsilon/art/previews/round-58-charlie-bandana/native-checks-trial-v1.json](../../versions/epsilon/art/previews/round-58-charlie-bandana/native-checks-trial-v1.json)
- [native-final-v1.log](../assets/8e/8e59841a1e0606730e2ad322a7f62add33be02b9a211b41906c75135c4bd9f08.log) — [versions/epsilon/art/previews/round-58-charlie-bandana/native-final-v1.log](../../versions/epsilon/art/previews/round-58-charlie-bandana/native-final-v1.log)
- [native-frames-v1.zip](../assets/b0/b09ebc45d07bd4e39f38fee65d2da1b5106096c5585f8a351ea48e04a04c6f79.zip) — [versions/epsilon/art/previews/round-58-charlie-bandana/native-frames-v1.zip](../../versions/epsilon/art/previews/round-58-charlie-bandana/native-frames-v1.zip)
- [native-trial-v1.log](../assets/6d/6d811a05cab857ba278e81cdab12af4b1fd8a5a4fbb6abc33ceb53d3be2e82d7.log) — [versions/epsilon/art/previews/round-58-charlie-bandana/native-trial-v1.log](../../versions/epsilon/art/previews/round-58-charlie-bandana/native-trial-v1.log)
- [pack-checks-v2.json](../assets/ee/eeec9c9874d975442096921125229637fdefa006ded668c96051510da22ec84b.json) — [versions/epsilon/art/previews/round-58-charlie-bandana/pack-checks-v2.json](../../versions/epsilon/art/previews/round-58-charlie-bandana/pack-checks-v2.json)
- [pack-export-v2.log](../assets/29/292522400097c11b4ae980d04afe35bb874833d61690c0611d209feb5efc3f5d.log) — [versions/epsilon/art/previews/round-58-charlie-bandana/pack-export-v2.log](../../versions/epsilon/art/previews/round-58-charlie-bandana/pack-export-v2.log)
- [pack-probe-v2.log](../assets/b1/b1e465103755c7e38038d759c92f2a74490a1e2b757a88d4485b4f76dede8f1b.log) — [versions/epsilon/art/previews/round-58-charlie-bandana/pack-probe-v2.log](../../versions/epsilon/art/previews/round-58-charlie-bandana/pack-probe-v2.log)
- [pack-probe.gd](../assets/c3/c396c99187404e1ddd58a65600d65cde01227bc31383218191323e8b4c542bd9.gd) — [versions/epsilon/art/previews/round-58-charlie-bandana/pack-probe.gd](../../versions/epsilon/art/previews/round-58-charlie-bandana/pack-probe.gd)
- [export_presets.cfg](../assets/a8/a817371a0721472f59f761764d1f01463ca567c3d7cc5e7b9d0bca6b9c2e1157.cfg) — [versions/epsilon/export_presets.cfg](../../versions/epsilon/export_presets.cfg)
- [head_led_bandana.gd](../assets/e2/e2268b958b0be4794ee5b504ad40b86f604f1fd74c382dc9dbff9c565340f262.gd) — [versions/epsilon/presentation/charlie2d/head_led_bandana.gd](../../versions/epsilon/presentation/charlie2d/head_led_bandana.gd)
- [head_led_bandana_hem.gdshader](../assets/56/561e881478d1bea32f970422270811fd0f4d165f57e76934961ee99b4caaa206.gdshader) — [versions/epsilon/presentation/charlie2d/head_led_bandana_hem.gdshader](../../versions/epsilon/presentation/charlie2d/head_led_bandana_hem.gdshader)
- [capture_bandana_v2.gd](../assets/da/da91cf8839ebc3aaf700d6b3ead51b5a27ec9de7abcc0e81cea4dbac5f876d59.gd) — [versions/epsilon/tests/capture_bandana_v2.gd](../../versions/epsilon/tests/capture_bandana_v2.gd)
- [test_bandana_v2.gd](../assets/c3/c337da3e175ade7e310731b752c5cf4983c180d645b05f23de3c328b0deb57ef.gd) — [versions/epsilon/tests/test_bandana_v2.gd](../../versions/epsilon/tests/test_bandana_v2.gd)
- [pack_charlie_bandana_v2.gd](../assets/24/243593310da7f3c826adc2e89974766420a16dbf04f560d8a666653c0a90f36e.gd) — [versions/epsilon/tools/pack_charlie_bandana_v2.gd](../../versions/epsilon/tools/pack_charlie_bandana_v2.gd)

## Related documentation

- [Reference / rejected / revised at nearest 4x](../../versions/epsilon/art/previews/round-58-charlie-bandana/reference-previous-revised-4x-v1.png)
- [Native triangular-bandana turn movie](../../versions/epsilon/art/previews/round-58-charlie-bandana/bandana-triangle-v2.mp4)
- [Review and verification](../../versions/epsilon/art/previews/round-58-charlie-bandana/README.md)

## Archive record

83 source files, 80 distinct file contents. [Entry metadata](../entries/r24-29-charlie-bandana-triangle-v2.json) · [Snapshot hashes and provenance](../index.json)
