# Shared body texture in live Foxtrot

The [preferred straight-Up artwork](../sluice-source-left-up-art-v1/source/up-imagegen.png)
matches the user attachment byte for byte. The
[extractor](../../../tools/art_pipeline/prepare_source_back_paint.py) samples its olive
and gold interior into one 368 × 32 native paint strip. The live milestone
shader uses the strip along the body on straights, bends and tapers. The
cream keeps its own mask and source colors. The existing mesh, head cels,
outline, shadow and source comparison plates stay in place.

[All five replays through tail clearance](all-five-live.mp4) ·
[Before and after on two body positions](body-paint-before-after.png)

| Turn | Native guided four-pane comparisons with pixel diffs |
| --- | --- |
| Down → Left | [Entry](down-left/down-four-panel-comparison.png) · [Midpoint](down-left/diagonal-four-panel-comparison.png) · [Exit](down-left/left-four-panel-comparison.png) |
| Down → Right | [Entry](down-right/down-four-panel-comparison.png) · [Midpoint](down-right/diagonal-four-panel-comparison.png) · [Exit](down-right/right-four-panel-comparison.png) |
| Right → Down | [Entry](right-down/right-four-panel-comparison.png) · [Midpoint](right-down/diagonal-four-panel-comparison.png) · [Exit](right-down/down-four-panel-comparison.png) |
| Left → Down | [Entry](left-down/left-four-panel-comparison.png) · [Midpoint](left-down/diagonal-four-panel-comparison.png) · [Exit](left-down/down-four-panel-comparison.png) |
| Left → Up | [Entry](left-up/left-four-panel-comparison.png) · [Midpoint](left-up/diagonal-four-panel-comparison.png) · [Exit](left-up/up-four-panel-comparison.png) |

The four panes are artwork, Godot static, live Godot and artwork-to-live
pixel diff. The diff intentionally shows the new live paint against the
earlier artwork. Each route folder also contains the raw RGB diffs.

All five native 214-frame captures passed at 119 px/s with 7 px of
tail clearance, five contiguous cream rows on the straight, and zero
visible cream on the vertical body. The Left → Up horizontal and
vertical interior samples use exact RGB colors from the new strip.
Its sampled cream and shadow rows retain their previous live pixels.
The static reference reconstructions remain pixel-identical to
previous captures. The default Foxtrot scene passed a launch smoke test.
