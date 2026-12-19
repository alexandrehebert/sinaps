# Source and architecture audit

Inspected revision 03’s scene.gd, derive.py, stage.py, placements.json and each PNG in kit/. Coordinates below are the upper-left of the source region and the native PNG extent. The Sprite2D convention is centered=false, pivot (0,0), board placement equal to source origin minus (327,165). The food atlas is the exception. Draw order follows the scene’s insertion order.

| PNG | Class | Source origin · dimensions | Draw/contact and animation owner | Variant and practical reuse |
|---|---|---|---|---|
| painted-berries | atomic sample | (510,269) · 66×66 | Packed into a centered 96 px forage cel. The game owns pickup state and cast shadow. | One berry at cell (3,2). Runtime origin (544,312) in the art aperture. |
| left-door | atomic fitted fixture | (667,39) · 62×131 | Behind arch. Passage is fixed. Left/right panels translate independently with door progress. | Exact fit to this landmark. Panels include attached ring paint. |
| right-door | atomic fitted fixture | (729,39) · 59×131 | Behind arch. Passage is fixed. Left/right panels translate independently with door progress. | Exact fit to this landmark. Panels include attached ring paint. |
| passage | atomic fitted fixture | (667,39) · 121×131 | Behind arch. Passage is fixed. Left/right panels translate independently with door progress. | Exact fit to this landmark. Panels include attached ring paint. |
| maple-gate | composite group | (0,0) · 1460×203 | Scenery above terrain. Embedded wood, leaves, contacts and shadow. Static. | Unique world-registered fragment. Edges depend on neighbors. |
| west-bank | composite group | (0,194) · 303×694 | Scenery above terrain. Embedded wood, leaves, contacts and shadow. Static. | Unique world-registered fragment. Edges depend on neighbors. |
| east-bank | composite group | (1051,178) · 409×710 | Scenery above terrain. Embedded wood, leaves, contacts and shadow. Static. | Unique world-registered fragment. Edges depend on neighbors. |
| near-bank | composite group | (276,783) · 782×105 | Scenery above terrain. Embedded wood, leaves, contacts and shadow. Static. | Unique world-registered fragment. Edges depend on neighbors. |
| berry-altar | composite group | (454,304) · 178×74 | Stone, plants, surroundings and painted contact share one patch. Static. | Three individual altar variants. Background pixels travel with each. |
| pear-altar | composite group | (826,304) · 178×74 | Stone, plants, surroundings and painted contact share one patch. Static. | Three individual altar variants. Background pixels travel with each. |
| apple-altar | composite group | (640,552) · 178×74 | Stone, plants, surroundings and painted contact share one patch. Static. | Three individual altar variants. Background pixels travel with each. |
| ground | full-map layer | (0,0) · 1460×888 | Base under scenery. Hidden soil extrapolated by row. Static. | One landscape. Map-specific. |
| portrait-north | full-width framing layer | (177,-477) · 1106×477 | Below landscape. Static wood, foliage, contacts and ground share paint. | Phase 1 portrait master registered to 1106 px width. Map-specific. |
| portrait-south | full-width framing layer | (177,888) · 1106×478 | Below landscape. Static wood, foliage, contacts and ground share paint. | Phase 1 portrait master registered to 1106 px width. Map-specific. |

The in-map assembly is a Node2D with sequential Sprite2D children. It has no part-to-part sockets. Charlie, HUD, raised forage anchors and their live effects come from Foxtrot. The portrait strips have world-space placement origins above/below the landscape. Their actual portrait-source crop starts at logical y=0 and 1365 respectively.

## Production forest-kit-v1

The manifest declares 19 pieces with native masks and planting anchors. Its repeat-floor sample is [484, 486, 796, 704]. The live First Bites scenery scene has 38 placed Sprite2Ds. The existing oak attachments, mirrored placements, four-pixel tip-bend shader and contact planting conventions are relevant. Its floor, plant and landmark art belong to an earlier source painting. Importing those silhouettes here would alter the approved maple and lighting.

This prototype adopts the existing kit’s native anchors, attachment offsets and back/front planting conventions, and reuses Foxtrot’s game scene and forage pipeline. The production shared bake owns multiple scenes and requires an all-map update. The isolated stager has a single scene owner. No production manifest or shared bake was invoked.

[Kit manifest](../../../forest-kit-v1/kit.json) · [Production scene](../../../../../../game/sluice/art/biomes/forest-kit-v1/first-bites.tscn) · [Wind shader](../../../../../../game/sluice/play/forest_plant_wind.gdshader) · [Bake](../../../../../../tools/art_pipeline/prepare_forest_kit.py)
