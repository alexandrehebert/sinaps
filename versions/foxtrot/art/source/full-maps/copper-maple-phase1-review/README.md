# Copper Maple · Phase 1 visual review

[Open the review](review.html) · [Phase 0 evidence appendix](evidence.md) · [Game-rendered style board](style-board-1x.png) · [Runtime state atlas](runtime-atlas.html) · [File inventory](files.md)

## Proposed paintings

| Map | Clean, native game scale | Gameplay overlay | Camera framing |
|---|---|---|---|
| First Bites | [Painting](first-bites-clean.png) | [Registered](first-bites-registered.png) | [Wide](first-bites-wide.png) · [Tall](first-bites-tall.png) |
| Portal Crossing | [Painting](portal-crossing-clean.png) | [Registered](portal-crossing-registered.png) | [Wide](portal-crossing-wide.png) · [Tall](portal-crossing-tall.png) |

First Bites uses a HUD-free treatment of the original populated Copper Maple study. Portal Crossing interprets that direction as a single populated river landscape using the current registered river view as its layout reference. The activity on the west bank, the quieter eastern return cell, and the key below the locked east-bank gate distinguish its route from the three-pickup clearing. There is no forage in Portal Crossing's starting layout. All characters and effects **in the proposed paintings** are illustrations.

First Bites’ 13 × 9 board places berries at (3,2), crabapple at (6,6), pear at (9,2), Charlie at (2,8), and the exit at (6,-1). Portal Crossing’s 15 × 7 board places Charlie at (2,3), blue and amber endpoints at (4,3) and (9,3), the key at (11,3) and exit at (11,-1). Columns 6 and 7 block traversal. The river and its shelves have an irregular silhouette. The blue tint in the registered review identifies the actual blocked cells for judging perceived clearance.

## Registration and framing

One game pixel equals one pixel in each native clean PNG. First Bites uses a single uniform scale of 806/888 from the original painted guide span to the gameplay board width. The board origin on the resulting native sheet is (327,165). Portal Crossing uses 1440/1541 from the full source width to the native reference width; its board origin is (255,260). Nearest sampling and integer output dimensions introduce at most one pixel of rounding at the far image edge. No landmark-specific resizing or axis-specific fitting was applied to the paintings.

Grid lines are 62 px apart. White crosses identify cell centers, or the sill center for an exit. The bright gold polylines are the actual dash vertices read from the running `sluice_playable_boundary.gd` instance, including clearance and both banks. The pictures and grid have independent origins; the crosses are targets, not a claim that every painted pixel lands on the target. The amber spiral's center sits slightly east of its target in the proposal.

Wide and tall previews project the paintings into the observed 1440 × 900 and 480 × 800 starting camera views. The core uses the centered board position read from the game and the proportional viewport fit to its 1106 × 876 campaign size. Each portrait extension was painted around the registered central map. The captured camera requires woodland above and below the original landscape painting. The gameplay band is carried through at its registered size; the transition into the newly painted surroundings is confined to its outer woodland edge. Camera preview PNGs contain artwork only. The adjacent game captures include the real HUD.

## Measurements

[Native paired details with endpoint marks](measurements-1x.png). Widths are inclusive pixel spans picked at the recorded image scan lines. Allow roughly 1–2 px of picking uncertainty; these are visual widths, not collision rectangles.

| Native visible span | Current render | Proposed painting | Difference |
|---|---:|---:|---:|
| First Bites · berry cluster at its body | 66 px | 65 px | −1 px |
| First Bites · pear at its body | 50 px | 55 px | +5 px |
| Portal Crossing · horizontal gold key | 36 px | 42 px | +6 px |
| Portal Crossing · gate lock disk | 48 px | 49 px | +1 px |

## Evidence and limits

- Both native map captures are fresh renders of the checked-in Foxtrot scenes from a disposable copy. The copy used Foxtrot's launcher for a headless Web export, then Chromium with SwiftShader and Godot 4.6.3 Compatibility rendered offscreen at device pixel ratio 1. A temporary observer selected the scene and recorded its board transform and dash geometry. It did not load the Copper Maple debug build. Native readouts show a unit scale. The source tree and live debug window were not used as capture targets.
- The style board and the observed atlas contain direct rectangular crops from those renders at 1×. The eye, cloth and shadow visible in each crop are the live result for that moment. Four separate First Bites sessions used the existing Gold, Coral, Azure and Ivory profiles; the steering samples followed ordinary keyboard inputs. Their capture instants differ.
- The catalog plate uses a staged inspection view. Each of the 42 current idle cels and its matching shadow was displayed through First Bites’ existing berry sprite and shadow nodes at the same native position. This verifies how each cel renders there. It does not verify a natural spawn, species-specific height, movement, or correct habitat selection. The placement remains an apple/berries/pear-only layout in the real map.
- The atlas distinguishes captured states from on-disk runtime texture previews. It includes the 42 items and applicable frame rows, 16 facings and five bite/chew states for each profile, defeat layers, bandana masks, the carried key and scene-declared Autumn textures. Full blink/gaze transitions, dye and shadow during all turns, key insertion, portal transit through tail clearance, all encounter effects and device performance remain unverified. No Phase 2 prototype, layer bake or integration was performed.

## Decisions for visual approval

1. Are the First Bites clearing and Portal Crossing riverbank a coherent pair at the shown scale? Review the river’s blocked-column overlay and the amber return marker in particular.
2. Should the pear and key return to their current visible widths? The proposed scale correction is approximately 5 px and 6 px respectively. The berry and gate disk already match within picking uncertainty.
3. Does the woodland continuation work in portrait for both maps?

Approval here concerns the visual target. Phase 2 requires a separate instruction.
