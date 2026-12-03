# New faces and cloth for the current five-turn Foxtrot build

[Native Godot art grid](head-grid-native.png) · [Grid with neck and gaze guides](head-grid-guides.png)

The 2× [generation guide](live-grid-source.png) comes from the current game
at its native pixel pitch. White marks the neck socket and gold the facing
angle. The up-right guide uses a mirrored fit study because the five current
routes never face up-right. The final up-right drawing has its own cel.

ImageGen painted the [eight heads](generated-head-grid.png) and a
[revised Down-left knot](revised-head-grid.png). The
[registration tool](../../../tools/art_pipeline/register_current_heads.py) uniformly
scales each drawing to the existing eye line or rear neck landmark. It
uses the [measured collar coverage](registration.json) to seat the fabric
on the moving body and writes a separate dye mask. Godot draws the outline,
applies the selectable fabric color, and renders the existing contact shadow
and body paint.

## Live comparison at 1×

| Turn | Entry | Diagonal | Exit |
| --- | --- | --- | --- |
| Down → Left | [Down](down-left/down-four-panel-comparison.png) | [Diagonal](down-left/diagonal-four-panel-comparison.png) | [Left](down-left/left-four-panel-comparison.png) |
| Down → Right | [Down](down-right/down-four-panel-comparison.png) | [Diagonal](down-right/diagonal-four-panel-comparison.png) | [Right](down-right/right-four-panel-comparison.png) |
| Right → Down | [Right](right-down/right-four-panel-comparison.png) | [Diagonal](right-down/diagonal-four-panel-comparison.png) | [Down](right-down/down-four-panel-comparison.png) |
| Left → Down | [Left](left-down/left-four-panel-comparison.png) | [Diagonal](left-down/diagonal-four-panel-comparison.png) | [Down](left-down/down-four-panel-comparison.png) |
| Left → Up | [Left](left-up/left-four-panel-comparison.png) | [Diagonal](left-up/diagonal-four-panel-comparison.png) | [Up](left-up/up-four-panel-comparison.png) |

The original and static panels retain the independent comparison artwork.
The live panels use the new heads. The difference panels compare original
artwork with current live pixels.

[ImageGen prompts](prompts.md) · [Frame checks](verification.json)

The registered [food-attack face set](../../../archive/art/runtime/sluice-current-food-attack-v1/README.md)
keeps the same sockets and head dimensions for all eight headings. The three
rear-facing views intentionally retain the back-of-head artwork; the five
visible muzzle views have open-bite variants.
