# Epsilon art library

The approved visual baseline is Twilight Forest v10, captured in Godot on November 28, 2026. Start there for current visual decisions, or use the source index to regenerate an export. [Approved arena comparison](previews/round-17-arena/reference-pose/README.md) · [Source and export recipes](source/README.md) · [Asset manifest](manifest.json)

## Concepts

These boards record visual exploration for future features.

| Study | Artwork | Source files |
| --- | --- | --- |
| Original palette and Charlie | [Twilight Forest](previews/round-01/a-twilight-v1.png) · [Clearing](previews/round-01/b-clearing-v1.png) | [Original prompts](source/round-01/) |
| Undulation and digestion | [Both forest biomes](previews/round-02/ingame-undulation-digestion-v2.png) | [Prompts](source/round-02/) |
| First biome studies | [Forest](previews/round-03-biomes/forest-v1.png) · [Desert](previews/round-03-biomes/desert-v1.png) · [Ice](previews/round-03-biomes/ice-v1.png) | [Prompts](source/round-03-biomes/) |
| Campaign routes and mechanisms | [Forest route](previews/round-04-campagne/forest-route-v1.png) · [Gates and hazards](previews/round-06-mecanismes/mechanisms-v1.png) · [Rolling channel, portals and exit](previews/round-07-corrections/groove-portals-exit-v1.png) | [Campaign](source/round-04-campagne/) · [Mechanisms](source/round-06-mecanismes/) · [Revisions](source/round-07-corrections/) |
| More biomes | [Marsh, Crystal Cave, Volcano and Sunken Ruins](previews/round-05-biomes/additional-biomes-v1.png) | [Prompt](source/round-05-biomes/) |
| Scale and poses | [Art study](previews/round-07-corrections/pose-scale-v1.png) · [Calculated grid](previews/round-07-corrections/grid-calibration.svg) | [Grid parameters](previews/round-07-corrections/grid-calibration.json) · [Generator](source/round-07-corrections/grid_calibration.py) |
| Food library | [Nine biomes and 72 static drawings](previews/round-09-biome-food/README.md) | [Food source sheets](source/round-09-biome-food/) |
| UI and portraits | [Five screens on phone and desktop, plus bandanas](previews/round-10-interface/README.md) | [ImageGen inputs and outputs](source/round-10-interface/) |

## Arena studies

| Round | Result |
| --- | --- |
| 11 | [First native ribbon and terrain review](previews/round-11-reference/README.md) |
| 12 | [Dressed master and coordinated movement](previews/round-12-coordination/README.md) |
| 13 | [Shorter neck and four painted directions](previews/round-13-directional/README.md) |
| 14 | [Native 14 × 12 board and measured source crop](previews/round-14-arena/README.md) |
| 15 | [Refined terrain and walls](previews/round-15-arena/audit/arena-comparison-v1.png) · [Native capture](previews/round-15-arena/engine/arena-clean-v1.png) |
| 16 | [Source tiles and continuous walls](previews/round-16-arena/audit/arena-comparison-v1.png) · [Native capture with grid](previews/round-16-arena/engine/arena-grid-v1.png) |
| 17 | [Art review controls and previous passes](previews/round-17-arena/README.md) · [Approved v10 still](previews/round-17-arena/reference-pose/README.md) |
| 18 | [Approved-art movement, one contact, growth and digestion](previews/round-18-motion/README.md) |
| 19 | [Independent food finish and mechanism asset preparation](previews/round-19-preproduction/README.md) |
| 21 | [Eight views and feeding v1](previews/round-21-snake/README.md) · [Continuous skin and bandana v2](previews/round-21-snake-v2/README.md) · [Approved head and closer bandana v3](previews/round-21-snake-v3/README.md) |
| 22 | [Smaller skull and continuous turn fit v4](previews/round-22-snake-turn-fit/README.md) |
| 26 | [Head-only turnaround v7](previews/round-26-snake-heads/README.md) |

## Evidence

PNG captures, generated masters, exact prompts and older exports retain their paths and version names. The [native validation logs](exports/engine-validation/) are kept as run evidence. Art approval, export validation and implementation status are tracked independently in the [production guide](../PRODUCTION.md).

The [main changelog](../../../CHANGELOG.md) provides one illustrated page per retained change. Its [history archive](../../../history/README.md) snapshots the assets so later edits to working exports cannot change an older page.
