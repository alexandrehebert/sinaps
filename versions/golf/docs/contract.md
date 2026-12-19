# Golf architecture

[Main](../app/main.gd) owns the player scene, menus, level changes and device events. [Profile](../app/profile.gd) saves local preferences and progression separately from attempts. [Session](../app/session.gd) owns one world, a clock, a two-turn queue and a recording. Replacing the session resets a run. The simulation loads no nodes, art, UI, sound, physics or frame timers.

## Input and timing

[Steering](../input/steering.gd) tracks one touch or mouse drag. The ring snaps to the portrait hint when pressed inside it. The original press always defines neutral. Moving ten logical pixels engages the dominant axis. Holding a direction emits once until the axis changes or the grip returns to neutral. UI taps bypass gesture capture. Touch steering starts in the lower half, at least one ring radius from either side and 20 logical pixels from the bottom. These limits apply only at touch-down. Release, cancellation, a new attempt, resize, focus loss or an outcome clears ownership. [Turns](../input/turns.gd) validates against the most recent accepted direction. Repeats, reversals and a third pending turn are ignored. A forward start wakes the session without wasting a queue slot.

The first input starts movement on the next frame. After that each step consumes at most one turn. Campaign uses 285 ms steps. This fixed interval gives a little more planning time than Alpha's offline 250 ms starting value. Classic scales elapsed time by the selected biome’s base pace plus a length bonus. Home and the session use the same pace function. The interpolation fraction keeps the same denominator across growth. Frame stalls contribute at most 100 ms to avoid a burst of lethal catch-up moves. The rule clock and patrol both slow down under extreme load. Focus loss pauses and flushes pending turns.

One character records the consumed command per tick. A dot continues forward. A saved replay contains the level title, starting rows including any adjusted body, speed and command string. Load against the same revision of the catalog because heading, patrol and objective defaults come from that level. Step through a failing tape with the inspector to compare the tick, queue, body and portal mouths. The [campaign check](../tests/campaign.gd) verifies commanded heading, expected outcomes and interactions using the same session. It also computes a lower bound on the route from the plate to the gate in Two Places.

## Game modes

[Classic](../levels/classic.gd) supplies a separate arena and a new seed per run. Home previews a biome independently of the current session. Starting an unfinished campaign saves its ID, even before the first clear. Browsing tabs and playing Classic leave it unchanged. Older saves identify progress through partial clears. Campaign uses that biome’s puzzles. Classic passes the selected biome to the renderer and keeps its current world, clock, food cells and best score when resuming across biomes. The terrain, food and offscreen marker caches refresh on a biome change even if the simulation tick stays the same. Starting a campaign filters the catalog by biome. The profile stores the last puzzle title per biome. Numeric offsets could open unrelated puzzles after a reorder. Read old offsets through the frozen 12/6/6 order, treating a single legacy index as Origins. If the puzzle left its campaign, open that campaign’s first uncleared puzzle or its first puzzle if complete. Completion uses unique catalog titles, independent of language. Every puzzle in earlier campaigns must be cleared before the next one opens. Modified runs never count. Both use the same input, movement, collision and drawing code. The Classic branch finishes a successful move after growth and food placement. The board assigns the next fruit glyph after an eat event, including with reduced motion enabled. Its victory effect starts on the final head cell.

The profile stores the mode and Classic best length alongside campaign completion and last level. A mode switch discards the current attempt. Selecting the same mode closes the picker without restarting. The campaign replay tools apply only to authored puzzles.

## State and effects

[Layout](../simulation/layout.gd) parses the [catalog](../levels/catalog.gd). Each level has a unique title, which is also its progress and recording key. Authored cell positions identify individual controls. All gates on one board share a single all-required circuit. See [rules](RULES.md) for tick ordering and mechanism extension points.

[World](../simulation/world.gd) is the sole authority for occupancy, portal breaks, mechanism power, outcomes and events. The board reads that state and caches only the preceding visual endpoints and transition data. [Snake](../presentation/snake.gd) draws the head, tapered body and separate portal strips. [Board](../presentation/board.gd) owns map styling and effects. [Cues](../audio/cues.gd) synthesizes small PCM clips once and responds to events through five reusable players. The [HUD](../ui/hud.gd) maps layout and hit areas into a common scale. Debug overlays share the board transform. No visual callback advances the world.

[Framing](../presentation/framing.gd) sizes portrait cells from the viewport when height exceeds 1.32 times width. The clipped board and inspector move together between bounded head positions using the board’s animation fraction. Portal transitions ease between mouths. Reduced motion and wider layouts fit the full room. The HUD stays fixed.

## Decisions from earlier versions

- Alpha's offline loop keeps steering simple and fast to restart. Golf uses a single player and authored puzzle routes.
- Epsilon proposed occupied gates, body-held plates, danger to the tail and explicit portal breaks. Golf tests those rules directly.
- Foxtrot's campaign shows the value of short, food-free lessons after the opening. Its overlap test and stabilization record motivated checking actual crossings, player entry and separation of level data from artwork. The historical audit's visual preferences do not constrain Golf.
- Zeta proposed a two-turn queue and fixed steps for browser play. Golf implements these in GDScript, with real and replayed inputs sharing the same validation.

Keep the next iteration focused on playtesting turn timing, first-time recognition of gate and spike states, and the difficulty jumps into Clearing and Pulse. Try alternative palettes in the board and snake painters without changing simulation files.
