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
| campaign | All 12 winning routes and six expected failures passed. The independent shortest-path check passed for Two Places. |
| flow | Actual player scene, all 12 levels twice, matching 184-tick traces with sound and motion settings on and off. Also exercised cancellation, focus pause, loss, restart, developer length, stepping, save and playback. |
| collisions | 29 collision scenarios at 30, 60 and 120 simulated FPS, each with motion enabled and reduced. All 174 runs passed. |
| draw | 760 interpolation samples, including two single-head portal fixtures. Headless checks exercise code paths only. |

## Local browser run

The machine used an existing Playwright installation and Chromium headless shell. With Playwright on the standard Node module path and a matching installed Chromium, just run `node versions/golf/tools/browser.cjs` after building. Exact local invocation from the project folder follows.

```sh
cd versions/golf
NODE_PATH="$HOME/.cache/codex-runtimes/codex-primary-runtime/dependencies/node/node_modules" \
CHROMIUM="$HOME/Library/Caches/ms-playwright/chromium_headless_shell-1254/chrome-headless-shell-mac-arm64/chrome-headless-shell" \
node tools/browser.cjs
```

The script serves the release build on a temporary loopback port. Review captures in `build/review` at original scale. The script checks browser errors and waits for wins. Screen content, layout and readability require visual review. Keyboard turns cleared Awakening and Enter advanced to Lock & Key. The run includes pause, wall collision, retry, selector, debug playback, touch emulation, a joystick rim press, continuous turns, release, free dragging, toggling reduced motion and rotating to landscape.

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

Chromium on the Apple M1 Pro reported ANGLE Metal, WebGL 2, single-threaded release build. All twelve F8 replays won at 1100 × 800, totaling 3141 measured frame intervals across approximately 52.3 seconds of play. These are short level runs with gameplay effects and developer timing enabled. The timer records player frame intervals, including screenshot stalls where applicable. It does not measure display presentation latency.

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

With `tools/web --serve` running, run `node tools/check-transition.cjs` from Golf. Compare the 540 ms, 630 ms and Home captures in `build/review` for phone, landscape and desktop. Check that the eyes stay aligned and the title stays centered as the cards appear. Reduced motion and layouts without a mascot should skip the move. Rotate during the transition to check that the canvas takes over with the new layout.

## Keyboard feedback on the joystick

Keyboard commands previously went straight to the turn queue, leaving the visible grip idle. The grip now shows the latest held arrow or WASD key for at least 110 ms, even for a quick tap. In portrait, hold Right, press W, then release W and Right in order. Check for right, up, right and neutral. During a drag the grip should return to the pointer after keyboard feedback ends. Key releases only change the display and never queue a turn.

The grip previously jumped because the HUD drew the target offset directly. It now slides from its displayed position over 95 ms. The player scene test interrupts a slide with another key, checks the return to center and verifies that Reduced Motion skips the transition. The snake still starts on the first frame.

The initial Classic framing clipped the wall impact circle at the screen edge. Reserve half a cell on each side and check the entire red ring after driving straight into the right wall in portrait.

### Campaign progress

The inline plus was easy to miss and a solid selection color obscured progress. Keep checkmarks and empty rings in their own column, with an independent outline for the current level. Verify zero, [partial](../art/review/level-progress.png) and complete progress in the picker. The picker and mode menu count completed catalog entries using their original titles so an obsolete save entry cannot inflate the total.

## Home and keyboard layouts

[Home with an AZERTY keyboard](../art/review/home-azerty.png)

Startup used to create a session immediately from the saved mode. The player scene test now checks that Home waits for a choice, even after visiting Language. Check that Pause → Home → the same mode resumes the attempt. A reload should highlight the saved mode and wait again.

The original steering hint assumed WASD and the bindings used logical letters. Keep steering tied to physical positions and derive the hint from the active layout. The keyboard suite checks QWERTY, AZERTY, Colemak, arrow keys, key releases and logical-only events. With the local Web server running and Playwright available, run `node tools/check-home.cjs` and `node tools/check-languages.cjs`. Inspect the captures in `build/review`. English with AZERTY should show ZQSD, including after a Z press when layout access is denied. French with QWERTY should show WASD. Verify that Z moves the head up, that the touch landing cards work and that the language picker returns to the screen it came from.

## Offscreen objectives

The original marker tracked the exit even when a hidden pickup or a closed gate blocked progress. [Objective hints](../ui/objective_hints.gd) now use the live board state and interpolated camera position. Group like objectives by edge and reserve up to two clear spaces on each side. Ignore optional fruit, portals and hazards. Check gate access separately from the exit lock. After entering a gate, the release of a plate behind the snake must not recall it. Two Places exercises this on tick 16.

Run `node tools/check-hints.cjs` from Golf with Playwright available and the Web build served locally. Inspect the [12 openings](../art/review/hints-all.png) and [transitions](../art/review/hints-steps.png). Awakening should show two offscreen fruits grouped above the visible banana. In Synapse the switch and key disappear from the edge once in view. After both objectives, the mint arrow fades away as the real exit returns. The exit tile's shadow offsets its frame, so the [marker](../ui/exit_hint.gd) centers the frame at atlas coordinates (50, 47) before rotating.

The framing suite checks each campaign route at 20 samples per step, including visibility, direction, marker spacing and grouping. It also exercises the full board, four edges, corners, partial visibility, optional fruit, crowded edges, loss and Classic.

## Result and menu overlays

The old win footer and separate Game Over card used different positions, padding and opacity. The [HUD](../ui/hud.gd) now draws one 85% navy backdrop for results and menus. The [result view](../ui/result.gd) waits 450 ms after impact or arrival before covering the board. Wins and losses share a centered badge, heading, detail, primary action and navigation row. A menu replaces the result until Back is pressed. Check that the background never darkens twice.

Run `node tools/check-loss.cjs http://127.0.0.1:8147/ fr-FR` with the local Web server and Playwright. Compare the desktop, phone, landscape and square captures in `build/review`. Check wall and spike messages, Classic scores, touch retry, level selection, campaign victory, advancement and the final replay button. Only the Enter symbol should accompany the keyboard action label. Check that the settings title clears the Home button in long translations.
