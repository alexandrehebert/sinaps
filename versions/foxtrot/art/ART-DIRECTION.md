# Foxtrot artwork direction

Foxtrot's Sluice is a warm, tiled ruin built around an olive snake with
dark ink, gold diamonds, a saffron scarf and cream scutes. Use the native
continuous board as the working color and scale reference. Forage can be
bright and organic. [Forage shapes](review/sluice-forage-v2/forage-sprites-on-tiles.png)

Sea of Stars is a reference for even pixel spacing across sprites and scenery,
sculpted pixel clusters, warm light against cool shadow, and readable fantasy
architecture. Foxtrot uses its own
stone shapes, props, emblems and palette. [Sabotage Studio press kit](https://sabotagestudio.com/presskits/sea-of-stars/)

## Full-map art workflow

Keep terrain free of props. Build scenery from independently placeable scenes with explicit pivots, draw order, contact shadows and animation owners. Never animate a flattened painting through a motion mask or color selection. Verify that hiding scenery reveals clean terrain and that wind moves only the intended sprites. Check visible fallen leaves both during wind and with their layer hidden. Follow the [Maple composition guide](source/full-maps/autumn-sanctuary-v1/maple-kit/README.md).

The [painted First Bites clearing](source/full-maps/live/forest-repeat-floor-first-bites.webp)
and [Forest kit](source/full-maps/forest-kit-v1/README.md) document the current
baseline, not a required aesthetic for a redesign. Their repeated floor,
separate plants and landmark crops can read as a collage. For a revised
Forest, use the [design skill](../.agents/skills/foxtrot-forest-design/SKILL.md)
to develop coherent materials, silhouettes, lighting and transitions across
First Bites and Portal Crossing together. Preserve the liked snake, vortex,
key, food and animations. Keep gameplay anchors and pixel scale; redesign
surrounding scenery and ground where needed.

Author plant silhouettes and ground contacts deliberately in each populated
composition. Where separate reusable sprites are appropriate, provide clean
alpha, a ground pivot and attached crowns; validate their depth and motion.
Choose shared sprites, terrain layers or a hybrid based on the pilot rather
than requiring the current repeating floor and cutouts. A unique river or
precipice must join its banks, ground and vegetation as one place.

Design detail for both the finished scene and production: establish reusable
material and plant families, clean contact and depth layers, and map-specific
landmark interfaces. Demonstrate a representative layered piece and
transition in context as specified by the full-map art skill. This tests
feasibility without replacing the populated source or forcing all scenery into
tiles, repetitive cutouts or a flatter style.

For new biome and substantial scenery work, use the full-map art skill's
compact 1× style board and separate labeled asset atlas to compare actual
rendered assets, variants and effects with the scenery. Establish consistent
pixel clusters, palette, lighting, outlines and shadows while allowing
intentional differences between materials. References guide generation and
review; they do not guarantee faithful output or replace the populated source.

Apply the required [full-map art skill](../.agents/skills/foxtrot-full-map-art/SKILL.md)
to each affected map. Confirm the current populated map against a live 1×
capture as a baseline, keeping protected assets and gameplay anchors visible
while developing revised scenery. Use legacy assets only when the user
explicitly requests them. Design in a
populated composition, index the source in
[Full-map artwork](source/full-maps/README.md), then derive and register the
runtime layers. Refresh the [current in-game references](source/full-maps/live/README.md)
with the same change. Save the original, references and prompts with the artwork.

Generated actors in a populated painting can drift from the game's protected
assets: a tail may be cut off, outlines omitted or shadows invented. Treat
them as illustrative, and review a separately labeled runtime-faithful view
against an actual 1× game render. Keep the original populated painting as the
source; the additional preview does not replace it. The full-map art skill
specifies the complete-silhouette, outline, shadow and motion checks, and
requires explicit approval before adopting any outline change.

Keep the outline treatment coherent across Charlie's head and body, bandana,
food and key. Compare their rendered thickness, color and visual weight
together at native scale, distinguishing generated-art drift from existing
runtime differences. Account for shape and legibility rather than forcing an
identical width everywhere. Record and present unexplained differences;
preserve the current runtime appearance unless the user approves a change.

For layout review, accompany each clean composition with a separate registered
grid and the actual dashed playable boundary. Derive positions from the
affected session and confirm them against the live scene; do not bake grid
guides or the separately rendered boundary into static scenery. Check cell
anchors, clearance and exit approach without forcing natural-looking details
to align to every grid line.

Set the physical scale with Charlie and a recognizable piece of forage.
Compare nearby slabs, foliage, fixtures, and doors at the 62-pixel cell pitch.
Record at least two recognizable landmarks in each revised map guide. Check
their registered widths against the visible snake and food bounds. Human
architecture should read as human-sized, while a snake-sized mechanism should
look like a small opening or fitting within it. Use the
[map scale review](source/full-maps/map-scale-review.md) for the baseline.

Paint the playable ground and its surroundings as one continuous place. Use
First Bites, The Key, Portal Crossing, and Vortex Riff as references for
boundaries formed by roots, worn ground, shelves, and rock. Carry materials
and lighting across the gameplay boundary. Keep the route clear through
terrain and scenery placement, with a subtle transition at its edge.
Treat the layout as a clearance plan. At each edge, use the structure or
terrain that would block the route in that place. Let streets meet sidewalks
and facades, trails meet roots and banks, and docks meet quays or pilings.
Use visible changes in height where they belong to the landscape. Share
materials and lighting between the route and its surroundings.
Design the biome's exit and mechanisms inside that same full-map artwork.
For an architectural exit, show how the jambs, lintel and threshold join
the surrounding structure in both the open and closed compositions. Use
those compositions to register the moving parts.

## Current mechanism artwork

Use the current sources below and inspect complete interactions in the live
scenes at native scale.

| Mechanism | Source of truth |
| --- | --- |
| Door and key | The round gold key shares one painted source across the floor pickup and sixteen carry poses. The Key uses the shared Forest gate. Portal Crossing has an integrated frame registered from its full-map artwork. The opening fits one tile column and the monument’s feet meet the lower grid seam. [Key compositions and pose review](source/full-maps/round-key/README.md) · [Sprites and placement](../game/sluice/art/key-exit-v2/) · [Campaign door sources and rebuild](source/campaign-scenery-v1/README.md#painted-doors) · [Exit scene](../game/sluice/play/sluice_court_exit.tscn) |
| Floor vortexes | The blue and amber currents come from populated map artwork. Forest, Desert, Snow, Volcanic, and Urban Court share the approved Forest design. Their translucent edges reveal the live floor. Portal Crossing and Vortex Riff also have a closed amber cel with colored seams over solid ground. [Sources and registration](source/full-maps/vortex-paint.md) · [Live pair](../game/sluice/play/sluice_portal_pools.tscn) |
| Earlier Snow Court glacier portals | Ice fins and packed snow frame the bidirectional transit cells. The current responds to approach and crossing. The amber mouth frosts shut after the tail clears. [Populated source and bake](source/full-maps/snow-court-glacier-portals/README.md) |
| Upright portals | Blue and amber use the original luminous ribbons, drifting sparks, and bright rims with a continuous rounded base. Amber contracts into a centered ember. [Runtime textures](../game/sluice/art/portals/native/) · [Live pair](../game/sluice/play/sluice_portal_pair.tscn) · [Original paint](source/sluice-portals-v3/) · [Base study](source/sluice-upright-ovals-v1/) · [Floor cracks](source/sluice-portal-floor-fracture-v2/) |
| Keyless exit arrows | The biome-specific cue appears after the keyless gate opens. [Source and registration](source/full-maps/exit-arrows-v1/README.md) |
| Pressure plates | The fixed stone collars and moving insets use the Threefold Gate painting. [Source and placement](source/full-maps/biome-campaign/threefold-gate-v7/README.md) |

In Biome Court, the upright portals appear as frameless ovals. The earlier
curved rings are documented with their original prompts. [Fitted housing study](source/biome-fitted-portal-housings-v2/)

Exit doors use the shading painted into their frames and shutters. Leave the surrounding ground free of door contact and cast shadows.
[Expansion door sources](source/biome-mechanisms-v1/)

## Native pixel standard

One gameplay cell measures **62 × 62 native pixels**. A texel in a
registered sprite maps to one native gameplay pixel at rest. Use nearest
sampling. During gameplay, scale both axes together and expand the viewport
to the window's aspect ratio. Use fractional display scaling between 1×, 2×
and other native multiples. Keep the registered painting at native pitch
within the viewport. The current Forest campaign repeats its floor beyond
the authored woodland; revised Forest compositions may use a different
approach if they cover supported viewports without seams. Attach any
separately animated canopy sprites to their trunks.
Movement, animation, and projection can deform art within the shared
viewport.

For static map scenery, register the populated painting to the board with
one scale shared by both axes and a translation. Preserve these proportions
through cropping, baking, runtime display, and captures. Mesh warps, corner
pinning, shear, perspective transforms, and per-axis scaling are prohibited
for static map alignment. If a route edge or landmark misses its anchor,
correct it in the source painting.

Keep the gameplay cells square and paint enough surrounding scenery to
cover expanded viewports at the same pitch. Use framing or padding when
needed to fit a different aspect ratio. At 1×, compare landmark proportions
in the source and the bake. Check wide and tall windows for distortion,
seams, and gaps.

Design the landscape outside the playable boundary with the full map, including
continuations of rivers, banks and other landmarks wherever supported camera
views can reveal them. If an extension is needed, use authored surroundings
or transitions consistent with the composition instead of an unrelated
repeating fallback. Preserve collision boundaries: the added scenery is not
playable. Check the entire visible area at camera limits and during movement,
not only a centered crop.

| Artwork | Native registration and detail |
| --- | --- |
| Charlie, carried items, and forage | Match the existing cel, anchor, and silhouette at 1×. Give highlights, scutes, leaves, and other details connected shapes that hold at gameplay size. Keep isolated single pixels for meaningful accents. |
| Door and key | Door frames are 186 × 142. Shutter cels are 136 × 144 and share their canvas and socket with the animation. Feet meet the same ground seam in every biome. |
| Upright portal energy | Open and closing cels are 108 × 168 at 1×. The original painted currents and rim colors carry into a single rounded base at row 152. Floor cracks are 129 × 48. Aura and refraction sample in one-native-pixel steps. |
| Historical upright portal housings | The retained fitted rings are 128 × 160 at 1×, anchored at (−64, −152) from ground contact. Their hard cutouts share the open portal silhouette and use up to 24 opaque colors. |
| Terrain and floor vortexes | Paint on aligned 2 × 2 native-pixel blocks. Vortex patches are 164 × 164 with up to 32 paint colors. Keep the floor quieter than Charlie and the props, and match each patch to its surrounding terrain. |
| Pressure plates | Design the plates in the populated painting and carry surrounding paving into their stone collars. Register both states on the terrain's 2 × 2 grid. Keep the collar and contact shading fixed as the inset changes state. |

Keep high-resolution concepts and prompts in `art/source/`. Bake and
register each runtime sprite at its assigned size before it enters a scene.
Inspect the sprite beside Charlie, forage, its terrain, and nearby mechanisms
at 1×. Evaluate the visible size of edge steps, bevels, clusters, and accents.
A larger canvas can hold a larger object while keeping the same pixel pitch.

For the current maps, compare the amount of detail in First Bites, The Key,
and Portal Crossing. For a Forest redesign, establish that balance in the
paired pilot rather than treating the existing floor as the target.
Put all four opening maps and the affected campaign maps on a shared art
board before revising individual plates. Keep the value changes that show
material, depth, and lighting within a shape. Quiet the floor by reducing
repeated tiny highlights and seams. Preserve larger changes in stone,
wood, water, and foliage tones, along with readable pickup and gate silhouettes.

Run `versions/foxtrot/.venv/bin/python versions/foxtrot/tools/art_pipeline/check_sluice_pixel_art.py`
with the [Foxtrot Python environment](../README.md#python-tooling).
Foxtrot's source CI runs the same check. It verifies
registered dimensions, project sampling defaults, terrain and vortex grids,
and the housing fit, color, and alpha limits. Use live review to judge composition
and detail. Run the portal traversal check when changing portal sprites,
sampling, or viewport fitting.

Rebuild the upright portal energy and floor cracks with
`versions/foxtrot/.venv/bin/python versions/foxtrot/tools/art_pipeline/prepare_sluice_upright_portals.py`.
To reproduce the historical fitted housings, use
`versions/foxtrot/.venv/bin/python versions/foxtrot/tools/art_pipeline/prepare_sluice_fitted_housings.py`.

## Palette and placement

- Use the [shared silhouette shader](../game/sluice/presentation/materials/sluice_outline.gdshader)
  as the reference for the snake, bandana and forage ink. Its two-tone rim
  spans two pixels inside and two outside a straight edge. Keep the tongue's
  narrow paint visible by placing both ink bands outside it.
- Anchor forage by its main visual mass, floor vortexes by the center of the
  cell, and the door and upright portals by their ground thresholds.
- For an integrated exit, center the painted opening on the collision
  column and align the visible sill with the lower grid seam of the exit tile.
  Use the same threshold and centerline in every shutter state.
- Use a warm near-black perimeter and upper-left light for stonework. Shift
  terracotta toward plum or charcoal in shadow, then use ochre and cream to
  pick out bevels. Keep moss olive to tie the board to the snake.
- Check the silhouettes and thresholds in motion. The closed shutter covers
  the opening, the open door exposes the dark recess, and portal energy
  preserves a readable core.

## Biome terrain

These settings describe the existing terrain pipeline. A revised Forest
pilot may change its repeated-floor dimensions and construction after
approval; preserve the native pitch, sampling and static-art proportions.

| Property | Foxtrot standard |
| --- | --- |
| Reference | Start from the biome's assigned exit, Charlie at gameplay scale, forage, and a frame of the active portal or vortex. Use them together to judge scale and color. [Biome reference sheets](source/biome-terrain-v2/) |
| Pixel pitch | One cell is 62 native pixels. Paint terrain in two-native-pixel steps with no dithering. Floors and exteriors are 496 × 496 and wrap across eight cells. Rims are 248 × 24 and wrap across four cells. Sample with nearest-neighbor filtering. |
| Color and detail | Use up to 24 colors per ground tile and 16 per rim. Build broad flat facets and put detail into selected clusters. Keep the walkable ground quieter and lighter than the exterior. Keep the space around a door threshold clear. |
| Ink | Use dark local colors around raised forms or deep crevices. Keep flat terrain edges quiet so the snake, items, and mechanisms retain the clearest silhouettes. Use solid and transparent pixels for rim cutouts. |
| Light and shadows | Match the exit's lit faces. Terrain forms have short, firm contact shadows. Charlie and forage use the [shared ground-shadow tint](../game/sluice/presentation/sluice_ground_shadow.gd). |
| Effects | Reserve bright cores, strong color accents, and animation for the existing portal, door, and pickup effects. Keep glowing marks and broad soft halos out of static terrain. Verify that a vortex still reads at its center and the door opening remains clear. |

Bake the source atlas with
`versions/foxtrot/.venv/bin/python versions/foxtrot/tools/art_pipeline/prepare_sluice_terrain.py` and run
the same command with `--check` to verify the registered dimensions, palette,
pixel grid, and rim transparency. Use Pillow 10.1 or newer.
Review each level in-game at native scale with the door, snake, key or fruit,
and portal visible where applicable. Check an active portal or vortex in
motion and confirm that the floor, chasm, and exterior remain distinct.
