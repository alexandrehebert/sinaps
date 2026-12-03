# Approved head and closer bandana v3

V3 restores the approved East skull at its original **64 × 43 px** size and shape, while keeping the continuous skin and cloth attachment from v2. The bandana now meets the back of the complete skull. No new head painting was generated for this change.

[Approved / previous / current comparison](approved-v2-v3-comparison.png) · [Motion video](snake-motion-v3.mp4) · [Dressed/bare close-up](skin-cloth-comparison-v3.mp4) · [Native checks](native-checks-v3.json) · [Independent reference audit](../../exports/engine-validation/snake-v3/head-reference-audit.json)

The comparison reads **approved source at left, v2 at center, v3 at right**. Every head uses the same ground anchor and native pixel scale. The source painting is composited onto the same floor crop for comparison; this does not restore historical illustration coordinates to the game.

## What was wrong

The v2 shader cut the head at 14–16 px behind its ground pivot and deformed it within 8–18 px. The approved skull extends 45 px behind that pivot. This removed the back of the cranium and pinched its shape. Its retained source envelope was about 48 × 44 px, compared with the approved face's 64 × 43 px. The fix needed the original face and a correct rigid domain, rather than an overall scale factor.

The approved pivot is 18 px behind the nose; it is not the center of the face. Reusing a different drawing's face-center pivot also changed the visible head proportions and distance from the cloth.

## Current geometry and artwork

- The neutral East head uses **2,018 exact original RGBA face pixels**, plus both lower-alpha fringe pixels. Its mapping from the approved source is an integer translation with no resampling. A row-wise protected mask excludes the old cloth without cutting the green rear skull. [Export validation](../../exports/snake-rig-v3/validation.json) · [Source-size comparison](atlas-head-reference-v3.png)
- A 48 px rigid guard includes the whole approved cranium and its mesh neighbors. The invisible rear socket is calibrated 52 px behind the pivot. The visible head is cut only behind 46 px, preserving the complete skull, and the continuous body ribbon extends underneath to 12 px behind the pivot. This keeps the head rigid and fills the neck through turns without hiding the body texture beneath the bandana.
- The collar follows the same continuous path, 56 px behind the restored pivot. Its forward fabric edge meets the rear skull; this is about 3 px forward of the original approved collar center. Each tip retains its own fixed root neighborhood and small secondary motion. The fabric PNGs are unchanged from v2.
- The other seven views keep their existing pixel scale and aspect ratio. Integer translations align their measured mouth projections with the reference pivot convention. Six residual coral edge pixels from the South collar are matted out; the original source files remain unchanged. These authored views still await artistic review. [All views](atlas-directions-v3.png)
- The East opening jaw is a calibrated lower-jaw insert from existing v2 artwork. The upper approved cranium stays unchanged. This feeding pose has separate visual-review status from the exact neutral head.
- A one-cell starting pose keeps the full-size face and uses a fixed 16 px forward visual lead to leave room for the collar and short tail. Longer starting lengths use no lead. Logical occupancy follows the original path, and this initial presentation offset stays fixed through growth so it cannot stop or jump the head. Gameplay collision envelopes and short-pose artistic approval remain separate checks.

[New packer](../../../tools/pack_snake_v3.swift) · [Packing metadata](../../source/round-21-snake-v3/packing-v3.json) · [Original approved artwork](../../exports/arena-review-v4/charlie-east-finish-v1.png)

## Open the review

Use [Launch-snake-review.command](../../../tools/launchers/Launch-snake-review.command), or:

```sh
versions/epsilon/tools/godot.sh --path versions/epsilon --resolution 1200x900 presentation/snake_review.tscn
```

The existing **Bandana**, **Feeding**, route, initial-length and reduced-motion controls remain available. The close-up video has bandana on at left and off at right, at the same clock and 2× nearest-neighbor magnification. Space pauses, R restarts, G shows guides and O toggles shadows.

## Verification and limits

The full Godot 4.6.3 check passes seventeen suites. The independent approved-head suite compares all 2,018 RGBA pixels directly with the approved source, preserves both alpha-240 fringe pixels, checks the 64 × 43 envelope and inspects 462 actual GPU face samples across short lengths and a residual turn. Maximum rigid-position error is 0.000063 px. Existing cloth, skin, growth and pause regressions remain active. [All reports](../../exports/engine-validation/snake-v3/)

Native macOS checks cover 42 states, dressed/bare pairs, every turn midpoint, feeding and short bodies. All 1,939 high-alpha reference pixels match within three RGB byte values after alpha compositing and rounding; the raw exported source RGBA remains exact. Twelve tracked exposed-neck pixels stay byte-identical through held-tail growth. A further 16 bisected head-view changes check 1,360 exposed neck samples, all within the existing 0.025 RGB tolerance. Body coverage, envelope and stopped/pause checks pass.

The arena recording is 744 × 764 px; the synchronized close-up is 896 × 448 px. Both have 438 frames at 24 fps and last 18.250 seconds. The encoder reopens each completed H.264 file and checks dimensions, frame rate, duration and a decoded proof. [Arena encoding](snake-motion-v3.json) · [Close-up encoding](skin-cloth-comparison-v3.json)

The exact neutral East source is the approved design. The revised animated composition, closer cloth, other directions, feeding insert and short poses still need visual review. Live gameplay, collisions and real-phone verification are not established by these native checks.

## Reproduce

Use the outside-sandbox repository launcher on macOS:

```sh
SINAPS_SNAKE_FRAMES=/tmp/sinaps-approved-head-v3-final \
  versions/epsilon/tools/godot.sh --path versions/epsilon --resolution 1200x900 \
  --script res://tests/capture_snake_approved_head.gd --audio-driver Dummy -- --record
```

From `versions/epsilon/`, encode to new, unused version names:

```sh
swift -module-cache-path /tmp/sinaps-swift-module-cache tools/encode_coordination_video.swift \
  /tmp/sinaps-approved-head-v3-final art/previews/round-21-snake-v3/snake-motion-v4.mp4 24
swift -module-cache-path /tmp/sinaps-swift-module-cache tools/encode_coordination_video.swift \
  /tmp/sinaps-approved-head-v3-final-comparison art/previews/round-21-snake-v3/skin-cloth-comparison-v4.mp4 24
```
