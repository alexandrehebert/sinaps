# Sluice mechanisms v2

[Find the key](find-the-key.png) · [Exit open](exit-open.png)

The two 528 × 568 captures show the same Sluice board at native pixel scale
with Charlie and the current apple sprite. The set includes the exit, key,
spike grate, briar, steam vent, diamond plate, gate, and bridge. To read the
states on the board, look for changes in silhouette and height. The gate bar
lifts, the bridge uncovers its trench, and the briar opens into a pair of
thorned leaves.

Open the [Godot review scene](../../../debug/sluice/mechanisms/sluice_mechanism_art_v2.tscn)
with **F6**. Press **Space** or either arrow key to compare states, and
**F1** to return to Foxtrot Debug. The scene stages the artwork for review.

[Pixel drawing source](../../../tools/art_pipeline/prepare_sluice_mechanisms_v2.py) ·
[Transparent sprite atlas](../../../debug/sluice/art/mechanisms-v2/mechanisms.png)

Run the drawing script with Python and Pillow to rebuild the atlas. Its
136 × 144 frames share a (68, 94) anchor. The two columns contain the
paired states, in the order given by the drawing script. The outline is
baked from the player's two-tone outline stencil. Use nearest filtering.
