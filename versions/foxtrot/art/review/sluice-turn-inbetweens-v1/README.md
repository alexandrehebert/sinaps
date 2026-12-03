# Sluice turn inbetweens

[Native five-pose sheet](five-poses.png) · [Bandana hidden](five-poses-bare.png)

The sheets show the head and neck at 0°, 22.5°, 45°, 67.5° and 90° of
each turn in Godot. The two new angles reuse the same drawings in reverse
order when a turn is steered in the opposite direction through that quadrant.

- The four upward-turn drawings come from the [ImageGen source sheet](../../source/sluice-up-turn-head-poses-v1/heads.png).
  The [reference](../../source/sluice-up-turn-head-poses-v1/reference.png) and
  [exact prompt](../../source/sluice-up-turn-head-poses-v1/heads.prompt.txt) are beside it.
- The new Down/Left angles reflect the existing Right/Down head paint and
  fit the collar from the adjacent Left and Down sprites.
- The [registration script](../../../tools/art_pipeline/prepare_turn_inbetweens.py)
  writes the 1× skin, cloth and dye layers used by Debug and Game.
