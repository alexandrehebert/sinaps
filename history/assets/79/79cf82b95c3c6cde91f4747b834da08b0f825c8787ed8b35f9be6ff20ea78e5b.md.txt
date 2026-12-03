# Directional snake and feeding v1

Charlie now follows all four headings and all eight ordered quarter turns with a deforming neck, continuous body, one tail, separate cloth tips and actual painted opening jaws. The new eight-view art continues the approved East reference; **artistic approval is pending**. The fixed v10 reference and East-only v7 study remain available for comparison.

[Native video](snake-motion-v1.mp4) · [Directional and feeding atlas](atlas-directions-v1.png) · [Bite](bite-v1.png) · [Diagonal turn](route-0-turn-0-v1.png) · [North](route-0-feeding-3-v1.png) · [Short body](length-1-turn-v1.png) · [Native checks](native-checks-v1.json)

## Open and compare

Open [Launch-snake-review.command](../../../tools/launchers/Launch-snake-review.command), or run from the repository root:

```sh
versions/epsilon/tools/godot.sh --path versions/epsilon --resolution 1200x900 presentation/snake_review.tscn
```

The review uses the approved 14 × 12 arena, 48 px tiles and 744 × 764 capture framing. Choose clockwise, counterclockwise or S routes and initial lengths of one, two, three or six cells. Turn **Feeding** off to inspect a constant short length. **Space** pauses, **R** restarts, **G** shows guides and **O** toggles shadows. Reduced motion removes cloth sway and preserves the visible feeding state. **East study** returns to the earlier motion review.

## Art and rig

The [exact prompt and untouched generated sheet](../../source/round-21-snake/) were produced with the built-in image-generation tool. The [Swift packer](../../../tools/pack_snake_rig.swift) performs uniform nearest sampling, measured registration and layer extraction. [Packing measurements](../../source/round-21-snake/packing-v1.json) and [export validation](../../exports/snake-rig-v1/validation.json) retain the actual source dimensions and checks.

- Eight independently painted views cover E, NE, N, NW, W, SW, S and SE. Each has a 144 × 144 canvas with the same ground anchor. The renderer selects the nearest authored view and applies the remaining angle, at most 22.5 degrees, while the rear neck follows the common path. View boundaries remain part of the artistic review.
- Seven visible jaw pairs open around contact and recover to neutral. Mouth masks confine changed pixels to the jaw envelope; the upper head and fitted cloth retain the closed painting. North naturally conceals the jaw behind the crown and keeps that artwork. These are two painted jaw poses, not a fully inbetweened jaw cycle.
- Each view has a measured rear socket, exposed-skin mask and knot root. The mesh corrects lateral socket displacement, normalizes its cross-section to 30 px and deforms the neck onto the same path used by the body. The body overlaps 12 px beneath the rear socket to cover extraction gaps during diagonal bends.
- The extracted cloth tips include their original outlines and embroidery. They pivot at their source root before the shared neck deformation. Pause and stopping freeze their clock; reduced motion sets their sway to zero.
- The body and tail retain textures sampled from the approved East painting. Tail material coordinates depend on initial length and stay fixed through feeding and directional changes. Short snakes compress the tail section and neck without introducing a second tail.
- The belly stays on the lower edge of both side profiles, and vertical sections expose dorsal scales. World shadows remain southward in every heading. Body orientation changes use a discrete sign so interpolation cannot stretch an opaque center row into a transverse spike.

## Contact, growth and digestion

The fixture derives each contact from that heading's measured mouth landmark and the food's main-volume bounds. Accepted scripted meals disappear once and add exactly 48 px of length. The head keeps its normal speed while the tail holds for one step. Closely spaced meals queue their growth holds.

Each digestive bulge retains the food's ordered rail occurrence after a short swallow delay. Movement carries the body over that place; stopping does not move the bulge. Concurrent events have unique identities and bounded combined width, and a later visit to the same board cell does not duplicate an earlier bulge. Tail clearance retires it.

These routes are deterministic presentation fixtures. The playable solo must supply collision-validated movement and accepted consumption events. Arbitrary live steering, collision envelopes, wall clearance, portal breaks, impact/death poses, bandana customization and real-phone behavior remain separate integration work.

## Verification

The full Godot check passes fifteen suites on Godot 4.6.3, including the concurrent Web-review suite. The two new suites check all eight ordered turns, short lengths, 30/60/120 Hz and time jumps, overlapping growth holds, repeated-cell occurrences, stable materials, pause/reset/seek and fixed stopped bulges. The independent rig suite inspects 1,081 actual mesh states, registered jaw/cloth pixels and shared head/body/cloth/tail joins. [Suite reports](../../exports/engine-validation/snake-v1/)

Native macOS captures check 27 states: both turn orders at their diagonal midpoints, feeding in all cardinal headings, actual one-, two-, three- and six-cell bodies with feeding disabled, and stopped and paused poses. Every sampled body center is covered, the checked body envelope has no transverse spikes, and stopped pixels 1.5 seconds apart are identical. These checks establish the tested geometry and raster coverage; they do not confer artistic approval or phone validation.

Regenerate native captures using the documented outside-sandbox launcher on macOS:

```sh
SINAPS_SNAKE_FRAMES=/tmp/sinaps-snake-motion-v1-final \
  versions/epsilon/tools/godot.sh --path versions/epsilon --resolution 1200x900 \
  --script res://tests/capture_snake_review.gd --audio-driver Dummy -- --record
```

From `versions/epsilon/`, encode to an unused versioned filename:

```sh
swift -module-cache-path /tmp/sinaps-swift-module-cache tools/encode_coordination_video.swift \
  /tmp/sinaps-snake-motion-v1-final art/previews/round-21-snake/snake-motion-v2.mp4 24
```

The video is a native 744 × 764 crop at 24 fps. Its [encoding report](snake-motion-v1.json) and [decoded proof](snake-motion-v1.proof.png) verify the completed file. The source PNG captures remain the reference for pixel review.
