# Copper Maple sprite migration

The [First Bites composition](../concept.png) sets the shape, color and lighting target. The [player screenshot](../game-reference.png) fixes the framing. Keep the 62 px cell, fruit triangle, north sill and Charlie’s footprint. The first implementation target is the pictured Maple Sanctuary. The shared actor and forage textures also reach other maps.

## Current First Bites kit

The auto-reload scene uses 58 registered cutouts from the populated painting, with the clean ground and airborne leaf masks supplied alongside them. The ZIP includes each cutout’s source rectangle, the board origin and the shared pixel-to-game scale. [Extracted kit](source-registered-kit.zip) · [Current build and verification](FIRST-BITES.md)

## Earlier design and animation studies

| Family | Delivered | Use |
| --- | ---: | --- |
| Charlie | 12 individual design sprites | Compare the right, front, back, blink, rest and bite heads. Use the iris, lid, tongue, scarf, scute and tail as paint references for the existing rig. |
| Registered Charlie paint | 437 textures in the current runtime archive | New registered faces, bite and defeat states, bandana masks, back and belly materials, and personality variants. New iris bounds follow the Copper Maple face drawings. |
| Forage | 42 individual idle cels | The crabapple, berries and pear are traced from the populated painting. The other 39 have new isolated drawings. Each fits the existing item's bounding area on a 96 × 96 cel, aligned at its original bottom center. |
| Forest | 28 independent sprites | Five crown/bough designs, two additional trunks, a sapling, runner root, fallen log, broken column, tablet, bracken and sedge supplement the original two crowns, bare trunk, mossy root, fern, shrub, grass, flowers, boulder, block and two fallen leaves. |
| Gate and offerings | 11 independent sprites | Arch, lintel, crest, two door leaves, removable ring, two buttresses, empty stone, fern and moss. The panels include restored wood behind the ring. |
| Ground | One 496 × 496 tile | Opaque repeatable soil on the 2 px terrain grid. The 16-color tile wraps over eight cells. |

Use the [sprite gallery](gallery.png) to compare silhouettes and the [registered-paint comparison](registered-comparison.png) for a native-size look at the existing rig. The gallery scales large scenery to fit the page. The [manifest](manifest.json) records file names, exact dimensions, proposed local pivots and source rectangles. The [resource inventory](runtime-inventory.csv) lists 1,060 PNGs under Foxtrot’s game and debug trees, including references and alternate biome assets. An inventory entry records presence on disk. Trace its scene or preload before replacing it.

## Generated First Bites

[Rendered game, landscape](first-bites-landscape.png) · [Portrait](first-bites-portrait.png) · [First Bites feature coverage and build instructions](FIRST-BITES.md)

[16 registered Charlie poses](pose-gallery.png) · [Expressions and cloth samples](eye-and-bandana-gallery.png) · [Four-profile pose atlas bank](charlie-poses.zip)

## Implementation order

| Stage | Work | Acceptance check |
| --- | --- | --- |
| 1 · First Bites registration | Assemble a candidate of the pictured scene with the original 13 × 9 layout. Place berries at (3,2), pear at (9,2), apple at (6,6), head at (2,8), and gate at (6,−1). Use the session's board origin and one uniform scale. | At 1× compare the fruit feet, head, gate sill and dashed boundary with the matching live view. Review grid, clean, wide and portrait frames. |
| 2 · Charlie | Trial the registered color pass first. Fit details from the new head masters pose by pose. Register irises, far eye, pupils, lids and tongue to each turn. Carry gold diamonds and the cream belly through the continuous body mesh and tapered tail. Align the knot and cloth to each head and retain its dye mask. | Run straight travel, early and late turns, glance, blink, bite, chew, defeat, carrying the key and head-to-tail portal transit. Inspect all four personality colors. Compare native head/body joins and the smallest far eye in motion. |
| 3 · Forage | Package the 42 candidates using the game's existing idle lookup, including the three dedicated insect rows. Author the three insects’ additional poses. Rebuild entrances, flecks, disturbed states, pickup splashes and their shadows from the new silhouettes. | Test each item ID and representative frames against its 96 px atlas region. Verify idle, emergence, reaction, collection, altar contact and portal clipping. A/B the in-game outline over the new painted edge at 1× to catch double ink. |
| 4 · Maple kit | Instance soil, back crowns, grounded trunks and roots, stones, flowers and foreground crowns separately. Use foot pivots for Y-sort, stem pivots for wind and centered anchors for loose leaves. Give the portal-free First Bites gate independent panels and rings. Extend crown colors, trunk variants, ruin columns and maple collar to match the complete painting. | Hide props to reveal continuous soil. Hide loose leaves during a gust. Move a long snake above and below rocks. Check closed, half and open door states against the existing 124 × 132 aperture. Fit generated panels and arch to the sill before using them. |
| 5 · Other Forest maps | Start with a populated Portal Crossing companion, using the shared maple pieces alongside individually authored banks, water, falls and spray. Then compose The Key, Vortex Riff and Threefold Gate. Record the key, lock, carry states, portal housings and energy, floor marks, cliffs and plate states at their actual anchors. | Review First Bites and Portal Crossing together before switching the default path. Exercise river edges, both portal ends through tail clearance, gate opening with the key, and pressed/released plates. Review shared changes on every dependent map. |
| 6 · Remaining presentation | Apply the same pixel pitch and value hierarchy to other biome kits using each biome’s own materials. Cover board rims, exterior fills, weather, particles, signs, gear and door states. Revisit portraits, selector art, score, minimap, joystick and hints against the new backgrounds. Preserve dynamic HUD ownership and locale text. | Check each playable and Debug entry, desktop and touch framing, localization, runtime outline shaders, animation timing and frame budget on supported devices. |

## Integration notes

The native head pack and the new head designs serve different review needs. The current pack derives poses from the Copper Maple turn drawing and registers them on the motion rig. Replacing a registered head with a cropped design sprite would move its jaw, eyes and neck. Match these landmarks first. The same applies to the standalone tail and the body's UV wrap.

Use nearest-neighbor filtering. Inspect outlines over soil, crown shadow and sandstone. Reserve small high-value accents for eyes, fruit and the key. Check brighter contours on the shaded side of foliage and keep soil quieter than pickups. Keep cast shadows separate from moving geometry. The manifest pivots on reconstructed scenery are starting positions for fitting the complete map.

The 39 additional forage designs share the three original fruits’ style, including highlights and edge weight. Idle silhouettes are available for every catalog entry. The existing moving atlases still use the earlier drawings. All 94 PNGs were checked for size and nonempty content and each foreground PNG for binary alpha. The historical palette pass preserved 455 source alpha masks. The current runtime rebuilds live silhouettes from the Copper Maple designs. The isolated generated First Bites project has since passed the route and composition checks and rendered in both orientations. See the coverage record below for the limits of that verification.

## Rebuild

From the repository root use Foxtrot’s Python interpreter on the scripts in this folder in order: `build.py`, `registered_charlie.py`, then `verify_pack.py`. Build the playable project and current pose bank using FIRST-BITES.md. Package its exact active character paint with `package_repaint.py <generated-project>`. The first script also builds the gallery with the macOS Arial font. The sources include the original ImageGen output and [character, scenery and ground prompts](masters/prompts.json), plus the [forage prompts](masters/forage-prompts.json).

The [sprite ZIP](copper-maple-sprites.zip) contains all 94 PNGs, their manifest and the gallery. The [registered Charlie ZIP](charlie-copper-runtime.zip) mirrors paths relative to Foxtrot’s game/sluice/art folder for isolated testing. Both are source-art candidates.
