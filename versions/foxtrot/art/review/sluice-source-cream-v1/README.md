# Cream-layer review in Foxtrot

[All three native replays side by side](all-three-live.mp4). Each plays
through tail clearance with the grid, cyan travel and gold gaze guides.
In the live Godot window, **7**, **8**, and **9** switch between the
turns. The slider pauses and scrubs the selected turn.

| Turn | Native replay | Guided four-pane comparisons | Raw pixel diffs |
| --- | --- | --- | --- |
| Down → Left | [Replay](down-left/native.mp4) | [Entry](down-left/down-four-panel-comparison.png) · [45°](down-left/diagonal-four-panel-comparison.png) · [Exit](down-left/left-four-panel-comparison.png) | [Entry](down-left/down-pixel-diff.png) · [45°](down-left/diagonal-pixel-diff.png) · [Exit](down-left/left-pixel-diff.png) |
| Down → Right | [Replay](down-right/native.mp4) | [Entry](down-right/down-four-panel-comparison.png) · [45°](down-right/diagonal-four-panel-comparison.png) · [Exit](down-right/right-four-panel-comparison.png) | [Entry](down-right/down-pixel-diff.png) · [45°](down-right/diagonal-pixel-diff.png) · [Exit](down-right/right-pixel-diff.png) |
| Right → Down | [Replay](right-down/native.mp4) | [Entry](right-down/right-four-panel-comparison.png) · [45°](right-down/diagonal-four-panel-comparison.png) · [Exit](right-down/down-four-panel-comparison.png) | [Entry](right-down/right-pixel-diff.png) · [45°](right-down/diagonal-pixel-diff.png) · [Exit](right-down/down-pixel-diff.png) |

The [source extractor](../../../tools/art_pipeline/prepare_source_milestone.py) writes
green and gold base paint and an RGBA cream texture with an explicit alpha
mask. Recompositing the two produces the existing painted strip pixel for
pixel for both flanks. The [live shader](../../../game/sluice/presentation/materials/sluice_full_body_art.gdshader)
uses the mask and the local section angle to select which cream texels
remain visible. The two layers share the mesh and body-length sampling,
keeping the existing spacing of the scutes. The green transition to the
vertical texture is independent of cream visibility.

Native checks isolated the cream layer in all three scenes. Each showed
five contiguous rows across 25 sampled straight-flank columns and zero
affected pixels when fully vertical. The registered cardinal comparison
captures match the prior version pixel for pixel. Compared with the last
live replays, 26 Down → Left, 15 Down → Right and 16 Right → Down frames
changed in their board pixels. The changes are concentrated around the
cream cutoff and nearby green texels through the bend.

Each turn recorded 214 frames at 60 Hz, held 6/9/9 bend ticks, and cleared
the tail by 7 px. Godot also checked the three route keys, bandana tint
isolation, and the Right → Down shadow reaching the lower grout. The
artwork-to-live diff continues to show the authored and live differences
in the head shadows, tips and corners.
