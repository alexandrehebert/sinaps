# Art sources and export recipes

These recipes rebuild the raster assets consumed by Epsilon and preserve the original prompts alongside the generated masters. Commands run from `versions/epsilon/`. Swift needs a writable module cache. The commands below use `/tmp/sinaps-swift-cache`.

## Charlie

The first board’s in-game panel is the anatomy reference. Use the fully dressed master to judge the neck and bandana fit. The round 14 East sprite uses a 412 × 56 px canvas and anchor [393,30], scaled from the full master to an approximately 30 px body section. Round 17 refines the scales and lighting on that same canvas. Godot composes the shadow separately.

- Round 14 [masters and prompts](round-14-arena/charlie/) and [East sprite and anchor](../exports/arena-review-v1/).
- Round 17 [finish master and prompt](round-17-arena/charlie/finish/) and [finished East sprite](../exports/arena-review-v4/charlie-east-finish-v1.png).
- Round 12 [dressed and hidden masters, anchors, registered cuts and exact recomposition](../previews/round-12-coordination/charlie/README.md).
- Round 13 [separately painted directions, source sheets and metadata](../previews/round-13-directional/README.md).

```sh
swift -module-cache-path /tmp/sinaps-swift-cache tools/pack_arena_charlie.swift \
  art/source/round-14-arena/charlie/master-east-v2.png
swift -module-cache-path /tmp/sinaps-swift-cache art/source/round-17-arena/charlie/finish/pack.swift
swift -module-cache-path /tmp/sinaps-swift-cache tools/pack_directional_charlie.swift
```

### Character and terrain studies

Round 11 [character masters and prompts](round-11-reference/charlie/) supply the East head, separate bandana, ribbon and tail. Its [painted terrain inputs](round-11-reference/terrain/) provide four floor variants, wall and foreground props. The generated sheets are retained alongside the [character v1](../exports/reference-charlie-v1/), [character v2](../exports/reference-charlie-v2/) and [terrain](../exports/reference-terrain-v1/) exports. The [native review](../previews/round-11-reference/README.md) describes this study and its limits.

```sh
swift -module-cache-path /tmp/sinaps-swift-cache tools/pack_reference_charlie.swift
swift -module-cache-path /tmp/sinaps-swift-cache tools/pack_reference_charlie.swift v2
swift -module-cache-path /tmp/sinaps-swift-cache tools/pack_reference_terrain.swift
```

## Food

The nine biome atlas sets use 48 px cells, [24,24] sheet anchors and a 28 px centered alpha envelope. Exact source sheets, prompts, atlas versions and review boards are in the [food library](../previews/round-09-biome-food/README.md).

```sh
swift -module-cache-path /tmp/sinaps-swift-cache tools/pack_clearing_food.swift
swift -module-cache-path /tmp/sinaps-swift-cache tools/pack_biome_food.swift twilight_forest v2
swift -module-cache-path /tmp/sinaps-swift-cache tools/validate_food_exports.swift
```

The three retouched foods used in the Twilight Forest arena use 56 × 56 px PNGs and a larger silhouette. Their gold highlights and plum contours are in the artwork. The runtime draws their shadows independently. The principal edible volume excludes leaves, stems and antennae.

| Sprite | Paint bounds (x, y, w, h) | Main volume (x, y, w, h) |
| --- | --- | --- |
| Blueberry | 3, 4, 49, 49 | 5, 15, 39, 36 |
| Rose hip | 3, 7, 49, 42 | 10, 16, 32, 28 |
| Amber slug | 3, 13, 49, 30 | 5, 22, 42, 20 |

[Food master and prompt](round-17-arena/food/) · [Arena sprite exports](../exports/arena-review-v4/food/)

```sh
swift -module-cache-path /tmp/sinaps-swift-cache art/source/round-17-arena/food/pack.swift
```

## Parallel food and mechanism preparation

[Round 19](../previews/round-19-preproduction/README.md) retains new built-in image-generation masters and exact prompts for nine food sets and three mechanism families, including corrected desert transparency and a separate spike retreat revision. The common food exporter fits 56 px canvases to a 49 px silhouette and records measured main-body rectangles; it copies the three approved forest PNGs without re-encoding. Run the separate Godot shadow exporter afterward to reproduce the forest-reference contact layer. The mechanism packer preserves state PNGs, atlas rectangles, anchors, thresholds, masks and source selection. [All food inputs](round-19-preproduction/) · [Mechanism recipe and limits](../previews/round-19-preproduction/mechanisms/README.md)

```sh
swift -module-cache-path /tmp/sinaps-food-production tools/pack_food_production.swift clearing
swift -module-cache-path /tmp/sinaps-food-production tools/pack_food_production.swift desert v2
tools/godot.sh --headless --path . --script res://tests/test_preproduction_shadows.gd -- --export-shadows
swift -module-cache-path /tmp/sinaps-mechanisms art/source/round-19-preproduction/mechanisms/pack.swift
```

## Tiles and moss

The current arena uses six main slate tiles at 48 × 48 px. The source windows run between the measured joint lines in the original illustration. The [v4 atlas](../exports/arena-review-v4/tiles/floor_atlas.png) also retains two earlier moss tiles. The scene draws a separate [moss layer](../exports/arena-review-v4/moss/moss-atlas.png) with eight motifs. A 24 × 24 px crop becomes a 32 × 32 px frame with the joint at [16,16]. The packer preserves the ochre and olive pixels and checks the quadrant coverage.

| Frame | Original tile joint | Source pixel | Motif |
| --- | --- | --- | --- |
| 0 | (11, 4) | (420, 214) | Growth across the vertical seam |
| 1 | (5, 10) | (204, 430) | Branching clump on four tiles |
| 2 | (0, 5) | (26, 250) | Three clusters around a joint |
| 3 | (5, 8) | (204, 358) | Small fleck at upper left |
| 4 | (5, 11) | (204, 466) | Small round leaves |
| 5 | (1, 4) | (62, 214) | Small sprout at lower left |
| 6 | (13, 11) | (492, 466) | Trace at upper right |
| 7 | (14, 10) | (529, 430) | Long flecks across two tiles |

```sh
swift -module-cache-path /tmp/sinaps-swift-cache art/source/round-15-arena/tiles/pack.swift \
  art/previews/round-14-arena/audit/original-arena-v1.png art/exports/arena-review-v4/tiles \
  62,106,35,36 169,70,35,36 240,106,36,36 312,141,36,36 \
  384,178,36,35 456,214,36,36 384,214,36,36 204,430,36,36
swift -module-cache-path /tmp/sinaps-swift-cache art/source/round-17-arena/tiles/moss/pack.swift
```

Earlier versions include the [generated tile sheet and prompt](round-15-arena/tiles/) with its [v2 export](../exports/arena-review-v2/tiles/), and the [v3 tile crops](../exports/arena-review-v3/tiles/) from the original board. The later v4 windows line up the joints on the first pixel of each cell.

## Wall pieces

The [continuous wall exports](../exports/arena-review-v3/walls/) retain the worn caps, darker masonry and plants of the first illustration. The top wall occupies five cells from (9,0) on a 252 × 68 px canvas. The bottom wall occupies four cells from (0,11) on a 206 × 68 px canvas. Their draw offset is (-6,-4) px from the first cell. The directory also retains separate historical shadow PNGs.

The [six small-piece exports](../exports/arena-review-v4/walls/) have the same draw offset. Single blocks use 60 × 68 px, horizontal pairs use 108 × 68 px and corners use 108 × 116 px. Corners occupy (0,0), (1,0) and either (0,1) or (1,1). The [wall-shadow v11 correction](../previews/round-17-arena/wall-shadow-v11/README.md) draws an 18 px clean receiving strip below the bottom-left wall before the shared runtime shadow. This covers the old cast in the rim without changing either wall sprite or the top-right shadow. The active renderer uses the `-v2` artwork, which preserves the footprints and gives the corners coherent stone courses. [Refinement master, prompt and packer](round-17-arena/walls/refinement/) · [Wall shadow review](../previews/round-17-arena/reference-pose/wall-details-v10.png)

```sh
swift -module-cache-path /tmp/sinaps-swift-cache art/source/round-16-arena/walls/export.swift
swift -module-cache-path /tmp/sinaps-swift-cache art/source/round-17-arena/walls/export.swift
swift -module-cache-path /tmp/sinaps-swift-cache art/source/round-17-arena/walls/refinement/pack.swift \
  150,160,320,390 480,150,400,400 900,155,400,410 \
  150,555,320,390 480,550,400,400 900,550,400,455
```

The earlier generated cap and face studies retain their own [round 14 masters, prompts and packer](round-14-arena/bricks/) and [round 15 masters, prompts and packer](round-15-arena/bricks/). The cap and face export at 48 × 32 px and 48 × 16 px.

## Forest rim and foliage

The [forest perimeter](../exports/arena-review-v2/forest-rim.png) comes from the first arena. The [separate foreground leaves v2](../exports/arena-review-v4/forest-canopy-leaves-v2.png) overlap the first row. V2 removes the shifted translucent copy of the central green clump; the original painted rim and both side overhangs remain. [Native comparison and checks](../previews/round-17-arena/canopy-v2/README.md). Their 744 × 764 px canvas aligns with the arena frame, with the playfield beginning at (36,94). The runtime uses its alpha to draw the canopy shadow in the same palette as the other shadows. [Earlier composite with baked shadow](../exports/arena-review-v4/forest-canopy.png)

```sh
swift -module-cache-path /tmp/sinaps-swift-cache tools/pack_forest_rim.swift
swift -module-cache-path /tmp/sinaps-swift-cache art/source/round-17-arena/canopy/pack-v2.swift
```
