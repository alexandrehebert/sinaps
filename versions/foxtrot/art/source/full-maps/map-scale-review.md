# Foxtrot map scale review

In Urban Court and Switchyard, the original bretzel's 76 × 72 px ink silhouette
overhung the 62 px movement cell. The revised drawing occupies 56 × 52 px.
Check its idle silhouette against one cell at 1× and verify the final entrance
frame matches it. The [Urban Court baseline](urban-forage/court-baseline.webp)
and [Switchyard baseline](urban-forage/yard-baseline.webp) show the original
pickup at the same spawn locations as the revised captures.

The [Autumn Falls grid](autumn-sanctuary-v1/portal-crossing-study/review/grid.png) keeps both vortex centers 310 px apart across the 124 px gap. The 128 px double door sits directly above the key at x968. Its seal stays 36 px above the sill.

The [Maple Sanctuary grid](autumn-sanctuary-v1/maple-kit/review/first_bites_grid.png)
has its board origin at (301, 280) in the 1× review. The berries and pear
remain 372 px apart at (518, 435) and (890, 435). The apple at (704, 683)
aligns with the 124 px opening at x = 704. Fruit centers rise 8 px above
the cell centers.

In the [earlier First Bites grid](autumn-sanctuary-v1/modular/review/fixed/first_bites_grid.png)
the upper centers are 372 px apart at (494, 415) and (866, 415). The apple
is four cells below at (680, 663), centered under the door.

The [Autumn Sanctuary review](autumn-sanctuary-v1/README.md) uses the
existing 62 px cell pitch. The 94 px clear doorway spans about 1.1 Charlie
head widths and 1.45 crabapple widths. Its two native 47 × 102 panels
share a sill at y = 260 in both full-map captures. See the
[1× comparison](autumn-sanctuary-v1/review/comparison.png).

Charlie’s right-facing head spans 85 native pixels and the crabapple spans
65. A gameplay cell is 62 pixels. Use the visible artwork bounds for scale
comparisons. The transparent sprite canvas includes poses, shadows or offsets.

A human-scale location needs familiar objects that read correctly next to
Charlie and the food. For Urban, sidewalk flags and major pipe fittings span
roughly 1½ to 3½ crabapples. Keep ordinary building entrances several
head-heights tall or crop them out of the scene. The playable drain is a
snake-sized mechanism, about a head wide. Use the same reference dimensions
for the layout guide, full painting, runtime details, and captured review.

| Maps | What the existing 1× captures show |
| --- | --- |
| First Bites and Forest Court | Low ground cover and fallen leaves set the scale. The playable gate reads as an opening among roots. |
| Earlier The Key and Desert Court | Stones and low scrub give the sand scale. The carved exit reads as a small ruin aperture. |
| Earlier Portal Crossing and Snow Court | Broken ice and the larger shelf are consistent with the snake. The gate reads as a passage through ice. |
| Earlier Vortex Riff and Volcanic Court | Compare rubble and banks along the playable path. The lava and magic portals offer no familiar size reference. |
| Switchyard and Urban Court | The earlier town blocks and shop doors made Charlie look building-sized. The drainworks paintings put the camera beside pipe fittings and the base of the wall. |
| Tidebreak and Sea Court | Tidebreak's compact harbor façades and small dock hardware can still read as a miniature shoreline. The Sea Court’s long boards and larger framing make the footing clearer. |
| Canopy Bends and Tropical Court | Roots, leaf clusters, and banks give the route a low forest-floor viewpoint. Some individual tropical leaves are larger than Charlie’s head, consistent with the plants shown. |
| Jade Galleries and Temple Court | Jade Galleries still has repeating façade openings and stair treads the size of or smaller than Charlie’s head. Temple Court has some of the same ambiguity around its perimeter, with larger slabs on the playable floor. |
| Earlier Temple Threefold Gate | Plates are deliberate snake-sized controls. Stone courses and vegetation around the integrated gate give the clearing its scale. |

The [Forest kit compositions](forest-kit-v1/README.md) use one shared
floor at the 62 px tile pitch. The river artwork in Portal Crossing is
241 × 597 px and the ravine artwork in Vortex Riff is 525 × 1029 px at
native size. Portal Crossing's river occupies a two-column
crossing gap (124 px), and Vortex Riff's precipice still spans the same
four-column gap (248 px). These are the collision widths. The original
bank and cliff contours remain registered in the surrounding artwork.
Threefold Gate's pressure plate frames remain 100 × 76 px, and the
integrated shutter remains 80 × 93 px.

The fan fern at the southeast edge and the woodland shrub along the west
edge of First Bites have visible bounds of 106 × 66 px and 64 × 34 px.
Those bounds match the source cutouts and the populated composition before
wind bends the leaf tips. The Key's integrated gate remains at the
original center of the north approach.

In the [Forest pilot proofs](forest-pilot-v1/README.md), the First Bites
crabapple altar and closed shutter span 160 and 77 native pixels respectively.
Portal Crossing's 68 px shutter and roughly 36 px key body bracket the scale
of the two mouths, which remain 310 px apart. Both proofs use square 62 px
cells and the same native scale as the current Web captures. Recheck these
bounds and the 124 px blocked gap after the pilot is registered in-game.

In the [revised Forest review](forest-pilot-v2/README.md), First Bites'
painted door leaves span about 79 source pixels and 77 px at 1×. Portal
Crossing's leaves span about 77 source pixels and 72 px at 1×, beside a
68 px current shutter. The 124 px blocked gap and 310 px center distance
come from the live Portal Crossing grid. These are flattened concept
measurements. The separate shutters and their clearances await fitting.

The [live-river Forest prototype v2](forest-pilot-live-river-v2/README.md)
places the new painted door leaves at approximately 83 and 74 source pixels
wide for First Bites and Portal Crossing, respectively. The registered
Godot reviews show about 81 and 69 native pixels. The runtime crabapple
and key keep their existing scales, and the measured layout still places
the portal centers 310 px apart.

In the [paired Forest prototype v3](forest-pilot-v3/README.md), the
painted door leaves span about 78 source pixels and 76 native pixels
in First Bites, and about 72 source pixels and 67 native pixels in
Portal Crossing. The game-rendered crabapple (65 px) and floor key
(36 px) retain the current visual scale. The fern cutout is 206 × 141 px
with its root at (68, 121). The material transitions use the original
124 px blocked gap and 310 px portal-center separation.

The [production feasibility fern](forest-pilot-v2/production/README.md)
uses the same 188 × 123 px layer canvas and (83, 109) root pivot on
First Bites and Portal Crossing. Its width is about three 62 px cells
including the projecting fronds, with the root outside the usable lane.
Both contexts are compared against the native Charlie and the previously
registered gate and forage or portal landmarks.

The [painted Forest campaign](forest-campaign-painted-v1/README.md) records
source and runtime landmark dimensions for The Key, Portal Crossing,
Vortex Riff, and Threefold Gate. The sandstone, ice, lava, Temple, and
[first Forest composition](forest-campaign/README.md) measurements
document the earlier artwork.

The [Portal Crossing](live/portal-crossing-vortex-v2.webp) and
[Vortex Riff](live/vortex-riff-vortex-v2.webp) captures show the refined
vortexes at their original cell centers. The Portal Crossing centers are
310 native pixels apart across five cells. The ice gate spans about three
cells, the furnace gate nearly three, and the key about half a cell on
both maps. Charlie's head spans about one and a half cells.

The [round key compositions](round-key/README.md) keep the 62-pixel tile
pitch and Charlie’s 85-pixel head reference. The revised key body spans
36 pixels, a little over half a tile. Its anchor stays on the original cell.

In the [Snow Court iris painting](snow-court-iris/generated.png), the ice
gate and beet span about 162 and 56 source pixels. At the same 1.14× scale,
they compare with roughly 185 and 64 pixels in the [native court reference](snow-court-iris/reference.png).
The iris rims are about 115 × 90 native pixels. Their artwork is centered
on the two existing floor-vortex cells. The game continues to draw the gate,
beet, and surrounding ice from its existing assets.

The [Snow Court black-hole painting](snow-court-black-hole/generated.png)
keeps the 162-pixel gate and a forage cluster roughly 58 pixels across in the
source. At 1.14× they measure about 185 and 66 game pixels, respectively.
The black discs span about 59 native pixels and the cropped trails fade
within 76 pixels of the unchanged cell centers.

The [small-ring painting](snow-court-small-black-hole/generated.png) preserves
the previous gate and forage scale at 1.14×. Its dark centers span about
32 native pixels and the colored rings about 52. Both remain centered on the
same floor-vortex cells.

The [portal crown painting](snow-court-portal-crown/generated.png) keeps the
same narrow rings, gate, and forage scale. At 1.14× the curves extend about
130–150 native pixels across. Their tips blend into the ice before the edge
of the 164-pixel cel.

The [two-mouth ice painting](snow-court-portal-ice/generated.png) retains
the gate and forage scale of the portal crown painting. The pale ice seams
are baked into wider 232-pixel cels to fit their curved ends at 1.14× without
resizing the rings or moving either cell anchor.

The [Volcanic Court portal seal painting](volcanic-court-portal-seal/open.png)
uses the same 1.14× source scale and game-cell anchors as Snow Court. Its
roughly 162-pixel furnace gate and 45-pixel beetle in the source correspond
to about 185 and 51 pixels in the [live reference](volcanic-court-portal-seal/reference.png).

At the same 1.14× scale the [Forest Court](forest-court-portal-seal/open.png)
root gate and cherries measure approximately 253 and 67 game pixels
across. The [Desert Court](desert-court-portal-seal/open.png) sandstone gate
and forage measure about 170 and 61 game pixels. The localized textures for
the roots and sandstone are each centered on the existing floor-vortex
cells using coordinates measured from their generated paintings.

The [Forest Court root-portal concept](forest-root-portals-v1/README.md)
uses a uniform preview scale of about 1.14×. The north root gate spans about
225 pixels in the generated painting and the beetle about 49, corresponding
to about 256 and 56 pixels in the 1× reference. The proposed visible root
frames span about 135 native pixels at their feet and 175 pixels in height.
These are comparison measurements for the concept.

The [Desert, Volcanic, and Snow upright portal studies](upright-portals-biome-study-v1/README.md)
use a uniform preview scale of about 1.14×. Their north gates and forage
provide these approximate width checks.

| Court | North gate, source → 1× | Forage, source → 1× |
| --- | --- | --- |
| Desert | 150 → 171 px | Fig, 50 → 57 px |
| Volcanic | 165 → 188 px | Fruit, 54 → 62 px |
| Snow | 166 → 189 px | Crabapple, 58 → 66 px |

All three concepts have broader frames than the current upright apertures.
The basalt and ice studies extend the farthest above and below the current
silhouettes. Check their size and approach clearance when registering the
portal mouths to the existing gameplay anchors.

In the [implemented Snow Court composition](snow-court-glacier-portals/generated.png),
the ice gate and crabapple span about 166 and 58 source pixels. At the same
1.14× scale, their [native reference](snow-court-glacier-portals/reference.png)
shows widths of about 189 and 66 pixels. The baked ice fins and packed snow
span about 150 × 193 native pixels for blue and 153 × 199 for amber. Their
thresholds sit at the original floor transit cells in the
[registered court](live/snow-court-glacier-rest.webp).

For a changed map, mark the source bounds of recognizable features alongside
Charlie and representative food. Record dimensions in registered game pixels
and review the whole map at 1×. Update the scale measurements and the audit
when changing a measured painting. The map bake check validates the Urban
measurements against the actual sprite bounds, the uniform scale and the
reviewed source. It cannot infer the intended scale of an unmarked object.

- [Marked Urban measurements](urban-drainworks/scale-measurements.json)
- [Urban full-map guides and paintings](urban-drainworks/README.md)

The [Forest vortex adaptations](forest-vortex-courts/README.md) use populated
1× Court plates. The source and live bake both have a 62-pixel cell pitch
and a 620-pixel horizontal separation between the vortex centers. The
northern gate and the 108-pixel upright portal art are fixed landmarks.
The gate's opaque frame spans 167 pixels in Desert, 183 in Snow, 184 in
Volcanic, and 125 in Urban. These widths and the positions of Charlie and
the nearby forage stay registered in the populated compositions.

The [opening campaign adaptations](forest-vortex-campaign/README.md) use
native-scale plates. The blue-to-amber center span remains 310 pixels in
Portal Crossing and 558 pixels in Vortex Riff. Compare the fixed northern
gate, the 36-pixel key, and the 62-pixel route tiles in both the composition
and the live frame. Vortex Riff retains the stone approach carving three
cells west of the blue mouth.

The [Portal Crossing river study](autumn-sanctuary-v1/portal-crossing-study/river-motion/README.md) changes surface motion only. The first river stone retains its 50 × 30 source at 0.87 uniform scale, the movement pitch stays at 62 pixels, and the sill remains at (968, 260) in the native Debug composition.

In the [waterfall motion study](autumn-sanctuary-v1/portal-crossing-study/waterfall-motion/README.md), the two 240 × 220 source frames retain their shared native origin. The upper and lower drops span 53 and 54 pixels from crest to impact. Neither the landmark nor the gameplay grid has been resized.

The [Vortex Riff ravine proposal](autumn-sanctuary-v1/vortex-riff-study/README.md) compares the complete painting at one uniform scale against a 62-pixel cell and 248-pixel blocked gap. Its registration overlay identifies cliff edges and the southern canopy that still need painting corrections before any runtime bake.

Portal Crossing’s [painted-bank comparison](autumn-sanctuary-v1/portal-crossing-study/river-geology/painted-shores/comparison.png) uses one 0.935 scale on both axes for the source formations. The registered Debug capture retains the 62-pixel cell pitch, the key at (11, 3), and the portal cells at (4, 3) and (9, 3).

## First Bites Copper Maple debug map

The painted guide spans 888 source pixels across the 13-cell board. At 62 game units per cell, a single source pixel occupies 806 / 888 game units on both axes. The berry and pear altars register at (217, 155) and (589, 155). The gate center registers at x = 403. Check every scenery crop against its source rectangle with the [painting registration test](first-bites-copper-maple-study/sprite-kit/check_painting.gd).
