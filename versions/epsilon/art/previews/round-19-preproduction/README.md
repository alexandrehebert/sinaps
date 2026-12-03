# Parallel food and mechanism preparation

Prepared on November 28, 2026 while Charlie's moving rig continued independently. These are static review assets, generated with built-in ImageGen and deterministically cropped, calibrated and packed with Swift. Exact prompts and every source revision are preserved in [the source folders](../../source/round-19-preproduction/).

The library contains **72 food appearances, 72 separate shadows and 20 mechanism key poses**, with transparent PNGs, atlases, measured anchors and state metadata. Three food paintings are exact copies from the approved Twilight Forest arena; the other 69 are new finish studies. Existing food bindings and the approved arena remain available. Artistic approval is pending for the new art.

## Native review

Open [Launch-preproduction.command](../../../tools/launchers/Launch-preproduction.command). **Tab** or the arrow keys change pages; **G** toggles body pivots and mechanism trigger footprints. The scene uses 48 px world cells and nearest-neighbor filtering. Biome color swatches are diagnostic; final floors and their lighting are not delivered by this preparation.

![All nine biome sets at 48 px cell scale](native/food-clean-v1.png)

[Food body pivots and guides](native/food-guides-v1.png)

![Twenty mechanism poses at native world scale](native/mechanisms-clean-v1.png)

[Mechanism trigger guides](native/mechanisms-guides-v1.png). Large arches appear once at 1×; small pieces also have a 2× close-up. The arch's logical one-cell trigger is separate from its 144 × 128 px canvas. Level clearance and blocking geometry remain pending.

## Food finish and pivots

Each set has eight stationary appearances on 56 × 56 px transparent frames with a 49 px maximum silhouette axis. The new finish uses grouped pixels, irregular matte shading, warm highlights, cool lower shading and broken aubergine edges. Every main edible-body rectangle is measured separately from leaves, legs, feelers, tails and outline. Its center is the placement pivot. The three approved forest items retain their exact PNG bytes and existing measured rectangles.

The [catalogue](../../../data/design/food-catalogue.json) adds `production_review` bindings; its older `static_export` bindings remain unchanged. Every manifest also binds a separate `*-shadow.png`, drawn at sprite origin plus [-6,-6]. These shadows reproduce the approved forest's five plum opacity steps on a 3 px lattice. Their palette still needs review under each biome's lighting.

| Biome | Measured 4× review | Export manifest | Source, exact prompts and body measurements |
| --- | --- | --- | --- |
| Clearing | [v1](food/clearing-v1.png) | [Atlas](../../exports/food-production-v1/clearing/food-atlas.json) | [Inputs](../../source/round-19-preproduction/clearing/) |
| Twilight Forest | [v1](food/twilight_forest-v1.png) | [Atlas](../../exports/food-production-v1/twilight_forest/food-atlas.json) | [Inputs](../../source/round-19-preproduction/twilight_forest/) |
| Desert | [v1](food/desert-v1.png) | [Atlas](../../exports/food-production-v1/desert/food-atlas.json) | [Inputs; source v2 selected](../../source/round-19-preproduction/desert/) |
| Ice | [v1](food/ice-v1.png) | [Atlas](../../exports/food-production-v1/ice/food-atlas.json) | [Inputs](../../source/round-19-preproduction/ice/) |
| Marsh | [v1](food/marsh-v1.png) | [Atlas](../../exports/food-production-v1/marsh/food-atlas.json) | [Inputs](../../source/round-19-preproduction/marsh/) |
| Crystal Cave | [v1](food/crystal_cave-v1.png) | [Atlas](../../exports/food-production-v1/crystal_cave/food-atlas.json) | [Inputs](../../source/round-19-preproduction/crystal_cave/) |
| Volcano | [v1](food/volcano-v1.png) | [Atlas](../../exports/food-production-v1/volcano/food-atlas.json) | [Inputs](../../source/round-19-preproduction/volcano/) |
| Sunken Ruins | [v1](food/sunken_ruins-v1.png) | [Atlas](../../exports/food-production-v1/sunken_ruins/food-atlas.json) | [Inputs](../../source/round-19-preproduction/sunken_ruins/) |
| Tropical | [v1](food/tropical-v1.png) | [Atlas](../../exports/food-production-v1/tropical/food-atlas.json) | [Inputs](../../source/round-19-preproduction/tropical/) |

[Initial-biome work report](food/README-initial.md) · [Exploratory-biome work report](food/README-exploratory.md)

Desert's opaque source v1 failed the transparency check and is retained with its exact prompt. Transparent source v2 is the selected correction. No opaque sheet was accepted into the export library.

## Mechanism coverage

The [mechanism gallery](mechanisms/README.md), [atlas manifest](../../exports/mechanisms-v1/manifest.json) and [design metadata](../../../data/design/mechanism-art-v1.json) prepare:

- Spikes: idle, warning, active and retreat. Warning carries amber corner tabs; retreat keeps short exposed tips without those tabs. Simulation must define when retreat stops being dangerous.
- A permanent switch and door with a shared diamond glyph, and a released/held pressure plate with its own brackets.
- A retracted/deployed bridge, rolling boulder and an open groove crossing with an approach cue.
- Blue circle and orange triangle portal identities in inactive/active states, plus locked/open campaign exits with a double-chevron glyph.

Eight arch states have separate rear/front lips and keep masks. They recompose exactly. The authored view faces south, with threshold [72,110] in a 144 × 128 px canvas. Metadata supplies geometric transforms for other directions; those are not separately painted world-lit views. Open gaps measure 59–60 px for portals, 59 px for the exit and 63 px for the door, above the preparation minimum of 56 px for the approved 49 px transverse silhouette. The larger proportions still require visual review. A one-row gap measurement does not prove full-body transit, shadow clearance or clearance through a turn.

Earlier calibrations and the original spike retreat are retained. The [latest calculated sheet](mechanisms/mechanisms-v4.png) selects enlarged arches and retreat v2. State paintings have small masonry differences; smooth registered animation is not delivered.

## Rebuild and verify

Run food packing from `versions/epsilon/` once per biome, selecting Desert source v2; then export shadows. Repacking a food atlas resets its shadow bindings, so the shadow step follows it.

```sh
swift -module-cache-path /tmp/sinaps-food-production tools/pack_food_production.swift clearing
swift -module-cache-path /tmp/sinaps-food-production tools/pack_food_production.swift desert v2
# Repeat the first command for twilight_forest, ice, marsh, crystal_cave,
# volcano, sunken_ruins and tropical.
tools/godot.sh --headless --path . --script res://tests/test_preproduction_shadows.gd -- --export-shadows
swift -module-cache-path /tmp/sinaps-mechanisms art/source/round-19-preproduction/mechanisms/pack.swift
```

From the repository root, the completed checks are:

```sh
python3 versions/epsilon/tools/validate_preproduction.py
SINAPS_CHECK_REPORT_DIR=versions/epsilon/art/previews/round-19-preproduction/checks/engine versions/epsilon/tools/check_godot.sh
versions/epsilon/tools/godot.sh --headless --path versions/epsilon --quit-after 600 --script res://tests/test_preproduction.gd
versions/epsilon/tools/godot.sh --headless --path versions/epsilon --quit-after 600 --script res://tests/test_preproduction_shadows.gd
versions/epsilon/tools/godot.sh --path versions/epsilon --quit-after 600 --script res://tests/test_preproduction_capture.gd --audio-driver Dummy
```

Godot ran outside the restricted macOS sandbox through the repository launcher. The first restricted check stopped at macOS system CA access; the permitted rerun passed all 13 existing suites. The new integration check passes all 72 food IDs, binary alpha, margins, edible-body pivots, atlas/individual pixel identity, 20 mechanism states, eight exact lip recompositions and south-side masks, and transparent threshold gaps. The 72 exported shadows verify byte for byte against the approved raster recipe. Four native 1200 × 930 clean/guide captures pass. Independent food and mechanism contract reviews found no blocking issues.

[Metadata report](checks/metadata.txt) · [Integration check](checks/preproduction.txt) · [Shadow export](checks/shadow-export.txt) · [Shadow verification](checks/shadows.txt) · [Native capture report](checks/native-capture.txt) · [Regression logs](checks/engine/) · [Mechanism packing report](../../exports/mechanisms-v1/pack-report.txt)

Art approval, food idle loops, floor/bandana contrast, final biome light, registered mechanism animation, hazard timings, collision sweeps, level placement clearance, other painted arch directions, long-body/bulge/shadow transit, packaged Web and real-phone review remain separate acceptance items. Patrols, fragile ground and jets remain deferred. These assets do not activate mechanisms in the game or modify Charlie's moving rig.
