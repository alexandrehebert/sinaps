# Foxtrot full-snake turn artwork

Read each turn left to right. It contains the straight entry, three drawn
turn poses and the straight exit. Every transparent PNG contains the
whole five-cell snake at the same scale and on the same 528 × 528 canvas.

[All eight turns on one sheet](all-eight-turns.png) · [Frame index](index.json)

| Starting direction | Turn left | Turn right |
| --- | --- | --- |
| East | [East to North](east-to-north.png) | [East to South](east-to-south.png) |
| South | [South to East](south-to-east.png) | [South to West](south-to-west.png) |
| West | [West to South](west-to-south.png) | [West to North](west-to-north.png) |
| North | [North to West](north-to-west.png) | [North to East](north-to-east.png) |

The 40 positions reference 28 unique PNGs in [frames](frames). Each
turn shares its endpoints with the matching straight-travel art
([east](frames/straight-east.png), [south](frames/straight-south.png),
[west](frames/straight-west.png), [north](frames/straight-north.png)).

The gallery uses the painted head and bandana from Foxtrot's current
Godot artwork, plus seven rear-facing angles registered from the
[full-snake ImageGen studies](../../source/sluice-b-full-snake-turns-v21).
Godot rendered the same 312-pixel body through each bend using the
existing painted skin. The gallery stages the body as it passes through
the corner. The default scene still uses its live body and slide timing.

To reproduce the artwork, supply an existing output directory to the
[Godot capture script](../../../tools/capture/capture_full_snake_art.gd) after
`--`. Give that directory and the gallery destination to the
[assembly script](../../../tools/art_pipeline/assemble_full_snake_art.py).
