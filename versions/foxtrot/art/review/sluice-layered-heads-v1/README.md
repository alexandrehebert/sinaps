# Connected head and body

[Godot with and without the bandana](with-without-bandana.png) · [Right-facing join before and after](right-join.png) · [ImageGen prompt](prompt.md)

Each bare head has an opaque overlap region behind the jaw. At every frame,
the body seats its last cross-section at the nearest point in that region.
The head and body share one outline. The bandana and its tint are a separate
sprite fixed to the same head origin. **B** toggles the bandana in Godot.

The five current routes include seven headings. Up-right has a registered
bare head and a tested skin region, ready for a route that uses it.

| Turn | Entry | Diagonal | Exit |
| --- | --- | --- | --- |
| Down → Left | [Down](down-left/down-four-panel-comparison.png) | [Diagonal](down-left/diagonal-four-panel-comparison.png) | [Left](down-left/left-four-panel-comparison.png) |
| Down → Right | [Down](down-right/down-four-panel-comparison.png) | [Diagonal](down-right/diagonal-four-panel-comparison.png) | [Right](down-right/right-four-panel-comparison.png) |
| Right → Down | [Right](right-down/right-four-panel-comparison.png) | [Diagonal](right-down/diagonal-four-panel-comparison.png) | [Down](right-down/down-four-panel-comparison.png) |
| Left → Down | [Left](left-down/left-four-panel-comparison.png) | [Diagonal](left-down/diagonal-four-panel-comparison.png) | [Down](left-down/down-four-panel-comparison.png) |
| Left → Up | [Left](left-up/left-four-panel-comparison.png) | [Diagonal](left-up/diagonal-four-panel-comparison.png) | [Up](left-up/up-four-panel-comparison.png) |
