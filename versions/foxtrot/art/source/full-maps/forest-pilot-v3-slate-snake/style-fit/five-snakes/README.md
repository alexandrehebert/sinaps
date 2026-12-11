# Five First Bites bandana fits

The [original bandana designs](bandana-designs/README.md) give each snake
its own new cloth silhouette on the same verified pose.

[All five in the existing game rig](rig-review/five-bandana-fits.webp) ·
[62 px route, occupied cells and head socket](rig-review/route-and-socket.webp)

| Concept | Full Godot render with bandana | Original painting |
| --- | --- | --- |
| Willow | [Blue-sage and narrow](rig-review/willow-full-map.webp) | [Source](willow.png) |
| Flint | [Low slate brow](rig-review/flint-full-map.webp) | [Source](flint.png) |
| Limestone | [Warm stone profile](rig-review/limestone-full-map.webp) | [Source](limestone.png) |
| Bramble | [Root-brown angular face](rig-review/bramble-full-map.webp) | [Source](bramble.png) |
| Lichen | [Green and ochre planes](rig-review/lichen-full-map.webp) | [Source](lichen.png) |

The starting paintings supplied the contours and color planes. For the
fit, every head uses the current **145 × 152 px** right-facing canvas,
the existing **(90, 81)** head socket and its current skin seat. The
body uses the current session mesh, taper and ground shadow with new
paint strips. The bandana uses the existing right-facing dye cel and
shares the head's transform. Each preview changes its dye color only.

[Actor-free map reference](../../../forest-pilot-v3/first-bites-cleanup.png) ·
[Fern paint reference](../sage-full-map.png) ·
[Exact prompts](prompts.md)

## Route and compatibility

A disposable First Bites Web scene advanced the stock session right twice,
north twice and right twice from spawn. All five previews share the
actual occupied cells, from tail to head, **(4, 7), (4, 6), (5, 6), (6, 6)**.
The gold dots in the grid review mark the cell centers. The gold ring
marks the rendered head socket. At the held instant the socket trails its
occupied head-cell center by the same 31 px as the stock snake.
[Captured rig measurements](rig-review/rig.json)

The fixture checks the legal cells, right-facing cloth resource, matching
canvas sizes and identical head and bandana transforms. It temporarily
uses the canvas group's default color composite for the new edge treatment.
The preview strips use the existing shader sampling. Their repeated
paint is a draft approximation of the source paintings.

## Reproduce the fit

1. Run [fit_preview_cels.py](fit_preview_cels.py) with the Foxtrot Python
   environment and an output directory to build the right head cels and body
   strips from the saved paintings.
2. Use the [v3 stage script](../../../forest-pilot-v3/README.md#play-and-reproduce)
   to make a disposable project. Copy the generated PNGs to
   `res://review/forest-cels/`. Copy [rig-preview.gd.in](rig-preview.gd.in)
   to `res://review/rig-preview.gd` and point the staged native review
   scene at it. The fixture extends the staged native capture script.
3. Import and export the review with the Foxtrot launcher. Run its
   windowless capture tool in native review mode with the pass prefix
   `PASS: five Forest head fits` and the failure prefix `Rig preview failed`.
   Use [build_rig_review.py](build_rig_review.py) on the resulting frames.

This verifies one right-facing fit on a real route. Other facings, turn
cels, animated bandana and face behavior, bite, clearance during portal
transit, and integration into the character selector remain open. All
production scenes and assets remain unchanged.
