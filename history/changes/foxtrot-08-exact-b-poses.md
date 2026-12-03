# Play the six exact B poses from the approved screenshot

[Main changelog](../../CHANGELOG.md) · [History guide](../README.md) · [Previous change](foxtrot-07-b-jaw-fit.md) · [Next change](foxtrot-09-b-turn-reference.md)

Preserve the original bandana fit, head, outline, shadow and board pixels in a source-scale Godot keyframe player.

Status: review pending. Change date: 2026-11-30.

Files first archived on 2026-11-30. This page displays immutable snapshots; source links open working files.

## What changed

Alexandre requested the precise artwork and placement from the approved reference. The six source panels are 495 × 495 pixels each. A traced matte retains each snake and its baked contact shadow directly from the screenshot without filtering, painting or switching the bandana across the neck.

Each source pixel belongs either to the character matte or to the matching background. The scene draws both registered layers at 1×. This preserves the bandana fit, head shape, outline, scale clusters, contact shadow and floor under the shadow exactly as seen in the supplied frames.

The player steps through the six authored frames of the east-to-south turn. The supplied panels depict east, southeast and south. The native PNGs are the pixel comparison references and the H.264 reel demonstrates the timing.

## Verification

Godot 4.6.3 native macOS Compatibility produced zero RGBA differences across 1,470,150 pixels in six panel interiors, including 112,993 source pixels retained in the sprite mattes. Autoplay, stepping, pause, replay and wraparound passed. AVFoundation decoded and verified the 528 × 568, 25 fps, 5.760 second MP4. The 27 history and factory unit tests passed. Verification covers the six pictured poses and native macOS.

```sh
foxtrot/tools/Launch-foxtrot.command --headless --script res://tools/prepare_sluice_exact_poses.gd
foxtrot/tools/Launch-foxtrot.command --headless --script res://tools/prepare_sluice_exact_floor.gd
foxtrot/tools/Launch-foxtrot.command --headless --editor --import
foxtrot/tools/Launch-foxtrot.command --headless --check-only --script res://tools/capture_exact_pose_review.gd
foxtrot/tools/Launch-foxtrot.command --headless --script /private/tmp/foxtrot-exact-v2/check-controls.gd
foxtrot/tools/Launch-foxtrot.command --resolution 528x568 --disable-vsync --script res://tools/capture_exact_pose_review.gd -- /private/tmp/foxtrot-exact-v2/frames /Users/axoune/Projects/axoon/sinaps/foxtrot/art/review/sluice-b-exact-poses-v2
swift -module-cache-path /private/tmp/foxtrot-swift-cache epsilon/tools/encode_coordination_video.swift /private/tmp/foxtrot-exact-v2/frames foxtrot/art/review/sluice-b-exact-poses-v2/reference-pose-playback.mp4 25
python3 -m unittest discover -s history/tools -p 'test_*.py'
python3 -m unittest discover -s tools -p 'test_*.py'
python3 history/tools/history.py build
python3 tools/factory.py verify --session foxtrot-08-exact-b-poses
```

## Videos

### reference-pose-playback.mp4

<video controls preload="metadata" src="../assets/ef/ef44e7e4947aec41c3750effddbe0f65288b9394ab100845b76d5b2ff298af1d.mp4" poster="../assets/91/91d2980f503f30eb4fd8bfceb50f510d3f731294313c401469b4e290794ec48b.png"></video>

[Open video](../assets/ef/ef44e7e4947aec41c3750effddbe0f65288b9394ab100845b76d5b2ff298af1d.mp4)

Live source: [versions/foxtrot/art/review/sluice-b-exact-poses-v2/reference-pose-playback.mp4](../../versions/foxtrot/art/review/sluice-b-exact-poses-v2/reference-pose-playback.mp4)

## Images and artwork

### pose-01.png

![pose-01.png](../assets/c1/c17517b3d4cb4216a631f5e1425733b20050ea67f92fcf40ce76a7a1ebea9434.png)

Live source: [versions/foxtrot/art/review/sluice-b-exact-poses-v2/pose-01.png](../../versions/foxtrot/art/review/sluice-b-exact-poses-v2/pose-01.png)

### pose-02.png

![pose-02.png](../assets/40/40e45b3e60bf8068a17d2e0efaab9dd34a68cd369b9b355c6c6cd81d4f398853.png)

Live source: [versions/foxtrot/art/review/sluice-b-exact-poses-v2/pose-02.png](../../versions/foxtrot/art/review/sluice-b-exact-poses-v2/pose-02.png)

### pose-03.png

![pose-03.png](../assets/9a/9a6756118f611cb223dbbd33e6a6ee44dd3efa614b8b9f857771cdcc633a1ed1.png)

Live source: [versions/foxtrot/art/review/sluice-b-exact-poses-v2/pose-03.png](../../versions/foxtrot/art/review/sluice-b-exact-poses-v2/pose-03.png)

### pose-04.png

![pose-04.png](../assets/51/5111b2db07fb4d14d40039feadb80e93ce3b99d74ca5a9c23beae380ddcb90bf.png)

Live source: [versions/foxtrot/art/review/sluice-b-exact-poses-v2/pose-04.png](../../versions/foxtrot/art/review/sluice-b-exact-poses-v2/pose-04.png)

### pose-05.png

![pose-05.png](../assets/a9/a9ef316d53882758dc01560b03357221750f50c2dbe26c497cc26a4ca9651427.png)

Live source: [versions/foxtrot/art/review/sluice-b-exact-poses-v2/pose-05.png](../../versions/foxtrot/art/review/sluice-b-exact-poses-v2/pose-05.png)

### pose-06.png

![pose-06.png](../assets/45/45ba4bdc9688b28cbe4c756516dde1dd16f337b281e5987e438c61df1d25a90a.png)

Live source: [versions/foxtrot/art/review/sluice-b-exact-poses-v2/pose-06.png](../../versions/foxtrot/art/review/sluice-b-exact-poses-v2/pose-06.png)

### reference-pose-playback.proof.png

![reference-pose-playback.proof.png](../assets/91/91d2980f503f30eb4fd8bfceb50f510d3f731294313c401469b4e290794ec48b.png)

Live source: [versions/foxtrot/art/review/sluice-b-exact-poses-v2/reference-pose-playback.proof.png](../../versions/foxtrot/art/review/sluice-b-exact-poses-v2/reference-pose-playback.proof.png)

### six-poses.png

![six-poses.png](../assets/a5/a5b052873c2beaeb0007683dfe850be4d1e3a6124f4f59bb4928884b7d317d29.png)

Live source: [versions/foxtrot/art/review/sluice-b-exact-poses-v2/six-poses.png](../../versions/foxtrot/art/review/sluice-b-exact-poses-v2/six-poses.png)

### sluice-b-exact-floor-v2.png

![sluice-b-exact-floor-v2.png](../assets/94/94f3714f5776ea0e3f9d9781e170c4ee14cf810518c4e27ab9fcdf7276895100.png)

Live source: [versions/foxtrot/art/runtime/sluice-b-exact-floor-v2.png](../../versions/foxtrot/art/runtime/sluice-b-exact-floor-v2.png)

### sluice-b-exact-poses-v1.png

![sluice-b-exact-poses-v1.png](../assets/80/80d0dcbf90e4e3618a794c3c50caf23931d46478a5c277f659cdf533bfe720f7.png)

Live source: [versions/foxtrot/art/runtime/sluice-b-exact-poses-v1.png](../../versions/foxtrot/art/runtime/sluice-b-exact-poses-v1.png)

### sluice-b-grid-reference-v1.png

![sluice-b-grid-reference-v1.png](../assets/d8/d82ec3abb7161434288c0d8fe7c740d7941354b71af6dc5a2311ca0769117493.png)

Live source: [versions/foxtrot/art/source/sluice-b-grid-reference-v1.png](../../versions/foxtrot/art/source/sluice-b-grid-reference-v1.png)

## Sources, prompts and reports

- [PLAN.md](../assets/38/381ab7b66eccc91f71cb6d337e14cbfa1c2910a83e27bb3055dfa785f6eec2eb.md.txt) — [versions/foxtrot/PLAN.md](../../versions/foxtrot/PLAN.md)
- [README.md](../assets/98/980cf92224a6ae111d1e26fd783bf983627dc2179c34ab7668d9aa01a3a4910a.md.txt) — [versions/foxtrot/README.md](../../versions/foxtrot/README.md)
- [pixel-verification.json](../assets/7f/7f99a7797ecdc050ccf5a201244df7a7c8549e7e3370fd8373b2a95652459e5e.json) — [versions/foxtrot/art/review/sluice-b-exact-poses-v2/pixel-verification.json](../../versions/foxtrot/art/review/sluice-b-exact-poses-v2/pixel-verification.json)
- [reference-pose-playback.json](../assets/26/269ac92c8e9fb5be8fd3a8fb1e004c6070bedca8957eeabce5265dfb142bfe61.json) — [versions/foxtrot/art/review/sluice-b-exact-poses-v2/reference-pose-playback.json](../../versions/foxtrot/art/review/sluice-b-exact-poses-v2/reference-pose-playback.json)
- [exact_pose_review.gd](../assets/c3/c362977962b39fcb161483c99c876b762f7ebdf32f937c63a80ed8ed951fd9d7.gd) — [versions/foxtrot/exact_pose_review.gd](../../versions/foxtrot/exact_pose_review.gd)
- [exact_pose_review.tscn](../assets/f1/f1f14fb0bbd2868f996b3023bc17a463d7545d896a50c598731775cbb42c3aa7.tscn) — [versions/foxtrot/exact_pose_review.tscn](../../versions/foxtrot/exact_pose_review.tscn)
- [capture_exact_pose_review.gd](../assets/db/dba2ac952c30edd0fbeb84fe3ba3aaad243fdeb2de4c962020a6c4be222ebeb0.gd) — [versions/foxtrot/tools/capture_exact_pose_review.gd](../../versions/foxtrot/tools/capture_exact_pose_review.gd)
- [prepare_sluice_exact_floor.gd](../assets/3e/3e63f6f57c0bf4ff110f774571804efc86e8ed926c8185c2c094dc6c3c6fc7c9.gd) — [versions/foxtrot/tools/prepare_sluice_exact_floor.gd](../../versions/foxtrot/tools/prepare_sluice_exact_floor.gd)
- [prepare_sluice_exact_poses.gd](../assets/9b/9bcd789422f2f69995bc2dfad2f8c307516ff0e8aa0dec79ce5f1b20de57e15c.gd) — [versions/foxtrot/tools/prepare_sluice_exact_poses.gd](../../versions/foxtrot/tools/prepare_sluice_exact_poses.gd)

## Related documentation

- [Six native pose captures](../../versions/foxtrot/art/review/sluice-b-exact-poses-v2/six-poses.png)
- [Godot keyframe playback](../../versions/foxtrot/art/review/sluice-b-exact-poses-v2/reference-pose-playback.mp4)
- [Pixel comparison report](../../versions/foxtrot/art/review/sluice-b-exact-poses-v2/pixel-verification.json)
- [Godot scene](../../versions/foxtrot/exact_pose_review.tscn)

## Archive record

21 source files, 21 distinct file contents. [Entry metadata](../entries/foxtrot-08-exact-b-poses.json) · [Snapshot hashes and provenance](../index.json)
