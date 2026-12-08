# Forest vortex artwork in four courts

The approved Forest painting supplies the paired arcs, dark throats and amber
seam. The ridges take their colors from the destination material. The
compositions use the live Court terrain, exit, upright portals, key, forage,
and Charlie at their gameplay positions.

| Court | Full-map artwork | Registered inputs |
| --- | --- | --- |
| Desert | [Open](desert-shaded-open.webp) · [Sealed](desert-shaded-sealed.webp) | [Original live Court](desert-reference.webp) · [Base plate](desert-plate.webp) |
| Snow | [Open](snow-shaded-open.webp) · [Sealed](snow-shaded-sealed.webp) | [Original glacier Court](snow-reference.webp) · [Base plate](snow-plate.webp) |
| Volcanic | [Open](volcanic-shaded-open.webp) · [Sealed](volcanic-shaded-sealed.webp) | [Original live Court](volcanic-reference.webp) · [Base plate](volcanic-plate.webp) |
| Urban | [Open](urban-shaded-open.webp) · [Sealed](urban-shaded-sealed.webp) | [Original live Court](urban-reference.webp) · [Base plate](urban-plate.webp) |

The shaded compositions show the ground treatment beneath the moving
artwork. The atlas still uses the unshaded open and sealed paintings. The
floor shader applies the shade to the live terrain before the vortex lens
bends the ground and mouth together.

The inputs were captured in the Biome Court scene at native 62-pixel tile
pitch in a 1470 × 1390 viewport. The base plates suppress the previous floor
vortexes and their distortion while retaining the rest of the scene. Both
vortexes use the original cells (4, 5) and (14, 11), corresponding to
(397, 483) and (1017, 855) in each plate. The Forest pigment is sampled at a
uniform 1.14×, then placed into the full-size plates. Each composition registers
to its plate at 1× with zero translation. The separate upright portals share
the same thresholds they had in the original captures.

The [Forest open painting](../forest-court-portal-seal/open.png),
[sealed painting](../forest-court-portal-seal/amber-sealed.png), and their
[open](../forest-court-portal-seal/open.prompt.txt) and
[sealed](../forest-court-portal-seal/amber-sealed.prompt.txt) prompts document
the original ImageGen artwork. These four adaptations directly reuse that
paint. The [composition tool](../../../../tools/art_pipeline/compose_forest_vortex_courts.py)
records the pigment selection, ridge traces, and destination colors.

Snow's raised glacier pair is preserved in its
[original source](../snow-court-glacier-portals/README.md). Its two former
transit cells now use the painted ground-level mouths. Urban uses the
Forest blue-open and amber-sealing behavior alongside the other four courts.

From the repository root, rebuild the compositions and then extract the atlases.

```sh
python3 versions/foxtrot/tools/art_pipeline/compose_forest_vortex_courts.py
python3 versions/foxtrot/tools/art_pipeline/compose_forest_vortex_courts.py --shade-preview
python3 versions/foxtrot/tools/art_pipeline/prepare_vortex_paint.py desert-forest-style snow-forest-style volcanic-forest-style urban-forest-style
```
