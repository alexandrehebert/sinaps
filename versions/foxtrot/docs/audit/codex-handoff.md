# SINAPS Foxtrot: audit report and refactoring handoff

> Historical snapshot. See the [stabilization record](stabilization-2026-12-10.md)
> for current ownership, dependency checks and verification limits.

**Audience:** a developer or coding agent working with the SINAPS repository.
This document combines the audit, proposed project guidelines, external
research, implementation sequence and acceptance gates. It is a handoff,
not evidence that the refactor has already been implemented.

**Read alongside:** [Foxtrot instructions](../../AGENTS.md),
[project README](../../README.md), [verification guide](../../VERIFICATION.md),
[art direction](../../art/ART-DIRECTION.md), the detailed
[context and audit](context-audit.md), [refactoring plan](refactoring-plan.md)
and [evidence index](evidence/README.md). If this document is shared without
the repository, the linked evidence and code must also be made available.
Treat current repository instructions and the user's later decisions as
authoritative; recheck the working tree before changing anything.

## 1. Executive brief

Foxtrot is a Godot 4.6, 2D pixel-art snake game. The five active Forest
levels combine continuous snake movement with fruit, keys, gates, portals
and plates. The main concern is not that every individual asset is poor:
the vortex, snake, key, food and animations are explicitly liked. The
problem is that scenery, repeated ground and map-specific features often
read as separately assembled pieces, and small art changes can cause
regressions elsewhere.

**Recommended direction:** preserve the game's identity and behavior;
design a cohesive Forest visual language and complete populated maps first;
derive clean, registered runtime layers; and make dependencies and
verification explicit. Prove the approach on **First Bites and Portal
Crossing together**, then expand to the other Forest levels only after
visual and gameplay acceptance. Incrementally simplify gameplay/presentation
coupling and optimize only measured bottlenecks.

**This is not a request for a rewrite, procedural map generator, forced
TileMap migration, wholesale mask removal or replacement of liked art.**
Sea of Stars is an inspiration for visual coherence, pixel rhythm, light
and readability, not a source of assets or designs to copy.

## 2. Current state and audit confidence

### What exists

- F5 opens Debug; **Game** opens character and level selection. Native player
  and Web exports begin at the selector.
- Active campaign: First Bites, The Key, Portal Crossing, Vortex Riff and
  Threefold Gate. Other development scenes are retained but are not current
  campaign entries.
- Gameplay cells are **62 × 62 native pixels**. The snake follows continuous
  rails through grid-based maps; long bodies can overlap several depths and
  split across portals. Maps use camera follow, boundaries and a minimap.
- Forest currently combines repeated floor, generated plant sprites and
  scenes, and separately registered painted landmarks. Shared texture
  generation and per-map placements are coupled.
- The [file ledger](evidence/active-file-review.jsonl) records 229 reviewed
  source/data files, including all 145 `game/` and `debug/` Godot text
  resources and 17 Godot test files, plus selected tool chains. It also
  records 683 decoded PNGs and two indexed SVGs. Decoding is **not**
  individual visual approval; included resources are not all proven active.
- Existing evidence includes five scripted native wins with still frames,
  all 240 currently enumerated First Bites food layouts with a winning
  route, Forest walkability and anchor checks, selected desktop Web states
  and one desktop-browser cached reload of a mobile preset.

### What remains uncertain

Still frames and automated routes do not establish continuous-motion quality,
first-time player understanding, all input cases or physical-device
performance. The literal dependency graph and explicitly enumerated dynamic
families do not prove complete export or dynamic reachability. Native
rendered player-pack behavior, actual mobile touch, installed-PWA upgrades
and cache eviction are not fully verified. Historic and retained artwork and
tools are indexed, not all individually reviewed. Never infer that an
unreached asset is safe to delete.

The audit observed a dirty working tree at snapshot `d8fecfa3`; this is not
a clean baseline or necessarily today's exact state. Preserve existing
uncommitted and untracked work, source paintings, references and prompts.

## 3. Prioritized findings

| Priority | Finding and confidence | Consequence | Direction |
| --- | --- | --- | --- |
| P0 | **Collage-like Forest:** visible repeated floor and tree silhouettes; the detailed Portal Crossing river and Vortex Riff ravine meet flatter ground abruptly in saved views. This is a qualitative observation, not a diagnosis of every glitch. | Shared pieces and landmarks do not always read as one place. | Design materials, ground, roots, banks and landmarks together in populated compositions, with a coherent biome grammar and local variation. |
| P0 | **Shared bake hazard:** the former single-map Forest bake rewrote shared floor/plant outputs without rebuilding every dependent map. The kit bake now rejects single-map runs and stages all kit layouts; it does not discover consumers outside the kit. | A local plant edit could silently change another scene or invalidate its placement/proof. | Keep the all-layout guard, track external dependencies and verify every affected map. |
| P1 | **Fragile extraction and registration:** plant polygons/color thresholds, separate channel crops and origins, shared textures and per-map positions form implicit contracts. | Changes in source color, silhouette or crop can create cutouts, halos, seams or alignment drift. | Author clean source layers and explicit anchors; validate geometry and affected compositions. Do not equate bake equality with visual quality. |
| P1 | **Layering is multi-part:** foreground sprites, masks, shaders, portal effects and a continuous body interact. | One foreground node or one Y-sort pivot cannot represent a body on both sides of scenery at once. | Separate meaningful front/back layers and depth ownership; retain narrow, tested clipping wherever fixtures demonstrate it is needed. |
| P1 | **Coupled responsibilities:** session and game controller mix level data, state, transitions, presentation and orchestration; level lists recur in scene flow and export settings. | A small change has a large regression surface and packaging can diverge. | Characterize behavior, then extract small boundaries and validate real exports; avoid a big-bang rewrite. |
| P1 | **Release integrity:** the audit found a moving checkout ref, a PR-only gameplay job and a missing v3 door input in the sparse checkout. | The previous workflows could publish an unchecked revision or fail despite the full local tree passing. | The updated workflows include the v3 source, check both required job results for the triggering SHA, and deploy only if that SHA is still the release branch tip. Verify the rollout on GitHub. |
| P1 | **Coverage gaps:** the player-pack smoke's headless early return skips synthetic input and rendered-pixel assertions. Joystick propagation was reproduced in isolation, but a real gameplay symptom was not established. | Passing headless tests do not establish touch or rendered package correctness. | Test GUI, multi-pointer, mouse emulation, restart and actual devices before changing or signing off input. |
| P2 | **Performance is unmeasured:** mesh construction, body sampling, shaders, screen copies and long-run forage history are candidates, not proven bottlenecks. Forage stations grow until reset; rail history itself is trimmed. | Optimizing by intuition could damage quality without solving the actual limit. | Profile representative CPU/GPU/memory, first use and long runs on supported devices before optimizing. |
| P2 | **Player experience questions:** boundary readability, objectives, plates, accessibility, localization and audio need observation and product decisions. No current gameplay audio references were found. | Automated wins do not prove comprehension or enjoyment. | Observe players and propose changes separately; do not silently redesign mechanics. |

Details, source citations and evidence are in the [full audit](context-audit.md).

## 4. Target project guidelines

### Non-negotiable invariants

1. **Keep the liked assets and motion.** Use the current vortex, snake,
   key, food and animation style as visual and behavioral references.
   Improve surroundings and interfaces before proposing changes to them.
2. **Full populated composition first.** For every new or revised in-map
   asset, work from a complete map showing playable terrain, surroundings,
   exit and relevant portals, pickups and props at their gameplay positions.
   Update the affected current composition and art index, then derive
   runtime layers. Preserve original sources, references and prompts.
   Follow the [full-map art skill](../../.agents/skills/foxtrot-full-map-art/SKILL.md).
3. **No static-art distortion.** Register source to board with one uniform
   scale and translation; do not stretch, independently scale axes, shear,
   mesh-warp or corner-pin static map art. Correct bad placement in the
   source. Animated deformation is a separate, existing behavior.
4. **Preserve gameplay first.** Keep current routes, objectives, controls,
   timing, growth, portals, minimap, pause and restart unless the user approves
   a specific change. The user accepts camera following on narrow screens
   instead of shrinking Charlie to fit the whole board; treat that as an
   intentional presentation change to design and verify, not a change to
   walkability or a blanket approval of other camera changes.
5. **Protect the user's work.** Do not delete history, overwrite originals,
   reset unrelated changes, commit, push or deploy without a request.
6. **Keep work version-local.** Foxtrot code, tools, artwork and docs belong
   under Foxtrot; do not apply Epsilon-specific delivery workflows to it.

### Design a biome, not a collection of cutouts

Define a small Forest **visual grammar** shared by both pilot maps:

- **Material and light:** shared palette families, value hierarchy, light
  direction, texture density, pixel clusters and consistent ink. Keep
  walkable ground quieter than the snake, pickups and mechanisms.
- **Natural organization:** deliberate clearings, varied tree silhouettes,
  understory clusters and negative space; avoid identical trees evenly
  ringed around each board. Vary placement for a plausible reason rather
  than uniformly random scatter.
- **Ground contact:** show roots entering soil, moss or debris around the
  base, and consistent contact shadows. Do not hide misalignment with a
  generic dark halo. Review against the underlying terrain.
- **Terrain transitions:** author the entire river/bank meeting, including
  the bank edge, shore material, vegetation distribution and lighting on
  both sides. Treat ravines, gate thresholds and clearings similarly. Avoid
  hard rectangular crop boundaries or a detailed landmark pasted on a
  repeating floor.
- **Viewport surroundings:** design the landscape and landmark continuations
  beyond the playable area for supported portrait and landscape camera views,
  including camera movement and limits. Match any extension to the populated
  composition; do not stretch it or turn outside scenery into walkable area.
  Establish supported dimensions and readability targets, and verify on real
  devices where available. Following Charlie on narrow screens is acceptable;
  document any unverified sizes, transitions or devices.
- **Local character within a shared family:** First Bites is a readable
  clearing; Portal Crossing must also convey separation and traversal.
  Their shared materials and plants should clearly belong to the same
  Forest without making both compositions identical.
- **Gameplay readability:** communicate walkable edges, landmarks,
  entrances, targets and collision clearance through composition as well as
  cues. Check alongside Charlie, food, key, vortexes and door states at 1×.

Work in macro/mid/micro passes: establish playable shape and major masses;
resolve edges, plants and material transitions; then add restrained detail.
Compare both maps side by side at the same scale, then at the real viewport
and while moving. Mechanical seam checks support, but cannot replace, an
artist/user judgment that the result feels cohesive.

### Authoring and runtime contracts

- Keep a **single authoritative** representation for each gameplay layout
  and its visual anchors; validate dimensions, walkability, required
  markers, pivots, placements and output paths. Choose between existing
  JSON, Godot resources or another form only after testing the simplest
  option against authoring, validation, packaging and migration needs.
- Record each revised asset's source, map/biome membership, native size,
  pivot/contact point, depth role, inputs, generated outputs and affected
  maps. Keep the source composition and runtime registration comparable.
- Separate logical board geometry from visual representation. Presentation
  may consume model state but must not become a second source of collision
  or progression truth.
- Prefer authored opaque/alpha layers and explicit back/actor/front ownership
  over extracting plants from flattened images by color. Treat the first
  implementation's format as a pilot, not a mandate to replace all
  existing assets at once.
- Use Y-sorting only where a single pivot is valid. For long-body overlap,
  portal transit, doorway entry and other proven exceptions, keep
  per-section or effect clipping with explicit coordinate contracts and
  regression fixtures. Never remove a mask merely to meet an aesthetic rule.
- Stage dependent bakes and validate before replacing outputs. A shared
  plant, palette, floor or placement change must identify **all** affected
  maps and rebuild/check them together, or fail clearly without publishing
  an incomplete set. Source-to-bake determinism is necessary, not sufficient.
- Preserve native pixel pitch, nearest sampling and aspect ratio. Provide
  enough surrounding artwork or framing for wide/tall viewports rather than
  stretching. Compare the source and runtime at 1×.

### Engineering practices

- Introduce changes behind an isolated comparison/rollback path. Extract
  level specifications, deterministic session state, motion/objectives and
  presentation adapters incrementally, with behavior tests before and after.
- Keep compatibility-renderer sampler limits and the existing bounded
  vortex screen-copy and coalesced pose-update behavior unless a tested
  replacement preserves them.
- Make builds repeatable, report missing input and validation failures
  explicitly, and record generated outputs and tool requirements. Treat
  generated artifacts as outputs, not as independent truth.
- For each bug fixed, document its cause and the rule or verification step
  that prevents recurrence. Do not claim a suspected issue is reproduced
  until the evidence shows it.
- Profile representative scenes, devices, long bodies, portal effects and
  long-run pickup history before optimizing. Measure visual and gameplay
  impact after any performance change.

## 5. External research and what to apply

Research accessed 2026-12-07. The recommendations below are **our
application to Foxtrot**, not claims that the sources prescribe Foxtrot's
architecture. Do not copy their artwork; verify licensing before using any
external assets.

| Source | Relevant observation | Foxtrot application and limits |
| --- | --- | --- |
| [Raymond Schlitter, Pixelblog 65: Gameboy Color Adventure](https://www.slynyrd.com/blog/2026/11/27/pixelblog-65-gameboy-color-adventure) | A small environmental tile vocabulary still requires intentional level layouts to avoid repetition; the article also illustrates whole trees and separate building-depth layers. | Use shared plant/material vocabulary but compose the two maps deliberately. Split environmental depth where useful. Do not import Game Boy palette or tile-size constraints into Foxtrot. |
| [Boris the Brave, Tileset Roundup](https://www.boristhebrave.com/2013/07/14/tileset-roundup/) | Compares corner- and neighbor-based transition systems; a small transition set can visibly repeat, and more variants cost art effort. | Prototype authored transition families for soil, shore and bank edges where they help. Do not assume autotiling alone creates natural-looking banks, and do not replace the required full-map composition with an algorithm. |
| [Godot 4.6: Using TileMaps](https://docs.godotengine.org/en/4.6/tutorials/2d/using_tilemaps.html) | External reusable TileSets and multiple TileMapLayer nodes can organize shared assets and foreground/background; sorting and rendering settings have trade-offs. | Evaluate TileMapLayer for repeated ground or authored transitions as a **spike**, alongside current scenes and painted layers. It is not mandatory and does not solve a continuous snake's multiple simultaneous depths. |
| [Godot 4.6: Using TileSets](https://docs.godotengine.org/en/4.6/tutorials/2d/using_tilesets.html) | Atlases and alternative tiles support reuse; individually instanced scene tiles have greater overhead; texture padding can prevent filtering bleed. | Compare atlas, layered scene and unique painting on the actual pilot. Inspect sampling and seams, but measure before claiming a performance advantage. |
| [Godot 4.6: General optimization](https://docs.godotengine.org/en/4.6/tutorials/performance/general_optimization.html) | Continuous low frame rate, spikes and loading stalls are different problems; profile and compare devices. | Measure actual Foxtrot bottlenecks and frame pacing, including phones, before changing shaders, meshes or detail. |
| [Godot 4.6: Importing images](https://docs.godotengine.org/en/4.6/tutorials/assets_pipeline/importing_images.html) | Imported texture settings and image formats affect the runtime resource. | Keep normal imports and Debug reload behavior consistent; explicitly test alpha edges and sampling rather than assuming raw source pixels equal imported texture pixels. |

### Alternatives to compare in the pilot

| Approach | Strength | Risk / decision gate |
| --- | --- | --- |
| Shared atlas/TileMapLayer for regular terrain, authored layers for landmarks and depth | Reuse, editable transitions, natural Godot layer separation. | Can look tiled or constrain organic edges; test authoring ergonomics, seams, 1× appearance, packaging and performance. |
| Shared sprites over a registered map-specific ground painting | Flexible composition and unique landmarks, can reuse existing scene patterns. | Repeating floor and floating cutouts can recreate the present problem; require authored contact/transition art and shared rebuild checks. |
| Larger map-specific ground and depth layers derived from a complete composition | Maximum control over local continuity and focal points. | Weak reuse, larger memory/texture footprint and still needs dynamic object depth; measure and preserve editable sources. |

Prefer the simplest **hybrid supported by the paired pilot**. A style guide,
sprites or an autotiler alone cannot guarantee a cohesive composition.

## 6. Implementation sequence

These are ordered risk-reduction steps, not a requirement to finish every
release or device task before starting:

1. **Re-baseline and characterize the affected paths.** Inspect the current
   worktree, existing compositions and live reference; retain a rollback
   baseline. Run relevant route, anchor and rendered checks. Add only the
   missing focused fixtures needed by the first change.
2. **Make shared Forest dependencies safe.** Keep the existing all-layout
   kit guard and its negative tests; enumerate consumers outside the kit
   and demonstrate that a shared plant change rebuilds or validates every
   affected map. Include negative cases for any additional dependency rules.
   Verify the CI sparse-checkout and revision-binding fixes on GitHub using
   the [Pages verification steps](../../VERIFICATION.md#pick-checks-for-the-change).
3. **Spike the map/depth contract.** Validate anchors, collision, layer
   ownership, source-to-runtime registration and pack inclusion using a
   minimal existing representation before introducing new abstractions.
4. **Design the two full populated compositions together.** Establish the
   biome grammar and river/bank interfaces, preserving gameplay anchors and
   the liked existing assets. Record 1× comparisons and request visual
   approval before deriving or migrating the new runtime art.
5. **Implement and prove a reversible pilot.** Introduce clean authored
   layers, pivots and transitions; compare the old and new paths. Exercise
   long-body overlaps, portal entry/emergence through tail clearance,
   shadows, pickups, doors, pause/restart and multiple viewport shapes.
6. **Expand to the other three Forest maps only after acceptance.** Author
   each complete populated composition and rebuild affected shared outputs.
   Preserve Vortex Riff's liked vortex and landmark artwork; integrate its
   surroundings instead of replacing it by default. Leave inactive maps and
   retained non-Forest art alone unless affected or explicitly requested.
7. **Extract responsibilities and profile.** Make small behavior-preserving
   gameplay/presentation changes with tests; optimize measured causes only.
8. **Playtest and release validation.** Gather human feedback on navigation,
   readability and controls. Verify relevant exported paths and device
   behavior. For release, follow Foxtrot's physical-device 60 FPS and visual
   QA sign-off; emulation, headless tests and paused screenshots cannot
   establish it.

## 7. Acceptance matrix

| Gate | Evidence expected |
| --- | --- |
| Visual coherence | Both pilot compositions reviewed side by side at 1× and in motion, with clear ground-to-river, roots, props and exits; no obvious cutout halos, repeated bands, floating contacts or seams. Human/user approval is required. |
| Fidelity | Existing vortex, snake, key, food and animations remain recognizable and behave as before; compare affected states beside the new environment. |
| Registration | Uniform source-to-runtime scale, anchors and collision footprint match; no gaps or distortion in wide/tall views. |
| Depth and motion | Fixtures cover snake on both sides of a plant, foreground/background traversal, pickup and shadow interactions, doors and complete portal transit. Retained clipping has a justified case. |
| Regression safety | A shared-plant edit updates all affected maps or fails without incomplete outputs. Focused negative cases catch stale/missing dependencies and incorrect anchors. Existing route and objective checks still pass. |
| Packaging | Affected Debug and exported player paths work, including dynamic resources; headless-only pack checks do not count as rendered/input verification. |
| Performance | Compare representative CPU/GPU, memory and frame times before/after changes. Physical-device release sign-off is separate from permission to begin work. |
| Documentation | Update affected composition, art index, source-to-output mapping, verification evidence and bug-prevention lessons. State unrun or unavailable checks explicitly. |

Relevant commands and renderer restrictions are defined in the
[verification guide](../../VERIFICATION.md). Use the documented Foxtrot
launcher for Godot, outside the restricted sandbox; inspect its log after
each run. Keep agent-initiated Godot runs headless unless a visible window is
explicitly authorized; use a windowless renderer for rendered checks where
available. Run the smallest relevant tests, then broaden when needed.

## 8. Suggested prompt to give Codex

> Work on SINAPS **Foxtrot** in the existing repository. Read
> `versions/foxtrot/AGENTS.md`,
> `versions/foxtrot/docs/audit/codex-handoff.md`, the detailed audit,
> refactoring plan, art direction and verification guide. Inspect the
> current dirty worktree and preserve all unrelated work and historical art.
> Start the phased refactor with the Forest dependency safety and paired
> First Bites/Portal Crossing pilot; do not rewrite the game or redesign
> gameplay. Preserve the existing vortex, snake, key, food and animations.
> Design complete populated map compositions before deriving runtime
> assets; use uniform static-art scaling, explicit depth/anchor contracts,
> and retain narrowly justified clipping for the continuous snake. Build
> focused regression checks and show evidence. Ask for visual approval before
> migrating the pilot to the default path. Treat device performance, human
> playtesting and installed-PWA validation as release gates, not blockers to
> beginning. Report what is verified and what remains open; do not commit,
> push or deploy unless asked.

If Codex cannot access the repository, provide this handoff **and** the
linked audit, plan, artwork, source code and evidence. This report alone is
not enough to reconstruct or safely refactor the project.
