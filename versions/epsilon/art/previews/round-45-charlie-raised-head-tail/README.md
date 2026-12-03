# Charlie original-detail, raised-head and graceful-tail prototype v1

[Open prototype](../../../tools/launchers/Launch-charlie-2d.command) · [8-second turn replay](raised-head-tail-v4.mp4) · [Workshop](review-workshop-v4.png) · [Two versus three cells](review-minimum-2-vs-3-cells-2x-v4.png)

Alexandre found the head-led movement much better, but rejected the subsequent coarse pixel treatment. He asked to keep the original artwork as reference, raise the head slightly above the floor, recover a longer graceful tail, compare minimum lengths of two/three cells, and explicitly requested a goal and agents. Separate agents owned head finish, tail profile and independent tests/captures; the coordinator integrated rendering, controls, documentation and delivery. No bandana is present.

## Original artwork and head posture

Default head rendering directly samples the retained head-only v7 PNGs. Forced two-pixel blocks, averaging, six-color snapping and contrast expansion are removed. The original source PNGs are untouched. Optional **Gentle tint** is only a 12% continuous color blend, disabled by default; it preserves detail, alpha and protected eye/jaw/ink samples. No new bitmap generation or art prompts were used.

The head still leads the unchanged analytic ground path, turning fully into the outgoing direction at the cell exit. Its drawn position is 6 px screen-up from the ground reference. A cubic smoothstep height rises through the final `min(48, body_length*0.6)` px of the same flexible ribbon; each section retains its ground sample separately. Width normals use the actual projected tangent. The ribbon ends under the raised skull center, with no rigid painted neck or separate head-locked extension. Belly occlusion continues to use ground yaw, so North shows the crown/back rather than an upward-pitched side profile.

Compare **Head on floor** and **Head raised · 6 px** in the workshop. The supported presentation lift is clamped to 0–6 px. A small stepped plum shadow stays on the floor. Cyan marks the ground reference, pink the raised skull, gray its drawn bounds and amber the painted nose. Guides render above the artwork in a separate overlay. The shadow/projection is a 2D presentation treatment; it changes neither ground route nor logical occupancy.

[Final height comparison](review-head-lift-comparison-v4.png): rows are grounded/6 px, columns East and right/up. Six is the subtle default. The earlier 10 px trial remains only as rejected evidence: a full tight-turn matrix exposed 601 reversed triangles, so that choice was removed from the UI and the rig now clamps its supported height. See the [32-heading sheet](review-directions-v4.png) and [short consecutive bends](review-short-bends-2-vs-3-cells-v4.png).

## Tail and minimum-length recommendation

**Recommend three cells as the starting size, with two supported as a compact option.** Three leaves a clearer full-width middle between the head and the taper. This recommendation is not an accepted change to production game rules; the current prototype already starts at three. One cell remains labeled as a stress case.

| Prototype length | New taper | Previous taper |
| --- | --- | --- |
| 2 cells | 48 px / 1 cell | 27 px |
| 3 cells | 72 px / 1.5 cells | 27 px |
| 4 cells | 90 px / 1.875 cells | 27 px |
| 5 cells and longer | 96 px / 2 cells | 27 px |

The taper uses half of short bodies, then continuously eases to a two-cell cap between three and five cells. Its width profile is cubic and meets the full-width body smoothly. Growth does not snap between integer-length variants. It stays one tail on the existing path and does not append extra occupied length. Toggle **Long tail** to compare the previous short point. [Old/new taper matrix](review-tail-length-comparison-v4.png): rows 2/3/6/10 cells, previous left and longer right. [Minimum-size comparison](review-minimum-2-vs-3-cells-2x-v4.png): two cells above, three below, enlarged 2× with nearest filtering.

Length still means the existing prototype's tail-to-skull-center path distance, not a newly finalized collision/body-part count; the painted nose extends ahead. The taper continues to sample retained body paint. It is not an extraction of the original painted tip strip, whose finer scale treatment remains a possible later refinement.

## Controls and evidence

The primary launcher opens this workshop at 1360 × 920. It retains 12 route fixtures, lengths 1/2/3/6/10, full-angle mode, native and 2× detail, pause/restart, frame step, scrub, speed, repeat and silhouette. New height and tail controls fit the existing frame. Original source detail is default, Gentle tint is optional, and movement guides can be hidden for art inspection. Repeat resets a deterministic fixture rather than making a seamless gameplay loop.

The [final movie](raised-head-tail-v4.mp4) is 768 × 384, 24fps, eight seconds: six-cell double-left at 0.75 simulation speed, then a three-cell tight S at 0.4 speed. A translated camera keeps the head and flexible join visible. H264 encoding passes dimensions, duration and decoded proof; its source PNGs remain authoritative. All **576 original V1/V2/V4 frames** are retained in three ZIPs with CRC and every source SHA256 verified by [the earlier archive report](frame-archives-v1.json) and [the final archive report](frame-archives-v4.json). V1/V2 retain the earlier height trials; V4 shows the supported 0/6 px controls, height cap and above-art guide overlay.

## Verification and remaining limits

- Head material [native checks](art-native-check-v1.json): all 32 views render byte-exact RGBA versus material-free original source rendering; optional tint preserves 1,272 protected opaque eye/jaw/ink samples and has zero alpha error. The first-board/approved-East [reference review](art-reference-review-v1.json) distinguishes the subtle gameplay posture from the tall portrait neck.
- Tail profile [math checks](tail-math-check-v2.json): 399,575 assertions pass for bounds, monotonic width, smooth joins and continuous length adaptation. The first restricted run passed assertions but had the known macOS CA warning; V2 is the clean outside-sandbox check.
- Independent final [geometry checks](review-checks-v4.json): 1,525,731 assertions across 2,432 poses and 1,027,528 actual triangles, zero reversed/degenerate triangles, exact zero ground-path error, projected formula error and raised attachment error. All eight ordered turn types, configured short/long routes, heading sweeps, growth and pause are covered. The additional [10 px matrix](review-checks-lift10-v3.json) fails with 601 reversed triangles and is explicitly rejected; its exact trial sources are preserved as `height10-trial-*`. The supported 6 px final matrix passes after adding the height cap, including explicit 10→6 and negative→0 clamp checks.
- [Native final capture](review-native-v4.json): 2 supported heights, 4 tail lengths, 32 headings, 6 short-bend states, exact paused pixels and stable runtime/source hashes. [Independent visual review](review-visual-v4.json) supports the six-pixel lift, longer taper and three-cell recommendation without claiming artistic approval.
- [Preservation](review-preservation-v1.json): 97 protected source/art/path states unchanged from the task baseline. The updated material-toggle regression also passes 260 checks / 56 poses, including its report guard. All 18 required Epsilon suites pass in `engine-checks-v2/` and [suites-v2.txt](suites-v2.txt). Native macOS Godot 4.6.3 Compatibility / Apple M1 Pro is checked; no headless image claim or manual click/Web/phone acceptance is made.

**Remaining:** final artistic approval, exact all-angle likeness, original painted tip extraction, source scale/cream phase across body/head, continuous material advection, actual joystick steering/collision occupancy, feeding/contact height, arena lighting and Web/phone behavior remain open. The subtle height is a presentation projection, not a 3D simulation. Keep the head-only artwork and fully flexible neck when refining finish.

No commit, push, deployment or external message was performed.
