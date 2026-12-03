# Charlie bandana attachment v13

[Feeding turn replay](bandana-turns-v13.mp4) · [64 headings](directions-v13.png) · [Clockwise pairs](route-0-paired-v13.png) · [Counterclockwise pairs](route-1-paired-v13.png) · [S bends](route-2-paired-v13.png) · [Native pixel checks](native-checks-v13.json) · [Engine reports](engine-checks/)

The collar now attaches to the head's interpolated skull socket in every direction. Position, heading and width share the head frame. Previously the collar followed a separate tangent on the body path in profile, then moved onto the skull in rear views. Those two frames could disagree during a turn despite passing infinitesimal view-boundary continuity tests.

The collar center sits 4 px behind the skull socket in profile and eases to 8 px into the visible shoulder in rear views. This perspective adjustment stays in head space. The wrap draws after the head: its near rim covers the skin/skull join and its painted opening exposes the skull. Only trailing cloth sways. The original 16 fabric paintings and all head artwork are retained without edits.

The sheets use native Godot rendering at the approved 48 px cell scale. Paired sheets put the dressed poses above the same bare poses. The replay enlarges native crops by 2× with nearest sampling and shows bandana on/off at the same clock, with feeding enabled. H.264 encoding is lossy; the native PNG sheets remain the static reference.

## Verification

- Seventeen Godot suites cover the existing rendering and motion contracts. The extended cloth suite checks 1,944 curved/feeding/short-body states, 752 head-view boundary states, 408 visibility states and 183 skin joins. Maximum cloth-vertex movement across an infinitesimal head-view switch is 0.00232 px; maximum collar-anchor movement is 0.00070 px. Pause, stopped geometry, reduced motion and held growth remain checked.
- Native readback checks 64 full-turn headings and 96 poses over clockwise, counterclockwise and S routes. Every pose has at least 357 opaque fabric pixels overlapping skin near the socket. All 117,375 protected face/muzzle pixel comparisons are unchanged. This is a measured overlap check, not proof of every possible gameplay silhouette.
- The replay includes both turn orders, feeding, growth and the stopped hold. Visual inspection of the native direction/route sheets and the decoded movie proof found no obvious detachment. Artistic approval, live steering/collision integration and real-phone validation remain open.
- The restricted engine check encountered the documented macOS system certificate error. Successful checks and native captures use the repository launcher outside the sandbox.

```sh
SINAPS_CHECK_REPORT_DIR=versions/epsilon/art/previews/round-32-head-locked-bandana/engine-checks versions/epsilon/tools/check_godot.sh
versions/epsilon/tools/godot.sh --path versions/epsilon --script res://tests/capture_snake_bandana_lock.gd --audio-driver Dummy -- --record
SWIFT_MODULECACHE_PATH=/tmp/sinaps-bandana-swift-cache swift -module-cache-path /tmp/sinaps-bandana-swift-cache versions/epsilon/tools/encode_coordination_video.swift /tmp/sinaps-bandana-lock-v13 versions/epsilon/art/previews/round-32-head-locked-bandana/bandana-turns-v13.mp4 24
```

## Retained comparisons

[Before](directions-before-v13.png) records the original attachment. [Trial A](trial-a-directions-v13.png) tried an 8 px skull overlap for every heading; the front collar sat too far forward on the crown. That trial and its paired sheets are preserved separately. The final profile/rear projection corrects that fit.
