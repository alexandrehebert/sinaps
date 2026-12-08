# Foxtrot map scale review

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
