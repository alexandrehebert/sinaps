# Forest vortex artwork in the opening campaign

[Opening-map reference board](opening-map-references.webp) ·
[Approved Forest paint and original prompts](../forest-vortex-courts/README.md)

| Campaign level | Full-map artwork | Registered inputs |
| --- | --- | --- |
| Portal Crossing | [Open](portal-crossing-shaded-open.webp) · [Sealed](portal-crossing-shaded-sealed.webp) | [Previous live map](portal-crossing-reference.webp) · [Base plate](portal-crossing-plate.webp) |
| Vortex Riff | [Open](vortex-riff-shaded-open.webp) · [Sealed](vortex-riff-shaded-sealed.webp) | [Previous live map](vortex-riff-reference.webp) · [Base plate](vortex-riff-plate.webp) |

The shaded compositions show the ground treatment beneath the moving
artwork. The atlas still uses the unshaded open and sealed paintings. The
floor shader applies the shade to the live terrain before the vortex lens
bends the ground and mouth together.

The Forest arcs, dark centers, and amber seam use icy ridges in Portal
Crossing and basalt ridges in Vortex Riff. The 1× plates retain the exit,
key, Charlie, and the existing weather or scenery. Vortex Riff also retains
its forage and carved route markings. Each plate suppresses the previous
vortex paint and distortion for the artwork transfer.

The mouths stay at the original transit cells. In the 1106 × 1008 Portal
Crossing plate, they are at (367, 504) and (677, 504), 310 pixels apart.
In the 2730 × 900 Vortex Riff plate, they are at (1049, 438) and
(1607, 438), 558 pixels apart. The compositions register at 1× with zero
translation. The blue artwork remains visible at rest. Amber uses the
sealed cel until a crossing starts, opens through tail clearance, and seals
afterward. Each level retains its one-way route. The idle lens reaches 1.5 tiles so its outer edge stays within the ice shelf.

The campaign scenes supply their own atlas through `vortex_surface_override`.
The Biome Court atlas is selected through the biome resource. When updating
shared portal artwork, verify the campaign scenes from the level selector
as well as the corresponding Court. The scene-specific paint wins over a change in the biome texture. Its lens and ground shade still use the biome's presentation settings.

```sh
python3 versions/foxtrot/tools/art_pipeline/compose_forest_vortex_courts.py --campaign
python3 versions/foxtrot/tools/art_pipeline/compose_forest_vortex_courts.py --campaign --shade-preview
python3 versions/foxtrot/tools/art_pipeline/prepare_vortex_paint.py portal-crossing-forest-style vortex-riff-forest-style
```
