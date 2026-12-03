# Charlie artwork mapping v3 — no bandana

Alexandre requested the original painted scales, cream-white belly and Charlie head rather than another procedural approximation, and explicitly deferred the bandana. This pass samples the retained source paintings on the continuous 3D anatomy. No new bitmap painting or image-generation prompt was made. The bandana is absent from runtime geometry, UI and keyboard controls; setting the legacy flag cannot bring it back.

![Native workshop](workshop-artwork-v3-final4.png)

[Current 30-second replay](turns-artwork-v3-final4.mp4) · [Source/native comparison](reference-comparison-artwork-v3-final4.png) · [Painted/plain turn sheet](turns-artwork-v3-final4.png) · [Short silhouettes](shorts-artwork-v3-final4.png) · [Native color readback](artwork-readback-artwork-v3-final4.png)

## Original artwork and mapping

- Body scales, painted highlights and cream scutes are sampled from [the approved East painting](../../exports/arena-review-v4/charlie-east-finish-v1.png), using the existing East study crop (x 66–314, unchanged source pixels). Nearest sampling and an unshaded material retain the authored palette instead of lighting it a second time. The original cream is warm ivory/beige, not mathematically pure white.
- The head samples [the retained approved East head](../../exports/snake-rig-v7/e-closed.png). Its alpha-column silhouette drives the skull profile; its own painted eyes, muzzle and lower jaw replace the generic geometric face. The head extends 64/48 cells. It is still an inferred 3D volume from one painting, not a complete artist-authored UV atlas.
- Body paint distance remains tail-relative through growth, and skull topology/coordinates remain head-relative. The same closed surface connects the tapered tail, body, bare neck and skull.
- The wrap raises the source ventral scutes onto the visible lower flank and continues them toward the cream jaw. The original body radius and experimental camera remain unchanged: 48 horizontal pixels per cell, approximately 41.3 vertical pixels per cell, about 59.3° camera elevation.
- A symmetric wrap incorrectly duplicated the profile eye above the crown in side views. The final shader calibrates the face against the fixed-camera profile projection and continues painted crown pixels over the away-facing side using a continuous camera-relative projection. This is an illustrative visibility treatment; it does not establish a physically authored full-view texture atlas. No discrete head-frame changes are introduced.

## What is and is not established

This implements actual artwork sampling and removes the bandana. **It does not establish an exact all-angle match.** Projection still changes the source head's proportions and scale shapes; the source/native comparison exposes those differences. Head likeness and the belly-to-jaw composition need artistic review before gameplay integration. A production mesh/UV atlas should be judged against these retained source pixels, with additional authored views where one painting cannot define hidden surfaces.

Scripted meals, growth and anticipation head lift remain. The painted mouth stays closed: the earlier generic geometric opening jaw was removed with the generic face. A faithful opening jaw requires a dedicated painted/anatomical pass. Arbitrary steering/collisions, arena-camera and shadow matching, Web/phone behavior and production performance are not delivered by this appearance pass. The main scene and existing 2D renderer remain unchanged.

## Actual verification

| Check | Result |
| --- | --- |
| Epsilon component runner | All 18 existing suites passed on the final runtime; [combined log](suites-artwork-v3-final4.txt), [reports](engine-checks-final4/). |
| Independent geometry and bare-neck regression | 3,360 poses, 11,680,512 triangle examinations, zero reversed or degenerate faces. Checks include null/invisible cloth meshes, no knot even under the legacy flag, and stable head-local UV tessellation through growth. [Report](geometry-artwork-v3-final2.txt). |
| Native final review | 24 painted/plain turn states, 16 short/plain states at two times, identical paused pixels and unchanged runtime/source-art hashes. [Log](native-artwork-v3-final4.txt), [state/hash report](native-checks-artwork-v3-final4.json). |
| Source palette and belly area | 4,966 of 5,024 green native pixels (98.85%) match a source-art color within 2/255; 1,795 cream candidate pixels in the straight-snake crop; no bandana. This measures palette/visible area, not exact pattern alignment or head likeness. [Readback](artwork-readback-artwork-v3-final4.json). |
| Growth attachment | 30 matching skull samples, 25 matching the head source palette and 14 actually green, zero RGB change with an actually held tail; cosmetic lift disabled only to isolate material attachment. [Readback](growth-surface-artwork-v3-final4.json). |
| Final replay | 720 native frames, 744 × 640, real-time 24 fps / 30 seconds, H.264 duration/dimensions and decoded proof checked. [Encoding report](turns-artwork-v3-final4.json). All three recorded sequences retain byte-verified source PNG archives. [Archive report](native-frame-archives-artwork-v3-final4.json). |

The native checks use macOS Godot 4.6.3 Compatibility on Apple M1 Pro. Artistic approval, click-based UI acceptance and phone acceptance are separate.

## Retained trials

V3a/v3b reveal the source silhouette edge as a dark crown stripe and insufficient belly exposure. V3c/v3d improve the interior crown and belly. The first `v3-check` readback fixture printed PASS despite a script error caused by retaining food nodes after replacing its meal-free route; that run is invalid. The fixture now clears those nodes and final/final2 logs are clean. The first `v3-final` replay still duplicates the profile eye on the far crown and remains an earlier trial. V3e pushes the eyes too far down, loses the face and fails the green-surface growth sanity check; it is rejected. V3f/final2 restore the face with continuous far-crown projection but still stretch the eye too low. V3g replaces the angular ramp with the fixed-camera inverse projection, giving a closer eye/muzzle/jaw placement. Its green-only growth sanity gate fails because valid painted cream and gold now fall under the old sampling points. V3h/final3 verify actual source-head palette samples (at least 20, plus at least five green) as well as identical growth pixels; the final readback has 25 source-palette samples and 14 green. This is a source-art adaptation of the sanity check, not removal of the attachment check. The final3 recording then stalled awaiting `frame_post_draw` after its still captures; it was stopped, and its premature Swift comparison attempt failed because the readback PNG did not yet exist. These partial outputs/logs are retained, not accepted replay evidence. The capture helper now uses the repository's established explicit `RenderingServer.force_draw(false)` pattern; final4 is the completed run. All distinct media and useful logs are retained.

## Run and reproduce

Open [Launch-charlie-3d.command](../../../tools/launchers/Launch-charlie-3d.command). The launcher now opens this bare-neck artwork study. For graphical launches on macOS, run outside the restricted sandbox.

```sh
versions/epsilon/tools/godot.sh --path versions/epsilon --resolution 1200x940 presentation/charlie3d/charlie_3d.tscn
SINAPS_CHECK_REPORT_DIR=versions/epsilon/art/previews/round-39-charlie-artwork/NEW-CHECKS versions/epsilon/tools/check_godot.sh
versions/epsilon/tools/godot.sh --headless --path versions/epsilon --script res://tests/test_charlie3d.gd
versions/epsilon/tools/godot.sh --path versions/epsilon --script res://tests/capture_charlie3d.gd --audio-driver Dummy -- --review --record --revision=NEW-REVISION
```

Always use new media/report revision names. The prior [geometry prototype](../round-38-charlie-3d/README.md) and [procedural appearance v2](../round-38-charlie-3d/appearance-v2.md) retain their own evidence and immutable sources.
