# Threefold Gate art brief

Compose a compact Temple courtyard from the current Temple ground, rims,
keyless shutter and forage sprites. Paint three low octagonal bronze plates
at their grid centers. Use dark bronze bevels and a muted inset when raised.
Lower the inset and light its jade center and side lamps when pressed.
Keep the side lamps wide enough to read beside Charlie's body at native scale.
Use a two-pixel painting grid and retain the unmarked terrain below each plate.

The art is drawn by the [composition tool](../../../../tools/art_pipeline/prepare_biome_campaign.py)
using the anchors in [layouts.json](layouts.json). Compose the two map states
with `--scene sluice_threefold_gate`. Add `--register` to crop the plate
cels and bake the clean ground and scene. The open composition shows the
mechanisms at the instant the shutter is released and the food has been eaten.

The 1× web export captures show [the starting board](../../../../art/review/threefold-gate/start.png)
and [Charlie at the open gate](../../../../art/review/threefold-gate/exit-open.png).
