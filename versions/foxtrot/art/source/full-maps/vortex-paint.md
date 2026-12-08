# Registered floor vortex artwork

[Campaign paintings and prompts](populated-campaign-v1/README.md) · [Biome Court paintings and prompts](populated-biome-court-v1/README.md) · [Crop centers and scales](vortex-paint-registration.json)

[Current populated studies](vortex-paint-v2/README.md) · [Live map references](live/README.md) · [Detail comparison](../../review/runtime-vortex-paint-v2/README.md)

The atlases use the painted hollows, planks, cracks, and reflected colors
from the populated compositions. Each crop uses one scale on both axes
and puts its core at the center of a 164 × 164 native cel. The baker
consolidates isolated texture into connected folds, fades whole patches
into the live floor, and allocates up to 32 colors to visible paint on
the two-pixel terrain grid. The warm accents and dark centers read
against both ice and basalt.

| Live scene | Blue cell | Amber cell | Paint source |
| --- | --- | --- | --- |
| Portal Crossing | (4, 3) | (9, 3) | [Forest paint with ice ridges](forest-vortex-campaign/README.md) |
| Vortex Riff | (13, 3) | (22, 3) | [Forest paint with basalt ridges](forest-vortex-campaign/README.md) |
| Tidebreak | (6, 7) | (11, 5) | Revised harbor painting with broken planks |
| Biome Court | (4, 5) | (14, 11) | [Forest painting](forest-court-portal-seal/open.png), [Forest adaptations for Desert, Snow, Volcanic, and Urban](forest-vortex-courts/README.md), and the populated paintings for Sea, Tropical, and Temple. |

Portal Crossing and Vortex Riff use the Forest-style painted blue opening
at rest. Amber opens during the one-way crossing and seals through eight
registered cels when the tail clears. The scene overrides select these
campaign atlases. The campaign uses the same idle lens as Forest, with a shorter 1.5-tile
reach on the narrow shelves. Transit rules still apply. Tidebreak and the courts keep bidirectional travel.

The Forest, Desert, Snow, Volcanic, and Urban Courts' blue openings stay visible.
The amber exit in each court has eight registered
cels that contract the dark opening to a hairline of warm light. It stays
sealed on a side pass, opens on a direct approach or when a crossing starts,
and seals after the trailing body clears. The pale blue and amber floor seams
share the atlas with the mouths, so the screen pass bends them with the
crowns. The wider 232-pixel cels capture the seam tips at the same uniform
scale. The four adaptations use matching base plates to identify the changed
paint before indexing the palette. This keeps the surrounding terrain from
consuming paint colors or being redrawn inside the atlas. The screen pass twists
the crown, terrain and actors within 1.9 cells of each mouth and strengthens
during traversal. The [earlier lensed-trail study](snow-court-black-hole/generated.png)
baked the broad swirl into the artwork. The small rings leave the surrounding
ice's twist to the shared screen pass. Keep the screen copy and draw bounds
in sync with the active biome's lens radius. At 1×, compare both rings with
the screen pass enabled and disabled, check that the ice bends with the ring,
and review the complete swallow and emergence in motion.

The original Forest atlas includes its surrounding shade in the paint. The
adapted atlases mask out unchanged floor pixels, so Forest's broad shade
would disappear if it were left to the atlas. They use a ground-shade pass
beneath the painted arcs with no extra texture. Keep the lens enabled at
zero transit aperture when binding a Forest-style campaign atlas.

At the sealed orange exit, the first screen pass bends the ground before
Charlie and nearby props draw. A second pass applies one quarter of the
original warp strength to the scene with the actors present. The blend
returns to the single full-strength pass as the exit opens. The earlier
single-pass sealed effect bent Charlie and the ice by the same amount.
Compare the same one-tile pass with the split enabled and disabled. At full
aperture, verify that the floor-only pass is hidden.

The crown-lensing pass uses the shape of the two painted
ribbons to bend the terrain farther along their curves. The same weights add a
light blue or amber tint to the floor before the portal art and actors are
composited. Set `vortex_crown_lensing` to `false` in
[`snow.tres`](../../../game/sluice/art/biomes/snow.tres) to restore the saved
screen-lens settings. The previous portal crowns are saved in
`snow-portal-crown-vortex-paint.png`.

The earlier [Snow Court iris study](snow-court-iris/opening.webp) uses 13 cels
per mouth. The original animation scaled the entire
painting, including the rim, so the vortex looked as if it grew out of the
ground. The iris keeps its frost rim fixed and retracts overlapping blades
to reveal a recessed shaft. The two mouths keep their blue and copper
accents in every pose. The floor shader holds the open blade artwork still.
For iris revisions, compare the closed, midpoint, and fully open cels at the
same cell center. Check that the aperture widens inside the rim and that the
rim's coverage stays fixed through the close.

Rebuild from the repository root with Pillow 10.1 or newer.

```sh
python3 versions/foxtrot/tools/art_pipeline/prepare_vortex_paint.py
python3 versions/foxtrot/tools/art_pipeline/check_sluice_pixel_art.py
```

Pass `forest-portal-seal` to rebuild the original Forest Court atlas. Pass
`desert-forest-style`, `snow-forest-style`, `volcanic-forest-style`, or
`urban-forest-style` to rebuild the corresponding adaptation. The earlier
atlas inputs remain available for source review.
