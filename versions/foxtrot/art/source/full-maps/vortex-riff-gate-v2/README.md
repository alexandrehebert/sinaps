# Vortex Riff gate footing

Use the [original gate painting](../../biome-doors-in-context-v1/volcanic.png)
for the spacing of the rails and diamond apron beneath the furnace gate.
Bring the paving to the same scale as the fitted doorway with a uniform
scale around the sill. Keep the gate on the gameplay centerline and keep the
route carvings, portals, terrain, and key on their original anchors.

The [populated reference](../vortex-riff-arrows-v1/populated-map.webp)
retains the earlier paving and the [clean runtime reference](../../../../game/sluice/art/biomes/volcanic-painted-edge-ground.png)
keeps the original terrain and liquid coverage. The runtime uses an opaque terrain texture and a separate 2 × 2 pixel lava mask. The
[registration tool](../../../../tools/art_pipeline/prepare_vortex_riff_gate.py)
writes the populated design before baking the new floor pixels. The gate
crown and the approach light signal readiness alongside the existing floor
carvings.

The [current populated map](populated-map-clean-apron.webp) repairs the basalt
around both paving rails. The previous apron bake sampled the painted
courtyard ring and nearby rocks as fill, leaving dark fragments beneath the
gate. The new fill samples a clear stretch of the original basalt terrain
plate. The two rails and center diamond retain their registered size and
position. Compare the ground in the locked and lit states at native scale
to catch any remnants beyond the paving.

The flat top of the threshold is painted into both the monument and the
shutter cels. A floor-only light stopped at their silhouette, leaving a dark
band across the diamond between the two posts. The game now carries the
same board-space light across this flat area, with the brightness tapering
into the upright stone and the doorway. Compare the floor and sill as one
continuous surface with the key collected and again while the shutter lifts.

[Before key pickup](../../../review/vortex-riff-gate-v2/locked.png) ·
[Key collected and gate lit](../../../review/vortex-riff-gate-v2/key-collected.png) ·
[Open gate](../../../review/vortex-riff-gate-v2/open.png)
