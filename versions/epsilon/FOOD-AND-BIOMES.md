# Food and Biomes

A map references a `biome_id`. The biome supplies environment art, lighting, sound, food and an adapted palette for shared UI components. The map defines walkability, hazards, portals and game rules. Clearing and Twilight Forest are distinct biomes, each with its own atmosphere. The menu uses the map and biome selection to choose the presentation.

## Biome roster

Nine sets of eight stationary food silhouettes are exported and load in the art review. The [production-finish v1 library](art/previews/round-19-preproduction/README.md) carries the forest's pixel clusters, richer material shading and broken plum contours across all 72 appearances. It preserves the three approved Twilight Forest foods exactly and supplies measured main-body pivots and separate stepped contact shadows. Each other biome still needs review on its own floor with its lighting and all bandanas. Animations, finished levels and the full game are separate production steps. [Earlier food gallery](art/previews/round-09-biome-food/README.md) · [Approved Twilight Forest](art/previews/round-17-arena/reference-pose/README.md)

| Biome ID | Visual identity | Candidate setting or ingredient |
| --- | --- | --- |
| `clearing` | Forest clearing, stone and soft pockets of light. | Early routes, crickets, beetles and berries. |
| `twilight_forest` | Plum stone, moss and warm leaf edges. | Stone walls, blueberry, rosehip and amber slug. |
| `desert` | Dry sandstone, sand and warm light. | Open passages, rolling obstacles and arid-world food. |
| `ice` | Blue ice, frost and snow borders. | Readable crossings and small cold-climate food. |
| `marsh` | Water, reeds and humid green tones. | Raised crossings and wetland food. |
| `crystal_cave` | Indigo stone, cyan and amethyst light. | Chambers, portals and cave food. |
| `volcano` | Dark rock and glowing lava outside walkable terrain. | Narrow routes and readable heat cues. |
| `sunken_ruins` | Worn masonry and dark water. | Bridges, rooms and aquatic food. |
| `tropical` | Exploratory warm stone and palms. | Banana, mango, papaya, pineapple, passion fruit, coconut and two insects. |

The [catalogue](data/design/food-catalogue.json) records food IDs, species, categories, selected atlas frames and current asset status. Clearing, Twilight Forest, Desert and Ice are initial candidates. The five other biomes remain exploratory. Each biome selected for play needs a readable floor, wall connections, borders, lighting, an interface treatment and a thumbnail. The first proposed campaign route is in Clearing. Twilight Forest supplies the fixed visual baseline for upcoming animation trials. Ice uses ordinary movement until a level explicitly defines a different rule.

## Gameplay and assortment

Food is stationary, stylized and visually distinct from moving hazards and predators. Every ordinary item has the shared `standard_growth` effect of one point and one cell. Insects may twitch and small animals may breathe in idle animation. A moving prey mechanic would require its own gameplay design.

For arcade, shuffle the eight available visual IDs in a seeded bag. Show each once per bag and avoid immediate repeats across reshuffles. Choose an allowed free cell from the reachable play area. Exclude cells occupied by Charlie, non-walkable terrain, active hazards, closed doors and portals. Food identity and theme do not alter spawn count or growth.

For campaign, place each item by ID in level data. Keep the count and optional detours compatible with the intended maximum body length and hazard windows. A short route can show four to six of the set, with the other items shown on later maps. A collection objective uses an item count or a suitable icon for the biome.

## Placement and shadows

Center the rectangle of the **main edible volume** on its cell. For a strawberry, center the red flesh. Exclude leaves, stalks, legs that extend from the body, antennae, long tails, outline and shadow. The visible silhouette may extend across the painted joint. The item occupies one cell, and all idle frames share the same pivot and use a stable envelope.

The catalogue's original pilot sheets use 48 px frames with a 28 px drawing envelope. Production-finish v1 uses 56 × 56 px transparent canvases with a 49 px maximum silhouette axis and measured edible-body rectangles for all 72 foods. These are separate review bindings in `production_review`; existing `static_export` bindings remain available to the older studies. The pivot is the body's rectangle center, so it can differ from [28,28]. The review mode matching the original illustration uses its painted positions; **Arena** applies cell-center placement. Use the mode appropriate to the check. [Food source measurements](art/source/README.md#food) · [v10 native captures](art/previews/round-17-arena/reference-pose/README.md)

Draw the silhouette with a crisp aubergine edge and brief highlights. Place a short contact shadow under the volume and let it fall off slightly to either side. Twilight Forest uses a separate plum shadow with a stronger contact and lighter stepped outskirts. The shadow follows the item's ground anchor. [Lighting and pixel scale](ART-DIRECTION.md#twilight-forest-arena)

Production-finish v1 exports one separate shadow PNG per food using the approved forest's five opacity steps on a 3 px lattice. Each shadow draws at sprite origin plus [-6,-6]. The shared plum hue is a reference palette; final biome lighting remains pending. The native gallery uses diagnostic biome swatches at 48 px cell scale rather than claiming completed biome terrain.

## Idle motion and ingestion

First idle studies are a blueberry leaf twitch, a rosehip glint and a small amber slug tentacle motion. Use small two-to-four-frame loops on staggered timings. Keep cell, pivot and silhouette bounds consistent and offer reduced motion. Check readability beside the foliage breeze on the actual floor.

The simulation accepts consumption once. Presentation times the bite to visible contact, then removes the item and starts the swallow and digestion effect. The bulge travels along the actual body path, including corners and portal breaks, and keeps the same reference volume for ordinary food. Use a stylized disappearance with optional small particles. [Ingestion and digestion contract](COORDINATION.md#ingestion-and-digestion)

## Production workflow

For independent biome batches, assign each contributor the source, prompt, exports and preview for one biome. The coordinator integrates catalogues and manifests. Keep the source sheet transparent with four columns by two rows in catalogue order. Use natural materials and silhouettes, with a consistent orthographic view and restrained shading. Keep source PNGs, exact prompts and each revised export.

From `versions/epsilon/`, run the common exporter with a separate Swift cache per batch. The optional version identifies the corresponding source and output folders.

```sh
swift -module-cache-path /tmp/sinaps-food-ice tools/pack_biome_food.swift ice v2
```

Each version yields eight PNGs, an atlas manifest and a measured review sheet. Verify IDs, dimensions, proportions, alpha, pivots and the rendered preview. Then update `data/design/food-catalogue.json` and `art/manifest.json` and run the appropriate validation. The review loader follows the selected manifest. Keep static art, quality review, animation and gameplay integration statuses separate. [Asset production and review](PRODUCTION.md)

The newer finish uses `tools/pack_food_production.swift <biome> [source-version]`, with the generated master, exact prompt and measured `layout-v1.json` under `art/source/round-19-preproduction/<biome>/`. Desert selects source v2 after its opaque first generation failed the transparency gate. Rebuild the separate shadows afterward with `tests/test_preproduction_shadows.gd -- --export-shadows`. [Recipes and exact commands](art/previews/round-19-preproduction/README.md)
