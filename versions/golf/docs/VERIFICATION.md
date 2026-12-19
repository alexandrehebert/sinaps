# Golf verification · 18 December 2026

Run these commands from the repository root. The engine under test was Godot 4.6.3 stable (7d41c59c4), with matching Web templates. The native checks use no visible window.

```sh
versions/golf/tools/golf --headless --version
versions/golf/tools/check
versions/golf/tools/web
```

The [check script](../tools/check) calls the launcher with `--headless --import`, then `--headless --script res://tests/NAME.gd` for each suite below in order, then `--headless --quit-after 5`. It checks engine output as well as the exit status. The [Web script](../tools/web) imports, then runs `--headless --export-release Web` with the absolute destination `versions/golf/build/export/index.html`. It then packages the result into `build/web`. Import, startup and export completed with clean final logs.

| Suite | Observed result |
| --- | --- |
| rules | 96 checks passed, including collision ordering, two overlapping portal breaks, invalid levels and occupancy |
| session | No failures across input, pause, swipe cancellation and playback at simulated 20, 60 and 120 FPS |
| keyboard | Physical movement, logical fallback, layout labels and release events passed. |
| classic | Checked invalid layouts, speed and cap, 64 seeded respawns, wall and self collisions, last available space and a full 120-cell win on the shipped arena. |
| campaign | All 24 winning routes and six expected failures passed. The independent shortest-path check passed for Two Places. |
| flow | Actual player scene, all eight Origins levels twice and eight each in Forest and Circuit once, matching 105-tick traces with sound and motion settings on and off. Also exercised cancellation, focus pause, loss, restart, developer length, stepping, save and playback. |
| collisions | 29 collision scenarios at 30, 60 and 120 simulated FPS, each with motion enabled and reduced. All 174 runs passed. |
| draw | 1,596 interpolation samples, including two single-head portal fixtures. Headless checks exercise code paths only. |

## Local browser run

The machine used an existing Playwright installation and Chromium headless shell. With Playwright on the standard Node module path and a matching installed Chromium, just run `node versions/golf/tools/browser.cjs` after building. Exact local invocation from the project folder follows.

```sh
cd versions/golf
NODE_PATH="$HOME/.cache/codex-runtimes/codex-primary-runtime/dependencies/node/node_modules" \
CHROMIUM="$HOME/Library/Caches/ms-playwright/chromium_headless_shell-1254/chrome-headless-shell-mac-arm64/chrome-headless-shell" \
node tools/browser.cjs
```

The script serves the release build on a temporary loopback port. Review captures in `build/review` at original scale. The script checks browser errors and waits for wins. Screen content, layout and readability require visual review. Keyboard turns cleared Awakening and Enter advanced to Lock & Key. The run includes pause, wall collision, retry, selector, debug playback, touch emulation, a joystick rim press, continuous turns, release, free dragging, toggling reduced motion and rotating to landscape.

### Classic speed on Home

The bare multiplier on the Classic card gave no indication of what it changed. Place the localized speed label below the multiplier, aligned with the best score in the same size, weight and color. Check French and English on narrow screens, including fresh and resumed runs, so the score and speed columns stay separate.

### Switching modes

Pick Heavy Lifting, open the mode picker and choose Classic. Start right. After the first pickup the length should read 4, speed 1.02× and a new fruit should appear. Run into the edge, retry and reload. Check that the new snake starts at length 3 with the saved record intact. Return to Campaign and verify level 07 and the previous completion list. The scene suite checks mode switching, resuming, growth, retries and campaign isolation. The browser run captures the picker, touch steering, results and saved state.

## Regression notes

- The exit used to jump a cell because a win forced the movement fraction to 1 immediately. Freeze the simulation on the winning tick and let its presentation clock finish the last step, including in replays. The player scene test checks continuous progress through arrival on every level with both motion settings. Watch the final turn in Awakening and verify that the victory ring starts when the head reaches the arrow.

- The initial export still wrote files despite a missing preset include filter. Keep the empty field and inspect the import and export logs.
- WebGL compatibility mode rejected 2D MSAA. Keep antialiasing on individual shapes and use padded mipmaps for small marks.
- The original portrait layout left most of the lower screen empty and a keyboard event could hide touch instructions. Fitting the entire width and reserving four arrows kept the snake small. Check [Heavy Lifting](../art/review/mobile-seven.png) at 390 × 650, [push the rock](../art/review/mobile-driving.png) and [follow the head](../art/review/mobile-follow.png). At 390 × 844 verify that a [rim press](../art/review/stick-rim.png) keeps the ring centered and a [turn without lifting](../art/review/stick-up.png) moves the grip. Rotate to 844 × 390 for full-board play. The framing suite samples every solution, checks fixed scale across different room sizes and verifies a wall stop.
- The dummy audio driver retained rapid playback instances on immediate headless shutdown. Synthesize and check clip lengths in tests, and only play voices on a real audio driver. Restart also stops previous cues.
- Headless elapsed time is unrelated to display performance. The developer meter measures wall time between player frames. Exclude pauses, inspect the renderer, and keep physical-device checks separate.

## Rendered evidence

Chromium on the Apple M1 Pro reported ANGLE Metal, WebGL 2, single-threaded release build. Before campaign redistribution, all twelve Origins F8 replays won at 1100 × 800, totaling 3141 measured frame intervals across approximately 52.3 seconds of play. These are short level runs with gameplay effects and developer timing enabled. The timer records player frame intervals, including screenshot stalls where applicable. It does not measure display presentation latency.

| Level | Ticks | Frames | Seconds | Mean FPS | 95th percentile ms |
| --- | ---: | ---: | ---: | ---: | ---: |
| Awakening | 10 | 171 | 2.85 | 60.0 | 17.40 |
| Lock & Key | 19 | 324 | 5.40 | 60.0 | 17.40 |
| Elsewhere | 9 | 153 | 2.55 | 60.1 | 17.50 |
| Crossroads | 14 | 239 | 3.98 | 60.0 | 17.50 |
| Connection | 17 | 290 | 4.83 | 60.0 | 17.50 |
| Hold On | 12 | 205 | 3.41 | 60.0 | 17.50 |
| Heavy Lifting | 14 | 239 | 3.98 | 60.0 | 17.50 |
| Borrowed Time | 10 | 171 | 2.85 | 60.0 | 17.40 |
| Patrol | 10 | 171 | 2.85 | 60.1 | 17.40 |
| Two Places | 19 | 324 | 5.40 | 60.0 | 17.50 |
| Counterweight | 26 | 444 | 7.40 | 60.0 | 17.50 |
| Synapse | 24 | 410 | 6.83 | 60.0 | 17.50 |

[Opening](../art/review/opening.png) · [Two Places in transit](../art/review/level-10.png) · [Portrait](../art/review/portrait.png) · [Landscape with reduced motion](../art/review/landscape.png) · [Campaign ending](../art/review/ending.png)

An earlier headless Chromium run used SwiftShader software rendering. Its four sampled levels averaged 38.8–46.9 FPS. Do not assume hardware acceleration in a headless browser. Confirm the active renderer before comparing runs.

Physical phones, native graphical play, haptic strength, audible mix, alternative browsers, low-power machines and sustained thermal performance remain unverified. The touch evidence is Chromium emulation. The completed playthroughs establish solvability, not first-time player enjoyment.

## Branding and reloads

The default export reused filenames across builds. A cached page or game pack could therefore outlive a deployment. The [packager](../tools/package_web.py) now fingerprints the engine, game and images. The [loading screen](../art/review/loading.png) checks a fresh release manifest before starting Godot. A mismatch requests the updated page with a release query. A failed check offers a retry. Clients with the original unversioned page may need one hard refresh.

From the Golf directory, keep a copy of an earlier packaged build in `build/previous`, run `tools/web` after a game change and run `node tools/check-release.cjs` with the browser environment above. The Chromium test served the previous pack through the new loader, then deliberately served stale HTML on reload. The browser requested only the new pack after the switch. It decoded the runtime favicon and displayed SINAPS as the title. Inspect the [opening HUD](../art/review/opening-branded.png) for the same branding. The old macOS user directory remains `Godot/app_userdata/SINAPS Golf` under Application Support to preserve profiles.

The loader used to disappear two frames after engine startup, making the mascot jump to a different size and position. Home now sends its first layout to the Web shell in viewport fractions. The shell scales the artwork uniformly and moves it into place before revealing the cards. Keep the destination tied to [Home](../ui/landing.gd) when changing the layout.

The title still shifted at the end of the fade because the browser and Godot used different fonts. Matching the outer width left individual letters misaligned. The packaged loader and Home now use the same [SINAPS outlines](../ui/brand/wordmark.svg). Keep both centered on the same rectangle. The transition test compares the title pixels at 540 ms with the unobscured Home screen, allowing small differences in edge smoothing.

Previously, saved biome colors appeared only at the final crossfade because the loader received just the layout. Home now sends its active palette too. On a saved launch, compare the desktop `saved-0`, `saved-230`, `saved-460` and `saved-home` captures. The sky and mascot should change together during the move, reaching the biome colors before the cards appear. Keep the Web shell’s color ramps aligned with the mascot and sky shaders. Fresh profiles keep the neutral palette.

With `tools/web --serve` running, run `node tools/check-transition.cjs` from Golf. Compare the 540 ms, 630 ms and Home captures in `build/review` for phone, landscape and desktop. Check that the eyes stay aligned and the title stays centered as the cards appear. Reduced motion and layouts without a mascot should skip the move. Rotate during the transition to check that the canvas takes over with the new layout.

## Keyboard feedback on the joystick

Keyboard commands previously went straight to the turn queue, leaving the visible grip idle. The grip now shows the latest held arrow or WASD key for at least 110 ms, even for a quick tap. In portrait, hold Right, press W, then release W and Right in order. Check for right, up, right and neutral. During a drag the grip should return to the pointer after keyboard feedback ends. Key releases only change the display and never queue a turn.

The grip previously jumped because the HUD drew the target offset directly. It now slides from its displayed position over 95 ms. The player scene test interrupts a slide with another key, checks the return to center and verifies that Reduced Motion skips the transition. The snake still starts on the first frame.

The initial Classic framing clipped the wall impact circle at the screen edge. Reserve half a cell on each side and check the entire red ring after driving straight into the right wall in portrait.

### Shared biome selector

A fixed status slot left the unlocked icon and name off-center, and the tile shadow made the label look low. Compare a plain tab, a locked tab and a cleared tab. Each visible group should have equal outer margins, consistent gaps and one common font size. Check the visual center against the tile face and the lock.

Dividing the row by the full campaign count squeezed names between the tile and lock. Keep the row at 46 units high and page it when the longest translated name at size 12 plus both icons cannot fit per tab. Check that English fits two across at 390 × 844, then try German in narrow landscape. Tap the side arrows, use the keyboard across page boundaries and rotate with an unlocked biome selected. Locked tabs should stay dim with a readable lock. Page arrows should reveal every biome without changing the selection. The flow suite also checks four and nine entries without adding campaigns.

The selector sits above the mode cards. For the current colors see the [mascot checks](ART.md#mascot-and-interface-colors). Earlier layout captures show [Origins](../art/review/golf-biome-chooser.png), [locked Forest](../art/review/golf-biome-locked-390x844.png), [saved Forest](../art/review/golf-biome-saved.png), [Campaign](../art/review/golf-biome-campaign.png) and Classic on [desktop](../art/review/golf-biome-classic.png) and [phone](../art/review/golf-biome-phone-game.png). Tap locked Forest and check that the selection stays unchanged and both modes remain available. With Forest unlocked, start Classic, eat a berry and pause. Go Home, choose Origins, then resume Classic. Check that the snake length, food cell and best score have stayed the same while the background, snake and pickup adopt Origins colors. Check that the same length-four run reads 1.17× in Forest, 1.02× in Origins and 1.32× in Circuit. Repeat in Follow snake view to verify the offscreen marker. Reload after choosing Forest and confirm the selection persists independently of the highlighted mode.

### Campaign progress

The balanced Web build cleared eight puzzles per biome from a fresh profile. Forest opened after Borrowed Time and [Circuit](../art/review/golf-balance-pulse.png) after Heartwood. After Synapse, [Home](../art/review/golf-balance-circuit.png) showed all three campaigns complete and the same 1.30× speed as [Circuit Classic](../art/review/golf-balance-classic.png). The campaign suite checks for increasing route lengths and mechanics counts across biomes.

A fresh Chrome profile cleared all 24 puzzles by keyboard. Compare [Awakening](../art/review/pearl-awakening.png), [Clearing](../art/review/gold-clearing.png), [Pulse](../art/review/circuit-pulse.png), [Home after reload](../art/review/trio-saved.png) and [Circuit Classic](../art/review/circuit-classic.png). The 1100 × 800 Home test sampled the mascot area and found zero bright cyan pixels in Origins and Forest and 40,822 in Circuit. Recheck after shader changes with `node tools/check-home.cjs`.

Before Circuit, the Web playthrough used keyboard inputs for all 18 original solutions. See the [locked preview](../art/review/campaigns-preview.png), [unlock](../art/review/campaigns-unlock.png), [Clearing](../art/review/campaigns-clearing.png) and [Home after reload](../art/review/campaigns-home.png).

The first save could stop when Golf compared a numeric position with a puzzle title. Normalize the stored value before comparing it. Keep the initial numeric position in the flow test and check a browser reload before clearing the first puzzle with `tools/check-home.cjs`.

Home previously treated the default or last previewed tab as a started campaign. Verify a fresh profile shows the sage green snake and no selected tab. Preview Origins and cancel with Esc. Play Classic and return to check that Home stays neutral. Start Campaign and reload before the first clear to verify Origins stays selected. Check the final clear returns Home to neutral. The flow checks use catalog sizes because moving puzzles between campaigns invalidated fixed final indices.

On a fresh profile, tap locked Forest and check that Home stays neutral. Press Enter to launch Origins. Clear the last Origins puzzle first and check that Forest remains locked. Finish the remaining puzzles in any order and verify that the last missing clear offers Forest. Finish Forest to unlock Circuit. Clear Circuit to unlock Reef, then Reef to unlock Glacier. Confirm that the final Glacier clear returns to Home. Reopen Home and reload to check the active palette, independent puzzle positions and counts. Check that an old Forest index of 1 still opens Hollow and Circuit index 2 opens Capacitor. A moved Origins puzzle should fall back to the first uncleared Origins puzzle. Check that its clear follows its title.

On very short screens the added tabs could put the wordmark above the top edge when the mascot was hidden. Center the title in the remaining space above the cards. Check 390 × 360, 390 × 390, 740 × 320 and portrait layouts.

The inline plus was easy to miss and a solid selection color obscured progress. Keep checkmarks and empty rings in their own column, with an independent outline for the current level. Verify zero, [partial](../art/review/level-progress.png) and complete progress in the picker. The picker and mode menu count completed catalog entries using their original titles so an obsolete save entry cannot inflate the total.

## Home and keyboard layouts

Home used to replace the snake palette instantly and hide the sky on biome selection. Keep both shaders on the same 420 ms fade. Switch tabs again halfway through and check that both continue from their current colors. Reduced Motion should switch immediately. Sample the settled palette after 550 ms. On tall phones, check above the snake’s eyes for a horizontal seam where the image used to end against the gradient.

[Home with an AZERTY keyboard](../art/review/home-azerty.png)

Startup used to create a session immediately from the saved mode. The player scene test now checks that Home waits for a choice, even after visiting Language. Check that Pause → Home → the same mode resumes the attempt. A reload should highlight the saved mode and wait again.

The original steering hint assumed WASD and the bindings used logical letters. Keep steering tied to physical positions and derive the hint from the active layout. The keyboard suite checks QWERTY, AZERTY, Colemak, arrow keys, key releases and logical-only events. With the local Web server running and Playwright available, run `node tools/check-home.cjs` and `node tools/check-languages.cjs`. Inspect the captures in `build/review`. English with AZERTY should show ZQSD, including after a Z press when layout access is denied. French with QWERTY should show WASD. Verify that Z moves the head up, that the touch landing cards work and that the language picker returns to the screen it came from.

## Offscreen objectives

The original marker tracked the exit even when a hidden pickup or a closed gate blocked progress. [Objective hints](../ui/objective_hints.gd) now use the live board state and interpolated camera position. Group like objectives by edge and reserve up to two clear spaces on each side. Ignore optional fruit, portals and hazards. Check gate access separately from the exit lock. After entering a gate, the release of a plate behind the snake must not recall it. Two Places exercises this on tick 16.

Run `node tools/check-hints.cjs` from Golf with Playwright available and the Web build served locally. Inspect eight Origins openings and the sampled turns in `build/review`. Historical references include the [12 openings](../art/review/hints-all.png) and [transitions](../art/review/hints-steps.png). Awakening should show two offscreen fruits grouped above the visible banana. In Synapse the switch and key disappear from the edge once in view. After both objectives, the mint arrow fades away as the real exit returns. The exit tile's shadow offsets its frame, so the [marker](../ui/exit_hint.gd) centers the frame at atlas coordinates (50, 47) before rotating.

The framing suite checks each campaign route at 20 samples per step, including visibility, direction, marker spacing and grouping. It also exercises the full board, four edges, corners, partial visibility, optional fruit, crowded edges, loss and Classic.

## Result and menu overlays

The old win footer and separate Game Over card used different positions, padding and opacity. The [HUD](../ui/hud.gd) now draws one 85% navy backdrop for results and menus. The [result view](../ui/result.gd) waits 450 ms after impact or arrival before covering the board. Wins and losses share a centered badge, heading, detail, primary action and navigation row. A menu replaces the result until Back is pressed. Check that the background never darkens twice.

Run `node tools/check-loss.cjs http://127.0.0.1:8147/ fr-FR` with the local Web server and Playwright. Compare the desktop, phone, landscape and square captures in `build/review`. Check wall and spike messages, Classic scores, touch retry, level selection, campaign victory, advancement and the final replay button. Only the Enter symbol should accompany the keyboard action label. The icon-only Home button beside the pause title was easy to miss. Check that Pause shows a labeled Home button left of Restart in both modes and that long titles clear the Levels or Game mode icon.

### Overlay input and collision feedback

The toolbar drew hover highlights before the overlay cleared its hit targets. Register hits and paint hover together only while gameplay controls are active. Run `node tools/check-loss.cjs` against the local Web build. It compares the toolbar pixels as the pointer moves behind Pause, Levels, Modes, Language and Game Over, and checks that active gameplay and settings controls still highlight.

The collision cross had a separate white stroke. Both strokes of the cross and the ring share the board's danger color. From Awakening, steer up into the wall and inspect the marker before Game Over appears. Compare with the [wall collision composition](../art/wall-hit.svg). The eyes keep their dark crosses.

The Classic camera used two separate buttons, so it lacked the label and current value shown together for other preferences. Check that **Camera** matches the Language row width on Home and in Classic Pause → Settings. Tap twice to verify both values and confirm the paused run stays intact. Campaign Pause → Settings should omit this row.

## Browser navigation

With the Web build running and Playwright on NODE_PATH, run `node tools/check-navigation.cjs http://127.0.0.1:8147/`. The mobile Chromium check covers Back and Forward, nested settings, the level picker, bounded history through pause and resume, and leaving Home for the previous site.

On Android Chrome and iOS Safari, enter from another page and try the system Back button or edge gesture. Check that a cancelled gesture leaves the current screen intact. Complete the gesture during play, then verify that the board stays paused. Open Settings → Language, switch apps, and return. Back should walk through Settings, Pause and Home before leaving the game. Also check that Back from a win or loss returns directly to Home.

## Native Back

The game owns the screen hierarchy in `app/main.gd`. Browser history connects through `input/web_history.gd`. Godot delegates Android Back to the scene because `application/config/quit_on_go_back` is disabled. The flow suite sends `NOTIFICATION_WM_GO_BACK_REQUEST` to the player scene and checks the paused attempt survives a trip through Home.

The current export preset is Web only. When an Android package is available, check both button and gesture navigation on a device. Only Back at Home should exit. Check that switching apps during a run pauses it, and that switching apps in Settings keeps that screen open. Native iOS relies on the on-screen controls.

## Installed web app

Run `tools/web`, then `node tools/check-pwa.cjs` with Playwright and Chromium. The test uses a temporary regular profile under the Pages subpath, checks Chromium’s manifest and installability diagnostics, simulates a one-use install invitation, clears the HTTP cache, launches and plays offline, and tests both a broken and a complete update. Check the actual browser confirmation and installed launch on Android and desktop Chrome. On iOS Safari, check Share → Add to Home Screen, launch from the icon, and confirm the install control is hidden.

The live-reload preview skips worker registration. For manual offline checks, serve the packaged directory on a separate localhost port with `python3 -m http.server 8149 --bind 127.0.0.1 --directory build/web`. The custom worker caches only the files in the fingerprinted release. The manifest uses the scoped start URL as its default identity. The worker verifies each response against the packaged bytes before installation. Updates wait for open game windows to close. Keep the worker URL stable.
