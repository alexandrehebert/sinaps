# Foxtrot: project context and audit

> Historical snapshot. See the [stabilization record](stabilization-2026-12-10.md)
> for current ownership, dependency checks and verification limits.

## Evidence and limits

This is an evidence-based audit and implementation brief, not a claim that
every source or binary asset was individually inspected. The initial
[file inventory](evidence/foxtrot-file-inventory.txt) lists 6,351 files under
Foxtrot outside `.godot`, including retained artwork, imports and archives.
The later [catalog](evidence/file-catalog.jsonl) indexes the current snapshot.
Neither is a semantic review of every file. The audit reviewed gameplay,
scenes, the art pipeline, checks, deployment, saved artwork and native route
frames; it did not inspect every artwork revision or observe a human player.
The [review ledger](#review-ledger) distinguishes completed investigation
from remaining individual-file review and external validation. Saved
screenshots are historical captures, not freshly verified live output; the
FPS shown in them is not performance evidence.

Snapshot: commit `d8fecfa3`, with 385 Foxtrot status entries in Git's
directory-collapsed display, or 1,229 with untracked files expanded. The
expanded [baseline status](evidence/foxtrot-baseline-status.txt) and
[post-baseline status](evidence/foxtrot-after-baseline-status.txt) are
preserved alongside this audit.
This dirty working tree is part of the observed state; preserve it and
re-baseline the exact revision and modifications before implementation.
Foxtrot occupies approximately 3.8 GB including a 2.1 GB `.godot` cache;
the art tree is approximately 1.5 GB, game 63 MB, archive 93 MB, and tools
3.3 MB. Inventory counts include `.import`, `.uid`, and generated files.

## Game and constraints

- User art feedback: the vortex, snake, key, food, and animations in general
  are liked. Treat these as strengths to retain, not candidates for wholesale
  replacement. The observation below about contrast at the Vortex Riff ravine
  and gate is an integration concern, not a request to discard that artwork;
  adapt the surroundings and transitions first.
- Foxtrot is the current Godot 4.6 GL Compatibility build. F5 opens Debug;
  Game goes through bandana and level selection. Native player and Web
  exports start at the selector. The supported campaign is First Bites,
  The Key, Portal Crossing, Vortex Riff and Threefold Gate; four other maps
  remain direct-development scenes, not campaign entries. Start with
  [README](../../README.md)
  and [scene flow](../../game/sluice/sluice_scene_flow.gd).
- Grid movement combines continuous visual rails with food/growth, a carried
  key, exits, floor and upright portals, and plate puzzles. First Bites has
  randomized food; Threefold Gate asks the player to cover plates with the
  body. Large maps use camera follow and a minimap. Controls include keyboard
  and touch/mouse. English and French localization files exist.
- The art target references Sea of Stars for pixel rhythm, clusters, lighting,
  and readable fantasy architecture, not for copying assets. Foxtrot uses its
  own palette and designs. Native pitch is 62 pixels per gameplay cell, with
  terrain generally authored in 2-by-2 native-pixel blocks.
- Repository rules require a complete populated composition before deriving
  in-map runtime assets, source and prompt preservation, and uniform scale plus
  translation for static art. Preserve these invariants during any redesign.
  Read [art direction](../../art/ART-DIRECTION.md),
  [full-map skill](../../.agents/skills/foxtrot-full-map-art/SKILL.md),
  and [campaign skill](../../.agents/skills/foxtrot-campaign-design/SKILL.md).
- Release requires 60 FPS and physical-device sign-off, not headless or
  emulated results. Godot commands use the Foxtrot launcher outside a
  restricted sandbox. Rendering must not disturb the user's desktop without
  explicit permission; see [verification](../../VERIFICATION.md).

## Architecture and content flow

1. [project.godot](../../project.godot)
   selects Debug as the editor entry and uses a player feature override.
   [Export presets](../../export_presets.cfg)
   list campaign scenes separately for native, Web and mobile Web.
2. [sluice_board.tscn](../../game/sluice/play/sluice_board.tscn)
   composes the floor, board, snake, effects, vortex screen copies and HUD.
   Per-level scenes extend it with biome, art, metadata and sometimes ASCII
   map rows. [sluice_game.gd](../../game/sluice/play/sluice_game.gd)
   (1,378 lines) coordinates setup, rendering, UI, input, camera, effects,
   objective and frame sampling.
3. [sluice_session.gd](../../game/sluice/play/sluice_session.gd)
   (1,399 lines) stores state and defines built-in level geometry, grid
   behavior, movement rails, portal/door transitions, visual queries, food
   and puzzle logic. Some maps are hard-coded; others provide `map_rows`.
   [session_snake.gd](../../game/sluice/play/session_snake.gd)
   (759 lines) maps session state to mesh, sprite, shadow and shader state.
   [session_body.gd](../../game/sluice/play/session_body.gd)
   and [snake_body_mesh.gd](../../game/sluice/presentation/body/snake_body_mesh.gd)
   sample the continuous body and create geometry.
4. [Forest kit](../../art/source/full-maps/forest-kit-v1/README.md)
   describes a repeated floor, local landmarks and independent scenery.
   [kit.json](../../art/source/full-maps/forest-kit-v1/kit.json)
   records source coordinates, silhouette polygons, pivots and attachments;
   each map has a placement JSON. [prepare_forest_kit.py](../../tools/art_pipeline/prepare_forest_kit.py)
   extracts scenery and crops landmarks, assembles proofs, produces Godot
   scenery scenes and shared textures. Portal Crossing combines its channel
   and repeated floor in [its scene](../../game/sluice/play/sluice_portal_crossing.tscn)
   and [floor shader](../../game/sluice/play/sluice_floor.gdshader).
5. [Full-map index](../../art/source/full-maps/README.md)
   links current compositions, original sources, prompts, legacy trials and
   bake recipes. Different historical and inactive maps have different bake
   and foreground mechanisms; don't assume all share the Forest kit.
6. [verify.py](../../tools/verify.py)
   runs import, portal, campaign, registration, exhaustive current First
   Bites layout routes, forage, frame-budget, steering, bite, personality and
   Debug startup checks plus two rendered regressions where Xvfb is available. The
   [source workflow](../../../../.github/workflows/deploy-pages.yml)
   runs art checks and, for PRs, that verification runner. Other documented
   scripts and live/package checks are not all part of that runner.

[Static dependencies](evidence/foxtrot-static-dependencies.json) record a literal `res://`
reference traversal from Debug and the five player campaign scenes. It finds
317 resources, including 128 text resources (116 game and 12 Debug), and
161 other text resources not reached by those roots. No missing literal
file candidates were found. Seven source files contain dynamic path or
directory references; the traversal does not resolve them, include patterns,
or dynamic loading, so "unreached" is not equivalent to unused or safe to
remove. The complete file inventory remains the source for broader scope.

### Runtime and production responsibility map

| Area | Current ownership and coupling | Characterization or remaining question |
| --- | --- | --- |
| Application and navigation | [Project settings](../../project.godot) choose a threaded Debug startup for F5 and the bandana selector for the player feature. [Scene flow](../../game/sluice/sluice_scene_flow.gd) owns the five active scene paths and development routes; [export presets](../../export_presets.cfg) duplicate the player scene list and use broad resource includes. | Compare selector, progression and each packed preset before changing the registry. Dynamic profile and bite texture paths are outside the literal dependency proof. |
| Input and timing | [Game](../../game/sluice/play/sluice_game.gd#L1031) translates keyboard events; [joystick](../../game/sluice/play/touch_joystick.gd) translates a held pointer; [session](../../game/sluice/play/sluice_session.gd#L414) validates steering, buffering and late wall turns. The game advances a shared session clock and presentation effects. | Steering correction tests exercise the keyboard path. The joystick propagation observation below needs real GUI/touch investigation; scripted direct steering does not validate it. |
| Level and objective state | [Session](../../game/sluice/play/sluice_session.gd#L253) chooses hard-coded intro/vortex boards or parses scene `map_rows`; the same object handles food selection, keys, portals, collisions, plates, door states and rail progress. | Preserve tested routes, timed door transitions, random placement and growth while isolating responsibilities. Existing map validation should reject malformed rows, duplicate markers and missing required anchors before new level data is trusted; those are proposed checks, not demonstrated current defects. |
| Body and depth | [Session snake](../../game/sluice/play/session_snake.gd) adapts the rail to a head, body, shadow and shader masks. [Body sampling](../../game/sluice/play/session_body.gd) adds surface lift, portal pull and per-section visibility; [mesh construction](../../game/sluice/presentation/body/snake_body_mesh.gd) produces the body geometry. | Whole-node sorting does not capture every long-body relationship. Keep proven overlap fixtures and the liked motion while reducing duplicated coordinate contracts incrementally. |
| Floor, portals and effects | [Floor shader](../../game/sluice/play/sluice_floor.gdshader) combines repeatable/painted terrain, exit cues and portal treatment; [pool control](../../game/sluice/play/sluice_portal_pools.gd), [screen warp](../../game/sluice/play/sluice_vortex_warp.gdshader), prop-cover includes and [game](../../game/sluice/play/sluice_game.gd#L921) coordinate visual phases. | The sampler limit, copy rectangle and timing are cross-component contracts. The new route frames capture selected moments only; inspect motion and renderer-specific behavior before replacing masks or warp paths. |
| UI and information | [Minimap](../../game/sluice/play/sluice_minimap.gd) caches walkable spans, draws objective markers, and samples the rail into separate paths across portals. [Playable boundary](../../game/sluice/play/sluice_playable_boundary.gd) traces session walkability. | Both consume gameplay geometry, a useful single-source pattern; test visual clarity, narrow layouts and color-independent interpretation with players. |
| Offline and release | [Web builder](../../tools/build-pages.sh), [shell](../../tools/pages/foxtrot.html), [mobile worker](../../tools/pages/mobile-worker.js) and [CI](../../../../.github/workflows/deploy-pages.yml) own different parts of packaging, startup, caching and validation. | Actual installed PWA upgrades and offline behavior, browser game rendering, packed rendered gameplay and physical-device 60 FPS remain separate evidence gates. |

The [catalog](evidence/file-catalog.jsonl) makes all current non-cache paths,
hashes and selected top-level declarations searchable. It is intentionally not
a call graph or a semantic review; a declaration's inclusion says nothing
about whether it is reachable, correct, unused or safe to remove.

## Audit findings, prioritized

### Decision summary

| Priority | Finding | Action and acceptance |
| --- | --- | --- |
| P0, visual direction | Repeated floor and cutout vegetation meet individually painted channels and gates without a shared transition language. This is visible in the five current map proofs and route frames, not a diagnosis of every reported glitch. | Design the First Bites/Portal Crossing pair as complete populated compositions using a shared Forest grammar; review at native scale and in motion. Keep Charlie, the vortex, key, food and their animation language. |
| P0, source integrity | The former single-map Forest bake could rewrite shared outputs without rebuilding the other maps. The kit now rejects single-map builds and stages all kit layouts; polygon/color extraction, external consumers and separate channel origins remain cross-file contracts. | Keep the all-layout guard and identify dependencies outside the kit. Verify independent anchors, rendered seams and untouched source art, not just bake equality. |
| P1, viewport and surroundings | Uniformly fitted boards can leave extra viewport space around a small map; the user reports that the repeated background can look inconsistent with the map. The tall Portal Crossing capture below shows the river continuing through repeated floor; the extent of the mismatch across devices and the proposed art is not yet verified. | Establish supported viewport and readability targets, then design coherent surroundings and landmark continuations for all visible camera positions. Evaluate a following camera on narrow screens instead of shrinking Charlie solely to fit the whole board; keep the playable layout unchanged and verify navigation and presentation in motion. |
| P1, layering | Sprite order, shader cover, foreground layers, alpha thresholds and portal screen warps all participate in overlaps; a long snake can occupy both sides of an object at once. | Give every piece a pivot and depth ownership, split authored front/back layers where useful, and retain per-section clipping where an overlap fixture demonstrates it is required. |
| P1, change safety | Core session and controller concentrate geometry, transitions and display decisions; scene/export lists and authoring coordinates are repeated. | Characterize current routes, then extract one responsibility at a time around a validated level contract. Test actual packaged resources and preserve Debug and player behavior. |
| P1, delivery | Publishing checks a triggering run but checks out a moving branch; PR and push verification differ. | Bind each release to the checked revision, make required checks explicit and exercise successive-push/failure scenarios before relying on the gate. |
| P1, evidence | Five scripted native wins and selected desktop Web states exist, but motion, human comprehension, real touch and sustained device performance are not established. | Run targeted overlap and motion fixtures and observational playtests; profile actual release candidates before optimizing or approving release. |
| P2, product direction | There are separate visual and accessibility questions around boundaries, objectives, plates, localization, and audio; no current gameplay audio references were found. | Observe players and decide desired audio and accessibility scope separately. Do not silently redesign mechanics or claim an unobserved usability defect. |

This priority describes redesign order, not a claim that a production
failure has been reproduced for every item. The detailed findings below
separate observation from hypothesis and validation still required.

### Implementation decisions and non-goals

The recommended first implementation slice is deliberately smaller than a
rewrite:

1. Make Forest's shared-input dependency set and all-five-map bake explicit.
   Fail or stage outputs before publishing a partial shared rebuild. A change
   to a plant must identify every affected scene, proof and pivot.
2. Characterize source-to-runtime registration, portal transitions and
   overlaps before changing art or masks. Compare the same native-scale
   states, including the long snake on both sides of scenery.
3. Design complete, populated First Bites and Portal Crossing compositions
   together. Share a small Forest vocabulary, but author deliberate ground
   variation, contact shadows and river-bank transitions in context. Test
   composition and readability before implementing a generalized kit.
4. Migrate one pilot path with a side-by-side rollback baseline. Retain
   specialized masks wherever the overlap fixtures prove they are needed.
   Expand to the other three maps only after visual and gameplay acceptance.
5. Extract session and presentation responsibilities one at a time, then
   optimize measured bottlenecks. Bind publishing to the tested revision
   independently of the art migration.

Do not delete historical art, automatically prune assets from the literal
dependency graph, rebuild everything as one giant texture, replace the
liked character/props/animations, assume Y-sorting solves a long body, or
approve a release from desktop screenshots or simulated frame timings.
The detailed stages, gates and affected files are in the
[refactoring plan](refactoring-plan.md).

### P0: art composition and seams

**Observed, qualitative.** The stored First Bites, The Key, Portal Crossing
and Threefold Gate captures share obvious repeated flat floor motifs and
similar, often evenly spaced edge trees. Portal Crossing's river has a
distinct detailed treatment against the repeated ground; its banks meet
separately placed trees and ferns. The transition and repetition can make the
scene read as assembled layers instead of a continuous place. The captures
are useful diagnosis but are not a substitute for review in motion.

**Fresh native starting views.** Seeded, paused captures of the five campaign
scenes confirm repeated ground motifs and repeated tree silhouettes in the
live initial viewport. Portal Crossing's narrow detailed river meets the
repeated ground abruptly. Vortex Riff's initial camera view shows a sharp,
large change in texture and palette at the right ravine edge; the far side is
not visible in that view. These are qualitative visual observations, not
proof that all transition frames or map extents are defective. Captures:
[First Bites](evidence/campaign-baseline-1.png), [The Key](evidence/campaign-baseline-2.png),
[Portal Crossing](evidence/campaign-baseline-3.png), [Vortex Riff](evidence/campaign-baseline-4.png),
and [Threefold Gate](evidence/campaign-baseline-5.png). The native viewport transform
reported 1.0 on both axes for each capture; the first four were 1106×876 and
Threefold Gate was 1138×1010. Spawn-frame FPS counters do not measure gameplay
performance. These views do not prove complete map, animation, route, or
viewport coverage.

Two additional 1× Vortex Riff views were captured with the board manually
panned to the middle and far camera limits, not by playing through the
level: [middle](evidence/vortex-pan-50.png) and [far side](evidence/vortex-pan-100.png). The
ravine's detailed, soft-painted depth contrasts strongly with the flatter
repeated ground on both banks; the far-side rocky gate also ends abruptly
against that ground. These views support the collage concern, but do not
verify portal transit, camera-follow behavior, or a full route.

**Full composition review.** Inspected the five current Forest kit proofs
listed in the [kit index](../../art/source/full-maps/forest-kit-v1/README.md):

- [First Bites](../../art/source/full-maps/forest-kit-v1/first-bites-populated.webp)
  makes the three fruit altars and root gate easy to identify in the still;
  repeated floor patches and a ring of similar tree silhouettes make the
  clearing feel patterned.
- [The Key](../../art/source/full-maps/forest-kit-v1/the-key-populated.webp)
  keeps the key and gate visually distinct, but repeats the same floor and
  tree vocabulary, with little ground transition around the roots.
- [Portal Crossing](../../art/source/full-maps/forest-kit-v1/portal-crossing-populated.webp)
  clearly separates the banks and retains prominent vortex artwork. Its
  detailed continuous riverbank meets the much flatter repeatable clearing;
  integration of the bank and nearby vegetation is the pilot concern.
- [Vortex Riff](../../art/source/full-maps/forest-kit-v1/vortex-riff-populated.webp)
  gives the ravine and far gate distinctive, detailed artwork. Their
  rendering contrasts sharply with the repeated flat floor and small
  repeated trees; preserve the landmarks and vortex while studying transitions.
- [Threefold Gate](../../art/source/full-maps/forest-kit-v1/threefold-gate-populated.webp)
  gives the pressure plates and gate distinct shapes but repeats the same
  floor and border-tree arrangement. Whether the plates' purpose and pressed
  state are sufficiently clear requires playtesting and motion review.

These are subjective observations of stored, populated working proofs, not
new live captures, pixel-exact approval or complete interaction coverage.
The images were viewed as whole compositions, not asserted to be displayed
at 1×. First Bites' fruit positions in the proof are illustrative.

The five generated scenery scenes were also compared structurally with their
placement JSON. They use the same eight named tree, fern, shrub and ground
leaf textures: First Bites has 35 scenery and 3 foreground placements; The
Key 29 and 2; Portal Crossing 23 and 2; Vortex Riff 40 and 3; Threefold
Gate 32 and 3. This makes the common kit and repeated silhouettes concrete;
counts alone cannot measure perceived repetition or prove ecological
placement quality. Generated scene positions and textures are covered by
the bake check, while the separate anchor check compares gameplay positions.

**Mechanism, verified in source.** The floor is made by mirroring a rectangular
sample in both axes; plants are traced from one flattened source and selected
leaf shapes additionally filtered by color thresholds. Channel and gate
landmarks are polygon crops from other paintings and then composited with the
floor and plants. See `floor_tile`, `extract_piece`, and `landmarks` in
[prepare_forest_kit.py](../../tools/art_pipeline/prepare_forest_kit.py#L23).
These choices are deterministic but couple asset correctness to source colors,
traced coordinates, and background pixels. A source recolor or shape change
can cut holes, retain unwanted soil, or make a valid crop look disconnected.
This is a credible regression mechanism, not a demonstrated cause of every
reported glitch. Art approval and source-to-live comparison remain necessary.

**Shared-bake coupling.** Previously, a single-map invocation of
[prepare_forest_kit.py](../../tools/art_pipeline/prepare_forest_kit.py)
would write that map's proof and scene *and* common floor and plant textures,
without regenerating other map proofs and offsets. Consequently, a shared
plant or anchor edit could affect other live maps while leaving their proofs
or pivots stale. The
[map registration check](../../tools/art_pipeline/check_map_registration.py)
rebuilds expected results for all five maps in memory and catches mismatches.
The bake now rejects single-map runs, renders every kit layout before
publication and attempts rollback on publication errors. Focused tests cover
the rejection, conflicts and rollback. This does not discover external
consumers or make a process interruption an atomic multi-file transaction.
The
[kit guide](../../art/source/full-maps/forest-kit-v1/README.md) now records
the rebuild and check; it overwrites generated outputs, so preserve existing
work and inspect changes first. This was a verified dependency risk, not a
claim that a particular reported visual glitch was caused by it.

| Changed input | Directly dependent outputs and verification |
| --- | --- |
| Shared floor sample or source painting | `floor.png`, all populated proofs and, for plant-source edits, the affected shared plant sprites and scene offsets. Rebuild all five and run the map registration check. |
| Plant outline, attachment or pivot in `kit.json` | The shared sprite, any scene placements of it and corresponding populated proofs; attached crown pieces also affect their parent tree. Rebuild all five to cover shared uses. |
| One layout's placements, landmarks or margin | That map's proof, generated scenery scene and landmark crops; compare gameplay anchors and channel shader origin separately. |
| Snake, forage, vortex, gate or plate art used by `compose_populated` | The proofs that include those assets, even when the plant kit itself is unchanged; check the live runtime resource and visual appearance separately. |

**Recommendation.** Establish a deliberately authored Forest visual grammar:
material palette/value ranges, light direction, shapes, ecological distribution,
contact shadows, depth and scale. Produce layered, clean source pieces with
explicit ground contacts and transition pieces, plus authored map landmarks
designed against them. Compose the entire populated map first and inspect it
at 1x; runtime pieces derive from that composition, not the reverse. Avoid
simply replacing the current rectangular repeat with another large flat
texture: test variation, silhouette rhythm, joins and viewport extension.

**Legacy biome gate bake and the no-warp rule.** The non-Forest branch of
[prepare_biome_map_doors.py](../../tools/art_pipeline/prepare_biome_map_doors.py)
uses `fitted_cutout` to independently resize rectangular gate regions, and
`align_footing` independently resizes vertical strips of the terrain.
Those are historical preparation operations, not the uniform-scale
registration required for new or revised static map artwork. The biome
resources remain usable in Debug's Biome Court and several parked scenes,
so do not silently rerun or migrate that bake as if it complied with the
current art rule. For future revisions start from an approved full
composition with the aperture and footing in the correct source positions,
derive layers with a single scale and translation, and compare the
source, runtime gate and contact at 1×. The existing `--check` validates
specified outputs and full-map recomposition; it does not establish that
the historical source-to-output transform preserved proportions.

### P0: ownership of geometry, registration and occlusion

**Observed in code.** Layout information exists in session constants/branches,
scene metadata and rows, map placement JSON and generated scene positions.
Example: Portal Crossing's start, key, exit and portals exist in both
[session](../../game/sluice/play/sluice_session.gd#L253)
and [art layout](../../art/source/full-maps/forest-kit-v1/portal-crossing.json).
Independent edits can drift; exact bake checks are useful but do not alone
prove collision, player readability, or rendered overlap.

The new [Forest registration check](../../tests/check_forest_registration.gd)
compares all five layout files to live scene/session board, spawn, exit,
key and vortex anchors, plus specified initial fruit, plate and painted-gate
positions. First Bites' JSON fruit altars are preview placements, not fixed
runtime anchors. A session-only negative probe changing Portal Crossing's
key from `(11, 3)` to `(10, 3)` made the check fail with the expected mismatch.
The live check also verifies each channel's floor-shader texture; the existing
Python bake check now compares the scene's shader origin with the actual crop
origin, including the bake's normal source-image clipping. A session-only
probe changing the Portal Crossing scene origin by one pixel was rejected.
The same check now compares every one of the 711 board cells and the immediate
outside perimeter against explicit current walkability rows. A session-only
probe changing the expected west bank at three Portal Crossing cells was
rejected. This guards the present footprint, including the ravine, rock and
irregular Threefold boundary, but does not establish portal/door movement
semantics, landmark silhouettes, randomized fruit placements or visual
agreement. Intentional geometry changes require review and a baseline update.

Scenery now includes ordinary foreground sprites, but other interactions
still need per-fragment occlusion: [session_snake.gd](../../game/sluice/play/session_snake.gd#L186)
builds an atlas for key/frame/scenery/portal shapes and
[sluice_prop_cover.gdshaderinc](../../game/sluice/play/sluice_prop_cover.gdshaderinc)
tests alpha against actor ground depth. This exists partly to handle a
continuous long snake whose different sections can lie on different sides
of scenery; ordinary node-level Y-sorting alone cannot necessarily replace it.

Another authoring constraint is implicit: the cover shader declares
`placed_forage[5]`, while
[session_snake.gd](../../game/sluice/play/session_snake.gd#L249)
passes the placement count without a corresponding bound check.
[sluice_game.gd](../../game/sluice/play/sluice_game.gd#L1234) also keys
placed-food sprites by item type rather than cell. Current First Bites uses
three distinct types and Threefold uses single-map fruit; this is a
future-authoring risk, not a reproduced current defect. Validate supported
counts and duplicate types, or redesign the representation, before authoring
maps that rely on more simultaneous placements or repeated item types.

**Recommendation.** Introduce a versioned map definition and validator with
one authoritative grid, anchors, collision, visual placements, pivots and
layer/depth contracts. Generate or validate scene and art inputs from it.
Use explicit background, ground, local elevation, actor-depth and foreground
ownership; split objects into back/front parts where appropriate. Retain
specialized masks only when a tested interaction needs per-section or
effect-specific clipping; make inputs and coordinate conventions explicit.
Prove long-body, portal, door, foliage, pickup and shadow overlaps before
removing existing paths.

### P1: regression strategy favors reproducibility over perceived quality

[check_map_registration.py](../../tools/art_pipeline/check_map_registration.py)
compares generated proofs and runtime layers to deterministic bakes;
[check_first_bites_foliage.gd](../../tests/check_first_bites_foliage.gd)
tests an actual west-fern overlap and wind. These are valuable. They do not
establish that every map, plant, animation phase, viewport, or browser renderer
looks correct; a source and its expected bake can agree while both are wrong.
The existing [verification guide](../../VERIFICATION.md)
already documents several past seam, overdraw and shader-binding regressions.
The broad portal test asserts numerous specific implementation details, making
intentional migrations likely to require careful test updates.

Add deterministic seeds and state fixtures, whole-map and focused native
captures, actor overlap matrices, wide/tall scrolling views and portal/door
transitions. Compare baseline and candidate with image diffs as triage, not
automatic aesthetic approval. Add semantic checks for connectivity, anchors,
clearance and placement; require explicit visual sign-off and documented
intentional differences. Seeded reproducers should cover randomized food.
The existing steering, bite, personality and Debug startup checks now run
through the same CI runner as the campaign checks; previously they had to be
invoked separately. This broadens regression detection without replacing
rendered or package verification.
The [First Bites route check](../../tests/check_first_bites_routes.gd)
enumerates the 240 layouts implied by the current left/middle/right column
and alternating north/south placement ranges and follows one winning route
for each. An intentionally off-board fruit was rejected in a session-only
negative probe. This does not cover every possible player route, prove that
the RNG produces every layout, or validate visuals. Update the enumerated
domain if the sampler's ranges or rules change.

### P1: mixed responsibilities and brittle integration

The session mixes level data, gameplay and drawing-oriented transforms;
the game controller wires many visuals and effects to state in one large
scene lifecycle. That increases the change surface when adding maps or
modifying visuals. Scene flow and three export presets repeat level lists.
This is a maintainability risk, not proof that the current code is broken.
Favor incremental extraction with stable public contracts and behavior
characterization over a wholesale rewrite; separate deterministic gameplay
model, authored level data, presentation adapter, interaction effects, and
application flow. Consolidate campaign/export registry with an explicit
package validation strategy rather than assuming dynamic references export.

### P1: performance needs measurement, not guessed fixes

Long-body sampling grows with length: `session_body.gd` uses at least 96
sections normally or 48 in low-power mode and at least six sections per
cell; `snake_body_mesh.gd` builds arrays and meshes. The minimap samples the
trail on redraw, and floor/outline/portal effects use shaders, texture reads,
CanvasGroups and screen copies. These are profiling candidates, not proven
bottlenecks. The project already bounds vortex copies and defers mesh work
across physics catch-up; preserve these optimizations and the
16-texture-unit Compatibility constraint. Profile CPU/GPU, draw calls,
overdraw, memory, first-use stalls and package/download size by scene,
device, snake length, viewport, effects and build profile before choosing
optimizations. Keep gameplay, visible quality and 60 FPS gates explicit.

More detailed code review: the [session](../../game/sluice/play/sluice_session.gd#L1221)
trims old rail segments behind the tail and discards old portal breaks;
path history therefore has explicit lifecycle management rather than growing
unbounded solely with play time. [Body sampling](../../game/sluice/play/session_body.gd#L31)
does grow with snake length and each sampled surface lift considers all
active altar and plate cells. The [minimap](../../game/sluice/play/sluice_minimap.gd#L29)
caches walkable row spans but resamples the current trail when drawn.
These are measurable scaling characteristics, not measured bottlenecks.
The [frame-budget sampler](../../game/sluice/play/sluice_frame_budget.gd)
requires 30 seconds sampled, 15 seconds of movement, approximately 60 FPS
and no intervals over 18 ms; it reports incomplete rather than passing if
movement is insufficient. None of those code properties substitutes for
profiling the release on physical hardware.

The per-section rail lookup is indexed by station in
[sluice_session.gd](../../game/sluice/play/sluice_session.gd#L1095), rather
than scanning the full rail for every body sample; forage stations use binary
search. Conversely, [snake_body_mesh.gd](../../game/sluice/presentation/body/snake_body_mesh.gd#L145)
constructs new vertex arrays and an `ArrayMesh` for each pose, and
[session_body.gd](../../game/sluice/play/session_body.gd#L43) builds a
separate shadow mesh. The normal game defers pose updates through
[sluice_game.gd](../../game/sluice/play/sluice_game.gd#L911) to coalesce
physics catch-up, so do not equate that work to one rebuild per physics tick.
Profile actual allocations and CPU/GPU time with different trail lengths
before changing the mesh or visual fidelity.

The rail and portal-break lists are trimmed, but the
[forage station history](../../game/sluice/play/sluice_session.gd#L1234)
appends at every pickup and is cleared only on reset. It grows with total
pickups in a long run, even after those stations are behind the tail; the
per-section nearest-station lookup uses binary search. This is a verified
lifetime characteristic, not a measured performance problem. Consider
bounded history only after proving the body-bulge falloff and tail boundary
with growth, portal and long-run fixtures.

The [outline shader](../../game/sluice/presentation/materials/sluice_outline.gdshader)
also has conditional multi-neighbor alpha probes, a larger neighborhood for
thin paint, and portal blur; the [head shader](../../game/sluice/presentation/materials/sluice_head_palette.gdshader)
has a separate neighborhood probe for skin ink. These are fragment-work and
overdraw candidates at large screen sizes, not measured bottlenecks. Profile
the active branches and actual device before changing the liked outlines.

On a loss, [sluice_loss_fade.gd](../../game/sluice/play/sluice_loss_fade.gd#L25)
allocates a four-pixel-grid distance image covering the trail's bounding box
plus 336 pixels of padding, then runs two whole-image sweeps and uploads a
texture. Its work scales with the area of that box, not merely with the
visible snake length. This is a one-off potential hitch, not an observed
performance failure; profile losses on long trails, including Vortex Riff
and separated portal sections, before changing the effect.

### P2: gameplay, accessibility and production questions

The campaign's staged mechanics and documented winning routes are strengths.
The dashed boundary, key/portal discoverability, player recovery, three-plate
feedback, scrolling/minimap interpretation, color reliance, touch reach,
readability in motion, localization fit and first-use instruction merit
observational playtesting; no conclusions about user success can be made from
source alone. Preserve current mechanics and routes initially. Propose level
or gameplay changes separately only when route checks or playtests justify
them, with a reversible experiment and approval.

The current learning sequence, as documented and tested, is:

| Level | Intended interaction | Evidence and design question |
| --- | --- | --- |
| First Bites | Move, eat three randomized fruits, enter the unlocked exit. | [README](../../README.md#current-godot-build), [portal traversal](../../tests/check_portal_traversal.gd) and [layout routes](../../tests/check_first_bites_routes.gd) cover placement and exit behavior. Can a first-time player discover the play boundary and connect food to the gate without external instruction? |
| The Key | Pick up a key and carry it to the exit without food. | The same route check exercises the tutorial and progression. Does the carried-key state and unlocked exit read clearly on both desktop and touch? |
| Portal Crossing | Use the floor vortex to cross a blocked river, retrieve the key and exit. | The route check covers a crossing and progression. Can a new player recognize the vortex as traversable and understand the destination before committing? |
| Vortex Riff | Follow a scrolling route through a vortex to a key and gate. | The route check covers camera, chasm collision and completion. Are the off-screen destination, minimap and one-way crossing comprehensible in motion? |
| Threefold Gate | Grow and occupy three plates simultaneously, then exit. | [Campaign test](../../tests/check_biome_campaign.gd) distinguishes sequential presses from simultaneous occupancy and exercises a winning route. Does the transition from short tutorial snake to spatial body puzzle communicate growth, sustained occupancy and recovery? |

These are hypotheses for observation, not claims that players struggle or
that a mechanically valid route is enjoyable. Test fresh players with no
coaching, record mistaken assumptions and restart points, and compare them
with readable states on narrow and wide displays before proposing changes.

Art history and many preparation scripts are valuable evidence but make
active-versus-legacy ownership hard to navigate. Build a dependency map and
active/archived/generated labels rather than deleting historical sources.
Pin and document the supported toolchain; CI uses Python 3.11 and Pillow.
Local system Python 3.9 cannot execute `zip(..., strict=True)` in the map
check; the checks passed with a session-local Python 3.11.18 environment.
There may be other interpreter requirements to inventory.

## Verification actually performed

- Read-only file inventory and sampled source/scene/docs and saved screenshots.
- Installed Python 3.11.18 and a session-local virtual environment with
  Pillow 13.0.0 and numpy 2.4.6. All three CI source-art checks **passed**.
  The executable is `files/audit-venv311/bin/python` relative to the session
  directory. Invoked with `-B -c` and `runpy` because direct script invocation
  failed to locate the environment's Pillow in this shell:

  ```sh
  python -B -c 'import sys, runpy; sys.path.insert(0,"versions/foxtrot/tools/art_pipeline"); runpy.run_path("versions/foxtrot/tools/art_pipeline/check_map_registration.py",run_name="__main__")'
  python -B -c 'import sys, runpy; sys.path.insert(0,"versions/foxtrot/tools/art_pipeline"); runpy.run_path("versions/foxtrot/tools/art_pipeline/check_sluice_pixel_art.py",run_name="__main__")'
  python -B -c 'import sys, runpy; sys.argv=["prepare_biome_map_doors.py","--check"]; sys.path.insert(0,"versions/foxtrot/tools/art_pipeline"); runpy.run_path("versions/foxtrot/tools/art_pipeline/prepare_biome_map_doors.py",run_name="__main__")'
  ```

  Here `python` denotes the session-local executable above; each check returned
  exit status 0. Registration equality does not establish visual quality.
- No Godot run, live 1x capture, renderer, export, browser flow, device
  profiling, sound audit, user playtest, or complete file-by-file audit was
  performed at the initial audit stage.
- After plan approval, `python3 versions/foxtrot/tools/verify.py
  --headless-only --output <session>/files/headless-baseline` **passed**
  import, portal traversal, campaign and frame-budget classification. The
  separate captured logs contain no matching warning or error diagnostics.
  This is not a render or FPS measurement. Git's expanded Foxtrot status
  was unchanged by this baseline run. At that stage, rendered checks, live
  capture, export, device measurements and comprehensive review were unverified.
- Additional headless checks passed for steering corrections, bite facings,
  snake personalities and Debug startup. The forage-entrance check initially
  failed: its behind-door position was `(32, 0)`, inside Vortex Riff's rock
  footprint, making the food invisible before the draw-order assertion.
  A diagnostic found the equivalent Biome Court position is walkable. The
  test now runs that depth fixture in an isolated Court viewport and checks
  its cells explicitly; it then passed. This is a fixture regression, not
  evidence of an in-game forage-depth defect.
- The runner expected a different success message from the current First Bites
  rendered test, so it would report a passing check as failed. Its marker is
  aligned with the test and the forage check is included in the runner.
  `verify.py --headless-only` passed again, including forage; all six runner
  markers were compared with their test scripts. The two rendered checks
  subsequently passed using the native renderer with explicit permission for
  visible windows. See
  [verification](../../VERIFICATION.md)
  for the recorded prevention steps.
- A desktop Web build exported successfully into the session workspace with
  the documented `build-pages.sh ... --desktop-only`; its PCK was about
  38 MiB. Windowless Chrome rendered the snake and level selectors, but after
  launching First Bites the automated capture remained blank. Chrome logged
  macOS display-link errors; the cause of the blank frame was not established.
  The cause remains unverified, not a confirmed game defect. A later fresh
  direct Web export rendered in the integrated desktop browser: First Bites
  responded to movement and pause, and Portal Crossing showed both mouths
  and the snake during entry and emergence on a 16-texture-unit WebGL 2
  renderer. See the [Web evidence](evidence/README.md) for screenshots,
  setup and limitations. This does not resolve the earlier blank capture,
  establish a 1× Web art comparison, or test the Pages/PWA package.
- The native eight-turn Debug flow initially failed its unchanged-art reload
  pixel comparison. Diagnostic before/after captures showed 111 changed RGB
  pixels in the prop lane; direct PNG reads lacked the `fix_alpha_border`
  processing used by the imported door and key textures. Applying
  `Image.fix_alpha_edges()` to the Debug source reload made all eight turn
  flows and the Debug Game/F1 route pass. The original comparison test
  exercises the fix; import-setting changes still need review. The log from
  the passing run contained no warning, script, shader or error diagnostics.
- After adding the Forest anchor check, `python3 versions/foxtrot/tools/verify.py
  --headless-only --output <session>/files/forest-final-verification`
  passed import and all five scripted checks. The captured logs had no
  matching warnings or errors. That run does not repeat the renderer-dependent
  checks or establish physical-device performance.
- The expanded runner passed its import and nine scripted checks using
  `python3 versions/foxtrot/tools/verify.py --headless-only --output
  versions/foxtrot/docs/audit/evidence/headless-expanded`. The individual
  [logs](evidence/headless-expanded/) contain no matching warning or error
  diagnostics. This run adds the steering, bite, personality and Debug
  startup checks; renderer-dependent and physical-device checks were not run.
- After adding the First Bites route check, the same headless runner passed
  import and ten scripted checks, including all 240 enumerated layouts.
  [Logs](evidence/headless-routes/) contain no matching warning or error
  diagnostics. The deliberate invalid-fruit
  [negative probe](evidence/first-bites-route-negative.log) failed as expected.
- After adding the walkability baseline, the headless runner again passed
  import and all ten scripted checks; the retained
  [logs](evidence/headless-walkability/) contain no matching warning or error
  diagnostics. The altered-baseline
  [negative probe](evidence/forest-walkability-negative.log) failed at the
  expected Portal Crossing cells. This checks topology, not a rendered route.
- The Python source-to-runtime map bake check passed after adding the
  channel-origin comparison. Its intentionally shifted-origin negative probe
  failed as expected without modifying the project scene.
- An isolated Foxtrot Player PCK was exported and tested with the external
  [player-pack check](../../tests/check_player_pack.gd) and an empty project
  root. The [initial check](evidence/player-pack-before.log) failed for three
  maps because it incorrectly required an optional whole-ground texture on
  every map; its old scenery node name also skipped the current Forest
  sprites. The revised check passed for all five maps, validating the shared
  floor, the two channel bindings, and both Forest scenery layers in the
  packed scenes. Session-only negative probes rejected a wrong floor texture
  on all five maps and a wrong channel expectation on the two channel maps.
  The [channel probe](evidence/player-pack-channel-negative.log) intentionally
  failed. This was a smoke-test regression, not evidence that the exported
  ground was broken. Headless checks do not exercise the test's rendered
  input and gameplay portion or verify the Web/mobile PCKs.

The [evidence index](evidence/README.md) lists the retained captures, status
snapshots, inventories and selected verification logs. Logs use repository-relative
launcher paths instead of the original machine-specific absolute paths.

## Additional subsystem observations

- **Dynamic asset and export coupling.** The literal dependency inventory
  undercounts assets expressed as string combinations. Head and bandana
  textures are loaded by facing and personality in
  [sluice_art.gd](../../game/sluice/presentation/sluice_art.gd),
  bite art combines facing, animation cel and profile in
  [sluice_bite_art.gd](../../game/sluice/play/sluice_bite_art.gd),
  and Debug reference paths are composed in
  [sluice_reference_board.gd](../../debug/sluice/sluice_reference_board.gd)
  and [sluice_diagonal_reference.gd](../../debug/sluice/sluice_diagonal_reference.gd).
  [Export presets](../../export_presets.cfg)
  deliberately include broad art and play paths despite exporting selected
  scenes. This is a package-size and completeness trade-off, not proof of
  unused content; do not prune those paths based on the literal graph.
  Verify all personality, bite, carry and Debug-facing paths and actual
  packaged resources before narrowing filters.
- **Runner limits.** The [CI runner](../../tools/verify.py) requires an exit
  status and pass marker for each scripted check and rejects Godot error
  diagnostics, while preserving separate logs. Its error regex does not
  classify warnings as failures, so review warnings explicitly. The current
  runner does not exercise the isolated player-pack check or render the
  whole campaign; a passing run is not package or visual sign-off.
- **Debug and animation architecture.** The
  [Debug controller](../../debug/sluice/sluice_debug.gd) builds its inspector,
  coordinates playback, export and scene changes, while
  [Debug preview](../../debug/sluice/sluice_debug_preview.gd) owns a native
  viewport and source reload. Both use a revision counter to discard
  superseded asynchronous renders. The shared
  [route catalog](../../game/sluice/sluice_turn_routes.gd),
  [playback clock](../../game/sluice/sluice_turn_playback.gd) and
  [wobble sampler](../../game/sluice/presentation/body/snake_wobble.gd)
  give scrubbing and live preview a common basis. Preserve these strengths;
  presentation changes shared with Game still require the rendered eight-turn
  and reload checks. Debug's large controller is an incremental maintenance
  candidate, not an observed player performance bottleneck.
- **Character art is also an input contract.** The liked blink and glance
  effects in [sluice_blink.gd](../../game/sluice/presentation/sluice_blink.gd)
  are generated from hard-coded per-facing eye rectangles and an amber-color
  threshold. Recoloring or moving eyes in a head cel can therefore change
  those generated effects even when the PNG still loads. The
  [personality check](../../tests/check_snake_personalities.gd) checks
  registered cel sizes across profiles and tests closed eyes and relative
  iris areas for the down-facing pose; it does not visually approve every
  blink or glance across every facing. Preserve these animations and add
  representative per-facing, per-profile expression fixtures before
  changing eye art or the generation method. This is a source-confirmed
  coupling, not a reported current animation defect.
- **Current versus retained ambience.** The current
  [First Bites scene](../../game/sluice/play/sluice_first_bites.tscn) uses the
  shared board and the wind-enabled
  [Forest scenery scene](../../game/sluice/art/biomes/forest-kit-v1/first-bites.tscn);
  it does not instantiate the retained
  [First Bites ambience scene](../../game/sluice/play/first_bites_ambience.tscn)
  that contains a moving canopy. That scene is also excluded by the player
  export presets. The prototype plan's claim that current First Bites uses
  moving canopy shade was stale and has been corrected. Confirm a scene's
  actual instances and export filters before using a retained production
  script or artwork as evidence of the current player appearance.
- **Release revision race (source-confirmed, not reproduced in CI).** A
  successful push run of [the source workflow](../../../../.github/workflows/deploy-pages.yml)
  can trigger [the publishing workflow](../../../../.github/workflows/publish-foxtrot-playtest.yml),
  but publishing checks out the moving `codex/foxtrot-full-repo` branch,
  rather than the triggering run's head SHA. A newer push between those
  events can therefore be built and published before that newer revision's
  source checks finish or even if they fail. Moreover, that source workflow
  runs its gameplay job only for pull requests; the publish workflow runs
  its own selected export, frame-budget and Jade checks, not the full
  verification runner. Pin the checkout to the approved triggering revision,
  define the manual-dispatch revision separately, and test rapid successive
  pushes and failed-check cases before treating CI as a revision-bound gate.
- **Source-art CI sparse checkout omits a required input (locally
  reproduced by substituting the missing directory).** The working-tree
  [source workflow](../../../../.github/workflows/deploy-pages.yml) checks
  out `art/source/first-bites-root-door-v2`, but runs
  [prepare_biome_map_doors.py](../../tools/art_pipeline/prepare_biome_map_doors.py)
  with `--check`, which requires files under `first-bites-root-door-v3`.
  Pointing its Forest-door input at a nonexistent directory produces
  `ValueError: Missing Forest gate source forest-edit-reference.png.`
  The local full-tree art check passed because that directory exists locally.
  The workflow is modified and the script and source directories are
  currently untracked, so this describes the **working-tree candidate**, not
  a claimed failure on a committed GitHub run. Include the required v3 source
  in the sparse checkout and proposed commit, then exercise the exact source
  checks from a fresh sparse checkout; do not rely on local full-tree success.
- **Player-pack input coverage has a headless boundary.** The
  [player-pack check](../../tests/check_player_pack.gd) exercises synthetic
  multi-pointer touch, canceled touch, touch-emulated mouse, normal mouse
  dragging and restart only after its `headless` early return. The retained
  headless PCK result checks packaging and scene structure but did not run
  those input or rendered-pixel assertions. The reproduced unhandled-touch
  propagation below is therefore not contradicted by that passing pack smoke;
  GUI-button propagation and actual devices still need dedicated cases.
- The [mobile worker](../../tools/pages/mobile-worker.js)
  caches release-specific resources and falls back to the cached page when
  offline. A desktop browser loaded a manually assembled mobile preset,
  activated its worker and rendered the selector and paused Vortex Riff
  after the local server was stopped; see [evidence](evidence/README.md).
  Installed-device behavior, upgrades and cache eviction remain untested.
- **Startup and localization.** The player selects a snake, then a level;
  confirming Play persists the character ID, while the level index remains
  SceneTree metadata. The selector maintains keyboard focus neighbors and the
  game releases the joystick on focus loss or application pause. Both
  [English](../../localization/en.po) and
  [French](../../localization/fr.po) catalogs contain the same 61 nonempty
  single-line message IDs, with no duplicate IDs in either file. This
  comparison does not prove complete coverage of all dynamically selected
  strings, translated artwork, line wrapping, accessibility or real device
  behavior.
- **Audio and persistence scope.** No audio assets or audio-player references
  were found under the current `game/` tree. Treat music, sound effects and
  nonvisual feedback as a product-design gap to decide, not an existing
  audio system to refactor. The only player preference file found in game
  scripts is [bandana.cfg](../../game/startup/bandana/bandana_choice.gd):
  the confirmed snake choice is saved, load errors or invalid values fall
  back to Gold, and save failure produces a warning. Campaign selection is
  process metadata rather than saved progress. Investigate corrupt or
  unavailable storage and browser persistence with targeted tests if those
  cases become release requirements; do not assume progress is persisted.
- **Web lifecycle.** [The Web shell](../../tools/pages/foxtrot.html)
  checks the release marker before loading, waits for startup, restores
  keyboard focus, and registers the mobile worker after startup. The
  [worker](../../tools/pages/mobile-worker.js) pre-caches its release's
  named files with `addAll` and removes older same-scope caches on activation;
  a failed cache install and an offline/update transition have not been
  exercised. [The builder](../../tools/build-pages.sh) creates a fresh release
  ID and exports desktop and, unless skipped, mobile. The desktop-browser
  offline smoke described above does not establish correct upgrade behavior.
- **Animation clock contract.** Campaign floor-vortex phases and plant wind
  receive a game clock, but upright portal current, portal cover and aura
  shaders and parts of the tiled floor read Godot shader `TIME` directly.
  Those effects can continue while session phase is paused; the current
  [Game step](../../game/sluice/play/sluice_game.gd#L921) explicitly freezes
  floor-crossing currents. This is a source-level consistency risk for the
  upright/Debug paths, not a reproduced visual defect. Decide which animations
  should freeze, then capture matched paused frames and preserve the same
  time source across a portal's paint, cover and floor before changing it.
- **Animation tooling.** The authoring factory and route planner's
  [16 unit tests](evidence/animation-tool-tests.log) pass with Python 3.11
  and Pillow 13. One fixture emits a Pillow `Image.getdata` deprecation
  warning; the source-art CI currently pins Pillow below 14. Budget a
  compatible migration and run the image-comparison fixtures before raising
  that bound. These tests do not establish rendered quality of every pose.
- **Loss costs.** In addition to the loss distance field discussed above,
  [fallen-head fitting](../../game/sluice/play/sluice_fallen_fit.gd) rasterizes
  intersecting body strips and evaluates retreat candidates to reduce
  overlap after a self-collision. This runs for a specific loss presentation,
  not every normal frame. Treat long-body self-collision as a profiling
  scenario, not an observed hitch.
- **Touch input propagation, reproduced but impact unverified.** In
  [touch_joystick.gd](../../game/sluice/play/touch_joystick.gd), the call to
  mark an event handled is after a `return` in the final `else`, so it is
  unreachable. The isolated headless
  [probe](evidence/joystick-propagation.gd) starts the joystick with a
  synthetic screen touch and observes that same event in an
  `_unhandled_input` listener; its [output](evidence/joystick-propagation.log)
  records `joystick_visible=true unhandled_touch_count=1`. The game scripts
  searched currently use `_unhandled_key_input`, not `_unhandled_input`,
  so this does not establish an existing gameplay failure. GUI propagation,
  multiplayer pointers, restart and button behavior also need examination
  before changing event consumption. Add focused tests for accepted and
  ignored pointer events, menu buttons, emulated mouse and restart before
  moving the call; otherwise consuming input could itself regress controls.
- [Bandana choice](../../game/startup/bandana/bandana_choice.gd)
  persists only a confirmed character selection using `user://bandana.cfg`;
  scene-selection metadata is held on the current SceneTree. Validate actual
  persistence behavior on each target before changing this contract.
- [Playable boundary](../../game/sluice/play/sluice_playable_boundary.gd)
  derives an inset dashed outline from session walkability, with an exit
  break. This is a useful candidate for a canonical collision/visual geometry
  contract rather than a second manually maintained outline.
- No audio media files were found in the Foxtrot inventory, and sampled game
  code/scenes contain no `AudioStreamPlayer` or `AudioServer` references.
  The intended audio design and accessibility impact remain open questions,
  not a conclusion that silence is a defect.

## Played-route visual baseline

The [capture script](evidence/capture-played-routes.gd) navigated the native
bandana and level selectors, restarted each map with RNG seed 42, then used
scripted steering and manual game steps to win all five Forest levels. The
[log](evidence/played-routes.log) records the route and state at every frame;
the [32 images](evidence/played-routes/) are still checkpoints rather than
continuous recordings. It used Godot 4.6.3 GL Compatibility on Apple M1 Pro.
The locally saved character selection was not fixed; a future reproduction
can display a different snake even with the same seed. Visible execution was
explicitly requested for this capture.

| Route | Representative frames and observations |
| --- | --- |
| First Bites | [Third pickup](evidence/played-routes/1-food-3.png), [open gate](evidence/played-routes/1-gate.png), [win](evidence/played-routes/1-win.png). Seed 42 placed fruit at `(3,5)`, `(7,2)` and `(9,5)`; the route collected all three. The large open field, repeated ground motifs and border vegetation remain conspicuous around the moving actor. |
| The Key | [Pickup](evidence/played-routes/2-key.png), [unlocking](evidence/played-routes/2-unlocking.png), [win](evidence/played-routes/2-win.png). The key was collected and used at the gate. |
| Portal Crossing | [Approach](evidence/played-routes/3-approach.png), [transit](evidence/played-routes/3-transit.png), [emergence](evidence/played-routes/3-emergence.png), [key](evidence/played-routes/3-key.png), [win](evidence/played-routes/3-win.png). Both mouths, the river and split body are visible in the selected states. The river's more intricate continuous bank still meets the repeating ground abruptly. |
| Vortex Riff | [Approach](evidence/played-routes/4-approach.png), [camera slide](evidence/played-routes/4-transit.png), [emergence](evidence/played-routes/4-emergence.png), [key](evidence/played-routes/4-key.png), [exit](evidence/played-routes/4-exiting.png), [win](evidence/played-routes/4-win.png). Camera positions in the log change along the actual crossing rather than by a manual pan. The highly detailed ravine contrasts with the flatter repeatable banks; preserve the vortex and landmark while improving their interfaces. |
| Threefold Gate | [Two food](evidence/played-routes/5-two-food.png), [three plates occupied](evidence/played-routes/5-plates.png), [gate approach](evidence/played-routes/5-gate.png), [win](evidence/played-routes/5-win.png). The grown body crosses all three plates. In the occupied still the body partially covers their artwork; whether the feedback is legible in motion remains a playtest question. |

Native checkpoint buffers were 1106×876 for the first four levels and
1138×1010 for Threefold Gate, with screen transforms of `(1.0, 1.0)`.
The replay additionally captured Portal Crossing and Vortex Riff on requested
1440×700 and 650×1100 windows after emergence:
[Portal wide](evidence/played-routes/3-viewport-1440x700.png),
[Portal tall](evidence/played-routes/3-viewport-650x1100.png),
[Riff wide](evidence/played-routes/4-viewport-1440x700.png), and
[Riff tall](evidence/played-routes/4-viewport-650x1100.png). The logical
buffers are 1802×876 and 1106×1871 respectively; the transforms are
approximately 0.7991 and 0.5878 per axis, with tiny differences due to
integer sizing. The tall Portal view exposes a long continuation of the
river through repeated floor above and below the playable clearing. These
are viewport-buffer captures, not physical phone screenshots or proof of
touch reach, readability on a device, every transition frame or absence of
occlusion defects. The screenshot FPS numbers reflect capture pauses and
must not be treated as performance measurements.

The replay validates a scripted path and selected rendered states; it does
not demonstrate human input, first-time comprehension, all animation
frames, all randomized layouts in motion or physical-device performance.
The separate desktop Web samples are described in the evidence index.
The source and log also make the sample sequence reproducible,
subject to the saved character selection and renderer differences.

## Audit coverage and outstanding validation

### Verification coverage map

| Boundary | Existing evidence | Important gap |
| --- | --- | --- |
| Startup and selection | Debug startup, all four character profiles and five selected levels; native scripted campaign routes. | Real-user selector comprehension and persistence across browser/device lifecycle. |
| Movement and objectives | Portal, steering and campaign checks; all 240 current First Bites placements have a scripted winning route. | Not all player routes, inputs, frame partitions, long-run states or human mistakes. |
| Artwork registration | Five map anchor/711-cell checks, deterministic bake comparisons, First Bites fern and Jade foreground rendered fixtures, native route stills. | Broad visual seam/overlap matrix, continuous motion, other viewport fits and subjective visual approval. |
| Input and presentation | Keyboard corrections, native scripted flow, desktop Web input; touch propagation diagnostic. | Real multi-touch, GUI and focus transitions; mobile-browser touch and device layout. |
| Package and offline | Headless native player-pack structural smoke, desktop Web export and selected rendered states; mobile-preset desktop browser cached reload. | Native rendered pack, full Pages builder, installed PWA upgrades/eviction and real mobile browser. |
| Performance and tooling | Frame-budget classification tests; source-art checks; 16 animation tooling unit tests. | CPU/GPU/memory baselines under load and physical-device 60 FPS sign-off. |

### Review ledger

| Area | Inspected in this audit | Still required |
| --- | --- | --- |
| Campaign registration | All five Forest layout JSON anchor sets compared against loaded game sessions; full board walkability baseline and outside perimeter checked; crop origins and textures checked for both channels; five proofs and scripted winning routes with rendered checkpoints; wide and tall Portal Crossing and Vortex Riff emergence views. | All transition frames, more overlap combinations and viewports, and systematic comparison of original paintings with derived compositions. |
| Session and motion | Session initialization, reset, steering, advance, rail sampling, collision and step completion; game orchestration, body adapter, minimap, body geometry, route/playback/wobble and effect support; play and presentation shader families reviewed. First Bites' seeded route and eight-restart assertions reviewed. | Exhaustive path-by-path proof, shader interactions in motion, stress behavior and runtime profiling. |
| Asset packaging and authoring | Export presets and dynamic head/bandana, bite, carry-key, defeat and Debug reference path construction reviewed; all five generated Forest scenery scenes compared structurally with their placement data. Forest bake, registration, pixel-art and biome-door checks and their 30-module Python import chain, plus a 10-module character/key/forage art chain, were inspected; the animation planner, factory route adapter and animation test bodies were also reviewed. Isolated headless native PCK, desktop Web and mobile-preset browser offline smokes recorded. | The literal graph and enumerated dynamic families do not prove every constructed path or broad export include. Historical and other retained authoring tools are not all semantically reviewed. Rendered native package, complete Pages builder and installed PWA upgrades remain unverified. |
| Tests and release | The current Godot test bodies and frame helper were individually read, including the complete portal traversal test, player-pack early return, campaign, registration, all First Bites routes, forage, Debug flow, foliage, Jade foreground, steering, bite, personality and frame-budget checks. Both workflow definitions and verification runner were reviewed; touch propagation was reproduced with an isolated probe. Animation tooling's 16 Python unit tests passed. | Reading assertions does not prove all branches, packaged paths or device behavior. The rendered player-pack assertions did not run in the retained headless smoke. Touch/GUI integration, full browser gameplay and real-device release evidence remain open. |
| Historical and binary assets | Full non-`.godot` [file catalog](evidence/file-catalog.jsonl) with directory roles, hashes, declarations and snapshot literal-graph membership; representative sources and captures visually inspected. | The directory roles are not proof of actual runtime reachability; individual visual review of thousands of retained binary images and videos remains incomplete. |

The [file-by-file review ledger](evidence/active-file-review.jsonl) records
229 manually reviewed source/data files, 683 decoded PNGs and two indexed
SVGs, each with a hash. It includes every current `game/` and `debug/` Godot
text resource (145 files), including 17 absent from the initial literal
graph, all 17 Godot test files, selected authoring import chains and explicitly
enumerated dynamic art. The [evidence index](evidence/README.md) defines the
scope and regeneration limits. Manual source review is not exhaustive branch
testing; PNG decoding is not individual visual approval. Some included
resources are optional or retained, not proven campaign dependencies.

Neither the snapshot graph nor the ledger proves all dynamically constructed
paths or the contents reachable through broad export filters. Do not infer
that an unvisited file is inactive or safe to remove. Inspect other retained
authoring tools before changing their subsystem; external validation gates
remain required independently of source review.
