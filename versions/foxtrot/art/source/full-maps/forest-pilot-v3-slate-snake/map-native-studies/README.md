# First Bites map-native snake studies

Four original character concepts drawn for the clay, fern, limestone,
and shaded roots of the [First Bites v3 painting](../../forest-pilot-v3/first-bites-cleanup.png).
The map-only scene supplies all palette and lighting references. Each
study has the same visible full-body pose, left-lit shape planes and a
short dusty plum ground shadow. The head, eye and body color masses are
hand-authored on a two-native-pixel grid.

| Study | Full First Bites view | Visible head target |
| --- | --- | --- |
| Slate | [Full map](art/slate-first-bites.webp) | 86 px |
| Fern | [Full map](art/sage-first-bites.webp) | 86 px |
| Limestone | [Full map](art/limestone-first-bites.webp) | 82 px |
| Bark | [Full map](art/root-first-bites.webp) | 88 px |

The width refers to the side-facing artwork's silhouette, excluding the
shadow. These profiles are just wider than the approximately 76 px v3 gate
leaves. The movement cell remains 62 × 62 px. The side-facing head spans
more than one cell in this static view. Its fit on turns, the exit approach,
and other facings remains to be verified.

[Native-scale comparison with map materials](art/four-snakes-at-1x.webp) ·
[Facial details at 3×](art/four-faces-at-3x.webp) ·
[Drawing and staging source](draw_studies.py)

The staged images use the existing First Bites terrain transform and the
same board-space pose in every map view. They are static concept plates.
Native texel grouping is built into the isolated sprites. Game rendering,
animation, clipping and gameplay readability remain unverified.

From the repository root:

```sh
versions/foxtrot/.venv/bin/python versions/foxtrot/art/source/full-maps/forest-pilot-v3-slate-snake/map-native-studies/draw_studies.py
```
