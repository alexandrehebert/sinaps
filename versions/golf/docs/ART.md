# Golf artwork

The original design brief lives in [BRIEF.md](BRIEF.md). Golf uses original geometric artwork. The populated vector boards in [art/maps](../art/maps/) show the playable footprint, outer frame, starting snake and every object at its initial location. Open [Awakening](../art/maps/01.svg), [Two Places](../art/maps/forest-10.svg) or [Synapse](../art/maps/circuit-12.svg) in a browser. The [alternate crossing study](../art/portal-pair-study.svg) shows the optional C/F glyphs at Elsewhere’s two mouths.

## Interface icons

The toolbar, menus, joystick and results use [Lucide](https://lucide.dev/) 0.468.0 from `lucide-static`. The [license](../ui/icons/LICENSE.txt) ships with the game. The previous restart arrow placed a separate arrowhead over an arc, which made the direction hard to read. Use the same [rotate-ccw](https://lucide.dev/icons/rotate-ccw) icon for the header and Pause. The primary result button keeps only its Enter shortcut on keyboard.

Keep the rows of [controls.svg](../ui/icons/controls.svg) in the same order as the [icon enum](../ui/icons/icons.gd). Each 24-unit outline sits in a 32-unit cell with a 4-unit gutter. The sheet uses white strokes with rounded ends and joins at 2.3 units, rendered at four times design size with mipmaps. Apply color through the drawing helper. Use `tools/check-home.cjs` and `tools/check-loss.cjs` to inspect the 42-unit toolbar buttons, short landscape screens and localized settings.

## Editing a board

From `versions/golf`, adjust the authoritative rows or patrol in [levels/catalog.gd](../levels/catalog.gd) and the vector shapes in [art/compose.py](../art/compose.py). Run `python3 art/compose.py` and inspect the affected populated compositions before deriving the runtime marks. Keep the catalogue’s quoted keys, plain row arrays and explicit Vector2i patrol coordinates for the composition reader.

When a glyph changes, run `python3 art/compose.py --atlas` and then `tools/golf --headless --import`. The atlas uses the composition’s glyph order, sixteen columns, 128-unit pitch and 14-unit padding. Keep the enum and region helper in [board.gd](../presentation/board.gd) in sync. At phone scale, ordinary bilinear sampling aliased narrow rings and key outlines. Keep the padding and mipmaps enabled and inspect a 390-pixel portrait capture after editing the sheet.

The SVG files are design sources. The game uses the derived [marks.svg](../presentation/marks.svg) and [biome table](../presentation/biomes.gd). The renderer draws the inset floor, frame and dot pattern once per level. The app fits both axes at a single uniform scale. One cell measures 100 design units. Animations, eye direction, tail shaping, trap counters, lock transitions and pulse effects are runtime details. Keep review captures at their original aspect ratio.

## Shared shadows

Hand-drawn shadows used different colors and shapes, and some berry clusters cast a separate shadow for each bead. [compose.py](../art/compose.py) now applies one translucent copy of the finished silhouette behind each raised glyph. New glyphs inherit this automatically. Only recessed portal lenses and the parts listed in `overlays` skip it.

The [old mechanism artwork](../art/archive/before-mechanism-shadows/) omitted traps and patrols from the raised list. Pressure plates cast from the moving cap over an opaque navy socket, so their edge changed with depth and ignored the Forest floor. Keep one shadow on the stationary housing. Keep the device rim consistent across plates, gates and all spike phases. Rotate only the patrol arrow. Check [Borrowed Time](../art/maps/circuit-05.svg) through a full cycle, [Counterweight](../art/maps/circuit-10.svg) beside its walls and [Roots](../art/maps/forest-05.svg) beside its stumps. The lower strip should match the nearby wall on each floor and stay still as the button sinks.

Edit `SHADOW_INK`, `SHADOW_OPACITY` and `SHADOW_DROP` in [shapes.py](../art/shapes.py). The drop is measured in hundredths of a cell, with seven units available below the wall. All five materials share `WALL_RADIUS`. The generated table passes the same light settings to the frame and animated snake. The snake blends the ink with the floor once to keep overlapping tail circles from darkening.

Follow the board workflow above. `tools/check` compares the atlas and runtime table against the source without rewriting files. Compare [default](../art/review/shadows-default.png), [forest](../art/review/shadows-forest.png) and [portrait](../art/review/shadows-portrait.png) for a single lower edge under each cluster and the same drop under walls, gates and the snake. The [earlier compositions](../art/archive/before-shared-shadows/) preserve the previous lighting.

## Pressure plates

A solid lilac stone fits inside a hollow round plate. Both carry the gate’s diamond. The stone sinks into the ring during the last quarter of a push and rises during the first quarter when pushed off. The fixed rim turns mint when either a stone or the snake occupies the plate. Compare [Hold On](../art/maps/forest-02.svg) with [Heavy Lifting after two pushes](../art/plate-loaded.svg). Keep the engraving centered at y=43 on the raised stone and y=47 in the socket. Reduced motion shows the final state immediately.

## Restyling the game

Both portal pairs use a single circular frame and six vanes. A/B are cyan and C/F are orange. Each pair shares its artwork across both ends. Only the vane shapes and the dark interior material change by biome. Keep A/B and C/F in that order in the atlas table. Check both pairs together on [Treetops](../art/maps/forest-11.svg) and [Relay](../art/maps/circuit-06.svg).

Both ends begin opening 2.6 cells from the head and are fully open one cell away. Keep them open while either mouth is occupied, then ease them shut as the tail leaves. Rotate the vanes continuously in opposite directions on the paired ends, keeping them still in reduced motion. Check both directions through a full rotation and verify paired opening and release in the draw test. Watch Elsewhere through the last tail segment as well. A full-width cap used to vanish when the segment reached zero length. The cap, shading and taper should shrink together as the tail clears the entrance.

Change the snake palette in [compose.py](../art/compose.py) and regenerate the biome table. The renderer reads the current world, the preceding endpoints and direction, and a fraction between steps. It retains corner cells and rounds the local path. Each portal break terminates a strip and resumes the next strip at the paired mouth. Keep the departing tail’s previous mouth for its final partial step. A single head has no body edge, so its entry comes from the paired destination. Check both a single-segment crossing in development mode and Crossroads with its long body after changing interpolation.

### Biomes

The [device and food study](../art/review/biome-kit.png) compares Origins, Forest, Circuit, Reef and Glacier from top to bottom. Read across each row to compare key bows, locks, exits, controls, gates, rocks, patrols, spike states, crossings and shield fruit. The lower row shows the terrain and food rotation. Use a six-unit rim and eight-unit central strokes on a 100-unit tile. Keep secondary marks to two subdued accents outside the central symbol. Amber signals locks and keys, lilac marks gate controls, mint shows activation and red signals danger. The raised wall lip and shadow share a footprint across all five kits. A power symbol means a permanent switch and a diamond means pressure. Keep the white plus on shield fruit distinct from the mint check on disarmed spikes.

The board and offscreen hints use the same logical glyph IDs. The generated `devices` map resolves those IDs to local artwork. Define the new material and device shapes in `art/compose.py` before exporting. Check the small markers and the full-size board together after changing the atlas.

[Clearing](../art/maps/forest-01.svg) uses forest terrain, continuous timber and a rotation that starts with raspberries, blueberries and cloudberries. The [original forest study](../art/archive/forest-study/maps/10.svg) used Two Places, now the seventh Forest puzzle. Mechanism colors stay consistent across biomes. Set the snake’s `snake` and `shade` colors in the same biome entry as the floor. The populated map, Home and gameplay share that palette.

To add a biome, set its Classic starting multiplier in [BASE_PACE](../levels/classic.gd), append new glyphs to `marks` in [compose.py](../art/compose.py) and add a `biomes` entry with terrain colors, snake colors, interface colors and nonempty lists of wall and fruit names. Set `background` for the full canvas and surrounding artwork, `panel` for controls and `soft` for secondary text. The snake color also supplies the interface accent. Compare [Origins Classic](../art/classic.svg) with [Forest Classic](../art/classic-forest.svg). The wall index cycles by column plus row. Assign the biome to a level and inspect the populated SVG and fruit studies first. Then run `python3 art/compose.py --atlas` to generate both the texture and the matching runtime table. Keep the previous compositions in the archive. Run `tools/check` and compare the level in landscape and portrait, including the offscreen food markers.

Use the same visual vocabulary across the full board. Amber locks turn into mint arrows. Lilac switches latch, plates depress and matching gates retract. Amber rails mean a gate is closing behind the snake. A patrol’s chevron points to its next cell. Centered trap dots count down to the next change in danger. Four mint dots decrease to three, two amber dots decrease to one, then two red dots decrease to one. Warning zigzags and solid active spikes stay legible when motion is reduced. Reduced motion keeps essential movement and state transitions, disabling idle flourishes and event effects.

See the earlier Elsewhere portals on [desktop](../art/review/aperture.png) and in [portrait](../art/review/aperture-portrait.png). Earlier campaign captures in the verification report retain the previous design.

### Exit arrows

The atlas has four open exits. Only the inner arrow rotates so the frame shadow always stays below the tile. The lock remains upright. For levels starting locked, [open-exit studies](../art/open-exits/) show the arrow in the full starting layout with required pickups removed. These are orientation references, not simulation snapshots. The [previous sources](../art/archive/right-exits/) preserve the single-direction artwork.

## Gate rails

The renderer used horizontal rails for every gate, placing them across the vertical path in [Synapse](../art/gate-open-circuit-12.svg). A gate between left and right walls now draws vertical rails along those walls. Horizontal passages keep their top and bottom rails, as in [Heavy Lifting](../art/plate-loaded.svg). Mint and amber states share the same geometry. The draw suite replays every solution and checks that rails run parallel to travel through the gate.

The closed icon previously used a single pair of vertical bars even after the rails followed the passage. Select the horizontal or vertical glyph using the same axis as the rails. Keep the diamond centered and the shadow beneath both tiles. Compare [Connection](../art/maps/circuit-03.svg) and [Synapse](../art/maps/circuit-12.svg) before and during opening. Their bars should line up with the emerging rails. Rails drawn behind a fully closed gate leaked mint through the translucent lower shadow. Draw them only after opening begins and check the closed edge against the neighboring wall.

## Connected walls

[terrain.py](../art/terrain.py) groups walls that share an edge, removes internal edges and rounds the remaining outline. A single clipping path keeps the material continuous through bends and branches. Diagonal neighbors stay separate. Each biome has three designs for isolated blocks. Use the same inset for isolated and connected walls. In a 100-unit cell the solid wall spans x=9–91 and y=4–90, leaving 12–13 units between the wall and a neighboring Circuit trap rim. The cast shadow extends another six units down.

Run `python3 art/compose.py --atlas` after changing walls. It generates both the populated maps and transparent [terrain layers](../presentation/terrain/) from the same rows. Import new layers at SVG scale 0.64 with mipmaps enabled. The board loads one layer on entry using the biome, dimensions and wall locations. Uncatalogued layouts fall back to individual atlas blocks. The draw test checks the alpha at every cell center against the collision map.

## Fruit rotation

Each biome has twelve ordinary pickups. Shield fruit keeps its own symbol and does not advance the rotation.

The [original red apple](../art/archive/apple-only/maps/01.svg) sets the style for the Origins pickups. Keep its mint foliage, short cream glint, darker lower rim and shared shadow. Draw the shadow beneath the whole bunch of grapes to avoid dark bands between grapes. The old banana’s long highlight followed the lower edge almost to its pointed tip. Keep both ends distinct and leave enough yellow around the short highlight to read the curve at phone size.

The [fruit comparison](../art/review/fruit-comparison.png) shows the previous set, the revised set and the revised set at 39 units per cell. Check all four Awakening compositions at 390 pixels wide before exporting the atlas.

Awakening has three pickups, including one at the first upward turn (9, 5). The [first board](../art/maps/01.svg) and [alternate compositions](../art/fruit/) show the twelve varieties. Assign artwork once in row order on level load and keep the assignment while fruit disappears. Each level advances its own selection between attempts during the session. The optional `fruit_start` index selects a starting point within the biome’s rotation. The draw test verifies rotation, stable artwork and the opening exit requirement.

## Eyes at impact

The idle blink used to keep running after a loss because the face read only the animation clock. Use the same contact threshold as the impact ring. From that frame through Game Over, both single-cell and longer snakes show fixed crosses, including with reduced motion. See [Lock & Key at the wall](../art/wall-hit.svg). The collision suite samples several blink times after contact and checks that starting a fresh attempt restores live eyes.

## Mascot and interface colors

Origins uses a deep plum floor, terracotta sandstone walls and a peach snake with coral shading. Keep the wall bands darker than the snake and the orange keys. The selected Home preview and loader share the sunset lighting.

Reef uses a pink snake against teal water and branching coral walls. Glacier pairs a pale blue snake with faceted ice walls and berries. Compare [Lagoon](../art/maps/reef-01.svg) and [Snowfall](../art/maps/glacier-01.svg) at phone size.

The shared app mark, touch icon, splash and Web loader use the sage green and warm charcoal palette of neutral Home. The mascot uses olive shadows and ivory highlights. Keep this palette confined to the unselected state so biome previews retain their own lighting and colors. The previous [multicolor icon](../art/brand/snake-multicolor.svg) and [splash](../art/brand/splash-multicolor.png) are archived. The loader previously hardcoded Origins pearl, so a fresh launch changed colors during the handoff. Check the loading frame and Home together on desktop and phone. The release test samples both browser icons after startup. The earlier [pearl mark](../art/brand/snake-pearl.svg) and [splash](../art/brand/splash-pearl.png) remain archived.

The in-game header pairs the level number in the biome accent color with the title and hint. Classic uses this space for the live stats. Check that long translated hints clear the controls and minimap at phone size.

The previous shader shifted only pixels with more green than blue. Cyan studio highlights, reflected light on the belly and the floor glow survived on the golden Forest mascot. Keep the original photo intact. The [Home shader](../ui/brand/mascot.gdshader) now maps luminance through the backdrop, shade, snake color and white. Only Circuit retains the original studio rim and its green-to-mint adjustment.

Check [Origins](../art/review/palette-origins.png), [Forest](../art/review/palette-forest.png) and [Circuit](../art/review/palette-circuit.png) side by side. The [Web loader](../tools/web-shell/index.html) uses the same luminance stops as the sage mascot shader before the profile is available. Compare the loading screen to the first frame on a fresh profile. Run `tools/check-home.cjs` against the Web build to check the rendered colors, including cyan leakage.

Circuit uses the same wall footprint and shadow rule as the other biomes. The [previous mirrored traces](../art/archive/before-single-trace/maps/circuit-01.svg) repeated bright contacts across the board, making walls compete with pickups. Run muted traces along the connected walls, following bends and terminating at junctions. Check that all three charges stand out on [Pulse](../art/maps/circuit-01.svg) and the gate stays distinct on [Synapse](../art/maps/circuit-12.svg) at phone size. [Classic](../art/classic-circuit.svg) rotates through the same pickups. The [previous boards](../art/archive/before-circuit/) preserve the original palette.

In Pause, the house button returns to Home. Keep a shared middle dot separator for Sound, Reduced motion, Haptics and Language. The result overlay retains the localized Home label.

## Motion

Use [Motion](../presentation/motion.gd) for presentation timing and easing. Give controls immediate feedback over 120 ms, slide menus and biome selections over 240 ms, and allow 320 ms for camera zoom. Hold the board for 450 ms after a win or loss so the player can see where the run ended.

Advance ambient animation once per frame. Keep movement, hazards and countdowns on simulation time. With reduced motion enabled, check that pickups, gate states and results remain clear without animation.
