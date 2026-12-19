# SINAPS Golf

Every launch opens Home. Choose Campaign or Classic by tapping a card or using the arrow keys and Enter. Home highlights your last mode and shows campaign progress and your Classic best. Use **Pause → Home** to leave an attempt and select the same mode to resume it during this session.

Use the mode button at the top of the board or press **M** to switch games. The picker pauses the current attempt. Choosing the current mode resumes play. Switching starts a fresh attempt and remembers your choice on this device.

- **Campaign** is highlighted on first launch. Solve twelve puzzles at a steady pace. Returning to Campaign restores the last puzzle and keeps the list of completed levels.
- **Classic** challenges you to grow as long as possible. Each fruit adds one segment and 2% of the starting speed, up to 1.60×. Watch your length, best length and speed. Avoid the edges and your body. Filling all 120 cells wins.

## Languages

Select the language below the cards on Home, open **Pause → Language** or press **L**. Automatic follows your device language and falls back to English. Choose English, French, Italian, German, Spanish, Brazilian Portuguese, Polish, Russian, Turkish, Japanese, Korean or Simplified Chinese. See [localization](docs/LOCALIZATION.md) to edit the PO files and check translations.

## Play

From the repository root, launch the game with `versions/golf/tools/golf`. The launcher uses `GODOT_BIN` if set, then Godot on PATH, then the local engine installed alongside Epsilon if available. Golf has no dependency on Epsilon's project or artwork. For a fresh checkout, run `versions/golf/tools/golf --headless --import` once first, or open [project.godot](project.godot) in Godot 4.6.3 and press F5.

For a browser build, install matching Web export templates and run `versions/golf/tools/web --serve`. Open [the local game](http://127.0.0.1:8147/) and stop the server with Ctrl+C. Without `--serve` the command only builds into `versions/golf/build/web`. The build is single-threaded and needs an HTTP server and WebGL 2.

| Action | Keyboard | Touch or mouse |
| --- | --- | --- |
| Choose a mode | M, then ↑ or ↓ and Enter | Tap the mode name, then a card |
| Start and turn | Arrows or the displayed keys (WASD, ZQSD, etc.) | Drag from the ring or anywhere outside the buttons |
| Pause and settings | Esc or P | Pause icon |
| Retry | R | Circular arrow |
| Choose a puzzle | Use the grid button | Four squares |
| Retry after a loss | Enter, Space or R | Try again or Play again |
| Go home after a win or loss | Esc | Home |
| Continue after a win | Enter or Space | Next level or Play again |

Steering follows the same four physical keys across layouts. The game reads their labels from your keyboard independently of the interface language. If the browser cannot report them, the hint starts with WASD and updates as you press steering keys. Arrows always work.

The joystick measures movement from the press. Roll your thumb from one direction to another without lifting. Releasing hides the active stick and the snake continues forward.

Classic keeps the full arena visible. In Campaign, tall portrait screens follow the snake at the same scale across puzzles. Edge markers point to required keys, fruit, switches and pressure plates outside the camera. A number counts similar targets offscreen on that side. Once the prerequisites are met, a mint arrow points toward the exit. Markers show locations, so you may need to go around a wall or use a portal. To see the full puzzle, rotate to landscape or enable Reduced Motion in Pause.

After a win or loss, the last move stays visible briefly. The result shows the next action and lets you go Home or choose another level or mode.

The board waits for your first valid direction. Then the snake moves continuously. You can buffer two turns. Losing focus pauses the game. In the pause menu you can turn off sound, reduce motion or enable vibration on supported devices. The level picker marks cleared puzzles with a green check and unfinished puzzles with an empty circle. A mint outline identifies the current puzzle. All puzzles are available from the start.

Eat fruit to grow. Collect keys to turn the lock into an exit arrow. The first exit requires all three fruits. Fruit varieties rotate between attempts and each adds one segment. Rings preserve your heading. A power switch stays on, while a pressure plate needs a segment or a stone on it. Push a stone straight onto floor or a plate. Gates check power just before entry. Amber rails let the body finish leaving. Avoid the patrol and solid spikes with every segment. Four dots count down to the spike strike. The red ring and sound mark activation, then two red dots count down to retraction.

## Web releases

[Play SINAPS on GitHub Pages](https://alexandrehebert.github.io/sinaps/). The Pages workflow on `master` runs the Golf checks and exports from `versions/golf` on that branch. It serves the game at the site root, with `/golf/` pointing to the same URL so progress stays in one place. The earlier [Foxtrot playtest](https://alexandrehebert.github.io/sinaps/foxtrot/) remains under its own path.

The Web loader previously used a separate navy to hide the edges of the mascot image, causing a color change at startup. Set the background once in Godot under **Application → Boot Splash → BG Color** (currently `#0b1424`). The Web shell uses `$GODOT_SPLASH_COLOR` and the game reads the same setting. Rebuild with `tools/web` and compare the corners before and after loading.

Golf is the development name. Players see SINAPS. The [snake mark](ui/brand/snake.svg) supplies the favicon and touch icon. After editing it, run `tools/golf --headless --script res://tools/icon.gd` from this folder to regenerate the splash and HUD image, then rebuild.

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
