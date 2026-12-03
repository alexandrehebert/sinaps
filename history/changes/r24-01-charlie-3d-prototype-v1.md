# Charlie 3D v1: a continuous character prototype for turns

[Main changelog](../../CHANGELOG.md) · [History guide](../README.md) · [Previous change](r23-01-magical-portal-centers.md) · [Next change](r24-02-charlie-3d-appearance-v2.md)

Evaluate one closed tail-to-snout mesh, attached face and bandana, stable growth materials and a fixed-camera native workshop while retaining the existing 2D renderer.

Status: review pending. Change date: 2026-11-29.

Files first archived on 2026-11-29. This page displays immutable snapshots; source links open working files.

## What changed

Alexandre rejected the directional snake animation and requested an independent 3D prototype with regular screenshots and short video updates. This separate Godot review retains the original artwork, current renderer and main scene. It is a rendering experiment rather than production adoption or artistic approval.

The character is parametrically authored in GDScript as one closed indexed surface from tapered tail through neck to muzzle. A head-local jaw hinge, geometric eyes/nostrils, section-fitted cloth wrap and rooted tips attach to the same anatomy. A custom olive scale/cream scute material and outline provide an initial illustrated treatment. No new generated bitmap artwork, prompts, DCC dependency or external runtime plugin was introduced.

The existing ordered motion fixture supplies deterministic rounded routes, scripted consumption, one-cell growth, fixed digestive bulges, pause and seeking. A short fitted Hermite neck initially folded near tight bends. The final neck preserves the existing ground-plane rail, changes only elevation through a C2 quintic lift and meets the actual endpoint tangent. Explicit endpoint fans close the tube after the first review caught open caps. The first blockout also exposed reversed winding, corrected in the next version.

Body skin remains tail-relative during the growth hold; skull material uses head-local coordinates. A bare shoulder transition fits under the cloth when dressed. Native growth readback then caught residual 6/255 RGB movement from head re-tessellation. Fixed head-local ring topology removes it: all 30 green skull samples are byte-identical at 0.10 and 0.40 seconds after contact while the tail is actually held. The isolated material test disables cosmetic bite/lift to avoid confounding shape changes.

The native workshop offers both turn orders, tight S bends, initial lengths one/two/three/six, a scrub timeline, bandana/plain/feeding toggles, pause and restart, with a shared-world anatomy close-up. The original imported forest floor tile is reused without changing its bytes. Native board spacing is 48 horizontal px per cell and about 41.3 vertical px because the camera is tilted 59.3 degrees. This is not a matched reproduction of the approved 2D camera.

All 18 existing Epsilon suites pass. Independent geometry regression covers 3,360 poses and 10,712,832 triangle examinations, with zero reversed or degenerate faces, all eight turn orders, short lengths, feeding/growth through bends and tight zigzags. It checks one closed connected surface, finite unit normals, neck/head section continuity, stable held-tail UVs, deterministic pause/seek/restart and unchanged bare anatomy. Native review records 24 paired turn states, 16 short/plain states, identical paused pixels and fixed source hashes through capture.

The final replay retains 720 native frames at 744 by 640 px and 24 fps for 30 seconds: clockwise, counterclockwise and tight-S segments with meals/growth. H.264 duration, dimensions and decoded proof pass the repository encoder. Three retained 720-frame sequences, including unsuccessful v4, are preserved in byte-verified ZIP archives. Earlier blockout and material studies remain under separate names. V4 printed PASS after a fixture typed-array error and is explicitly invalid; v5-check fails the growth-pixel comparison; v6-check and final-v1 pass. Logs preserve these distinctions.

Independent workers owned the material and geometry regression; the coordinator integrated the mesh/scene/captures, reviewed native sheets and the decoded proof, and owns documentation/history. The interactive native process was verified running with a clean startup log. CUA attachment to the native app timed out, so no click-based UI acceptance is claimed. No commit, push, deployment or external message was performed.

Head proportions, facial expression, cloth finish/embroidery and materials remain draft art. Arbitrary steering, collisions and wall clearance, long-body performance, portals, camera matching, packaged Web and real-phone acceptance remain unverified. The CPU mesh rebuild is a prototype implementation; the final modeling/animation production pipeline remains a decision after visual review.

## Verification

All 18 existing suites and the independent 3360-pose/10712832-triangle regression passed with zero reversed or degenerate faces. Final native review passed 24 paired turn states, 16 short/plain states, identical paused pixels, unchanged capture-source hashes, and 30 byte-identical green skull samples through held-tail growth. The final 720-frame 744x640 H.264 movie is 30 seconds at 24 fps with dimensions/duration/decoded proof verified; all 2160 retained source frames across three revisions pass ZIP/hash checks. Native process startup and running state were checked on macOS Godot4.6.3 Compatibility/M1Pro. CUA native app attachment timed out; click-based UI acceptance is not claimed. History build and the scoped factory gate passed: 115 generated pages, 3078 immutable files and 146 changed maintained file states verified, with unchanged prior snapshot bindings. Artistic approval, camera matching, playable steering/collisions and Web/phone validation remain open.

```sh
epsilon/tools/godot.sh --headless --path epsilon --editor --import --quit > /tmp/sinaps-charlie3d-import-v1.txt 2>&1
SINAPS_CHECK_REPORT_DIR=epsilon/art/previews/round-38-charlie-3d/engine-checks epsilon/tools/check_godot.sh > /tmp/sinaps-charlie3d-suite-v1.txt 2>&1
epsilon/tools/godot.sh --headless --path epsilon --script res://tests/test_charlie3d.gd > epsilon/art/previews/round-38-charlie-3d/geometry-final-v1.txt 2>&1
epsilon/tools/godot.sh --path epsilon --script res://tests/capture_charlie3d.gd --audio-driver Dummy -- --review --record --revision=final-v1 > epsilon/art/previews/round-38-charlie-3d/native-final-v1.txt 2>&1
SWIFT_MODULECACHE_PATH=/tmp/sinaps-charlie3d-swift-cache swift -module-cache-path /tmp/sinaps-charlie3d-swift-cache epsilon/tools/encode_coordination_video.swift /tmp/sinaps-charlie3d-final-v1 epsilon/art/previews/round-38-charlie-3d/turns-final-v1.mp4 24 > epsilon/art/previews/round-38-charlie-3d/encode-final-v1.txt 2>&1
python3 - <<'PY'
from pathlib import Path
import hashlib, json, zipfile
root=Path('epsilon/art/previews/round-38-charlie-3d')
reports=[]
for revision in ['styled-v3','styled-v4','final-v1']:
    source=Path('/tmp')/('sinaps-charlie3d-'+revision)
    output=root/('native-frames-'+revision+'.zip')
    frames=sorted(source.glob('frame-*.png'))
    if len(frames)!=720:
        raise SystemExit(f'{revision}: expected720frames, found{len(frames)}')
    with zipfile.ZipFile(output,'w',compression=zipfile.ZIP_DEFLATED,compresslevel=6) as archive:
        for path in frames:
            archive.write(path,path.name)
    with zipfile.ZipFile(output) as archive:
        assert archive.testzip() is None
        assert all(hashlib.sha256(archive.read(p.name)).digest()==hashlib.sha256(p.read_bytes()).digest() for p in frames)
    reports.append({'revision':revision,'frames':len(frames),'archive':output.name,'sha256':hashlib.sha256(output.read_bytes()).hexdigest(),'all_frame_hashes_verified':True})
(root/'native-frame-archives-v1.json').write_text(json.dumps(reports,indent=2)+'\n')
print('PASS 2160 native PNG frames archived and byte-verified across three revisions')
PY
epsilon/tools/godot.sh --path epsilon --resolution 1200x940 presentation/charlie3d/charlie_3d.tscn > epsilon/art/previews/round-38-charlie-3d/interactive-launch-v1.txt 2>&1
ps -axo pid,etime,args | rg 'Godot.*charlie3d/charlie_3d.tscn'
python3 history/tools/history.py build
python3 tools/factory.py verify --session charlie-3d-prototype-v1
```

## Videos

### turns-final-v1.mp4

<video controls preload="metadata" src="../assets/84/84f427def818a1b1296408519f9cc18bd6ba8d545d6aac0dd94705cf5589c3f9.mp4" poster="../assets/d1/d15fe48aa868c16873c15f36e34fc9ce697d040009987e00067bd15bba2dbd4c.png"></video>

[Open video](../assets/84/84f427def818a1b1296408519f9cc18bd6ba8d545d6aac0dd94705cf5589c3f9.mp4)

Live source: [versions/epsilon/art/previews/round-38-charlie-3d/turns-final-v1.mp4](../../versions/epsilon/art/previews/round-38-charlie-3d/turns-final-v1.mp4)

### turns-styled-v3.mp4

<video controls preload="metadata" src="../assets/c3/c3a088f4cac367a08c099a8414cb5d83e3b6264ce0308f201e438fe98996b06e.mp4" poster="../assets/6f/6fe4b051dce4f4d2d1ed1370e2ef6a83158f0beaec87077bf563c9f437228aae.png"></video>

[Open video](../assets/c3/c3a088f4cac367a08c099a8414cb5d83e3b6264ce0308f201e438fe98996b06e.mp4)

Live source: [versions/epsilon/art/previews/round-38-charlie-3d/turns-styled-v3.mp4](../../versions/epsilon/art/previews/round-38-charlie-3d/turns-styled-v3.mp4)

## Images and artwork

### growth-surface-final-v1.png

![growth-surface-final-v1.png](../assets/1c/1c96b7bafab187b6123621b8f9627d398afc11abac6a8dc87ff186ebd1f747eb.png)

Live source: [versions/epsilon/art/previews/round-38-charlie-3d/growth-surface-final-v1.png](../../versions/epsilon/art/previews/round-38-charlie-3d/growth-surface-final-v1.png) · [versions/epsilon/art/previews/round-38-charlie-3d/growth-surface-styled-v6-check.png](../../versions/epsilon/art/previews/round-38-charlie-3d/growth-surface-styled-v6-check.png)

### growth-surface-styled-v5-check.png

![growth-surface-styled-v5-check.png](../assets/cc/cc1f8844660e82dcf638f60b177c0bd05c51574adff91672d83c6135229a5227.png)

Live source: [versions/epsilon/art/previews/round-38-charlie-3d/growth-surface-styled-v5-check.png](../../versions/epsilon/art/previews/round-38-charlie-3d/growth-surface-styled-v5-check.png)

### route-0-frame-000-final-v1.png

![route-0-frame-000-final-v1.png](../assets/60/60524b4a1cf0a26618b022ee583f4a6d6f3aef1d1bbe96f955e1ada1484d11ca.png)

Live source: [versions/epsilon/art/previews/round-38-charlie-3d/route-0-frame-000-final-v1.png](../../versions/epsilon/art/previews/round-38-charlie-3d/route-0-frame-000-final-v1.png)

### route-0-frame-000-styled-v3.png

![route-0-frame-000-styled-v3.png](../assets/e9/e90e9ea9850f96b4aa053237a58a05d1cee6ed72d3872c5db436de6b183e70c0.png)

Live source: [versions/epsilon/art/previews/round-38-charlie-3d/route-0-frame-000-styled-v3.png](../../versions/epsilon/art/previews/round-38-charlie-3d/route-0-frame-000-styled-v3.png)

### route-0-frame-000-styled-v4.png

![route-0-frame-000-styled-v4.png](../assets/2a/2ab165b8f9cc808c9c77cf236ae7de69a5955734a1d17df16d98a952ae4a7a82.png)

Live source: [versions/epsilon/art/previews/round-38-charlie-3d/route-0-frame-000-styled-v4.png](../../versions/epsilon/art/previews/round-38-charlie-3d/route-0-frame-000-styled-v4.png)

### route-0-frame-060-final-v1.png

![route-0-frame-060-final-v1.png](../assets/45/45d57d94b61e30da80eae2056f343022ccfd44efa87987ea9a124127b5a547b5.png)

Live source: [versions/epsilon/art/previews/round-38-charlie-3d/route-0-frame-060-final-v1.png](../../versions/epsilon/art/previews/round-38-charlie-3d/route-0-frame-060-final-v1.png)

### route-0-frame-060-styled-v3.png

![route-0-frame-060-styled-v3.png](../assets/bc/bc8848c669c04c69ce8d194b34b8ae0742603ad1a6822021da1b8fbbefd581c1.png)

Live source: [versions/epsilon/art/previews/round-38-charlie-3d/route-0-frame-060-styled-v3.png](../../versions/epsilon/art/previews/round-38-charlie-3d/route-0-frame-060-styled-v3.png)

### route-0-frame-060-styled-v4.png

![route-0-frame-060-styled-v4.png](../assets/ad/ad68bb0f33badcce32095c051dfb6bfd19916ca8cd845d4931bba464169bb782.png)

Live source: [versions/epsilon/art/previews/round-38-charlie-3d/route-0-frame-060-styled-v4.png](../../versions/epsilon/art/previews/round-38-charlie-3d/route-0-frame-060-styled-v4.png)

### route-0-frame-120-final-v1.png

![route-0-frame-120-final-v1.png](../assets/ef/efb38c8b51bc707facdb1e9ad398305a171fe412b4b8e7275db26a25894329e7.png)

Live source: [versions/epsilon/art/previews/round-38-charlie-3d/route-0-frame-120-final-v1.png](../../versions/epsilon/art/previews/round-38-charlie-3d/route-0-frame-120-final-v1.png)

### route-0-frame-120-styled-v3.png

![route-0-frame-120-styled-v3.png](../assets/d4/d42beeaebda45c2b76f0333c94004bbcc6f1dd90f09340f66f61911dcb62732d.png)

Live source: [versions/epsilon/art/previews/round-38-charlie-3d/route-0-frame-120-styled-v3.png](../../versions/epsilon/art/previews/round-38-charlie-3d/route-0-frame-120-styled-v3.png)

### route-0-frame-120-styled-v4.png

![route-0-frame-120-styled-v4.png](../assets/b8/b802860a11c7d4943484b26cdce7b616a386e68a6b469e7010fd6abc95f2e73c.png)

Live source: [versions/epsilon/art/previews/round-38-charlie-3d/route-0-frame-120-styled-v4.png](../../versions/epsilon/art/previews/round-38-charlie-3d/route-0-frame-120-styled-v4.png)

### route-0-frame-180-final-v1.png

![route-0-frame-180-final-v1.png](../assets/08/087a9cc7b071d52de33a891cb61d3cbf3ea53898463792ffb1cf39b235ccbe26.png)

Live source: [versions/epsilon/art/previews/round-38-charlie-3d/route-0-frame-180-final-v1.png](../../versions/epsilon/art/previews/round-38-charlie-3d/route-0-frame-180-final-v1.png)

### route-0-frame-180-styled-v3.png

![route-0-frame-180-styled-v3.png](../assets/2d/2db33ca2beae1a20ab99bb02e8ba58815bfb00f6df6b701de98f8bee1751b979.png)

Live source: [versions/epsilon/art/previews/round-38-charlie-3d/route-0-frame-180-styled-v3.png](../../versions/epsilon/art/previews/round-38-charlie-3d/route-0-frame-180-styled-v3.png)

### route-0-frame-180-styled-v4.png

![route-0-frame-180-styled-v4.png](../assets/d3/d32b00a12c02d2c7b4577443fd64b94842ec1d45655af91d1a0c85f6e2d0c0a4.png)

Live source: [versions/epsilon/art/previews/round-38-charlie-3d/route-0-frame-180-styled-v4.png](../../versions/epsilon/art/previews/round-38-charlie-3d/route-0-frame-180-styled-v4.png)

### route-0-frame-239-final-v1.png

![route-0-frame-239-final-v1.png](../assets/21/21585343d3ced082284255b9c59ed58481063d6d4e2cb793ea1ffcaabea0eb93.png)

Live source: [versions/epsilon/art/previews/round-38-charlie-3d/route-0-frame-239-final-v1.png](../../versions/epsilon/art/previews/round-38-charlie-3d/route-0-frame-239-final-v1.png)

### route-0-frame-239-styled-v3.png

![route-0-frame-239-styled-v3.png](../assets/f6/f6ab3d867a2fb9c89f37bc53a3cbb3442fb8fcc6b78db9fd10672d75490bf69c.png)

Live source: [versions/epsilon/art/previews/round-38-charlie-3d/route-0-frame-239-styled-v3.png](../../versions/epsilon/art/previews/round-38-charlie-3d/route-0-frame-239-styled-v3.png)

### route-0-frame-239-styled-v4.png

![route-0-frame-239-styled-v4.png](../assets/a7/a772b12ce835875ece4f2f2b6cda66ba80d3eda860522d21b282a57755ffa8af.png)

Live source: [versions/epsilon/art/previews/round-38-charlie-3d/route-0-frame-239-styled-v4.png](../../versions/epsilon/art/previews/round-38-charlie-3d/route-0-frame-239-styled-v4.png)

### route-1-frame-000-final-v1.png

![route-1-frame-000-final-v1.png](../assets/c4/c48fc9e2289f3185b45964cc0eb00d34ba45994a73d28827b97bed4aebda0d49.png)

Live source: [versions/epsilon/art/previews/round-38-charlie-3d/route-1-frame-000-final-v1.png](../../versions/epsilon/art/previews/round-38-charlie-3d/route-1-frame-000-final-v1.png)

### route-1-frame-000-styled-v3.png

![route-1-frame-000-styled-v3.png](../assets/50/508839a9507dcec30fa5b46dc16bffff480535fc488aaee633f80d72ef9a9112.png)

Live source: [versions/epsilon/art/previews/round-38-charlie-3d/route-1-frame-000-styled-v3.png](../../versions/epsilon/art/previews/round-38-charlie-3d/route-1-frame-000-styled-v3.png)

### route-1-frame-000-styled-v4.png

![route-1-frame-000-styled-v4.png](../assets/ac/ac71797e9f0ee35f8fa54385c05605e29c21c9a82dc061d9efd5f3e2408b8d9e.png)

Live source: [versions/epsilon/art/previews/round-38-charlie-3d/route-1-frame-000-styled-v4.png](../../versions/epsilon/art/previews/round-38-charlie-3d/route-1-frame-000-styled-v4.png)

### route-1-frame-060-final-v1.png

![route-1-frame-060-final-v1.png](../assets/3f/3fcbf46380c4d6a5a03ca275a87213f04317455b96c408b9e123cc14f64e8f57.png)

Live source: [versions/epsilon/art/previews/round-38-charlie-3d/route-1-frame-060-final-v1.png](../../versions/epsilon/art/previews/round-38-charlie-3d/route-1-frame-060-final-v1.png)

### route-1-frame-060-styled-v3.png

![route-1-frame-060-styled-v3.png](../assets/f3/f3c29bf858f4d38f6a4da590457e526dd74a4a574dab57eab85b89fef2bed7c9.png)

Live source: [versions/epsilon/art/previews/round-38-charlie-3d/route-1-frame-060-styled-v3.png](../../versions/epsilon/art/previews/round-38-charlie-3d/route-1-frame-060-styled-v3.png)

### route-1-frame-060-styled-v4.png

![route-1-frame-060-styled-v4.png](../assets/bb/bbd8bb3f1ffeef0663d28828e98a99e2f461a265ea297bab6bd3a6811f215079.png)

Live source: [versions/epsilon/art/previews/round-38-charlie-3d/route-1-frame-060-styled-v4.png](../../versions/epsilon/art/previews/round-38-charlie-3d/route-1-frame-060-styled-v4.png)

### route-1-frame-120-final-v1.png

![route-1-frame-120-final-v1.png](../assets/a4/a469ca799132f7de8633fbcec5c60f24f4d570cc014d475b5fc81cd1f2442a3f.png)

Live source: [versions/epsilon/art/previews/round-38-charlie-3d/route-1-frame-120-final-v1.png](../../versions/epsilon/art/previews/round-38-charlie-3d/route-1-frame-120-final-v1.png)

### route-1-frame-120-styled-v3.png

![route-1-frame-120-styled-v3.png](../assets/2a/2a1701e5042e56f6e075b350429cfb6119206ebf5c100b80f1ab3001c10c8b74.png)

Live source: [versions/epsilon/art/previews/round-38-charlie-3d/route-1-frame-120-styled-v3.png](../../versions/epsilon/art/previews/round-38-charlie-3d/route-1-frame-120-styled-v3.png)

### route-1-frame-120-styled-v4.png

![route-1-frame-120-styled-v4.png](../assets/1e/1e699ca57314e4ddc39ff09420637ab1dd6ecaf36f53bd5d4422c43219c5d6e8.png)

Live source: [versions/epsilon/art/previews/round-38-charlie-3d/route-1-frame-120-styled-v4.png](../../versions/epsilon/art/previews/round-38-charlie-3d/route-1-frame-120-styled-v4.png)

### route-1-frame-180-final-v1.png

![route-1-frame-180-final-v1.png](../assets/2a/2aa93649232682da21ac74c6684f913e6c8b641a02bba6fa2fb49ae203391807.png)

Live source: [versions/epsilon/art/previews/round-38-charlie-3d/route-1-frame-180-final-v1.png](../../versions/epsilon/art/previews/round-38-charlie-3d/route-1-frame-180-final-v1.png)

### route-1-frame-180-styled-v3.png

![route-1-frame-180-styled-v3.png](../assets/f8/f8d1dabdb9fe0d032ba791f4aadfb9022291b80de7a1b52ea19f0c85c0f4b958.png)

Live source: [versions/epsilon/art/previews/round-38-charlie-3d/route-1-frame-180-styled-v3.png](../../versions/epsilon/art/previews/round-38-charlie-3d/route-1-frame-180-styled-v3.png)

### route-1-frame-180-styled-v4.png

![route-1-frame-180-styled-v4.png](../assets/63/6394bb13e5340fad7f542d6cbaeff301f96586c8d8c0d860eb30800f04eb318d.png)

Live source: [versions/epsilon/art/previews/round-38-charlie-3d/route-1-frame-180-styled-v4.png](../../versions/epsilon/art/previews/round-38-charlie-3d/route-1-frame-180-styled-v4.png)

### route-1-frame-239-final-v1.png

![route-1-frame-239-final-v1.png](../assets/7c/7c2566d15f6d3dec5d570083046ff2dc63e14a811ae44cede4a25805877cffa3.png)

Live source: [versions/epsilon/art/previews/round-38-charlie-3d/route-1-frame-239-final-v1.png](../../versions/epsilon/art/previews/round-38-charlie-3d/route-1-frame-239-final-v1.png)

### route-1-frame-239-styled-v3.png

![route-1-frame-239-styled-v3.png](../assets/52/521d77169150e88ddd910a174f829b13316e79055581f82e31a81edf5c42e2a8.png)

Live source: [versions/epsilon/art/previews/round-38-charlie-3d/route-1-frame-239-styled-v3.png](../../versions/epsilon/art/previews/round-38-charlie-3d/route-1-frame-239-styled-v3.png)

### route-1-frame-239-styled-v4.png

![route-1-frame-239-styled-v4.png](../assets/31/3153dd86ab16735877ebae587c1d9e37dfebc693c9ee1df8f4c75f3f4cdeef42.png)

Live source: [versions/epsilon/art/previews/round-38-charlie-3d/route-1-frame-239-styled-v4.png](../../versions/epsilon/art/previews/round-38-charlie-3d/route-1-frame-239-styled-v4.png)

### route-2-frame-000-final-v1.png

![route-2-frame-000-final-v1.png](../assets/cd/cd0d4b25dbd8185417cad21be3203eeaa09b4b5d06e8c7dcb34ddb3095fc9884.png)

Live source: [versions/epsilon/art/previews/round-38-charlie-3d/route-2-frame-000-final-v1.png](../../versions/epsilon/art/previews/round-38-charlie-3d/route-2-frame-000-final-v1.png)

### route-2-frame-000-styled-v3.png

![route-2-frame-000-styled-v3.png](../assets/f8/f84e467d7254f5a3c81b5ccdcef082f16b5b9b7ec668ddf32d01ec012dfd6b2f.png)

Live source: [versions/epsilon/art/previews/round-38-charlie-3d/route-2-frame-000-styled-v3.png](../../versions/epsilon/art/previews/round-38-charlie-3d/route-2-frame-000-styled-v3.png)

### route-2-frame-000-styled-v4.png

![route-2-frame-000-styled-v4.png](../assets/c5/c50461dfd6a2083260578b213e4a2ab57d5abc9920b01842994519229c74ff37.png)

Live source: [versions/epsilon/art/previews/round-38-charlie-3d/route-2-frame-000-styled-v4.png](../../versions/epsilon/art/previews/round-38-charlie-3d/route-2-frame-000-styled-v4.png)

### route-2-frame-060-final-v1.png

![route-2-frame-060-final-v1.png](../assets/13/13fcda5147a8d8aed974623e1edb634d0253b421eae87381833ae49a8d3b4a42.png)

Live source: [versions/epsilon/art/previews/round-38-charlie-3d/route-2-frame-060-final-v1.png](../../versions/epsilon/art/previews/round-38-charlie-3d/route-2-frame-060-final-v1.png)

### route-2-frame-060-styled-v3.png

![route-2-frame-060-styled-v3.png](../assets/68/6874bb3aec1426634988ef48b876ad16eacd1d7473e82ab481b626a4899ac382.png)

Live source: [versions/epsilon/art/previews/round-38-charlie-3d/route-2-frame-060-styled-v3.png](../../versions/epsilon/art/previews/round-38-charlie-3d/route-2-frame-060-styled-v3.png)

### route-2-frame-060-styled-v4.png

![route-2-frame-060-styled-v4.png](../assets/4a/4a1a8eb181f6a1e00a739945d2f45735c76ce961538194cad4cb0e3c6fa986ea.png)

Live source: [versions/epsilon/art/previews/round-38-charlie-3d/route-2-frame-060-styled-v4.png](../../versions/epsilon/art/previews/round-38-charlie-3d/route-2-frame-060-styled-v4.png)

### route-2-frame-120-final-v1.png

![route-2-frame-120-final-v1.png](../assets/fb/fbf2ba71d3664b747bdad3f5786866f529e0949fe8e98bc9cd7ebe151ca7ae70.png)

Live source: [versions/epsilon/art/previews/round-38-charlie-3d/route-2-frame-120-final-v1.png](../../versions/epsilon/art/previews/round-38-charlie-3d/route-2-frame-120-final-v1.png)

### route-2-frame-120-styled-v3.png

![route-2-frame-120-styled-v3.png](../assets/b3/b32ee3b8379e2d926536ac29614281904fdbc4f2fef642d1571696b4b549fa75.png)

Live source: [versions/epsilon/art/previews/round-38-charlie-3d/route-2-frame-120-styled-v3.png](../../versions/epsilon/art/previews/round-38-charlie-3d/route-2-frame-120-styled-v3.png)

### route-2-frame-120-styled-v4.png

![route-2-frame-120-styled-v4.png](../assets/95/95d63bd53fb989ccebfd11c00934bbf61f913885f5f9731f7646facabb70c3a5.png)

Live source: [versions/epsilon/art/previews/round-38-charlie-3d/route-2-frame-120-styled-v4.png](../../versions/epsilon/art/previews/round-38-charlie-3d/route-2-frame-120-styled-v4.png)

### route-2-frame-180-final-v1.png

![route-2-frame-180-final-v1.png](../assets/04/045f4d9b4ddc123d2457af1472384478f4739bb07f16155a4440d203fd76e0e9.png)

Live source: [versions/epsilon/art/previews/round-38-charlie-3d/route-2-frame-180-final-v1.png](../../versions/epsilon/art/previews/round-38-charlie-3d/route-2-frame-180-final-v1.png)

### route-2-frame-180-styled-v3.png

![route-2-frame-180-styled-v3.png](../assets/a8/a8fb5c6c9fe4f30d610cb02a05d99ac42b8175aad4d62f08a64c3b242274dd82.png)

Live source: [versions/epsilon/art/previews/round-38-charlie-3d/route-2-frame-180-styled-v3.png](../../versions/epsilon/art/previews/round-38-charlie-3d/route-2-frame-180-styled-v3.png)

### route-2-frame-180-styled-v4.png

![route-2-frame-180-styled-v4.png](../assets/2c/2c9b06fd35832bec98e5dd7c7c67c3e067f074d1eb5a070a07c1016c851e5b36.png)

Live source: [versions/epsilon/art/previews/round-38-charlie-3d/route-2-frame-180-styled-v4.png](../../versions/epsilon/art/previews/round-38-charlie-3d/route-2-frame-180-styled-v4.png)

### route-2-frame-239-final-v1.png

![route-2-frame-239-final-v1.png](../assets/41/41e14889d0b5c7c7e560c7520edfbcfef19bd527b40fe5998d581f73e0d09760.png)

Live source: [versions/epsilon/art/previews/round-38-charlie-3d/route-2-frame-239-final-v1.png](../../versions/epsilon/art/previews/round-38-charlie-3d/route-2-frame-239-final-v1.png)

### route-2-frame-239-styled-v3.png

![route-2-frame-239-styled-v3.png](../assets/bb/bb9ae45b6aa7f1ad3cc9cb285d30ef946f88cd3ae6d48473dffa404415516eb5.png)

Live source: [versions/epsilon/art/previews/round-38-charlie-3d/route-2-frame-239-styled-v3.png](../../versions/epsilon/art/previews/round-38-charlie-3d/route-2-frame-239-styled-v3.png)

### route-2-frame-239-styled-v4.png

![route-2-frame-239-styled-v4.png](../assets/e3/e3225e20255484ff77a41606e6a23532a6cf6d4ebb4139778a29623b1c13b611.png)

Live source: [versions/epsilon/art/previews/round-38-charlie-3d/route-2-frame-239-styled-v4.png](../../versions/epsilon/art/previews/round-38-charlie-3d/route-2-frame-239-styled-v4.png)

### shorts-final-v1.png

![shorts-final-v1.png](../assets/8a/8ac0c7786d4b87d07ef0fe21b013be86176292037dd1505edddcf66c8fedc9c3.png)

Live source: [versions/epsilon/art/previews/round-38-charlie-3d/shorts-final-v1.png](../../versions/epsilon/art/previews/round-38-charlie-3d/shorts-final-v1.png) · [versions/epsilon/art/previews/round-38-charlie-3d/shorts-styled-v6-check.png](../../versions/epsilon/art/previews/round-38-charlie-3d/shorts-styled-v6-check.png)

### shorts-styled-v2.png

![shorts-styled-v2.png](../assets/d7/d72c8e368a62f50a650d93ec4b13195b7c80c254b1cde8b470047af6d67d04f7.png)

Live source: [versions/epsilon/art/previews/round-38-charlie-3d/shorts-styled-v2.png](../../versions/epsilon/art/previews/round-38-charlie-3d/shorts-styled-v2.png)

### shorts-styled-v3.png

![shorts-styled-v3.png](../assets/c2/c21b1c764cb717f467ce31c45f352a17d9be20b04d308b6f720ee1c7a0464ca9.png)

Live source: [versions/epsilon/art/previews/round-38-charlie-3d/shorts-styled-v3.png](../../versions/epsilon/art/previews/round-38-charlie-3d/shorts-styled-v3.png)

### shorts-styled-v4.png

![shorts-styled-v4.png](../assets/15/15322cb8c98c78e180dd7562f0ef4cfe0c95477f369c251ea1c6606bdf37aee6.png)

Live source: [versions/epsilon/art/previews/round-38-charlie-3d/shorts-styled-v4.png](../../versions/epsilon/art/previews/round-38-charlie-3d/shorts-styled-v4.png) · [versions/epsilon/art/previews/round-38-charlie-3d/shorts-styled-v5-check.png](../../versions/epsilon/art/previews/round-38-charlie-3d/shorts-styled-v5-check.png)

### turn-blockout-v1.png

![turn-blockout-v1.png](../assets/1d/1d030015ce9c39b684798bc1ecaeddf32fc2263c23674ad2bcb4f44d74b1e2a4.png)

Live source: [versions/epsilon/art/previews/round-38-charlie-3d/turn-blockout-v1.png](../../versions/epsilon/art/previews/round-38-charlie-3d/turn-blockout-v1.png)

### turn-blockout-v2.png

![turn-blockout-v2.png](../assets/3f/3f2424cc3483b31946c763b49767dac53327349ed45ce3ec646ce31854746e87.png)

Live source: [versions/epsilon/art/previews/round-38-charlie-3d/turn-blockout-v2.png](../../versions/epsilon/art/previews/round-38-charlie-3d/turn-blockout-v2.png)

### turn-final-v1.png

![turn-final-v1.png](../assets/a6/a630e903c9bc938ea563ef282d916f189659efaf8ae7dc6af554481ef85878cc.png)

Live source: [versions/epsilon/art/previews/round-38-charlie-3d/turn-final-v1.png](../../versions/epsilon/art/previews/round-38-charlie-3d/turn-final-v1.png) · [versions/epsilon/art/previews/round-38-charlie-3d/turn-styled-v6-check.png](../../versions/epsilon/art/previews/round-38-charlie-3d/turn-styled-v6-check.png)

### turn-styled-v1.png

![turn-styled-v1.png](../assets/0a/0a860b9dec876dfa48d62b6f364b5333a861f76e0a2925e6296842e63738a965.png)

Live source: [versions/epsilon/art/previews/round-38-charlie-3d/turn-styled-v1.png](../../versions/epsilon/art/previews/round-38-charlie-3d/turn-styled-v1.png)

### turn-styled-v2.png

![turn-styled-v2.png](../assets/26/26230c1e83cba45ca629c58b98aaa866d7244885218f3de5b9a5ec547ba79c9f.png)

Live source: [versions/epsilon/art/previews/round-38-charlie-3d/turn-styled-v2.png](../../versions/epsilon/art/previews/round-38-charlie-3d/turn-styled-v2.png)

### turn-styled-v3.png

![turn-styled-v3.png](../assets/54/54de72721689f508e5a6f69ad46970a28c510085b6ab7ae0fdd0f7c7010c1727.png)

Live source: [versions/epsilon/art/previews/round-38-charlie-3d/turn-styled-v3.png](../../versions/epsilon/art/previews/round-38-charlie-3d/turn-styled-v3.png)

### turn-styled-v4.png

![turn-styled-v4.png](../assets/e9/e9ab2e2f395867e495142e35d8418c66ad31f7e6b02a86a49096ae5e1ff390a9.png)

Live source: [versions/epsilon/art/previews/round-38-charlie-3d/turn-styled-v4.png](../../versions/epsilon/art/previews/round-38-charlie-3d/turn-styled-v4.png) · [versions/epsilon/art/previews/round-38-charlie-3d/turn-styled-v5-check.png](../../versions/epsilon/art/previews/round-38-charlie-3d/turn-styled-v5-check.png)

### turns-final-v1.png

![turns-final-v1.png](../assets/8d/8ddced1615d45d2d72d0249bf8b99ce850a6db47b3af7c70fb790e084f34dc11.png)

Live source: [versions/epsilon/art/previews/round-38-charlie-3d/turns-final-v1.png](../../versions/epsilon/art/previews/round-38-charlie-3d/turns-final-v1.png) · [versions/epsilon/art/previews/round-38-charlie-3d/turns-styled-v6-check.png](../../versions/epsilon/art/previews/round-38-charlie-3d/turns-styled-v6-check.png)

### turns-final-v1.proof.png

![turns-final-v1.proof.png](../assets/d1/d15fe48aa868c16873c15f36e34fc9ce697d040009987e00067bd15bba2dbd4c.png)

Live source: [versions/epsilon/art/previews/round-38-charlie-3d/turns-final-v1.proof.png](../../versions/epsilon/art/previews/round-38-charlie-3d/turns-final-v1.proof.png)

### turns-styled-v2.png

![turns-styled-v2.png](../assets/e4/e4c4452141140dcfd07248b3a7f0118ee62c357483a6ccac94c52d8297cfd269.png)

Live source: [versions/epsilon/art/previews/round-38-charlie-3d/turns-styled-v2.png](../../versions/epsilon/art/previews/round-38-charlie-3d/turns-styled-v2.png)

### turns-styled-v3.png

![turns-styled-v3.png](../assets/0d/0dece09ef488b7af63263e1ff958e544c0404dc3576f768846ae5b1f5a8be733.png)

Live source: [versions/epsilon/art/previews/round-38-charlie-3d/turns-styled-v3.png](../../versions/epsilon/art/previews/round-38-charlie-3d/turns-styled-v3.png)

### turns-styled-v3.proof.png

![turns-styled-v3.proof.png](../assets/6f/6fe4b051dce4f4d2d1ed1370e2ef6a83158f0beaec87077bf563c9f437228aae.png)

Live source: [versions/epsilon/art/previews/round-38-charlie-3d/turns-styled-v3.proof.png](../../versions/epsilon/art/previews/round-38-charlie-3d/turns-styled-v3.proof.png)

### turns-styled-v4.png

![turns-styled-v4.png](../assets/ea/ead04e6bfaf7cdd72aaa66924f1031ef820c93f29a63219ac9b33e6603a93a9c.png)

Live source: [versions/epsilon/art/previews/round-38-charlie-3d/turns-styled-v4.png](../../versions/epsilon/art/previews/round-38-charlie-3d/turns-styled-v4.png) · [versions/epsilon/art/previews/round-38-charlie-3d/turns-styled-v5-check.png](../../versions/epsilon/art/previews/round-38-charlie-3d/turns-styled-v5-check.png)

### workshop-blockout-v1.png

![workshop-blockout-v1.png](../assets/92/92e19abe12d1e1dc96b925aa121a1b4b44ce6abe34b55ec4ed37c7e4e2a885e1.png)

Live source: [versions/epsilon/art/previews/round-38-charlie-3d/workshop-blockout-v1.png](../../versions/epsilon/art/previews/round-38-charlie-3d/workshop-blockout-v1.png)

### workshop-blockout-v2.png

![workshop-blockout-v2.png](../assets/12/12bb230ee632d496891d58152f8743ae93cc10ae8f51c177bafc4566f14c1328.png)

Live source: [versions/epsilon/art/previews/round-38-charlie-3d/workshop-blockout-v2.png](../../versions/epsilon/art/previews/round-38-charlie-3d/workshop-blockout-v2.png)

### workshop-final-v1.png

![workshop-final-v1.png](../assets/50/507c956f24ce25d17573664f2ed2740534f2b87377f18ad1df2705ca2254485a.png)

Live source: [versions/epsilon/art/previews/round-38-charlie-3d/workshop-final-v1.png](../../versions/epsilon/art/previews/round-38-charlie-3d/workshop-final-v1.png) · [versions/epsilon/art/previews/round-38-charlie-3d/workshop-styled-v6-check.png](../../versions/epsilon/art/previews/round-38-charlie-3d/workshop-styled-v6-check.png)

### workshop-styled-v1.png

![workshop-styled-v1.png](../assets/dd/dd1fac61d5562f6c9a7fdf566527fd82ac032ee47489783771c4690a574a9b57.png)

Live source: [versions/epsilon/art/previews/round-38-charlie-3d/workshop-styled-v1.png](../../versions/epsilon/art/previews/round-38-charlie-3d/workshop-styled-v1.png)

### workshop-styled-v2.png

![workshop-styled-v2.png](../assets/c8/c8f79a24f9d8922c67964cc17dbbb5736856d391d82572cb65e779b77667f13d.png)

Live source: [versions/epsilon/art/previews/round-38-charlie-3d/workshop-styled-v2.png](../../versions/epsilon/art/previews/round-38-charlie-3d/workshop-styled-v2.png)

### workshop-styled-v3.png

![workshop-styled-v3.png](../assets/7e/7e27d5dfc6ef280b10bbc84ba8173c156e1d5bb06467ba39bcc7aaa00dd5ac73.png)

Live source: [versions/epsilon/art/previews/round-38-charlie-3d/workshop-styled-v3.png](../../versions/epsilon/art/previews/round-38-charlie-3d/workshop-styled-v3.png)

### workshop-styled-v4.png

![workshop-styled-v4.png](../assets/35/358021e61963a1d95f4977c3ec82fafa49444e90f2007653366b4bd20a5f4810.png)

Live source: [versions/epsilon/art/previews/round-38-charlie-3d/workshop-styled-v4.png](../../versions/epsilon/art/previews/round-38-charlie-3d/workshop-styled-v4.png)

### workshop-styled-v5-check.png

![workshop-styled-v5-check.png](../assets/bd/bd51bedda99155b7eeca94c5997f868f750c2bc47631034f7e3581d693251739.png)

Live source: [versions/epsilon/art/previews/round-38-charlie-3d/workshop-styled-v5-check.png](../../versions/epsilon/art/previews/round-38-charlie-3d/workshop-styled-v5-check.png)

## Sources, prompts and reports

- [0003-charlie-3d-prototype.md](../assets/6c/6ceaf05879ad61de60a493ab72f4528c844d95914881a11f28f9120aa66889ad.md.txt) — [docs/decisions/0003-charlie-3d-prototype.md](../../docs/decisions/0003-charlie-3d-prototype.md)
- [COORDINATION.md](../assets/5b/5b6bb9247552b1ede279f31ad4d61710918203ea98c98ceca193af01ab1776ca.md.txt) — [versions/epsilon/COORDINATION.md](../../versions/epsilon/COORDINATION.md)
- [PLAN.md](../assets/5a/5a02a65b8350cc929627dc0dba639d880351451e3598374695c6b45baccb90d8.md.txt) — [versions/epsilon/PLAN.md](../../versions/epsilon/PLAN.md)
- [PRODUCTION.md](../assets/39/395a751b3e3722f7270729801c30d3f2580a8393291fb7da5e1e5e8721de1d5d.md.txt) — [versions/epsilon/PRODUCTION.md](../../versions/epsilon/PRODUCTION.md)
- [README.md](../assets/1e/1e2e8c1b87630b22a2bb78c999990a4e9d2f35378dec8f4398e6b87e9d23c86c.md.txt) — [versions/epsilon/README.md](../../versions/epsilon/README.md)
- [STACK.md](../assets/1b/1b296e826e8eca3945f3f63f840e0b56eea3ab780099ffea057ab6854e8a4011.md.txt) — [versions/epsilon/STACK.md](../../versions/epsilon/STACK.md)
- [README.md](../assets/90/90500b77066cc502fef42b19d4bc5d53627a76e85e05be3601f6b9de6a8feb67.md.txt) — [versions/epsilon/art/previews/round-38-charlie-3d/README.md](../../versions/epsilon/art/previews/round-38-charlie-3d/README.md)
- [capture-blockout-v1.json](../assets/64/64419e3b23dda215597afc41c96dbec4883c1b63e41836b4ae0243804f208054.json) — [versions/epsilon/art/previews/round-38-charlie-3d/capture-blockout-v1.json](../../versions/epsilon/art/previews/round-38-charlie-3d/capture-blockout-v1.json)
- [capture-blockout-v1.txt](../assets/6d/6dd89341e92207f9141d46ba11f1fa3969c21919b532fca026e57f082e9b7e69.txt) — [versions/epsilon/art/previews/round-38-charlie-3d/capture-blockout-v1.txt](../../versions/epsilon/art/previews/round-38-charlie-3d/capture-blockout-v1.txt)
- [capture-blockout-v2.json](../assets/62/6289b26fdf478f66e7869db0808d170725f5f73bdad47e5a7170df640bfb7b6f.json) — [versions/epsilon/art/previews/round-38-charlie-3d/capture-blockout-v2.json](../../versions/epsilon/art/previews/round-38-charlie-3d/capture-blockout-v2.json) · [versions/epsilon/art/previews/round-38-charlie-3d/capture-styled-v1.json](../../versions/epsilon/art/previews/round-38-charlie-3d/capture-styled-v1.json)
- [capture-blockout-v2.txt](../assets/5e/5e086f6942eb3a52bfa874ff15cf361648734949a8867dead52445d80037ef6f.txt) — [versions/epsilon/art/previews/round-38-charlie-3d/capture-blockout-v2.txt](../../versions/epsilon/art/previews/round-38-charlie-3d/capture-blockout-v2.txt)
- [capture-styled-v1.txt](../assets/35/35c98472adf365cc6a312e34849ee45ce1fdb42bf92c8cb52d81b4ddc38eb045.txt) — [versions/epsilon/art/previews/round-38-charlie-3d/capture-styled-v1.txt](../../versions/epsilon/art/previews/round-38-charlie-3d/capture-styled-v1.txt)
- [capture-styled-v2.txt](../assets/b7/b75a919524d1e0b31e2217cb45eeeee996a703d972e2e6fa511fd41f47bc1704.txt) — [versions/epsilon/art/previews/round-38-charlie-3d/capture-styled-v2.txt](../../versions/epsilon/art/previews/round-38-charlie-3d/capture-styled-v2.txt)
- [capture-styled-v3.txt](../assets/ab/abc4975def5586fcbf6f2009e27f2bd5cc06eb6bc2b86191f744bb27b5311575.txt) — [versions/epsilon/art/previews/round-38-charlie-3d/capture-styled-v3.txt](../../versions/epsilon/art/previews/round-38-charlie-3d/capture-styled-v3.txt)
- [capture-styled-v4.txt](../assets/59/59eff83e1b8ff1adfb9982e919f34f6fc49df97c7f8078b9fd4bdb8c077fba7f.txt) — [versions/epsilon/art/previews/round-38-charlie-3d/capture-styled-v4.txt](../../versions/epsilon/art/previews/round-38-charlie-3d/capture-styled-v4.txt)
- [capture-styled-v5-check.txt](../assets/92/92401909c033807156d4f4429027f6459afa113e7c6dfc0463449826b8e3ec7e.txt) — [versions/epsilon/art/previews/round-38-charlie-3d/capture-styled-v5-check.txt](../../versions/epsilon/art/previews/round-38-charlie-3d/capture-styled-v5-check.txt)
- [capture-styled-v6-check.txt](../assets/62/6248792299b6e1b39564b7e1a25e93e06f895b3adc19d492cd63a1bd4ed1dac1.txt) — [versions/epsilon/art/previews/round-38-charlie-3d/capture-styled-v6-check.txt](../../versions/epsilon/art/previews/round-38-charlie-3d/capture-styled-v6-check.txt)
- [encode-final-v1.txt](../assets/07/07aa2febe7b493e4dc8b80eeb283fd173b0ccedab4d0bd31d0a099b83d88fc11.txt) — [versions/epsilon/art/previews/round-38-charlie-3d/encode-final-v1.txt](../../versions/epsilon/art/previews/round-38-charlie-3d/encode-final-v1.txt)
- [encode-v3.txt](../assets/b3/b300bd431d54968d2f10ad7742c946c5ff354abe3e7eee88aa887061ea32dd78.txt) — [versions/epsilon/art/previews/round-38-charlie-3d/encode-v3.txt](../../versions/epsilon/art/previews/round-38-charlie-3d/encode-v3.txt)
- [test_arena_motion_path.txt](../assets/5a/5a7dfdde2fac5cfd17ab682bbd7ba9f3bccb44a16b5c5c529afb1b55d9ec4fc9.txt) — [versions/epsilon/art/previews/round-38-charlie-3d/engine-checks/test_arena_motion_path.txt](../../versions/epsilon/art/previews/round-38-charlie-3d/engine-checks/test_arena_motion_path.txt)
- [test_arena_motion_review.txt](../assets/13/13078c827610d25922af2b5fdd43903ade41790838a574ade44092bbb5fef355.txt) — [versions/epsilon/art/previews/round-38-charlie-3d/engine-checks/test_arena_motion_review.txt](../../versions/epsilon/art/previews/round-38-charlie-3d/engine-checks/test_arena_motion_review.txt)
- [test_arena_review.txt](../assets/18/1835cfdd0341fc3c9bf411b73460b036249129acc6c5d2796f3b3cff41c45af4.txt) — [versions/epsilon/art/previews/round-38-charlie-3d/engine-checks/test_arena_review.txt](../../versions/epsilon/art/previews/round-38-charlie-3d/engine-checks/test_arena_review.txt)
- [test_arena_review_v2.txt](../assets/6f/6f6354e41eb28c99cc3070ad25fe54101e373b204c37d7ea796ce420b9e4a843.txt) — [versions/epsilon/art/previews/round-38-charlie-3d/engine-checks/test_arena_review_v2.txt](../../versions/epsilon/art/previews/round-38-charlie-3d/engine-checks/test_arena_review_v2.txt)
- [test_arena_review_v3.txt](../assets/cf/cf09d4e3245f8ad93fa69ee9ab8e9292b65beadf97fe6b410eb36d2041a64c7b.txt) — [versions/epsilon/art/previews/round-38-charlie-3d/engine-checks/test_arena_review_v3.txt](../../versions/epsilon/art/previews/round-38-charlie-3d/engine-checks/test_arena_review_v3.txt)
- [test_arena_review_v4.txt](../assets/ea/ea2457b149bf393c0b7f39ef08a486b8034ee216b60710e91ea39640499c871d.txt) — [versions/epsilon/art/previews/round-38-charlie-3d/engine-checks/test_arena_review_v4.txt](../../versions/epsilon/art/previews/round-38-charlie-3d/engine-checks/test_arena_review_v4.txt)
- [test_coordinated_head.txt](../assets/aa/aa695adc3c88258446955075f40a5392a82d4d57d1f0fc2283436a5106830140.txt) — [versions/epsilon/art/previews/round-38-charlie-3d/engine-checks/test_coordinated_head.txt](../../versions/epsilon/art/previews/round-38-charlie-3d/engine-checks/test_coordinated_head.txt)
- [test_coordination.txt](../assets/55/555e00b30762c4df3fca8bddc59516c2793f5894dc8748ed9c764c570bb56150.txt) — [versions/epsilon/art/previews/round-38-charlie-3d/engine-checks/test_coordination.txt](../../versions/epsilon/art/previews/round-38-charlie-3d/engine-checks/test_coordination.txt)
- [test_directional_review.txt](../assets/c4/c4fa3e0fe27613ef6d2d93d4fd833e5837a684b389c935733a20a00b54de6878.txt) — [versions/epsilon/art/previews/round-38-charlie-3d/engine-checks/test_directional_review.txt](../../versions/epsilon/art/previews/round-38-charlie-3d/engine-checks/test_directional_review.txt)
- [test_food_library.txt](../assets/2f/2f39d4101cf049fbc287efa034c2977d4f73a8deaa261d1c9e65f5066c851bbc.txt) — [versions/epsilon/art/previews/round-38-charlie-3d/engine-checks/test_food_library.txt](../../versions/epsilon/art/previews/round-38-charlie-3d/engine-checks/test_food_library.txt)
- [test_neck_shoulder.txt](../assets/ab/abf6618f046eefe4bb0f42f6bdaa7104ed894dfcd879ed4aaaa5dfb864f9af91.txt) — [versions/epsilon/art/previews/round-38-charlie-3d/engine-checks/test_neck_shoulder.txt](../../versions/epsilon/art/previews/round-38-charlie-3d/engine-checks/test_neck_shoulder.txt)
- [test_reference_scene.txt](../assets/09/09dfef70726ecff2aa563a1b05d663f032012fc50dba072c65ec93d60ec3f222.txt) — [versions/epsilon/art/previews/round-38-charlie-3d/engine-checks/test_reference_scene.txt](../../versions/epsilon/art/previews/round-38-charlie-3d/engine-checks/test_reference_scene.txt)
- [test_snake_approved_head.txt](../assets/5f/5f3f652634d08898824caf3270fb7201e261beb25d6ff7dbd20e4e4bc0b3c20e.txt) — [versions/epsilon/art/previews/round-38-charlie-3d/engine-checks/test_snake_approved_head.txt](../../versions/epsilon/art/previews/round-38-charlie-3d/engine-checks/test_snake_approved_head.txt)
- [test_snake_motion_path.txt](../assets/ba/ba48e1ad938a6b97cf31402f17409be79adf1bf84d77e9a38844318fcdc5ca79.txt) — [versions/epsilon/art/previews/round-38-charlie-3d/engine-checks/test_snake_motion_path.txt](../../versions/epsilon/art/previews/round-38-charlie-3d/engine-checks/test_snake_motion_path.txt)
- [test_snake_rig.txt](../assets/b0/b0463c48ebebcef373fb68d817dcdca1ceef14541d9d9b141af197d844e9297e.txt) — [versions/epsilon/art/previews/round-38-charlie-3d/engine-checks/test_snake_rig.txt](../../versions/epsilon/art/previews/round-38-charlie-3d/engine-checks/test_snake_rig.txt)
- [test_snake_skin_cloth.txt](../assets/ae/ae076643c810b884046485b7f5ca4cd934ebfb1818f99b57b66eda6a11963246.txt) — [versions/epsilon/art/previews/round-38-charlie-3d/engine-checks/test_snake_skin_cloth.txt](../../versions/epsilon/art/previews/round-38-charlie-3d/engine-checks/test_snake_skin_cloth.txt)
- [test_sprite_lab.txt](../assets/66/66e56abfd795149ccadeda06b67a5c5dee734c439d31840fcda137d65e9abc42.txt) — [versions/epsilon/art/previews/round-38-charlie-3d/engine-checks/test_sprite_lab.txt](../../versions/epsilon/art/previews/round-38-charlie-3d/engine-checks/test_sprite_lab.txt)
- [test_web_review.txt](../assets/cd/cdedd82a537a9aa95b2107b9cbc14c583c544f47331bae7aeebc30e45dfb89bc.txt) — [versions/epsilon/art/previews/round-38-charlie-3d/engine-checks/test_web_review.txt](../../versions/epsilon/art/previews/round-38-charlie-3d/engine-checks/test_web_review.txt)
- [geometry-final-v1.txt](../assets/35/353cd11fc7dc51695994e76399d7c20b88ae09a11d87f93b46c944ca510d5a53.txt) — [versions/epsilon/art/previews/round-38-charlie-3d/geometry-final-v1.txt](../../versions/epsilon/art/previews/round-38-charlie-3d/geometry-final-v1.txt)
- [growth-surface-final-v1.json](../assets/09/09fd4b0e74f799a618fcc89bab21d634fe774ac7003a8ebd3655aaa12aafc192.json) — [versions/epsilon/art/previews/round-38-charlie-3d/growth-surface-final-v1.json](../../versions/epsilon/art/previews/round-38-charlie-3d/growth-surface-final-v1.json)
- [growth-surface-styled-v5-check.json](../assets/37/375deaaefda0d364954b21b36cdd5cfb75f85a2f041736131dd6cb934411befe.json) — [versions/epsilon/art/previews/round-38-charlie-3d/growth-surface-styled-v5-check.json](../../versions/epsilon/art/previews/round-38-charlie-3d/growth-surface-styled-v5-check.json)
- [growth-surface-styled-v6-check.json](../assets/1d/1db7c92bebe96cd293b2c6db8ceefd11850100486d51041c107e3927e7e1a545.json) — [versions/epsilon/art/previews/round-38-charlie-3d/growth-surface-styled-v6-check.json](../../versions/epsilon/art/previews/round-38-charlie-3d/growth-surface-styled-v6-check.json)
- [interactive-process-v1.json](../assets/2b/2b2c79297de1b60e002d462e58a7511e8e1448da89cfe34dbd1b73b578923592.json) — [versions/epsilon/art/previews/round-38-charlie-3d/interactive-process-v1.json](../../versions/epsilon/art/previews/round-38-charlie-3d/interactive-process-v1.json)
- [interactive-startup-v1.txt](../assets/fa/fa74cda769c476f5f61efd437d5b25430d8b15c79b7e36de379e154bd325aaec.txt) — [versions/epsilon/art/previews/round-38-charlie-3d/interactive-startup-v1.txt](../../versions/epsilon/art/previews/round-38-charlie-3d/interactive-startup-v1.txt)
- [native-checks-final-v1.json](../assets/31/31dd389f7043245ff8e55876ec53f20c3271caaea7a128029ac226c786343cfb.json) — [versions/epsilon/art/previews/round-38-charlie-3d/native-checks-final-v1.json](../../versions/epsilon/art/previews/round-38-charlie-3d/native-checks-final-v1.json)
- [native-checks-styled-v2.json](../assets/47/47253f7075d8ae23f4e72968802b368b816528069a959ac7ac3c71da40f7180c.json) — [versions/epsilon/art/previews/round-38-charlie-3d/native-checks-styled-v2.json](../../versions/epsilon/art/previews/round-38-charlie-3d/native-checks-styled-v2.json) · [versions/epsilon/art/previews/round-38-charlie-3d/native-checks-styled-v3.json](../../versions/epsilon/art/previews/round-38-charlie-3d/native-checks-styled-v3.json) · [versions/epsilon/art/previews/round-38-charlie-3d/native-checks-styled-v4.json](../../versions/epsilon/art/previews/round-38-charlie-3d/native-checks-styled-v4.json)
- [native-checks-styled-v5-check.json](../assets/e8/e89583debefbfbf88f5f9945e547722bfe1cf25367cedcbbf199e9d7e2ff228d.json) — [versions/epsilon/art/previews/round-38-charlie-3d/native-checks-styled-v5-check.json](../../versions/epsilon/art/previews/round-38-charlie-3d/native-checks-styled-v5-check.json)
- [native-checks-styled-v6-check.json](../assets/ed/edd90491c6fc07fa01d927fdd80f4cb68f3cd6b12fed57f71fdb0acd9970ba22.json) — [versions/epsilon/art/previews/round-38-charlie-3d/native-checks-styled-v6-check.json](../../versions/epsilon/art/previews/round-38-charlie-3d/native-checks-styled-v6-check.json)
- [native-final-v1.txt](../assets/a6/a68d668d7dcb56d5d1994bc5d39fbc4fde645b13f923ed3a64e60befa2ad4398.txt) — [versions/epsilon/art/previews/round-38-charlie-3d/native-final-v1.txt](../../versions/epsilon/art/previews/round-38-charlie-3d/native-final-v1.txt)
- [native-frame-archives-v1.json](../assets/8b/8b0728ce56ce00d06dc10fa91cbf7ed05bb5bf48cf2f870b01d099aa8906cede.json) — [versions/epsilon/art/previews/round-38-charlie-3d/native-frame-archives-v1.json](../../versions/epsilon/art/previews/round-38-charlie-3d/native-frame-archives-v1.json)
- [native-frames-final-v1.zip](../assets/e1/e16cb27cacf20eb48192330845d298c601126bb20b01d22f21560dd7ebf17580.zip) — [versions/epsilon/art/previews/round-38-charlie-3d/native-frames-final-v1.zip](../../versions/epsilon/art/previews/round-38-charlie-3d/native-frames-final-v1.zip)
- [native-frames-styled-v3.zip](../assets/6e/6eea5ba767f591a185f0d0c40c644f0ed133548b136874918ed83783c0f585d0.zip) — [versions/epsilon/art/previews/round-38-charlie-3d/native-frames-styled-v3.zip](../../versions/epsilon/art/previews/round-38-charlie-3d/native-frames-styled-v3.zip)
- [native-frames-styled-v4.zip](../assets/9f/9f59c00b6a73756f3472fea65b188063764ca3de10b18b1dc5dcaaa6138f6d3f.zip) — [versions/epsilon/art/previews/round-38-charlie-3d/native-frames-styled-v4.zip](../../versions/epsilon/art/previews/round-38-charlie-3d/native-frames-styled-v4.zip)
- [turns-final-v1.json](../assets/b8/b83a76327238a9879a7c7b675fdb587572aff0591a127a650e4f562e503d34f6.json) — [versions/epsilon/art/previews/round-38-charlie-3d/turns-final-v1.json](../../versions/epsilon/art/previews/round-38-charlie-3d/turns-final-v1.json)
- [turns-styled-v3.json](../assets/9b/9bfc949e31a3bc07e808324473583f1682f54b2f0701fc3764346dfdb86ba376.json) — [versions/epsilon/art/previews/round-38-charlie-3d/turns-styled-v3.json](../../versions/epsilon/art/previews/round-38-charlie-3d/turns-styled-v3.json)
- [charlie_3d.gd](../assets/bb/bbd873896f043f9bbfe5795b0291fc5a58833a1454e8c1bf1a0e3677b96a45e5.gd) — [versions/epsilon/presentation/charlie3d/charlie_3d.gd](../../versions/epsilon/presentation/charlie3d/charlie_3d.gd)
- [charlie_3d.tscn](../assets/3e/3e2b62f34053c428de5e589f73083dffed06ee58c81d2a1b0bc436bb1f467e9e.tscn) — [versions/epsilon/presentation/charlie3d/charlie_3d.tscn](../../versions/epsilon/presentation/charlie3d/charlie_3d.tscn)
- [charlie_rig_3d.gd](../assets/0a/0af4ca284b63ed819b240db76039211eedaf9cf2071e075fad45c2a001e95293.gd) — [versions/epsilon/presentation/charlie3d/charlie_rig_3d.gd](../../versions/epsilon/presentation/charlie3d/charlie_rig_3d.gd)
- [charlie_skin.gdshader](../assets/b3/b39a72d55df53ca086aae7b8eaa35cbfd8cbea7085e5b622d50e665387c310e0.gdshader) — [versions/epsilon/presentation/charlie3d/charlie_skin.gdshader](../../versions/epsilon/presentation/charlie3d/charlie_skin.gdshader)
- [capture_charlie3d.gd](../assets/11/11a1b8ea91422803a128138eda7ed13598a5d362260ccc3d2f1c20178a9f441e.gd) — [versions/epsilon/tests/capture_charlie3d.gd](../../versions/epsilon/tests/capture_charlie3d.gd)
- [test_charlie3d.gd](../assets/fd/fd0e9930b6852f8935f1f19953ad2335d051f3e82ea5ec097375dff1a52b019f.gd) — [versions/epsilon/tests/test_charlie3d.gd](../../versions/epsilon/tests/test_charlie3d.gd)
- [Launch-charlie-3d.command](../assets/13/13e2abbeb3c58e4594a3a208b47d150fd9843c89e117689dff24e85937e7a231.command) — [versions/epsilon/tools/launchers/Launch-charlie-3d.command](../../versions/epsilon/tools/launchers/Launch-charlie-3d.command)

## Related documentation

- [Prototype, native replay, reproduction and limits](../../versions/epsilon/art/previews/round-38-charlie-3d/README.md)
- [Isolated 3D rendering decision](../../docs/decisions/0003-charlie-3d-prototype.md)
- [Open the native prototype](../../versions/epsilon/tools/launchers/Launch-charlie-3d.command)

## Archive record

146 source files, 135 distinct file contents. [Entry metadata](../entries/r24-01-charlie-3d-prototype-v1.json) · [Snapshot hashes and provenance](../index.json)
