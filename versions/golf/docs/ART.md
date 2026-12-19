# Golf artwork

The original design brief lives in [BRIEF.md](BRIEF.md). Golf uses original geometric artwork. The populated vector boards in [art/maps](../art/maps/) show the playable footprint, outer frame, starting snake and every object at its initial location. Open [Awakening](../art/maps/01.svg), [Two Places](../art/maps/10.svg) or [Synapse](../art/maps/12.svg) in a browser. The [alternate crossing study](../art/portal-pair-study.svg) shows the optional C/F glyphs at Elsewhere’s two mouths.

## Editing a board

From `versions/golf`, adjust the authoritative rows or patrol in [levels/catalog.gd](../levels/catalog.gd) and the vector shapes in [art/compose.py](../art/compose.py). Run `python3 art/compose.py` and inspect the affected populated compositions before deriving the runtime marks. Keep the catalogue’s quoted keys, plain row arrays and explicit Vector2i patrol coordinates for the composition reader.

When a glyph changes, run `python3 art/compose.py --atlas` and then `tools/golf --headless --import`. The atlas uses the composition’s glyph order, five columns, 128-unit pitch and 14-unit padding. Keep the enum and region helper in [board.gd](../presentation/board.gd) in sync. At phone scale, ordinary bilinear sampling aliased narrow rings and key outlines. Keep the padding and mipmaps enabled and inspect a 390-pixel portrait capture after editing the sheet.

The SVG files are design sources. Only the derived [marks.svg](../presentation/marks.svg) ships. The renderer draws the inset floor, frame and dot pattern once per level. The app fits both axes at a single uniform scale. One cell measures 100 design units. Animations, eye direction, tail shaping, trap counters, lock transitions and pulse effects are runtime details. Keep review captures at their original aspect ratio.

## Pressure plates

The [old chevron](../art/archive/chevron/maps/06.svg) suggested a direction even when the linked gate was elsewhere. The raised [plate in Hold On](../art/maps/06.svg) now shares the gate’s diamond. Keep the socket fixed and move the cap down nine design units on contact. The mint rim extends past the stone in [Heavy Lifting after two pushes](../art/plate-loaded.svg). Verify that the plate lifts after the tail leaves and stays depressed beneath a stone. Reduced motion shows the occupied state immediately.

## Restyling the game

The [earlier portal design](../art/archive/orbit/maps/03.svg) used orbiting dots. A sawtooth radius originally made them jump once per second. The [two-band design](../art/archive/current/maps/03.svg) is also archived. The current lens uses six overlapping shutter blades. Both ends begin opening 2.6 cells from the head and are fully open one cell away. Keep them open while either mouth is occupied, then ease them shut as the tail leaves. The bezel tile holds rim highlights and notches. Rotate these continuously in opposite directions on the paired ends, keeping them still in reduced motion. Check both directions through a full rotation and verify paired opening and release in the draw test. Watch Elsewhere through the last tail segment as well. A full-width cap used to vanish when the segment reached zero length. The cap, shading and taper should shrink together as the tail clears the entrance.

Change the snake’s mint and shade in [snake.gd](../presentation/snake.gd) along with their design counterparts. The renderer reads the current world, the preceding endpoints and direction, and a fraction between steps. It retains corner cells and rounds the local path. Each portal break terminates a strip and resumes the next strip at the paired mouth. Keep the departing tail’s previous mouth for its final partial step. A single head has no body edge, so its entry comes from the paired destination. Check both a single-segment crossing in development mode and Crossroads with its long body after changing interpolation.

The [board](../presentation/board.gd) owns the floor colors, glyph atlas, event cues and effect colors. A new theme can replace those and the snake painter without changing the simulation. Use the same visual vocabulary across the full board. Amber locks turn into mint arrows. Lilac switches latch, plates depress and matching gates retract. Amber rails mean a gate is closing behind the snake. A patrol’s chevron points to its next cell. Centered trap dots count down to the next change in danger. Four mint dots decrease to three, two amber dots decrease to one, then two red dots decrease to one. Warning zigzags and solid active spikes stay legible when motion is reduced. Reduced motion keeps essential movement and state transitions, disabling idle flourishes and event effects.

See the updated Elsewhere portals on [desktop](../art/review/aperture.png) and in [portrait](../art/review/aperture-portrait.png). Earlier campaign captures in the verification report retain the previous design.

### Exit arrows

The atlas has four open exits. Only the inner arrow rotates so the frame shadow always stays below the tile. The lock remains upright. For levels starting locked, [open-exit studies](../art/open-exits/) show the arrow in the full starting layout with required pickups removed. These are orientation references, not simulation snapshots. The [previous sources](../art/archive/right-exits/) preserve the single-direction artwork.

## Gate rails

The renderer used horizontal rails for every gate, placing them across the vertical path in [Synapse](../art/gate-open-12.svg). A gate between left and right walls now draws vertical rails along those walls. Horizontal passages keep their top and bottom rails, as in [Heavy Lifting](../art/plate-loaded.svg). Mint and amber states share the same geometry. The draw suite replays every solution and checks that rails run parallel to travel through the gate.

The closed icon previously used a single pair of vertical bars even after the rails followed the passage. Select the horizontal or vertical glyph using the same axis as the rails. Keep the diamond centered and the shadow beneath both tiles. Compare [Connection](../art/maps/05.svg) and [Synapse](../art/maps/12.svg) before and during opening. Their bars should line up with the emerging rails.

## Fruit rotation

Awakening has three pickups, including one at the first upward turn (9, 5). The [first board](../art/maps/01.svg) and [alternate compositions](../art/fruit/) show the ten varieties. Assign artwork once in row order on level load and keep the assignment while fruit disappears. Each level advances its own selection between attempts during the session. The optional `fruit_start` index gives Two Places a different first selection. Keep the order of the fruit glyphs in the composition tool and the board’s `FRUITS` list identical. The draw test verifies rotation, stable artwork and the opening exit requirement.

## Eyes at impact

The idle blink used to keep running after a loss because the face read only the animation clock. Use the same contact threshold as the impact ring. From that frame through Game Over, both single-cell and longer snakes show fixed crosses, including with reduced motion. See [Lock & Key at the wall](../art/wall-hit.svg). The collision suite samples several blink times after contact and checks that starting a fresh attempt restores live eyes.

## Mascot and interface mint

The studio render's main green was warmer than the playable snake. Keep the source art intact. The Home shader uses the [snake's mint](../presentation/snake.gd) for its target. The [Web loader](../tools/web-shell/index.html) applies the same shift in sRGB. For the studio midtone (125, 228, 177), the green-minus-blue difference is 51. Adding 18/51 of that difference to green and 28/51 to blue gives (125, 246, 205), or `#7df6cd`. Clamp negative differences to zero to preserve the navy background and blue rim light. Compare the loader and Home at phone size when changing the palette.

In Pause, the house button returns to Home. Keep a shared middle dot separator for Sound, Reduced motion, Haptics and Language. The result overlay retains the localized Home label.
