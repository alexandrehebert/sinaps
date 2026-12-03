# Charlie higher-head posture v1

[Open prototype](../../../tools/launchers/Launch-charlie-2d.command) · [6/10/12 px comparison](review-height-detail-4x-v1.png) · [Turn replay](higher-posture-v1.mp4) · [Workshop](review-workshop-v1.png)

Alexandre again pointed out that Charlie's head stands higher above the floor in the original artwork. This revision increases the normal head lift from six to twelve native pixels, with a longer flexible rise that avoids the former tight-neck projection failure. Original head drawings, the corrected southwest pose sequence, subtle organic motion, adaptive tail and logical ground movement remain intact. No bandana is present and no new raster artwork was generated.

## Higher, without a rigid neck

The requested default is **12 px**. Grounded, 6, 10 and 12 px remain available for comparison. The new height helper spreads its cubic rise over `min(96, body_length)` px, rather than the former `min(48, body_length*0.6)` interval. The continuous body still reaches under the skull; there is no added rigid neck sprite or pitched/rotated profile.

Actual height is `min(requested, 12, body_length*0.125)`. A one-cell stress fixture is limited to 6 px; two cells and longer support 12. The workshop distinguishes requested from effective lift when they differ. `head_position`/heading remain the exact ground reference; `drawn_head_position` and painted nose use `effective_head_lift_px`. The tail tip stays grounded. Height changes no cell timing, logical path length or yaw selection.

Maximum profile slope is 0.1875. At twelve pixels over ninety-six, this matches the steepest slope of the former six-over-forty-eight rise, while spreading curvature. The south-facing projected longitudinal component retains at least 81.25% of ground speed before the tiny organic term. The old ten-pixel/short-rise failure stays in round45 as rejected evidence; it is not relabeled as a passing result.

## Visual review

The [4× comparison](review-height-detail-4x-v1.png) shows **6 / 10 / 12 px from top to bottom**, East and diagonal in the two columns. All use the new longer profile, so the six-pixel comparison is not a byte-identical replay of the previous shorter rise. The twelve-pixel pose reads more clearly raised while preserving original head detail.

[Short lengths](review-short-lengths-v1.png) show requested/actual handling; [tight bends](review-tight-bends-v1.png) and [32 headings](review-directions-v1.png) inspect joins. [The full workshop](review-workshop-v1.png) retains the native 1360 × 920 controls, original-detail/gentle-tint choice, Subtle motion, Long tail, and ground/raised-skull guides.

The [eight-second movie](higher-posture-v1.mp4) compares six-pixel lift on the left and twelve on the right through movement, using the same new profile and unchanged ground route. The 768 × 384 / 24fps H264 encoding verifies duration, dimensions and decoded proof. All [192 original PNG frames](native-frames-v1.zip) remain authoritative and pass ZIP CRC plus per-source SHA256 checks in [the archive report](frame-archive-v1.json).

## Checks and limits

- [Profile math](profile-math-check-v2.json): 34,972 assertions pass for height/rise bounds, endpoint values and derivatives. Maximum slope is 0.1875, maximum finite-difference derivative error 0.000002. The initial helper's type-annotation error/log remains retained separately.
- [Actual-renderer height probe](profile-mesh-check-v1.json): requested 6/10/12 each pass 2,272 poses / 959,944 triangles, with zero reversed/degenerate triangles. This probe overrides height only; integrated head attachment is checked separately.
- Final [independent integration](review-checks-v1.json) passes 3,203,338 assertions across 7,566 poses and 3,134,424 actual triangles at requested 6/10/12 px, with zero folds/degeneracy and zero ground/attachment/tail-height errors. Effective height error is at most 0.00000446 px. [Native checks](review-native-v1.json) pass all three heights, 32 headings, nine tight bends, exact paused pixels and stable runtime/source hashes. [Visual review](review-visual-v1.json) supports the twelve-pixel requested default; [preservation](review-preservation-v1.json) confirms 74 protected art/path/shader/tail files unchanged.
- All 18 required Epsilon suites pass in `engine-checks-v1/` and [suites-v1.txt](suites-v1.txt). Native Godot 4.6.3 Compatibility / Apple M1 Pro is the checked platform; captures reject headless rendering. Source artwork and original ground path stay unchanged.

**Remaining:** final moving artistic approval and exact original-art likeness, continuous head/body scale phase, source tip-paint extraction, gameplay head/wall/self clearance and feeding contact at the higher position, arena lighting and Web/phone behavior. Elevation is a 2D presentation projection, not a changed collision height or 3D simulation. No commit, push, deployment or external message was performed.
