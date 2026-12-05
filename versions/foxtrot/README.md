# SINAPS Foxtrot

Foxtrot is a separate Godot prototype. Use its [prototype plan](PLAN.md) and
the run and review checks below. The SINAPS delivery skill, factory baseline,
mandatory history entry and local factory gate apply only to Epsilon.

The project lives at `versions/foxtrot/`. The two earlier standalone sprite
packages are preserved in the [art archive](art/archive/README.md).

## Current Godot build

Open `versions/foxtrot/project.godot` and press **F5**, then choose **Game**
to open the bandana selector. The player package opens the selector after
loading. Choose a snake and press **Next**. Choose a level on the second
screen and press **Play**. Use **Back** on the level screen to revisit
the bandana picker. **Levels** or **Esc** during play opens the level screen.
Gold, the original olive-and-diamond Charlie, appears first and is preselected for
new players. Foxtrot remembers the last choice you played with. Coral has
rose-colored scales and dark saddles, Azure has a
slate-blue back with pale chevrons, and Ivory has a lavender back with pale speckles.
Each wears the matching plain bandana. See the
[character art and sprite review](art/review/bandana-personalities-v1/README.md).
Touch or left-click the faint joystick marker outside the board, then drag to
start and steer. You can start a drag anywhere in the game. Release to hide
the active joystick. **Arrow keys** and **WASD** steer and tilt the joystick
marker while the key is held. **Space** pauses and **R** restarts.
Collect fruit to score and grow. Hitting the wall or your body brings up
**Game Over** with the cause of the crash. Filling the board wins. Click, tap,
or press **R** after the run ends to play again.

The level selector lists four levels. After clearing any of the first three,
choose **Next Level** to continue with the same bandana. Their exits sit
just beyond the north edge, centered on the board or destination platform.

1. **First Bites** starts with food on three marked floor tiles.
   Eat all three in any order to lift the keyless exit shutter.
   Enter the open door from below.
2. **The Key** has one key on the floor. Pick it up and carry it to the exit.
3. **Portal Crossing** puts the key and exit on the far side of a gap. Take the
   blue floor portal to reach that platform, then collect the key and use the door.
4. **Vortex Riff** is the existing 36 × 7 corridor. The camera follows Charlie
   along the stone arrows to the blue vortex, then to the key and exit.

The four levels take place in Forest, Desert, Snow, and Volcanic biomes,
respectively. A timber arch, sandstone gate, ice crown, and basalt arch
match the terrain and scenery around each level.

Charlie grabs the key in his mouth and carries it teeth-first
as he turns. While carrying it, Charlie crushes food into scattered pixels.
Startled insects flee and fade out. In Vortex Riff each spawn rolls a random
forage type. Encounters while carrying the key
spawn a new pickup without adding points or length. Steer into the locked door
and Charlie pulls back, hops forward to insert the key, then jiggles it and
jumps through the open doorway.

Enter the blue floor vortex from any steering direction to emerge from amber.
When Charlie approaches the amber exit on foot, it contracts to a ring of
embers he can walk across. It reopens once Charlie and his tail move away,
and stays open throughout a crossing from blue. Enable **Bidirectional Vortices**
on the game scene to make both pools usable as entrances, as in the compact
floor-vortex playtest.
Portal Crossing uses snowstorms with blue and red cores and leaves a ring of
frost when the outlet closes. Vortex Riff uses molten vents rimmed with
fractured basalt. The Desert biome also has a windblown sand pair for levels
that use floor vortices.

The current stretches Charlie and nearby props toward the vortex while their
anchors stay in place, and food stays clear of portal tiles. Charlie follows the
whirl, breaks into pixels at the center, and reassembles at the other pool.
Choose a direction during the dive to steer out. Turns buffered after
Charlie surfaces apply on the next tile.

The snake uses **Quick glide** in Game, moving faster at the start of each
cell and easing into the next. The snake and its trail stay on the board as
you chain turns. From a development launch, **F1** returns to Debug with the
previously selected turn demo.

## Debug controls

Choose **Play upright portals** in Debug to play the large board with
the frameless blue and orange arches. Enter the blue portal from below or either side to
emerge southbound from orange. **F1** returns to the selected turn demo.
The [standalone Sluice court](game/sluice/play/sluice_game.tscn) uses the same arches on the 11 × 11 board.
**Play large map** switches the Debug workspace to the floor-portal board.
The [compact playtest launcher](tools/Launch-compact-portal-playtest.command)
opens the standalone Sluice court directly.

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
- Choose **Play large map** or press **F2** to play the full **11 × 8** board inside Debug.
  Collect fruit to grow, pick up the floor key, and steer into the locked
  door to open it and finish the run. **F1** returns to the selected Debug turn.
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

Right → Up reuses the current Right, Up-right and Up head layers. Its
[diagonal](debug/sluice/art/up-right-artwork.png) and
[straight Up](debug/sluice/art/up-east-lane-artwork.png)
reference plates were composed at 1× using the current body paint and head
layers, with the upward exit on the right lane.

Up → Left and Up → Right use the same registered Up and profile heads.
Their [Up → Left diagonal plate](debug/sluice/art/from-up-left-artwork.png)
and [Up → Right diagonal plate](debug/sluice/art/from-up-right-artwork.png)
show the incoming vertical body at 1×. Each approach reaches the upper row
through the same quarter-turn geometry used in the other routes.

[Rounded jaw join and four-panel comparisons for the initial five turns](art/review/sluice-rounded-jaw-v1/README.md).
The [downward collar check](art/review/sluice-turn-collar-v1/README.md)
shows the original raised approach and the updated transition through the bend.
The [previous head grid](art/review/sluice-current-heads-v1/README.md)
records the generation and head placement baseline.
The same eight registered heads have [food-attack sprite variants](archive/art/runtime/sluice-current-food-attack-v1/README.md).
The [Right and Down-right knot retouch](art/review/sluice-current-knots-v1/README.md)
documents the ties carried forward into this build.
The [same five turns before the head update](art/review/sluice-current-five-turns-v1/README.md)
record the body and motion baseline.

## Code layout and verification

- `game/sluice/play/` contains the continuous board, gameplay session, and snake renderer.
- `game/sluice/routes/` contains the individual turn demo scenes used by Debug and capture.
- `debug/sluice/` contains the F5 workspace, viewport preview, comparisons, and PNG export.
- `archive/` contains runnable Moonwell scenes, earlier turn experiments, and the turn gallery.
- `tools/` contains the launcher, capture scripts, art preparation, and the archived animation factory.
- `tests/` contains the current route flow check and archived gameplay and rig checks.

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
key, floor vortexes, and upright portals. Use those live assets and scenes
for mechanism artwork and reviews.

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
campaign floors, perimeter scenery, exit frames, shutters, shadows, and crest
glows at the same gameplay pitch.
Run it with the Foxtrot launcher and
`--headless --script res://tools/art_pipeline/prepare_sluice_biomes.gd`
to rebuild the textures.

The **Foxtrot Player** export opens the [bandana selector](game/startup/bandana/bandana_landing.tscn)
followed by the [level selector](game/startup/bandana/level_select.tscn).
Choose [First Bites](game/sluice/play/sluice_first_bites.tscn),
[The Key](game/sluice/play/sluice_key_level.tscn),
[Portal Crossing](game/sluice/play/sluice_portal_crossing.tscn), or
[Vortex Riff](game/sluice/play/sluice_vortex_pass.tscn).
The package excludes Debug, the eight turn demos, archive scenes, and art-production
content. Build a PCK from the repository root with Godot 4.6.

```sh
versions/foxtrot/tools/Launch-foxtrot.command --headless --editor --import --quit
versions/foxtrot/tools/Launch-foxtrot.command --headless --export-pack "Foxtrot Player" /tmp/foxtrot-player.pck
```

Run the PCK with a compatible Godot runtime. For an isolated smoke check, pass
`--main-pack /tmp/foxtrot-player.pck` and the absolute path to
`tests/check_player_pack.gd` with `--script`. The check drives successive turns,
verifies the scene and snake stay in place, and exercises fruit, growth, pause,
restart, and collisions. A standalone application requires the matching Godot
export templates and platform packaging.

## Web playtest

The **Foxtrot Web** export opens the same bandana selector and board in a browser.
It supports touch, mouse, and keyboard controls and requires WebAssembly and WebGL 2.
The single-threaded build runs on static hosting such as GitHub Pages.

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

Pushes to `codex/foxtrot-full-repo` automatically publish Foxtrot to
[GitHub Pages](https://alexandrehebert.github.io/sinaps/foxtrot/). The
[source check](../../.github/workflows/deploy-pages.yml) triggers the
[Pages workflow](https://github.com/alexandrehebert/sinaps/blob/master/.github/workflows/publish-foxtrot-playtest.yml)
on `master`. That workflow builds the latest source branch revision and records
its commit in `foxtrot/source.txt`. You can also run it manually from `master`.

## Archive

The [twelve-pose East → South → West replay](archive/turn_studies/sluice_twelve_pose_turns.tscn),
the [original eight-direction head experiments](art/review/sluice-initial-heads-live-v2/four-panel-comparison.png),
and Moonwell are archived studies. Open an archived scene explicitly with
**F6** or pass its scene path to the launcher.

[Full-snake artwork on the fixed grid](art/review/sluice-b-full-snake-turns-v23/README.md) ·
[Earlier centered artwork study](art/review/sluice-b-full-snake-turns-v22/README.md) ·
[Full-snake artwork for all eight turns](art/review/sluice-b-full-snake-turns-v21/README.md) ·
[Painted outline and native pixels](animation/east-to-south-painted-edge-v20-review.md) ·
[Full-snake artwork in Godot](animation/east-to-south-full-turn-art-v19-review.md) ·
[Stable bandana flap through the second turn](animation/east-to-south-bandana-v18-review.md) ·
[Matching neck profiles and broader triangle](animation/east-to-south-bandana-v16-review.md) ·
[Compact bandana knot](animation/east-to-south-knot-v15-review.md) ·
[Matching knot in both profiles](animation/east-to-south-knot-v14-review.md) ·
[Earlier west-facing knot reveal](animation/east-to-south-knot-v13-review.md) ·
[Outlined bandana and west-facing fit](animation/east-to-south-bandana-v12-review.md) ·
[Earlier fitted bandana study](animation/east-to-south-bandana-v11-review.md) ·
[Three- and five-pose comparison](animation/east-to-south-cadence-v10-review.md) ·
[Original half-resolution sprite drawings](animation/east-to-south-original-pixels-v9-review.md) ·
[Earlier pixel-cluster study](animation/east-to-south-pixel-clusters-v8-review.md) ·
[Chin outline review](animation/east-to-south-chin-rim-v7-review.md) ·
[Half-resolution trial](animation/east-to-south-half-resolution-v1-review.md)

### Archived twelve-pose animation tools

The [animation factory](animation/README.md) plans twelve-key grid turns,
registers individual drawings, and captures the same poses and timed motion
from the native Godot viewport. The [pilot evidence](animation/README.md#pilot-evidence)
covers east → south and the shared south → west handoff.

## Earlier textured east-to-south turn

Open [archive/turn_studies/live_sluice_turn.tscn](archive/turn_studies/live_sluice_turn.tscn) and press **F6**. The
source-painted board is fixed. A 312-pixel body
follows the rounded grid lane with the scales attached to the skin.
The head and bandana use five key drawings, including distinct 22.5° and
67.5° views, with 61 total sprites. The head faces the direction of travel.

The live contact shadow samples the head and belly paint from all six
approved poses. It interpolates between those samples and continues beneath
the scarf as the head turns.

The left and right arrows step through the motion at 120 steps per second,
Space pauses, and R replays.

- [Five head directions in Godot](art/review/sluice-b-textured-turn-v3/five-head-directions.png)
- [Artwork and live contact shadows](art/review/sluice-b-contact-shadow-v2/reference-and-live.png)
- [Updated live turn](art/review/sluice-b-textured-turn-v3/live-turn.mp4)
- [All six approved poses](art/review/sluice-b-exact-poses-v2/six-poses.png)

## Alternate turn with eased motion

Open [archive/turn_studies/natural_sluice_turn.tscn](archive/turn_studies/natural_sluice_turn.tscn) and press **F6**,
or run `versions/foxtrot/tools/Launch-foxtrot.command res://archive/turn_studies/natural_sluice_turn.tscn`.
It uses the same art and tile lanes. The snake starts gently, slows as the
bend tightens, and settles as it reaches the exit. The head starts looking
around the corner while the neck is still on the straight lane. The body
keeps its length. Press **G** to toggle the rail and arrows. Cyan shows
travel and gold shows gaze. All five key views use a single turn sheet
registered to one neck socket at the same scale.

- [Cleaned-up neck in the vertical pose](art/review/sluice-b-natural-turn-v5/vertical-clean.png)
- [Redrawn turn with gaze and travel guides](art/review/sluice-b-natural-turn-v4/live-turn-guides.mp4)
- [Previous guided turn](art/review/sluice-b-natural-turn-v3/live-turn-guides.mp4)
- [Native capture with anticipatory gaze](art/review/sluice-b-natural-turn-v2/live-turn.mp4)
- [First alternate turn](art/review/sluice-b-natural-turn-v1/live-turn.mp4)

## South-to-west corner

Open [archive/turn_studies/sluice_south_west_turn.tscn](archive/turn_studies/sluice_south_west_turn.tscn) and press **F6**,
or run `versions/foxtrot/tools/Launch-foxtrot.command res://archive/turn_studies/sluice_south_west_turn.tscn`.
This standalone preview uses the same board, body texture, pixel scale, and
guide controls. The opening head pose uses the approved south-facing sprite.
Four new drawings carry the head to west at 22.5° intervals, with 61 yaw cels
after interpolation. Every pose shares the neck socket. The knot tucks behind
the jaw while the drape remains visible.

The body rises into the bandana as it turns west, with the white belly along
the lower edge. The rail guides still show the ground path.

- [Full guided Godot capture](art/review/sluice-b-south-west-v2/live-turn-guides.mp4)
- [West-facing neck without guides](art/review/sluice-b-south-west-v2/west-neck-clean.png)
- [First guided capture](art/review/sluice-b-south-west-v1/live-turn-guides.mp4)
- [Source drawing](art/source/sluice-b-south-west-head-turn-v1.png) and [generation prompts](art/source/sluice-b-south-west-head-turn-v1-prompt.txt)
- [Palette-matched runtime sheet](archive/art/runtime/sluice-b-south-west-turn-v2.png) and [registration tool](tools/art_pipeline/prepare_sluice_south_west_turn.gd)
- [West-facing palette before and after in Godot](art/review/sluice-b-west-palette-v1/palette-before-after.png)

## Two continuous turns

Open [archive/turn_studies/sluice_two_turns.tscn](archive/turn_studies/sluice_two_turns.tscn) and press **F6**, or run
`versions/foxtrot/tools/Launch-foxtrot.command res://archive/turn_studies/sluice_two_turns.tscn`.
The route plays east → south → west in one run on the same grid. The two
head strips meet at the same south-facing cel. The guides are on by default.
The body rounds upward into each side-profile bandana. The scale texture
accounts for the longer outside of each bend. The belly stripe keeps its
painted colors and narrows toward the outline as the body turns away.

During the south-to-west turn, the end of the body follows the bandana inward
as the head looks ahead. The west-facing upper neck rises into the head outline.
Each quarter turn blends paint across the full interval between its registered
poses and uses 121 runtime yaw cels to reduce abrupt sprite changes.
The gaze eases into its look-ahead limit. The intermediate cels sample the
paint between source pixels and retain a hard outline at game resolution.

- [Full guided Godot capture with eased head rotation](art/review/sluice-b-two-turns-v6/live-turns-guides.mp4)
- [South-to-west neck close-ups](art/review/sluice-b-two-turns-v4/west-neck-sequence.png)
- [Straight west-facing neck width comparison](art/review/sluice-b-west-width-v1/west-width-comparison.png)
- [Earlier guided capture with the rounded west-facing shoulder](art/review/sluice-b-west-width-v2/live-turns-guides.mp4)
- [Rounded west-facing shoulder close-up](art/review/sluice-b-west-width-v2/godot-west.png)
- [Neck and belly taper close-up](art/review/sluice-b-two-turns-v3/neck-and-belly-closeups.png)
- [Generated target and prior Godot profile frames](art/review/sluice-b-two-turns-v2/target-vs-godot.png)
- [Original two-turn capture](art/review/sluice-b-two-turns-v1/live-turns-guides.mp4)

## Six artwork poses per turn

Open [archive/turn_studies/sluice_six_pose_turns.tscn](archive/turn_studies/sluice_six_pose_turns.tscn) and press **F6**.
Each quarter turn registers six drawings at 0°, 18°, 36°, 54°, 72°, and 90°
relative to its entry direction. Four new drawings sit between each pair of
approved endpoints, and both turns share one south-facing sprite. The body
uses the same continuous grid route as the preceding preview.

- [Both sets of registered artwork](art/review/sluice-b-six-poses-v1/six-poses-per-turn.png)
- [Guided Godot playback](art/review/sluice-b-six-poses-v1/live-turns-guides.mp4)
- [East-to-south generation prompt](art/source/sluice-b-east-six-pose-drawings-v1-prompt.txt)
- [South-to-west generation prompt](art/source/sluice-b-west-six-pose-drawings-v1-prompt.txt)

## Twelve artwork poses per turn

[Even-outline held artwork](animation/east-to-south-crown-rim-v6-review.md) is the
full-resolution comparison. The description and captures below document the
[morphed v1 scene](archive/turn_studies/sluice_twelve_pose_turns_morphed_v1.tscn).
Each turn has ten new intermediate drawings, the two approved endpoints,
and 166 total runtime sprites. Both turns share the south-facing drawing.
The eye landmarks align to the painted irises. The east-to-south face shifts
toward the south lane while the bandana stays seated at the same neck socket.
High-contrast facial details favor one drawing during interpolation.

- [All artwork poses](art/review/sluice-b-twelve-poses-v1/twelve-poses-per-turn.png)
- [Guided Godot playback with the head aligned to the grid](art/review/sluice-b-twelve-poses-v3/live-turns-guides.mp4)
- [Grid alignment before and after](art/review/sluice-b-twelve-poses-v3/grid-alignment-before-after.png)
- [Previous Godot playback with corrected eye landmarks](art/review/sluice-b-twelve-poses-v2/live-turns-guides.mp4)
- [Original twelve-pose playback](art/review/sluice-b-twelve-poses-v1/live-turns-guides.mp4)
- [East-to-south source](art/source/sluice-b-east-twelve-pose-drawings-v1.png) and [prompt](art/source/sluice-b-east-twelve-pose-drawings-v1-prompt.txt)
- [South-to-west source](art/source/sluice-b-west-twelve-pose-drawings-v1.png) and [prompt](art/source/sluice-b-west-twelve-pose-drawings-v1-prompt.txt)

### Artwork and Godot pose review

The review sheets show all twelve source paintings beside their live Godot
poses for each corner. Both panels share the body position, board, and
crop. The left panel places the original registered artwork at its assigned
angle. The right panel shows the current runtime placement, including the
east-to-south registration offsets and the live knot layer. Gold marks gaze,
cyan marks travel, and the white dot marks the neck socket.

- [East to south, all twelve pairs](art/review/sluice-b-pose-check-v1/east-to-south.png)
- [South to west, all twelve pairs](art/review/sluice-b-pose-check-v1/south-to-west.png)
- [Exact pose, angle, and socket index](art/review/sluice-b-pose-check-v1/pose-index.json)

To regenerate the sheets, launch Godot graphically with
`versions/foxtrot/tools/Launch-foxtrot.command --script res://tools/capture/capture_sluice_pose_review.gd -- "/absolute/output/directory"`.

### East-to-south poses 9–11 redraw

The earlier revision tested three guide-based drawings with uniform resizing
to preserve their original proportions. The artwork and live capture use the
same crop and body pose.

- [Guide cards used to generate the artwork](art/source/sluice-b-east-09-11-guide-v1.png)
- [Three artwork and Godot comparisons](art/review/sluice-b-east-09-11-v2/east-poses-09-11.png)
- [Full east-to-south turn](art/review/sluice-b-east-09-11-v2/east-to-south-guides.mp4)
- [Generation prompts](art/source/sluice-b-east-09-11-prompt.txt)

### East-to-south poses 7–10 redraw

Poses 7–10 were painted together between the retained poses 6 and 11.
The far eye comes into view and the nose moves toward the center in order.

- [Guides](art/source/sluice-b-east-07-10-guide-v1.png) and [endpoint references](art/source/sluice-b-east-07-10-endpoints-v1.png)
- [Generated artwork](art/source/sluice-b-east-07-10-drawings-v1.png) and [prompt](art/source/sluice-b-east-07-10-prompt.txt)
- [Four artwork and Godot comparisons](art/review/sluice-b-east-07-10-v1/east-poses-07-10.png)
- [Full east-to-south turn](art/review/sluice-b-east-07-10-v1/east-to-south-guides.mp4)

### East-to-south exit order

Open [archive/turn_studies/sluice_east_redraw_review.tscn](archive/turn_studies/sluice_east_redraw_review.tscn) and press
**F6**. The two near-south drawings are ordered by their nose offset and
positioned at the neck socket with whole-pixel translations.
The flipbook displays one original artwork cel per video frame on a fixed
grid, with the earlier order on the left and the corrected order on the right.

- [Sprite-only flipbook](art/review/sluice-b-east-exit-order-v1/sprite-flipbook.mp4)
- [Full east-to-south turn in Godot](art/review/sluice-b-east-exit-order-v1/east-to-south-guides.mp4)

## Moonwell gameplay archive

Foxtrot's original Moonwell prototype is a playable 12 × 9 Snake board with
a deterministic replay. Open [archive/moonwell/moonwell_original.tscn](archive/moonwell/moonwell_original.tscn)
and press F6, or run
`versions/foxtrot/tools/Launch-foxtrot.command --resolution 960x600 res://archive/moonwell/moonwell_original.tscn`.
The painted variant is available in [archive/moonwell/moonwell_painted.tscn](archive/moonwell/moonwell_painted.tscn).
See the [architecture decision](../../docs/decisions/0005-foxtrot-snake.md) and the
[throat wrap decision](../../docs/decisions/0007-foxtrot-throat-wrap.md).

| Control | Action |
| --- | --- |
| Arrows or WASD | Steer and take over from the replay |
| R | Start or restart a player round |
| T | Restart the replay |
| Space | Pause or resume |
| B | Toggle Charlie’s bandana |

Swipe steering is implemented. Physical touch devices are still to be checked.

## Bandana review

- [Slow East → North → West turn](art/review/flank-drape-v2/slow-turn.mp4) and [matched profile](art/review/flank-drape-v2/slow-turn.png).
- [Earlier fit at the first fruit bite](art/review/throat-wrap-v2/fruit-bite.mp4) and [matched contact still](art/review/throat-wrap-v2/fruit-bite.png).
- [Original twelve-second art reference](art/review/moonwell-replay-v3.mp4).

## Painted variant archive

- [Gameplay replay](art/review/moonwell-replay-v5.mp4) and [gameplay still](art/review/moonwell-gameplay-v5.png).
- [Raised approach, dip, contact and recovery](art/review/charlie-plunge-v5.png), captured from one fruit pickup.
- [Eight runtime headings](art/review/charlie-runtime-directions-v5.png), clockwise from East, with East at the top left.
- [Dressed and bare sprite preparation](art/review/charlie-painted-source-v1.png) and [runtime bandana comparison](art/review/bandana-fit-v5.png).
- [Original Moonwell concept](art/source/charlie-moonwell-concept-v1.png) and [prompt](art/source/charlie-moonwell-concept-v1.txt).
- [Original turnaround](art/source/charlie-turnaround-guide-v1.png) and [prompt](art/source/charlie-turnaround-guide-v1.txt). The eight runtime heads and their cloth layers are cut from this image. The moving body uses scale and scute paint from the original Moonwell concept.
- [Original clearing plate](art/source/moonwell-plate-v1.png), [prompt](art/source/moonwell-plate-v1.txt), and [registered runtime plate](archive/art/runtime/moonwell-plate-v1.png).
- [Prototype plan](PLAN.md) and [painted revision delivery record](../../history/changes/foxtrot-02-painted-plunge.md).

## Neutral B chronological turn reference

Open [archive/turn_gallery/turn_reference.tscn](archive/turn_gallery/turn_reference.tscn) in Godot and press F6, or run
`versions/foxtrot/tools/Launch-foxtrot.command res://archive/turn_gallery/turn_reference.tscn`. Every turn
has 97 poses at one native pixel of rail travel per step. The left and right
arrows step through frames. Up and down select a turn. Space pauses, R
replays, B toggles the cloth, G marks the five cells, and A marks the
right-hand triangle anchor in amber and the left-hand knot anchor in cyan.

[Turn sheets, indexed poses and playback](art/review/sluice-b-turn-reference-v1/README.md)

## Exact source pose archive

The [reference pose playback](art/review/sluice-b-exact-poses-v2/reference-pose-playback.mp4)
was recorded by rendering Godot’s [exact pose scene](archive/exact_pose/exact_pose_review.tscn)
and stepping through its poses for capture. The [source comparison](art/review/sluice-b-exact-poses-v2/pixel-verification.json)
covers all six panel interiors. Open the exact pose scene directly to review its original plates.

## Neutral B procedural turn gallery

The turn gallery is a Godot rehearsal scene for the raised green snake in the
[approved six-pose reference](art/source/sluice-b-grid-reference-v1.png). It
plays all eight quarter turns with five occupied cells. Open
[archive/turn_gallery/turn_gallery.tscn](archive/turn_gallery/turn_gallery.tscn) in Godot and press F6, or run
`versions/foxtrot/tools/Launch-foxtrot.command res://archive/turn_gallery/turn_gallery.tscn` from the repository root.

The left and right arrows choose a turn, Space pauses, and R replays the current
turn. B toggles the bandana and G highlights the five occupied cells.
The [slow-motion reel](art/review/sluice-b-jaw-fit-v1/all-eight-turns.mp4) and
[exit poses](art/review/sluice-b-jaw-fit-v1/exit-poses.png) show native Godot captures.
The [profile comparison](art/review/sluice-b-jaw-fit-v1/profile-comparison.png)
pairs the reference on the left with the native render on the right at the
same tile pitch. The body uses sampled green and gold paint from the reference,
and the scarf wraps directly behind the jaw.
