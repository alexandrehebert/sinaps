# Urban Drainworks

Street-level stormwater works place Charlie alongside full-size human masonry.
Sidewalk flags, pipe flanges, brick courses, fallen leaves and litter establish
the physical scale. The playable gate is a snake-sized service drain.

- [Original populated Switchyard painting](switchyard-populated.png) · [registered composition](switchyard-populated.webp) · [layout guide](switchyard-layout-guide.png)
- [Populated Urban Court painting](urban-court-populated.png) · [layout guide](urban-court-layout-guide.png)
- [Campaign scale reference](campaign-scale-reference.png) · [built-in ImageGen prompts](prompts.md)

The backing paintings supply clean material under moving actors. The Switchyard
bake moves the gate as a unit and repaints the curb footprints at the four
collision islands. The Urban Court shares this palette and uses its own
painted bronze opening with the Court's existing exit and portal anchors.

## Court exit regression

The Drainworks redraw changed the Urban Court's exit and shutter filenames.
The traversal suite still constructed the old names from the biome name, so it
reported a failure even when the Court loaded the new gate correctly.

Keep the gate textures and anchor offsets together in
[`urban.tres`](../../../../game/sluice/art/biomes/urban.tres). The
[Court traversal check](../../../../tests/check_portal_traversal.gd) compares the
live frame, locked panel, lift atlas, open recess, and lock position with
the selected biome resource. It also checks that each biome has a distinct
frame and lift atlas and that the shutter states share one sill. When replacing
gate art, update the biome resource and run the traversal and map registration
checks in the [verification guide](../../../../VERIFICATION.md).
