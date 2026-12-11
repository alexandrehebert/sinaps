# Foxtrot audit and refactoring plan

## Problem and approach

Foxtrot's Forest maps can read as collages and art changes can cause
regressions. The audit identifies coupling between flattened source
paintings, color-based plant extraction, independently cropped landmarks,
repeated ground, duplicated registration data, and complex depth handling.
The [context and audit](context-audit.md) and [file inventory](evidence/foxtrot-file-inventory.txt)
are stored alongside this roadmap. Its review ledger identifies files and
validation that have not yet been individually reviewed.

Adopt a cohesive, composable biome workflow and explicit map/depth contracts,
validated first on First Bites and Portal Crossing. Keep existing gameplay
mechanics and routes initially; offer separate, evidence-based gameplay
redesign proposals. Prefer authored layers and depth sorting over masks, but
retain narrow, tested clipping for interactions where whole-node sorting
cannot correctly represent the continuous snake. Preserve the full-populated-
composition-first rule, source history, pixel scale, proportions and current
working-tree changes. The user likes the existing vortex, snake, key and food
artwork and the animations in general: preserve them as visual references and
working assets. Resolve any terrain/landmark mismatch primarily at the
interfaces and surrounding environment; do not infer that the user wants the
vortex or Vortex Riff landmark art replaced.

For narrow screens, the user accepts a camera following Charlie rather than
shrinking him just to show the entire map. Keep his proportions and the
gameplay layout intact; define and validate the supported viewport range and
readability target before selecting a camera/scale policy. A camera change is
an intentional presentation change, not evidence that the current fitting or
the proposed artwork already satisfies this requirement.

## Todos

1. **Complete audit and establish baseline.** Classify the entire Foxtrot
   inventory into active, generated, historical and unreferenced candidates;
   trace active resource dependencies and inspect all active code, scenes,
   shaders, data, tests and current map compositions. Audit debug, startup,
   PWA/export, localization, controls, audio, saves and CI. Index historical
   assets and prompts without deleting them; transparently mark any binary
   artwork not individually inspected. Update the context document with
   citations, observed/hypothesized/unverified status, reproducible cases,
   severity, and a coverage ledger. Snapshot exact dirty state and evidence
   without overwriting user work. Python 3.11.18 is installed in the session
   and all three CI source-art checks passed; rerun them as needed against
   subsequent revisions. Run applicable Godot headless checks and read each
   log. Capture current live 1x views using a windowless renderer or the
   visible window explicitly authorized by the user.
2. **Characterize behavior and test gaps.** Preserve winning routes, seeds,
   spawn/objective rules, pause/restart, portals, camera, minimap, collision,
   exit and export behavior. Establish desktop and narrow-phone dimensions,
   wide/tall viewports and representative actor, pickup, shadow and moving
   effect interactions. Add deterministic fixtures and targeted visual
   regression captures with explicit intentional-change review; verify both
   F5 Game and player export for shared paths. Record render and performance
   baseline before architecture or art changes. Close the documented
   publishing checkout race and prove release checks bind to the exact
   candidate revision; separately account for the PR-only gameplay job.
   Include the Forest v3 door inputs required by the art check in the source
   workflow's sparse checkout and verify it from a fresh checkout.
3. **Specify map and biome contracts.** Define one authoritative,
   versioned gameplay layout/anchor and visual-placement representation,
   validation, native pixel coordinate rules, collision/clearance, layer
   ownership, depth pivots, static and animated assets, and generated outputs.
   Choose Godot resources versus existing JSON only after a spike that
   demonstrates authoring, validation, packaging, versioning and migration.
   Avoid a new abstraction if validation of an existing source is sufficient.
   Define an asset dependency graph and rebuild affected maps predictably.
4. **Build the Forest visual grammar and paired pilot.** Establish original,
   cohesive materials, lighting, silhouette, pixel clusters, ecological
   distribution, density and contrast beside Charlie and mechanisms. Author
   clean layered terrain, ground transitions, tree/plant variations with
   explicit pivots and contact treatment, plus river/bank landmark interfaces.
   Compose complete populated First Bites and Portal Crossing maps at actual
   gameplay anchors before producing runtime layers; retain sources/prompts
   and do not warp static artwork. Use both maps on the same native-scale
   board to prove reuse without visible repetition or pasted-on landmarks.
   Review at 1x and in motion, all supported viewport fits, and with an
   artist/user approval gate before migration.
   Before treating the design as production-ready, preserve the complete
   populated sources and prototype a representative clean ground, reusable
   depth-layered plant or tree, and landmark transition in both map contexts.
   Record source-to-layer ownership, pivots, dependencies, extraction or
   repainting work and unverified motion; compare the result beside the
   rendered snake without forcing the final design into tiles or collage.
   Design the surrounding landscape and continuation of the river and other
   landmarks for the whole camera-visible area, including wide and tall
   views. Evaluate and document a camera-follow and uniform-scale policy for
   narrow screens against readable Charlie size, viewable route and objectives.
   Set supported viewport/device and readability targets from evidence and
   user review; don't assume a fixed physical size across devices. Keep extra
   scenery non-playable and avoid mismatched floor extensions or artwork warps.
   Capture camera movement and limits, including portals, exits, resize and
   minimap navigation; mark device and motion checks not performed as open.
5. **Replace fragile integration incrementally.** Implement the pilot behind
   an isolated selectable path so the existing scenes remain a comparison
   and rollback baseline. Introduce explicit background/ground, actor-depth
   and foreground layers and split relevant objects by depth. Evaluate
   whole-sprite sorting against a snake crossing both sides of scenery and
   use per-section/effect clipping only where demonstrated necessary. Test
   every interaction before removing any old masks. Replace color-threshold
   extraction for revised assets with authored clean alpha/layers; validate
   silhouettes, pivots, adjacency, animation root stability, map extents and
   source-to-runtime registration. Avoid changing unrelated archive scenes.
6. **Expand only after pilot acceptance.** Migrate The Key, Vortex Riff and
   Threefold Gate with the shared kit plus their own approved populated
   compositions; keep their existing routes and objectives. Review inactive
   maps separately and migrate only when their campaign or shared dependency
   makes it necessary. The retained non-Forest gate bake independently scales
   gate regions and terrain strips; do not reuse it for revised static art
   without replacing that transform with compliant source registration.
   Maintain original assets, old runtime path until each
   map passes, and update indices and bug-prevention documentation.
7. **Separate gameplay from presentation.** After characterization, extract
   level specification, deterministic session state, movement/portal and
   objective transitions, and presentation adapters in small compatible
   steps; keep movement timing, topology, turns, growth and route outcomes
   identical. Consolidate campaign/export duplication only with explicit
   packed-resource tests. Preserve the blink and glance appearance; if
   changing head artwork or expression generation, characterize the
   per-facing eye bounds and color-dependent extraction across profiles.
   Change tests that assert old internals into
   behavioral contracts where possible, retaining specific invariants.
8. **Profile and optimize measured bottlenecks.** Measure per-scene CPU,
   GPU, memory, draw calls, overdraw, first-use, long snake, portal effects,
   camera slide and mobile viewports. Include long-run forage-station history
   and conditional outline/head shader probes. Compare normal/low-power profiles;
   optimize the identified causes, not speculative hotspots. Preserve
   Compatibility renderer sampler limits and existing clipping/batching
   optimizations. On exact release candidates, use documented 30-second
   cadence checks, all five levels, both orientations and the oldest
   supported physical phones and low-power computer; require the documented
   visual QA sign-off.
9. **Playtest and close out.** Observe new players' route inference, boundary,
   objectives, feedback, controls, recovery, readability, color/accessibility
   and localization. Record findings separately from confirmed defects and
   propose gameplay or level changes for approval with greybox routes and
   mistake/recovery tests. Update version docs, art index, source-to-output
   records and regression lessons. Verify final cleanly reproducible bakes,
   visual evidence, campaign and exports, and explicitly report missing
   renderer/device checks.

## Current progress

See the [stabilization record](stabilization-2026-12-10.md) for the latest
dependency, parity and rendering checks. Earlier verification sections below
describe their respective candidates. The scoped checklist does not grant
release approval or close the broader visual roadmap.

- The layout reader now evaluates both authored rows and the existing
  built-in rectangular, chasm, obstacle and stepped-arena geometry. The
  session delegates walkability to that reader, so collision and consumers
  such as the minimap still use the same test. Board size, chasm, key, exit,
  portal and plate access through the session now refer to the layout's
  values. The session selects the level configuration and owns mutable
  objective transitions. The geometry fixture checks copied
  obstacles and arena spans, and the five-map registration fixture retains
  independent cell-by-cell baselines.
- The four built-in Forest board definitions and their primary anchors now
  reside in the layout reader; Threefold Gate's authored rows reside in
  `sluice_forest_levels.gd`, shared by player and diagnostic shell. Other
  authored scenes retain their scene rows. The layout also owns opening
  cells, bend and look settings, forage
  distribution, growth, habitat, and exit-objective configuration. The
  session consumes those settings and owns the mutable run.
- A development-only [five-map presentation](../../debug/sluice/sluice_forest_greybox.tscn)
  switches between the actual artwork canvases and a diagnostic renderer
  driven by the same session. It draws live food, keys, portal apertures,
  plates, exits and split snake rails. Diagnostic startup does not construct
  artwork; after artwork has been selected, its canvases are hidden and
  recurring pose, scenery and effect updates are suspended in diagnostic
  mode. Switching back resamples the current run, without replaying
  transient effects that occurred while art was hidden. The older
  First Bites experiment remains untouched. Next Level preserves the mode;
  Levels intentionally returns to the ordinary selector.
- Portal aperture and deformation state now belongs to the presentation
  rather than the gameplay session. Aperture sampling uses session portal
  anchors rather than positions on the rendered portal nodes. The session
  still owns portal traversal, rail breaks, exit transitions and collision.
  The five-map parity fixture also runs each winning route against a
  standalone session without advancing the artwork controller.
- Door, camera and opening appearance are sampled by
  `sluice_run_pose.gd`; portal appearance is sampled by
  `sluice_portal_pose.gd`. The session exposes the required crossing and
  rail facts without depending on either presenter. `sluice_world_art_updates.gd`
  groups per-frame artwork effects around the unchanged session-advance
  ordering; the artwork controller owns their nodes and setup.
- A development-only [First Bites greybox](../../debug/sluice/sluice_first_bites_greybox.tscn)
  switches between simple diagnostic shapes and the existing artwork during
  the same run. It reads the live session, including its randomized forage,
  movement rail and exit state. It hides the original board but does not stop
  the original renderer, and is not included in player exports. The
  [parity fixture](../../tests/check_first_bites_greybox.gd) compares one fixed
  winning route and restart with the existing scene. This is a first
  presentation experiment, not yet a general swappable renderer or a
  solution for other maps, portal clipping or new mechanics.
- The working audit, evidence, file catalog, all five populated Forest proof
  reviews and five native automated winning-route checkpoint sets are in this
  repository. A desktop Web export also has First Bites input and selected
  Portal Crossing entry/emergence captures; a desktop browser also reopened
  the cached mobile preset offline. The [file-by-file ledger](evidence/active-file-review.jsonl)
  reconciles all 145 runtime/Debug Godot text files, all 17 Godot test files,
  selected authoring chains and enumerated dynamic art. It distinguishes 229
  reviewed source/data files from 683 decoded PNGs and two indexed SVGs.
  It does not prove complete dynamic/export reachability or individual image
  visual approval. Continuous motion and human playtesting, complete browser
  gameplay, installed PWA upgrade behavior and physical-device profiling
  remain incomplete. Wide and tall native checkpoints cover the two portal
  maps, not all maps or phones.
- Automated guards now compare Forest artwork anchors and all board
  walkability cells, and exercise a winning route for each of the 240 current
  First Bites food layouts. These checks do not replace rendered or
  playtesting review.
- The [Forest map foundation](forest-map-foundation.md) records the five
  explicit kit consumers, the staged dependency and registration checks, and
  the reversible long-body depth fixture using the current Forest art.
- The [authored map layout](../../game/sluice/play/sluice_map_layout.gd)
  reads existing scene rows, walkability and markers. The session still
  owns movement, progression, restart, and which forage and plates are
  active in a run. The [layout fixture](../../tests/check_map_layouts.gd)
  passed before the extraction and pins the three player presets to the
  current catalog. The full headless suite and isolated pack checks for
  native, Web and mobile Web passed after the extraction.
  The desktop Web selector opened and rendered First Bites and Threefold
  Gate in windowless Chrome. The browser logged a framebuffer warning during
  the capture. This check covers the starting views. Native and mobile
  rendered input and physical-device performance remain open.
- The [floor-vortex rail presentation](../../game/sluice/presentation/body/sluice_vortex_rail_pose.gd)
  samples the visible coil for the head and body. The session still owns the
  uncurled movement rail, crossings, and tail clearance. The
  [snake motion fixture](../../tests/check_snake_motion.gd) records the
  gameplay and mesh invariants and provides an opt-in headless CPU comparison
  for frozen turn and crossing poses.
  The full headless suite and all three isolated packs passed. The oak depth
  and Portal Crossing checks passed in windowless Chrome, and the selected
  intake, emergence and reseal regions matched the baseline pixels.
  Three paired headless CPU runs gave median pose construction times of
  0.85 to 0.77 ms for the grown turn and 1.83 to 1.92 ms for the portal split.
  Those measurements exclude GPU work, frame cadence and real devices.
- The earlier Forest visual proposals await approval. The campaign continues
  to use its current art while the foundation is reviewed.
- Debug's native viewport, asynchronous render revision guards and
  distance-based wobble are existing behavior to preserve. The audit also
  corrected the prototype plan's stale statement about First Bites canopy
  shade: the retained canopy ambience is not instantiated by the current
  campaign scene.

## Non-artwork refactoring completion checklist

This checklist is for the five existing Forest campaign maps, without
changing their mechanics or replacing their artwork. An unchecked item is
not implied by a passing headless test.

Reconciliation: the scoped engineering items below are implemented. The
layout and Forest configuration supply campaign geometry and run settings;
the session owns transitions; and the diagnostic shell and artwork controller
share the HUD and the same mutable session when switching presentations.
`check_forest_registration.gd`, `check_map_layouts.gd`,
`check_forest_greybox.gd` and `check_forest_shell_independence.gd` exercise
these boundaries and five-map parity. This does not complete the broader
roadmap: the artwork pilot and migration, device profiling and release
sign-off, and human playtesting remain open. Native rendered input, x86
execution, real touch, exhaustive localization and notarization also remain
unverified; passing software WebGL or headless checks does not establish them.

- [x] Move the five Forest maps' built-in board geometry, anchors, spawn configuration and
  objective parameters into a single authoritative level specification;
  retain authored rows as a single source of truth.
  Remove redundant session configuration rather than maintaining a second
  collision or objective model. Compare all cells, anchors and winning routes.
- [x] Put built-in and authored walkability behind the same layout reader.
- [x] Separate session rules, movement, portal and exit state from the
  existing presentation in compatible increments, with transition, timing,
  crossing and tail-clearance regression checks.
- [x] Add an interchangeable diagnostic world presentation for all five
  maps alongside the current art, without replacing the original First
  Bites experiment. The world canvases are not drawn in diagnostic mode;
  current-art pose, scenery and effect updates are suspended while hidden;
  shared portal-aperture sampling continues for the diagnostic presentation.
- [x] Replay and compare both presentations for all five maps, including
  randomized food, movement, pickups, objectives, pause, restart, camera,
  minimap, HUD, keyboard controls, French status and progression. Real touch
  and exhaustive localization review remain unverified.
- [x] Run applicable rendered checks and all three player exports and
  isolated package smokes on the final candidate. The universal macOS app
  also exported and booted headlessly on ARM64; native rendered input remains
  unverified.
- [x] Record unavailable rendered, touch, human playtest and physical-device
  checks explicitly. Profile before optimizing; physical-device performance
  and release sign-off remain unverified without the documented measurements.
- [x] Start the diagnostic world without instantiating the current-art
  scene; construct it lazily on the first artwork switch around the same
  session, including mid-crossing, after loss and after victory. Both paths
  use the same HUD scene and controller setup.
- [x] Move static current-world artwork dependencies and node setup out of
  the shared controller. `sluice_game_core.gd` owns the shared session,
  controls, camera and HUD; `sluice_game.gd` extends it with current-art
  setup and presentation hooks. The greybox loads the core without loading
  the artwork controller or map scenes. The separate cache-isolation fixture
  guards this property for all five maps. Result-heading UI art is loaded on
  demand when the run finishes.

The initial diagnostic hint occupied the same screen rectangle as the
Threefold Gate objective. Its fixed offset was chosen without checking that
level's additional HUD line. The hint now sits below it, and
`check_forest_greybox.gd` checks that the two rectangles do not intersect;
wide and tall WebGL views should also be reviewed whenever the HUD changes.

Portal steering previously queried rendered portal opacity to determine
whether a redirect was allowed. It now calculates the historical redirect
window independently from the appearance curve; otherwise changing a visual
fade could silently alter controls. `check_steering_corrections.gd` samples
the boundary around crossing progress 0.49, 0.55 and 0.60. Keep this rule
independent and retain those behavior checks when adjusting portal artwork.

When artwork was first constructed after a pickup, its food sprites were
created only for food still on the board. Restart then attempted to reuse
missing sprites for the already-collected types. Creation now uses the
level's complete initial food types, while visibility still follows the
current run. The five-map fixture switches after pickups and restarts through
multiple randomized layouts; retain that coverage for lazy presentation
construction.

### Spawn, objective and presentation separation verification

The earlier standalone macOS export failed because the matching export
template was missing and ETC2/ASTC imports were disabled for its universal
target. The project now imports ETC2/ASTC textures without dropping either
architecture; `check_map_layouts.gd` guards that setting. The official
4.6.3-stable macOS template was obtained from Godot's release archive and
CRC-checked in an isolated `HOME`, without modifying the user's template
installation. These commands passed:

```sh
HOME="$PWD/output/foxtrot-core-split/home" versions/foxtrot/tools/Launch-foxtrot.command --headless --editor --import --quit
HOME="$PWD/output/foxtrot-core-split/home" versions/foxtrot/tools/Launch-foxtrot.command --headless --export-release 'Foxtrot Player' "$PWD/output/foxtrot-core-split/native-app/SINAPS.app"
HOME="$PWD/output/foxtrot-core-split/home" FOXTROT_EXPORTED_APP=1 GODOT_BIN="$PWD/output/foxtrot-core-split/native-app/SINAPS.app/Contents/MacOS/sinaps" versions/foxtrot/tools/Launch-foxtrot.command --headless --verbose --quit-after 60
HOME="$PWD/output/foxtrot-core-split/home" versions/foxtrot/tools/Launch-foxtrot.command --headless --path "$PWD/output/foxtrot-core-split/isolated" --main-pack "$PWD/output/foxtrot-core-split/native-app/SINAPS.app/Contents/Resources/sinaps.pck" --script "$PWD/versions/foxtrot/tests/check_player_pack.gd"
```

`lipo -archs` reported `x86_64 arm64`; the ARM64 headless boot loaded the
bandana landing, and the bundled PCK passed the five-map isolated smoke.
The app is ad-hoc signed, not notarized. The x86_64 binary, native rendered
input, real touch and device performance were not tested. Export and boot
logs are under `output/foxtrot-core-split/`; its isolated template and app are
disposable and must be obtained or rebuilt before rerunning.

After the shared controller was separated from current-world artwork, the
following passed import and all 15 headless scripted checks on the final
ETC2-enabled candidate:

```sh
versions/foxtrot/.venv/bin/python versions/foxtrot/tools/verify.py --headless-only --output output/foxtrot-final-release-check
versions/foxtrot/tools/Launch-foxtrot.command --headless --script res://tests/check_forest_shell_independence.gd
```

The isolation check runs in a fresh Godot process. For each of the five
diagnostic maps it verifies that the current-art controller, board, snake,
Forest biome, floor, map scenes and scenery scenes are not loaded. It then
selects artwork and checks that the controller loads around the same session.
The existing five-map fixture also compares winning routes, HUD, camera,
minimap, input, crossings, restart, pause, loss and victory.

The native PCK, Web and mobile Web player exports and isolated package
smokes passed on the final ETC2-enabled candidate (logs:
`output/foxtrot-final-pack/`):

```sh
mkdir -p output/foxtrot-final-pack/{native,web,mobile,isolated}
versions/foxtrot/tools/Launch-foxtrot.command --headless --export-pack 'Foxtrot Player' "$PWD/output/foxtrot-final-pack/native/index.pck"
versions/foxtrot/tools/Launch-foxtrot.command --headless --export-release 'Foxtrot Web' "$PWD/output/foxtrot-final-pack/web/index.html"
versions/foxtrot/tools/Launch-foxtrot.command --headless --export-release 'Foxtrot Mobile Web' "$PWD/output/foxtrot-final-pack/mobile/index.html"
for mode in native web mobile; do
  versions/foxtrot/tools/Launch-foxtrot.command --headless \
    --path "$PWD/output/foxtrot-final-pack/isolated" \
    --main-pack "$PWD/output/foxtrot-final-pack/$mode/index.pck" \
    --script "$PWD/versions/foxtrot/tests/check_player_pack.gd"
done
```

On that same candidate, windowless Chrome software WebGL captured both presentations for all five
maps at 1106×876, 1440×700 and 650×1100. The paused Portal Crossing switch
and actual Web player movement, pause and restart were inspected. The four
rendered fixtures `portal_crossing_overlap`, `forest_section_depth`,
`first_bites_foliage` and `jade_galleries_foreground` passed. Logs, scripts
and captures are in `output/foxtrot-final-browser/`. The captured fixtures
use a copied project with each test scene set as its Web main scene; export
each with the `Greybox Review` preset, then run:

```sh
TMPDIR="$PWD/output/foxtrot-final-browser/profile" node output/foxtrot-final-browser/render-test.mjs 'PASS:'
```

The copied project and exports are disposable. These checks do not replace
native rendered input or physical-device checks.

After the creation-time shell change, the following passed import and all 14
headless scripted checks; a separate final `check_forest_greybox.gd` run also
passed its lazy-crossing, loss, victory, restart and palette cases:

```sh
versions/foxtrot/.venv/bin/python versions/foxtrot/tools/verify.py --headless-only --output output/foxtrot-shared-shell-final
versions/foxtrot/tools/Launch-foxtrot.command --headless --script res://tests/check_forest_greybox.gd
```

The native PCK, Web and mobile Web player exports and isolated package
smokes passed (logs: `output/foxtrot-shared-shell-pack/`):

```sh
mkdir -p output/foxtrot-shared-shell-pack/{native,web,mobile,isolated}
versions/foxtrot/tools/Launch-foxtrot.command --headless --export-pack 'Foxtrot Player' "$PWD/output/foxtrot-shared-shell-pack/native/index.pck"
versions/foxtrot/tools/Launch-foxtrot.command --headless --export-release 'Foxtrot Web' "$PWD/output/foxtrot-shared-shell-pack/web/index.html"
versions/foxtrot/tools/Launch-foxtrot.command --headless --export-release 'Foxtrot Mobile Web' "$PWD/output/foxtrot-shared-shell-pack/mobile/index.html"
for mode in native web mobile; do
  versions/foxtrot/tools/Launch-foxtrot.command --headless \
    --path "$PWD/output/foxtrot-shared-shell-pack/isolated" \
    --main-pack "$PWD/output/foxtrot-shared-shell-pack/$mode/index.pck" \
    --script "$PWD/versions/foxtrot/tests/check_player_pack.gd"
done
```

Windowless Chrome software WebGL captured both presentations for all five
maps at 1106×876, 1440×700 and 650×1100. The paused Portal Crossing switch
and actual Web player movement, pause and restart were inspected. The four
rendered fixtures `portal_crossing_overlap`, `forest_section_depth`,
`first_bites_foliage` and `jade_galleries_foreground` passed. Logs, scripts
and captures are in `output/foxtrot-shared-shell-browser/`; disposable
fixture projects and exported binaries must be rebuilt before rerunning.
These checks do not replace native rendered input or physical-device checks.

The latest controller update extraction passed import and all 14 scripted
checks:

```sh
versions/foxtrot/.venv/bin/python versions/foxtrot/tools/verify.py --headless-only --output output/foxtrot-adapter-final-rerun
```

The following player PCK, Web and mobile Web exports and their isolated
package smokes passed (logs: `output/foxtrot-adapter-pack/`):

```sh
mkdir -p output/foxtrot-adapter-pack/{native,web,mobile,isolated}
versions/foxtrot/tools/Launch-foxtrot.command --headless --export-pack 'Foxtrot Player' "$PWD/output/foxtrot-adapter-pack/native/index.pck"
versions/foxtrot/tools/Launch-foxtrot.command --headless --export-release 'Foxtrot Web' "$PWD/output/foxtrot-adapter-pack/web/index.html"
versions/foxtrot/tools/Launch-foxtrot.command --headless --export-release 'Foxtrot Mobile Web' "$PWD/output/foxtrot-adapter-pack/mobile/index.html"
for mode in native web mobile; do
  versions/foxtrot/tools/Launch-foxtrot.command --headless \
    --path "$PWD/output/foxtrot-adapter-pack/isolated" \
    --main-pack "$PWD/output/foxtrot-adapter-pack/$mode/index.pck" \
    --script "$PWD/versions/foxtrot/tests/check_player_pack.gd"
done
```

The current candidate was also captured using the copied Web fixture and
windowless Chrome software WebGL. Both presentations of all five maps were
captured at 1106×876, 1440×700 and 650×1100. The paused Portal Crossing
switch and actual Web player movement/pause/restart were inspected. Captures,
logs and scripts are in `output/foxtrot-adapter-browser/`. The captured
five-map script reached its final success marker but needed termination after
Chrome shut down because its Node process did not exit; the copied scripts
now explicitly close their server connections. These captures do not establish
native renderer or physical-device performance.
With each corresponding test scene exported as the Web main scene,
`TMPDIR="$PWD/output/foxtrot-adapter-browser/profile" node
output/foxtrot-adapter-browser/render-test.mjs 'PASS:'` passed
`portal_crossing_overlap`, `forest_section_depth`, `first_bites_foliage`
and `jade_galleries_foreground`.

The session previously reconstructed opening trails and chose First Bites'
spawn and objective settings from its intro identifier. That made level
configuration harder to change without also editing run rules. The layout
now supplies those values, and `check_map_layouts.gd` checks each campaign
opening, objective and reset isolation. The First Bites route fixture still
checks all 240 allowed food arrangements.

The diagnostic world previously hid the artwork but continued to animate and
pose it. Its pose, ambience and effects are now suspended, and switching
back explicitly rebuilds the visible state from the run. Portal apertures
continue sampling for the diagnostic renderer. The five-map fixture checks
that hidden pose and mist remain frozen, switching restores current key,
food, plate and snake state, and a loss can be restored. It compares all
five winning routes against both the art presentation and a standalone
session, plus several randomized starts, pause, restart and progression.

From the repository root, the following passed import and all 14 scripted
checks; logs are in `output/foxtrot-separation-verified/`:

```sh
versions/foxtrot/.venv/bin/python versions/foxtrot/tools/verify.py --headless-only --output output/foxtrot-separation-verified
```

The native player PCK, two Web exports and three isolated pack smokes passed (logs:
`output/foxtrot-separated-pack/*-final.log`):

```sh
mkdir -p output/foxtrot-separated-pack/{native,web,mobile,isolated}
versions/foxtrot/tools/Launch-foxtrot.command --headless --export-pack 'Foxtrot Player' "$PWD/output/foxtrot-separated-pack/native/index.pck"
versions/foxtrot/tools/Launch-foxtrot.command --headless --export-release 'Foxtrot Web' "$PWD/output/foxtrot-separated-pack/web/index.html"
versions/foxtrot/tools/Launch-foxtrot.command --headless --export-release 'Foxtrot Mobile Web' "$PWD/output/foxtrot-separated-pack/mobile/index.html"
for mode in native web mobile; do
  versions/foxtrot/tools/Launch-foxtrot.command --headless \
    --path "$PWD/output/foxtrot-separated-pack/isolated" \
    --main-pack "$PWD/output/foxtrot-separated-pack/$mode/index.pck" \
    --script "$PWD/versions/foxtrot/tests/check_player_pack.gd"
done
```

At that earlier candidate, the standalone macOS export did **not** pass:

```sh
versions/foxtrot/tools/Launch-foxtrot.command --headless --export-release 'Foxtrot Player' "$PWD/output/foxtrot-separated-pack/native-app/SINAPS.app"
```

Godot reported both a missing matching `4.6.3.stable/macos.zip` export
template and disabled ETC2/ASTC import for the preset's universal or ARM64
target. The PCK smoke is not evidence that the standalone application can be
packaged. Install the matching macOS template, resolve the project's target
texture-compression setting without dropping supported architectures, then reimport, rebuild and smoke
the application. The later result above supersedes this failure.
The failed command's log is `output/foxtrot-separated-pack/native-app-export-final.log`.

Windowless Chrome/WebGL captured both presentations for every map at
1106×876, 1440×700 and 650×1100. A paused Portal Crossing switch was
visually inspected in both modes and kept the split trail; the actual Web
player selector, First Bites movement, pause and restart were also captured
and inspected. The four rendered fixtures `portal_crossing_overlap`,
`forest_section_depth`, `first_bites_foliage` and
`jade_galleries_foreground` passed. The captured evidence and fixture
scripts are in `output/foxtrot-separated-browser/`; its disposable copied
project, browser profile and exports must be rebuilt to rerun them.

```sh
TMPDIR="$PWD/output/foxtrot-separated-browser/profile" node output/foxtrot-separated-browser/capture.mjs
TMPDIR="$PWD/output/foxtrot-separated-browser/profile" node output/foxtrot-separated-browser/switch.mjs
TMPDIR="$PWD/output/foxtrot-separated-browser/profile" node output/foxtrot-separated-browser/player-capture.mjs
# For each named fixture, first export its test scene as the Web main scene:
TMPDIR="$PWD/output/foxtrot-separated-browser/profile" node output/foxtrot-separated-browser/render-test.mjs 'PASS:'
```

These are software-WebGL and automated checks, not native rendered input,
real touch, human playtesting or physical-device performance. Those remain
unverified; 60 FPS release sign-off requires the documented device checks.
The session still exposes presentation sampling helpers and the diagnostic
preview intentionally exits to the ordinary selector; this is not a claim
that all presentation-related code has been removed from the session.

### Earlier five-map candidate verification

From the repository root, `versions/foxtrot/.venv/bin/python
versions/foxtrot/tools/verify.py --headless-only --output
output/foxtrot-campaign-final` passed import and all 14 scripted checks,
including five-map and standalone-session parity. Three actual player
PCK/Web exports and isolated pack smokes passed (logs:
`output/foxtrot-campaign-pack/`):

```sh
mkdir -p output/foxtrot-campaign-pack/{native,web,mobile,isolated}
versions/foxtrot/tools/Launch-foxtrot.command --headless --export-pack 'Foxtrot Player' "$PWD/output/foxtrot-campaign-pack/native/index.pck"
versions/foxtrot/tools/Launch-foxtrot.command --headless --export-release 'Foxtrot Web' "$PWD/output/foxtrot-campaign-pack/web/index.html"
versions/foxtrot/tools/Launch-foxtrot.command --headless --export-release 'Foxtrot Mobile Web' "$PWD/output/foxtrot-campaign-pack/mobile/index.html"
for mode in native web mobile; do
  versions/foxtrot/tools/Launch-foxtrot.command --headless \
    --path "$PWD/output/foxtrot-campaign-pack/isolated" \
    --main-pack "$PWD/output/foxtrot-campaign-pack/$mode/index.pck" \
    --script "$PWD/versions/foxtrot/tests/check_player_pack.gd"
done
```

The latest source was copied into the windowless Web fixture and imported
and exported with `Launch-foxtrot.command`; `TMPDIR="$PWD/output/forest-greybox-browser/profile"
node output/forest-greybox-browser/capture.mjs` captured both presentations
on all five maps at 1106×876, 1440×700 and 650×1100, plus moving Portal
Crossing. Portal Crossing's two presentations were visually inspected.
With each corresponding fixture as the Web main scene,
`TMPDIR="$PWD/output/forest-greybox-browser/profile" node
output/forest-greybox-browser/render-test.mjs 'PASS:'` passed
`portal_crossing_overlap`, `forest_section_depth`, `first_bites_foliage`
and `jade_galleries_foreground`. The final actual Web player export was
also driven with `TMPDIR="$PWD/output/forest-greybox-browser/profile" node
output/forest-greybox-browser/player-capture.mjs`: screenshots show the
bandana and level selectors, First Bites movement, pause and restart.
These browser checks use headless Chrome's software WebGL, not native
rendering or a physical device; they do not establish device performance.
Native rendered input, real mobile touch, physical-device profiling and
human playtesting remain unverified. At that point the level specification,
broader separation and comprehensive parity items were incomplete.
The copied fixture project, browser profile and exported binaries are
disposable and must be rebuilt before rerunning these browser scripts; the
logs and captures are retained.

The walkability extraction passed `versions/foxtrot/.venv/bin/python
versions/foxtrot/tools/verify.py --headless-only --output
output/foxtrot-layout-final`: import and all 13 scripted checks.
The following player pack exports and isolated headless smoke checks passed;
the export and smoke logs are in `output/foxtrot-layout-final-pack/`:

```sh
mkdir -p output/foxtrot-layout-final-pack/{native,web,mobile,isolated}
versions/foxtrot/tools/Launch-foxtrot.command --headless --export-pack 'Foxtrot Player' "$PWD/output/foxtrot-layout-final-pack/native/index.pck"
versions/foxtrot/tools/Launch-foxtrot.command --headless --export-release 'Foxtrot Web' "$PWD/output/foxtrot-layout-final-pack/web/index.html"
versions/foxtrot/tools/Launch-foxtrot.command --headless --export-release 'Foxtrot Mobile Web' "$PWD/output/foxtrot-layout-final-pack/mobile/index.html"
for mode in native web mobile; do
  versions/foxtrot/tools/Launch-foxtrot.command --headless \
    --path "$PWD/output/foxtrot-layout-final-pack/isolated" \
    --main-pack "$PWD/output/foxtrot-layout-final-pack/$mode/index.pck" \
    --script "$PWD/versions/foxtrot/tests/check_player_pack.gd"
done
```

Native rendered
checks were not run: this host has no Xvfb-based windowless renderer.
The previously demonstrated windowless Web renderer was not rerun for this
increment. These results do not verify a general greybox, browser input,
physical devices, or the remaining checklist.

## Follow-up boundaries and verification

| Proposed change | Scope and evidence to collect before merging |
| --- | --- |
| Built-in level data | Extract the intro, Vortex Riff or Court data one group at a time when that group needs an authoring change. Record the live board dimensions, chasms, spawn, goals, and portal and exit approaches. Compare all cells and replay the winning routes plus Debug variants. Keep the current property and scene paths during each extraction. |
| Presentation adapters | Start with one scene-facing responsibility such as exit indicators or portal presentation. Keep collision and transition timing in the session. Compare native-size checkpoints in both portal mouths through tail clearance, preserve the long-body depth and overlap fixtures, and check wide, tall and low-power views. |
| Catalog and packaging | The source fixture compares the order and roots of all three presets with the existing scene catalog. Before consolidating the selector or export lists, verify level selection, restored focus, progression and localization, then build all presets and smoke their actual packs, including dynamic forage and bandana references. |
| Folder changes | Keep existing scene and resource paths while their current owners are clear. For a practical move, first inventory literal and constructed paths, inherited scenes, export filters, and UID sidecars. Keep the same UIDs and verify editor startup, Debug return, the inherited scenes, and all three packages after the move. |

## Acceptance and guardrails

- Both pilot maps share a recognizably coherent Forest material and lighting
  language without obvious repeating patterns, floating roots, cutout halos
  or bank seams at 1x, in motion and in wide/tall views. This is a human
  visual approval gate, not a numerical claim.
- At agreed supported viewport sizes and orientations, the camera-visible
  scenery and landmark continuations remain coherent, without gaps, abrupt
  fallback changes or distorted art. Charlie, routes, objectives and minimap
  are readable; any following camera is tested through edges, transitions
  and resize. Outside scenery does not change walkability. Record missing
  physical-device and rendered evidence rather than claiming coverage.
- Preserve the liked vortex, snake, key, food and animation style; compare
  their appearance and behavior alongside the revised environment.
- Existing campaign routes, objectives and control behavior remain intact,
  including randomized and long-body cases; visual changes must not obscure
  collision boundaries or interactables. The complete populated artwork,
  sources, references and prompts remain indexed.
- A plant or landmark change has a known dependency set, reproducible builds
  and targeted checks for all affected maps; source-to-bake equality alone
  does not count as visual acceptance.
- Depth tests cover both directions around plants, gates, pickup/actor/shadow,
  portal entry/exit through tail clearance and animated frames. Specialized
  masks are justified by an explicit fixture, not prohibited categorically.
- All documented tests relevant to the change, exports and renderer checks
  must pass; physical-device performance remains unverified until measured.
  Fixes include a documented cause and prevention step. No releases, pushes,
  broad cleanup or changes to prior versions without explicit request.
