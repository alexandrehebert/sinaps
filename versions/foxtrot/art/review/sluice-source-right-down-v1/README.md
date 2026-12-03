# Foxtrot Right → Down at native 1×

Open [Sluice Source Right Down](../../../game/sluice/routes/right_to_down.tscn) in
Godot with **F6**. **→** approaches the bend, **↓** queues the turn or
resumes from the slider, and **R** resets. **1** and **2** show the
registered cardinal references. **3** switches between their static and
live renderings. **P** returns to playback.

[Native 60 fps replay](right-to-down-native.mp4) ·
[Scrubbed midpoint](timeline-frame-40.png) · [Tail clear](tail-clear.png)

| Pose | Four-pane comparison | Raw RGB diff before guides |
| --- | --- | --- |
| Right | [Original paint, Godot static, live and diff](right-four-panel-comparison.png) | [Pixels](right-pixel-diff.png) |
| 45° | [Derived artwork, Godot static, live and diff](diagonal-four-panel-comparison.png) | [Pixels](diagonal-pixel-diff.png) |
| Down | [Original paint, Godot static, live and diff](down-four-panel-comparison.png) | [Pixels](down-pixel-diff.png) |

Each pane uses the same 495 × 495 board at native scale. The cardinal source
panes use the [original six-panel artwork](../sluice-b-bandana-turn-concepts-v17/full-turn.png)
with whole-pixel grid registration. They show the original painted body poses.
The [full-snake diagonal plate](../../../debug/sluice/art/diagonal-right-down-reference.png)
uses the existing 45° head and cloth cutouts, source-derived flank strip, an
independently drawn quarter-circle section, and a new contact shadow. The
[plate builder](../../../tools/art_pipeline/prepare_right_down_reference.py) runs outside
the Godot renderer. Cyan shows the rail tangent and gold shows the gaze.
The display diff amplifies the RGB differences before adding identical guides.

## What the comparisons show

- **Width and outline.** In the Right registered still, both straight
  silhouettes span rows 204–240 at x=145 and x=180. Farther along that flank
  the live bottom edge is one pixel lower at x=220 and x=265. The Down still
  also has one-pixel edge differences along its straight body. The live 45°
  head uses the same 3 px outer ink as the other cels and retains its dark
  inner transition. The tail and corner outlines account for visible
  differences in the cardinal diff panes.
- **Cream and scales.** The Right source and live cream runs cover rows
  231–235 at the measured straight sections. The reference and live 45° run
  cover rows 104–108 there. The live retains its 22 px scute spacing and
  the olive texture on the vertical exit. The source and live scale
  clusters still vary around the cardinal corners and the tip.
- **Shadow.** The Right live footprint reaches row 252 at all four sampled
  columns. The source reaches the same row at three and extends to 255
  at x=180. Mid-turn, the live body shadow stops at row 124, two pixels
  before the derived artwork at the y≈126 grout. Its head shadow spreads
  farther behind the bandana. The static cardinal panes match byte for byte.
  The diagonal static pane matches the opaque paint exactly and varies by
  at most one RGB value per channel on translucent shadow pixels because
  Pillow and Godot round the blend differently.

## Verified in native Godot 4.6.3

- Right → Down captured 214 native frames at 60 Hz. Speed stayed at
  119 px/s, with 0.0005 px maximum chord error per full tick. Right,
  diagonal and Down held for 6, 9 and 9 in-bend ticks. The head and tail
  completed at (407, 443) and (407, 131), with 7 px of tail clearance.
- Exercised keyboard steering, reset, slider seeking and resume.
  Checked that the Right profile eye leads the guide by 15 px and the
  Down head centers on the outgoing column independently of the cloth.
  Eleven cap samples stayed underneath the head or cloth each frame.
  The final head silhouette fit the board. An alternate blue palette
  changed pixels only within the cloth mask.
- Native Down → Right and Down → Left capture regressions passed, with all
  214 replay frames for each route matching the prior capture pixel for
  pixel. The default Foxtrot scene also passed a launch smoke test.

To reproduce the replay frames, pass an existing output directory to
`versions/foxtrot/tools/Launch-foxtrot.command --script res://tools/capture_source_milestone.gd -- /absolute/output right-down`.
Use `python3 versions/foxtrot/tools/compose_source_turn_review.py /absolute/output --route right-down`
with Pillow to rebuild the review panes.
