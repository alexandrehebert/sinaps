# Continuous skin and bandana v2

V2 corrects the bandana jumps during turns and makes the exposed neck use the same moving skin as the body. The **Bandana** switch compares dressed and bare skin at the same pose and clock. The original [v1 evidence](../round-21-snake/README.md) remains unchanged.

[Close-up comparison video](skin-cloth-comparison-v2.mp4) · [Arena video](snake-motion-v2.mp4) · [Bare neck](start-bare-v2.png) · [Dressed turn](route-0-turn-0-v2.png) · [Same turn, bare](route-0-turn-0-bare-v2.png) · [Native checks](native-checks-v2.json)

The close-up has **bandana on at left and off at right**, synchronized to the same route. Each pane is a nearest-neighbor 2× crop of native Godot output; it follows the head to make the neck and cloth readable. The arena video and stills retain the 48 px tile scale and original 744 × 764 framing.

## Open the review

Use [Launch-snake-review.command](../../../tools/launchers/Launch-snake-review.command), or run from the repository root:

```sh
versions/epsilon/tools/godot.sh --path versions/epsilon --resolution 1200x900 presentation/snake_review.tscn
```

Choose clockwise, counterclockwise or S routes, and lengths of one, two, three or six cells. Turn **Feeding** off for constant short lengths. **Bandana** only changes garment visibility: the skin, head pose, event clock and material coordinates remain identical. Space pauses, R restarts, G shows guides and O toggles shadows. Reduced motion removes secondary tip sway.

## What caused the glitch

The v1 renderer changed the neck length, collar location and cloth painting whenever it selected another head direction. Independent measurements found root jumps of 11.35–14.84 px while the head moved only about 0.00016 px. A shared numeric root inside each separate painting did not prevent those jumps between paintings.

The neck shader also inferred material coordinates from the source painting and a single head tangent, while the neck geometry bent along local path tangents. It could shear scales at turns. Blending neck geometry toward a selected face after already switching its pixels to body UVs introduced a smaller raster jump.

## Skin and clothing

- The calibrated head/body socket is now a constant 22 px behind the head in every view. Initial length sets the tail material origin. Neither changes when a head painting changes.
- One continuous body ribbon extends through the visible neck to 12 px behind the skull anchor. The head layer fades in between 16 and 14 px behind that anchor. The overlapping ribbon owns the neck pixels; a differently tessellated head view cannot replace them.
- Neck material data is supplied with actual mesh vertices, including tail-relative distance, section row and local dorsal visibility. The body and head share the same palette sampler. Fully flowing skin also follows the path completely by 18 px behind the skull. A symmetric dorsal treatment hides the side-profile row change on vertical sections without collapsing the silhouette.
- The garment is a single canonical collar sampled 36 px behind the head, capped for the shortest starting length. It follows the actual path continuously. It does not select another cloth painting when the face changes direction.
- Each of the two tips has its own measured attachment and a small secondary motion. The root neighborhood remains fixed to the collar before both are deformed onto the path. The extracted dark contours and gold embroidery move with the fabric. Stopping and pausing freeze the cloth; reduced motion removes its sway.
- Bare anatomy beneath the former garment was restored using the built-in image-generation tool. The [exact prompt and untouched result](../../source/round-21-snake-v2/) are retained. The [v2 packer](../../../tools/pack_snake_v2.swift) uses only the restoration regions and preserves the original v1 face pixels elsewhere. The canonical coral cloth is extracted from the original East artwork. [Export validation](../../exports/snake-rig-v2/validation.json) · [Bare atlas](atlas-bare-directions-v2.png) · [Cloth layers](atlas-canonical-bandana-v2.png)

## Actual verification

The full Godot 4.6.3 check passes sixteen suites. The existing directional rig suite still checks 1,081 mesh states. The independent new suite checks 188 view-boundary states, 408 exact dressed/bare skin comparisons and 183 actual GPU skin joins, plus growth, attachment, pause, reduced motion and stopped states. Its largest complete cloth vertex movement across a 4-microsecond view crossing is 0.00095 px; the socket moves at most 0.00037 px. [Before/after report](../../exports/engine-validation/snake-v2/independent-skin-cloth-v2.json) · [Suite reports](../../exports/engine-validation/snake-v2/)

Native macOS verification records 42 states including all turn midpoints, dressed/bare pairs, feeding and actual short lengths. Body coverage and envelope checks pass; paused and stopped pixels stay identical. Twelve tracked neck pixels remain **byte-identical** as the neck becomes ordinary body during held-tail growth, with the bandana removed. A further 16 bisected head-view changes check 1,360 exposed neck samples: 1,355 remain within 0.025 RGB delta, with at most three changed samples at any crossing under the small subpixel movement. Those raster comparisons complement the exact garment/skin geometry invariants.

The videos use 24 fps. Each completed H.264 file is reopened to verify dimensions, frame rate, duration and a decoded proof. [Arena encoding](snake-motion-v2.json) · [Comparison encoding](skin-cloth-comparison-v2.json)

These are native rendering and material checks. Artistic approval of the resulting cloth, skull transition and authored face changes is pending. The existing two-pose jaw cycle, live gameplay and collision integration, customization and real-phone verification remain separate work.

## Reproduce

Use the documented outside-sandbox launcher on macOS. It records the arena sequence and synchronized close-ups to separate temporary frame directories:

```sh
SINAPS_SNAKE_FRAMES=/tmp/sinaps-snake-cloth-v2-final \
  versions/epsilon/tools/godot.sh --path versions/epsilon --resolution 1200x900 \
  --script res://tests/capture_snake_skin_cloth.gd --audio-driver Dummy -- --record
```

From `versions/epsilon/`, encode to new, unused version names:

```sh
swift -module-cache-path /tmp/sinaps-swift-module-cache tools/encode_coordination_video.swift \
  /tmp/sinaps-snake-cloth-v2-final art/previews/round-21-snake-v2/snake-motion-v3.mp4 24
swift -module-cache-path /tmp/sinaps-swift-module-cache tools/encode_coordination_video.swift \
  /tmp/sinaps-snake-cloth-v2-final-comparison art/previews/round-21-snake-v2/skin-cloth-comparison-v3.mp4 24
```
