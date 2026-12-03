# Foxtrot implementation brief for Right → Down

Implement one standalone native Godot turn in Foxtrot's original-art
milestone series. Right → Down is next. It uses two original cardinal
paintings and shares a down-right 45° gaze with Down → Right. Keep the input
painting and existing review versions intact. Open the explicit milestone
scene for this work. Follow the Foxtrot instructions for the default scene
and native launches.

## Inputs

- Use [Alexandre's original six-panel painting](../art/review/sluice-b-bandana-turn-concepts-v17/full-turn.png)
  as the art authority. The top-left panel supplies Right and the top-right
  panel supplies Down. Both native plates are already cut. [Right](../debug/sluice/art/right-reference.png) ·
  [Down](../debug/sluice/art/down-reference.png)
- Read the [refinement record](source-turn-refinement.md#what-down--right-added)
  and review the [latest face pass](../art/review/sluice-source-face-refinement-v14/README.md).
  Use the existing [milestone renderer](../game/sluice/sluice_turn_demo.gd),
  [body mesh](../game/sluice/presentation/body/snake_body_mesh.gd), [rail](../game/sluice/presentation/body/curved_turn_body.gd),
  [body paint shader](../game/sluice/presentation/materials/sluice_full_body_art.gdshader),
  [head palette shader](../game/sluice/presentation/materials/sluice_head_palette.gdshader),
  [body outline shader](../game/sluice/presentation/materials/sluice_outline.gdshader),
  [asset extractor](../tools/art_pipeline/prepare_source_milestone.py) and
  [native capture harness](../tools/capture_source_milestone.gd).
- Reuse the retouched Right, 45° down-right and Down cels and their matching
  bandana shade masks. Keep eye positions, native scale, the rounded
  profile nose, continuous cream muzzle and gold forehead marks. Leave out
  mouth marks. The unedited source plates remain the comparison baselines.
  [Right cel](../archive/art/runtime/sluice-source-milestone-v1/right-head-fill.png) ·
  [45° cel](../archive/art/runtime/sluice-source-milestone-v1/diagonal-right-head-fill.png) ·
  [Down cel](../archive/art/runtime/sluice-source-milestone-v1/down-head-fill.png)
- Prepare a full-snake 45° reference on the same board for Right → Down.
  At that instant the trailing body is on the incoming horizontal lane.
  Reuse the 45° head if its join fits. The existing Down → Right reference
  has a vertical approach. Compose the new full body for this route, label
  the reference as derived and record its sources.

## Proposed rail in board coordinates

The native floor capture places the incoming grout near rows 61 and 126
and the outgoing grout near columns 374 and 439. The proposed centerlines
round those midpoints to whole native pixels. Verify them in the new scene. The existing
body rail's arc sampler already travels from a rightward tangent to a
downward one. The framing below allows a 55 px approach, a 312 px body, and
7 px of tail clearance in the 495 × 495 board.

| Landmark | Proposed 1× value |
| --- | --- |
| Incoming row | y = 94 |
| Arc entry | (377, 94), facing Right |
| Arc exit | (407, 124), facing Down |
| Outgoing column | x = 407 |
| Tail tip at start | (10, 94) |
| Head socket and tail tip at finish | (407, 443) and (407, 131) |

## Implementation and acceptance

1. Add one explicit Right → Down scene with the shared live renderer. Open
   in guided Play. Use the right arrow for approach, down arrow for queue
   or resume, R for reset, and the existing frame slider. Keep the cardinal
   review toggles with Right and Down captions. Cyan shows the rail tangent,
   gold shows the gaze of the current drawing.
2. Advance at **119 px/s at 60 Hz** along a tangent quarter-turn. Use the
   existing **6/9/9** in-bend cadence as the starting point for Right,
   45°, Down. Compare the midpoint and both cel swaps. Play and scrub until
   the tail clears by at least 7 px. Check that both the starting tail and
   the final Down head and bandana fit inside the board.
3. Keep the Right profile eye 15 px ahead of the guide. Horizontally center
   the Down head on its cell axis regardless of the bandana knot. Check
   eye positions through both swaps without resizing. Use route-relative
   landmarks to check motion during both the horizontal approach and
   vertical exit. The existing Down-start world-Y assertion covers only
   part of this route's alignment.
4. Start fitting the neck under the receiving sprite before each cel swap.
   Check the cap against opaque head or bandana pixels throughout the bend
   and handoff. The earlier Right profile exit ramp is specific to that
   collar. Reuse the overlap method and test with the new geometry. Keep
   the entry flank and its cream stripe level until the bend.
5. Carry the five-row source cream and regular **22 px** dividers into
   the incoming flank. Preserve the continuous lower cream edge and clean
   taper. On the Down exit, use native, full-width olive with centered
   gold diamonds. Check the cream cutoff as each body section turns away.
   Keep texture pitch, cream visibility and shadow orientation in board
   coordinates. Verify the live moving texture and registered still
   independently.
6. Keep the shared **3 px** outer head outline and the darker one-pixel
   inner edge on the diagonal. Blend the under-muzzle Right shadow into
   the Down footprint. Check the horizontal body shadow against the
   lower grout in the matched reference. Switch to a second bandana
   color and verify that only the masked cloth changes.
7. Capture Right, 45°, and Down at **495 × 495 and native 1×**. Each sheet
   shows source or derived artwork, Godot static reconstruction, live
   Godot and the raw artwork-to-live pixel diff. Match crop, board origin,
   pose and pixel scale. Add identical cyan travel and gold gaze guides
   after computing the diff. Report differences in body width, outline,
   cream and shadow separately. A byte-identical static reconstruction
   establishes registration.
8. Record the guided replay and show a scrubbed near-corner frame and
   the final tail-clear frame. Exercise steering, reset, the slider,
   tint, speed, overlap, eye registration and clipping. Run both existing
   native captures as regressions. The [capture harness](../tools/capture_source_milestone.gd)
   currently selects Down → Left or Down → Right. Extend it for this route
   with its input and landmark expectations. The
   [review composer](../tools/compose_source_turn_review.py) also needs
   the new registered 45° reference and pose order.
9. Use separate output folders and the
   [Foxtrot launcher](../tools/Launch-foxtrot.command). Run Godot outside
   the macOS sandbox per the repository instructions and close automated
   capture windows. Stop after this one directed turn and show the evidence.
