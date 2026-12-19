# Build SINAPS Golf

Implement **SINAPS Golf**, a new, complete, playable single-player Snake puzzle game in `versions/golf/`. Work in the existing SINAPS repository. Start fresh and carry the project through implementation, testing, polish and handoff. A plan, architecture skeleton, mockup or standalone demo is insufficient.

Golf’s primary objective is to make SINAPS fun to play, easy to extend and inexpensive to redesign visually. Invest in gameplay depth, movement quality, meaningful interactions, feedback and the speed at which we can try new ideas. Keep visual production deliberately simple. Make the game feel polished through its behavior, motion, responsiveness and coherence.

## 1. Design around the body

**The snake’s body is simultaneously a resource, a tool, an obstacle and a vulnerability.**

Design puzzles around what the player can do with their length, where their body is and when their tail will move. Growth should open possibilities while reducing maneuvering room. A portal can let the snake occupy two disconnected spaces. A boulder can take over the work of holding down a plate. A route safe for the head may leave the tail exposed.

Build at least one signature puzzle where the player must grow long enough to hold a pressure plate, send the head through a portal and enter a linked gate before the tail releases the plate. Make the relationship visible and necessary. Verify that a short snake cannot simply take the same route.

Aim for a game where players can read the board, form a plan, execute it with responsive controls, understand a failure and retry immediately. Prioritize spatial reasoning over reflex difficulty. Make moving around even an almost empty board satisfying.

## 2. Learn from the repository and set boundaries

Read the root instructions, version index and applicable local guidance. Inspect relevant documentation and representative code or tests before deciding what to reuse.

- Alpha — inspect the original gameplay loop and useful mechanical ideas.
- Epsilon — read `versions/epsilon/GAME-DESIGN.md` and relevant movement, portal and mechanism lessons. Pay attention to tail release, occupied doors and hazards.
- Foxtrot — read its README, plan, verification guide, `docs/audit/codex-handoff.md` and the stabilization record it references. Inspect actual movement, portal and input behavior where helpful. Learn from the coupling, rendering and verification problems.
- Zeta — read its README and plan for fixed-step simulation, input buffering, touch and browser considerations.

Distinguish shipped behavior, experiments, proposals and historical opinions. Briefly record which lessons influenced Golf and why. Keep this investigation focused and move into implementation promptly.

Use Godot 4 and GDScript by default. Record the exact engine version tested. Target desktop, browser and mobile from the start. Prefer a lightweight 2D rendering path compatible with the intended Web build. Make desktop play and a local browser build easy to launch. Provide touch controls in the same game.

Keep Golf’s project, code, assets, tests, tools, prompts and documentation under `versions/golf/`. Update the shared version index as needed. Leave Foxtrot as the repository default unless explicitly instructed to promote Golf. Preserve previous versions, original sources, history, existing artwork and unrelated working-tree changes. Follow applicable repository rules for documentation, artwork and verification. Keep verification off the user’s desktop unless a visible run is explicitly authorized.

Golf has artistic freedom. Earlier approval of a snake, vortex, pickup or animation does not bind this version. Do not import the old snake rig, Forest art pipeline, factory workflow or Debug workspace. Reuse a proven utility only when it clearly reduces complexity and keeps Golf independently runnable.

Exclude multiplayer, procedural level generation, accounts, a level editor, elaborate progression, an asset factory and speculative plugin systems.

## 3. Deliver a complete player experience

Launch directly into a polished player flow. Make the first level easy to start. Include a compact level selector, a readable objective, pause and resume, instant restart, failure feedback, success feedback, next level, replay and a clear campaign ending. Remember settings and simple progress locally where supported. A storage failure must not prevent play.

Keep the whole board visible on the small campaign maps. Fit wide and tall screens with uniform scaling, safe margins and legible controls. Keep touch controls clear of important cells. Let the player study each board before the first movement input. Start hazard timing with play. Avoid long transitions, repeated tutorials and forced waits after failure.

Implement all of the following in playable campaign content. Use these defaults unless playtesting reveals a concrete reason to adjust them. Document meaningful changes and preserve the central puzzle interactions.

- **Movement and growth.** Continuous automatic movement after the first direction, four cardinal directions, fixed logical grid steps and smooth visual motion between steps. Food adds length. Use authored food locations for puzzles. Make boundaries, walls, self-collision and the consequences of growth unambiguous. Allow entry into a tail cell only when the tail actually vacates it on that step.
- **Keys and exits.** Clearly show required keys, collection progress and locked versus available exits. State exactly when victory occurs. Prefer head entry into an unlocked exit.
- **Portals.** Paired portals transport the head, followed by each segment and finally the tail. Begin with heading-preserving pairs. Define entry and destination occupancy, exit direction, the first turn after emerging, blocked destinations, re-entry prevention, reciprocal use and repeated crossings before the tail clears. Preserve each outstanding break in the body path. Never draw a connecting strip across the board or spawn an extra tail.
- **Switches and doors.** A visibly linked switch permanently opens a door for the current attempt. Make the connection and state change clear even when separated on the board.
- **Pressure plates.** A plate stays active while occupied by any snake segment or a qualifying boulder. Release it when occupancy ends. Support an explicit all-required condition where a puzzle uses multiple plates. A closing door must let an occupying body clear safely. Define how new entry works during pending closure and communicate that state.
- **Boulders.** Push a boulder one cell with the head when the destination is valid. Let it hold a plate. Define blocked pushes and unsupported interactions such as pushing into portals. Prevent overlaps and accidental chain pushes. Teach the player to recognize irreversible positions and make retry immediate.
- **Timed traps.** Use a deterministic cycle with distinct safe, warning and active phases. Give the player time to route the entire body through danger. Provide a safe approach or circulation loop.
- **Enemies.** Include at least one moving patrol with a readable path, direction and cadence. Define contact with any body segment, simultaneous arrival and crossing in opposite directions. Avoid surprise spawns and unavoidable deaths.

Make danger readable without relying on color alone. Explain failures at the relevant cell or segment. If two rules compete on the same tick, resolve them consistently and test the chosen outcome.

## 4. Make controls feel excellent

Use one direction-intent contract for keyboard, touch, recorded input and tests. Support arrows and WASD, a quick restart key, pause and equivalent touch actions. Provide an intuitive touch scheme that works without covering the route. Document the controls in game and in the README.

Start with a two-turn queue. Validate a new turn against the last accepted direction, consume at most one turn per logical movement step and reject illegal reversals. Test fast corner sequences, duplicate input, key repeat and queue overflow. Tune speed, input timing and interpolation together. Do not inherit previous timings blindly.

Handle pointer ownership, cancellation, multiple fingers, UI touches, focus loss, browser visibility changes and resume. Pause safely when focus is lost. Clear stale input and prevent catch-up deaths after suspension. Make restart reset the entire attempt, including queued turns, hazard clocks, pending door changes, portal history and transient effects.

## 5. Keep the simulation independent

Use one authoritative, deterministic logical world. It must run headlessly without loading a rendered scene. Given the same level, initial state and tick-indexed commands, it must produce the same gameplay states and outcomes regardless of frame rate, theme, animation settings or VFX.

Use small modules with explicit ownership and dependencies. A useful starting layout is below. Adapt it to real needs and avoid empty folders or an abstraction for each noun.

```text
versions/golf/
  app/             startup, session flow, progression, persistence
  simulation/      world state, movement, snake path, mechanisms, hazards, events
  levels/          authored definitions, validation, campaign order
  input/           device adapters and intent buffering
  presentation/    board, snake, mechanisms, hazards, themes, shaders, VFX
  audio/           sound playback and optional haptics
  ui/              player screens, HUD, settings
  debug/           development controls and overlays
  tests/           simulation tests, replay fixtures, integration checks
  tools/           local run, verification and export helpers as needed
  art/             populated design sources and visual references
  docs/            concise rules, architecture and authoring notes
```

Keep the dependency direction simple. Input produces commands. Level definitions supply validated initial data. Simulation consumes commands and exposes state plus discrete gameplay events. Presentation reads state and animates events. Audio and haptics respond to events. The application owns the session lifecycle. Rendering, sound, timers in visual scenes, physics callbacks and animation completion must never decide gameplay outcomes.

Define and document the order of a logical tick. Cover intent consumption, proposed moves, portal traversal, pushes, growth and tail release, hazard movement, collision resolution, occupancy, mechanism changes, exit conditions and event emission. Specify whether a door uses previous or newly computed plate occupancy for entry. Resolve interacting moves from a consistent view of the world. Include same-tick victory and death, cell swaps, vacated cells and crossings. Test boundary cases where changing the order changes the result.

Keep portal discontinuities in simulation path data so the renderer can interpolate each continuous section locally. Preserve the information needed for growth during transit and multiple outstanding crossings. Avoid storing duplicate authoritative bodies in visual nodes.

Use simple data-driven level definitions and stable mechanism IDs. Validate dimensions, spawn and body geometry, bounds, legal overlaps, portal pairs, required objectives, patrol routes, timing, mechanism references and campaign IDs. Report useful errors with level, object and cell where possible. Separate structural validation from proof of solvability.

Demonstrate these properties before finishing.

- Run the real rules without a display, player scene or visual assets.
- Replay the same inputs with presentation effects disabled and confirm identical logical results.
- Show that a palette or material change requires no simulation edits.
- Author campaign levels with existing mechanics through data alone.
- Explain where a new mechanism would be registered, simulated, presented and tested.
- Keep ordinary changes local. Avoid a giant game controller, global mutable state shared by unrelated systems, generic frameworks and duplicated rules in tests or previews.

## 6. Give Golf its own visual identity

Aim for a tactile, slightly dimensional, minimalist 2D game. Use an orthographic top-down board, carefully rounded geometry, subtle bevels and contact shadows, a limited harmonious palette, controlled highlights, generous negative space and quiet surroundings. Keep cells and collision boundaries easy to judge without turning the board into a debugging grid.

For inspiration, consider Mini Metro’s visual hierarchy, Mini Motorways’ system readability, Monument Valley’s geometric elegance and Two Dots’ playful simplicity. Create an original visual language. Avoid copying their assets or layouts. Avoid elaborate illustration, heavy pixel-art production, photorealism, gratuitous neon and decorative noise.

Design a clear hierarchy for the snake, objectives, hazards, interactive mechanisms and background. Give portal pairs and linked mechanisms recognizable glyphs, shapes or patterns alongside color. Show state changes at normal play scale. Avoid unnecessary labels, permanent connection clutter and effects that hide danger.

Follow the repository’s full-map artwork rule proportionately. Before deriving runtime visuals for new or revised in-map assets, create or update a complete populated board composition at actual gameplay positions, including terrain, surroundings, snake, exit and all relevant objects. A lightweight editable vector composition is appropriate for this style. Preserve source artwork, references and any prompts. Keep affected compositions current with level changes. Use one uniform scale and translation for static art in game and captures. Correct placement in the source. Keep level data authoritative for gameplay. Avoid building a separate art-production system.

### Snake renderer

Start with a procedural geometric snake. Use a smooth continuous silhouette, predictable width, rounded bends, a subtly tapered tail, a simple distinctive head and expressive eyes. Make facing direction unmistakable. Preserve body readability on tight turns, adjacent parallel runs, short lengths and growth. Avoid visible seams, corner pinching, accidental visual bridges between nearby segments and interpolation that cuts through obstacles.

Use lightweight geometry and materials. Keep styling and shape parameters together and expose a narrow renderer interface. Avoid anatomical rigs, directional sprite libraries, complex texture deformation and generated illustration dependencies. The entire snake appearance should be replaceable without changing movement, collision, occupancy or portal rules.

### Motion, sound and haptics

Make feedback a major source of personality. Use a coherent motion language, short durations and restrained effects. Choose the simplest effective treatment for each interaction.

- Food can produce a small expanding ring and a traveling body pulse.
- Portals can draw particles inward, brighten the rim and release energy at the destination.
- A key can send a glint toward its lock.
- Plates can depress and illuminate. Switches can send a short pulse along a connection.
- Doors can retract visibly. Boulders can settle with weight and a small impact.
- Traps should telegraph their phase rhythmically. Patrols should show the next direction.
- Death should identify the collision before a brief dissolution. Victory can send a soft wave across the board.

Include actual original or appropriately licensed sound cues for core actions, mechanism changes, warnings, failure and success. Procedural sound is fine. Keep rapid events comfortable to hear. Include mute or volume controls, reduced motion and optional toggleable haptics on supported devices. Preserve essential information with audio, haptics and decorative effects disabled. Reduced motion should retain clear static states and warnings.

## 7. Build a deliberate campaign

Target **10–12 compact handcrafted levels**. Use this progression as a starting point. Improve the order, names and layouts as playtesting suggests. Teach through layout, feedback and short contextual hints. Introduce an idea safely before combining it with other demands.

| Level | Working title | Design goal |
| --- | --- | --- |
| 01 | Awakening | Learn steering, growth and exit entry |
| 02 | Lock & Key | Plan a route through a key to a locked exit |
| 03 | Elsewhere | Cross a gap using a portal pair |
| 04 | Crossroads | Navigate around a body still in transit |
| 05 | Connection | Read a permanent switch and its door |
| 06 | Hold On | Use body length to hold a plate |
| 07 | Heavy Lifting | Push a boulder onto a plate to free the snake |
| 08 | Borrowed Time | Read a trap and clear it with the tail |
| 09 | Patrol | Predict an enemy’s movement and protect the body |
| 10 | Two Places | Solve the signature growth, portal and plate puzzle |
| 11 | Counterweight | Coordinate boulders, switches and doors |
| 12 | Synapse | Combine familiar mechanics in a memorable final puzzle |

Every required mechanic must matter to a playable solution. Check for trivial bypasses, unclear goals, unavoidable failure, blind timing, accidental dead ends and tedious waiting. Give each level a specific insight. Do not make the finale a checklist of every object.

For every level, save a reproducible winning input replay and run it against the real simulation from a clean start. Use only legal player inputs with normal timings and the real input queue. No teleporting, state injection, invulnerability or head-only routes. Assert the expected win and relevant intermediate interactions. For important teaching puzzles, also test the intended failure or shortcut. A passing replay proves a route exists. Separately play the game to assess clarity, difficulty and enjoyment.

## 8. Make iteration fast

Build a compact development mode using the same runtime and simulation as the player game. Keep it out of the normal player flow.

Provide pause and single-tick stepping, slow motion and accelerated play, quick level switching, input recording and replay, logical occupancy and collision overlays, visible portal path breaks, mechanism links and states, and input queue inspection. Allow development-only changes to starting length and speed with valid spawn checks. Keep modified runs distinct from normal campaign proofs.

A replay should identify the level, relevant initial settings and tick-indexed inputs. Include enough diagnostics to find the first unexpected state or failed interaction. Reuse this format for automated winning routes and reproducing bugs. Keep the tools small and practical.

## 9. Implement in playable milestones

Work through these milestones autonomously in order. Keep a runnable project at each milestone, run focused checks, give a brief progress update and continue. Do not stop after planning or wait for approval between milestones unless genuinely blocked.

| Milestone | Completion condition |
| --- | --- |
| G0 — Foundation | A populated design composition, runnable board, validated level loading, minimal deterministic step loop and test entry point |
| G1 — Movement | A complete playable first level with responsive keyboard and touch, smooth snake, growth, collision, win, loss, restart and basic replay |
| G2 — Traversal | Keys, exits and long-body portal traversal work in playable levels and tests |
| G3 — Mechanisms | Switches, doors, pressure plates and pushable boulders work individually and together |
| G4 — Danger | Patrols and timed traps are predictable, readable and tested against the whole body |
| G5 — Campaign | Complete progression, combined puzzles, winning replays for every level and usable development tools |
| G6 — Polish | Cohesive visuals, VFX, sound, accessibility, viewport checks, performance measurements, local build and documentation |

Integrate feedback, tests and replay support as features arrive. At G1, spend time actually steering, turning, growing and retrying. Resolve obvious input lag, awkward turns, unclear collisions and visual defects before scaling up the campaign. Preserve a fast way to launch this simple movement level for future tuning.

If scope pressure arises, simplify decoration, tooling UI and optional effects first. Preserve the complete gameplay loop, required mechanics, signature puzzle and solvability checks. Report any remaining gaps honestly.

## 10. Verify the delivered game

Add a repeatable, documented command to run the headless rules tests, level validation and all campaign replays. Run it on the final code. Run relevant engine import, startup and local Web export checks. Inspect logs for errors and warnings.

Cover at least the following cases.

- Buffered rapid turns, forbidden reversals, duplicates, focus loss, touch cancellation and restart with pending input.
- Tail-cell entry with and without growth, self-collision, walls and long-body turns.
- Long-body portal transit, blocked destinations, first exit turn, repeated crossings, growth during transit and tail clearance.
- Permanent switch state, plate activation and release, boulder occupancy, blocked pushes, occupied doors and same-tick entry or release.
- Patrol swaps, crossing collisions, tail hits, trap phase boundaries, simultaneous victory and death.
- Clean restart, paused clocks, resume without catch-up, invalid level data and deterministic replay results.
- A successful full-body route for every shipped level and evidence that the signature puzzle needs the intended length and timing.

Exercise the actual player entry point through start, gameplay, pause, loss, retry, win, progression and campaign completion. Test keyboard and touch where feasible. Check wide desktop, tall portrait and landscape layouts. Use a windowless rendered build or browser when available. Inspect representative stills and motion, particularly tight turns, portal crossings, linked mechanisms, danger warnings and reduced motion. Keep a small selection of useful review captures under Golf. Verify that effects do not hide cells, hazards or body occupancy.

Aim for smooth 60 FPS. Measure representative rendered play, including a long snake, portals and overlapping effects. Record platform, build, viewport, duration and frame-time or FPS results. Distinguish headless simulation throughput, desktop rendering, browser emulation and physical-device evidence. Never claim visual quality, touch usability, sustained performance or device compatibility from headless tests alone. If a check is blocked, explain the concrete limitation, run available alternatives and identify what remains unverified.

## 11. Document and hand off

Write concise Golf-local documentation covering how to launch, play, run tests, replay a route, use development controls and build locally. Include implemented rules and tick ordering, a level-authoring example, architecture boundaries, how to add a mechanism, how to restyle the snake or board, relevant lessons from earlier versions, limitations and the most useful next gameplay and visual experiments. Record bug causes and prevention checks as required by the repository.

Keep an exact record of verification commands and results in Golf’s documentation so the final response can stay short.

Make reasonable decisions independently. Ask only when a decision genuinely blocks progress. Do not commit, push, deploy or publish anything. Finish with the quickest way for me to play Golf, what was built, where to find the project and evidence, what passed, any significant decisions you made and what remains unverified.
