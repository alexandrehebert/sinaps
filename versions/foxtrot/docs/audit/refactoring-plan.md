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
- The [Forest kit guide](../../art/source/full-maps/forest-kit-v1/README.md)
  documents the shared-texture rebuild hazard. The kit bake rejects
  single-map runs and stages every kit layout before publication; focused
  tests cover conflicts and rollback. This conservative guard does not
  discover consumers outside the kit; a general dependency graph and the
  map/biome contract remain to be designed and proven.
- No Forest pilot artwork or runtime migration has been approved or produced;
  preserve the current scenes and liked artwork while completing the
  characterization and visual direction.
- Debug's native viewport, asynchronous render revision guards and
  distance-based wobble are existing behavior to preserve. The audit also
  corrected the prototype plan's stale statement about First Bites canopy
  shade: the retained canopy ambience is not instantiated by the current
  campaign scene.

## Acceptance and guardrails

- Both pilot maps share a recognizably coherent Forest material and lighting
  language without obvious repeating patterns, floating roots, cutout halos
  or bank seams at 1x, in motion and in wide/tall views. This is a human
  visual approval gate, not a numerical claim.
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
