# Foxtrot implementation brief for Left → Up

Prepare the new facing artwork first, then implement one standalone Left → Up
turn in the original-art Godot milestone series. Left is an established
approach. This is the first Up-facing route in the series. Use
[Alexandre’s original six-panel painting](../art/review/sluice-b-bandana-turn-concepts-v17/full-turn.png)
as the authority for the snake, the native pixel scale and the floor.
Keep the existing comparison plates and four playable turns available.
Use the explicit milestone scene and the [Foxtrot launcher](../tools/Launch-foxtrot.command).

## Artwork to prepare before integration

| Pose | Required source and review plate |
| --- | --- |
| Left entry | Reuse the exact [registered Left plate](../art/runtime/sluice-source-milestone-v1/left-reference.png), its [live head](../art/runtime/sluice-source-milestone-v1/left-head-fill.png), and the existing cloth mask. |
| Up-left midpoint | Author one new rear three-quarter head and bandana at −135°. Build a full-snake board plate with the tail trailing to the right on the incoming horizontal lane. Keep the 45° head aimed up-left and fit the neck where it meets the head or cloth. |
| Up exit | Author one new rear-facing head and bandana, then make a full-snake straight Up plate at the finish landmarks below. It is the reusable Up artwork for future turns. The natural rear view should read as the same character from the crown, silhouette, pattern and cloth attachment. Show facial features only where the artwork’s camera angle would reveal them. |

The original six panels supply the Left profile, the visible cloth and
scale paint, and source proportions. They contain no Up or up-left angle.
The [early sprite commission](../art/archive/sprite-commission/) has an Up
study. Keep the current original painting as the authority for pixels and
identity. Use it for all new paint decisions. Use the floor and the
current Left scene to register the new drawings.

For each new view, preserve the head-to-body ratio, olive and gold
palette, pixel spacing, and native head size. Map the cloth knot to the
same physical side as the view turns. Fit the rear cloth to the neck,
with continuous occlusion and no mouth line. Paint a clean silhouette
for the shared 3 px runtime outline. Carry forward the smoother right
cheek and bandana contour from the
[Down outline refinement](../art/review/sluice-source-front-edge-v1/README.md)
as contour guidance. Derive the head fill and cloth shade mask from
each accepted drawing. Keep the authored full-snake reference plates
separate from Godot’s live rendering. Show both new full-snake plates
as an intermediate review before integrating them. Label them as
new artwork based on the original.

## Rail and timing

The native floor capture places the lower horizontal grout near rows
381 and 442. Their midpoint rounds to y=412. Reuse the measured left
cell axis x=91. Compare the captured positions to the floor at native 1×.

| Landmark | Proposed board position |
| --- | --- |
| Incoming row and outgoing column | y=412, x=91 |
| Arc entry and tangent | (121, 412), Left |
| Arc exit and tangent | (91, 382), Up |
| Initial head socket and tail tip | (176, 412), (488, 412) |
| Frame 40 head socket and tail tip | approximately (99, 403.5), (409, 412) |
| Final head socket and tail tip | (91, 63), (91, 375) |

Use the existing 30 px tangent arc, 55 px approach, 312 px body, and
7 px tail clearance. Start with 119 px/s at 60 Hz and 6/9/9 in-bend
ticks for Left, up-left, and Up. Check that the final Up sprite and its
outline fit at the top of the board once the new neck socket is set.
Check the starting tail and ink on the right edge.

## Integration and acceptance

1. **Registration and silhouette.** Keep the Left profile eye 15 px
   ahead of its guide. Center the Up head horizontally on the lane
   independently of the knot. For the rear view, track a crown landmark
   and the neck socket through the head swap. Align the authored gaze
   to the clean camera angle and keep the native raster unscaled.
   Check eleven samples across the neck cap at every frame, including
   both swaps. Fit the leftward collar for the upward bend and preserve
   full body width through the elbow.
2. **Cream and texture.** Use the existing base and cream mask on the
   same body mesh. Keep five contiguous rows and 22 px scute spacing
   on the straight, a clean lower edge and taper, and zero visible
   cream on the fully vertical body. Confirm gold diamonds stay centered.
   Check the screen-facing flank through the mirrored bend so the stripe
   never jumps to the upper edge. Preserve the current shadow and
   texture conventions in board space.
3. **Shadows.** Measure body width and shadow reach independently against
   the clean floor. Compare the horizontal shadow to this lane’s own
   lower grout at y≈442–443. The earlier y=126 check was specific to the
   top lane. Set the stopping row from the registered Left → Up artwork,
   then test several straight columns and the next row of floor. Fit the
   head shadow under the rear-facing crown and cloth separately with the
   same board-space light direction. Check it at all three cels.
4. **Live view and comparisons.** Open in guided Play. Use **←** to
   approach, **↑** to queue or resume, **R** to reset and the slider to
   scrub. Keep the four existing shortcuts. Capture three matched
   495 × 495 native 1× sheets with reference artwork, Godot static,
   live Godot and pixel diff. Add the same cyan travel and gold gaze
   guides after computing the diff. Keep the angle labels clear of
   the head. Check identical opaque registration and measure shadow
   compositing separately. Show the live Godot view and guided replay
   through tail clearance.
5. **Regression checks.** Exercise steering, reset, slider, palette
   isolation, head and body registration, consistent speed, cream
   cutoff, shadow reach and clipping. Run the other four native
   turns and preserve earlier art and captures. Use the
   [capture harness](../tools/capture_source_milestone.gd) and
   [comparison composer](../tools/compose_source_turn_review.py)
   and follow the repository’s outside-sandbox Godot instructions.
