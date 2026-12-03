# Next Foxtrot turn brief

Implement one new native Godot turn using Alexandre's 1536 × 1024 six-panel
snake painting as the visual source. Open
`res://game/sluice/routes/down_to_left.tscn` and read
[the Down → Left postmortem](source-turn-refinement.md). For this run, build
**Down → Right**, the other steering option from the same approach. Preserve
Down → Left as a regression case. Use Foxtrot's actual movement, palette,
outline, shadow and capture code. Keep this original-art milestone separate
from the default prototype and the Epsilon factory. Use the supplied image
and documented derivatives of it as the art inputs.

1. Use exact source paint for the Down and Right anchors. In the missing
   down-right 45° view preserve the original character, silhouette, natural
   eye positions, olive and cream pixels, gold diamonds and saffron folds.
   Prepare a full-snake reference for the missing view, with provenance.
   Extract clean transparent head/cloth and body assets at the native raster.
   Use reflection only where it preserves the source silhouette and shading
   well enough to review. Reuse the actual Right profile in the painting.
   Omit a mouth if its mark is too fine to read at 1×.
2. Keep the head-to-body ratio and identical in-game scale, anchor the neck
   to the guide and verify the eye height through each cel swap. Center the
   vertically facing head horizontally in its cell independently of the
   bandana knot. Body and cream flank stay level on the horizontal row and
   rise together into the collar. Keep the actual cloth edge visible over
   an unbroken body.
3. Match source texture pitch and width along the body. Keep gold diamonds
   centered, full-width native olive on vertical runs, a crisp cream cutoff
   at the bend, and one clean trace of cream through the horizontal taper.
   Keep a uniform native outline at the crown and around the cloth, including
   its overlap. Share one tintable cloth palette with a strict mask and one
   independently rendered contact shadow with the original footprint.
4. Move along cell centerlines into and out of a tangent quarter turn.
   Show travel and gaze arrows all the way through the turn. Use a constant
   119 px/s, 60 Hz reference cadence. Keep a visible 45° cel within the first
   third of the arc, then progress to Right using the baseline frame holds.
   Scrub the exact game frames and play until the tail clears the corner.
5. Publish the full reference and the same native 495 × 495 crop from the
   source-art placement, Godot static and live Godot, alongside a pixel
   diff. Show all four with identical guides after computing the raw diff.
   Do this for the two anchors and the full intermediate, and show the
   guided live motion and tail clearance. Confirm normal steering, frame
   slider, tint and prior turn. State what is source-exact, what was derived,
   and what remaining differences are visible. Stop at one new turn.
