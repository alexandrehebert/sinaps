# Charlie artwork v3: original painted scales, cream belly and bare neck

[Main changelog](../../CHANGELOG.md) · [History guide](../README.md) · [Previous change](r24-02-charlie-3d-appearance-v2.md) · [Next change](r24-04-charlie-2d-master-v1.md)

Replace procedural paint and the generic face with the retained artwork, remove every runtime bandana element, and compare the inferred 3D head against its source.

Status: review pending. Change date: 2026-11-29.

Files first archived on 2026-11-29. This page displays immutable snapshots; source links open working files.

## What changed

Alexandre required fidelity to the original scales, cream-white belly and head, explicitly deferred the bandana, and requested implementation. The continuous 3D workshop now samples actual source paintings rather than generating a similar procedural pattern. The approved full East artwork provides body scales/highlights/scutes; the exact retained approved East head provides the eyes, muzzle and cream jaw. Original source art bytes, earlier iterations, the main scene and existing 2D renderer remain untouched. No new bitmap artwork or image-generation prompts were created.

The same closed ring surface continues from tapered tail through body, bare neck and snout. The head profile is inferred from alpha-column bounds in the painting and extends 64/48 cells. Nearest filtering and an unshaded material retain authored colors. Tail-relative body phase and head-relative skull topology/UVs preserve growth attachment. The belly sampling raises the original scutes onto the visible lower flank. The experimental camera and nominal body radius remain unchanged.

Generic geometric face parts and the garment are removed. Cloth/outline meshes remain null and invisible for compatibility; no knot is created, even when a legacy caller sets the bandana flag. The toggle and B shortcut are gone. Painted head mapping is calibrated to the fixed-camera profile projection. A continuous camera-relative crown projection avoids repeating the profile eye on the away-facing crown; it is an illustrative treatment, not a complete physically authored UV atlas.

An independent worker owned the bare-neck/UV regression; the coordinator integrated runtime art sampling, native proof, comparisons and history. The regression passes 3360 poses and 11680512 triangle examinations with zero reversed/degenerate faces, including absence of garment meshes/knot and invariant skull UVs during held growth. The 18 existing Epsilon suites pass on the final sources. Native final4 review passes painted/plain turn and short states, identical paused pixels and unchanged runtime/source-art hashes.

The straight-snake native readback contains 5024 green pixels: 4966 (98.85%) match an original-art palette color within 2/255; 1795 cream candidate pixels establish a visible belly. The held-tail growth readback has zero RGB change across 30 points; 25 match the source-head palette and 14 are green. The sanity check was adapted from generic-green coverage to actual source-palette coverage because valid painted cream/gold fall under the sampling points. Palette/area checks are not certification of exact pattern alignment, silhouette or expression.

The final replay is 30 seconds at 24 fps and 744x640, encoded from 720 native PNGs and independently decoded for proof, duration and dimensions. All 2160 PNGs across the three completed recordings are CRC/hash-verified in retained ZIPs. The source/native comparison shows unretouched 1:1 body views and 3x nearest head crops. The workshop was restarted on final sources; process PID11197 and clean native startup were checked on the completed bare-neck runtime.

Intermediate failures remain distinct: v3-check printed PASS after a fixture food-array script error and is invalid; clearing old food nodes fixes it. The first final replay duplicates a far eye; v3e loses the face and fails a green sanity check; final2 still stretches the eye too low. V3g calibrates the face but triggers the obsolete green-only coverage assumption; v3h validates full source-palette coverage. Final3 stalls waiting for frame_post_draw and its premature Swift comparison fails on the missing readback; it is stopped without accepted replay evidence. Final4 uses the established repository force_draw pattern and completes cleanly. All useful logs/media are retained under separate names.

Actual artwork sampling and bandana removal are implemented; exact all-angle likeness is not established. The inferred head and projection still alter the painting and need artistic review before gameplay integration. The painted mouth stays closed after removing the generic jaw; source-faithful opening animation requires its own pass. Production mesh/UV artwork, camera/shadow matching, steering/collisions, packaged Web, phones and performance remain open. No commit, push, deployment or external message was performed.

## Verification

All 18 existing suites and independent 3360-pose/11680512-triangle geometry regression passed. Final4 native turns, short/plain states, pause pixels and source hashes pass; 98.85% of 5024 green native pixels match a source-art palette color within 2/255 and 1795 cream candidate pixels are visible. Thirty held-growth samples have zero RGB change, including 25 source-head palette samples and 14 green. Final H.264 readback passes 744x640,24fps,30seconds and decoded proof; 2160 retained native frames pass ZIP CRC and all source SHA256 checks. Native macOS Godot4.6.3 Compatibility/M1Pro workshop startup/process was verified. Exact all-angle likeness, art approval, a source-faithful opening jaw and gameplay/Web/phone/performance acceptance remain open. History build and scoped factory gate passed: 117 generated pages, 3394 immutable files and all 285 changed maintained file states verified; prior immutable snapshot bindings remain preserved.

```sh
epsilon/tools/godot.sh --path epsilon --script res://tests/capture_charlie3d.gd --audio-driver Dummy -- --revision=artwork-v3a > epsilon/art/previews/round-39-charlie-artwork/native-artwork-v3a.txt 2>&1
epsilon/tools/godot.sh --path epsilon --script res://tests/capture_charlie3d.gd --audio-driver Dummy -- --review --revision=artwork-v3b > epsilon/art/previews/round-39-charlie-artwork/native-artwork-v3b.txt 2>&1
epsilon/tools/godot.sh --path epsilon --script res://tests/capture_charlie3d.gd --audio-driver Dummy -- --review --revision=artwork-v3c > epsilon/art/previews/round-39-charlie-artwork/native-artwork-v3c.txt 2>&1
epsilon/tools/godot.sh --path epsilon --script res://tests/capture_charlie3d.gd --audio-driver Dummy -- --review --revision=artwork-v3d > epsilon/art/previews/round-39-charlie-artwork/native-artwork-v3d.txt 2>&1
epsilon/tools/godot.sh --path epsilon --script res://tests/capture_charlie3d.gd --audio-driver Dummy -- --review --revision=artwork-v3-check > epsilon/art/previews/round-39-charlie-artwork/native-artwork-v3-check.txt 2>&1
epsilon/tools/godot.sh --path epsilon --script res://tests/capture_charlie3d.gd --audio-driver Dummy -- --review --record --revision=artwork-v3-final > epsilon/art/previews/round-39-charlie-artwork/native-artwork-v3-final.txt 2>&1
epsilon/tools/godot.sh --path epsilon --script res://tests/capture_charlie3d.gd --audio-driver Dummy -- --review --revision=artwork-v3e > epsilon/art/previews/round-39-charlie-artwork/native-artwork-v3e.txt 2>&1
epsilon/tools/godot.sh --path epsilon --script res://tests/capture_charlie3d.gd --audio-driver Dummy -- --review --revision=artwork-v3f > epsilon/art/previews/round-39-charlie-artwork/native-artwork-v3f.txt 2>&1
epsilon/tools/godot.sh --path epsilon --script res://tests/capture_charlie3d.gd --audio-driver Dummy -- --review --record --revision=artwork-v3-final2 > epsilon/art/previews/round-39-charlie-artwork/native-artwork-v3-final2.txt 2>&1
epsilon/tools/godot.sh --path epsilon --script res://tests/capture_charlie3d.gd --audio-driver Dummy -- --review --revision=artwork-v3g > epsilon/art/previews/round-39-charlie-artwork/native-artwork-v3g.txt 2>&1
epsilon/tools/godot.sh --path epsilon --script res://tests/capture_charlie3d.gd --audio-driver Dummy -- --review --revision=artwork-v3h > epsilon/art/previews/round-39-charlie-artwork/native-artwork-v3h.txt 2>&1
epsilon/tools/godot.sh --path epsilon --script res://tests/capture_charlie3d.gd --audio-driver Dummy -- --review --record --revision=artwork-v3-final3 > epsilon/art/previews/round-39-charlie-artwork/native-artwork-v3-final3.txt 2>&1
epsilon/tools/godot.sh --path epsilon --script res://tests/capture_charlie3d.gd --audio-driver Dummy -- --review --record --revision=artwork-v3-final4 > epsilon/art/previews/round-39-charlie-artwork/native-artwork-v3-final4.txt 2>&1
epsilon/tools/godot.sh --headless --path epsilon --script res://tests/test_charlie3d.gd > epsilon/art/previews/round-39-charlie-artwork/geometry-artwork-v3-final2.txt 2>&1
SINAPS_CHECK_REPORT_DIR=epsilon/art/previews/round-39-charlie-artwork/engine-checks-final4 epsilon/tools/check_godot.sh > epsilon/art/previews/round-39-charlie-artwork/suites-artwork-v3-final4.txt 2>&1
SWIFT_MODULECACHE_PATH=/tmp/sinaps-charlie3d-swift-cache swift -module-cache-path /tmp/sinaps-charlie3d-swift-cache epsilon/art/previews/round-39-charlie-artwork/compare-artwork-v3-final4.swift > epsilon/art/previews/round-39-charlie-artwork/compare-artwork-v3-final4.txt 2>&1
SWIFT_MODULECACHE_PATH=/tmp/sinaps-charlie3d-swift-cache swift -module-cache-path /tmp/sinaps-charlie3d-swift-cache epsilon/tools/encode_coordination_video.swift /tmp/sinaps-charlie3d-artwork-v3-final4 epsilon/art/previews/round-39-charlie-artwork/turns-artwork-v3-final4.mp4 24 > epsilon/art/previews/round-39-charlie-artwork/encode-artwork-v3-final4.txt 2>&1
python3 epsilon/art/previews/round-39-charlie-artwork/archive-frames-artwork-v3-final4.py > epsilon/art/previews/round-39-charlie-artwork/archive-frames-artwork-v3-final4.txt 2>&1
epsilon/tools/godot.sh --path epsilon --resolution 1200x940 presentation/charlie3d/charlie_3d.tscn > /tmp/sinaps-charlie-artwork-v3-final4-interactive.txt 2>&1
ps -axo pid,etime,args | rg 'Godot.*charlie3d/charlie_3d.tscn'
python3 history/tools/history.py build
python3 tools/factory.py verify --session charlie-artwork-v3
```

## Videos

### turns-artwork-v3-final.mp4

<video controls preload="metadata" src="../assets/99/99a1280deff9ee67632aa57d570efe5b4991cb0def82b77e59c93f1ec0e5e996.mp4" poster="../assets/8f/8fc70798dc63f85bd0252e2ba0a6d90908c1ffb7f0a79a66caada7278e255a40.png"></video>

[Open video](../assets/99/99a1280deff9ee67632aa57d570efe5b4991cb0def82b77e59c93f1ec0e5e996.mp4)

Live source: [versions/epsilon/art/previews/round-39-charlie-artwork/turns-artwork-v3-final.mp4](../../versions/epsilon/art/previews/round-39-charlie-artwork/turns-artwork-v3-final.mp4)

### turns-artwork-v3-final2.mp4

<video controls preload="metadata" src="../assets/79/796b073846661ed7566f2e21550237b2e0aca273047c8a8b83ffabd997ef9564.mp4" poster="../assets/75/75d9b9318797065af0cecfe199686cd90d5b587687555ffb28661d5ed7497c33.png"></video>

[Open video](../assets/79/796b073846661ed7566f2e21550237b2e0aca273047c8a8b83ffabd997ef9564.mp4)

Live source: [versions/epsilon/art/previews/round-39-charlie-artwork/turns-artwork-v3-final2.mp4](../../versions/epsilon/art/previews/round-39-charlie-artwork/turns-artwork-v3-final2.mp4)

### turns-artwork-v3-final4.mp4

<video controls preload="metadata" src="../assets/97/97d12bd9dab04a356ffba4e5904675b8eaceb476782a3c4ba2bf4b321d7f555c.mp4" poster="../assets/0b/0b40b87d60e366c4f852005061fd9c0100900a97689b3911241b2672f4b74eb1.png"></video>

[Open video](../assets/97/97d12bd9dab04a356ffba4e5904675b8eaceb476782a3c4ba2bf4b321d7f555c.mp4)

Live source: [versions/epsilon/art/previews/round-39-charlie-artwork/turns-artwork-v3-final4.mp4](../../versions/epsilon/art/previews/round-39-charlie-artwork/turns-artwork-v3-final4.mp4)

## Images and artwork

### charlie-east-finish-v1.png

![charlie-east-finish-v1.png](../assets/4b/4b77a23aee972aad109d8777123b31e840c363747df6acb647198c861cae45e1.png)

Live source: [versions/epsilon/art/exports/arena-review-v4/charlie-east-finish-v1.png](../../versions/epsilon/art/exports/arena-review-v4/charlie-east-finish-v1.png)

### e-closed.png

![e-closed.png](../assets/f4/f428ef2a66f6fdee21fb70a0507ad4e3fc8097480f0dda378727fedbb8f12dce.png)

Live source: [versions/epsilon/art/exports/snake-rig-v7/e-closed.png](../../versions/epsilon/art/exports/snake-rig-v7/e-closed.png)

### artwork-readback-artwork-v3-check.png

![artwork-readback-artwork-v3-check.png](../assets/6c/6c3e2569be437a02b1ad0e2ba3c0fff19395e98e0dde4050244ac0222db0a5c2.png)

Live source: [versions/epsilon/art/previews/round-39-charlie-artwork/artwork-readback-artwork-v3-check.png](../../versions/epsilon/art/previews/round-39-charlie-artwork/artwork-readback-artwork-v3-check.png) · [versions/epsilon/art/previews/round-39-charlie-artwork/artwork-readback-artwork-v3-final.png](../../versions/epsilon/art/previews/round-39-charlie-artwork/artwork-readback-artwork-v3-final.png)

### artwork-readback-artwork-v3-final2.png

![artwork-readback-artwork-v3-final2.png](../assets/9c/9c6e6bfd8f526cde76b8a71d06349e7061f2d291060f5d0eacfe0335f59e4413.png)

Live source: [versions/epsilon/art/previews/round-39-charlie-artwork/artwork-readback-artwork-v3-final2.png](../../versions/epsilon/art/previews/round-39-charlie-artwork/artwork-readback-artwork-v3-final2.png)

### artwork-readback-artwork-v3-final3.png

![artwork-readback-artwork-v3-final3.png](../assets/8b/8b30c0d5a409288d0a58bed644d1a82c3b816f297c6757db842db5e8bdb1b96d.png)

Live source: [versions/epsilon/art/previews/round-39-charlie-artwork/artwork-readback-artwork-v3-final3.png](../../versions/epsilon/art/previews/round-39-charlie-artwork/artwork-readback-artwork-v3-final3.png) · [versions/epsilon/art/previews/round-39-charlie-artwork/artwork-readback-artwork-v3-final4.png](../../versions/epsilon/art/previews/round-39-charlie-artwork/artwork-readback-artwork-v3-final4.png) · [versions/epsilon/art/previews/round-39-charlie-artwork/artwork-readback-artwork-v3g.png](../../versions/epsilon/art/previews/round-39-charlie-artwork/artwork-readback-artwork-v3g.png) · [versions/epsilon/art/previews/round-39-charlie-artwork/artwork-readback-artwork-v3h.png](../../versions/epsilon/art/previews/round-39-charlie-artwork/artwork-readback-artwork-v3h.png)

### artwork-readback-artwork-v3e.png

![artwork-readback-artwork-v3e.png](../assets/42/42d9124f67d2d40d0b4141552e88aa5a596fdc43e70368c8d0e8e82dddc294e0.png)

Live source: [versions/epsilon/art/previews/round-39-charlie-artwork/artwork-readback-artwork-v3e.png](../../versions/epsilon/art/previews/round-39-charlie-artwork/artwork-readback-artwork-v3e.png)

### artwork-readback-artwork-v3f.png

![artwork-readback-artwork-v3f.png](../assets/93/93e5f15cd262e8dace97510baeae4f4ff9f4522d3b9730e5dc59c8d8c7e4f77f.png)

Live source: [versions/epsilon/art/previews/round-39-charlie-artwork/artwork-readback-artwork-v3f.png](../../versions/epsilon/art/previews/round-39-charlie-artwork/artwork-readback-artwork-v3f.png)

### growth-surface-artwork-v3-check.png

![growth-surface-artwork-v3-check.png](../assets/10/10fed24e6fce02648bb2b6dfcf4731121ab158699ad64eb49f2bdbfb639ac584.png)

Live source: [versions/epsilon/art/previews/round-39-charlie-artwork/growth-surface-artwork-v3-check.png](../../versions/epsilon/art/previews/round-39-charlie-artwork/growth-surface-artwork-v3-check.png) · [versions/epsilon/art/previews/round-39-charlie-artwork/growth-surface-artwork-v3-final.png](../../versions/epsilon/art/previews/round-39-charlie-artwork/growth-surface-artwork-v3-final.png) · [versions/epsilon/art/previews/round-39-charlie-artwork/growth-surface-artwork-v3d.png](../../versions/epsilon/art/previews/round-39-charlie-artwork/growth-surface-artwork-v3d.png)

### growth-surface-artwork-v3-final2.png

![growth-surface-artwork-v3-final2.png](../assets/c4/c4a0ed7de1e5c357827074a29350b89f4a368e14b3e11f50c7d39daa3076624c.png)

Live source: [versions/epsilon/art/previews/round-39-charlie-artwork/growth-surface-artwork-v3-final2.png](../../versions/epsilon/art/previews/round-39-charlie-artwork/growth-surface-artwork-v3-final2.png)

### growth-surface-artwork-v3-final3.png

![growth-surface-artwork-v3-final3.png](../assets/64/64c60453c7da3aec957f281240e7910567e751c8e726ba66718cf7d14e780eb6.png)

Live source: [versions/epsilon/art/previews/round-39-charlie-artwork/growth-surface-artwork-v3-final3.png](../../versions/epsilon/art/previews/round-39-charlie-artwork/growth-surface-artwork-v3-final3.png) · [versions/epsilon/art/previews/round-39-charlie-artwork/growth-surface-artwork-v3-final4.png](../../versions/epsilon/art/previews/round-39-charlie-artwork/growth-surface-artwork-v3-final4.png) · [versions/epsilon/art/previews/round-39-charlie-artwork/growth-surface-artwork-v3g.png](../../versions/epsilon/art/previews/round-39-charlie-artwork/growth-surface-artwork-v3g.png) · [versions/epsilon/art/previews/round-39-charlie-artwork/growth-surface-artwork-v3h.png](../../versions/epsilon/art/previews/round-39-charlie-artwork/growth-surface-artwork-v3h.png)

### growth-surface-artwork-v3b.png

![growth-surface-artwork-v3b.png](../assets/a5/a5a0c1b757c1c57ccdb74b2928bd85d809b9f25c4c45eb1437738dc48bbe9097.png)

Live source: [versions/epsilon/art/previews/round-39-charlie-artwork/growth-surface-artwork-v3b.png](../../versions/epsilon/art/previews/round-39-charlie-artwork/growth-surface-artwork-v3b.png)

### growth-surface-artwork-v3c.png

![growth-surface-artwork-v3c.png](../assets/b0/b0b4bb488ae89c2b3faf8ee2a5ea5b9b22e73e6d43e0b65ce486f70c408c4133.png)

Live source: [versions/epsilon/art/previews/round-39-charlie-artwork/growth-surface-artwork-v3c.png](../../versions/epsilon/art/previews/round-39-charlie-artwork/growth-surface-artwork-v3c.png)

### growth-surface-artwork-v3e.png

![growth-surface-artwork-v3e.png](../assets/fc/fc1efcdffb8537e713dafd82b8401c8225677d653757ed1a1a0c275340ac321b.png)

Live source: [versions/epsilon/art/previews/round-39-charlie-artwork/growth-surface-artwork-v3e.png](../../versions/epsilon/art/previews/round-39-charlie-artwork/growth-surface-artwork-v3e.png)

### growth-surface-artwork-v3f.png

![growth-surface-artwork-v3f.png](../assets/fa/fab11b9cb8d33e294895f430278e34fd6bf4f2eddfea7ce3cc3954c5c32f6e20.png)

Live source: [versions/epsilon/art/previews/round-39-charlie-artwork/growth-surface-artwork-v3f.png](../../versions/epsilon/art/previews/round-39-charlie-artwork/growth-surface-artwork-v3f.png)

### reference-comparison-artwork-v3-final2.png

![reference-comparison-artwork-v3-final2.png](../assets/e1/e1129763271e1437badbeec6bcb6d0aaa51306950cefcb2d328d574e05db797d.png)

Live source: [versions/epsilon/art/previews/round-39-charlie-artwork/reference-comparison-artwork-v3-final2.png](../../versions/epsilon/art/previews/round-39-charlie-artwork/reference-comparison-artwork-v3-final2.png)

### reference-comparison-artwork-v3-final4.png

![reference-comparison-artwork-v3-final4.png](../assets/a4/a46980b91d302cf73fa822eb37d7bdabe024bd96259962a87143a40e27cf649e.png)

Live source: [versions/epsilon/art/previews/round-39-charlie-artwork/reference-comparison-artwork-v3-final4.png](../../versions/epsilon/art/previews/round-39-charlie-artwork/reference-comparison-artwork-v3-final4.png)

### reference-comparison-artwork-v3.png

![reference-comparison-artwork-v3.png](../assets/c3/c3a6951f8691a088a65a586ad4da9b62bfff9ef8d4a1a241cdae8e89ea93aebe.png)

Live source: [versions/epsilon/art/previews/round-39-charlie-artwork/reference-comparison-artwork-v3.png](../../versions/epsilon/art/previews/round-39-charlie-artwork/reference-comparison-artwork-v3.png)

### route-0-frame-000-artwork-v3-final.png

![route-0-frame-000-artwork-v3-final.png](../assets/92/92d38b484db706a69363714b26c38a9525da9d253eb78fe8a733faa827346c28.png)

Live source: [versions/epsilon/art/previews/round-39-charlie-artwork/route-0-frame-000-artwork-v3-final.png](../../versions/epsilon/art/previews/round-39-charlie-artwork/route-0-frame-000-artwork-v3-final.png)

### route-0-frame-000-artwork-v3-final2.png

![route-0-frame-000-artwork-v3-final2.png](../assets/c3/c377d6141c942578ae64c6a82a4c6f3846ce4c05fce1268945b919af80a2ff34.png)

Live source: [versions/epsilon/art/previews/round-39-charlie-artwork/route-0-frame-000-artwork-v3-final2.png](../../versions/epsilon/art/previews/round-39-charlie-artwork/route-0-frame-000-artwork-v3-final2.png)

### route-0-frame-000-artwork-v3-final3.png

![route-0-frame-000-artwork-v3-final3.png](../assets/c5/c5134384204fe8b5de93c9ddd49007c46d900db8e96d738c605cd34e48ebd7be.png)

Live source: [versions/epsilon/art/previews/round-39-charlie-artwork/route-0-frame-000-artwork-v3-final3.png](../../versions/epsilon/art/previews/round-39-charlie-artwork/route-0-frame-000-artwork-v3-final3.png) · [versions/epsilon/art/previews/round-39-charlie-artwork/route-0-frame-000-artwork-v3-final4.png](../../versions/epsilon/art/previews/round-39-charlie-artwork/route-0-frame-000-artwork-v3-final4.png)

### route-0-frame-060-artwork-v3-final.png

![route-0-frame-060-artwork-v3-final.png](../assets/f3/f33055a20271ac7b6427478240afd18064b69f54f7ea17e7e73788ab98e93446.png)

Live source: [versions/epsilon/art/previews/round-39-charlie-artwork/route-0-frame-060-artwork-v3-final.png](../../versions/epsilon/art/previews/round-39-charlie-artwork/route-0-frame-060-artwork-v3-final.png) · [versions/epsilon/art/previews/round-39-charlie-artwork/route-0-frame-060-artwork-v3-final2.png](../../versions/epsilon/art/previews/round-39-charlie-artwork/route-0-frame-060-artwork-v3-final2.png)

### route-0-frame-060-artwork-v3-final4.png

![route-0-frame-060-artwork-v3-final4.png](../assets/f3/f3b3872e21c1f0135398b2365a7af5fc96167bce6e7a039f87aee8a4681cce6f.png)

Live source: [versions/epsilon/art/previews/round-39-charlie-artwork/route-0-frame-060-artwork-v3-final4.png](../../versions/epsilon/art/previews/round-39-charlie-artwork/route-0-frame-060-artwork-v3-final4.png)

### route-0-frame-120-artwork-v3-final.png

![route-0-frame-120-artwork-v3-final.png](../assets/51/51ac16b60cd9aa76638744b20a01d44b43c4ee0ea5c74b8767fcb2e81b0bbdd2.png)

Live source: [versions/epsilon/art/previews/round-39-charlie-artwork/route-0-frame-120-artwork-v3-final.png](../../versions/epsilon/art/previews/round-39-charlie-artwork/route-0-frame-120-artwork-v3-final.png)

### route-0-frame-120-artwork-v3-final2.png

![route-0-frame-120-artwork-v3-final2.png](../assets/6c/6c5cf87f3f2965ef2bcfef29666dfe4a2c35247df29cd72568bb3983c7df2387.png)

Live source: [versions/epsilon/art/previews/round-39-charlie-artwork/route-0-frame-120-artwork-v3-final2.png](../../versions/epsilon/art/previews/round-39-charlie-artwork/route-0-frame-120-artwork-v3-final2.png)

### route-0-frame-120-artwork-v3-final4.png

![route-0-frame-120-artwork-v3-final4.png](../assets/67/674b3fc818414e9fa8148c029446532b778c8ed98ea10b55f7aecde3ba780ded.png)

Live source: [versions/epsilon/art/previews/round-39-charlie-artwork/route-0-frame-120-artwork-v3-final4.png](../../versions/epsilon/art/previews/round-39-charlie-artwork/route-0-frame-120-artwork-v3-final4.png)

### route-0-frame-180-artwork-v3-final.png

![route-0-frame-180-artwork-v3-final.png](../assets/d1/d1a21cf1a59a0b34edd9d53d5c611cf9d18d86efa128d832bc4e5b1ba877aff8.png)

Live source: [versions/epsilon/art/previews/round-39-charlie-artwork/route-0-frame-180-artwork-v3-final.png](../../versions/epsilon/art/previews/round-39-charlie-artwork/route-0-frame-180-artwork-v3-final.png)

### route-0-frame-180-artwork-v3-final2.png

![route-0-frame-180-artwork-v3-final2.png](../assets/ff/ff0beef1424c5b1bd06b356b757bbe78488371b5bcc18466eb985cfda6b3532d.png)

Live source: [versions/epsilon/art/previews/round-39-charlie-artwork/route-0-frame-180-artwork-v3-final2.png](../../versions/epsilon/art/previews/round-39-charlie-artwork/route-0-frame-180-artwork-v3-final2.png)

### route-0-frame-180-artwork-v3-final4.png

![route-0-frame-180-artwork-v3-final4.png](../assets/59/59e4305284e2aeeb65dd11e1d32ba69c2209c9c6c51bcc7f549bb1f72d64819d.png)

Live source: [versions/epsilon/art/previews/round-39-charlie-artwork/route-0-frame-180-artwork-v3-final4.png](../../versions/epsilon/art/previews/round-39-charlie-artwork/route-0-frame-180-artwork-v3-final4.png)

### route-0-frame-239-artwork-v3-final.png

![route-0-frame-239-artwork-v3-final.png](../assets/86/8613fc2b795d6ecb2f05a6111e874151ee32614151193bb824ee940bf264a71f.png)

Live source: [versions/epsilon/art/previews/round-39-charlie-artwork/route-0-frame-239-artwork-v3-final.png](../../versions/epsilon/art/previews/round-39-charlie-artwork/route-0-frame-239-artwork-v3-final.png) · [versions/epsilon/art/previews/round-39-charlie-artwork/route-0-frame-239-artwork-v3-final2.png](../../versions/epsilon/art/previews/round-39-charlie-artwork/route-0-frame-239-artwork-v3-final2.png)

### route-0-frame-239-artwork-v3-final4.png

![route-0-frame-239-artwork-v3-final4.png](../assets/7b/7bdcb6f9b514d687b7da4994d40960262829581252b06a4cead1525343fde461.png)

Live source: [versions/epsilon/art/previews/round-39-charlie-artwork/route-0-frame-239-artwork-v3-final4.png](../../versions/epsilon/art/previews/round-39-charlie-artwork/route-0-frame-239-artwork-v3-final4.png)

### route-1-frame-000-artwork-v3-final.png

![route-1-frame-000-artwork-v3-final.png](../assets/38/3800716eed5caaea96ad0e840a774057f3855ecf273862310c48671b920bdd2a.png)

Live source: [versions/epsilon/art/previews/round-39-charlie-artwork/route-1-frame-000-artwork-v3-final.png](../../versions/epsilon/art/previews/round-39-charlie-artwork/route-1-frame-000-artwork-v3-final.png)

### route-1-frame-000-artwork-v3-final2.png

![route-1-frame-000-artwork-v3-final2.png](../assets/10/103ad257354cdc8cd3565538d858a506ef13707db3323069d2bba694e7c659f4.png)

Live source: [versions/epsilon/art/previews/round-39-charlie-artwork/route-1-frame-000-artwork-v3-final2.png](../../versions/epsilon/art/previews/round-39-charlie-artwork/route-1-frame-000-artwork-v3-final2.png)

### route-1-frame-000-artwork-v3-final4.png

![route-1-frame-000-artwork-v3-final4.png](../assets/ba/ba17381edcb32602226754750e8144e6d4d8a93d663892d0d8eb31bd09c0c867.png)

Live source: [versions/epsilon/art/previews/round-39-charlie-artwork/route-1-frame-000-artwork-v3-final4.png](../../versions/epsilon/art/previews/round-39-charlie-artwork/route-1-frame-000-artwork-v3-final4.png)

### route-1-frame-060-artwork-v3-final.png

![route-1-frame-060-artwork-v3-final.png](../assets/66/668401d9e2b4b3a01e0b54aac3b524e0208a2c1fec553ff17231ed28b09621d4.png)

Live source: [versions/epsilon/art/previews/round-39-charlie-artwork/route-1-frame-060-artwork-v3-final.png](../../versions/epsilon/art/previews/round-39-charlie-artwork/route-1-frame-060-artwork-v3-final.png) · [versions/epsilon/art/previews/round-39-charlie-artwork/route-1-frame-060-artwork-v3-final2.png](../../versions/epsilon/art/previews/round-39-charlie-artwork/route-1-frame-060-artwork-v3-final2.png)

### route-1-frame-060-artwork-v3-final4.png

![route-1-frame-060-artwork-v3-final4.png](../assets/d3/d3124c2e8fedc3e1986c4aa3cd569061539a3a69160151fb2976611ca9b41f5e.png)

Live source: [versions/epsilon/art/previews/round-39-charlie-artwork/route-1-frame-060-artwork-v3-final4.png](../../versions/epsilon/art/previews/round-39-charlie-artwork/route-1-frame-060-artwork-v3-final4.png)

### route-1-frame-120-artwork-v3-final.png

![route-1-frame-120-artwork-v3-final.png](../assets/47/47ad0b8a671c3edc12109f389a33ff53bc61ebc26f2cf78ebf8cd059a91605db.png)

Live source: [versions/epsilon/art/previews/round-39-charlie-artwork/route-1-frame-120-artwork-v3-final.png](../../versions/epsilon/art/previews/round-39-charlie-artwork/route-1-frame-120-artwork-v3-final.png)

### route-1-frame-120-artwork-v3-final2.png

![route-1-frame-120-artwork-v3-final2.png](../assets/02/02d8e71a920af49f1758992720e9f33f623aca422b2e5b88e6f42d7b39eca5e4.png)

Live source: [versions/epsilon/art/previews/round-39-charlie-artwork/route-1-frame-120-artwork-v3-final2.png](../../versions/epsilon/art/previews/round-39-charlie-artwork/route-1-frame-120-artwork-v3-final2.png)

### route-1-frame-120-artwork-v3-final4.png

![route-1-frame-120-artwork-v3-final4.png](../assets/6f/6fe49bee9a38217d029193c476ad26f7193a07d32f351366361bb18dd2ca440f.png)

Live source: [versions/epsilon/art/previews/round-39-charlie-artwork/route-1-frame-120-artwork-v3-final4.png](../../versions/epsilon/art/previews/round-39-charlie-artwork/route-1-frame-120-artwork-v3-final4.png)

### route-1-frame-180-artwork-v3-final.png

![route-1-frame-180-artwork-v3-final.png](../assets/63/63b7fa548d6fd80c8016728a3a263a8d96182d40cfa9afd2d601d66f1f4d4090.png)

Live source: [versions/epsilon/art/previews/round-39-charlie-artwork/route-1-frame-180-artwork-v3-final.png](../../versions/epsilon/art/previews/round-39-charlie-artwork/route-1-frame-180-artwork-v3-final.png)

### route-1-frame-180-artwork-v3-final2.png

![route-1-frame-180-artwork-v3-final2.png](../assets/e1/e170549bdfea5b5837f1baf3eafef6091cd2eee0e0e7ef34619aab71589fae1e.png)

Live source: [versions/epsilon/art/previews/round-39-charlie-artwork/route-1-frame-180-artwork-v3-final2.png](../../versions/epsilon/art/previews/round-39-charlie-artwork/route-1-frame-180-artwork-v3-final2.png)

### route-1-frame-180-artwork-v3-final4.png

![route-1-frame-180-artwork-v3-final4.png](../assets/91/9194f52eeef0d0aa7dbd3971f503d17414c5f8eea7a0b00c29d1f7d6f912e0f9.png)

Live source: [versions/epsilon/art/previews/round-39-charlie-artwork/route-1-frame-180-artwork-v3-final4.png](../../versions/epsilon/art/previews/round-39-charlie-artwork/route-1-frame-180-artwork-v3-final4.png)

### route-1-frame-239-artwork-v3-final.png

![route-1-frame-239-artwork-v3-final.png](../assets/79/798dec0e60c0ddd609c110ef0d0b47a086476980624227e4b5e98acd1004880c.png)

Live source: [versions/epsilon/art/previews/round-39-charlie-artwork/route-1-frame-239-artwork-v3-final.png](../../versions/epsilon/art/previews/round-39-charlie-artwork/route-1-frame-239-artwork-v3-final.png) · [versions/epsilon/art/previews/round-39-charlie-artwork/route-1-frame-239-artwork-v3-final2.png](../../versions/epsilon/art/previews/round-39-charlie-artwork/route-1-frame-239-artwork-v3-final2.png)

### route-1-frame-239-artwork-v3-final4.png

![route-1-frame-239-artwork-v3-final4.png](../assets/ee/ee77751f6f7952f99e3711b5c8241c6725007e309b4cf170dcd1ea1f304db03e.png)

Live source: [versions/epsilon/art/previews/round-39-charlie-artwork/route-1-frame-239-artwork-v3-final4.png](../../versions/epsilon/art/previews/round-39-charlie-artwork/route-1-frame-239-artwork-v3-final4.png)

### route-2-frame-000-artwork-v3-final.png

![route-2-frame-000-artwork-v3-final.png](../assets/1d/1d906b6bccbbaa4eec3c1a295bdacc9225c004fd44414b6ff382e81fe75b33f4.png)

Live source: [versions/epsilon/art/previews/round-39-charlie-artwork/route-2-frame-000-artwork-v3-final.png](../../versions/epsilon/art/previews/round-39-charlie-artwork/route-2-frame-000-artwork-v3-final.png)

### route-2-frame-000-artwork-v3-final2.png

![route-2-frame-000-artwork-v3-final2.png](../assets/ca/ca1324f1dbe999fbaa1158931febec92373da4fc7ecc453310fbbae4a2d1cb9b.png)

Live source: [versions/epsilon/art/previews/round-39-charlie-artwork/route-2-frame-000-artwork-v3-final2.png](../../versions/epsilon/art/previews/round-39-charlie-artwork/route-2-frame-000-artwork-v3-final2.png)

### route-2-frame-000-artwork-v3-final4.png

![route-2-frame-000-artwork-v3-final4.png](../assets/9b/9b308dee66c1b850d4faf65988e3579f0d5a57eaa13a7eec49298e3ffbb12e06.png)

Live source: [versions/epsilon/art/previews/round-39-charlie-artwork/route-2-frame-000-artwork-v3-final4.png](../../versions/epsilon/art/previews/round-39-charlie-artwork/route-2-frame-000-artwork-v3-final4.png)

### route-2-frame-060-artwork-v3-final.png

![route-2-frame-060-artwork-v3-final.png](../assets/6b/6bd51fb4100dd40d1e61486279cb138d7c2b3174fbe98c27f4b4586b8ade1efe.png)

Live source: [versions/epsilon/art/previews/round-39-charlie-artwork/route-2-frame-060-artwork-v3-final.png](../../versions/epsilon/art/previews/round-39-charlie-artwork/route-2-frame-060-artwork-v3-final.png)

### route-2-frame-060-artwork-v3-final2.png

![route-2-frame-060-artwork-v3-final2.png](../assets/94/9421af1e47e25c4f38c64ad436fb567804edd5b9e6160dfb22dd120b3e8d44e1.png)

Live source: [versions/epsilon/art/previews/round-39-charlie-artwork/route-2-frame-060-artwork-v3-final2.png](../../versions/epsilon/art/previews/round-39-charlie-artwork/route-2-frame-060-artwork-v3-final2.png)

### route-2-frame-060-artwork-v3-final4.png

![route-2-frame-060-artwork-v3-final4.png](../assets/62/6290ddfc57110528252491629458d8d53e91a54dbc329bb031a67e9a710e8f03.png)

Live source: [versions/epsilon/art/previews/round-39-charlie-artwork/route-2-frame-060-artwork-v3-final4.png](../../versions/epsilon/art/previews/round-39-charlie-artwork/route-2-frame-060-artwork-v3-final4.png)

### route-2-frame-120-artwork-v3-final.png

![route-2-frame-120-artwork-v3-final.png](../assets/c8/c853fc486fb5224bef1ea1ee0daacf1a9fdbfe06dbf89b6d1b741197c081f2e0.png)

Live source: [versions/epsilon/art/previews/round-39-charlie-artwork/route-2-frame-120-artwork-v3-final.png](../../versions/epsilon/art/previews/round-39-charlie-artwork/route-2-frame-120-artwork-v3-final.png) · [versions/epsilon/art/previews/round-39-charlie-artwork/route-2-frame-120-artwork-v3-final2.png](../../versions/epsilon/art/previews/round-39-charlie-artwork/route-2-frame-120-artwork-v3-final2.png)

### route-2-frame-120-artwork-v3-final4.png

![route-2-frame-120-artwork-v3-final4.png](../assets/3a/3a2e72eb3ac866f9f79d20d133fce8c07317a373567749c17a2908f6be027656.png)

Live source: [versions/epsilon/art/previews/round-39-charlie-artwork/route-2-frame-120-artwork-v3-final4.png](../../versions/epsilon/art/previews/round-39-charlie-artwork/route-2-frame-120-artwork-v3-final4.png)

### route-2-frame-180-artwork-v3-final.png

![route-2-frame-180-artwork-v3-final.png](../assets/99/9902f19d185e6cdc3ef98bda3f86e1926c1a354a282687685891d35f4b089421.png)

Live source: [versions/epsilon/art/previews/round-39-charlie-artwork/route-2-frame-180-artwork-v3-final.png](../../versions/epsilon/art/previews/round-39-charlie-artwork/route-2-frame-180-artwork-v3-final.png) · [versions/epsilon/art/previews/round-39-charlie-artwork/route-2-frame-180-artwork-v3-final2.png](../../versions/epsilon/art/previews/round-39-charlie-artwork/route-2-frame-180-artwork-v3-final2.png)

### route-2-frame-180-artwork-v3-final4.png

![route-2-frame-180-artwork-v3-final4.png](../assets/35/35986ffe461ef766d7285ddfb5f27b9294f76f09b756735faf20163ced44e90c.png)

Live source: [versions/epsilon/art/previews/round-39-charlie-artwork/route-2-frame-180-artwork-v3-final4.png](../../versions/epsilon/art/previews/round-39-charlie-artwork/route-2-frame-180-artwork-v3-final4.png)

### route-2-frame-239-artwork-v3-final.png

![route-2-frame-239-artwork-v3-final.png](../assets/a6/a665ba476453148da9edb1ed010123f8669644552832d44b23cbb14da31060f9.png)

Live source: [versions/epsilon/art/previews/round-39-charlie-artwork/route-2-frame-239-artwork-v3-final.png](../../versions/epsilon/art/previews/round-39-charlie-artwork/route-2-frame-239-artwork-v3-final.png)

### route-2-frame-239-artwork-v3-final2.png

![route-2-frame-239-artwork-v3-final2.png](../assets/58/5828d87efd0441092d726183b8ef6d5e0f39bedf76b173c845d81c91b55b0bd7.png)

Live source: [versions/epsilon/art/previews/round-39-charlie-artwork/route-2-frame-239-artwork-v3-final2.png](../../versions/epsilon/art/previews/round-39-charlie-artwork/route-2-frame-239-artwork-v3-final2.png)

### route-2-frame-239-artwork-v3-final4.png

![route-2-frame-239-artwork-v3-final4.png](../assets/62/6293cad2580e7266d7374efb92d32ed5f7c247e7779604e9bce8c17207254a76.png)

Live source: [versions/epsilon/art/previews/round-39-charlie-artwork/route-2-frame-239-artwork-v3-final4.png](../../versions/epsilon/art/previews/round-39-charlie-artwork/route-2-frame-239-artwork-v3-final4.png)

### shorts-artwork-v3-check.png

![shorts-artwork-v3-check.png](../assets/06/0690ac9e10931480e6d5d0c7c97f0799ad2f89ce35a362268b3862215ffae2ac.png)

Live source: [versions/epsilon/art/previews/round-39-charlie-artwork/shorts-artwork-v3-check.png](../../versions/epsilon/art/previews/round-39-charlie-artwork/shorts-artwork-v3-check.png) · [versions/epsilon/art/previews/round-39-charlie-artwork/shorts-artwork-v3-final.png](../../versions/epsilon/art/previews/round-39-charlie-artwork/shorts-artwork-v3-final.png)

### shorts-artwork-v3-final2.png

![shorts-artwork-v3-final2.png](../assets/22/22aaa2d9a7623e1eb85981d81f6b1740db6f884653a1e86aa8b35cfa1e776b7f.png)

Live source: [versions/epsilon/art/previews/round-39-charlie-artwork/shorts-artwork-v3-final2.png](../../versions/epsilon/art/previews/round-39-charlie-artwork/shorts-artwork-v3-final2.png)

### shorts-artwork-v3-final3.png

![shorts-artwork-v3-final3.png](../assets/71/712883a2a009ac8b9076b22360c72eb0fcd29cd4414277cb08be12e7d359be38.png)

Live source: [versions/epsilon/art/previews/round-39-charlie-artwork/shorts-artwork-v3-final3.png](../../versions/epsilon/art/previews/round-39-charlie-artwork/shorts-artwork-v3-final3.png) · [versions/epsilon/art/previews/round-39-charlie-artwork/shorts-artwork-v3-final4.png](../../versions/epsilon/art/previews/round-39-charlie-artwork/shorts-artwork-v3-final4.png) · [versions/epsilon/art/previews/round-39-charlie-artwork/shorts-artwork-v3g.png](../../versions/epsilon/art/previews/round-39-charlie-artwork/shorts-artwork-v3g.png) · [versions/epsilon/art/previews/round-39-charlie-artwork/shorts-artwork-v3h.png](../../versions/epsilon/art/previews/round-39-charlie-artwork/shorts-artwork-v3h.png)

### shorts-artwork-v3b.png

![shorts-artwork-v3b.png](../assets/7c/7ce1dd107dbee3618fa4713fbe63ac0a4b0251268ba4be8a2b296d1ff79885e7.png)

Live source: [versions/epsilon/art/previews/round-39-charlie-artwork/shorts-artwork-v3b.png](../../versions/epsilon/art/previews/round-39-charlie-artwork/shorts-artwork-v3b.png)

### shorts-artwork-v3c.png

![shorts-artwork-v3c.png](../assets/6e/6e9b465b0d12908cdf2508d697eaa9c1d443d17ec32afdcecf15a8d20b3c2727.png)

Live source: [versions/epsilon/art/previews/round-39-charlie-artwork/shorts-artwork-v3c.png](../../versions/epsilon/art/previews/round-39-charlie-artwork/shorts-artwork-v3c.png)

### shorts-artwork-v3d.png

![shorts-artwork-v3d.png](../assets/e4/e4708db43e31bebcb92947e71c59a97571cfd4700cc406e4aa354a8c83461a4d.png)

Live source: [versions/epsilon/art/previews/round-39-charlie-artwork/shorts-artwork-v3d.png](../../versions/epsilon/art/previews/round-39-charlie-artwork/shorts-artwork-v3d.png)

### shorts-artwork-v3e.png

![shorts-artwork-v3e.png](../assets/10/10e1322d6872a329b85f123a028bd58c82380623d44861569b8e337492d40fdf.png)

Live source: [versions/epsilon/art/previews/round-39-charlie-artwork/shorts-artwork-v3e.png](../../versions/epsilon/art/previews/round-39-charlie-artwork/shorts-artwork-v3e.png)

### shorts-artwork-v3f.png

![shorts-artwork-v3f.png](../assets/38/381a24b3295b358fa417ccae5495f9f64195231ab6f5f1637e2eb15e5fd3ef5a.png)

Live source: [versions/epsilon/art/previews/round-39-charlie-artwork/shorts-artwork-v3f.png](../../versions/epsilon/art/previews/round-39-charlie-artwork/shorts-artwork-v3f.png)

### turn-artwork-v3-check.png

![turn-artwork-v3-check.png](../assets/35/3569a787168c84c448150d311265e48f57ba7426fa1dcc3cc91bf559d571c7fd.png)

Live source: [versions/epsilon/art/previews/round-39-charlie-artwork/turn-artwork-v3-check.png](../../versions/epsilon/art/previews/round-39-charlie-artwork/turn-artwork-v3-check.png) · [versions/epsilon/art/previews/round-39-charlie-artwork/turn-artwork-v3-final.png](../../versions/epsilon/art/previews/round-39-charlie-artwork/turn-artwork-v3-final.png) · [versions/epsilon/art/previews/round-39-charlie-artwork/turn-artwork-v3d.png](../../versions/epsilon/art/previews/round-39-charlie-artwork/turn-artwork-v3d.png)

### turn-artwork-v3-final2.png

![turn-artwork-v3-final2.png](../assets/b5/b59afd629e99390987bd42710b5e79427e1d0838e59e3086e18e13a179a4f6c6.png)

Live source: [versions/epsilon/art/previews/round-39-charlie-artwork/turn-artwork-v3-final2.png](../../versions/epsilon/art/previews/round-39-charlie-artwork/turn-artwork-v3-final2.png)

### turn-artwork-v3-final3.png

![turn-artwork-v3-final3.png](../assets/c1/c1113702eee0319f6aab12a826c2fd395134bf1d0600eb9a319f768ec8b73e17.png)

Live source: [versions/epsilon/art/previews/round-39-charlie-artwork/turn-artwork-v3-final3.png](../../versions/epsilon/art/previews/round-39-charlie-artwork/turn-artwork-v3-final3.png) · [versions/epsilon/art/previews/round-39-charlie-artwork/turn-artwork-v3-final4.png](../../versions/epsilon/art/previews/round-39-charlie-artwork/turn-artwork-v3-final4.png) · [versions/epsilon/art/previews/round-39-charlie-artwork/turn-artwork-v3g.png](../../versions/epsilon/art/previews/round-39-charlie-artwork/turn-artwork-v3g.png) · [versions/epsilon/art/previews/round-39-charlie-artwork/turn-artwork-v3h.png](../../versions/epsilon/art/previews/round-39-charlie-artwork/turn-artwork-v3h.png)

### turn-artwork-v3a.png

![turn-artwork-v3a.png](../assets/f3/f342df61b3f698e5d0c3ae976e9051f535eae94feac313a5d3ad1f9141474b8a.png)

Live source: [versions/epsilon/art/previews/round-39-charlie-artwork/turn-artwork-v3a.png](../../versions/epsilon/art/previews/round-39-charlie-artwork/turn-artwork-v3a.png)

### turn-artwork-v3b.png

![turn-artwork-v3b.png](../assets/93/93e724d5745765f65a3b7c49e5d3d93ca255ac6676e9fa484edd0f60fe995171.png)

Live source: [versions/epsilon/art/previews/round-39-charlie-artwork/turn-artwork-v3b.png](../../versions/epsilon/art/previews/round-39-charlie-artwork/turn-artwork-v3b.png)

### turn-artwork-v3c.png

![turn-artwork-v3c.png](../assets/4a/4a17ad23696a7d941b15efaee52f06102d37b2d152172b143e8083009758d54e.png)

Live source: [versions/epsilon/art/previews/round-39-charlie-artwork/turn-artwork-v3c.png](../../versions/epsilon/art/previews/round-39-charlie-artwork/turn-artwork-v3c.png)

### turn-artwork-v3e.png

![turn-artwork-v3e.png](../assets/ff/ffdd5ff2ca2d477071970e0b8b772a66ba2ad484c504858d7bf411542485c136.png)

Live source: [versions/epsilon/art/previews/round-39-charlie-artwork/turn-artwork-v3e.png](../../versions/epsilon/art/previews/round-39-charlie-artwork/turn-artwork-v3e.png)

### turn-artwork-v3f.png

![turn-artwork-v3f.png](../assets/d0/d0d4a6d596b90f8da34cf8ff7a6756d44a0104fe312c6ea647f1dde3f7e762e1.png)

Live source: [versions/epsilon/art/previews/round-39-charlie-artwork/turn-artwork-v3f.png](../../versions/epsilon/art/previews/round-39-charlie-artwork/turn-artwork-v3f.png)

### turns-artwork-v3-check.png

![turns-artwork-v3-check.png](../assets/4b/4b0cbe261e1f56b72a1cf96d4a250c810d11a7c774065c7774afc09824c05b32.png)

Live source: [versions/epsilon/art/previews/round-39-charlie-artwork/turns-artwork-v3-check.png](../../versions/epsilon/art/previews/round-39-charlie-artwork/turns-artwork-v3-check.png) · [versions/epsilon/art/previews/round-39-charlie-artwork/turns-artwork-v3-final.png](../../versions/epsilon/art/previews/round-39-charlie-artwork/turns-artwork-v3-final.png)

### turns-artwork-v3-final.proof.png

![turns-artwork-v3-final.proof.png](../assets/8f/8fc70798dc63f85bd0252e2ba0a6d90908c1ffb7f0a79a66caada7278e255a40.png)

Live source: [versions/epsilon/art/previews/round-39-charlie-artwork/turns-artwork-v3-final.proof.png](../../versions/epsilon/art/previews/round-39-charlie-artwork/turns-artwork-v3-final.proof.png)

### turns-artwork-v3-final2.png

![turns-artwork-v3-final2.png](../assets/b2/b2871f43fb49c23a3312bb2e44f9c088f4c43645efbf4326b0c687bac2a52568.png)

Live source: [versions/epsilon/art/previews/round-39-charlie-artwork/turns-artwork-v3-final2.png](../../versions/epsilon/art/previews/round-39-charlie-artwork/turns-artwork-v3-final2.png)

### turns-artwork-v3-final2.proof.png

![turns-artwork-v3-final2.proof.png](../assets/75/75d9b9318797065af0cecfe199686cd90d5b587687555ffb28661d5ed7497c33.png)

Live source: [versions/epsilon/art/previews/round-39-charlie-artwork/turns-artwork-v3-final2.proof.png](../../versions/epsilon/art/previews/round-39-charlie-artwork/turns-artwork-v3-final2.proof.png)

### turns-artwork-v3-final3.png

![turns-artwork-v3-final3.png](../assets/38/38aaa0a049dde99cbe4d71f59b1a14df4af2e276e8aad1ea7b7e2a0ec58f3d24.png)

Live source: [versions/epsilon/art/previews/round-39-charlie-artwork/turns-artwork-v3-final3.png](../../versions/epsilon/art/previews/round-39-charlie-artwork/turns-artwork-v3-final3.png) · [versions/epsilon/art/previews/round-39-charlie-artwork/turns-artwork-v3-final4.png](../../versions/epsilon/art/previews/round-39-charlie-artwork/turns-artwork-v3-final4.png) · [versions/epsilon/art/previews/round-39-charlie-artwork/turns-artwork-v3g.png](../../versions/epsilon/art/previews/round-39-charlie-artwork/turns-artwork-v3g.png) · [versions/epsilon/art/previews/round-39-charlie-artwork/turns-artwork-v3h.png](../../versions/epsilon/art/previews/round-39-charlie-artwork/turns-artwork-v3h.png)

### turns-artwork-v3-final4.proof.png

![turns-artwork-v3-final4.proof.png](../assets/0b/0b40b87d60e366c4f852005061fd9c0100900a97689b3911241b2672f4b74eb1.png)

Live source: [versions/epsilon/art/previews/round-39-charlie-artwork/turns-artwork-v3-final4.proof.png](../../versions/epsilon/art/previews/round-39-charlie-artwork/turns-artwork-v3-final4.proof.png)

### turns-artwork-v3b.png

![turns-artwork-v3b.png](../assets/89/8979fe6a32d31818f88981261dbc60ba01357f193f37bbdf815a15dec700b2ab.png)

Live source: [versions/epsilon/art/previews/round-39-charlie-artwork/turns-artwork-v3b.png](../../versions/epsilon/art/previews/round-39-charlie-artwork/turns-artwork-v3b.png)

### turns-artwork-v3c.png

![turns-artwork-v3c.png](../assets/1f/1f849ef81913ff086d7bc637103e9477e3c70a1159e4ead4d93390c3f1f6754e.png)

Live source: [versions/epsilon/art/previews/round-39-charlie-artwork/turns-artwork-v3c.png](../../versions/epsilon/art/previews/round-39-charlie-artwork/turns-artwork-v3c.png)

### turns-artwork-v3d.png

![turns-artwork-v3d.png](../assets/5b/5b43baec1194549a13102dbe6f1cf8896ce6573a8ae20a393b93a79b99e95507.png)

Live source: [versions/epsilon/art/previews/round-39-charlie-artwork/turns-artwork-v3d.png](../../versions/epsilon/art/previews/round-39-charlie-artwork/turns-artwork-v3d.png)

### turns-artwork-v3e.png

![turns-artwork-v3e.png](../assets/88/88eb1197d66ad10d8d1b116fcdc8592372eebc02dda96e5e7f0b5e348bb62c62.png)

Live source: [versions/epsilon/art/previews/round-39-charlie-artwork/turns-artwork-v3e.png](../../versions/epsilon/art/previews/round-39-charlie-artwork/turns-artwork-v3e.png)

### turns-artwork-v3f.png

![turns-artwork-v3f.png](../assets/08/082ac40ad9c12d69b0c60d7843a588aea4cf08b756f480af3a5084494185f912.png)

Live source: [versions/epsilon/art/previews/round-39-charlie-artwork/turns-artwork-v3f.png](../../versions/epsilon/art/previews/round-39-charlie-artwork/turns-artwork-v3f.png)

### workshop-artwork-v3-check.png

![workshop-artwork-v3-check.png](../assets/5e/5eb5774b1e532b6456715066c6d813b46d15d7440d87bf660aa435cfb2867d04.png)

Live source: [versions/epsilon/art/previews/round-39-charlie-artwork/workshop-artwork-v3-check.png](../../versions/epsilon/art/previews/round-39-charlie-artwork/workshop-artwork-v3-check.png) · [versions/epsilon/art/previews/round-39-charlie-artwork/workshop-artwork-v3-final.png](../../versions/epsilon/art/previews/round-39-charlie-artwork/workshop-artwork-v3-final.png) · [versions/epsilon/art/previews/round-39-charlie-artwork/workshop-artwork-v3d.png](../../versions/epsilon/art/previews/round-39-charlie-artwork/workshop-artwork-v3d.png)

### workshop-artwork-v3-final2.png

![workshop-artwork-v3-final2.png](../assets/53/532fdeb43f140dc75cfea8ea0723d25739726b18e2882483320615babfefb35b.png)

Live source: [versions/epsilon/art/previews/round-39-charlie-artwork/workshop-artwork-v3-final2.png](../../versions/epsilon/art/previews/round-39-charlie-artwork/workshop-artwork-v3-final2.png)

### workshop-artwork-v3-final3.png

![workshop-artwork-v3-final3.png](../assets/8c/8c3606c75c3fd77e23c0116d194834267e5320088c16aecba770730a3bc53ac9.png)

Live source: [versions/epsilon/art/previews/round-39-charlie-artwork/workshop-artwork-v3-final3.png](../../versions/epsilon/art/previews/round-39-charlie-artwork/workshop-artwork-v3-final3.png) · [versions/epsilon/art/previews/round-39-charlie-artwork/workshop-artwork-v3-final4.png](../../versions/epsilon/art/previews/round-39-charlie-artwork/workshop-artwork-v3-final4.png) · [versions/epsilon/art/previews/round-39-charlie-artwork/workshop-artwork-v3g.png](../../versions/epsilon/art/previews/round-39-charlie-artwork/workshop-artwork-v3g.png) · [versions/epsilon/art/previews/round-39-charlie-artwork/workshop-artwork-v3h.png](../../versions/epsilon/art/previews/round-39-charlie-artwork/workshop-artwork-v3h.png)

### workshop-artwork-v3a.png

![workshop-artwork-v3a.png](../assets/ef/efdb778dce426d32742dbea86ab14cb6c5e0f26bc62adbe96cac49ef1215ad75.png)

Live source: [versions/epsilon/art/previews/round-39-charlie-artwork/workshop-artwork-v3a.png](../../versions/epsilon/art/previews/round-39-charlie-artwork/workshop-artwork-v3a.png)

### workshop-artwork-v3b.png

![workshop-artwork-v3b.png](../assets/07/07831b6dbad18c6054e6a0e7765ff348b39a253f418e90905c6c3e4d2b633a4d.png)

Live source: [versions/epsilon/art/previews/round-39-charlie-artwork/workshop-artwork-v3b.png](../../versions/epsilon/art/previews/round-39-charlie-artwork/workshop-artwork-v3b.png)

### workshop-artwork-v3c.png

![workshop-artwork-v3c.png](../assets/1d/1d4e102ce7658bb2a251790421afa616f60a6bd107cf1c6c06d03eea6d1446dc.png)

Live source: [versions/epsilon/art/previews/round-39-charlie-artwork/workshop-artwork-v3c.png](../../versions/epsilon/art/previews/round-39-charlie-artwork/workshop-artwork-v3c.png)

### workshop-artwork-v3e.png

![workshop-artwork-v3e.png](../assets/4c/4c0ce52c85686ea8fc853e9e080204284c3ae423a9c59707d242bcca46ef5012.png)

Live source: [versions/epsilon/art/previews/round-39-charlie-artwork/workshop-artwork-v3e.png](../../versions/epsilon/art/previews/round-39-charlie-artwork/workshop-artwork-v3e.png)

### workshop-artwork-v3f.png

![workshop-artwork-v3f.png](../assets/a2/a2d0d0c03b4bc04e2ad27c8a03810dda29641f7b82849831c8dad5171d64282a.png)

Live source: [versions/epsilon/art/previews/round-39-charlie-artwork/workshop-artwork-v3f.png](../../versions/epsilon/art/previews/round-39-charlie-artwork/workshop-artwork-v3f.png)

## Sources, prompts and reports

- [ART-DIRECTION.md](../assets/a7/a71b095999e7a73d1be7754a86a099d822047863e406ead84df94b54338af9a2.md.txt) — [versions/epsilon/ART-DIRECTION.md](../../versions/epsilon/ART-DIRECTION.md)
- [PLAN.md](../assets/b2/b247ebb2acaf2f3c66e98c4eba70e726a8882a001e9e95c28842162a856c98a4.md.txt) — [versions/epsilon/PLAN.md](../../versions/epsilon/PLAN.md)
- [PRODUCTION.md](../assets/fe/fe7b684ee8d08f3d196d6e6e5a97b5076a0d90561217ba8bfb70fc960a30bb07.md.txt) — [versions/epsilon/PRODUCTION.md](../../versions/epsilon/PRODUCTION.md)
- [README.md](../assets/3b/3b4222305e4b422e82ab215d3a584f6bde3a5cd823436616069eb4eb2bb79752.md.txt) — [versions/epsilon/art/previews/round-38-charlie-3d/README.md](../../versions/epsilon/art/previews/round-38-charlie-3d/README.md)
- [README.md](../assets/a5/a58231da6053d82aedf3d143388b515069a2b1fd60b63d5986d1bf88dd940c7e.md.txt) — [versions/epsilon/art/previews/round-39-charlie-artwork/README.md](../../versions/epsilon/art/previews/round-39-charlie-artwork/README.md)
- [archive-frames-artwork-v3-final3.py](../assets/cd/cd90d8bcadcf6cf24260d09aad474cf873251545fd32c1c4418c866c906a7566.py) — [versions/epsilon/art/previews/round-39-charlie-artwork/archive-frames-artwork-v3-final3.py](../../versions/epsilon/art/previews/round-39-charlie-artwork/archive-frames-artwork-v3-final3.py)
- [archive-frames-artwork-v3-final4.py](../assets/55/55f0a976389e3d5c13b364a42f0f065ea51e1561350e7672a4e04b509f7dc842.py) — [versions/epsilon/art/previews/round-39-charlie-artwork/archive-frames-artwork-v3-final4.py](../../versions/epsilon/art/previews/round-39-charlie-artwork/archive-frames-artwork-v3-final4.py)
- [archive-frames-artwork-v3-final4.txt](../assets/04/04e6e3878a34a30b785d856ef5d55a66cddbaf2de6a63c7798f72e193110c2cb.txt) — [versions/epsilon/art/previews/round-39-charlie-artwork/archive-frames-artwork-v3-final4.txt](../../versions/epsilon/art/previews/round-39-charlie-artwork/archive-frames-artwork-v3-final4.txt)
- [archive-frames-artwork-v3.py](../assets/e2/e203443f0a3b54c83a9451df1b221dd309d40648bc1ecdb1a88e920c4b3edd8b.py) — [versions/epsilon/art/previews/round-39-charlie-artwork/archive-frames-artwork-v3.py](../../versions/epsilon/art/previews/round-39-charlie-artwork/archive-frames-artwork-v3.py)
- [archive-frames-artwork-v3.txt](../assets/1c/1c67dd66278576f2d89b82a79624e3f798fdc57e04eed2424e9d6a0fa420f0c2.txt) — [versions/epsilon/art/previews/round-39-charlie-artwork/archive-frames-artwork-v3.txt](../../versions/epsilon/art/previews/round-39-charlie-artwork/archive-frames-artwork-v3.txt)
- [artwork-readback-artwork-v3-check.json](../assets/2e/2e7469fd53405f948565fcab50331ff62e0f39b61c1c95a01e2d93c91fd21abf.json) — [versions/epsilon/art/previews/round-39-charlie-artwork/artwork-readback-artwork-v3-check.json](../../versions/epsilon/art/previews/round-39-charlie-artwork/artwork-readback-artwork-v3-check.json) · [versions/epsilon/art/previews/round-39-charlie-artwork/artwork-readback-artwork-v3-final.json](../../versions/epsilon/art/previews/round-39-charlie-artwork/artwork-readback-artwork-v3-final.json)
- [artwork-readback-artwork-v3-final2.json](../assets/9c/9ce415ff1f114e749e730a05e76f104da901d605103506dd75fec7fa2c653e31.json) — [versions/epsilon/art/previews/round-39-charlie-artwork/artwork-readback-artwork-v3-final2.json](../../versions/epsilon/art/previews/round-39-charlie-artwork/artwork-readback-artwork-v3-final2.json)
- [artwork-readback-artwork-v3-final3.json](../assets/b5/b5f45eeaf537142d98d64309ecfb0c3f5f9cfe024387ddd7c6b1f97a5e379bae.json) — [versions/epsilon/art/previews/round-39-charlie-artwork/artwork-readback-artwork-v3-final3.json](../../versions/epsilon/art/previews/round-39-charlie-artwork/artwork-readback-artwork-v3-final3.json) · [versions/epsilon/art/previews/round-39-charlie-artwork/artwork-readback-artwork-v3-final4.json](../../versions/epsilon/art/previews/round-39-charlie-artwork/artwork-readback-artwork-v3-final4.json) · [versions/epsilon/art/previews/round-39-charlie-artwork/artwork-readback-artwork-v3g.json](../../versions/epsilon/art/previews/round-39-charlie-artwork/artwork-readback-artwork-v3g.json) · [versions/epsilon/art/previews/round-39-charlie-artwork/artwork-readback-artwork-v3h.json](../../versions/epsilon/art/previews/round-39-charlie-artwork/artwork-readback-artwork-v3h.json)
- [artwork-readback-artwork-v3e.json](../assets/12/121616d8100327b806b6a21699bfd4b77341e31fbc5cf9df51c3c77a74223502.json) — [versions/epsilon/art/previews/round-39-charlie-artwork/artwork-readback-artwork-v3e.json](../../versions/epsilon/art/previews/round-39-charlie-artwork/artwork-readback-artwork-v3e.json)
- [artwork-readback-artwork-v3f.json](../assets/f0/f0ff73a078ca9ab12e3b8c2fe184f15ecee1d6d896931d16395cc51202bca652.json) — [versions/epsilon/art/previews/round-39-charlie-artwork/artwork-readback-artwork-v3f.json](../../versions/epsilon/art/previews/round-39-charlie-artwork/artwork-readback-artwork-v3f.json)
- [capture-artwork-v3a.json](../assets/51/510053cb8cc26a8c0cd2b71034c039e83688ab5e342cdc32f2e9e4c33a0f4018.json) — [versions/epsilon/art/previews/round-39-charlie-artwork/capture-artwork-v3a.json](../../versions/epsilon/art/previews/round-39-charlie-artwork/capture-artwork-v3a.json)
- [compare-artwork-v3-final2.swift](../assets/1d/1d7e376ebdbfae496c9cb32ff8b5f9379a42c9f8f9dda34084d1121def86cd3c.swift) — [versions/epsilon/art/previews/round-39-charlie-artwork/compare-artwork-v3-final2.swift](../../versions/epsilon/art/previews/round-39-charlie-artwork/compare-artwork-v3-final2.swift)
- [compare-artwork-v3-final2.txt](../assets/4d/4dfc1db54519c122643755f2fbf6374d85e6cdb4e732a28f16352c5d31f47c37.txt) — [versions/epsilon/art/previews/round-39-charlie-artwork/compare-artwork-v3-final2.txt](../../versions/epsilon/art/previews/round-39-charlie-artwork/compare-artwork-v3-final2.txt) · [versions/epsilon/art/previews/round-39-charlie-artwork/compare-artwork-v3-final4.txt](../../versions/epsilon/art/previews/round-39-charlie-artwork/compare-artwork-v3-final4.txt) · [versions/epsilon/art/previews/round-39-charlie-artwork/compare-artwork-v3.txt](../../versions/epsilon/art/previews/round-39-charlie-artwork/compare-artwork-v3.txt)
- [compare-artwork-v3-final3.swift](../assets/77/77bc098bdab27acf3abfa9101f7fbe06f8c1afa5f4a6ce07d6d5330e42d43f81.swift) — [versions/epsilon/art/previews/round-39-charlie-artwork/compare-artwork-v3-final3.swift](../../versions/epsilon/art/previews/round-39-charlie-artwork/compare-artwork-v3-final3.swift)
- [compare-artwork-v3-final3.txt](../assets/c6/c6d8df81d32d8662683944c0b7eda21559e0750c2103cd7cd89331c822d9ac7d.txt) — [versions/epsilon/art/previews/round-39-charlie-artwork/compare-artwork-v3-final3.txt](../../versions/epsilon/art/previews/round-39-charlie-artwork/compare-artwork-v3-final3.txt)
- [compare-artwork-v3-final4.swift](../assets/f8/f8c2dd07d604be0336b21851c36be629b13d312f619738c6b96b1766ab2adeb9.swift) — [versions/epsilon/art/previews/round-39-charlie-artwork/compare-artwork-v3-final4.swift](../../versions/epsilon/art/previews/round-39-charlie-artwork/compare-artwork-v3-final4.swift)
- [compare-artwork-v3.swift](../assets/a6/a6288e8cf23e51f5d35c672283313d2634b0518290ae6a94b0f4362c31b824f8.swift) — [versions/epsilon/art/previews/round-39-charlie-artwork/compare-artwork-v3.swift](../../versions/epsilon/art/previews/round-39-charlie-artwork/compare-artwork-v3.swift)
- [encode-artwork-v3-final2.txt](../assets/94/94a5f53072ddfcb3db1ff18ea4514662adcd869de5d495803c4956b28d6261a3.txt) — [versions/epsilon/art/previews/round-39-charlie-artwork/encode-artwork-v3-final2.txt](../../versions/epsilon/art/previews/round-39-charlie-artwork/encode-artwork-v3-final2.txt)
- [encode-artwork-v3-final4.txt](../assets/7b/7b253e68ebd69c75d0f17a9cbc2a6cdefe0c31321630b4fe4f4c0f1f0e0877ef.txt) — [versions/epsilon/art/previews/round-39-charlie-artwork/encode-artwork-v3-final4.txt](../../versions/epsilon/art/previews/round-39-charlie-artwork/encode-artwork-v3-final4.txt)
- [encode-artwork-v3.txt](../assets/24/24df416fdb1a54b2df37434d036e356c8c8b45deebddf4ea8b367892d6a51619.txt) — [versions/epsilon/art/previews/round-39-charlie-artwork/encode-artwork-v3.txt](../../versions/epsilon/art/previews/round-39-charlie-artwork/encode-artwork-v3.txt)
- [test_arena_motion_path.txt](../assets/24/2457360ea9ab0abcd8d3e748ef3726f99527e9d6b47aa3fa1b009e6665a1ae43.txt) — [versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks-final2/test_arena_motion_path.txt](../../versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks-final2/test_arena_motion_path.txt)
- [test_arena_motion_review.txt](../assets/e2/e2bc237157fb10afad4d7ec00827e8cd1a5060311a18c82b83da88b0e745facc.txt) — [versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks-final2/test_arena_motion_review.txt](../../versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks-final2/test_arena_motion_review.txt)
- [test_arena_review.txt](../assets/26/261439075ec398a5dc9de480a07bd66e77dedde18cd7fbbc86deb474fdf03036.txt) — [versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks-final2/test_arena_review.txt](../../versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks-final2/test_arena_review.txt)
- [test_arena_review_v2.txt](../assets/4f/4fb1d276f1d6bfff576dc7fa3dfdf09512517c9bae19303afd5d7ab617debceb.txt) — [versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks-final2/test_arena_review_v2.txt](../../versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks-final2/test_arena_review_v2.txt)
- [test_arena_review_v3.txt](../assets/42/42749d517631a64152f75febfd728ac68d266d95970bf708cbbade78ca291d90.txt) — [versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks-final2/test_arena_review_v3.txt](../../versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks-final2/test_arena_review_v3.txt)
- [test_arena_review_v4.txt](../assets/d5/d58f8f120875a4e5f425760ddf4da0b666a63a7fb1f3b76f29c30a59162e8bd8.txt) — [versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks-final2/test_arena_review_v4.txt](../../versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks-final2/test_arena_review_v4.txt)
- [test_coordinated_head.txt](../assets/79/799aab3b38cbc9fc7c2008fceb37d9aed0c79f3ccfe9a254a020bae561877161.txt) — [versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks-final2/test_coordinated_head.txt](../../versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks-final2/test_coordinated_head.txt)
- [test_coordination.txt](../assets/96/96607f628d13f44f8649ebefd4c04b38d598e0dff55beff373714213db46b322.txt) — [versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks-final2/test_coordination.txt](../../versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks-final2/test_coordination.txt)
- [test_directional_review.txt](../assets/78/78b37389c8e1ffb56d134fbe8275ec39766dafdd1741c39b152bb217220beeca.txt) — [versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks-final2/test_directional_review.txt](../../versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks-final2/test_directional_review.txt)
- [test_food_library.txt](../assets/49/491915224a301021ff6a72cfa6144e2d20dcb6269b35e9f748c9f6522699d73f.txt) — [versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks-final2/test_food_library.txt](../../versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks-final2/test_food_library.txt)
- [test_neck_shoulder.txt](../assets/1b/1b902eaeef4f7d820aad14d8341d2da162d924f3922362585b24c4dcccb8f6d9.txt) — [versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks-final2/test_neck_shoulder.txt](../../versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks-final2/test_neck_shoulder.txt)
- [test_reference_scene.txt](../assets/b9/b9f7386bb9a32eff31bfdd7755f98779ed63d1f26eaa4418aa90e78d73fea07d.txt) — [versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks-final2/test_reference_scene.txt](../../versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks-final2/test_reference_scene.txt)
- [test_snake_approved_head.txt](../assets/83/8386961d919bdd5d87e3478b61e0acba3e61ae1d9d5b31a5450548f6618d25ea.txt) — [versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks-final2/test_snake_approved_head.txt](../../versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks-final2/test_snake_approved_head.txt)
- [test_snake_motion_path.txt](../assets/9a/9a3bc2dbe879c4fff93eaa0c912b758978eebd4990712d1323277e81d017fdac.txt) — [versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks-final2/test_snake_motion_path.txt](../../versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks-final2/test_snake_motion_path.txt)
- [test_snake_rig.txt](../assets/15/153b2076c994f3b445a792b1d933ed1bfc4cf083383decea3f8116892670e90d.txt) — [versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks-final2/test_snake_rig.txt](../../versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks-final2/test_snake_rig.txt)
- [test_snake_skin_cloth.txt](../assets/e1/e1894e6c779a091e8f9db92933122d38fdd3b7702efaaa77a29be817e87acd8d.txt) — [versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks-final2/test_snake_skin_cloth.txt](../../versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks-final2/test_snake_skin_cloth.txt)
- [test_sprite_lab.txt](../assets/59/598af9acc233fd9a9ef28a2f47ba3ff9cf7cf45a1e7045504338e8e85ede1a3b.txt) — [versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks-final2/test_sprite_lab.txt](../../versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks-final2/test_sprite_lab.txt)
- [test_web_review.txt](../assets/ef/efd4c79b46487fa50a956aa36f47187301b82ff23c3ea92f0518f6071b6ccd93.txt) — [versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks-final2/test_web_review.txt](../../versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks-final2/test_web_review.txt)
- [test_arena_motion_path.txt](../assets/28/283b5ea368c32ef6a82497df64057bee99be11295af79e8178adcf61f0c9f5dd.txt) — [versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks-final3/test_arena_motion_path.txt](../../versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks-final3/test_arena_motion_path.txt)
- [test_arena_motion_review.txt](../assets/95/951ca80ffb5472c1cd7627366554e0fed9dbf4bd031c600327d30d751044f28d.txt) — [versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks-final3/test_arena_motion_review.txt](../../versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks-final3/test_arena_motion_review.txt)
- [test_arena_review.txt](../assets/6c/6cd8926013367355cb4c57d2b18441e8eae91ac13e30e1ec9d9e71c920740cff.txt) — [versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks-final3/test_arena_review.txt](../../versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks-final3/test_arena_review.txt)
- [test_arena_review_v2.txt](../assets/b5/b529589c2bf479904c5e84fff98ad92e8188c261377b321e90f34ee7bc0c63a4.txt) — [versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks-final3/test_arena_review_v2.txt](../../versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks-final3/test_arena_review_v2.txt)
- [test_arena_review_v3.txt](../assets/fe/feeb6ecdaffd8f5a6e4409371575c659b9b535e6f5de3277e8a781e2cde800cb.txt) — [versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks-final3/test_arena_review_v3.txt](../../versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks-final3/test_arena_review_v3.txt)
- [test_arena_review_v4.txt](../assets/f1/f117efe923688c00365f3a9b1eef7650a919b0d5706cb6380a6f41267b5c33b7.txt) — [versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks-final3/test_arena_review_v4.txt](../../versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks-final3/test_arena_review_v4.txt)
- [test_coordinated_head.txt](../assets/c3/c3ad35774a85daee90e4af17ccfa9e61181646fd7dc33735ff90c55a87774d43.txt) — [versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks-final3/test_coordinated_head.txt](../../versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks-final3/test_coordinated_head.txt)
- [test_coordination.txt](../assets/15/15eb32d9bcfbc38d5634de328d15718ec596329f20da3a93cbf3a732d329e4dd.txt) — [versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks-final3/test_coordination.txt](../../versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks-final3/test_coordination.txt)
- [test_directional_review.txt](../assets/c5/c574e92b57affa6c2686d9d62535a2268ddd00c57fdd582dd1a744581ac6030f.txt) — [versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks-final3/test_directional_review.txt](../../versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks-final3/test_directional_review.txt)
- [test_food_library.txt](../assets/1e/1e489917e6ee65e9fdf1191bd24a7dc1724def4ad180e599ed6d7b8e5d2ea678.txt) — [versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks-final3/test_food_library.txt](../../versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks-final3/test_food_library.txt)
- [test_neck_shoulder.txt](../assets/56/56c60cc374566fd977702e26505f425fc3a13fb6ec7c2670bb335a0f8d6d390e.txt) — [versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks-final3/test_neck_shoulder.txt](../../versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks-final3/test_neck_shoulder.txt)
- [test_reference_scene.txt](../assets/a2/a2e3a5dabeaf812d07160cc23071da4d5192815fa104420fea61b9dfa4ed2c06.txt) — [versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks-final3/test_reference_scene.txt](../../versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks-final3/test_reference_scene.txt)
- [test_snake_approved_head.txt](../assets/8f/8fefe5dcfdf83407a7932bc7f02fec0a289710f2d5fdf34bdc058ffce2965b7a.txt) — [versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks-final3/test_snake_approved_head.txt](../../versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks-final3/test_snake_approved_head.txt)
- [test_snake_motion_path.txt](../assets/01/013fd8b619d0adf3146c5d0171e426c587a324e9e712ef7b04319c1509621d3a.txt) — [versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks-final3/test_snake_motion_path.txt](../../versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks-final3/test_snake_motion_path.txt)
- [test_snake_rig.txt](../assets/b0/b0b67a1022a67016411c033477cfc7766d68abaa2da5be42513eb35a8bba4b03.txt) — [versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks-final3/test_snake_rig.txt](../../versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks-final3/test_snake_rig.txt)
- [test_snake_skin_cloth.txt](../assets/76/7602d5d18b875ffc85bfd78c6a1bff7a3b451755c1365efba6b98f3144352d00.txt) — [versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks-final3/test_snake_skin_cloth.txt](../../versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks-final3/test_snake_skin_cloth.txt)
- [test_sprite_lab.txt](../assets/eb/ebb561e7999d82e20fd3039b0a1c0ab447bd1386832bf0c68420485db3ecec6a.txt) — [versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks-final3/test_sprite_lab.txt](../../versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks-final3/test_sprite_lab.txt)
- [test_web_review.txt](../assets/20/208a49228fa0c3105c6fb7aa6a078ad23b8a1a03751b0e780a8d7adcb0a2c219.txt) — [versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks-final3/test_web_review.txt](../../versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks-final3/test_web_review.txt)
- [test_arena_motion_path.txt](../assets/91/918a42a6910a8e5fe65b5e035ce7e9abe75878da0299b726aec910e110d8c45d.txt) — [versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks-final4/test_arena_motion_path.txt](../../versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks-final4/test_arena_motion_path.txt)
- [test_arena_motion_review.txt](../assets/06/0679a6559c514697e6db476081b63681fa83c4fde9e0df48a0d72f5021f2cec6.txt) — [versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks-final4/test_arena_motion_review.txt](../../versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks-final4/test_arena_motion_review.txt)
- [test_arena_review.txt](../assets/49/49cba51de44e3c061f26f7bfed9eadfa189e3264a23a3ec45cc5c8a448015b7f.txt) — [versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks-final4/test_arena_review.txt](../../versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks-final4/test_arena_review.txt)
- [test_arena_review_v2.txt](../assets/65/653f337ed2bb8044e0086b3a421ffc722a51a16a798bf78f1588369ab12ac3ef.txt) — [versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks-final4/test_arena_review_v2.txt](../../versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks-final4/test_arena_review_v2.txt)
- [test_arena_review_v3.txt](../assets/9f/9ff3f6820628668816794dddcbd04594c59c7b1a6ed49bfe05572e1d9b07e34f.txt) — [versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks-final4/test_arena_review_v3.txt](../../versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks-final4/test_arena_review_v3.txt)
- [test_arena_review_v4.txt](../assets/66/660f48c712b6199b859d63b59450716e0248353d248225e95688d1966805f51c.txt) — [versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks-final4/test_arena_review_v4.txt](../../versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks-final4/test_arena_review_v4.txt)
- [test_coordinated_head.txt](../assets/d0/d07ceb96f007936c404e6a554b59dd61ee61517c6480d5e2619ffb234b38f778.txt) — [versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks-final4/test_coordinated_head.txt](../../versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks-final4/test_coordinated_head.txt)
- [test_coordination.txt](../assets/0a/0ae6eb612c871cfa3a2f4a0bc1214c99ea533cdbd9a0f8a13fabcad6178e78f0.txt) — [versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks-final4/test_coordination.txt](../../versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks-final4/test_coordination.txt)
- [test_directional_review.txt](../assets/8d/8d89807004a4d824244e9fdb7da1ef3dc7693c81806c464542a6d06f8f0cd502.txt) — [versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks-final4/test_directional_review.txt](../../versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks-final4/test_directional_review.txt)
- [test_food_library.txt](../assets/ca/cad7aea59b16eb8fba672bfcc82ac0e43e9e87da0f9bd2e3f24ac8161479edf4.txt) — [versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks-final4/test_food_library.txt](../../versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks-final4/test_food_library.txt)
- [test_neck_shoulder.txt](../assets/14/149d3fce25971a402ac3dc5364a2965fcb8ae1c6a476453fd378e34d64358d43.txt) — [versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks-final4/test_neck_shoulder.txt](../../versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks-final4/test_neck_shoulder.txt)
- [test_reference_scene.txt](../assets/f3/f3ba6a8baee93310afe0e8a93d2534715e8f7eba0db834ea8ed92261f1d7de20.txt) — [versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks-final4/test_reference_scene.txt](../../versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks-final4/test_reference_scene.txt)
- [test_snake_approved_head.txt](../assets/6c/6ca3628b76cb078149d082bc3b28ab53c3c8b094f80a4f7e370f26b75d0c8794.txt) — [versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks-final4/test_snake_approved_head.txt](../../versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks-final4/test_snake_approved_head.txt)
- [test_snake_motion_path.txt](../assets/88/888f3dd97bf7bf2720a2a97c791585f02b945d5d078921966b80c93b2b2b67d6.txt) — [versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks-final4/test_snake_motion_path.txt](../../versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks-final4/test_snake_motion_path.txt)
- [test_snake_rig.txt](../assets/27/2767797efa9046283a5cfb785ea6e3c6ac082074fb8dfdcae1950345e73acbda.txt) — [versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks-final4/test_snake_rig.txt](../../versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks-final4/test_snake_rig.txt)
- [test_snake_skin_cloth.txt](../assets/83/83cb21af64ff53863ba6b02883f1b0f586bbbf61508dbf938b24f6fecd7bbf13.txt) — [versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks-final4/test_snake_skin_cloth.txt](../../versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks-final4/test_snake_skin_cloth.txt)
- [test_sprite_lab.txt](../assets/c6/c684327cc4824ddfb9e91feb3540bc1042d1ebdcb89c03189ba715b1e1f18c77.txt) — [versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks-final4/test_sprite_lab.txt](../../versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks-final4/test_sprite_lab.txt)
- [test_web_review.txt](../assets/55/556f0af7ff98247cd805de54511c14ff29e132cc386a2a65844a981f5ac71e1d.txt) — [versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks-final4/test_web_review.txt](../../versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks-final4/test_web_review.txt)
- [test_arena_motion_path.txt](../assets/2f/2fde1e361435cced1a125e39e0ed097b212e6f408d8d3bc7017d79936f41f001.txt) — [versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks/test_arena_motion_path.txt](../../versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks/test_arena_motion_path.txt)
- [test_arena_motion_review.txt](../assets/ec/ec22798ca284a4f511dbc4922140082752ed80474609f5e0ee5512350fa7bf11.txt) — [versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks/test_arena_motion_review.txt](../../versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks/test_arena_motion_review.txt)
- [test_arena_review.txt](../assets/7f/7f1251701ad3b1f78a6d8bd2138591529c7d801929520a88aa51537e3a122be8.txt) — [versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks/test_arena_review.txt](../../versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks/test_arena_review.txt)
- [test_arena_review_v2.txt](../assets/cf/cf4a1b1c7a28627eeac1f341782bcca070123e42a1b7b684d95da23aeb3ac1d6.txt) — [versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks/test_arena_review_v2.txt](../../versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks/test_arena_review_v2.txt)
- [test_arena_review_v3.txt](../assets/77/77c472bc5aa8f78508869b3d1c520add23810d760cf374229a6064b4f2fab8f3.txt) — [versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks/test_arena_review_v3.txt](../../versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks/test_arena_review_v3.txt)
- [test_arena_review_v4.txt](../assets/6a/6a6062783d3e555a30c2a34698300cc13e9f92c8be855fa16dbda7c28727c8bc.txt) — [versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks/test_arena_review_v4.txt](../../versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks/test_arena_review_v4.txt)
- [test_coordinated_head.txt](../assets/86/8638e777943c985a6697da3f1e8c076ab583a143868f378a766483f4b1e5999d.txt) — [versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks/test_coordinated_head.txt](../../versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks/test_coordinated_head.txt)
- [test_coordination.txt](../assets/88/885dccd62147d5d704e3577b6ce6f621e34a8e8d5c4ec62efcfdd55365c42319.txt) — [versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks/test_coordination.txt](../../versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks/test_coordination.txt)
- [test_directional_review.txt](../assets/d8/d8c27b4aacad21971cb64faa2aa73c99248ff22381fe0a4493d85ad0b97588be.txt) — [versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks/test_directional_review.txt](../../versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks/test_directional_review.txt)
- [test_food_library.txt](../assets/5b/5b00c13cb48bf360f74226c4096c9b3e573c43d77fd44c311e72ede897897337.txt) — [versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks/test_food_library.txt](../../versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks/test_food_library.txt)
- [test_neck_shoulder.txt](../assets/a9/a9524b653f0eb205c64055e3b78c1643b0b1a073b2c830f8f82ed06f8d67e220.txt) — [versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks/test_neck_shoulder.txt](../../versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks/test_neck_shoulder.txt)
- [test_reference_scene.txt](../assets/e3/e3ba020c6108d17d9b52144c105dfa8e52fafc80259fe3574a3576ffbb20c567.txt) — [versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks/test_reference_scene.txt](../../versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks/test_reference_scene.txt)
- [test_snake_approved_head.txt](../assets/ab/ab41a0829930756bf7c044ffb49dbdc55a0bb27f9aed0834d236a75270fb538b.txt) — [versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks/test_snake_approved_head.txt](../../versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks/test_snake_approved_head.txt)
- [test_snake_motion_path.txt](../assets/93/9382842ab1e02b59831b25266bdd258fde9256350a014681bcc811e4afd18518.txt) — [versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks/test_snake_motion_path.txt](../../versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks/test_snake_motion_path.txt)
- [test_snake_rig.txt](../assets/18/184bde8d84d0e5bf7ea8ec205dcd279b618e2b3be513aa0d07892c8e84b023bc.txt) — [versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks/test_snake_rig.txt](../../versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks/test_snake_rig.txt)
- [test_snake_skin_cloth.txt](../assets/37/3781647a6ba3f07acd678d1cdf384773975af5a89e7c9a31e2b1faf3f5d69dd6.txt) — [versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks/test_snake_skin_cloth.txt](../../versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks/test_snake_skin_cloth.txt)
- [test_sprite_lab.txt](../assets/b0/b07c5a049bf419a4a854cd35c6ec64389fbd06266b05f7eff7b7b04fec69406c.txt) — [versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks/test_sprite_lab.txt](../../versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks/test_sprite_lab.txt)
- [test_web_review.txt](../assets/5e/5e30e1129168601208098bcf0b1d3309b5c811dc89e71af227272174791ef99f.txt) — [versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks/test_web_review.txt](../../versions/epsilon/art/previews/round-39-charlie-artwork/engine-checks/test_web_review.txt)
- [geometry-artwork-v3-final2.txt](../assets/ec/ecdc1d45969dca390d0bac16bc18c8360d38b0a1c3c16f6d920f98527af7fabc.txt) — [versions/epsilon/art/previews/round-39-charlie-artwork/geometry-artwork-v3-final2.txt](../../versions/epsilon/art/previews/round-39-charlie-artwork/geometry-artwork-v3-final2.txt)
- [geometry-artwork-v3.txt](../assets/ac/ac77428d9c1001ab3907d74543489ad92827dd641e0ff11de3ee33bcd9c1b490.txt) — [versions/epsilon/art/previews/round-39-charlie-artwork/geometry-artwork-v3.txt](../../versions/epsilon/art/previews/round-39-charlie-artwork/geometry-artwork-v3.txt)
- [growth-surface-artwork-v3-check.json](../assets/62/6203fce7b913aaa6218dff4a72f1cdad41b17a58a0542fc6adf045ed1fe42e12.json) — [versions/epsilon/art/previews/round-39-charlie-artwork/growth-surface-artwork-v3-check.json](../../versions/epsilon/art/previews/round-39-charlie-artwork/growth-surface-artwork-v3-check.json) · [versions/epsilon/art/previews/round-39-charlie-artwork/growth-surface-artwork-v3-final.json](../../versions/epsilon/art/previews/round-39-charlie-artwork/growth-surface-artwork-v3-final.json) · [versions/epsilon/art/previews/round-39-charlie-artwork/growth-surface-artwork-v3-final2.json](../../versions/epsilon/art/previews/round-39-charlie-artwork/growth-surface-artwork-v3-final2.json) · [versions/epsilon/art/previews/round-39-charlie-artwork/growth-surface-artwork-v3d.json](../../versions/epsilon/art/previews/round-39-charlie-artwork/growth-surface-artwork-v3d.json)
- [growth-surface-artwork-v3-final3.json](../assets/57/576930be24e281018eba1354887620b84aace4cee7095c508ce0c045b6ca2a74.json) — [versions/epsilon/art/previews/round-39-charlie-artwork/growth-surface-artwork-v3-final3.json](../../versions/epsilon/art/previews/round-39-charlie-artwork/growth-surface-artwork-v3-final3.json) · [versions/epsilon/art/previews/round-39-charlie-artwork/growth-surface-artwork-v3-final4.json](../../versions/epsilon/art/previews/round-39-charlie-artwork/growth-surface-artwork-v3-final4.json) · [versions/epsilon/art/previews/round-39-charlie-artwork/growth-surface-artwork-v3h.json](../../versions/epsilon/art/previews/round-39-charlie-artwork/growth-surface-artwork-v3h.json)
- [growth-surface-artwork-v3b.json](../assets/09/09fd4b0e74f799a618fcc89bab21d634fe774ac7003a8ebd3655aaa12aafc192.json) — [versions/epsilon/art/previews/round-39-charlie-artwork/growth-surface-artwork-v3b.json](../../versions/epsilon/art/previews/round-39-charlie-artwork/growth-surface-artwork-v3b.json)
- [growth-surface-artwork-v3c.json](../assets/c7/c75f550909ad18675aa3195bad483829fc20caf41111a38ac866789359fde733.json) — [versions/epsilon/art/previews/round-39-charlie-artwork/growth-surface-artwork-v3c.json](../../versions/epsilon/art/previews/round-39-charlie-artwork/growth-surface-artwork-v3c.json)
- [growth-surface-artwork-v3e.json](../assets/53/53e65a3c84ad3933a340282d60f43316bfaa6e5a5dabbc112742febd1ba8954f.json) — [versions/epsilon/art/previews/round-39-charlie-artwork/growth-surface-artwork-v3e.json](../../versions/epsilon/art/previews/round-39-charlie-artwork/growth-surface-artwork-v3e.json)
- [growth-surface-artwork-v3f.json](../assets/45/45d30240775c00959c664950b0a82a9a29b2dda29e7cc22cccf2b7cc31cb274c.json) — [versions/epsilon/art/previews/round-39-charlie-artwork/growth-surface-artwork-v3f.json](../../versions/epsilon/art/previews/round-39-charlie-artwork/growth-surface-artwork-v3f.json)
- [growth-surface-artwork-v3g.json](../assets/2f/2ff69125ef932ffd7180b8d6d9f771084bc1a246f1329c0d1df4b5ccfff7d081.json) — [versions/epsilon/art/previews/round-39-charlie-artwork/growth-surface-artwork-v3g.json](../../versions/epsilon/art/previews/round-39-charlie-artwork/growth-surface-artwork-v3g.json)
- [native-artwork-v3-check.txt](../assets/77/779e7aa44dc210fcf721eb68330aa1cdab6fac72d29681c9d74e77c25bf5bc18.txt) — [versions/epsilon/art/previews/round-39-charlie-artwork/native-artwork-v3-check.txt](../../versions/epsilon/art/previews/round-39-charlie-artwork/native-artwork-v3-check.txt)
- [native-artwork-v3-final.txt](../assets/9f/9f392db5ca6a40442a7761753cc55e5f9dfcc5573fb0270a63837e7dec0373a4.txt) — [versions/epsilon/art/previews/round-39-charlie-artwork/native-artwork-v3-final.txt](../../versions/epsilon/art/previews/round-39-charlie-artwork/native-artwork-v3-final.txt)
- [native-artwork-v3-final2.txt](../assets/82/827d7234204f87176a7e2584cccab63aa37f57ca4a948f9de8d4a3ec55c07cf1.txt) — [versions/epsilon/art/previews/round-39-charlie-artwork/native-artwork-v3-final2.txt](../../versions/epsilon/art/previews/round-39-charlie-artwork/native-artwork-v3-final2.txt)
- [native-artwork-v3-final3.txt](../assets/df/df2e6993db59fd02f852d6d755d73c5ee4d74d6953efe1056d313d1196e7306d.txt) — [versions/epsilon/art/previews/round-39-charlie-artwork/native-artwork-v3-final3.txt](../../versions/epsilon/art/previews/round-39-charlie-artwork/native-artwork-v3-final3.txt)
- [native-artwork-v3-final4.txt](../assets/8d/8d58061cddae231c08625fe7f1dc00ede94efb19b07bd229c27b6090e60de4ad.txt) — [versions/epsilon/art/previews/round-39-charlie-artwork/native-artwork-v3-final4.txt](../../versions/epsilon/art/previews/round-39-charlie-artwork/native-artwork-v3-final4.txt)
- [native-artwork-v3a.txt](../assets/33/33d6fbb303f12382afbd0665715182de3a3fe92324a62f167c932f1f7879c27a.txt) — [versions/epsilon/art/previews/round-39-charlie-artwork/native-artwork-v3a.txt](../../versions/epsilon/art/previews/round-39-charlie-artwork/native-artwork-v3a.txt)
- [native-artwork-v3b.txt](../assets/ba/ba64bbf7f6722e4cff93dd0c2f89f4a4b509b3fb4e108cbb9b9a405c73136e1c.txt) — [versions/epsilon/art/previews/round-39-charlie-artwork/native-artwork-v3b.txt](../../versions/epsilon/art/previews/round-39-charlie-artwork/native-artwork-v3b.txt)
- [native-artwork-v3c.txt](../assets/be/bed467f3319058c840c9669899bc873d3802b285c45bc11b3783937f719628f2.txt) — [versions/epsilon/art/previews/round-39-charlie-artwork/native-artwork-v3c.txt](../../versions/epsilon/art/previews/round-39-charlie-artwork/native-artwork-v3c.txt)
- [native-artwork-v3d.txt](../assets/5e/5e41314e686e633c6d0ba411f503bd52f9243f491a972f07e2dd6ce82f5da9f2.txt) — [versions/epsilon/art/previews/round-39-charlie-artwork/native-artwork-v3d.txt](../../versions/epsilon/art/previews/round-39-charlie-artwork/native-artwork-v3d.txt)
- [native-artwork-v3e.txt](../assets/da/daa04e31caa461ae4a90a55a2f44747aa10ba42044b08de170a4d40e3fbf1381.txt) — [versions/epsilon/art/previews/round-39-charlie-artwork/native-artwork-v3e.txt](../../versions/epsilon/art/previews/round-39-charlie-artwork/native-artwork-v3e.txt)
- [native-artwork-v3f.txt](../assets/1d/1d69620255a40e8d0aefb385551fbe047f96e490c789bfe2a2d2ce8cf41c086b.txt) — [versions/epsilon/art/previews/round-39-charlie-artwork/native-artwork-v3f.txt](../../versions/epsilon/art/previews/round-39-charlie-artwork/native-artwork-v3f.txt)
- [native-artwork-v3g.txt](../assets/03/03d98952470066a5e848c5a6e0b257ac1229717a2c412b92e2d0410fdbb90b79.txt) — [versions/epsilon/art/previews/round-39-charlie-artwork/native-artwork-v3g.txt](../../versions/epsilon/art/previews/round-39-charlie-artwork/native-artwork-v3g.txt)
- [native-artwork-v3h.txt](../assets/96/96521c3413bd590d20bad59f42958c3d8eaea25a99c996c8527776a12d1edc74.txt) — [versions/epsilon/art/previews/round-39-charlie-artwork/native-artwork-v3h.txt](../../versions/epsilon/art/previews/round-39-charlie-artwork/native-artwork-v3h.txt)
- [native-checks-artwork-v3-check.json](../assets/7e/7eedcc6c4ddd8b6a8f1140fe925b6dc5d48ead5b511ce310cd76019eb66e6c03.json) — [versions/epsilon/art/previews/round-39-charlie-artwork/native-checks-artwork-v3-check.json](../../versions/epsilon/art/previews/round-39-charlie-artwork/native-checks-artwork-v3-check.json)
- [native-checks-artwork-v3-final.json](../assets/62/62a4bbcdc97d129560f0403abde4ab81d7ab386aa01dc398a5e3937bfb2b4a63.json) — [versions/epsilon/art/previews/round-39-charlie-artwork/native-checks-artwork-v3-final.json](../../versions/epsilon/art/previews/round-39-charlie-artwork/native-checks-artwork-v3-final.json)
- [native-checks-artwork-v3-final2.json](../assets/c0/c09aa4a354d4604e493b18cb0c16b5b83a3feb6236488124cf36868d8107de00.json) — [versions/epsilon/art/previews/round-39-charlie-artwork/native-checks-artwork-v3-final2.json](../../versions/epsilon/art/previews/round-39-charlie-artwork/native-checks-artwork-v3-final2.json)
- [native-checks-artwork-v3-final4.json](../assets/49/492c7b0024c873bcff2bdd149df83ecf4d2b2a440ea1c28560ee9d9d7d79ccfe.json) — [versions/epsilon/art/previews/round-39-charlie-artwork/native-checks-artwork-v3-final4.json](../../versions/epsilon/art/previews/round-39-charlie-artwork/native-checks-artwork-v3-final4.json)
- [native-checks-artwork-v3b.json](../assets/87/8740f6747c5549ce5f46ec4c722fecdea8d1f2df2f0636acc7323404b1c4e9ca.json) — [versions/epsilon/art/previews/round-39-charlie-artwork/native-checks-artwork-v3b.json](../../versions/epsilon/art/previews/round-39-charlie-artwork/native-checks-artwork-v3b.json)
- [native-checks-artwork-v3c.json](../assets/ce/cecf4b82b4b024b75fdd3a4cd66311b9b77ca65a93e345ca4e7dcd6e64e8fb90.json) — [versions/epsilon/art/previews/round-39-charlie-artwork/native-checks-artwork-v3c.json](../../versions/epsilon/art/previews/round-39-charlie-artwork/native-checks-artwork-v3c.json)
- [native-checks-artwork-v3d.json](../assets/eb/eb701100ba5a11b608032242a16ef0615c846be150121ee21786bc25dfe078db.json) — [versions/epsilon/art/previews/round-39-charlie-artwork/native-checks-artwork-v3d.json](../../versions/epsilon/art/previews/round-39-charlie-artwork/native-checks-artwork-v3d.json)
- [native-checks-artwork-v3e.json](../assets/8b/8b76269bd1a8ecd24b2201c0a86ffce7bf85df43f485393db87a973f78a6414c.json) — [versions/epsilon/art/previews/round-39-charlie-artwork/native-checks-artwork-v3e.json](../../versions/epsilon/art/previews/round-39-charlie-artwork/native-checks-artwork-v3e.json)
- [native-checks-artwork-v3f.json](../assets/9e/9e866ae17d480576e6038176b15087af06e8d15a44b5cf7c5206176effc7cb85.json) — [versions/epsilon/art/previews/round-39-charlie-artwork/native-checks-artwork-v3f.json](../../versions/epsilon/art/previews/round-39-charlie-artwork/native-checks-artwork-v3f.json)
- [native-checks-artwork-v3g.json](../assets/f6/f6e5663fcb54392c4e347366826cc8205095abb7fa09067eb7fbb668b2afe08d.json) — [versions/epsilon/art/previews/round-39-charlie-artwork/native-checks-artwork-v3g.json](../../versions/epsilon/art/previews/round-39-charlie-artwork/native-checks-artwork-v3g.json)
- [native-checks-artwork-v3h.json](../assets/ee/ee7e2a117b0f934b56ea8659803cafa9b57ffba536d7f80bda735a86d255f017.json) — [versions/epsilon/art/previews/round-39-charlie-artwork/native-checks-artwork-v3h.json](../../versions/epsilon/art/previews/round-39-charlie-artwork/native-checks-artwork-v3h.json)
- [native-frame-archive-artwork-v3.json](../assets/11/1141003f4f865963f09d9fc0b3c8bf794a07025988e6875d684caf324ce8b52f.json) — [versions/epsilon/art/previews/round-39-charlie-artwork/native-frame-archive-artwork-v3.json](../../versions/epsilon/art/previews/round-39-charlie-artwork/native-frame-archive-artwork-v3.json)
- [native-frame-archives-artwork-v3-final4.json](../assets/71/7197a50fd4a113c4458701854d8531ed5769fe093e47f907e81863e6895726b4.json) — [versions/epsilon/art/previews/round-39-charlie-artwork/native-frame-archives-artwork-v3-final4.json](../../versions/epsilon/art/previews/round-39-charlie-artwork/native-frame-archives-artwork-v3-final4.json)
- [native-frame-archives-artwork-v3.json](../assets/42/42c9ad17b847b84c391cfec13894d9867c789c2f2ebf3ab9dd497d6c6006854d.json) — [versions/epsilon/art/previews/round-39-charlie-artwork/native-frame-archives-artwork-v3.json](../../versions/epsilon/art/previews/round-39-charlie-artwork/native-frame-archives-artwork-v3.json)
- [native-frames-artwork-v3-final.zip](../assets/36/36b07f06c1b90c6b0beacaa504cc9db3f776424ee017c861e83859c71242a27e.zip) — [versions/epsilon/art/previews/round-39-charlie-artwork/native-frames-artwork-v3-final.zip](../../versions/epsilon/art/previews/round-39-charlie-artwork/native-frames-artwork-v3-final.zip)
- [native-frames-artwork-v3-final2.zip](../assets/d8/d83735d2de8b29146de0b6732a8c9243070f7763fb9d7c12fbb97080d7390b9d.zip) — [versions/epsilon/art/previews/round-39-charlie-artwork/native-frames-artwork-v3-final2.zip](../../versions/epsilon/art/previews/round-39-charlie-artwork/native-frames-artwork-v3-final2.zip)
- [native-frames-artwork-v3-final4.zip](../assets/ee/ee02d6bccc9753f16258dc396b12ec2ec9723e341b09af9d80fb9c16c47e2830.zip) — [versions/epsilon/art/previews/round-39-charlie-artwork/native-frames-artwork-v3-final4.zip](../../versions/epsilon/art/previews/round-39-charlie-artwork/native-frames-artwork-v3-final4.zip)
- [suites-artwork-v3-final2.txt](../assets/50/50b6114577f6de0edac5e52543dab4d54f178c7acee91563d9b8a41e7c6eb854.txt) — [versions/epsilon/art/previews/round-39-charlie-artwork/suites-artwork-v3-final2.txt](../../versions/epsilon/art/previews/round-39-charlie-artwork/suites-artwork-v3-final2.txt)
- [suites-artwork-v3-final3.txt](../assets/47/470ce8aa291976d6d72d358150c484d4e51496554b0c91799ae812dbea7192da.txt) — [versions/epsilon/art/previews/round-39-charlie-artwork/suites-artwork-v3-final3.txt](../../versions/epsilon/art/previews/round-39-charlie-artwork/suites-artwork-v3-final3.txt)
- [suites-artwork-v3-final4.txt](../assets/1e/1e7e3abadafa0f4c1b9adc2ceb862466897f969f66e8c636dbc268c651c6496a.txt) — [versions/epsilon/art/previews/round-39-charlie-artwork/suites-artwork-v3-final4.txt](../../versions/epsilon/art/previews/round-39-charlie-artwork/suites-artwork-v3-final4.txt)
- [suites-artwork-v3.txt](../assets/9c/9cc1d510a22701e788665e1f809d64628c5b32eb573de2261a91e0860d5c5f8a.txt) — [versions/epsilon/art/previews/round-39-charlie-artwork/suites-artwork-v3.txt](../../versions/epsilon/art/previews/round-39-charlie-artwork/suites-artwork-v3.txt)
- [turns-artwork-v3-final.json](../assets/26/26b1fe68f3bb239b3187e28f000847dde6f7af20d4ca766e1a2e5bb7083b5020.json) — [versions/epsilon/art/previews/round-39-charlie-artwork/turns-artwork-v3-final.json](../../versions/epsilon/art/previews/round-39-charlie-artwork/turns-artwork-v3-final.json)
- [turns-artwork-v3-final2.json](../assets/54/543aff5de0b70ec9aea30e5d65d25602499fc8657f2787d808d64da5e6803c6a.json) — [versions/epsilon/art/previews/round-39-charlie-artwork/turns-artwork-v3-final2.json](../../versions/epsilon/art/previews/round-39-charlie-artwork/turns-artwork-v3-final2.json)
- [turns-artwork-v3-final4.json](../assets/41/4152c8377837ab1d3457913c9c3f6221e6e04b70eb7d2734d0f99c22e280c314.json) — [versions/epsilon/art/previews/round-39-charlie-artwork/turns-artwork-v3-final4.json](../../versions/epsilon/art/previews/round-39-charlie-artwork/turns-artwork-v3-final4.json)
- [charlie_3d.gd](../assets/97/97555a476500ecfe60359bba9730e882edd9d02588b891a7fdc5dc63f5e50a7d.gd) — [versions/epsilon/presentation/charlie3d/charlie_3d.gd](../../versions/epsilon/presentation/charlie3d/charlie_3d.gd)
- [charlie_rig_3d.gd](../assets/2e/2ef19850324f0035513fd20d2d0dca53073ba038e8caec1ccd3ab005d3fc6b5e.gd) — [versions/epsilon/presentation/charlie3d/charlie_rig_3d.gd](../../versions/epsilon/presentation/charlie3d/charlie_rig_3d.gd)
- [charlie_skin.gdshader](../assets/57/57f90fcb9939902393808b129e1bebab639e012409854c0cd53110fe8501aa70.gdshader) — [versions/epsilon/presentation/charlie3d/charlie_skin.gdshader](../../versions/epsilon/presentation/charlie3d/charlie_skin.gdshader)
- [east_study_art.gd](../assets/00/00a7f79f9d89498cbfc23b7ce9b65112115c456ed7c07f538f207728f9055f74.gd) — [versions/epsilon/presentation/motion/east_study_art.gd](../../versions/epsilon/presentation/motion/east_study_art.gd)
- [capture_charlie3d.gd](../assets/11/11c655c60182ba79e58bf40f38bbfaf0dcdef4283ffb162e1ef6931418dc4dae.gd) — [versions/epsilon/tests/capture_charlie3d.gd](../../versions/epsilon/tests/capture_charlie3d.gd)
- [test_charlie3d.gd](../assets/c7/c749ee8f8553d324065b460da0d10b6952d7e0754b40351fe7679f87b7865526.gd) — [versions/epsilon/tests/test_charlie3d.gd](../../versions/epsilon/tests/test_charlie3d.gd)

## Related documentation

- [Artwork mapping, replay, comparison and limits](../../versions/epsilon/art/previews/round-39-charlie-artwork/README.md)
- [Source/native comparison](../../versions/epsilon/art/previews/round-39-charlie-artwork/reference-comparison-artwork-v3-final4.png)
- [Open the native artwork workshop](../../versions/epsilon/tools/launchers/Launch-charlie-3d.command)

## Archive record

288 source files, 243 distinct file contents. [Entry metadata](../entries/r24-03-charlie-artwork-v3.json) · [Snapshot hashes and provenance](../index.json)
