# Left → Down in native Foxtrot

Open [Left → Down](../../../game/sluice/routes/left_to_down.tscn) with **F6**, or
press **0** in any original-art milestone. **←** approaches the corner,
**↓** queues or resumes the turn, **R** resets, and the frame slider scrubs
through tail clearance. **1** and **2** review the original Left and Down
poses. **3** switches their Godot comparison between live and static.
**P** returns to Play.

[Native replay](left-to-down-native.mp4) ·
[Scrubbed midpoint](timeline-frame-40.png) · [Tail clear](tail-clear.png)

| Pose | Guided four-pane comparisons | Raw RGB pixel diff |
| --- | --- | --- |
| Left | [Entry](left-four-panel-comparison.png) | [Pixels](left-pixel-diff.png) |
| 45° | [Midpoint](diagonal-four-panel-comparison.png) | [Pixels](diagonal-pixel-diff.png) |
| Down | [Exit](down-four-panel-comparison.png) | [Pixels](down-pixel-diff.png) |

Each comparison places the artwork and Godot static reconstruction above
the live Godot render and the artwork-to-live pixel diff. All panes use the
same 495 × 495 native crop. Cyan marks travel, gold marks gaze. The diff
uses the render before guides. The [original painting](../sluice-b-bandana-turn-concepts-v17/full-turn.png)
supplies the cardinal plates. The [derived diagonal](../../../debug/sluice/art/diagonal-left-down-reference.png)
uses the existing diagonal head, cloth mask, source-derived Left flank and
a separately composed elbow, taper and board-space shadow.
[Diagonal plate builder](../../../tools/art_pipeline/prepare_right_down_reference.py)

At the diagonal, both straight-body silhouettes span rows 74–113, and
the cream uses rows 104–108 at the four sampled columns. The body shadow
reaches the lower grout at row 126 and leaves row 127 clear. The raw diff
still shows differences in texture and the shapes of the head shadow
and tail. Both cardinal static reconstructions match their registered
artwork exactly. The diagonal reconstruction matches the opaque paint
exactly and differs by at most one RGB value per channel on translucent
shadow pixels due to rounding in the composite.

## Native Godot verification

- The 214-frame replay runs at 119 px/s with 6/9/9 bend ticks at 60 Hz.
  Frame 40 records 134.2° travel and 135° gaze. The tail clears by 7 px.
- Checked the 15 px Left eye lead, horizontal centering of the Down
  face, native sprite scale and the eye line at both swaps. Eleven
  samples across the neck cap stay under opaque head or bandana pixels
  each frame. The initial tail and final face fit inside the board.
- Exercised steering, reset, slider and all four route keys. The tint
  changes only the bandana. The cream mask gives five contiguous rows
  across 25 sampled straight-flank columns and disappears fully in the
  vertical view.
- All 214 guided board frames in each of the three earlier route
  captures match the prior versions pixel for pixel. The default
  Foxtrot scene passed a launch smoke test.
