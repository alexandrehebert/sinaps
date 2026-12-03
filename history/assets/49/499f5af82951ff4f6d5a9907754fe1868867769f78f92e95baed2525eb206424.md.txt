# Charlie southwest head-order correction and subtle organic motion v1

[Open prototype](../../../tools/launchers/Launch-charlie-2d.command) · [8-second before/after replay](organic-turn-v1.mp4) · [Source order diagnosis](direction-order-before-after-v2.png) · [Focused native strip](review-southwest-sequence-v1.png) · [Workshop](review-workshop-v1.png)

Alexandre reported a small southwest-facing glitch: the head turns too far, returns to a less-turned pose, then turns farther again. The supplied [screenshot](user-turn-glitch-reference.png) is retained as evidence. He also suggested a very subtle stretch in the top-of-head texture and a small organic wobble through body/tail. This revision corrects the authored pose order and adds a separately toggleable micro-motion pass. Original source PNGs, original-detail rendering, six-pixel raised head, adaptive tail, ground path and cell timing remain intact. No bandana is present.

## Cause and fix

The extra v7 `view-255` is nominally 127.5°, but its painting points less left/more frontward than the regular 120° drawing. Selecting 120 → 127.5 → 135 therefore produces the reported visible backward step. The [native labeled proof](direction-order-before-after-v2.png) shows old and corrected rows. Independent alpha-silhouette principal-axis estimates support this local regression: 133.88° → 129.82° → 146.40°. Those estimates are a silhouette proxy, not certified anatomical facing angles; the painted images were inspected as well.

`head_led_heading_views.gd` bypasses only that one inserted drawing. All 32 source PNGs and the original manifest remain unchanged; 31 are selectable in the current prototype. Cardinal views remain exact. Nearest selection now bridges 120° to 135°, without rotating the face, blending adjacent drawings, changing movement timing or adding head lag. The internal comparison-only `legacy_heading_views` flag reproduces the prior selector. No new bitmap artwork was generated.

## Really subtle motion

The default-on **Subtle motion** checkbox controls both effects and can be disabled for direct comparison:

- Body/tail: a broad 168 px wave driven by travelled distance, with a smooth first-24 px start envelope. Displacement is bounded below half a native pixel (measured maximum 0.420014 px); width change is at most 0.4%. Curvature attenuates it. The tail tip and final 24 px under the skull have exactly zero offset, derivative and width modulation.
- Crown: eligible green pigment near the top of the skull samples at a bounded offset of at most 0.35 source px / 0.2625 native px. The amount follows smoothed turn curvature and the travelled-distance phase. Original alpha and protected amber eye, cream jaw and dark facial ink remain anchored; both original and shifted texels must be eligible green. No coarse pixel filter, color snapping or face deformation is reintroduced.

Ground positions, heading, turn completion at cell borders and occupied-history distances remain authoritative. Each mesh section retains its ground sample alongside height and organic displacement. Width normals come from finite differences of the complete displayed curve; curvature-dependent attenuation is not mistaken for a straight-neck derivative. Belly occlusion still follows ground yaw. There is no independent free-running animation clock: pause, seek and reset remain deterministic.

The effect is intentionally tiny at native scale. Nearest-filtered pixel art can still produce occasional single-pixel texture changes under subpixel sampling, so moving artistic review remains open. This is not full skin material advection or a redraw of the inherited scale forms.

## Native evidence and checks

The [eight-second replay](organic-turn-v1.mp4) compares previous selector/no organic effect on the left with corrected selection/subtle motion on the right. Native detail is above and nearest 4× enlargement below. Two opposite clockwise/counterclockwise corner passages are slowed to about 0.161 simulation seconds per video second to expose the southwest frame transition. The movie is 768 × 384, 24fps; duration, dimensions and decoded proof pass. All [192 authoritative native PNGs](native-frames-v1.zip) are CRC/source-SHA256 verified by [the archive report](frame-archive-v1.json).

[Focused southwest sequence](review-southwest-sequence-v1.png) covers 90/105/112.5/120/127.5/135/150/165/180°. [Wrap comparison](review-wrap-both-senses-v1.png) checks 180° and 360° in both senses. [Full workshop](review-workshop-v1.png) confirms the Subtle motion toggle fits with height, tail, tint and movement guides in the 1360 × 920 review.

- [Direction checks](direction-selection-checks-v1.json): 14,439 assertions across 7,201 headings, 31 selectable views, preserved cardinal views/source hashes. The [diagnosis](direction-diagnosis-v1.json) records the visual cause and limits. Metadata-angle progression alone would not detect the painted-pose problem.
- [Organic math](organic-math-check-v2.json): 206,751 assertions pass for bounds, endpoint protection, derivative and deterministic samples. The initial restricted V1 retained a macOS CA warning; V2 is the clean outside-sandbox check.
- [Independent integration](review-checks-v1.json): 980,023 assertions across 2,272 poses and 959,944 actual triangles, zero reversed/degenerate triangles. Ground-path, attachment and tail endpoint errors are exactly zero; maximum body surface displacement is 0.420014 px. All eight turn orders, configured 12-route/five-length cases and a 720-heading sweep are exercised. Pause/seek are deterministic.
- [Native feature/capture checks](review-native-v1.json): zero head alpha differences and zero errors in 1,050 protected opaque eye/jaw/ink samples, exact paused pixels and stable runtime/source hashes. Captures reject headless rendering. [Independent visual review](review-visual-v1.json) supports removal of the local reversal and records remaining discrete-pose/shimmer limits.
- [Source preservation](review-preservation-v1.json): 70 protected artwork/path/body-shader/tail states match the original task baseline. All 18 required Epsilon suites pass in `engine-checks-v1/` and [suites-v1.txt](suites-v1.txt). Native Godot 4.6.3 Compatibility / Apple M1 Pro is the checked platform; no manual UI-click or Web/phone acceptance is claimed.

**Remaining:** original silhouette/scale variation between other authored views, discrete frame changes, occasional nearest-sampling shimmer, moving artistic approval, final likeness, continuous head/body skin flow, actual steering/collision/feeding and arena lighting/Web/phone behavior. The deliberately wrong comparison view remains preserved; it is not selected in the default prototype. No commit, push, deployment or external message was performed.
