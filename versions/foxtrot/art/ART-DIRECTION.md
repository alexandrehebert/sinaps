# Foxtrot artwork direction

Foxtrot's Sluice is a warm, tiled ruin built around an olive snake with
dark ink, gold diamonds, a saffron scarf and cream scutes. Use the native
continuous board as the working color and scale reference. Forage can be
bright and organic. [Forage shapes](review/sluice-forage-v2/forage-sprites-on-tiles.png)

Sea of Stars is a reference for sculpted pixel clusters, warm light against
cool shadow, and readable fantasy architecture. Foxtrot uses its own
stone shapes, props, emblems and palette. [Sabotage Studio press kit](https://sabotagestudio.com/presskits/sea-of-stars/)

## Current mechanism artwork

Use these three sets as the sole visual reference for Foxtrot mechanisms.
Inspect their complete interactions in the live scenes at native scale.

| Mechanism | Source of truth |
| --- | --- |
| Door and key | The v2 sprites cover key pickup, sixteen carry poses, and the locked and open door. The opening fits one tile column, and the monument’s feet meet the lower grid seam. [Sprites and placement](../game/sluice/art/key-exit-v2/) · [Native review and rebuild](review/sluice-key-exit-v2/README.md) · [Exit scene](../game/sluice/play/sluice_court_exit.tscn) |
| Floor vortexes | The blue and amber galaxy sprites and their animated current form the floor pair in Vortex Pass. The center stays registered to its cell as the current turns. [Live pair](../game/sluice/play/sluice_portal_pools.tscn) · [Vortex Pass](../game/sluice/play/sluice_vortex_pass.tscn) · [Source sheet and prompt](source/sluice-portal-galaxy-v1/) |
| Upright portals | The frameless blue and orange arches, amber closure frames and v2 floor cracks make up the upright pair in Sluice. [Live pair](../game/sluice/play/sluice_portal_pair.tscn) · [Sluice](../game/sluice/play/sluice_level_one.tscn) · [Source arches](source/sluice-portals-v3/) · [Amber closure](source/sluice-upright-closure-v1/) · [Floor cracks](source/sluice-portal-floor-fracture-v2/) |

## Grid and palette

- Draw and check at one texture pixel per native viewport pixel. Gameplay
  uses a 62 px grid. Use nearest-neighbor integer enlargement for presentation.
- Use the [shared silhouette shader](../game/sluice/presentation/materials/sluice_outline.gdshader)
  as the reference for the snake, bandana and forage ink. Its two-tone rim
  spans two pixels inside and two outside a straight edge. Keep the tongue's
  narrow paint visible by placing both ink bands outside it.
- Anchor forage by its main visual mass, floor vortexes by the center of the
  cell, and the door and upright portals by their ground thresholds.
- Use a warm near-black perimeter and upper-left light for stonework. Shift
  terracotta toward plum or charcoal in shadow, then use ochre and cream to
  pick out bevels. Keep moss olive to tie the board to the snake.
- Check the silhouettes and thresholds in motion. The closed shutter covers
  the opening, the open door exposes the dark recess, and portal energy
  preserves a readable core.
