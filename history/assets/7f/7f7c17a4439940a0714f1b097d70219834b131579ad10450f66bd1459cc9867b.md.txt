# Game Design

Epsilon proposes a top-down 2D Snake game. Guide Charlie with a floating joystick, eat to grow and make room for the body through increasingly crowded routes. The presentation emphasizes a readable grid, reliable turns and an expressive character. The retained Epsilon build contains visual and movement studies. See the [Foxtrot guide](../foxtrot/README.md) for the current playable campaign.

## Modes and screens

| Mode | Goal | Level format |
| --- | --- | --- |
| Arcade | Grow, beat a record or fill the playable area. | Compact arena visible at once. |
| Campaign | Follow a route, meet objectives and reach an exit. | Cardinal paths and irregular terrain, with a following camera when needed. |
| Local duel | Outlast the other player. | Shared arena with simultaneous collision resolution. |

The menu flow is startup loading → home → bandana → mode and map → arena loading when needed → explicit start → play → result → replay or change arena. Save bandana, settings and records locally. Keep replay one action away. The bandana changes the player's color and motif. Charlie's palette and abilities stay the same. See the [art direction](ART-DIRECTION.md) for portrait and character design.

| Screen | Required information or action |
| --- | --- |
| Home | Play and open settings. |
| Bandana | Face and neck portrait, pattern and name, in-game sprite preview, confirmation. |
| Mode and arena | Available modes, biome preview and clearly stated edge rules. |
| Play | Arena, score and record or player indicators, pause, touch joystick when needed. |
| Pause | Resume, restart, settings and return. |
| Results | Score, record or winner, expression appropriate to the outcome, replay and map selection. |
| Campaign | Level selection and progression, objective, exit, success and retry. |
| Duel | Player and controller assignment, bandanas, ready states, countdown and rounds. |
| Loading and offline | Actual progress, retry and cached-version state. |

The [player journey](USER-JOURNEY.md) maps these screens, Back behavior, settings and recovery, with versioned visual proposals. On return visits, Play can reuse the saved bandana. Replay is an explicit start action for the same arena; cached replay does not repeat setup. Settings return to their caller, and returning to Pause requires an explicit Resume.

## Loading and offline

The planned loading screen covers first launch and preparation of the selected arena or biome. Show SINAPS identity with lightweight visuals, localized status text and real progress when available; use an indeterminate indicator when the total is unknown. Keep it readable within phone safe areas and provide a still or reduced-motion presentation. The Web startup screen must be visible before the engine is ready, with a continuous handoff to Godot's interface.

Start simulation and accept gameplay input only after all required assets are ready and the player explicitly starts. Skip unnecessary loading screens for cached replay and add no minimum display time. If loading fails, stop the transition, explain the failure and offer retry. Show offline or cached-version availability only when it is known; full offline caching and update behavior belong to the installable Web release. The [Web proof](art/previews/round-19-web-proof/README.md) implements the startup portion for the art review, including download failure and retry and a handoff after the first rendered frame. Selected-arena loading, gameplay start and real-device checks remain pending in the [roadmap](PLAN.md#loading-screen).

## Arcade rules

These are initial settings for playtesting. The fixed review scene uses a 14 × 12 grid, and each playable arena will define its own dimensions and edge policy.

| Rule | Initial setting |
| --- | --- |
| Start | Four cells. Cover lengths one and two in rules and visual checks. |
| Movement | Automatic in four directions, at most one turn per tick, with reversals forbidden. |
| Speed | Pocket starting values of 270 ms per tick, 2 ms faster per food, with a 210 ms floor. Tune on a phone. |
| Food | A biome-specific stationary item on an allowed free cell, worth one point and one body cell. |
| Edges | The teaching arena uses closed, fatal edges. Other levels may explicitly allow wrapping. |
| Collision | A tail cell is free if it vacates that tick and growth does not hold it. |
| Result | On collision, freeze the last valid pose, show a short reaction and open results. A full playable grid is a win. |
| Pause | Pause through an explicit control or on loss of focus in solo play. Resume explicitly. |

The [food and biome guide](FOOD-AND-BIOMES.md) defines allowed spawns, the shuffled bag and visible placement.

## Floating joystick

The joystick begins where the player touches an allowed area. Keep a clear area low on the screen so a thumb does not hide Charlie. UI buttons take priority. One touch owns the joystick until release or cancellation. Releasing the touch dismisses the control and Charlie continues along the current heading.

Use a dead zone and hysteresis near diagonals. Keyboard and gamepad input produce the same cardinal intents as touch input. Support the directional pad, analog stick, arrow keys and configurable keys. Menus support controller navigation.

Queue up to two accepted turns. Validate each against the last queued heading and suppress repeated copies. Keep a held intent when the queue is full and reconsider it when a slot opens. This matters when the player holds a turn through more than one tick.

## Campaign

Each level references a biome and defines a walkable mask, starting chain, food, objectives, exit, camera bounds and mechanism IDs. The mask supports L or U shapes, islands linked by crossings, forks and rooms. Water, void and lava are blocked in the initial levels. The bridge's logical state decides whether its cells are walkable. Paths and collision rules stay cardinal.

The initial proposal starts at length four, with a stable pace and hand-placed food. Optional food creates detours and raises the maximum length the level must support. Announce collection objectives before the start. Provide loops, wider spaces or alternate routes wherever the player must wait while moving. Evaluate routes and time windows for the entire body at maximum possible length.

Frame a small map in full. On larger maps, follow the head with gentle lookahead and appropriate camera limits. Hazards need enough visible approach distance for the warning and reaction time at the current speed. Offscreen segments can still occupy bridges, doors and hazard cells.

At a valid exit, record the completion state once and suspend play and hazards. Advance the existing body along its route through the threshold, using a short acceleration and a shared mask for Charlie, fabric and shadow. The tail disappears last, then results appear. An initial timing study can target 0.4–0.8 seconds for short or medium bodies. Reduced motion keeps a short, steadier transition. Pause and resume preserve this state and the single completion record. Failure restarts the current level. Checkpoints and narrative are later possibilities.

Build the campaign through one complete level first. The proposed order is a route with a clean exit, a permanent switch and door, a simple portal pair, a timed spike hazard with a waiting loop, then a bridge, a rolling obstacle and a patrol on separate teaching routes. More involved circuits and pressure plates can follow. [Coordination checks](COORDINATION.md#review-checklist)

## Hazards and switches

| Mechanism | Proposed behavior |
| --- | --- |
| Permanent switch and door | The head entering the switch latches the circuit until restart. Stable IDs address targets. A shared symbol identifies the switch and target. |
| Pressure plate | Occupancy by any segment holds the circuit. It releases after the tail leaves. |
| Bridge | A deployable deck opens a crossing above a gap. The first test uses a switch. Show the deck, gap and hinge. |
| Spikes | Cycle through idle, warning, active and retreat. Make the warning and escape route readable. |
| Patrol | A predator follows a fixed cardinal route and visibly turns at each end. Provide a crossing or alternative path. |
| Rolling obstacle | A rock or log follows a groove that crosses Charlie's route at grade. The player enters the groove's cells through a visible opening and crosses between passes. Give a clear start cue. |
| Fragile ground and jets | Later concepts with visible warnings and exposure times defined as level data. |

A switch can target a door, bridge or portal pair. For the first lesson, keep a single target near its switch. More complex circuits express their combination rule explicitly, such as requiring all switches. A commanded door or bridge initially remains passable until the body clears it. Active hazards can hit any segment.

Moves derive from the same pre-tick state. Check occupancy and swaps. For fast obstacles, sweep the crossed cells and intervals, including paths that intersect even when the entities finish the tick in different cells. Keep warning, transition, active and retreat timings in simulation data. Pause freezes cycles and restart resets them.

## Portal transit

The blue and orange portals use separate glyphs and level-defined orientation. A level can define either or both travel directions, and a switch can activate the pair. Begin with a pair that preserves heading. The first turn on exit, reciprocal use and other orientations need their own review.

An active portal shows a magical energy surface within its stone frame, with a dark depth center and blue or orange luminous ripples. Keep the energy on a separate layer for later animation; its canvas, ground anchor and clipping threshold remain fixed. The dormant state has no active warp. Draw the energy behind the approaching snake and the foreground lip over the shared masked silhouette. Reduced motion holds a still energy phase. [Static warp preparation](art/previews/round-23-portal-warp/README.md)

Track the oriented break in the path through source, destination and their release cells. The head disappears into the source and emerges from the destination, followed by the body and then the tail. Mask the entire visible silhouette and shadow at each threshold, including fabric and a digestion bulge. The drawing follows the local tangent on each side of the break. Across the two portals the rendering contains two separate pieces, free of a connecting band or an extra tail. Swapping portal colors swaps the roles without changing the sequence.

A blocked destination or release cell follows ordinary collision rules. Inhibit immediate re-entry until the head leaves the receiving area. Defer deactivation until the tail clears transit. The campaign exit uses the separate completion behavior described above.

## Local duel

Proposed first mode is two players, equal base speed and distinct bandanas, playing best of three rounds on the same screen. The last survivor wins. A simultaneous death is a draw. Resolve all intents, growth, vacated tail cells and collisions together. Heads entering the same cell or swapping cells both collide. A dead body stays through the end of that round. The first target is a shared display with controllers. Network play is a later decision. [Technical stack and platforms](STACK.md)
