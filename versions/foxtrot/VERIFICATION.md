# Verify Foxtrot changes

## Identify the build and scene

| What the player opened | Entry point |
| --- | --- |
| Godot **F5** | [Full Debug workspace](debug/sluice/sluice_debug.tscn). **Game** opens the bandana and level selectors. **F1** returns to the selected Debug turn. |
| Godot **F6**, standalone court, or a direct scene launch | Check the actual scene path. The [Biome Court scene](game/sluice/play/sluice_game.tscn) also has a [standalone launcher](tools/Launch-compact-portal-playtest.command). |
| Exported player or either Web preset | [Bandana selector](game/startup/bandana/bandana_landing.tscn), then the level selector. Confirm the preset and selected level. |

For a screenshot or report from an existing run, identify the scene, level
or Court biome, and whether it came from native Debug, a standalone player,
or Web. Restarting a level with **R** resets the current process. Relaunch
the native process after source changes, or rebuild and reload the Web export.
The [local watch preview](README.md#live-local-preview) keeps serving its last
successful export if a rebuild fails. For a published build, compare the live
`foxtrot/source.txt` with the expected commit and check `release.txt` if the
browser still loads an older export. For an installed mobile PWA, also
verify the service worker update and offline reload after caching.

## Pick checks for the change

Use the [Foxtrot Python environment](README.md#python-tooling) for Python
checks. From the repository root, replace `python3` in older recipes with
`versions/foxtrot/.venv/bin/python`; each agent shell call needs the explicit
path rather than an activation from a previous call.

Run Godot outside the restricted sandbox using the [Foxtrot launcher](tools/Launch-foxtrot.command).
Use `--headless` for supported imports, exports and scripted checks. Rendered
checks need a setup that leaves the user's desktop undisturbed, unless a visible
run was explicitly requested. The launcher writes to `.godot/logs/foxtrot.log`
inside Foxtrot. Inspect the log and exit status for each run before another
invocation replaces the log. Check shader compiler, import and missing-resource
diagnostics even if a gameplay assertion prints a pass.

Direct Debug launches of First Bites, The Key and Portal Crossing install Autumn scenery. For [The Key](art/source/full-maps/autumn-sanctuary-v1/key-garden/README.md), verify the seal meets the insertion marker, both lanterns brighten on pickup, the floor light clears and the passage stays free of canopy.
The traversal test previously expected campaign textures in those scenes. Check
the registered Autumn floor and gate at the root, then check the original floor
and shutter in an embedded instance. Forest registration previously ran the
campaign channel check against the Debug river replacement. Keep that test
under an embedded host and check all three root scenes in portal traversal.
The flattened Debug painting moved fallen leaves with the canopy because the wind shader selected pixels by color. Run `check_maple_composition` for sprite ownership, shared ground depth, pale outline residue, gate root clearance, anchors and panel travel. Group-based drawing put rocks on crowns and cropped posts left visible seams. Inspect the [depth and silhouette review](art/source/full-maps/autumn-sanctuary-v1/maple-kit/README.md#depth-and-silhouette-review) after each extraction. Run `check_maple_wind` with a renderer to prove visible leaves remain fixed as the crowns move and disappear when their own layer is hidden.

For First Bites, compare the [scene and approved painting](art/source/full-maps/autumn-sanctuary-v1/maple-kit/README.md)
at 1× and in the maximized launcher. Check that each bite leaves one empty
stone, the panels retract after the third bite and restart restores the scene.

The macOS Debug launcher once loaded a repacked Autumn catalog with an older
imported texture. The gate split and fruit sat on foliage even though the
anchors passed. After repacking, launch First Bites with `--debug` without
an editor scan. Verify that the launcher refreshes the stale atlas once,
then skips the import on relaunch. Inspect all three stone altars and the
continuous arch around the closed panels.

Run the [verification runner](tools/verify.py) outside the restricted sandbox
for a headless import, portal traversal, the Forest campaign, Forest artwork
anchor registration, authored layout markers and export roots, fixed
First Bites altar positions, forage entrances,
frame-budget classification, steering corrections, snake motion and mesh
sampling, bite facings, snake
personalities and Debug startup, plus
rendered greybox grid and snake, First Bites foliage, the Forest long-body depth comparison,
Portal Crossing overlap and tail clearance, and Jade Galleries regressions.
GitHub runs this suite on
Foxtrot pull requests, release-branch pushes, and manual runs of **Check
Foxtrot Pages source**. The source-art checks run in the same workflow.

```sh
versions/foxtrot/.venv/bin/python versions/foxtrot/tools/verify.py
```

The rendered checks use Xvfb and software OpenGL on Linux. On a machine without
Xvfb, pass `--headless-only` to run the import and scripted checks. The runner
prints the evidence directory and saves the source revision, dirty-worktree
status and a separate log per check. It saves full frames for rendered overlap
assertion failures when a frame is available. Use `--output` to choose a new
directory. GitHub Actions uploads this directory as `foxtrot-verification`.

**Pages source checks.** The sparse checkout previously included the v2 Forest
door sources while the door check required v3. When changing an art check's
dependencies, run the source checks against a fresh checkout using the
workflow's sparse paths.

**Pages revision check.** Pages previously checked out the moving release
branch, so a successful run for one commit could publish a later commit.
The publisher checks out the triggering run's head SHA and checks `HEAD`
before building. It also verifies each required job's latest result through
the triggering attempt. Overall success previously allowed older push runs
with skipped gameplay to qualify. For a partial rerun, a required job can
carry forward a successful result from an earlier attempt of the same run.

An older check can finish after a newer release. Before deploying, Pages
compares the checked SHA with the live release branch tip inside the serialized
publishing workflow. Superseded commits are skipped even if the newer tip's
checks are pending or failed. Test with two successive release-branch pushes
whose checks finish out of order, and compare the approved checkout and
`foxtrot/source.txt`. Also test a successful legacy run with skipped gameplay
and a partial rerun with both required jobs passing for the same SHA. Pushes and
manual source-check runs use the same gate. Failed runs and pull-request runs
cannot publish.
GitHub loads the publishing workflow from the default branch. Install the
updated workflow files there before enabling the release-branch flow. The
release branch also needs the updated source workflow to run both jobs.

The First Bites foliage check changed its success message when the foreground
sprites replaced the previous foliage path. The runner must match the current
check's pass marker; otherwise a successful rendered check is reported as a
failure. Verify both together when changing that message.

**Debug art reload.** Directly reloaded PNGs previously skipped Godot's
`fix_alpha_border` import processing, changing partially transparent paving
pixels even when the artwork was unchanged. Keep the reload preprocessing
consistent with the Debug textures' import settings and run the rendered
eight-turn flow's unchanged-art pixel comparison when those settings change.

**Player pack smoke check.** The check previously required every Forest map
to have a `ground_painting` and looked for an old `Board/Scenery` node. The
current maps use a shared repeatable floor, with channel textures only on
Portal Crossing and Vortex Riff, and `Board/ForestScenery` contains both
regular and foreground sprites. Run the isolated packed check after changing
map materials or scenery structure; update its assertions to match the
actual rendering contract without dropping packed-resource coverage.
The scene-based presets omitted the extracted vortex rail pose script until
it was listed in each preset's include filter. The source export-root check
requires that explicit entry. Verify the actual packs from an isolated
directory whenever adding a dependency outside the existing include paths.
The universal macOS export also requires ETC2/ASTC imports. A missing matching
template and disabled imports previously prevented the app export even
though its PCK smoke passed. Check the actual app export as well as the PCK;
retain both architectures. To boot an exported app through the launcher
without the path override disabled in release binaries:

```sh
FOXTROT_EXPORTED_APP=1 GODOT_BIN="/absolute/path/to/SINAPS.app/Contents/MacOS/sinaps" \
  versions/foxtrot/tools/Launch-foxtrot.command --headless --verbose --quit-after 60
```

Check the log for the landing scene and errors. A headless boot does not
verify native rendered input, device performance, signing or notarization.

**First Bites greybox.** The development-only preview overlays diagnostic
shapes on the ordinary session; it does not yet replace the artwork renderer.
[Gameplay parity](tests/check_first_bites_greybox.gd) compares a fixed winning
route with the normal scene, switches presentation during the run, and checks
restart. For visual changes, also render the debug scene and compare both
views, movement, pickups and exit states. Headless checks do not prove the
overlay is legible or that all input and viewport cases work.

**Five-map presentation boundary.** Run
`res://tests/check_forest_greybox.gd` for run and presentation parity, and
run `res://tests/check_forest_shell_independence.gd` in a separate process to
verify that diagnostic maps do not preload the current-world artwork.
The fixture previously forced experimental steering on all three runs.
Replay all five maps under untouched player defaults, preview Quick and
preview slow entry. The two preview profiles disable the late wall escape.
Selecting a map by numeric position previously duplicated campaign order in
scene properties. Both views now resolve rules from the campaign scene path.
Keep the independent opening, registration and route checks when reordering.

First G replaces the shell and used to lose the captured pointer. Check
press → G → drag → G → release for mouse and touch, including an unrelated
finger. Transfer the anchor, grip, direction and pointer after layout without
replaying the press. Synthetic events do not establish physical touch or GUI
behavior. Inspect both presentations in motion.

**Greybox grid.** Drawing each cell's border before the next cell's fill let
the fill cover shared edges; one-pixel borders were also vulnerable to
fractional display scaling. Draw all floor cells before the grid and keep
grid lines at least 1.5 display pixels wide. Check shared and outer edges at
small, fractional and enlarged window sizes, including the scrolling map;
headless tests do not establish rasterized grid visibility. With a visible or
windowless renderer, run `res://tests/check_forest_greybox_rendering.tscn` to
sample the rasterized grid and diagnostic snake at four window sizes and
check the split body and the scrolling Vortex Riff edge. The earlier standalone
script was absent from the runner. Keep the scene and its success marker in
`RENDERED_CHECKS` so CI exercises the actual drawing path.

**Experimental glide.** Normal turns stop accepting changes after 13 pixels
of a 62-pixel cell. Quick glide reaches that deadline in about 67 ms, so later
presses often queue for the next cell. The five-map preview tests a slow-entry
cycle and disables the special late wall turn, without changing the player
game's defaults. Check timing, wall behavior and mid-cell mode changes with
[steering corrections](tests/check_steering_corrections.gd). Compare both modes
in motion, including near portals and obstacles; headless checks cannot assess
whether the speed variation feels right.

The keyed exit held the rail at elapsed fraction 0.42 but always calculated
the artwork stop using Quick. Slow entry then produced a reach weight near
1.35. Sample the same latched cell curve for movement, reach and stretch.
On every keyed route check the stop position and a reach near 1 at unlock
in all three profiles. T must leave the active segment unchanged.

Save `window.foxtrotFrameBudget` as a JSON file after a browser performance
probe and pass `--browser-report PATH` to include it with the same evidence.
The runner prints the sample status and frame times. The browser result is
diagnostic. Use the [physical-device release check](#60-fps-release-check) for
release approval.

From the repository root, use this form for the applicable headless script.

```sh
versions/foxtrot/tools/Launch-foxtrot.command --headless --script res://tests/check_portal_traversal.gd
```

| Change | Scripted coverage | Rendered review |
| --- | --- | --- |
| Campaign maps and objectives | [Portal traversal](tests/check_portal_traversal.gd) for the opening campaign and portal boards. [Forest campaign](tests/check_biome_campaign.gd) for selector order, disabled slots, Threefold Gate, and direct checks of the inactive maps. | Follow the intended route from the selector. Check spawn, camera framing, thresholds, victory, and **Next Level** through Threefold Gate. |
| First Bites food placement | [First Bites routes](tests/check_first_bites_routes.gd) checks the same three altar cells and a winning route across seeds and restarts. | Check fruit, altars, route readability and the exit in the rendered scene; a scripted route does not establish player comprehension. |
| Forest layout anchors and collision footprint | [Forest registration](tests/check_forest_registration.gd) compares the five artwork layouts with live board, start, exit, key, vortex, opening fruit, plate and painted-shutter anchors where specified, checks each floor channel texture, and compares every board cell and its outside perimeter against the current walkability baseline. The [map bake check](tools/art_pipeline/check_map_registration.py) checks each channel's shader origin against its cropped artwork. The First Bites route test checks the fixed pickup cells. Review and intentionally update the baseline when approved map geometry changes. | Compare the populated artwork with the live scene; anchor and walkability agreement do not prove that visual transitions, movement, portal crossings or occlusion look correct. |
| Forest kit bake safety | Run `versions/foxtrot/.venv/bin/python -m unittest discover -s versions/foxtrot/tests -p 'test_forest_kit_bake.py'` and the [map bake check](tools/art_pipeline/check_map_registration.py). The [kit guide](art/source/full-maps/forest-kit-v1/README.md) explains the all-layout bake and its limits. | Review every affected composition and runtime scene; automated bake consistency is not artistic approval. |
| Doors, portals and overlapping effects | [Portal traversal](tests/check_portal_traversal.gd). Check the expansion campaign too for changes shared with those gates. | Check the approach, intake and emergence until the tail clears. For shared presentation changes, include the supported approach directions, nearby forage and shadows, and an immediate second crossing. Compare floor vortex and upright portal scenes when both use the changed code. |
| Forage, bite and snake artwork | [Forage entrances](tests/check_forage_entrances.gd), [bite facings](tests/check_bite_facings.gd) or [snake personalities](tests/check_snake_personalities.gd), as applicable. | Check the first visible frame and the interaction in Game. For raised altars or plates, traverse both axes and inspect the body lift and shadow. Use [native turn captures](README.md#capture-and-review-the-current-artwork) for changes shared with Debug. |
| Steering, camera and viewport fitting | [Steering corrections](tests/check_steering_corrections.gd) and the affected campaign checks. | Check the input and window shape from the report. Include the last legal turn before a wall for steering changes. For scale changes, compare small and scrolling maps at the same window size, then check wide and tall fits. |
| Continuous snake sampling | [Snake motion](tests/check_snake_motion.gd) checks glide time, growth, turns, pause, cloth motion, the sampled floor-vortex coil, and the skin and shadow mesh split through tail clearance. | Run the [oak depth](tests/check_forest_section_depth.tscn) and [Portal Crossing](tests/check_portal_crossing_overlap.tscn) fixtures. Compare the body, shadow and throat at the same gameplay steps. |
| Minimap | [Portal traversal](tests/check_portal_traversal.gd) checks Vortex Riff's full map, fixed HUD position, moving camera highlight, split trail, food and key pickup, restart and Biome Court palette changes. [Expansion campaign](tests/check_biome_campaign.gd) checks HUD fit and cycling food markers on fixed maps. [Snake personalities](tests/check_snake_personalities.gd) checks the dot and trail colors for all four snakes. | In Vortex Riff, review the goal markers and trail through the crossing and camera slide. Check the padding around exits beyond the north edge and make sure pressed plates remain visible beneath the trail in Threefold Gate. Compare desktop and narrow phone layouts. |
| Map art, shaders and ambience | Run the [native pixel check](art/ART-DIRECTION.md#native-pixel-standard), the [map bake check](tools/art_pipeline/check_map_registration.py), and the affected map's gameplay check. | Review the whole map and detail at 1×. For moving effects, capture matched frames or a short clip. Check readability at maximum coverage and include pause, restart and scrolling where relevant. |
| Debug, startup and packaging | [Eight-turn flow](tests/check_sluice_flow.gd) and [player package smoke check](README.md#artwork-and-player-package). | Run the affected launch path with a renderer. Check startup, navigation and the played interaction in the exported build where applicable. |

**Campaign routing.** The selector, victory route, and exports each
previously listed all nine scenes. When changing campaign availability,
check all three entry points, including a stale selector index and the last
active map's victory panel.

**Painted Forest maps.** Repeating woodland textures and separate gate sprites
made the clearings read as rectangular boards. Review the complete populated
painting and the baked map beside the 62 px grid. Follow the river and
precipice banks across the route, inspect the arch before and after the
extracted shutter lifts, and check that the three raised controls still show
their pressed cels. Use the source painting to correct misplaced scenery.

**Portal Crossing river.** Fine ripples and bright foam drew more attention
than the nearby portals and key. Compare the rendered river against First
Bites and the earlier lava at native scale. Keep the current readable through
broad bands and a few muted wakes.

**Portal Crossing woodland.** The banks had finer foliage, rock shading,
and floor texture than First Bites. Compare both maps at the same scale and
check that moss and leaves read as large shapes. Check both portal
approaches for remnants of drawn sprites after baking the clean plate.

**Forest composition.** A map-sized painting over the repeating floor left
an irregular seam through leaves and trunks. Each campaign scene now uses the
same board-aligned floor across the viewport, separate channel and gate
artwork where needed, and independently placed plants. Map registration
compares each native crop, placement, and populated proof with its source.
At 1×, inspect the edges of the river and ravine and the roots in the wide
and tall views. Check that the floor repeats across the playable boundary
without a visible change in material or brightness.

**Plant sprites.** A loose crop can carry painted soil and cast shadows
between the leaves. Check the extracted alpha against the native First Bites
silhouette. Inspect a fern through its wind cycle and verify that its root
stays in the same place while the tips bend. Foreground plants use scene draw
order over Charlie.

**Vortex Riff gate.** The far bank originally used a full rectangle for
collision, so the painted rock shelf could be traversed. The populated
painting also had no visible keyhole at the insertion marker. Compare the
collision guide and minimap against the rock footprint, then follow the
southern approach with the key and check its contact with the painted hole
before the shutter lifts.

The forage entrance test previously placed its behind-door depth fixture in
that newly blocked rock footprint, so it failed before testing draw order.
Keep the depth fixture on walkable Biome Court cells and assert that both
food positions permit forage before checking their ordering.

**Campaign vortex artwork.** Portal Crossing and Vortex Riff explicitly bind
the Forest atlas to keep the campaign lens radius and portal behavior.
After changing shared
artwork, verify the bound atlas through **Game** and the level selector as
well as through **Biome Court**. At 1×, confirm the blue mouth and sealed
amber seam at spawn, amber opening during transit, and the original gap
and route markings. The portal traversal check asserts the atlas paths
for both campaign scenes. [Campaign compositions](art/source/full-maps/forest-vortex-campaign/README.md)

**Idle lens and floor shade.** A scene atlas override previously bypassed
the biome's continuous lens, and atlas masking removed the broad painted
shade from the adaptations. Treat the texture choice and lens style as
independent. Compare two 1× frames with Charlie still on the same tile
and both transit apertures at zero. Both vortexes should move. The Forest
atlas previously carried a nearly opaque gray patch around each mouth, and
the separate biome shadow held full intensity across its inner half-tile.
Fade the paint and colored ground light with distance outside the mouth,
and fade the separate ground shadow from the center. At 1×, check that the
mouth stays crisp, the gray recedes into the terrain without a visible edge, and the
sealed amber mouth still reads. Include Forest Court, a Court with
procedural ground shade such as Desert, and both campaign scenes from the
level selector.

**Forest-style Court vortexes.** Check Forest, Desert, Snow, Volcanic, and
Urban at 1×. The blue mouth stays open and amber waits sealed until a direct
approach or a crossing. Follow the crossing through tail clearance and check
the amber seam during a one-tile walk-by. Switch from a sealing Court to Sea
and back while paused to verify that the atlas and distortion follow the biome.
Snow uses the original transit cells at floor height. The portal traversal
check verifies both directions in each Court and still exercises the saved
Snow glacier presentation by enabling it temporarily.

**Morel placement.** Centering the 96-pixel forage cel on the tile put the
morel stem below the lower edge of the 62-pixel cell. The morel's draw
anchor now sits 16 pixels higher. Check a bottom-row spawn at 1× in Vortex
Riff and Volcanic Biome Court. Compare the visible stem with the dashed
boundary and check that the entrance, idle sprite, shadow and crush
reaction align. Steer through the spawn cell to collect it.

**Key pickup and carry.** Placing the bite at the center of the bow left
part of the ring visible. Cut the carry sprites at the neck and use the original
grip anchors so the entire ring sits inside the mouth. At 1×, check the ground
pickup, left and right turns with the key, and the northbound lock insertion.
Check **Key on floor** and **Key carried** in Debug playback too.
[Key compositions and carry poses](art/source/full-maps/round-key/README.md)

**Minimap styling.** The first minimap used a fixed green palette and an opaque
rectangular HUD panel, which made it look disconnected from the map. Derive
the terrain and rounded, translucent backing from the current biome. Mark
the camera by brightening the terrain it covers. Derive the head dot and
trail from the selected snake so the marker colors stay consistent across
biomes. Compare the minimap after changing snakes and biomes independently.

**Debug loading screen.** Godot's Compatibility renderer draws its boot image
once using the launch window size. F5 now uses a full-window splash scene so
the artwork follows the editor's Game view while Debug loads. Run
`--headless --script res://tests/check_debug_startup.gd` with the launcher to
check the fitted image and Debug handoff. For rendered review, stop and relaunch
with F5 in the docked, floating and detached Game views. Check a wide and a tall
view during loading and confirm that the splash stays centered on both axes
with its original proportions as the editor settles the window size.

The tiled clearing edge and overlapping cutouts previously left floating
rocks, doubled roots, and an obvious color transition. Use a continuous
painting for the terrain and place individual plants in clear soil pockets.
The old First Bites animation repainted patches of that terrain and cut
Charlie with a second leaf mask. Check the foreground sprite over Charlie
at the west fern, the anchored roots through the wind cycle, and the
painted perimeter at wide and tall viewport sizes. Run the First Bites
foliage regression with a renderer under the window rules above.

```sh
versions/foxtrot/tools/Launch-foxtrot.command res://tests/check_first_bites_foliage.tscn
```

For visual defects, use the reported renderer when available. Chromium WebGL
can confirm Web rendering, including touch input and layout in phone emulation.
Native macOS Compatibility shaders can fail independently. For mobile FPS,
measure on the affected physical device with the same level, build and settings.
Compare frame times with the relevant effect or rendering setting changed.

**Jade Galleries wall depth.** The stairwell lintel and south parapet were
baked into the floor pass, so food and Charlie's silhouettes could cover
stonework in front of them. Including the stairwell's vertical pillar faces
in the same foreground layer then cut through Charlie on the adjacent
walkable lanes. Compare the artwork with the grid at the bases of walls and
pillars, where movement meets the painted floor. Bake projecting caps and
foreground rims from the registered full-map painting as a board-space layer
above the actors. Keep the stairwell pillar faces in the base painting.
The lintel's end projects beside the lanes, so a fixed foreground pass can
also cut into Charlie's head approaching from the east. Register the lintel
separately at the stairwell threshold. Compare ground contact with that
threshold for forage, the snake's head, and each body section.
For future painted maps, check a moving
head, body and tail and a pickup at each raised edge at 1×. Include a pass
on open ground and a pass in front of an interior wall.

The source map check verifies the Jade Galleries foreground bake and its
scene registration. The rendered check drives past both pillars, past the east
end of the lintel, and behind it. It also tests food behind the lintel and
Charlie behind the south parapet. The Pages build runs it with a virtual display
before publishing. Under the window rules above, the same check can be run
directly with a renderer.

```sh
versions/foxtrot/tools/Launch-foxtrot.command res://tests/check_jade_galleries_foreground.tscn
```

**Glass HUD.** The old thick joystick used hard-edged arcs. Check the
shader's thin rim and pearl grip at idle and during an off-center drag.
Regional screen copies produced black glass in the Web build, so both
controls share one viewport copy above the scenery and below the HUD.
Check a portrait Web export over patterned terrain. The backdrop should
blur inside each control while minimap markers and the trail stay sharp.

**Off-center steering.** Measuring drag from the ring center made a tiny
movement near the rim steer toward that edge. Measure from the initial
press, including across a HUD swap. In portal traversal, press near the
right rim, wobble one pixel and then swipe up. The wobble must leave the
board ready and the swipe must steer up.

**Joystick placeholder.** The idle ring and its caption were on the floor's
draw layer, so foreground stone painted over the hint. Keep the whole hint on
the HUD layer, with the active joystick above it. The Jade Galleries rendered
check places both parts of the hint over the parapet and checks their pixels.

**Window coverage regression.** Whole-number gameplay stretch left black
borders between native viewport multiples. Painted terrain also faded into a
solid color when a wide or tall viewport reached beyond the painting. Check
that the gameplay viewport fills the window just above 1× and at agreed wide
and tall sizes, with square cells and no stretched art. For fixed-camera
maps, check the full playable area remains visible; when a following camera
is intentionally introduced for a narrow view, check readable actor size,
route and objectives instead of requiring the whole board onscreen. Define
and record the supported dimensions and readability target; a uniform logical
scale alone does not establish physical-device readability.

For both Forest pilot maps, inspect the entire visible background at portrait
and landscape sizes, camera limits, during movement and after resize. Check
river, bank, forest and other landmark continuations for seams, abrupt
material or brightness changes, gaps and unrelated repeated floor. For a
following camera, exercise steering, exits, portal transitions, minimap and
HUD visibility, and confirm the extra surroundings do not change walkability.
Include Vortex Riff while its camera is moving. Record captures, viewport,
renderer and device; real phone readability and touch require device checks
and are unverified when those checks are unavailable.

Report the scene, preset or renderer and the behavior actually checked. Record
scripted results, rendered evidence and user art approval according to what you
observed. Mark a renderer, package or physical-device check as unverified when
it could not be completed.

## Floor vortexes on Compatibility renderers

On Chrome WebGL with 16 fragment texture units, the floor shader's ninth
and tenth custom textures collided with Godot's reserved specular and normal
texture bindings. The vortex sampler received a 1×1 white texture and both
openings shrank to dots. Keep the floor shader and its includes within eight
custom texture slots. The painted and tiled floor paths share texture slots
for their mutually exclusive exterior or rim and forage stones or door paving.

After changing the floor shader or its material inputs, run the portal
traversal check and inspect a rendered Web export on a 16-unit Compatibility
renderer. The [rendered Portal Crossing fixture](tests/check_portal_crossing_overlap.tscn)
checks both open cores, the split body and the clear river at native, wide
and tall sizes, then checks that amber seals after tail clearance.
In Portal Crossing, confirm that both open mouths have visible rims
and centers. Check that blue opens before intake and amber stays open through
emergence. Check that amber stays dormant for an approach on foot and closes
after the tail clears a crossing. In Tidebreak and Biome Court, approach both
mouths, turn away, and confirm they close when Charlie leaves the approach area.
In Vortex Riff, confirm both mouths as the camera follows Charlie across the
gap. A headless material check can pass even when the renderer binds a
placeholder.

A ring-shaped color mask made Portal Crossing's vortexes look like separate
bands over the openings. Blending the open throat back into the ground also
made the closed amber vortex hard to see. Bake the two open currents and
the closed amber seams from populated map artwork. Keep solid terrain
visible between the closed seams. Review open, intermediate, and closed
states at 1× through the snow and beside the lava. Check Tidebreak's painted
planks and switch between all eight court palettes to verify the floor art
stays distinct from the upright portals.
See the [vortex paint registration](art/source/full-maps/vortex-paint.md).

Fine texture differences drove the original edge opacity and produced
isolated blocks. The idle screen warp and the floor animation could then
resample those blocks independently. Keep connected groups of shade across
the two-pixel cells, and reserve the screen warp for approach and passage
on painted maps. Compare several animation frames at 1×. In Vortex Riff,
the closed amber artwork should read as a dim seam across solid rock,
with lower contrast and less visible depth than the open mouth.

## 60 FPS release check

The [Foxtrot Visual QA agent](.codex/agents/foxtrot-visual-qa.toml) owns FPS
sign-off for the exact release candidate. It verifies the physical-device
reports and records the result for each device and campaign level. Failed,
incomplete, or missing reports block sign-off. Headless CI and browser
emulation provide diagnostic evidence during development.

Foxtrot must sustain 60 FPS throughout foreground gameplay on supported
devices. A frame has a 16.67 ms budget. The check allows 18 ms for individual
intervals and 59.5 FPS for the sample average to account for timer jitter and
59.94 Hz displays. A single interval over 18 ms fails the sample, even with a
passing average.

1. Run the candidate **Foxtrot Mobile Web** export on the oldest supported
   Android phone and iPhone at their normal display settings. Run the release
   export intended for the oldest supported low-power computer there, too.
   Record the release identifier, device, browser or renderer, viewport, and
   orientation. Include portrait and landscape where available.
2. Append `?performance=1` to the Web URL. For a native build, append
   `-- --performance` to the launch arguments. Open the level normally and
   steer to start a 30-second sample. Drive at least 15 seconds of active
   gameplay in that window. Restart in place as needed. Keep the game focused
   throughout the sample. For native low-power runs, use
   `-- --low-power --performance` and record the profile in the results.
3. Check for `Foxtrot frame budget:` in the browser console or native log.
   The browser also exposes the latest JSON report for remote inspection via
   `JSON.parse(window.foxtrotFrameBudget)`. Record the status, average FPS,
   p99 interval, longest interval, and count over 18 ms. Repeat an
   `INCOMPLETE` sample with more active gameplay.
4. Require a `PASS` for each campaign level before release approval. Include
   both floor-vortex crossings and the Vortex Riff camera slide, pickups and
   door transitions, and a collision with restart. Exercise a long snake on
   a growth route. Test original entry into the level as well as repeated
   runs so first-use stalls count. Use Chrome CPU throttling for comparable
   regression probes and physical devices for release evidence.

Run `res://tests/check_frame_budget.gd` with the documented headless launcher
to verify result classification. The live check measures Godot's rendered
frame cadence. Use a device profiler when diagnosing compositor or GPU stalls.

For a repeatable local CPU comparison of snake pose construction, run
`--headless --script res://tests/check_snake_motion.gd -- --profile-snake`
with the launcher. It times 120 submissions after warmup at a fixed grown
pose and a fixed portal split. It excludes frame pacing and GPU work.

The original floor-vortex pass copied and redrew the whole screen. Portrait
viewports also ran the painted terrain effects beyond the artwork. Keep the
vortex copy bounded to the visible lenses plus their source-sampling padding,
and return the exterior before sampling the painting or its effects. Verify
the clipping and distortion across the camera slide and at wide and tall fits.
During physics catch-up, build Charlie's mesh once for the next rendered
frame. Capture the final collision pose immediately for the loss mask.

The Vortex Riff camera also queued minimap redraws during physics catch-up.
Update its camera rectangle during physics and draw the overview with the
submitted snake pose. Recheck the camera highlight, trail split and markers
through the crossing. On loss, build the distance mask around the finite
trail samples and the full fade radius. Verify that the crop preserves the
four-pixel sampling grid and the distant fade when the snake crosses a portal.

For the four-map Autumn playtest, run the pack check from an empty project directory and inspect startup errors as well as the PASS line. The global theme previously failed to load because scene-based exports omitted its project-settings path. Keep the theme in each player export preset and verify the Autumn composition loads on all four maps.
