# SINAPS Foxtrot

Foxtrot is the current SINAPS Godot build. Start here to play the campaign or
open its Debug workspace. Use the [plan](PLAN.md) for design and open work,
the [verification guide](VERIFICATION.md) for checks, and the
[art direction](art/ART-DIRECTION.md) for asset work.
The [working audit](docs/audit/context-audit.md) and
[refactoring plan](docs/audit/refactoring-plan.md) record the current review,
evidence, and remaining work. The
[Codex handoff](docs/audit/codex-handoff.md) summarizes the findings,
proposed guidelines and external map-design research for implementation.

Foxtrot's reusable skills live under [.agents/skills](.agents/skills/), and
its Codex roles under [.codex/agents](.codex/agents/). To discover the
version-local skills in Codex, start it from `versions/foxtrot` or a
subdirectory, then check `/skills` for `foxtrot-forest-design` and
`foxtrot-full-map-art`. When delegating, confirm that the relevant role is
available or provide its file explicitly. From a repository-root session,
read the linked skill and role files explicitly instead of assuming they
were discovered. See the [Codex skill discovery documentation](https://developers.openai.com/codex/skills/).

## Python tooling

Foxtrot's art tools and checks use Python 3.11 or newer, Pillow and NumPy.
From the repository root, create a local environment once and install the
shared [requirements](requirements.txt):

```sh
python3.11 -m venv --copies versions/foxtrot/.venv
versions/foxtrot/.venv/bin/python -m pip install -r versions/foxtrot/requirements.txt
versions/foxtrot/.venv/bin/python -c 'import sys, pathlib, PIL, numpy, tomllib; assert pathlib.Path(sys.prefix).resolve() == pathlib.Path("versions/foxtrot/.venv").resolve(), sys.prefix; print(sys.version, PIL.__version__, numpy.__version__)'
```

If `python3.11` is unavailable, install Python 3.11 first. With `uv`
installed, find or install its Python 3.11 (`uv python install 3.11`), then
use `"$(uv python find 3.11)" -m venv --copies versions/foxtrot/.venv`
and the same pip install and verification commands above.
The environment is local and Git-ignored; recreate it if its base Python
is moved or removed. Do not use a temporary session environment as the
project interpreter.

Run Python commands from the repository root using
`versions/foxtrot/.venv/bin/python` explicitly, including commands in older
documents that say `python3`. Activation is optional in an interactive
shell, but does not carry into separate agent shell calls. On Windows, use
`versions/foxtrot/.venv/Scripts/python.exe` instead. `PIL` is provided by
the **Pillow** package; `tomllib` is part of Python starting with 3.11.
If imports fail, check the exact interpreter and run the install command
above rather than installing into system Python. Use `--copies` when
creating the environment: in some agent command executions a symlinked
Python was resolved to its base executable, bypassing the virtualenv and
its packages. The verification command checks `sys.prefix` as well as
imports. The archived animation encoder additionally needs FFmpeg or
`imageio-ffmpeg`.

## Current Godot build

On macOS, open the editor with
`versions/foxtrot/tools/Launch-foxtrot.command --editor` so detached **F5** and
**F6** runs use the **sinaps Debug** Dock name. The standalone
[court playtest launcher](tools/Launch-compact-portal-playtest.command) uses
**sinaps**. Both use Charlie’s app icon. A macOS player export also uses
**sinaps** and Charlie’s icon.

Open [Launch-first-bites-debug.command](tools/Launch-first-bites-debug.command)
to start **First Bites** with [Maple Sanctuary](art/source/full-maps/autumn-sanctuary-v1/maple-kit/README.md)
in a maximized **sinaps Debug** window. The launcher fits the full scene.
Open [Launch-the-key-debug.command](tools/Launch-the-key-debug.command) for **The Key** in the [Lantern Garden](art/source/full-maps/autumn-sanctuary-v1/key-garden/README.md).
Portal Crossing retains its [Autumn atlas](art/source/full-maps/autumn-sanctuary-v1/modular/README.md). The desktop and mobile playtests use Autumn scenery on all four maps. The Terminal
launcher reopens the same level when Godot quits or is force-quit. Press
**Ctrl+C** in that Terminal to stop the game and its automatic relaunch.

Open [project.godot](project.godot) and press **F5 → Game**. Exported
players open the bandana selector directly. Choose a snake, press **Next**,
select a level and press **Play**. Use **Back** in the selector to change
bandana and **Levels** or **Esc** during play to choose a level again.

Menus keep keyboard focus for navigation. The shared Foxtrot theme leaves the
focus style empty because the former per-button ring doubled the selected
border on startup. Keep selection styling separate from focus.
The thicker selected border used to increase the bottom padding and lift the
map name. Keep content margins identical across all button states.

Gold is the default. The game remembers your most recently played choice.
[Character artwork](art/review/bandana-personalities-v1/README.md)

Use **arrow keys**, **WASD**, or a touch or mouse drag to start and steer.
Drag from wherever you press. The ring stays centered when you press near
its edge, but the grip follows your movement from that starting point.
Release the drag to hide the joystick. Press **Space** to pause and **R** to
restart. Fruit scores and grows Charlie. Wall or body collisions end the run.
Tap, click or press **R** on the result screen to play again.

For a development-only First Bites greybox, launch
`versions/foxtrot/tools/Launch-foxtrot.command res://debug/sluice/sluice_first_bites_greybox.tscn`
from the repository root. Press **G** to switch between the diagnostic shapes
and existing artwork without restarting the run. This isolated prototype is
not part of the player export; only First Bites is supported. It hides the
original board rather than replacing its rendering work.

For all five Forest maps, launch
`versions/foxtrot/tools/Launch-foxtrot.command res://debug/sluice/sluice_forest_greybox.tscn`.
Press **1–5** to select a map and **G** to switch between diagnostic world
shapes and the existing artwork without restarting. The same session, HUD,
minimap, camera and controls are used in both modes. **Next Level** keeps
the selected mode; **Levels** opens the normal selector and leaves the
diagnostic preview. The first switch preserves an active mouse or touch drag. While the
diagnostic view is active, artwork canvases are hidden and recurring pose,
scenery and effect updates are suspended. Diagnostic mode
initially constructs only the shared game shell; the current-art scene is
created on the first artwork switch around the same session. The shared
controller does not preload the current-world artwork. Returning to art
samples the current run; transient effects missed while hidden are not
replayed. This development scene is not included in player exports.

The five-map preview starts with an experimental slow-entry glide. Press **T**
to compare it with the original glide at the same 2.2 cells per second. The selection persists through map
changes, restart and artwork switches, and takes effect on the next cell if
changed mid-movement. Both preview modes disable the special late wall turn;
the regular game retains its original movement and steering.
The diagnostic snake uses a tapered green shape with a directional eye,
inspired by the frost-ring motion study. Its [full-map study](art/source/full-maps/greybox-snake-v1/README.md)
preserves the prior diagnostic view and candidate compositions.

The top-right minimap traces the playable terrain in the biome's colors.
The head dot matches the selected snake's bandana, and the trail matches its
body. On scrolling levels, brighter terrain marks the area on screen. Use
the trail to steer around off-screen segments.
Pink diamonds mark food, a gold key marks the key on the ground, and blue
and amber rings mark the portals. The exit changes from a closed peach gate
to an open green gate. Pressure plates are purple squares that turn green
while the snake holds them down.

The level selector groups four playtest levels under **Forest**. After a win, choose
**Next Level** to continue with the same bandana. Vortex Riff ends the
Forest campaign. Enter each exit from the south.

1. **First Bites** places berries and a pear on the same upper row of a 13 × 9 clearing.
   A crabapple sits centered below them. Every restart keeps the berries at
   (3, 2), the pear at (9, 2) and the crabapple at (6, 6), counting from zero.
   Eat all three in any order to lift the keyless exit shutter.
   Enter the open door from below.
2. **The Key** has one key on the floor. Pick it up and carry it to the exit.
3. **Portal Crossing** puts the key and exit on the far side of a gap. Take the
   blue floor portal to reach that platform, then collect the key and use the door.
4. **Vortex Riff** is the existing 36 × 7 corridor. The camera follows Charlie
   along the stone arrows to the blue vortex, then to the key and exit.

The development-only **Threefold Gate** has three floor plates spaced across the northwest,
   northeast and south of the courtyard. Fruit appears one piece at a time
   and keeps appearing after five pickups. Each pickup grows Charlie by
   three segments over successive moves. Charlie climbs over the plates
   the way he climbs the First Bites altars. Cover all three plates at once
   with your body. The shutter stays open while you continue to the exit.

Switchyard, Tidebreak, Canopy Bends, and Jade Galleries are disabled in the
player campaign. Their scenes remain available for direct development checks.

The Key and Portal Crossing are food-free tutorials. Picking up a key lights
the exit and shows the biome's animated floor arrow. Vortex Riff pairs the light
with its carved approach. First Bites and Threefold Gate show both cues once
the keyless exit opens. Pause holds the arrow in place.

The dashed playable-area guide runs just inside the walkable edge. It follows
the banks of gaps and the edges of blocked islands, with a break at the exit
approach. In First Bites, look just inside the surrounding foliage for the
guide around the clearing.

Charlie carries the key teeth-first and uses it when steered into the
locked door. While he carries it, food breaks apart or flees and respawns
without scoring or growth. Vortex Riff and Biome Court draw from
biome-specific forage pools that cycle through their selections.

Painted floor vortexes react as Charlie approaches. In Forest, Desert, Snow,
Volcanic, and Urban Court, the blue mouth stays open and the amber exit seals
after a crossing. They share the Forest vortex design with ridges colored for
each floor material. Their crowns and nearby terrain twist in the colors of
the paired upright portals.
In **Portal Crossing** and **Vortex Riff**, the Forest-style blue mouth is
visible at rest. The painted arcs and the shaded floor around them move
while Charlie is idle. The current strengthens on approach. Amber opens
for the one-way crossing and stays open until the tail clears.
**Bidirectional Vortices** enables both entrances. Choose a direction
during the dive to steer out. Turns buffered after surfacing apply on the
next tile. The swirl can deform nearby artwork while gameplay positions stay
on the grid. [Vortex artwork](art/source/full-maps/vortex-paint.md)

Game uses **Quick glide**. In a development run, **F1** returns to the last
selected Debug turn.

## Debug controls

| Playtest | How to open | What it shows |
| --- | --- | --- |
| Upright portal board | **Play upright portals** | Enter the blue oval from below or either side and exit southbound. |
| Floor vortex board | **Play large map** or **F2** | An 11 × 8 board with vortexes, forage, a floor key and an exit. |
| Biome Court | **Biome court**, [scene](game/sluice/play/sluice_game.tscn), or [launcher](tools/Launch-compact-portal-playtest.command) | A 19 × 17 court with upright ovals and bidirectional floor vortexes. Switch among eight biomes during the same run. |
| Forage gallery | **Forage gallery** | Every food pickup, including variants and insects, with its name and native-size idle sprite. **F1** or **Esc** returns to the selected turn. |

The [Debug workspace](debug/sluice/sluice_debug.tscn) opens with a large preview
on the left and a scrollable inspector on the right. It starts on
[Down → Left](game/sluice/routes/down_to_left.tscn). Use the route picker in the
inspector or these shortcuts to select a turn demo.

| Key | Turn demo |
| --- | --- |
| **7** | Down → Left |
| **8** | Down → Right |
| **9** | Right → Down |
| **0** | Left → Down |
| **6** | Left → Up |
| **5** | Right → Up |
| **4** | Up → Left |
| **M** | Up → Right |

- All eight turns use five head poses through the quarter turn. Playback supports
  pause, frame stepping, scrubbing,
  looping, and speeds from **⅛×** to **4×**. Use **Space**, **[**, **]** and
  **R** for playback, stepping, and reset.
- The movement menu beside **Speed** switches between **Smooth glide**,
  **Quick glide**, and **Hard snap** at the current playback frame. Quick
  glide slows near the end of each step while staying in motion.
- In Playback, **Wobble** offers **Off**, **Smooth**, and **Retro**. Retro
  opens by default and holds each body, tail, and bandana pose for several
  frames. Use the movement menu independently to change how the snake travels
  along the route.
- **1**, **3** and **2** open the registered entry, 45° and exit comparisons.
  **P** returns to the playback frame. Choose four panels or a side-by-side
  view, adjust diff gain and zoom, and click any panel to inspect a pixel.
- Toggle guides, bandana, shadow, outline and cream independently. Changing
  the bandana color or hiding a layer affects the live panel. The pixel diff
  compares artwork with live pixels before the guides are drawn.
- In Playback, use **Layers → Snake** to inspect any of the four playable
  characters on the current turn.
- Playback shows the animated upright portals, key, and exit in the side lane.
  The portals keep moving while playback is paused. Use **Portals** and
  **Key and exit** to preview the props.
- After saving a replacement PNG, click **Reload art** to refresh the turn
  preview and comparisons in place. It keeps the route, frame, view and layer
  settings, and resumes playback if it was running. Keep each PNG at its
  existing dimensions.
- **Export PNG** saves the live board at **687 × 495**, or all four comparison
  panels in a **990 × 990** image at native scale. Guide visibility carries
  over to the PNG.

## Capture and review the current artwork

To keep a preview beside your editor, enable **Embed Game on Next Play** and
**Make Window Floating on Next Play** in Godot's **Game** tab. Enable
**Debug → Synchronize Scene Changes** and **Debug → Synchronize Script Changes**,
then press **F5**.

The [five-pose sheets](art/review/sluice-turn-inbetweens-v1/README.md) show all
eight turns in Godot with the bandana visible and hidden.

Select the turn in Debug and press **1** for entry, **3** for the 45° pose, or
**2** for exit. Each comparison includes the reference artwork, static
reconstruction, live render and pixel difference on the same grid. Press
**P** to return to playback. To steer a single demo directly, pass its scene
path to the launcher, such as `res://game/sluice/routes/down_to_left.tscn`.
**F1** returns from the standalone demo to Debug.

For new artwork, capture the matching pose from this build at 1×. Use its
head socket, body dimensions, olive-and-diamond paint and separate cream
layer as the basis. The [turn refinement record](animation/source-turn-refinement.md)
documents the texture, collar, outline, shadow, and cream layer.

From the repository root, capture one turn per output directory using the
[shared Godot launch rule](../../AGENTS.md#version-specific-verification).
Pass the same route ID to the capture and the compositor. The capture records
native entry, 45° and exit panels and the steered turn through tail clearance.
The compositor uses Pillow 10.1 or newer to build the four-panel comparison sheets.

```sh
route=down-left
output="$(mktemp -d "/tmp/foxtrot-${route}.XXXXXX")"
versions/foxtrot/tools/Launch-foxtrot.command --script res://tools/capture_source_milestone.gd -- "$output" "$route" &&
  python3 versions/foxtrot/tools/compose_source_turn_review.py "$output" --route "$route"
```

Route IDs are `down-left`, `down-right`, `right-down`, `left-down`,
`left-up`, `right-up`, `up-left`, and `up-right`. Check
`versions/foxtrot/.godot/logs/foxtrot.log` and review the native panels and
playback before reporting the result.

[The route catalog](game/sluice/sluice_turn_routes.gd) defines stable route IDs,
CLI names, and head facings. [Scene navigation](game/sluice/sluice_scene_flow.gd)
maps those routes to scenes and shortcuts. [Turn playback](game/sluice/sluice_turn_playback.gd)
owns the clock, steering queue, and head-cel timing. The [pose renderer](game/sluice/presentation/sluice_pose_renderer.gd)
owns the head registration, face animation, and shadow. [The turn body](game/sluice/presentation/body/route_body.gd)
supplies the rail geometry and artwork-specific neck contours. Debug and capture
use the same [steering scene](game/sluice/sluice_turn_demo.tscn).

See the [original-art steering milestones](archive/MILESTONES.md#original-art-steering-milestones)
for the earlier pose and route reviews.

## Code layout and verification

- `game/sluice/sluice_scene_flow.gd` owns the campaign paths and order.
  `play/sluice_forest_levels.gd` selects rules by scene path for the board
  and diagnostic shell. `play/sluice_map_layout.gd` owns geometry and
  `play/sluice_session.gd` advances the run. These paths are under `game/sluice/`.
- `game/sluice/play/sluice_game_core.gd` owns controls, HUD and camera.
  `sluice_game.gd` adds the artwork and uses the pose and effect adapters
  under `game/sluice/presentation/`.
- `game/sluice/routes/` contains the individual turn demo scenes used by Debug and capture.
- `debug/sluice/` contains the F5 workspace, viewport preview, comparisons, and PNG export.
- `archive/` contains runnable Moonwell scenes, earlier turn experiments, and the turn gallery.
- `tools/` contains the launcher, capture scripts, art preparation, and the archived animation factory.
- `tests/` contains [current checks](VERIFICATION.md#pick-checks-for-the-change)
  for Debug flow, the player package, campaign routes, portal traversal,
  steering, forage and snake artwork. Earlier checks live in `tests/archive/`.

From the repository root, run the graphical check for all eight routes:

```sh
versions/foxtrot/tools/Launch-foxtrot.command --script res://tests/check_sluice_flow.gd
```

It checks stepping, comparisons, and standalone steering for all eight
Debug demos. It also checks the **Game** button, the bandana **Next** and
level **Play** buttons, and the **F1** return to the last selected demo. Use
the native capture command above to check artwork registration, body shape,
shadow, cream, and tail clearance.

## Artwork and player package

The [Foxtrot art direction](art/ART-DIRECTION.md) lists the current door and
key, floor vortexes, and upright portals. The [native pixel standard](art/ART-DIRECTION.md#native-pixel-standard)
defines sprite registration, display scaling, and the artwork check.

- `game/sluice/art/` contains the live board, body paint, and registered sprites.
- `debug/sluice/art/` contains the source, static, and diagonal comparison plates.
- `art/source/` and `art/review/` retain original inputs, prompts, and review evidence.
- The [mechanism archive](archive/mechanisms/README.md) holds earlier artwork and galleries for historical review.

Debug and the standalone court use the repeating floor baked from the accepted Down → Left
floor painting. The [floor preparation script](tools/art_pipeline/prepare_sluice_repeating_floor.gd)
keeps the painted grout and moss together at the 62-pixel gameplay pitch.
Run it with the Foxtrot launcher and `--headless --script res://tools/art_pipeline/prepare_sluice_repeating_floor.gd`
after editing the source floor.

The [biome art script](tools/art_pipeline/prepare_sluice_biomes.gd) bakes the
legacy floors and perimeter masks, exit frames, shutters, shadows, and
crest glows at the same gameplay pitch.
Run it with the Foxtrot launcher and
`--headless --script res://tools/art_pipeline/prepare_sluice_biomes.gd`
to rebuild the textures.

The biome court uses a painted floor, exterior, and rim in
[`game/sluice/art/biomes/`](game/sluice/art/biomes/). The floor and exterior
wrap every eight cells. The rim follows playable edges and chasm banks and
wraps every four cells. See the [terrain art standard](art/ART-DIRECTION.md#biome-terrain)
for the bake and verification commands. The [campaign](art/source/biome-terrain-v2/)
and [court expansion](art/source/biome-terrain-expansion-v1/) sources include the
original atlases and exact ImageGen prompts.

The campaign registers authored ground paintings to the gameplay grid.
Start at the [working map artwork index](art/source/full-maps/README.md)
for each map's current composition, source revisions and bake links. The
[full-map art skill](.agents/skills/foxtrot-full-map-art/SKILL.md) covers
source design and registration.

The **Foxtrot Player** export opens the [bandana selector](game/startup/bandana/bandana_landing.tscn)
followed by the [level selector](game/startup/bandana/level_select.tscn).
The package excludes Debug, the eight turn demos, archive scenes, and art-production
content. Build a PCK from the repository root with Godot 4.6.

```sh
versions/foxtrot/tools/Launch-foxtrot.command --headless --editor --import --quit
versions/foxtrot/tools/Launch-foxtrot.command --headless --export-pack "Foxtrot Player" /tmp/foxtrot-player.pck
```

Run the PCK with a compatible Godot runtime. For an isolated smoke check, pass
`--path` with an empty directory, `--main-pack /tmp/foxtrot-player.pck`, and the
absolute path to `tests/check_player_pack.gd` with `--script`. The Foxtrot
launcher defaults to the source project, where resource lookups can also see
unpacked scenes. The headless check verifies the selector and packed maps.
With a renderer, it also exercises steering, fruit, growth, pause, restart,
and collisions. A standalone application requires the matching Godot
export templates and platform packaging.

## Web playtest

The **Foxtrot Web** export opens the same bandana selector and board in a browser.
It supports touch, mouse, and keyboard controls and requires WebAssembly and WebGL 2.
The single-threaded build runs on static hosting such as GitHub Pages.

### Installable mobile playtest

The Pages build also exports **Foxtrot Mobile Web** at `/sinaps/foxtrot/mobile/`.
It supports high-density displays and uses larger run-result text. Its
low-power profile uses fewer snake mesh sections and skips decorative floor
mist. All four playtest levels, touch steering, portal animations, and vortex terrain
distortion are available in the mobile build. Launch the native player with
`-- --low-power` to use the same gameplay profile on a low-power computer.
See the [60 FPS release check](VERIFICATION.md#60-fps-release-check) for
on-device performance measurements.

Open the mobile URL over HTTPS and use **Add to Home Screen** on iOS or **Install
app** in a supported Android browser. After the first online launch finishes
caching the game, the app can start offline. To preview the installable build
locally, use the Pages build commands below and open
[Foxtrot Mobile Web](http://127.0.0.1:8000/sinaps/foxtrot/mobile/) on the same
computer. Testing installation from a separate phone requires an HTTPS host.

### Live local preview

With Godot 4.6.3 and its matching web export template installed, run this
from the repository root outside the restricted sandbox:

```sh
python3 versions/foxtrot/tools/serve-web.py
```

Open [the live Foxtrot preview](http://127.0.0.1:8001/sinaps/foxtrot/).
Keep the command running while you edit. Saving game code, scenes, assets or
the web shell rebuilds the game and refreshes open tabs after a successful
export. Each refresh starts a new run. If a build fails, check the terminal
for the error. The browser keeps serving the last successful build.
Use `--port` to choose another port or **Ctrl+C** to stop the server.

### Build for Pages

With Godot 4.6.3 and its matching export templates installed, build and serve
the site from the repository root. Run the build outside the restricted sandbox.
Use a fresh output directory every time.

```sh
preview="$(mktemp -d /tmp/sinaps-web.XXXXXX)"
versions/foxtrot/tools/build-pages.sh "$preview/sinaps"
python3 -m http.server 8000 --bind 127.0.0.1 --directory "$preview"
```

Visit [the local Foxtrot build](http://127.0.0.1:8000/sinaps/foxtrot/), or open
`/sinaps/` to follow the redirect to the current version.

Publish the entire output directory together. Each export gives its game files
release-specific names. On page load or reload, Foxtrot checks `release.txt`
for the current release before starting the game.

Pushes to `codex/foxtrot-full-repo` run the
[source and gameplay checks](../../.github/workflows/deploy-pages.yml).
After they pass, the
[Pages workflow](https://github.com/alexandrehebert/sinaps/blob/master/.github/workflows/publish-foxtrot-playtest.yml)
on `master` publishes Foxtrot and the playable Alpha, Beta and Charlie builds
from the checked commit if it is still the release branch tip. The site records
that SHA in `foxtrot/source.txt`. To publish
manually, run **Check Foxtrot Pages source** on `codex/foxtrot-full-repo` from
GitHub Actions. A successful run triggers the same publishing workflow.
The [version index](../README.md) links to each published game.

## Archive

The [prototype archive](archive/README.md) indexes runnable Moonwell and
turn studies, earlier artwork, and historical review instructions. The
[prototype milestones](archive/MILESTONES.md) record how those experiments
led to the current build.
