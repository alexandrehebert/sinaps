# Initial biome food finish v1

Clearing, Twilight Forest, Desert and Ice each have eight static food exports in the larger finish introduced by the approved Twilight Forest food. Each transparent frame is 56 × 56 px, with a maximum 49 px painted extent for a 48 px logical cell. Material highlights and broken plum contours belong to the artwork; contact and cast shadows remain a separate presentation layer.

- [Clearing](clearing-v1.png): insects, worm, snail, mouse and berries.
- [Twilight Forest](twilight_forest-v1.png): the five remaining species join exact copies of the approved blueberry, rosehip and amber slug PNGs. Those three files are byte-identical to the arena exports.
- [Desert](desert-v1.png): arid food, small prey and fruit. The first generated sheet incorrectly contained an opaque white backdrop. It is retained as `source-v1.png`; the selected transparency correction is `source-v2.png` with its exact edit prompt.
- [Ice](ice-v1.png): silver fish, shrimp, frost moth, vole, grub, berries and fantasy crab.

The orange rectangles are manually measured main edible-body bounds in the 56 px frame. Pivots are the center of those rectangles. Leaves, feelers, extending legs, long tails and outline are excluded. The rectangles are review measurements, rather than collision geometry; ordinary food still occupies one logical cell, scores one point and adds one cell.

Sources, exact built-in image generation prompts, body layouts and provenance are in [`art/source/round-19-preproduction/`](../../../source/round-19-preproduction/), one directory per biome. Selected exports and atlas manifests are in [`art/exports/food-production-v1/`](../../../exports/food-production-v1/).

## Checks performed

From `versions/epsilon/`:

```sh
swift -module-cache-path /tmp/sinaps-food-initial tools/pack_food_production.swift clearing
swift -module-cache-path /tmp/sinaps-food-initial tools/pack_food_production.swift twilight_forest
swift -module-cache-path /tmp/sinaps-food-initial tools/pack_food_production.swift desert v2
swift -module-cache-path /tmp/sinaps-food-initial tools/pack_food_production.swift ice
```

All four exporters pass with eight reviewed body rectangles per biome. All four labeled contact sheets were inspected at 4× nearest-neighbour scale for subject identity, order, material separation, silhouette isolation and the orange body rectangles. An independent JSON check confirms 32 frames and every anchor's equality to its body rectangle's center. A byte comparison confirms the three approved forest copies are unchanged.

These are static finish proposals. Artistic approval, idle animation, finished native floors for the other biomes, bandana readability on each floor, and phone checks remain pending. The coordinator's integration evidence records the actual Godot scene and full checks separately.
