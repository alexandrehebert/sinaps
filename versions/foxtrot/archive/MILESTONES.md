# Foxtrot prototype milestones

This record preserves the design and review notes from earlier Foxtrot
iterations. Status and open questions refer to the build in the surrounding
section. See the [current plan](../PLAN.md) and the [runnable archive](README.md).

## First slice implemented

- New original Moonwell visual target, eight-direction expression study, and arena plate. Exact ImageGen prompts and raw outputs are preserved, and the runtime plate is registered to the gameplay grid.
- Playable board with keyboard steering, grid collision, fruit, growth, restart, pause and a deterministic replay.
- Original Charlie pixel artwork on a flexible neck, body and tail, with one coral wrap fitted to the neck and a ground shadow derived from the same moving pose.
- Captured at 480 × 300 with a full-board replay, matched bare and dressed stills, and all eight heading sectors. Artistic approval, Web export and physical-device checks remain open.

## Next art decisions

1. Compare the native movement and directional strip to the original Foxtrot concepts. Retouch the eye, muzzle, cream scutes or bandana where the close-up changes character between adjacent poses.
2. Review both turn senses, the shortest intended play length, and the first growth in native pixels. Check scale pattern stability and the cream connection before adding stronger secondary motion.
3. If the shapes pass review, try one local lantern light reacting to Charlie’s distance. Compare color separation and pixel edges at normal game size.
4. Verify browser and phone presentation and controls before choosing any platform or renderer change.

## Painted turnaround and feeding revision

- The original Foxtrot turnaround now provides the registered runtime head and cloth layers. The original concept supplies the body scale and cream-scute paint.
- The display raises Charlie’s neck at rest, lowers the muzzle onto approved fruit pickups, and lifts it again through recovery. Grid timing stays authoritative.
- Use the new native direction strip and raised-to-contact sequence for artistic review. Evaluate face transitions and the painted-to-flexible neck join at normal speed.

## Throat wrap on the original artwork

The original twelve-second replay is the visual reference for this fit. The archived Moonwell Original scene restores its head drawings, scale paint and travel posture, and uses the shared fruit plunge. The curved wrap follows the fitted throat edges. One triangle and one opposed knot pass behind the neck according to the view. The [fit decision](../../../docs/decisions/0007-foxtrot-throat-wrap.md) records the drawing order and attachment.
The full replay checks tight bends beyond the two paired review clips. The final hem draws as small facets so it stays visible on those bends.

## Flank drape on the original artwork

The narrow throat hem uses muted colors across the top of the neck. The folded triangle extends down the selected flank from behind the jaw, with a broader trailing edge and a smaller knot on the opposite side. Review the original Moonwell turn at quarter speed and check where each part passes behind the neck.

## Neutral B on the grid

- Implemented a turn gallery based on the selected six-pose reference. Five cells
  advance along one orthogonal rail for each of the eight quarter turns. The head
  looks into the turn and the corners round off within their tiles.
- The gold bandana has separate right-flank and left-flank attachments on the
  fitted neck. The near layer reveals the fabric as it comes into view while
  the head and body can cover the far layer.
- Review the native slow-motion reel for head posture, direction changes and
  bandana occlusion. The gallery keeps the tail on the rail. Tail slingshot
  motion and changing expressions are later animation studies.

## Neutral B reference paint and jaw fit

- The body now uses the approved pose's painted green and gold scales and white
  scutes. The texture follows the same five-cell rail around each corner.
- The wrap sits behind the lower jaw. Its wider drape and visible knot ends
  extend from their original opposing flanks.
- Review the matched-scale profile and updated slow-motion reel for art approval.

## Neutral B exact pose review

- Transferred all six approved poses at their original screenshot pixel pitch.
  The fitted bandana, head, outline and contact shadow are part of each source
  cel. The player pairs it with the original floor pixels.
- Verified the six native Godot frames against the full source panel interiors.
  The six cels cover the illustrated east-to-south turn.

## Neutral B chronological turn reference

- Added a frame-by-frame reference for all eight legal quarter turns. Each next
  pose advances the previous one by one native pixel along the same five-cell
  rail.
- Registered the source-painted head, knot and drape at game scale. The other
  head angles and the in-between views are derived artwork. Each bandana piece
  keeps its own attachment and projects from that attachment as the neck turns.
- Exported the native chronological sheets, attachment diagnostics and frame index
  for visual review. The six exact screenshot poses remain available at 1× in
  the keyframe player.

## Neutral B south-to-west painted turn

- Reuse the previous corner's south-facing runtime cel as the entry pose.
  Register four successive yaw keys to the same neck socket and match the
  crown, eye, snout, jaw and cloth landmarks before interpolating.
- Retain the approved knot pixels as a separate layer during the first yaw
  interval. Move the layer behind the jaw as the head turns so the knot
  can disappear from view on its original side.
- Captured the standalone turn with guides at 528 × 568 and 60 fps. Checked
  socket registration and all 61 yaw cels over 401 sampled poses. The
  south-to-west artwork is ready for review before applying the method to
  further corners.
- Raised the west-facing end of the body under the bandana and aligned the
  white belly with the lower silhouette. Confirmed the opening frame remained
  pixel-identical and reviewed the new join in the native west-facing pose.
- Matched the neck rise in both directions in the continuous two-turn scene.
  Adjusted scale spacing across the inner and outer bend and kept the white
  belly visible through the diagonal part of each corner. The generated
  profile reference and native frame comparison are ready for review.

## Neutral B painted contact shadow

- The contact-shadow atlas retains the painted head and belly pixels from the
  six approved grid poses and the west-facing profile reference.
- The live renderer samples each registered key at native resolution and
  interpolates between keys. The painted belly band extends beneath the scarf
  into the head shadow through the turn.


## Animation factory pilot

- The default twelve-pose scene uses the reordered east-exit drawings and
  opens on the exact east cel. Both corners share the same visible
  south-facing endpoint. The earlier launch scene and redraw studies remain
  reviewable.
- The [factory](../animation/README.md) produces numbered guides, original and
  registered art, exact source playback, native comparisons, and 60 fps
  evidence. The reusable route adapter supports signed quarter turns and
  continuous same- or opposite-sense handoffs.
- The [independent visual review](../animation/east-to-south-v1-review.md) records
  the open east muzzle pace and endpoint paint changes. The existing
  south-to-west exit has one quantified backwards-gaze finding. The
  pose 11 redraw reached sprite review, and artistic approval is pending.


## Held artwork playback

- Full-rate travel now carries held head cels through both turns. The
  existing west pose 11 is omitted in playback because it overextends the
  muzzle before the exact west endpoint.
- The [held-cel review](../animation/east-to-south-held-v2-review.md) compares
  native frames at matched times. The earlier morph and full authored
  sequence remain reviewable.


## Outline and cadence v3

- The registration pass restores a dark outer ink pixel on the interior head
  drawings. It preserves alpha, socket placement, and the endpoint drawings.
- The default route now selects seven held drawings per corner. Godot moves
  the head and body between cel changes. Compare the outline and faster pose
  holds with the [v3 capture](../animation/east-to-south-ink-v3-review.md).


## Heavier outline v4

- The head atlas adds a one-pixel outside stroke. The body renderer gives
  the mesh a stable two-pixel dark rim through the turn.
- The seven held drawings per turn keep the same timing and rail. Use the
  [matched v4 capture](../animation/east-to-south-outline-v4-review.md) to judge
  the edge weight at native scale.


## Shared outline v5

- Godot draws the head and body into one silhouette and inks its edge in
  viewport pixels. The same stroke continues across the neck and around the
  tail tip.
- The [matched west exit](../animation/east-to-south-shared-outline-v5-review.md)
  shows the edge at the bend. Seven held drawings per turn retain their
  travel timing.


## Even crown outline v6

- Registration cleans up the original dark crown band before Godot applies
  the shared stroke. The [west close-ups](../animation/east-to-south-crown-rim-v6-review.md)
  compare the turning cels with the straight profile.

## Half-resolution snake trial v1

- F5 renders the snake into a 248 × 248 layer and displays it at 2× using
  nearest-neighbor sampling. The board, contact shadow and guides use the
  usual display grid. Press **P** to compare at the current playback time.
- The seven held drawings per turn use a fixed sampling phase while the
  logical socket and the body continue along the original rail.
- Review the eye, gold scales, scarf and heavier outline in the
  [matched native captures](../animation/east-to-south-half-resolution-v1-review.md).
  Artistic approval is pending.

## Chin outline v7

- Repaint the baked ink along the exposed lower jaw in both turn strips.
  Godot supplies the exterior stroke around the same silhouette.
- The [west-facing comparison](../animation/east-to-south-chin-rim-v7-review.md)
  shows the thinner jaw line on the half-resolution grid.

## Eye, scale and scarf clusters v8

- Redraw the eyes with compact pupil and highlight clusters, the back
  scales on a 40-pixel repeat, and the scarf with broad saffron folds.
  The shape and travel of the snake stay the same.
- Review the [matched Godot poses and replay](../animation/east-to-south-pixel-clusters-v8-review.md)
  at the same camera scale. Artistic approval is pending.

## Original half-resolution artwork v9

- Start the head and bandana from empty 72 × 76 cels. The new geometry
  uses five drawn views, with pose-specific eye, muzzle and knot placement.
  Draw the body plates and cream scutes on a new 40 × 15 strip.
- Preserve the head sockets, shared south-facing cel, seven held drawings
  per turn, body mesh and travel timing. The [native comparison](../animation/east-to-south-original-pixels-v9-review.md)
  is ready for artistic review.

## Balanced head and fewer held poses v10

- Match the west face to the silhouette and proportions of the east
  profile. Center the eyes, muzzle and flap in the south-facing pose.
- Compare five holds, including entry and exit, with three holds over
  the same slide. The [cadence review](../animation/east-to-south-cadence-v10-review.md)
  shows both at the same times. F5 starts with five and supports switching
  between them during playback.

## Fitted bandana v11

- Seat the scarf around the neck through the second turn and draw a thin
  interior edge where the cloth overlaps the neck. Use the shared
  silhouette stroke along the outside of the entire snake.
- Close the gap at the knot base and move the front-facing eyes inward
  to separate them from the outline.

## Outlined wrap and west-facing fit v12

- Ink the actual cloth edge before compositing the jaw. The bandana uses
  the silhouette ink even where it crosses the body.
- Fit the wrap to the raised neck on the westward exit and separate the
  folded neck wrap from the hanging panel with color and shading.
  See the [matched native crops](../animation/east-to-south-bandana-v12-review.md).

## West-facing knot reveal v13

- Show a short fold of the far-side knot behind the raised neck near the
  westward exit. Both three- and five-pose modes use it at full west.
  Compare the [matched west-facing poses](../animation/east-to-south-knot-v13-review.md).

## Matching profile knots v14

- Use the same two-loop knot in the left- and right-facing profiles,
  reflected around the neck socket. Increase its visible width across
  the late west-turn cels and keep the fitted wrap in front.
  See the [profile and motion comparison](../animation/east-to-south-knot-v14-review.md).

## Compact bandana knot v15

- Reduce the knot in both profiles and in the front view so the triangle
  reads as the main piece of cloth. Keep the same cloth edge and neck fit.
  See the [proportion comparison](../animation/east-to-south-knot-v15-review.md).

## Matching neck profiles and broader triangle v16

- Use the same neck rise and taper in both straight profiles. Keep
  diagonal seating during the turn.
- Widen the visible triangle and reduce the knot to a small tie in
  both directions. See the [native comparison](../animation/east-to-south-bandana-v16-review.md).

## Front-to-left bandana flap v18

- Match the two upper cloth corners and the hanging tip between the
  down-facing and early left-facing drawings. Keep the flap broad
  through the second turn.
- See the [Godot comparison](../animation/east-to-south-bandana-v18-review.md)
  for the frame where the earlier flap pinched.

## Full-snake artwork v19

- Start from approved full-snake panels before cutting any sprites.
  Complete the missing angles on full-snake sheets in the same style.
- Replace the active head and bandana strips and the strip that paints
  the body and tail. The [Godot review](../animation/east-to-south-full-turn-art-v19-review.md)
  shows the registered art at the usual camera size.

## Painted outline and native pixels v20

- Keep the alpha cutouts and painted ink at the full game raster. Use a
  thin mesh edge for the body and tail, and mark the visible cloth edge
  with the original source paint.
- Tighten the cuts around four approved poses and compare every opaque
  painted pixel against the Godot capture. See the [native comparison](../animation/east-to-south-painted-edge-v20-review.md).
  Compare the [matched front and west-turn crops](../animation/east-to-south-bandana-v11-review.md).

## Full-snake turn artwork v22

- Draw the whole snake for all eight directed turns. Each turn has three
  intermediate drawings and reuses the matching straight entry and exit.
  Review the [guided grid sheets](../art/review/sluice-b-full-snake-turns-v22/README.md).
- Register the new head, cloth and body paint from those full drawings.
  The default route keeps its continuous slide and its original timing.
  Use **V** in the same scene to review every complete drawing in Godot.

## Board-registered artwork v23

- Use the approved full-board paintings as anchors for the two turns in
  the default replay. Paint the six intermediate silhouettes over
  the original grid and reuse the same south-facing handoff.
- Register the six alternate turns to measured five-cell rails.
  Compose all 40 positions on the same board pixels and keep guidance
  separate from the paint. See the [full grid and travel guides](../art/review/sluice-b-full-snake-turns-v23/README.md).
- Use the new body paint, head sprites and a single contact shadow in the
  default replay. The full-snake gallery uses the same board origin.

## Original-art steering milestones

- The standalone [Down → Left](../game/sluice/routes/down_to_left.tscn) and
  [Down → Right](../game/sluice/routes/down_to_right.tscn) scenes use source-pixel
  face and cloth plates, a continuous native-pixel body and three discrete
  gaze drawings. Scrubbing and live play share the same rendering path.
- The [refinement record](../animation/source-turn-refinement.md) documents the
  collar, outline, shadow and cream-layer changes. The [latest native evidence](../art/review/sluice-source-cream-v1/README.md)
  includes guided replays and four-pane comparisons for all three implemented turns.
- [Right → Down](../game/sluice/routes/right_to_down.tscn) now uses the same runtime cels
  in reverse gaze order on a new board-space rail. It has a separately
  composed full-snake 45° artwork plate. The [native review](../art/review/sluice-source-right-down-shadow-v2/README.md)
  records the guided replay, registration checks, and visual differences
  for review.
- [Left → Down](../game/sluice/routes/left_to_down.tscn) completes the four-turn
  original-art milestone. It uses the measured left-side lane, fitted
  collar overlap, and the separate cream mask. The [native replay and
  Down-outline refinement](../art/review/sluice-source-front-edge-v1/README.md)
  record the current result.
- [Left → Up](../game/sluice/routes/left_to_up.tscn) implements the first upward route
  using the approved Up and up-left artwork. The [native review](../art/review/sluice-source-left-up-live-v1/README.md)
  records the lower-lane shadow and rear collar checks.

## First Bites ambience prototype brief

1. Mark shadow coverage, fog pockets and wind directions on the full-map
   artwork. Review the clearest and densest moments with Charlie in a turn,
   forage on all three marked tiles, and the shutter open. Preserve the source
   artwork and prompts, and update the composition index before cutting assets.
2. Try one board-space canopy mask that drifts across the terrain over roughly
   20–30 seconds. Keep the contact shadows grounded and the painted light
   direction consistent. Once the canopy pass reads, try a small matching tint
   across Charlie's body as he passes under it. Judge the eye, scutes, bandana
   and outline at 1× before keeping the tint.
3. Isolate the broadleaf clusters and animate the tips on native-pixel cels
   around fixed stem sockets. Place most fog behind Charlie and the forage.
   Test one thin foreground ribbon
   that can cross his tail or lower flank, with reduced coverage near his
   head, forage and the exit threshold.
4. Capture the same short route with ambience off and on, plus a short idle
   clip. Review the densest fog and darkest shade at 1× and at phone fit.
   Approve First Bites before moving to The Key, then test the portal and
   scrolling cases in Portal Crossing and Vortex Riff.
