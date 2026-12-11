# Five original Forest bandanas

[On all five snakes at gameplay scale](review/five-original-bandanas.webp) ·
[Cloth details at 2×](review/bandana-details-at-2x.webp)

| Snake | New silhouette | Full First Bites render |
| --- | --- | --- |
| Willow | Blue wrap with two backward ribbons | [Willow](review/willow-first-bites.webp) |
| Flint | Ochre square bib with a folded hem | [Flint](review/flint-first-bites.webp) |
| Limestone | Moss-green forked pennant | [Limestone](review/limestone-first-bites.webp) |
| Bramble | Oat-colored sash crossing to a side knot | [Bramble](review/bramble-first-bites.webp) |
| Lichen | Brick-red kerchief with a rolled, round hem | [Lichen](review/lichen-first-bites.webp) |

The shapes, folds, hems and knots are original pixel polygons authored
with the First Bites palette and the five snake heads in view. Every
right-facing cel keeps the 145 × 152 px attachment canvas and has its own
alpha, dye shades and cloth tip. All five exports use the existing dye
shader and neck transform. The stock cloth asset appears only in the
baseline fixture.

In the disposable Godot Web capture, the same legal 62 px route, occupied
cells and head socket matched the previous rig check. The renderer
reported a different original cloth texture for each snake.
[Capture checks and cloth-tip coordinates](review/fit-check.json)

To reproduce, run [draw_bandanas.py](draw_bandanas.py) with the Foxtrot
Python environment. Pass `--project` with a disposable staged Foxtrot
review project to add the cels and fixture. Capture the native review mode
with the pass prefix `PASS: five original Forest bandanas` and assemble
the plates with [build_review.py](build_review.py).

These are right-facing stills. The other facings and cloth motion remain
open. The production assets and game are unchanged.
