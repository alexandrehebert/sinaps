# SINAPS Golf

Every launch opens Home. Home shows a sage green snake with no biome selected unless you have started an unfinished campaign. Tap an unlocked biome above the mode cards or use ← and → to preview it. All six biomes share one row. The name appears beside the current biome. Dimmed biomes with a padlock are disabled. Esc cancels the preview. With no selection, Campaign opens the first unfinished campaign, or Origins after all campaigns are complete. Choose Campaign or Classic by tapping a card or using ↑ and ↓, then Enter. Home highlights your last mode and shows campaign progress and your Classic best. Use **Pause → Home** to leave an attempt and select the same mode to resume it during this session.

During tutorials and **Ready?**, use Back, Esc, the level title, Classic stats or the Home icon to return directly to Home. After you select **Play** or **Resume**, the Home icon changes to Pause and tapping the level title or Classic stats also pauses play. Browser Back or Android’s system Back now pauses the game. Go back again to reach Home. Back closes one submenu at a time and takes you from a result to Home. At Home, Back leaves the page normally in a browser and exits the native Android app. During play, desktop Esc toggles pause. On iOS, use the on-screen buttons in the native app. You can resume the same attempt by selecting its mode before leaving the page.

Open **Settings** from Home or Pause. On Home you can also press **P**. Gameplay groups pace, controls, cameras and tutorial tips. Accessibility includes reduced motion and colorblind mode. General contains sound, haptics and language. On smaller screens, swipe the list, use the mouse wheel or press the arrow keys to scroll.

New maps and manual restarts open with a full-board preview. After a loss, retry skips the preview and waits for your first direction. After any new tips, **Ready?** appears. Tap **Play** or press Enter or Space, then steer to begin. An attempt already in motion stays paused until you choose **Resume**.

**Campaign pace** appears on the first Campaign Ready screen. Play confirms Normal or Relaxed. Change it anytime in Settings from Home or Pause. Relaxed runs at 70% of the current level’s speed, including moving hazards and countdowns. A third consecutive loss on the same level offers a Relaxed retry once per puzzle. The setting is saved locally. Both paces earn the same clears and unlocks. Classic retains its own speed.

**Colorblind mode** in Settings adds visual cues and is off by default. On maps with two portal pairs, one dot marks the cyan pair and two dots mark the orange pair. Checkmarks show active switches, pressed plates and aligned levers. A dashed ring marks a lever target. Warning triangles appear two moves before spikes rise or vents erupt. Stripes outline rockfall lanes. Filled dots on pulsing emitters mean the beam is on, hollow dots mean it is off. Timed gates and their clocks show the final two moves in bold.

**Tutorial** is on by default. Each unfamiliar mechanic gets its own card and a pointer on the full map. Select **Next** to continue through the tips to **Ready?**. The game remembers each tip you acknowledge on this device. Disable tips in **Home → Settings** or **Pause → Settings** to keep just the start preview.

Use the gamepad button in Pause or press **M** to switch games. The picker pauses the current attempt. Choosing the current mode resumes play. Switching starts a fresh attempt and remembers your choice on this device.

- **Origins** has a peach snake and twelve sunset puzzles. Start at 75% speed and reach full speed on the finale. Practice turns and growth, then learn keys, portals and switches in groups of three puzzles. Clear all twelve in any order to unlock Forest.
- **Forest** has a golden snake, berries and mossy stumps. Pink minus berries remove up to two tail segments, leaving at least two. Clear its twelve puzzles to unlock Circuit.
- **Circuit** has an electric mint snake, blue light, etched walls and twelve puzzles. Collect the hexagonal charges to grow. Step on a stopwatch to start a timed gate. Switches cut power to electric barriers. Stones block the beam. Pulsing beams alternate four moves on and four off. Keep your tail clear. Clear Circuit to unlock Reef.
- **Reef** pairs a pink snake with branching coral walls. Turquoise currents carry snakes and stones along the arrows at 1.5× speed. Normal speed returns on leaving the current. Solve all twelve puzzles to unlock Glacier.
- **Glacier** has twelve ice mazes with a frost-blue snake, berries and faceted walls. On ice, keep sliding straight and queue a turn for the first dry tile. Pushed stones slide to the first free tile beyond the ice or stop against an obstacle. Clear Glacier to unlock Volcano.
- **Volcano** adds twelve puzzles from Embers to Inferno. Push a purple stone into lava to turn one tile into a permanent basalt crossing for that attempt. You can cross it in any direction. Leave enough stones for pressure plates. Avoid the remaining lava, cross the red lanes behind rolling boulders, and move your whole body off the vents before the dots run out. Vents erupt for two moves every eight moves. Push the gold lever from the side to swing it a quarter turn into the target ring. All wheels and other controls must be active together to enter the gate.
- **Battle** is coming soon. The disabled Home card previews online and offline multiplayer.
- **Classic** challenges you to grow as long as possible. Start at 1.00× in Origins, 1.15× in Forest, 1.30× in Circuit, 1.45× in Reef 1.60× in Glacier or 1.75× in Volcano. Each pickup adds one segment and 0.02× speed until length 33. Home shows the speed you’ll play at. Watch your length, best length and speed. Avoid the edges and your body. Filling all 120 cells wins. To change the speed, snake, fruit and colors mid-run, use **Pause → Home**, select an unlocked biome and resume Classic. Your length, position and best score carry over.

Existing saves keep their unlocked biomes and all clears by puzzle name. Hold On and Heavy Lifting now count toward Forest. Connection and Borrowed Time count toward Circuit. If the last puzzle moved, the original biome opens its first unfinished puzzle.

Each campaign remembers its own last puzzle and cleared levels. Choose an unlocked biome to play either mode. Starting another campaign replaces the paused run.

## Install and play offline

Open [SINAPS](https://alexandrehebert.github.io/sinaps/) in a regular browser tab. On supported browsers, tap **Install** on Home when the browser offers it, or use its install menu. On iPhone or iPad, open the game in Safari, tap **Share → Add to Home Screen**, enable **Open as Web App** if shown, and tap **Add**. Launch from the new icon.

Stay online for the first launch while the game finishes saving its files. Afterward, offline play works in the same browser or installed app while its site data is available. The browser checks for updates when you launch online. Once an update finishes downloading, close all SINAPS windows and reopen the game to use it. Closing a session ends the current attempt. Saved settings and completed puzzles remain in local storage.

## Languages

Select the language below the cards on Home, open **Pause → Settings → Language** or press **L**. Automatic follows your device language and falls back to English. Choose English, French, Italian, German, Spanish, Brazilian Portuguese, Polish, Russian, Turkish, Japanese, Korean or Simplified Chinese. See [localization](docs/LOCALIZATION.md) to edit the PO files and check translations.

## Play

From the repository root, launch the game with `versions/golf/tools/golf`. The launcher uses `GODOT_BIN` if set, then Godot on PATH, then the local engine installed alongside Epsilon if available. Golf has no dependency on Epsilon's project or artwork. For a fresh checkout, run `versions/golf/tools/golf --headless --import` once first, or open [project.godot](project.godot) in Godot 4.6.3 and press F5.

For a browser build, install matching Web export templates and run `versions/golf/tools/web --serve`. Open [the local game](http://127.0.0.1:8147/) once. Saving game files automatically rebuilds the preview and reloads connected tabs when the release changes. A reload restarts play at Home. Stop the server with Ctrl+C. Without `--serve` the command only builds into `versions/golf/build/web`. The build is single-threaded and needs an HTTP server and WebGL 2.

| Action | Keyboard | Touch or mouse |
| --- | --- | --- |
| Choose a mode | M, then ↑ or ↓ and Enter | Tap the mode name, then a card |
| Start and turn | Arrows or the displayed keys (WASD, ZQSD, etc.) | Drag from the ring or the lower half of the screen, away from the edges, or tap an on-screen arrow |
| Pause and settings | Esc or P | Pause icon |
| Retry | R | Circular arrow |
| Choose a puzzle | Use the grid button | Four squares |
| Retry after a loss | Enter, Space or R | Try again or Play again |
| Go home after a win or loss | Esc | Home |
| Continue after a win | Enter or Space | Next level or Play again |

Steering follows the same four physical keys across layouts. The game reads their labels from your keyboard independently of the interface language. If the browser cannot report them, the hint starts with WASD and updates as you press steering keys. Arrows always work.

Choose **Controls** in Home or Pause → Settings to cycle through **Swipe** (touch default), **Joystick** and **Arrows**. The choice is saved on this device for both modes. Tap or click an arrow to steer, or slide between arrows without lifting.

In Swipe mode, use short strokes anywhere on the playfield, including the top half. Two turns can be queued without lifting. Start just inside the edges to avoid system gestures.

In Joystick mode, start a touch away from the side and bottom edges to leave room for phone gestures. Once the joystick is active, you can drag anywhere. Mouse drags can still start anywhere outside the buttons. Roll your thumb from one direction to another without lifting. Releasing hides the active stick and the snake continues forward.

When the camera follows the snake and part of the board is offscreen, a minimap appears in the upper-right corner of the playfield. It fades as your head approaches. The white frame tracks the visible area. The white dot marks your head. Colored dots show current goals.

Choose **Campaign camera** and **Classic camera** independently in **Settings → Gameplay**. Each remembers **Full map** or **Follow snake** on this device in either orientation. Mobile defaults to Follow snake and desktop to Full map. Players who already had Reduced motion enabled start with Full map in Campaign. Changing Reduced motion later leaves both cameras alone. The Ready preview always shows the full board.

Follow snake points to offscreen pickups in Classic. In Campaign, edge markers point to required keys, fruit, switches, pressure plates, clocks and levers outside the camera. A number counts similar targets offscreen on that side. Once the prerequisites are met, a mint arrow points toward the exit. Markers show locations, so you may need to go around a wall or use a portal.

After a win or loss, the last move stays visible briefly. The result shows the next action and lets you go Home or choose another level or mode.

The board waits for your first valid direction. Then the snake moves continuously. You can buffer two turns. Losing focus pauses the game. In **Pause → Settings** you can turn off sound, reduce motion or enable vibration on supported devices. The level picker marks cleared puzzles with a green check and unfinished puzzles with an empty circle. An outline in the snake’s color identifies the current puzzle. All puzzles in an unlocked campaign are available immediately. Next level skips puzzles you have already cleared until the campaign is complete.

Enter outlined blue chevrons in the direction they point. You can turn as soon as you land. Cracked bridges drop behind your tail and leave a red X. A green shield fruit grows your snake and switches off all spikes in that puzzle. A mint check replaces each countdown.

Eat fruit to grow. A key unlocks the exit arrow. Gates use separate controls. Each campaign map has at most one key. The first exit requires all three fruits. Fruit varieties rotate between attempts and each adds one segment. Rings preserve your heading. A power switch stays on, while a pressure plate needs a segment or a stone on it. Push a stone straight onto floor or a plate. Gates check power just before entry. Amber rails let the body finish leaving. Avoid the patrol and solid spikes with every segment. Four dots count down to the spike strike. The red ring and sound mark activation, then two red dots count down to retraction.

## Menu design and map edges

[HUD](ui/hud.gd) owns the type scale, control radii, menu width and palette. Home starts with a sage snake in a muted miniature of the next campaign. The six scenes in [worlds.png](ui/brand/worlds.png) follow the palette order in [landing.gd](ui/landing.gd), left to right across two rows. The environment, mascot and tabs share the same transition weights. Choosing a biome carries its snake color through the selected mode, active switches, primary buttons and current level. Use `menu_surface` for dialogs, `action_surface` for the selected mode, `button` for commands and `preference` for settings. A switch shows a binary state. A value and chevron indicate another choice.

[Home](ui/landing.gd) positions the mascot and wordmark independently on wide screens. The web loader receives both positions from the game. Keep the compact layout usable with touch and check long translations when changing button sizes.

On phones and desktop, [the horizon shader](presentation/horizon.gdshader) draws the map and its dim outer walls in board coordinates. The thin line and corner marks show the collision boundary. The outer walls are scenery. Regenerate both terrain sets with `python3 art/compose.py --atlas` after map edits. The draw test compares both sets to the playable cells.

## Web releases

[Play SINAPS on GitHub Pages](https://alexandrehebert.github.io/sinaps/). The Pages workflow on `master` runs the Golf checks and exports from `versions/golf` on that branch. It publishes only `versions/golf/build/web` at the site root. Earlier releases stay in Git and are excluded from the Pages build.

The Home footer shows **Golf · Build 42** for Pages workflow run 42. A rebuild of the same run adds the attempt number (for example, **42.2**). The workflow sets Godot’s application version before export. Local builds show **Golf · Dev**.

The Web loader uses neutral Home colors before the player profile loads. The splash base and browser theme color come from **Application → Boot Splash → BG Color** (`#222320`). Keep the loader’s mascot and background in [the Web shell](tools/web-shell/index.html) aligned with the neutral colors in [the mascot shader](ui/brand/mascot.gdshader) and [sky shader](ui/brand/sky.gdshader). Rebuild with `tools/web` and check the handoff with `node tools/check-transition.cjs` against the local server.

Golf is the development name. Players see SINAPS. The [portrait](tools/web-shell/portrait.png) supplies the installed app and Apple touch icons. The [snake mark](ui/brand/snake.svg) supplies the favicon and splash. After editing it, run `tools/golf --headless --script res://tools/icon.gd` from this folder to regenerate the splash. Run `python3 art/compose.py --atlas` for the matching biome artwork, then rebuild.

Use `tools/web` with Python 3 for releases. Publish the packaged `build/web` directory together. The raw editor export skips versioning. Configure the host to revalidate `/`, `index.html` and `index.release.json` on every request with `Cache-Control: no-cache`. Allow long-lived caching for content-hashed files. Publish assets first and the release manifest last if updates cannot be atomic. Keep previous assets available for in-flight requests.

## Develop

Run `versions/golf/tools/check` to import, test rules and inputs, verify campaign routes, exercise the player scene, sample drawings and smoke-test startup. See [verification](docs/VERIFICATION.md) for Web checks, evidence and limitations.

In Campaign, F2 enters development mode. F2 again restores a clean copy of the current level. Modified runs never award completion. Some browsers and laptop keyboards reserve function keys, so use the native launcher for the full set.

| Key | Development action |
| --- | --- |
| Space and period | Hold or resume, advance one tick |
| [ and ] | Previous or next level |
| Minus and equals | Change rate from ¼× through 2× |
| Comma and slash | Restart with a shorter or longer tail when spawn space permits |
| Tab | Toggle occupancy, portal, mechanism and impact guides |
| F6 and F7 | Save the current run to `user://replay.json` or play it back |
| F8 | Restart with the authored winning replay |

The footer shows tick, speed, queued turns and recent input. F7 and F8 use the same turn queue as play. A partial recording stops on the last recorded tick. F6 replaces the previous local recording. The terminal prints frame timing at the end of a developer run.

Read the [rules](docs/RULES.md), [level guide](docs/LEVELS.md), [architecture](docs/contract.md), [art guide](docs/ART.md) and [original brief](docs/BRIEF.md). For a quick movement test choose Awakening. For a long portal transit choose Crossroads. For the length puzzle choose Two Places.
