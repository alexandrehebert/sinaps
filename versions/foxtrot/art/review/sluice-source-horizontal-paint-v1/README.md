# Horizontal cream and diamond placement

The [horizontal attachment](../sluice-source-left-up-art-v1/source/up-left-imagegen.png)
supplies the cream colors and divider paint. The
[extractor](../../../tools/art_pipeline/prepare_source_back_paint.py) samples five
rows between the green and the lower ink. The olive and gold still use
the preferred Up artwork. The shader shifts the green texture across
the body to center the gold in the visible green band. As the body
turns vertical, that shift eases back to the body center and the cream
cuts off with its existing mask.

[Before and after](horizontal-before-after.png) ·
[All five live turns](all-five-live.mp4)

| Turn | Native guided four-pane comparisons |
| --- | --- |
| Left → Up | [Left](left-up/left-four-panel-comparison.png) · [45°](left-up/diagonal-four-panel-comparison.png) · [Up](left-up/up-four-panel-comparison.png) |
| Down → Left | [Down](down-left/down-four-panel-comparison.png) · [45°](down-left/diagonal-four-panel-comparison.png) · [Left](down-left/left-four-panel-comparison.png) |
| Down → Right | [Down](down-right/down-four-panel-comparison.png) · [45°](down-right/diagonal-four-panel-comparison.png) · [Right](down-right/right-four-panel-comparison.png) |
| Right → Down | [Right](right-down/right-four-panel-comparison.png) · [45°](right-down/diagonal-four-panel-comparison.png) · [Down](right-down/down-four-panel-comparison.png) |
| Left → Down | [Left](left-down/left-four-panel-comparison.png) · [45°](left-down/diagonal-four-panel-comparison.png) · [Down](left-down/down-four-panel-comparison.png) |

Each sheet uses the reference artwork, Godot static reconstruction,
live Godot and the artwork-to-live pixel diff. The guide overlay is
added after computing the diff. Raw RGB diffs are in the route folders.

The gold centroid landed within one native pixel of the horizontal
green band’s midpoint in all five captures. The cream was five
contiguous rows across the measured straight sections and disappeared
on the vertical body. The fully vertical Up capture matched the previous
render pixel for pixel. All five replays ran through tail clearance.
