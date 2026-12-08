# Epsilon roadmap

This roadmap is for the retained Epsilon Godot project. [Foxtrot](../foxtrot/README.md)
is the current SINAPS version. See the [Epsilon overview](README.md) for
the runnable review and the [visual review history](docs/REVIEW-HISTORY.md)
for the earlier development notes.

## Next work

- Review the integrated moving Charlie against the approved fixed
  [Twilight Forest v10 reference](art/previews/round-17-arena/reference-pose/comparison-v10.png).
  The fixed reference was approved on November 28, 2026. Keep judging the
  map's shadow tint, intensity and pixel clusters alongside the silhouette
  and pose. [Production checks](PRODUCTION.md)
- **Bandana v6 was rejected.** Preserve the retained implementation and
  artwork until the user requests further bandana work.
  [Feedback record](art/previews/round-62-bandana-game/REVIEW.md)
- **Continuous cream jaw and belly remain deferred.** The transition can
  expose green between the jaw and the cream body. Fit the flexible neck
  surface and inspect both turn senses, vertical transitions and short
  bodies. Compare the [raised-neck sprite study](../../art/raised-head-height-shadow-v2/README.md)
  with the [original Twilight gameplay crop](../../art/raised-head-original-gameplay-v1/original-twilight-arena-reference-v1.png)
  at 48 px per tile. Motion, turn attachment and integration of that study
  remain open. [Movement and artwork contracts](COORDINATION.md)
- For playable solo, retain the head-led ground path and integrate
  collision-validated joystick steering, occupancy, food contact and
  accepted growth. The retained preview uses scripted fixtures.
  [Game design](GAME-DESIGN.md) · [Player journey](USER-JOURNEY.md)
- Review subtle ambience and food idle motion at their fixed pivots,
  including a still or reduced-motion state.
  [Canopy correction evidence](art/previews/round-17-arena/canopy-v2/README.md) ·
  [Food and biomes](FOOD-AND-BIOMES.md)
- Test the current Web export in a desktop browser and on iPhone Safari
  and Android Chrome. The earlier [Web proof](art/previews/round-19-web-proof/README.md)
  records its own desktop evidence. [Loading screen](#loading-screen)

## Loading screen

The representative Web proof implements a lightweight English/French startup screen with measured or indeterminate progress, failure/retry and a handoff after the first rendered review frame. Desktop browser verification is recorded with the proof; phone acceptance and visual approval remain pending. Carry this behavior into the playable solo flow for arena and biome changes. The Web startup screen must appear while the engine and initial package download, before Godot can draw its interface.

The [loading-screen concept v1](art/previews/round-22-player-journey/loading-screen-v1.png) explores the composition and palette. It is a flattened proposal, not a working loader; its percentage is illustrative. Review it alongside the [player journey](USER-JOURNEY.md).

- Show SINAPS identity, a readable localized status and actual progress when measurable. Use an indeterminate indicator when the total is unknown; never invent a percentage. Match the game's art direction and honor reduced motion.
- Load the selected arena's required assets before entering play. Keep simulation and gameplay input inactive until loading succeeds, then preserve the explicit start action. Cached replay should proceed without an artificial delay.
- Provide a clear failure state and retry action. Explain offline or cached-version availability accurately; the installable Web milestone adds the full cache and update flow.
- Accept the first implementation after checking cold and cached starts, slow and interrupted downloads, failed asset loading and retry on desktop, iPhone Safari and Android Chrome. Record startup timings, check English and French text, safe areas and reduced motion, and verify that no blank gap or premature gameplay appears between the Web loader and Godot. [Screen behavior](GAME-DESIGN.md#loading-and-offline)

## Player journey

The [screen flow and concept boards](USER-JOURNEY.md) now map first launch, Home, bandana choice, arena selection, Ready, Play, Pause, Results, Settings, controls and loading recovery. Solo journey v2 removes the extra reference food from the first board. Visual review, final UI assets and interactive implementation remain pending.

Review the screen hierarchy and transitions before building the playable-solo interface. Implement and check first and return visits, saved choices, Back navigation, one-action replay, settings from Home and Pause, explicit resume after focus loss, loading retry and storage fallback. Review English and French on desktop and phone. Campaign, duel and install/update screens extend this journey at their existing milestones.

## Languages

The game will support multiple languages, starting with English and French. The arena and motion controls exercise Godot’s gettext support through the [French catalogue](localization/fr.po). English source messages provide the fallback.

- Put player-facing text in translation messages, including menus, prompts, accessibility labels, results and names shown from game data. Keep gameplay IDs, saved data keys and developer diagnostics independent of language.
- Translate complete messages before substituting values. Use Godot plural messages for count-dependent sentences. Keep a shared glossary for Charlie, bandanas, biomes and mechanisms.
- In the first playable build, default to the detected supported locale, allow an explicit language choice in Settings, and persist it. Rebuild or refresh visible controls when the language changes.
- Check catalogue coverage and format placeholders. Review English and French on phone and desktop for clipping, font coverage, input hints and missing text. Verify the catalogues in the packaged Web build.

## Milestones

| Stage | Deliverable and review |
| --- | --- |
| Design and visual reference | The initial biome studies, portrait and screen proposals, and the approved fixed Godot arena establish the direction. Review dependent art against the approved layout before expanding production. |
| Art library | The directional review implements head and bandana layers, eight views, opening jaws, continuous corners, one tail and short/long bodies. Review the resulting art and view changes, then complete impact poses, customization and gameplay clearance. Deliver editable sources, transparent exports and anchors, and previews. The 72 production-finish foods, separate shadows and 20 mechanism key poses are available in their dedicated review gallery. Art approval, food idle loops, actual-floor checks, state animation and in-game checks are pending. |
| Godot and Web proof | The pinned single-threaded Web proof, localized startup loader and cache-free source rebuild are delivered with desktop Chromium evidence. Real iPhone Safari and Android Chrome checks remain open for cold/cached and slow loading, readability, safe areas and audio activation when sound is introduced. A clean Git checkout build and byte reproducibility remain unverified. |
| Playable solo | Implement the reviewed player journey: selection, arena loading, explicit start, play, score, local record, result, replay, settings and controls. Test Back and settings return paths, saved preferences, loading failure and retry, the two-turn buffer, held-stick intent, reversal rejection, entry into a vacating tail cell, a full board, and explicit resume after focus loss. |
| Arena and portal rollout | Review the 13 legacy Charlie levels for conversion and target three polished arenas across forest, desert, and ice. Validate both portal directions, blocked exits, long bodies, and multiple transit breaks. |
| Campaign pilot | Start with one irregular Clearing route, camera follow, placements, and an exit. Add a linked switch and door, a portal pair, and one warned hazard in separate passes. Add other mechanisms after the first route is playable end to end. |
| Local duel | Two players on one screen, distinct bandanas, controllers or a shared keyboard, simultaneous movement and collision resolution, and rematch. |
| Installable Web release | Reproducible export, PWA install and cache/update checks, settings, records and progression. Verify on real phones and desktop before release. |

Native stores, online multiplayer, gameplay variants such as cannibalism, and a Switch 2 release are separate decisions. The campaign and other biomes can expand after the pilot checks. [Game design](GAME-DESIGN.md) · [Technical stack](STACK.md)

## Review workflow

Run Godot outside Codex's restricted sandbox for both native reviews and headless checks. [Shared Godot launch rule](../../AGENTS.md#version-specific-verification)

Name the deliverable and its acceptance checks before a new goal. Show recorded engine output for runtime changes and use the original illustration for a matched visual comparison. Capture a clean frame and a guide frame when placement matters. Keep approved choices here and save actual evidence with the assets or in the production guide. Parallelize independent art lots by biome or asset group and integrate the shared index centrally. [Production and verification](PRODUCTION.md)

Record each completed change in the [main changelog](../../CHANGELOG.md), with its own history page, all generated media and immutable snapshots. Keep the description, actual checks and review status with that entry. Run the [history check](../../history/README.md#record-the-next-change) before reporting completion.
