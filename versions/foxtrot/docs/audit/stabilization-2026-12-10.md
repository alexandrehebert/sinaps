# Five-map technical stabilization · 10 December 2026

This follows the [pre-fix review](foxtrot-refactor-2026-12-10.md). Its findings and the earlier audit ledgers describe historical snapshots. The scope here is the existing five Forest maps. The visual redesign, product decisions and release sign-off remain separate.

## Dependency and regression record

| Boundary | Current contract | Regression protection |
|---|---|---|
| Campaign → board | `sluice_scene_flow.gd` owns paths and order. `sluice_forest_levels.gd` matches scene paths directly. The shell supplies the selected path. Removed five duplicated numeric scene IDs and the enum arithmetic that made order determine rules. | `check_map_layouts.gd` checks independent openings, objectives, resets and preset roots. `check_forest_registration.gd` checks live anchors and cells. |
| Gameplay → artwork | `sluice_map_layout.gd` supplies geometry and objectives. `sluice_session.gd` owns the run. `sluice_game_core.gd` coordinates input, HUD, camera and apertures. `sluice_game.gd` and the presentation adapters own current-world artwork. | Run the independent cold-shell check before inferring asset isolation. The first artwork switch retains the same session and now transfers the captured joystick after layout. Previously only held keyboard input survived. |
| Steering → keyed exit | The segment samples its latched glide curve for rail movement and the keyed stop used by reach and stretch. The earlier Quick-only pose calculation produced a slow-entry reach of about 1.35. | `check_forest_greybox.gd` replays every map with player defaults, preview Quick and preview slow. It checks stop position and reach at unlock on keyed routes, plus synthetic touch, unrelated finger, mouse and release across G. The previous comparison set all runs to slow entry. T still changes only the preview glide. |
| Map → kit | Five gameplay owners in `kit.json` share the floor and vegetation. Portal Crossing and Vortex Riff also use registered channel textures. The legacy First Bites wrapper is an unchanged board instance with diagnostic siblings. | The scanner previously rejected that wrapper as a sixth map. It now validates its exact scene structure, retaining direct art, UID and undeclared consumer guards. Revalidate deliberate wrapper serialization changes. Both unit tests and the real all-map check are required. |
| Renderer → CI | `tools/verify.py` registers five rendered scenes. The greybox script previously ran outside the suite. Its new scene includes interior and outer grid samples, the split crossing and a scrolling Riff edge. | Use the scene path in [VERIFICATION](../../VERIFICATION.md). Keep the script, UID, scene and runner marker together. Headless route sampling alone cannot check painted pixels. |

The 22 top-level Godot check scripts comprise 15 scripted runner checks, five rendered runner checks, the isolated pack smoke and the separate graphical flow check. This supersedes the earlier inventory count for this scope. Keep untracked sources, tests, scenes and UID sidecars with the candidate. The historical file catalog remains unchanged.

## Local reproduction and evidence

Base `5989c73d02c7640055168d6617163427492b192b` plus working files. A fresh isolated source copy used `git ls-files -co --exclude-standard -z -- versions/foxtrot` from the repository root. This included ongoing untracked files and excluded the local import cache and environment. A separate copy selected the source workflow's nine sparse directories and their parent-level files. No commit was created.

Candidate SHA-256 **c0bc18355a51a36e1c0b73b8ed5b3d9165e5f9c7603e4a8feaf1b1e8bf6624f0** covers 6,458 non-Markdown files outside Foxtrot's docs directory. For each byte-sorted repository-relative path, hash the path bytes, a NUL byte and the raw SHA-256 digest of that file into one cumulative SHA-256. This identifies source content independently of the dirty base revision.

| Check | Result |
|---|---|
| Foxtrot Python 3.11, workflow-shaped sparse sources | 12 bake unit tests passed. `prepare_forest_kit.py --all --check` matched 24 outputs. Map registration, eight-biome pixel checks and six-environment door checks passed. |
| Launcher with Godot 4.6.3, `tools/verify.py --headless-only` | Fresh import and 15 scripted checks passed, including the 240 First Bites layouts, three steering profiles, portal traversal, shell isolation and Debug startup. |
| Player presets | Native `--export-pack`, desktop and mobile Web `--export-release` and all three isolated `--main-pack` checks passed. Each smoke verified the five maps and excluded Debug and parked scenes. |
| Windowless Chrome WebGL, temporary fixture export | All five renderer pass markers matched. Greybox ran at 440×350, 770×610, 1106×876 and 1500×1000. Oak depth measured 3,352 far and 1,225 near contacts with zero incorrect pixels. Three Portal Crossing sizes had zero midriver actor pixels. Foliage and Jade passed. |
| Ordinary desktop Web export | Reviewed keyboard-driven captures of bandana and level selectors, First Bites, movement to the right, pause and restart. |

All Godot invocations were headless outside the sandbox. The browser fixture used a separate test-only Web package and a browser resize adapter in place of native window resizing. The first temporary export omitted fixture dependencies. The corrected test-only preset included the required scripts and resources. Player filters were unchanged by that workaround. The first manual sparse copy omitted a parent project file. The final sparse run used the full parent-file set. Local transient logs are under `/private/tmp/foxtrot-stable.nNNVEX/` in `final/results`, `final` and `render/final`.

**External limits.** No Linux Xvfb installation on this host, hosted GitHub Actions run, publication race test, native graphical flow, full macOS app build, x86 execution, signing, installed PWA test, real touch, device profiling, visual approval or user playtest. A native PCK check does not boot an app bundle. Browser software rendering does not establish device performance. The earlier isolated joystick propagation observation is separate from retaining drag state. GUI propagation policy remains unchanged. Follow the [release checks](../../VERIFICATION.md#60-fps-release-check) for the exact release candidate.
