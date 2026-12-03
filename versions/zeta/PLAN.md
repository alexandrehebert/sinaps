# Zeta Plan

**This roadmap is specific to the Zeta prototype. Epsilon is the current version of SINAPS**, and [Epsilon's roadmap](../epsilon/PLAN.md) is the default project plan. The milestones below apply when work on Zeta is explicitly requested.

The browser workshop is the completed foundation. The next milestone is to choose a renderer for Charlie in the browser. Use the imported art for like-for-like renderer measurements and the approved Godot v10 comparison as the artistic reference. [Workshop](README.md) · [Approved Godot comparison](../epsilon/art/previews/round-17-arena/reference-pose/comparison-v10.png)

## Milestones

1. **Choose the renderer.** Compare the fitted master, Godot reference, and Phaser candidate at equivalent grid scale. Examine scale rhythm, cream underside, inside and outside corners, and the head, fabric, and tail joins. Test lengths one through three, growth, and a bulge through a turn. Keep the world light direction steady. If the built-in Rope falls short, use the smallest renderer extension that closes the measured gap. Review the native captures with Alexandre before producing dependent artwork.
2. **Build the first solo.** Add one arena and a start, play, result, and replay loop. Use a fixed-step TypeScript grid model, a two-turn queue and persistent direction intention, seeded food placement, collisions, and one point and one cell per ordinary food. Test reverse turns, rapid inputs, tail release, a full grid, restart, and focus loss. The dynamic joystick needs ownership of the active touch, cancellation handling, and protection against accidental scrolling. Verify keyboard and touch from the same direction contract.
3. **Coordinate food and animation.** Review eight foods for the pilot biome, then connect anticipation, bite, disappearance, and digestion to a single consumption event. Verify pause around contact, two closely spaced meals, growth during a turn, and the bulge through to the tail.
4. **Build the pilot screens and content.** Assemble the start screen, bandana selection, play, pause, and results. Keep recoloring on the fabric and measure asset weight and memory on the pilot biome. Check screen readability, accessibility, and focus with the final art.
5. **Add a pilot campaign.** Prove one blue/orange portal pair with a shared clip and a discontinuous body history. Then add an irregular route with the accelerated exit, a linked switch and gate, and a clearly signaled hazard. Verify occupied tiles, crossings, pause, and a single finish before adding more content.
6. **Verify browser release.** Use real Safari on iPhone, Chrome on Android, and desktop browsers. Exercise the initial visit, repeat visit, subdirectory deployment, network recovery, audio unlock, unavailable storage, cache updates, and long sessions. Record download, frame time, and memory measurements. PWA, offline mode, store or desktop distribution, and multiplayer remain separate decisions. Local duel needs simultaneous movement resolution.

## Verification

The workshop baseline was checked on macOS on November 28, 2026 with Node 26.13.0 and npm 11.20.0.

| Check | Recorded result |
| --- | --- |
| `npm test` | 16 passed, including manifest contracts, snapshot integrity, registration, pause, and cleanup on direct scene destruction. |
| `npm run build` and `npm run assets:check` | Build passed and the original 37 imported files matched their Epsilon sources at import time. |
| Desktop browser development server | The workshop rendered at 1280 × 900 and 390 × 844, with nine selectors and eight foods per assortment. The small viewport fit without horizontal overflow. |
| Static build at `/zeta/` | Assets loaded. Pause and straight or curved pose controls worked with consistent accessible state. |

The browser baseline used a desktop browser in both sizes. Actual iPhone and Android runs, tactile gameplay and controller checks, WebGL context recovery, long-session metrics, and release validation are pending. The recorded build was approximately 1.379 MB of minified JavaScript, reported by Vite as 361.69 kB gzip. A device loading budget is still to be measured.
