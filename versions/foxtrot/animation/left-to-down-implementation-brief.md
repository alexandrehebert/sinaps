# Foxtrot implementation brief for Left → Down

Implement one standalone Left → Down turn in the original-art Godot milestone series.
Use [Alexandre’s original six-panel painting](../art/review/sluice-b-bandana-turn-concepts-v17/full-turn.png)
as the authority for the snake. The bottom-right panel supplies Left. The
top-right panel supplies Down. The previous three turns provide the tested
movement, assets and evidence. Use the explicit milestone scene and preserve
the default Foxtrot launch scene. Follow the [Foxtrot run instructions](../README.md)
and the repository’s outside-sandbox requirement for Godot.

## Starting assets

- Reuse the native [Left](../archive/art/runtime/sluice-source-milestone-v1/left-head-fill.png),
  [down-left diagonal](../archive/art/runtime/sluice-source-milestone-v1/diagonal-head-fill.png)
  and [Down](../archive/art/runtime/sluice-source-milestone-v1/down-head-fill.png) cels
  with their existing bandana masks. Preserve the original head-to-body scale,
  eyes, rounded muzzle, gold face marks, and omitted mouth. Use the shared
  3 px outline and the diagonal’s darker inner edge.
- Use the registered original [Left](../debug/sluice/art/left-reference.png)
  and [Down](../debug/sluice/art/down-reference.png)
  comparison plates. Build an independent full-snake 45° derivative with
  the tail on the horizontal incoming lane to the right and the head
  looking down-left. Use the source-derived Left flank and down-left cel.
  The existing down-left diagonal reference trails vertically. Record the
  new plate’s sources and use the same floor pixels.
- Reuse the [shared live renderer](../game/sluice/sluice_turn_demo.gd),
  the [body mesh](../game/sluice/presentation/body/snake_body_mesh.gd) and the [cream-layer shader](../game/sluice/presentation/materials/sluice_full_body_art.gdshader).
  Review the [shadow correction](../art/review/sluice-source-right-down-shadow-v2/README.md)
  and [latest guided captures](../art/review/sluice-source-cream-v1/README.md)
  before changing any shared behavior.

## Rail and timing

The native floor capture puts the first two vertical grout bands at
x≈59 and x≈121–122. Their midpoint rounds to x=91. Horizontal grout at
y≈61 and y≈126 gives the same y=94 lane as Right → Down. Verify these
board coordinates at 1×.

| Landmark | Proposed board position |
| --- | --- |
| Incoming row and outgoing column | y = 94, x = 91 |
| Arc entry and tangent | (121, 94), Left |
| Arc exit and tangent | (91, 124), Down |
| Initial head socket and tail tip | (176, 94) and (488, 94) |
| Frame 40 head socket and tail tip | approximately (99, 102.5) and (409, 94) |
| Final head socket and tail tip | (91, 443) and (91, 131) |

Reuse the 30 px turn span, 55 px approach, 312 px body, and 7 px tail
clearance. Use the existing tangent arc and constant 119 px/s travel at
60 Hz, with 6/9/9 in-bend ticks for Left, diagonal, and Down. Reflect
the rail geometry while maintaining the lighting and art orientation in
board space. Confirm the initial tail and outline fit within the right edge
and the final head and bandana fit within the bottom edge.

## Carry these fixes into the turn

1. **Body and collar.** Keep the horizontal body edges and cream line
   level until the collar rise, with the artwork’s width through the
   rounded corner. Seat the cap under the receiving head or bandana
   before both cel swaps. Check eleven points across the cap each frame.
   Match the Left eye’s 15 px lead and align the Down head horizontally
   to x=91 independently of the knot. Check movement relative to the
   guide across both swaps, including vertical eye registration and scale.
2. **Cream and olive.** Use the existing Left base and RGBA cream strip
   on one mesh. Keep five straight cream rows and the source-derived
   22 px scute spacing. The lower cream edge should be continuous up to
   the clean taper. Use the alpha mask and local section angle for the
   crisp cutoff into vertical olive, with gold diamonds centered on the
   vertical body. Isolate the cream texture in a native capture. Require
   five contiguous rows at 25 straight-flank columns and zero visible
   difference when the body is fully vertical. Inspect the corner and
   passing tail before considering any change to texture sampling.
3. **Shadow.** Compare the body silhouette and shadow against the clean
   floor independently. On Right → Down the body already lined up, and
   the horizontal shadow alone stopped at row 124. The two-pixel
   footprint extension reached the grout at y=126 while row 127 stayed
   clear. Apply the same world-space horizontal reach on Left → Down
   and confirm it across multiple fully painted columns at the midpoint.
   Ease the extension out through the taper and toward vertical. Fit
   the Left-profile head footprint separately under the muzzle and cloth,
   then blend it into Down. Keep the light’s offset fixed in board space.
4. **Live controls and evidence.** Open in guided Play. Use **←** to
   approach, **↓** to queue or resume, **R** to reset and the frame slider
   to scrub. Add **0** as the fourth route switch without changing **7–9**.
   Keep the same cyan travel and gold gaze arrows in every displayed pane.
   Capture entry, 45°, and exit on identical 495 × 495 native boards with
   artwork, Godot static, live Godot, and artwork-to-live pixel diff.
   Compute raw RGB differences before overlaying the guides. Report
   body/cream alignment and shadow reach separately. On the derived
   diagonal, check opaque registration exactly and account for any
   one-value RGB rounding on the translucent shadow.
5. **Verify the complete replay.** Show a native guided replay through
   tail clearance and the three four-pane comparisons. Exercise the
   route switch, steering, reset, slider, tint mask, both cel swaps,
   shadow reach, clipping, and tail clearance. Extend the existing
   [capture harness](../tools/capture_source_milestone.gd) and
   [comparison composer](../tools/compose_source_turn_review.py).
   Run the other three native captures as regressions. Stop after this
   turn for review.
