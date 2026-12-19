# First Bites · component design

The approved 1460 × 888 landscape establishes the outline of each bank, the roots around the door, the positions of the altars and the clay lighting. First Bites owns the assembly and its terrain layout. The catalog gives every texture its source rectangle, integer pivot, socket coordinates, motion and visible/underpainted texel counts. The placement list gives the parent, attachment, world anchor and paint order. [Catalog](kit.json) · [Labeled gallery](gallery.html)

## Material and pixel rules

| Material | Color cues | Shape and light |
|---|---|---|
| Maple crown | scarlet #DA201C, copper #F85404, plum #820A1A | Large overlapping fans. Follow the toothed outer silhouette and the broad upper-left light. Keep the dark underside with its own bough. |
| Bark and roots | #611816, lit ridge #C63B14 | The boles divide around the masonry. Ridges widen into the planted root. Keep the contact beneath the root fixed to the receiver. |
| Stone and bronze | #E58030, rim #FFA530, metal #F17E05 | Keep broad planes, stepped chamfers and narrow light-facing edges. Separate the altar cap, face, contact and grass. Gate rings travel with the individual door panels. |
| Earth and plants | clay #5F2211, deep contact #38120C, olive #7B4708 | The diagonal light crosses the broad shelves of earth. Fern fans have a planted base and a freer tip. |

Use a two-pixel rhythm for new silhouette steps and concealed facets. Preserve irregular original edge pixels and highlights when visible in the approved art. Selective dark edges belong to the source material. A second dilation or outline pass would thicken the silhouette. Preserve native RGB and hard alpha ownership. At rest, integer world placement and nearest sampling map one texture pixel to one native landscape pixel. Device pixel ratio is one in the capture. Game cells are 62 px with board origin (327,165).

## What can be moved

| Ownership | What the prototype demonstrates |
|---|---|
| Repeated parts | Two real Godot assemblies share the upright trunk, wedge rock, planted fern and fallen leaf. Two different crown contours mount to the same canopy socket. The plant-west socket locates the fern. |
| Other placeable components | Independent rock, fern, grass, leaf, branch, root, wood, stone and metal textures have native bounds and pivots. Dropping a piece elsewhere can require a different receiver, rear bough or light-facing variant. The specimen test covers six part identities. |
| Maple and gate | The two boles, spreading roots and branches, layered crown masses, masonry arch, keystone, lintel and bosses are registered together. Independently moving planks and rings open across a separate recess. The aperture shader clips moving hardware to the opening. [Crown removal](review/wood.png) · [Open gate](review/open-gate.png) |
| Altar assemblies | Each has a fitted face, cap, planted grass and ground contact. Live forage rides above the cap. The cap exposes a forage socket for assembly work. Existing gameplay anchors determine food placement in this proof. [Cleared berry altar](review/empty-altar.png) |
| Fitted shade and contact | 75 shade and 28 contact pieces retain local interlocking edges and static light receivers. These are composition-specific. The outermost crowns terminate at the approved landscape edge. Reconstructing those terminations at home does not establish a complete freestanding sprite. |
| Ground | A 124 px (two-cell) clay atlas places 96 tiles from 80 distinct samples. Local grades preserve the painting at exposed pixels. Nine separate motif sprites include the long slant of light, shelves and flecks. Under covered areas, native soil color extends inward and transitions to shared clay. The tile selection and major lighting layout belong to this clearing. [Terrain alone](review/ground.png) |
| Depth and animation | The catalog's order sets absolute sprite depth independently of the socket hierarchy. Concealed planes continue behind moving foliage and rings. Static painted receivers stay on the ground. The actor and forage keep Foxtrot’s live effects. Optional plant wind uses a shared phase and native stepped displacement. Wind is off in the comparison. |

The kit contains 207 component textures and one terrain atlas. The map-specific receivers account for roughly half of those textures. [Local lift](review/lift.png) shows the background exposed by removing a crown, fern and leaf. [Underpainting source](build.py) records reconstructed buried material and hand-specified concealed facets. Those surfaces and portrait scenery beyond the painting have no approved source pixels. Moving every crown independently, changing the lighting, or taking the landscape-edge pieces to a different clearing would require further visual review.
