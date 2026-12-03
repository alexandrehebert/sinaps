# Charlie body-shadow footprint v1

The original gameplay-board snake in [Twilight artwork](../round-01/a-twilight-v1.png) has a substantial continuous supporting shadow beneath its cream body. The previous map-style revision matched darkness and pixels but hid most body coverage under the snake, leaving a disproportionately exposed head shadow.

The body cast now keeps the full ribbon width (previously 90%) and shifts 5 native px toward screen south (previously 2). This exposes a wider band without moving or raising the body. Its shift blends smoothly through the elevated flexible neck toward the retained head offset of `2 + height × 0.45`. Actual ground contact is now a separate red mask on the true ground ribbon; green cast coverage uses the displaced ribbon. Both feed the same existing bounded final opacity pass, so joins cannot stack darkness. Floor/tail offset is applied once.

The unchanged arena contract supplies plum #160f22, 3×3 world pixel clusters and stepped opacity [0,.16,.30,.46,.65,.82]. Contact remains .82, cast .65. Head footprint, paint, body geometry, movement and source art are retained. Match both the artwork’s footprint and the map’s rendering: shadow consistency is mandatory art acceptance, equal to anatomy and texture. The cream jaw/belly continuity defect remains deferred.

## Before / after

Identical current actor and pose on the approved map; before left, after right. Enlargements use nearest-neighbor sampling.

![East comparison](review-east-before-after-4x-body-v2.png)

![Turn comparison](review-turn-left-4x-body-v2.png)

![Current full map](review-map-after-body-v2.png)

[Eight-second turn comparison](body-shadow-v1.mp4): 24fps, native above, 3× detail below; both turn senses, before left / after right. Native lossless source frames are retained in native-frames-v1.zip; H264 is lossy.

## Verification and limits

- Component: 76,519 checks / 384 poses, 32 headings, lengths 1/2/3/10 and lifts 0/6/12; grounded projection retained exactly once.
- Final native body-v2: shared opacity palette and exact 3×3 blocks, maximum 209/255, 94,563 nonzero alpha samples across 32 headings; authored-view independence, unchanged shadow-off actor/map, exact pause and toggle restoration, stable runtime SHA256. Probe under a straight full-width belly: 36 → 252 exposed shadow pixels and alpha sum 23.44 → 111.11 in the same floor region. This is a footprint regression measurement, not an artistic score.
- Both turn senses, five other headings, lengths 1/2/10, lifts 0/12 and full map stills; 192 motion PNG frames archived and verified byte-for-byte/CRC. MP4 independently decoded for dimensions, duration and first-frame proof.
- All 18 required engine suites pass. Historical tests retain their existing image-import warnings. Restricted component run emitted the known macOS certificate-access diagnostic but completed its geometry checks; graphical native checks and full suite ran outside the sandbox cleanly.
- 292 protected artwork/head/environment files unchanged from the original factory baseline. Native macOS Godot 4.6.3 Compatibility / Apple M1 Pro checked; current map launcher refreshed cleanly.
- body-v1 is a successful static-only trial, not motion/platform evidence. body-v2 is final native evidence. Artistic approval and Web/phone rendering remain open.
