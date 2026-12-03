# Down → Right horizontal outline

[The horizontal body at matching scale](horizontal-outline-closeup.png) ·
[Native Godot replay](down-to-right-native.mp4)

In the registered Right comparison, both the artwork and the live silhouette
measure 37 pixels high. The old live capture sat one pixel high and put two
interior ink rows on the upper flank. The live silhouette now occupies
rows 204–240, matching the artwork across the 126-column sampled span. The
stationary body paint is sampled on its original rows, with five continuous
cream rows at 231–235. The upper flank in Right gameplay also uses the
single interior ink row. The moving geometry and route are unchanged.

Mean absolute RGB error in the sampled horizontal section fell from 23.17
to 6.31 per channel. The remaining diff includes differences in the texture,
ink color and shadow. All 214 guided Down → Left frames matched the previous
capture.

Each 1× comparison shows the artwork, Godot static, live Godot and a pixel
diff. The same guides are applied to all four panes.

- [Down](down-four-panel-comparison.png)
- [45°](diagonal-four-panel-comparison.png)
- [Right](right-four-panel-comparison.png)

[Previous review](../sluice-source-down-right-v4/README.md)
