# Audit evidence

These are snapshots from the Foxtrot audit at commit `d8fecfa3` with a
dirty worktree. Individual captures document the state at their respective
capture times, not necessarily the state after subsequent edits.

- [File inventory](foxtrot-file-inventory.txt) lists the non-cache Foxtrot
  files present at the initial inventory. It is not proof of individual review.
- [Static dependency inventory](foxtrot-static-dependencies.json) follows
  literal resource references only; dynamic loads and export filters require
  separate investigation.
- [Active-file review](active-file-review.jsonl) reconciles this audit's
  reviewed working-tree scope by path and SHA-256: 229 source/data files,
  683 decoded PNGs and two indexed SVGs. It includes all 145 Godot
  script, scene, resource and shader files under `game/` and `debug/`,
  all 17 Godot test files present at the original snapshot, the initial literal graph, literal PNG
  references in those runtime/Debug files, selected dynamically constructed
  image families, configuration, localization, packaging, workflows, Forest
  placement data, and the Forest/check and character/key/forage Python
  import chains. Some included files are optional or retained rather than
  proven to run in the current campaign.

  Source/data labels record manual reading during the audit, not tests of
  every branch. PNGs were verified and fully decoded with Pillow, not
  individually visually approved; SVGs were indexed, not visually approved.
  The scope is not a complete export or dynamic-reachability proof: broad
  export filters, constructed paths not explicitly enumerated, historical
  authoring tools and retained binaries may include other files.
  [The generator](reconcile-active-files.py) reads the original literal-graph
  snapshot, parses selected current Python imports, hashes files and decodes
  PNGs. With Python and Pillow available, run from the repository root:

  ```sh
  versions/foxtrot/.venv/bin/python -B versions/foxtrot/docs/audit/evidence/reconcile-active-files.py --check
  ```

  `--check` compares with the saved ledger and fails on differences; without
  it the command **overwrites** the ledger. It cannot establish that newly
  included or changed source has been manually reviewed, or discover all new
  dynamic path patterns. Review changes and update the scope and graph before
  regenerating; a passing check is only an integrity check for this snapshot.
- [File catalog](file-catalog.jsonl) is a later machine-generated snapshot:
  one JSON object per non-`.godot` file, with directory-based role, byte
  size, SHA-256, initial literal-graph membership and selected source
  declarations. [The generator](catalog-files.mjs) deliberately excludes
  the catalog itself. Sidecar and archive labels take precedence over their
  parent-directory labels. An absent literal edge is **not** evidence that
  a resource is inactive or safe to remove. The catalog is classification
  and indexing, not an individual semantic or visual review.
- [Baseline status](foxtrot-baseline-status.txt) and
  [post-baseline status](foxtrot-after-baseline-status.txt) preserve expanded
  Git status before and after the first headless baseline.
- `campaign-baseline-1.png` through `campaign-baseline-5.png` are seeded,
  paused native starting views. `vortex-pan-50.png` and `vortex-pan-100.png`
  are manually panned views, not captures of a played route. See the
  [audit](../context-audit.md) for scale and limitations.
- [Played-route frames](played-routes/) and the [capture log](played-routes.log)
  cover five automated wins through the native campaign selector, including
  pickups, portal transit, camera follow, key use, plates and exits. Run from
  the repository root, only with a windowless renderer or explicit permission
  for a visible run:

  ```sh
  versions/foxtrot/tools/Launch-foxtrot.command --script res://docs/audit/evidence/capture-played-routes.gd
  ```

  The [script](capture-played-routes.gd) **overwrites** frames of the same
  names. It seeds the session RNG with 42 after selecting each level and
  uses the locally saved snake selection; the selection is not fixed by the
  seed. It directly calls steering and `step` in discrete increments, disables
  automatic physics, waits for rendered frames at named states, and asserts
  the route outcomes. Route strings in the log give completed directional
  inputs; portal approach screenshots also include a partial forward step.
  They are still frames, not a continuous recording or a human playtest.
  The log records scene, phase, score, key, head cell, camera, window,
  logical viewport image and screen transform. Inspect the Godot log before
  another invocation. Screenshot FPS counters are invalid for performance
  assessment because the replay deliberately pauses between checkpoints.
  Wide and tall PNGs are logical viewport buffers, not physical-window
  screenshots; their image sizes differ from the requested window sizes.
- [Headless baseline](headless-baseline/) and [final headless checks](headless-final/)
  retain the runner's individual logs and metadata. The
  [expanded headless run](headless-expanded/) includes steering, bite,
  personality and Debug startup checks added to the runner; the
  [route-inclusive run](headless-routes/) also covers every current First
  Bites food layout. The [walkability-inclusive run](headless-walkability/)
  checks the complete Forest collision footprints. [Extra checks](extra-checks/) and the
  [Web build log](web-baseline-build.log) retain additional results.
  Machine-specific repository prefixes in log command headers were replaced
  with repository-relative paths; logs otherwise retain their captured output.
- [Joystick propagation probe](joystick-propagation.gd) and its
  [output](joystick-propagation.log) record an isolated synthetic touch,
  not a demonstrated issue in a real gameplay or device session. Run it
  headlessly with the documented Foxtrot launcher and `--script` followed
  by the absolute path to the probe. It succeeds when the current
  propagation is reproduced, so it is a diagnostic rather than a passing
  specification for the desired behavior.
- [Player pack export](player-pack-export.log), [initial check](player-pack-before.log),
  [corrected check](player-pack-after.log), and [channel negative probe](player-pack-channel-negative.log)
  cover the isolated native player PCK. The initial check failed on stale
  ground-painting assertions; the negative probe deliberately used a false
  channel expectation. Absolute repository and session paths in stack traces
  were replaced by `<repo>` and `<session>`. The PCK itself was a temporary
  build, not an archived release.
- [First Bites negative probe](first-bites-route-negative.log) records the
  expected rejection of an off-board fruit cell in a session-only copy of
  the route test. Its script path was normalized to `<session>`.
- [Walkability negative probe](forest-walkability-negative.log) records the
  expected rejection when three cells of the Portal Crossing expected bank
  are changed in a session-only test copy; the live map was not edited.
- A fresh direct `Foxtrot Web` export was served locally and opened in the
  integrated desktop browser. The [import](web-integrated-import.log) and
  [export](web-integrated-export.log) exited successfully without matching
  warning/error diagnostics. The server returned HTTP 200 for the HTML, JS,
  PCK, WASM and requested assets. The browser was Electron/Chrome
  150.0.7871.250 on Apple M1 Pro, using WebGL 2, ANGLE Metal and 16 fragment
  texture units. The viewport was 652×566 CSS pixels at DPR 2, with a
  1304×1132 canvas. This direct export is not the packaged Pages/PWA build.
  The [selector](web-selector.png), [First Bites spawn](web-first-bites.png)
  and [movement and pause](web-first-bites-moved.png) show the initial flow.
  Escape returned to levels; two Down presses and Enter selected Portal
  Crossing, then three Down presses and Enter selected Play.
  [Spawn](web-portal-spawn.png), [entry](web-portal-transit.png) and
  [emergence](web-portal-emergence.png) were captured after Right, then
  approximately 1.55 seconds of movement and Space to pause, followed by
  Space, approximately 0.9 seconds and Space again. Both portal mouths and
  a split body are visible in these selected frames. No console warning or
  error was observed during the monitored interactions; monitoring was not
  continuous from browser startup. The local server was stopped. These
  screenshots are not continuous motion, human playtesting, a 1× art
  comparison, installed/offline PWA testing or physical-device performance.
  The earlier blank windowless Chrome gameplay capture remains unexplained.
  To reproduce the direct export, create an output directory, then run:

  ```sh
  versions/foxtrot/tools/Launch-foxtrot.command --headless --editor --import --quit
  versions/foxtrot/tools/Launch-foxtrot.command --headless --export-release "Foxtrot Web" /absolute/output/directory/index.html
  ```

  Check each Godot log before the next invocation and serve the output
  directory over localhost HTTP; opening the HTML as a file is not equivalent.
- **Mobile preset offline smoke, desktop browser:** the direct
  `Foxtrot Mobile Web` [export](web-mobile-export.log) exited 0 with no
  matching Godot warning/error diagnostics. A temporary site was assembled
  using the same shell, manifest, icons and worker template as the Pages
  builder, with a fixed test release ID; this is not a run of the complete
  builder or a published release. The service worker activated on localhost
  and cached 12 named resources. After the local server was stopped, reloading
  returned HTTP 200 from the service worker and rendered the
  [selector](web-mobile-offline.png); keyboard navigation opened and paused
  [Vortex Riff](web-mobile-offline-play.png). The
  [online selector](web-mobile-online.png) is included for comparison.
  The release-marker request failed with `ERR_CONNECTION_REFUSED`, as
  expected with the server stopped; the shell continued from cached files.
  The test worker and its cache were removed afterward. This is a desktop
  browser test of one cached reload, not installation, upgrade, eviction,
  mobile touch, physical-device performance, or offline victory coverage.
- [Animation tooling unit tests](animation-tool-tests.log): 16 tests passed
  under session Python 3.11 and Pillow 13 using
  `python -B -m unittest discover -s versions/foxtrot/tools/animation -p 'test_animation_*.py' -v`.
  The output includes a Pillow `Image.getdata` deprecation warning and
  deliberate validation findings produced by test fixtures. Temporary
  paths in the saved log are normalized.

These captures are audit evidence, not approved full-map source artwork.
Passing headless checks and an export alone do not establish rendered Web
gameplay or physical-device performance.
