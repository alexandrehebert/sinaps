# Epsilon player journey

This is a proposed screen flow for the first playable solo, with later campaign and duel branches. The artwork is a visual concept, not implemented UI, artistic approval or device evidence. The [game design](GAME-DESIGN.md) defines the rules; the [roadmap](PLAN.md) tracks implementation.

## Visual walkthrough

The proposed visual language carries Charlie's illustrated portrait into menus and preserves the plum stone arena for play: cream type, fine muted brass outlines and coral primary actions. Keep the center of each screen quiet and the primary action easy to find. Settings use simpler panels with less foliage than the home screen.

![Eight-screen solo journey concept v2](art/previews/round-22-player-journey/journey-board-v2.png)

![Settings, controls and loading failure concepts v1](art/previews/round-22-player-journey/settings-recovery-v1.png)

The [standalone loading concept](art/previews/round-22-player-journey/loading-screen-v1.png) explores the first-launch composition in more detail. Its 68% is an illustrative value. Production progress, text and controls must be live UI, with an indeterminate state when progress cannot be measured. [All versions, exact prompts and review notes](art/previews/round-22-player-journey/README.md)

## First game and return visits

On a first visit, introduce Charlie, choose a bandana, select an arena, show its edge rule and wait for Start. A saved bandana avoids repeating customization on every visit. Bandana changes stay available from Home. Only Arcade and produced arenas are selectable in the first solo build; mode selection expands when the other modes are ready.

```mermaid
flowchart TD
    Launch[Open game] --> Boot[Startup loading]
    Boot -->|Ready| Home[Home]
    Boot -->|Failure| BootError[Startup recovery]
    BootError -->|Retry launch| Boot
    Home -->|Play: first visit| Bandana[Bandana]
    Home -->|Play: saved bandana| Arena[Mode and arena]
    Home -->|Bandana| Bandana
    Bandana -->|Continue play setup| Arena
    Bandana -->|Back or finish customization| Home
    Arena -->|Continue| Load[Load selected arena if needed]
    Arena -->|Back| Home
    Load -->|Ready| Ready[Ready: rules and Start]
    Load -->|Failure| Error[Arena loading failed]
    Error -->|Retry| Load
    Error -->|Home| Home
    Ready -->|Start| Play[Play]
    Ready -->|Back| Arena
    Play -->|Pause or focus lost| Pause[Pause]
    Pause -->|Resume explicitly| Play
    Pause -->|Restart| Ready
    Pause -->|Home| Home
    Play -->|Collision or full board| Results[Results]
    Results -->|Replay: explicit start| Replay[Reset same arena; load only if needed]
    Replay -->|Ready and still focused| Play
    Replay -->|Focus lost| Pause
    Replay -->|Load failure| Error
    Results -->|Change arena| Arena
    Results -->|Home| Home
    Home --> Settings[Settings]
    Pause --> Settings
    Settings --> Controls[Controls]
    Controls -->|Back| Settings
    Settings -->|Back to caller| Return[Home or Pause; never auto-resume]
```

The board shows the screens, while this map defines their branches. Arena loading is transient and omitted when assets are already ready. Ready is separate from Play: no moving snake and no active joystick before Start. Replay itself is an explicit start action, keeping a cached retry one action away. Restart from Pause returns to Ready. Back preserves setup selections; it never starts a run.

## Screen responsibilities

| Screen or state | Player sees and does | Return and state rules |
| --- | --- | --- |
| 01 Startup loading | SINAPS identity, localized status, measured progress or an indeterminate indicator. | Open Home after startup succeeds. On startup failure offer retry/reload; Home is available only if the app shell is ready. |
| 02 Home | Charlie portrait, Play, Bandana and Settings. | Play uses the saved bandana or opens first-time bandana selection. |
| 03 Bandana | Same portrait and in-game preview, coral/leaf, gold/star, cyan/wave and ivory/flower swatches, a visible selected state and confirmation. | Persist the confirmed cloth choice. Keep Charlie's skin and abilities unchanged. Return to the screen that opened customization, or Continue to arena selection during play setup. |
| 04 Mode and arena | Initially Arcade and Twilight Forest, a preview, closed-edge rule, Continue and Back. | Preserve confirmed choices. Expand the mode list only as playable modes are delivered. |
| Arena loading | Same loader family, status naming the selected arena, progress if known. | Keep gameplay inactive. Failure opens recovery; a successful initial setup opens Ready. |
| 05 Ready | Actual starting arena and Charlie, edge rule, input hint and Start. | Board stays still. The concept board abbreviates the rule and input hint; production must include both. |
| 06 Play | Whole arcade arena, score, best, pause control and a floating joystick only while a touch owns it. | Keep the thumb area below the board. Focus loss pauses and clears active touch/turn intent before a fresh explicit resume. |
| 07 Pause | Frozen arena, Resume, Restart, Settings and Home. | Returning from Settings stays paused. Freeze movement, digestion and hazards together. |
| 08 Results | Final score, record when applicable, expressive Charlie inset, Replay, Change arena and Home. | Save the result once. Replay resets the same arena without repeating setup; unavailable assets use the loading/recovery path. |
| 09 Settings | Language, Music, Sound effects, Reduced motion and Controls. | Apply supported changes immediately and persist them. Back returns to Home or Pause according to entry context. |
| Language chooser | English and Français, current selection and Back. | Detect a supported locale on first launch, then honor a saved explicit choice. Refresh visible UI after a change. This subview is specified here but not pictured. |
| 10 Controls | Touch-and-drag demonstration, keyboard arrows and controller stick/D-pad hints. | Back to Settings. Keep configurable-key support in the controls implementation scope; the concept is a help screen, not a finished remapping UI. |
| 11 Arena loading failed | Clear failure message, Retry and Home; no continuing progress animation. | Retry the selected arena. Do not imply that a failed arena is playable offline. |

## Settings and interaction details

Use separate music and sound-effect levels, a persistent reduced-motion preference and a language chooser. Reduced motion removes decorative leaf drift and nonessential transitions while keeping gameplay and hazard warnings readable. The concept depicts Reduced motion on as an example, not a decided default. A stored language applies to the Web loader where available; otherwise use a supported detected locale and keep the status understandable.

Give all actions visible focus states and meaningful labels for touch, keyboard and controller use. Use a selected outline and motif/checkmark as well as bandana color. Fit larger French labels without truncating primary actions. The joystick appears at an allowed touch position, releases on cancellation and never intercepts menu buttons. The Play image's visible joystick represents an active touch, not a permanent on-screen control.

If local storage is unavailable, allow the current session to continue and explain that settings or records cannot persist. Offline and cached-version messaging must reflect actual availability. Installation, cache updates and offline-ready states belong to the later installable Web release.

## Later branches

| Milestone | Journey extension | Views still to design |
| --- | --- | --- |
| Campaign pilot | Home → Campaign → level selection → objective and Ready → route play → exit transition → completion → next level or retry. | Progress/level selection, objective HUD, following-camera route view, completion and next-level action. |
| Local duel | Home → Duel → player/controller assignment → two bandanas → both ready → countdown → shared play → round result → match result → rematch. | Assignment/ready states, two-player HUD, draw and winner states, round/match distinction. |
| Installable Web release | Startup → valid installed/cached version → ordinary Home flow, with accurate offline and update states. | Install guidance where supported, update availability and failure states. Apply an update outside an active run. |

These branches keep their existing roadmap order; the current images explore solo, settings and recovery. No account, shop, currency or new game mode is introduced by this journey.

## Review and implementation acceptance

Concept review is pending. Review loading composition, screen hierarchy, Charlie's identity, readable buttons and the balance between illustrated menus and the approved arena before producing final UI assets. Generated sheets can approximate anatomy and tile placement; they do not replace the fixed Godot reference. Journey board v1 copied extra reference foods; v2 removes them. All versions and prompts are retained.

When implementing, verify a first visit, a return visit with saved settings, bandana changes, selection and Back, cold and cached arena loads, failure/retry, initial Start, replay, pause/restart, settings entered from Home and Pause, focus loss during play and replay, and storage failure. A loading failure must not advance gameplay or save a result. Returning from settings must not move Charlie until Resume. Restart and replay must clear the old score and turn queue.

Review English and French, long labels, touch safe areas, visible focus, joystick cancellation and reduced motion on desktop, iPhone Safari and Android Chrome. Measure startup and capture native gameplay separately from these concept images. No runtime, browser or phone verification is claimed by this document.
