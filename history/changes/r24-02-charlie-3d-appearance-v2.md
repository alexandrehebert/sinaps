# Charlie 3D appearance v2: snout, eyes, scale groups and patterned cloth

[Main changelog](../../CHANGELOG.md) · [History guide](../README.md) · [Previous change](r24-01-charlie-3d-prototype-v1.md) · [Next change](r24-03-charlie-artwork-v3.md)

Refine the continuous prototype at its unchanged camera and body thickness, with native turn comparisons and a new replay.

Status: review pending. Change date: 2026-11-29.

Files first archived on 2026-11-29. This page displays immutable snapshots; source links open working files.

## What changed

Following the geometry prototype, Alexandre agreed to the next appearance pass. The isolated runtime now has a fuller blunt muzzle and lower jaw, a visible overhead amber pupil, quieter grouped olive/blue-green scales and lighter ventral scutes. Camera, body radius, path movement and the existing main 2D renderer are preserved. The original East identity guides the changes; this is not approved replacement artwork.

The neck cloth has subtle raised folds, a darker burgundy/coral palette, procedural gold diamond stitches, a small knot and shorter attached tips. Inverted-hull outlines apply to the closed collar only; open cloth triangles otherwise render black. No new bitmap art, image-generation prompts, production mesh asset or cloth simulation is introduced.

An independent worker owned the scale shader; the coordinator integrated anatomy, eyes, cloth, native captures, documentation and immutable evidence. A raised-brow trial obscured the eyes and was removed. V2a/v2b/v2c and final captures retain separate names. A Pillow assembly attempt could not run because Pillow is unavailable; the retained Swift comparison tool succeeds at native size without retouching.

The 18 existing suites and independent 3360-pose geometry sweep pass. Final native review covers 24 paired dressed/bare states, 16 short/plain states, identical paused pixels, unchanged source hashes and 30 byte-identical skull samples through held-tail growth. The 30-second real-time replay retains 720 byte-verified source PNGs in a ZIP and a verified H.264 decode. The native workshop was restarted and its live process/clean startup checked; click-based UI acceptance is not claimed.

Appearance remains pending review. The parametric model still approximates the reference; production modeling, painterly finish, matching shadows/camera, real steering/collisions and Web/phone performance remain open. The next milestone is a playable renderer comparison. No commit, push, deployment or external message was performed.

## Verification

All 18 existing suites passed; independent continuous-surface sweep passed 3360 poses and 10712832 triangles with zero reversed/degenerate faces. Final native review passed 24 paired turn states, 16 short/plain states, identical pause pixels and source hashes, plus 30 green skull samples with zero RGB difference through held-tail growth. The 720-frame 744x640 H.264 replay is verified at 24 fps/30 seconds with decoded proof; all source archive CRCs and SHA256 values match. Native process PID 1756 and clean Godot 4.6.3 Compatibility/M1 Pro startup were checked. History build and factory gate passed: 116 generated pages, 3155 immutable files and all 80 changed maintained file states verified, with prior snapshot bindings preserved. Art approval, gameplay steering/collisions, camera matching, Web/phone and performance remain open.

```sh
epsilon/tools/godot.sh --path epsilon --script res://tests/capture_charlie3d.gd --audio-driver Dummy -- --revision=appearance-v2a > epsilon/art/previews/round-38-charlie-3d/native-appearance-v2a.txt 2>&1
epsilon/tools/godot.sh --path epsilon --script res://tests/capture_charlie3d.gd --audio-driver Dummy -- --review --revision=appearance-v2b > epsilon/art/previews/round-38-charlie-3d/native-appearance-v2b.txt 2>&1
epsilon/tools/godot.sh --path epsilon --script res://tests/capture_charlie3d.gd --audio-driver Dummy -- --review --revision=appearance-v2c > epsilon/art/previews/round-38-charlie-3d/native-appearance-v2c.txt 2>&1
epsilon/tools/godot.sh --headless --path epsilon --script res://tests/test_charlie3d.gd > epsilon/art/previews/round-38-charlie-3d/geometry-appearance-v2.txt 2>&1
SINAPS_CHECK_REPORT_DIR=epsilon/art/previews/round-38-charlie-3d/engine-checks-appearance-v2 epsilon/tools/check_godot.sh > epsilon/art/previews/round-38-charlie-3d/suites-appearance-v2.txt 2>&1
epsilon/tools/godot.sh --path epsilon --script res://tests/capture_charlie3d.gd --audio-driver Dummy -- --review --record --revision=appearance-v2-final > epsilon/art/previews/round-38-charlie-3d/native-appearance-v2-final.txt 2>&1
SWIFT_MODULECACHE_PATH=/tmp/sinaps-charlie3d-swift-cache swift -module-cache-path /tmp/sinaps-charlie3d-swift-cache epsilon/tools/encode_coordination_video.swift /tmp/sinaps-charlie3d-appearance-v2-final epsilon/art/previews/round-38-charlie-3d/turns-appearance-v2-final.mp4 24 > epsilon/art/previews/round-38-charlie-3d/encode-appearance-v2.txt 2>&1
SWIFT_MODULECACHE_PATH=/tmp/sinaps-charlie3d-swift-cache swift -module-cache-path /tmp/sinaps-charlie3d-swift-cache epsilon/art/previews/round-38-charlie-3d/compare-appearance-v2.swift > epsilon/art/previews/round-38-charlie-3d/comparison-appearance-v2.txt 2>&1
epsilon/tools/godot.sh --path epsilon --resolution 1200x940 presentation/charlie3d/charlie_3d.tscn > /tmp/sinaps-charlie3d-appearance-v2-interactive.txt 2>&1
ps -axo pid,etime,args | rg 'Godot.*charlie3d/charlie_3d.tscn'
python3 - <<'PY'
from pathlib import Path
import hashlib,json,zipfile
r=Path('epsilon/art/previews/round-38-charlie-3d');report=json.loads((r/'native-frame-archive-appearance-v2.json').read_text());p=r/report['archive']
assert hashlib.sha256(p.read_bytes()).hexdigest()==report['sha256']
with zipfile.ZipFile(p) as z:
 assert len(z.namelist())==720 and z.testzip() is None
 assert all(hashlib.sha256(z.read(n)).digest()==hashlib.sha256((Path('/tmp/sinaps-charlie3d-appearance-v2-final')/n).read_bytes()).digest() for n in z.namelist())
print('PASS 720 archived native frames: CRC and all source SHA256 values')
PY
python3 history/tools/history.py build
python3 tools/factory.py verify --session charlie-3d-appearance-v2
```

## Videos

### turns-appearance-v2-final.mp4

<video controls preload="metadata" src="../assets/3f/3fe20bbd74153928f48f8382b28b6605086778291f67cf2212bccb9717d5dc32.mp4" poster="../assets/4e/4e2010a03c5a2e4b9688eacd627fff7e8e85f15774e5cccbc7c0055fa40e8e95.png"></video>

[Open video](../assets/3f/3fe20bbd74153928f48f8382b28b6605086778291f67cf2212bccb9717d5dc32.mp4)

Live source: [versions/epsilon/art/previews/round-38-charlie-3d/turns-appearance-v2-final.mp4](../../versions/epsilon/art/previews/round-38-charlie-3d/turns-appearance-v2-final.mp4)

## Images and artwork

### comparison-appearance-v2.png

![comparison-appearance-v2.png](../assets/67/676e81bc26a62b65867353cce99199f87e38d610a3f1d97f23ec70f28d8e399c.png)

Live source: [versions/epsilon/art/previews/round-38-charlie-3d/comparison-appearance-v2.png](../../versions/epsilon/art/previews/round-38-charlie-3d/comparison-appearance-v2.png)

### growth-surface-appearance-v2-final.png

![growth-surface-appearance-v2-final.png](../assets/68/68b092279157a424d9f4748d425717f154b9b8350f820a4e00471a484bc6a16e.png)

Live source: [versions/epsilon/art/previews/round-38-charlie-3d/growth-surface-appearance-v2-final.png](../../versions/epsilon/art/previews/round-38-charlie-3d/growth-surface-appearance-v2-final.png)

### growth-surface-appearance-v2b.png

![growth-surface-appearance-v2b.png](../assets/48/486645ee86cabcfe9182ba205e973890ee35134f5dd94846a3ba19122efb324a.png)

Live source: [versions/epsilon/art/previews/round-38-charlie-3d/growth-surface-appearance-v2b.png](../../versions/epsilon/art/previews/round-38-charlie-3d/growth-surface-appearance-v2b.png)

### growth-surface-appearance-v2c.png

![growth-surface-appearance-v2c.png](../assets/39/39748e9cb8466c945eda8c21695779142d6b376d5d492f32e140e533811dfef7.png)

Live source: [versions/epsilon/art/previews/round-38-charlie-3d/growth-surface-appearance-v2c.png](../../versions/epsilon/art/previews/round-38-charlie-3d/growth-surface-appearance-v2c.png)

### route-0-frame-000-appearance-v2-final.png

![route-0-frame-000-appearance-v2-final.png](../assets/66/66d0ef8a66a1bf8d3c2c186e6d333e6e24e80642410e7594961939832cc37ca5.png)

Live source: [versions/epsilon/art/previews/round-38-charlie-3d/route-0-frame-000-appearance-v2-final.png](../../versions/epsilon/art/previews/round-38-charlie-3d/route-0-frame-000-appearance-v2-final.png)

### route-0-frame-060-appearance-v2-final.png

![route-0-frame-060-appearance-v2-final.png](../assets/cc/cc68c0a88d05322766bf61ae7ef8afb341cf955d8aaf578d8074ba2a6a3f3ac1.png)

Live source: [versions/epsilon/art/previews/round-38-charlie-3d/route-0-frame-060-appearance-v2-final.png](../../versions/epsilon/art/previews/round-38-charlie-3d/route-0-frame-060-appearance-v2-final.png)

### route-0-frame-120-appearance-v2-final.png

![route-0-frame-120-appearance-v2-final.png](../assets/d2/d29f21afc50e57c3b98572cef18992f7d2425c82107afa680848497cd96c1346.png)

Live source: [versions/epsilon/art/previews/round-38-charlie-3d/route-0-frame-120-appearance-v2-final.png](../../versions/epsilon/art/previews/round-38-charlie-3d/route-0-frame-120-appearance-v2-final.png)

### route-0-frame-180-appearance-v2-final.png

![route-0-frame-180-appearance-v2-final.png](../assets/2a/2a771b653ef625bbf73fa5caf3114445b5525b3773d26506703aa8bbe446849f.png)

Live source: [versions/epsilon/art/previews/round-38-charlie-3d/route-0-frame-180-appearance-v2-final.png](../../versions/epsilon/art/previews/round-38-charlie-3d/route-0-frame-180-appearance-v2-final.png)

### route-0-frame-239-appearance-v2-final.png

![route-0-frame-239-appearance-v2-final.png](../assets/0c/0ce3893479def3fcfdfea22b7e5edb2ba9ce70f4884956671f4cd0afd694b6ad.png)

Live source: [versions/epsilon/art/previews/round-38-charlie-3d/route-0-frame-239-appearance-v2-final.png](../../versions/epsilon/art/previews/round-38-charlie-3d/route-0-frame-239-appearance-v2-final.png)

### route-1-frame-000-appearance-v2-final.png

![route-1-frame-000-appearance-v2-final.png](../assets/1f/1f03912f66d77e49e5553523f33299d78d08e8e336cd0a6c9d49b861410b2ac5.png)

Live source: [versions/epsilon/art/previews/round-38-charlie-3d/route-1-frame-000-appearance-v2-final.png](../../versions/epsilon/art/previews/round-38-charlie-3d/route-1-frame-000-appearance-v2-final.png)

### route-1-frame-060-appearance-v2-final.png

![route-1-frame-060-appearance-v2-final.png](../assets/28/282fc894e1661ebc95992f5ac90c295eefa1e8008ffec50919924bdd05d1a349.png)

Live source: [versions/epsilon/art/previews/round-38-charlie-3d/route-1-frame-060-appearance-v2-final.png](../../versions/epsilon/art/previews/round-38-charlie-3d/route-1-frame-060-appearance-v2-final.png)

### route-1-frame-120-appearance-v2-final.png

![route-1-frame-120-appearance-v2-final.png](../assets/d2/d2df9513b4432120bf4da56412638d439f5d8a035b3ae3d3ce9c6f7685c7e511.png)

Live source: [versions/epsilon/art/previews/round-38-charlie-3d/route-1-frame-120-appearance-v2-final.png](../../versions/epsilon/art/previews/round-38-charlie-3d/route-1-frame-120-appearance-v2-final.png)

### route-1-frame-180-appearance-v2-final.png

![route-1-frame-180-appearance-v2-final.png](../assets/4a/4a3b8ac6057248960d82aa3aeecf9581a61ed5efb30dacc37ba20473beb7281e.png)

Live source: [versions/epsilon/art/previews/round-38-charlie-3d/route-1-frame-180-appearance-v2-final.png](../../versions/epsilon/art/previews/round-38-charlie-3d/route-1-frame-180-appearance-v2-final.png)

### route-1-frame-239-appearance-v2-final.png

![route-1-frame-239-appearance-v2-final.png](../assets/fd/fd240ce6cc46242a48eacd6f20f49c5cf371243e6e5bca97d85b4322d65f22df.png)

Live source: [versions/epsilon/art/previews/round-38-charlie-3d/route-1-frame-239-appearance-v2-final.png](../../versions/epsilon/art/previews/round-38-charlie-3d/route-1-frame-239-appearance-v2-final.png)

### route-2-frame-000-appearance-v2-final.png

![route-2-frame-000-appearance-v2-final.png](../assets/05/0528cb9f85e31d0e53dabdfd1180233ad8405e161e7bf54f05367ee55a0583f5.png)

Live source: [versions/epsilon/art/previews/round-38-charlie-3d/route-2-frame-000-appearance-v2-final.png](../../versions/epsilon/art/previews/round-38-charlie-3d/route-2-frame-000-appearance-v2-final.png)

### route-2-frame-060-appearance-v2-final.png

![route-2-frame-060-appearance-v2-final.png](../assets/d2/d27388cba26cc55715f802087a3e03bb5d5d3e22cdf79fa39f43b7149ce40035.png)

Live source: [versions/epsilon/art/previews/round-38-charlie-3d/route-2-frame-060-appearance-v2-final.png](../../versions/epsilon/art/previews/round-38-charlie-3d/route-2-frame-060-appearance-v2-final.png)

### route-2-frame-120-appearance-v2-final.png

![route-2-frame-120-appearance-v2-final.png](../assets/c9/c907c1e231a74bd3a4513dba75259ba19a81830bad781a7b9cfb5def857f8026.png)

Live source: [versions/epsilon/art/previews/round-38-charlie-3d/route-2-frame-120-appearance-v2-final.png](../../versions/epsilon/art/previews/round-38-charlie-3d/route-2-frame-120-appearance-v2-final.png)

### route-2-frame-180-appearance-v2-final.png

![route-2-frame-180-appearance-v2-final.png](../assets/bb/bbe833845544d7787b9418c6878b610803575db752a9b4fe47f3b298940b2fd0.png)

Live source: [versions/epsilon/art/previews/round-38-charlie-3d/route-2-frame-180-appearance-v2-final.png](../../versions/epsilon/art/previews/round-38-charlie-3d/route-2-frame-180-appearance-v2-final.png)

### route-2-frame-239-appearance-v2-final.png

![route-2-frame-239-appearance-v2-final.png](../assets/56/568f4566ce1b269c82f4c53c126079213e734e676bfc5e49e32b31366e3304ff.png)

Live source: [versions/epsilon/art/previews/round-38-charlie-3d/route-2-frame-239-appearance-v2-final.png](../../versions/epsilon/art/previews/round-38-charlie-3d/route-2-frame-239-appearance-v2-final.png)

### shorts-appearance-v2-final.png

![shorts-appearance-v2-final.png](../assets/40/407ac25b61d93bd21b869883b7b715191f155f606d73d3f30555e7ff01c641d0.png)

Live source: [versions/epsilon/art/previews/round-38-charlie-3d/shorts-appearance-v2-final.png](../../versions/epsilon/art/previews/round-38-charlie-3d/shorts-appearance-v2-final.png)

### shorts-appearance-v2b.png

![shorts-appearance-v2b.png](../assets/56/56986d6940eff862c4444eef5ba4b19a64e7e0f4efc7d427a1a354c2af2ef8b9.png)

Live source: [versions/epsilon/art/previews/round-38-charlie-3d/shorts-appearance-v2b.png](../../versions/epsilon/art/previews/round-38-charlie-3d/shorts-appearance-v2b.png)

### shorts-appearance-v2c.png

![shorts-appearance-v2c.png](../assets/58/588f3a58b63274953bcead9bf16d591f18e478acf65272701d7277289ebe6258.png)

Live source: [versions/epsilon/art/previews/round-38-charlie-3d/shorts-appearance-v2c.png](../../versions/epsilon/art/previews/round-38-charlie-3d/shorts-appearance-v2c.png)

### turn-appearance-v2-final.png

![turn-appearance-v2-final.png](../assets/3d/3df75510336b8260a4fb6b866e56a11b2df98bf06019bb4cc0d45582cc0f225a.png)

Live source: [versions/epsilon/art/previews/round-38-charlie-3d/turn-appearance-v2-final.png](../../versions/epsilon/art/previews/round-38-charlie-3d/turn-appearance-v2-final.png)

### turn-appearance-v2a.png

![turn-appearance-v2a.png](../assets/98/9826c6af85e9480a219cd238b950198b9b7473feea5b54ae37ae945eef46bde1.png)

Live source: [versions/epsilon/art/previews/round-38-charlie-3d/turn-appearance-v2a.png](../../versions/epsilon/art/previews/round-38-charlie-3d/turn-appearance-v2a.png)

### turn-appearance-v2b.png

![turn-appearance-v2b.png](../assets/c8/c80f7d0d371b5a52bf61ffd6b6cc3213c9e3885e8543783411e0fa747bc7d9c3.png)

Live source: [versions/epsilon/art/previews/round-38-charlie-3d/turn-appearance-v2b.png](../../versions/epsilon/art/previews/round-38-charlie-3d/turn-appearance-v2b.png)

### turn-appearance-v2c.png

![turn-appearance-v2c.png](../assets/df/df4b4e0f29968d71cd8dc058847fa9596734e474d42102adc45b4cbc69d449b5.png)

Live source: [versions/epsilon/art/previews/round-38-charlie-3d/turn-appearance-v2c.png](../../versions/epsilon/art/previews/round-38-charlie-3d/turn-appearance-v2c.png)

### turns-appearance-v2-final.png

![turns-appearance-v2-final.png](../assets/d0/d060c78ece12c8198fa26a2d00c89b0f4aaf3bb9deaa203e547d4cfc65506142.png)

Live source: [versions/epsilon/art/previews/round-38-charlie-3d/turns-appearance-v2-final.png](../../versions/epsilon/art/previews/round-38-charlie-3d/turns-appearance-v2-final.png)

### turns-appearance-v2-final.proof.png

![turns-appearance-v2-final.proof.png](../assets/4e/4e2010a03c5a2e4b9688eacd627fff7e8e85f15774e5cccbc7c0055fa40e8e95.png)

Live source: [versions/epsilon/art/previews/round-38-charlie-3d/turns-appearance-v2-final.proof.png](../../versions/epsilon/art/previews/round-38-charlie-3d/turns-appearance-v2-final.proof.png)

### turns-appearance-v2b.png

![turns-appearance-v2b.png](../assets/72/725d1e7952730bcc6afe5cfed4294aaf5fa8da4a8d7bd311afd35d694e3aca7b.png)

Live source: [versions/epsilon/art/previews/round-38-charlie-3d/turns-appearance-v2b.png](../../versions/epsilon/art/previews/round-38-charlie-3d/turns-appearance-v2b.png)

### turns-appearance-v2c.png

![turns-appearance-v2c.png](../assets/7e/7edb3f291212f0d0b0e9e6d17c4b6c9af012458742087654692080115a1c5ce3.png)

Live source: [versions/epsilon/art/previews/round-38-charlie-3d/turns-appearance-v2c.png](../../versions/epsilon/art/previews/round-38-charlie-3d/turns-appearance-v2c.png)

### workshop-appearance-v2-final.png

![workshop-appearance-v2-final.png](../assets/d5/d5ba04274bba503a5f3e95bde918d0fb1ce1c4ab72655ca5d7d0649d4e7ab599.png)

Live source: [versions/epsilon/art/previews/round-38-charlie-3d/workshop-appearance-v2-final.png](../../versions/epsilon/art/previews/round-38-charlie-3d/workshop-appearance-v2-final.png)

### workshop-appearance-v2a.png

![workshop-appearance-v2a.png](../assets/33/331b8b87903ab514d311587a5a326fe5856c51cae29ead935a4b0ef0afb5ff10.png)

Live source: [versions/epsilon/art/previews/round-38-charlie-3d/workshop-appearance-v2a.png](../../versions/epsilon/art/previews/round-38-charlie-3d/workshop-appearance-v2a.png)

### workshop-appearance-v2b.png

![workshop-appearance-v2b.png](../assets/63/63eb904653cd78f6128dd2c87dcddf37749c16ea101cbbd67b550b2db4cb5e42.png)

Live source: [versions/epsilon/art/previews/round-38-charlie-3d/workshop-appearance-v2b.png](../../versions/epsilon/art/previews/round-38-charlie-3d/workshop-appearance-v2b.png)

### workshop-appearance-v2c.png

![workshop-appearance-v2c.png](../assets/86/86e49318cf9369961b213cc3908e7aee3f235fcf8e95062af77019e79dcfe02d.png)

Live source: [versions/epsilon/art/previews/round-38-charlie-3d/workshop-appearance-v2c.png](../../versions/epsilon/art/previews/round-38-charlie-3d/workshop-appearance-v2c.png)

## Sources, prompts and reports

- [ART-DIRECTION.md](../assets/f2/f22c4b1f801842d4f200eb6dc193fcc4ff181248b6c10bc818beffb6c273c768.md.txt) — [versions/epsilon/ART-DIRECTION.md](../../versions/epsilon/ART-DIRECTION.md)
- [PLAN.md](../assets/30/30df85ab9131e7e5b102430d900d34f4c6acce439c78f53fb35c44b61a16d038.md.txt) — [versions/epsilon/PLAN.md](../../versions/epsilon/PLAN.md)
- [PRODUCTION.md](../assets/8a/8a4fd85f987a44fecbb8dfb8e75ab98266b4960c650c95479b6b4213476b4917.md.txt) — [versions/epsilon/PRODUCTION.md](../../versions/epsilon/PRODUCTION.md)
- [README.md](../assets/57/579828244647969ffa5b1369f8cf774c25a17f0398eb10e3b9d14b8e860353b5.md.txt) — [versions/epsilon/art/previews/round-38-charlie-3d/README.md](../../versions/epsilon/art/previews/round-38-charlie-3d/README.md)
- [appearance-v2.md](../assets/12/12193fed67b0b31a1c5c975a3f254d5cf6cb857762e9164e7390143836ba323e.md.txt) — [versions/epsilon/art/previews/round-38-charlie-3d/appearance-v2.md](../../versions/epsilon/art/previews/round-38-charlie-3d/appearance-v2.md)
- [capture-appearance-v2a.json](../assets/e0/e04dc4f68904ae4a6175ffa04af3cc6892249a8270ec01c1636a76fce98f4d76.json) — [versions/epsilon/art/previews/round-38-charlie-3d/capture-appearance-v2a.json](../../versions/epsilon/art/previews/round-38-charlie-3d/capture-appearance-v2a.json)
- [compare-appearance-v2.swift](../assets/61/6148b8e8f2fb61b342c49c9fdddc929610f448eb8b62d8f2a89a75e981499cb8.swift) — [versions/epsilon/art/previews/round-38-charlie-3d/compare-appearance-v2.swift](../../versions/epsilon/art/previews/round-38-charlie-3d/compare-appearance-v2.swift)
- [comparison-appearance-v2.txt](../assets/01/016e22f5ffa55d9b521966de15f051e32cc32bffb220dc852cdb5e2a2d4e11e0.txt) — [versions/epsilon/art/previews/round-38-charlie-3d/comparison-appearance-v2.txt](../../versions/epsilon/art/previews/round-38-charlie-3d/comparison-appearance-v2.txt)
- [encode-appearance-v2.txt](../assets/d7/d7e27d4c1046b69263f6d7a43eff93bbcc620ea8f2e64e823aa1a51d3abb7d04.txt) — [versions/epsilon/art/previews/round-38-charlie-3d/encode-appearance-v2.txt](../../versions/epsilon/art/previews/round-38-charlie-3d/encode-appearance-v2.txt)
- [test_arena_motion_path.txt](../assets/17/17dbb75789bbcee45b2d2be8b1a55636a5b3f0d88090883b4c2f3821c7661ff4.txt) — [versions/epsilon/art/previews/round-38-charlie-3d/engine-checks-appearance-v2/test_arena_motion_path.txt](../../versions/epsilon/art/previews/round-38-charlie-3d/engine-checks-appearance-v2/test_arena_motion_path.txt)
- [test_arena_motion_review.txt](../assets/0e/0eeac0b6a43cd5b0927315c9cb4605ac372ce00ddaea52313309594046740dfe.txt) — [versions/epsilon/art/previews/round-38-charlie-3d/engine-checks-appearance-v2/test_arena_motion_review.txt](../../versions/epsilon/art/previews/round-38-charlie-3d/engine-checks-appearance-v2/test_arena_motion_review.txt)
- [test_arena_review.txt](../assets/73/733e7b32416f288474fd80854904af3de5fcc187771445b731c7a0798e2bb02a.txt) — [versions/epsilon/art/previews/round-38-charlie-3d/engine-checks-appearance-v2/test_arena_review.txt](../../versions/epsilon/art/previews/round-38-charlie-3d/engine-checks-appearance-v2/test_arena_review.txt)
- [test_arena_review_v2.txt](../assets/e8/e8d34ccd5218ce101b9ab820f416bba330249b92158125fcc30c54e0e4499be0.txt) — [versions/epsilon/art/previews/round-38-charlie-3d/engine-checks-appearance-v2/test_arena_review_v2.txt](../../versions/epsilon/art/previews/round-38-charlie-3d/engine-checks-appearance-v2/test_arena_review_v2.txt)
- [test_arena_review_v3.txt](../assets/04/048e12330667e42b851902fb9660b1a0e2e4bf26bb23ce53b3e9ca92b3674999.txt) — [versions/epsilon/art/previews/round-38-charlie-3d/engine-checks-appearance-v2/test_arena_review_v3.txt](../../versions/epsilon/art/previews/round-38-charlie-3d/engine-checks-appearance-v2/test_arena_review_v3.txt)
- [test_arena_review_v4.txt](../assets/8c/8c16b8097a43aba6b6a3defdc43737a362546ff0073c7f6cbfbe20fecb43eabc.txt) — [versions/epsilon/art/previews/round-38-charlie-3d/engine-checks-appearance-v2/test_arena_review_v4.txt](../../versions/epsilon/art/previews/round-38-charlie-3d/engine-checks-appearance-v2/test_arena_review_v4.txt)
- [test_coordinated_head.txt](../assets/d3/d308003363d75f7285f8b764788c65af7c759bc4d7cab69402dad61329387292.txt) — [versions/epsilon/art/previews/round-38-charlie-3d/engine-checks-appearance-v2/test_coordinated_head.txt](../../versions/epsilon/art/previews/round-38-charlie-3d/engine-checks-appearance-v2/test_coordinated_head.txt)
- [test_coordination.txt](../assets/51/515ae07539ab61aeb145c6ba1d87f7f05e05fb72b5f7faf8d8a0e22f2d0bf0b5.txt) — [versions/epsilon/art/previews/round-38-charlie-3d/engine-checks-appearance-v2/test_coordination.txt](../../versions/epsilon/art/previews/round-38-charlie-3d/engine-checks-appearance-v2/test_coordination.txt)
- [test_directional_review.txt](../assets/02/02bb35986963c808131ee5665ef551f5c3477353e8346fd82367ae1b922d5a24.txt) — [versions/epsilon/art/previews/round-38-charlie-3d/engine-checks-appearance-v2/test_directional_review.txt](../../versions/epsilon/art/previews/round-38-charlie-3d/engine-checks-appearance-v2/test_directional_review.txt)
- [test_food_library.txt](../assets/c3/c3bf9fd3328ebb645919eeb0234877ba4a07557e91e588fdb26bd5c0ad001a3e.txt) — [versions/epsilon/art/previews/round-38-charlie-3d/engine-checks-appearance-v2/test_food_library.txt](../../versions/epsilon/art/previews/round-38-charlie-3d/engine-checks-appearance-v2/test_food_library.txt)
- [test_neck_shoulder.txt](../assets/a2/a2b708a99f9c351d38ec69e3d85ae9ab539483ae658db2372fdfbe28757d8a7d.txt) — [versions/epsilon/art/previews/round-38-charlie-3d/engine-checks-appearance-v2/test_neck_shoulder.txt](../../versions/epsilon/art/previews/round-38-charlie-3d/engine-checks-appearance-v2/test_neck_shoulder.txt)
- [test_reference_scene.txt](../assets/c0/c029667be2e69222373581aa36e245c97bb832b500ad2513620b19d2e21317e0.txt) — [versions/epsilon/art/previews/round-38-charlie-3d/engine-checks-appearance-v2/test_reference_scene.txt](../../versions/epsilon/art/previews/round-38-charlie-3d/engine-checks-appearance-v2/test_reference_scene.txt)
- [test_snake_approved_head.txt](../assets/f0/f0af9c941bf2ceb5ebb89a60055fd87dd89697ec7fec89599dd4955d7d881da6.txt) — [versions/epsilon/art/previews/round-38-charlie-3d/engine-checks-appearance-v2/test_snake_approved_head.txt](../../versions/epsilon/art/previews/round-38-charlie-3d/engine-checks-appearance-v2/test_snake_approved_head.txt)
- [test_snake_motion_path.txt](../assets/f7/f7d709cca8d3fe21dd00902a0c1aa28abae63ff8d9372e8e8a03c62f7d71c6ad.txt) — [versions/epsilon/art/previews/round-38-charlie-3d/engine-checks-appearance-v2/test_snake_motion_path.txt](../../versions/epsilon/art/previews/round-38-charlie-3d/engine-checks-appearance-v2/test_snake_motion_path.txt)
- [test_snake_rig.txt](../assets/f3/f3941742ac514d40c079a1b6372f7abaa121c3507cec7e769efbc76fbedd2a65.txt) — [versions/epsilon/art/previews/round-38-charlie-3d/engine-checks-appearance-v2/test_snake_rig.txt](../../versions/epsilon/art/previews/round-38-charlie-3d/engine-checks-appearance-v2/test_snake_rig.txt)
- [test_snake_skin_cloth.txt](../assets/5a/5a603837909b28de0d80b5acbba53c3d4d8adc5cae0e3bc65e2927bd99fe8792.txt) — [versions/epsilon/art/previews/round-38-charlie-3d/engine-checks-appearance-v2/test_snake_skin_cloth.txt](../../versions/epsilon/art/previews/round-38-charlie-3d/engine-checks-appearance-v2/test_snake_skin_cloth.txt)
- [test_sprite_lab.txt](../assets/62/626d4a240f374a5b1af814f3c30dcafe2c4e039288ec065922102dc8a7a14cba.txt) — [versions/epsilon/art/previews/round-38-charlie-3d/engine-checks-appearance-v2/test_sprite_lab.txt](../../versions/epsilon/art/previews/round-38-charlie-3d/engine-checks-appearance-v2/test_sprite_lab.txt)
- [test_web_review.txt](../assets/e9/e9d6b2d1f8cab96d30352a4eec1a482a03124b91611182294e75e2b723aa49ff.txt) — [versions/epsilon/art/previews/round-38-charlie-3d/engine-checks-appearance-v2/test_web_review.txt](../../versions/epsilon/art/previews/round-38-charlie-3d/engine-checks-appearance-v2/test_web_review.txt)
- [geometry-appearance-v2.txt](../assets/46/4611c871f8a845cab882cbb929e2c8636f633a351e7bc74fa38e2ddea7acebb5.txt) — [versions/epsilon/art/previews/round-38-charlie-3d/geometry-appearance-v2.txt](../../versions/epsilon/art/previews/round-38-charlie-3d/geometry-appearance-v2.txt)
- [growth-surface-appearance-v2-final.json](../assets/09/09fd4b0e74f799a618fcc89bab21d634fe774ac7003a8ebd3655aaa12aafc192.json) — [versions/epsilon/art/previews/round-38-charlie-3d/growth-surface-appearance-v2-final.json](../../versions/epsilon/art/previews/round-38-charlie-3d/growth-surface-appearance-v2-final.json) · [versions/epsilon/art/previews/round-38-charlie-3d/growth-surface-appearance-v2b.json](../../versions/epsilon/art/previews/round-38-charlie-3d/growth-surface-appearance-v2b.json) · [versions/epsilon/art/previews/round-38-charlie-3d/growth-surface-appearance-v2c.json](../../versions/epsilon/art/previews/round-38-charlie-3d/growth-surface-appearance-v2c.json)
- [native-appearance-v2-final.txt](../assets/f5/f53ffce6f2b89a3061aaeef9d9c38c13a53e7b3b60c4cc7de3fa02a9cbd9db60.txt) — [versions/epsilon/art/previews/round-38-charlie-3d/native-appearance-v2-final.txt](../../versions/epsilon/art/previews/round-38-charlie-3d/native-appearance-v2-final.txt)
- [native-appearance-v2a.txt](../assets/1f/1f0c85fd738c2e64b69c006f9455a34af5d31b5a2d6d3c81dd7d8793b2e9c334.txt) — [versions/epsilon/art/previews/round-38-charlie-3d/native-appearance-v2a.txt](../../versions/epsilon/art/previews/round-38-charlie-3d/native-appearance-v2a.txt)
- [native-appearance-v2b.txt](../assets/e5/e50b5f026f77e79a46f16ee92b031e3b23112bc125cf3efd2d8922ccc6867d54.txt) — [versions/epsilon/art/previews/round-38-charlie-3d/native-appearance-v2b.txt](../../versions/epsilon/art/previews/round-38-charlie-3d/native-appearance-v2b.txt)
- [native-appearance-v2c.txt](../assets/f5/f5a1acb4141400ef50c14b70dab355696ca85c08a55b547e9c61e7f06dfb5192.txt) — [versions/epsilon/art/previews/round-38-charlie-3d/native-appearance-v2c.txt](../../versions/epsilon/art/previews/round-38-charlie-3d/native-appearance-v2c.txt)
- [native-checks-appearance-v2-final.json](../assets/d1/d1250377a3ca18066e5907b13047220c0550a4b240837cb32bf385a9c873d15d.json) — [versions/epsilon/art/previews/round-38-charlie-3d/native-checks-appearance-v2-final.json](../../versions/epsilon/art/previews/round-38-charlie-3d/native-checks-appearance-v2-final.json)
- [native-checks-appearance-v2b.json](../assets/9c/9c4388f5f430b39481434fb1b4a70a94132a3db1f61695dbce40c5e8ffa6e517.json) — [versions/epsilon/art/previews/round-38-charlie-3d/native-checks-appearance-v2b.json](../../versions/epsilon/art/previews/round-38-charlie-3d/native-checks-appearance-v2b.json)
- [native-checks-appearance-v2c.json](../assets/f5/f53255884dfa12864b6e2d46d7781dfa96d64688b173f09198db4068d48e6c21.json) — [versions/epsilon/art/previews/round-38-charlie-3d/native-checks-appearance-v2c.json](../../versions/epsilon/art/previews/round-38-charlie-3d/native-checks-appearance-v2c.json)
- [native-frame-archive-appearance-v2.json](../assets/f0/f08f5c72054d3d54890f3822c399bcf434520b39ca5119d8c4eb825b597620fd.json) — [versions/epsilon/art/previews/round-38-charlie-3d/native-frame-archive-appearance-v2.json](../../versions/epsilon/art/previews/round-38-charlie-3d/native-frame-archive-appearance-v2.json)
- [native-frames-appearance-v2-final.zip](../assets/b6/b6488a857b93e90cbbf25f803d5cf5f4f8735ccbf36bbbc2bfb4b57f09364632.zip) — [versions/epsilon/art/previews/round-38-charlie-3d/native-frames-appearance-v2-final.zip](../../versions/epsilon/art/previews/round-38-charlie-3d/native-frames-appearance-v2-final.zip)
- [suites-appearance-v2.txt](../assets/8b/8b6879a8dba171f8b4b753a4ff31d3903e96db0cf2f6583c022b1477532ae73f.txt) — [versions/epsilon/art/previews/round-38-charlie-3d/suites-appearance-v2.txt](../../versions/epsilon/art/previews/round-38-charlie-3d/suites-appearance-v2.txt)
- [turns-appearance-v2-final.json](../assets/f6/f6028ce9ffcc79c90767088e16a589a5e8e4432d1cb21a9f5426f909d4f8b5a9.json) — [versions/epsilon/art/previews/round-38-charlie-3d/turns-appearance-v2-final.json](../../versions/epsilon/art/previews/round-38-charlie-3d/turns-appearance-v2-final.json)
- [charlie_3d.gd](../assets/9d/9d28d31f08a1e3a804b332db71d46f19a13ae5ea09f40a38f5be5d9cd6a7f0f1.gd) — [versions/epsilon/presentation/charlie3d/charlie_3d.gd](../../versions/epsilon/presentation/charlie3d/charlie_3d.gd)
- [charlie_rig_3d.gd](../assets/00/00cbb9e6f0ef6a1383a352088d1335ee22c25fc9734dee2195b9b7328bd71e6d.gd) — [versions/epsilon/presentation/charlie3d/charlie_rig_3d.gd](../../versions/epsilon/presentation/charlie3d/charlie_rig_3d.gd)
- [charlie_skin.gdshader](../assets/b2/b28ae760f2c1ac4afb7ee3d54f7c9a4c2504a53e900c947757a88aa73bb59d12.gdshader) — [versions/epsilon/presentation/charlie3d/charlie_skin.gdshader](../../versions/epsilon/presentation/charlie3d/charlie_skin.gdshader)

## Related documentation

- [Appearance study, comparison and verification](../../versions/epsilon/art/previews/round-38-charlie-3d/appearance-v2.md)
- [Open the native Charlie workshop](../../versions/epsilon/tools/launchers/Launch-charlie-3d.command)

## Archive record

80 source files, 78 distinct file contents. [Entry metadata](../entries/r24-02-charlie-3d-appearance-v2.json) · [Snapshot hashes and provenance](../index.json)
