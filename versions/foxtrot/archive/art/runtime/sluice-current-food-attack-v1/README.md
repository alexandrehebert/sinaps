# Foxtrot food-attack faces

This set adds food-contact expressions to the current eight-heading Foxtrot
heads. Each PNG has exactly the same canvas size, socket, body overlap, scarf,
and orientation as its matching `sluice-current-heads-v2` idle frame. Only the
mouth and lower-lip patch changes. The registration data is in `poses.json`.

The atlas order follows the current head grid: Up, Up-right, Right, Down-right,
Down, Down-left, Left, Up-left. The five views with visible muzzles use a small
open bite with a muted coral tongue. The three rear views keep the back of the
head and remain mouthless by design; the overhead camera cannot see their
muzzles, so drawing a front-facing mouth there would break the turn.

| Heading | Attack face | Reason |
| --- | --- | --- |
| Up | `up-head-attack.png` | Rear view; same pixels as idle |
| Up-right | `up-right-head-attack.png` | Rear 3/4; same pixels as idle |
| Right | `right-head-attack.png` | Open muzzle |
| Down-right | `down-right-head-attack.png` | Open muzzle |
| Down | `down-head-attack.png` | Open muzzle |
| Down-left | `down-left-head-attack.png` | Open muzzle |
| Left | `left-head-attack.png` | Open muzzle |
| Up-left | `up-left-head-attack.png` | Rear 3/4; same pixels as idle |

[`verification.json`](verification.json) records the eight frame dimensions,
socket offsets, transparent bounds, and a pixel-diff check: only the listed
mouth patches change, and each rear-facing frame is pixel-identical to idle.

For game use, load the matching `*-head-attack.png` beside the current
`*-head-fill.png` and swap textures on the same registered head sprite while
the food attack is active. Keep the same socket and transform. Restore the idle
frame during recovery. Heading selection and attack timing remain owned by the
gameplay state: use the live visual heading at contact, retain the chosen view
through the bite hold, and restore its matching idle frame before recovery ends
or another food attack starts. This covers an immediate turn, adjacent food,
pause/reset, and game-over without changing collision or score timing. Keep
nearest-neighbor filtering and transparent pixels; the frames themselves need
no per-view re-alignment.

The source painting is
[`art/source/sluice-current-food-attack-grid-v1.png`](../../../../art/source/sluice-current-food-attack-grid-v1.png).
The repeatable registration command is `python3
versions/foxtrot/tools/art_pipeline/prepare_food_attack_heads.py` from the repository root
in the Foxtrot art environment (Pillow required).
