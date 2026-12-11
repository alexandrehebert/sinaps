# Waterfall motion in autumn Portal Crossing

The [supplied screenshot](user-reference.png) identifies the two-tier spring. The [five-second native-scale clip](falls.webp) shows both curtains and the head of the river. The [full composition](clean.webp), [boundary](boundary.webp) and [grid](grid.webp) register the change to the Debug scene. The [design overlay](study.svg) traces the lips, falling strands and contact pools over the [earlier live composition](baseline.webp). The original landmark sheet and both water sprites are unchanged.

Both water cutouts occupy the same 240 × 220 sprite frame with origin (575, 49) on the populated board. Previously the two falls shared a single shimmer material which selected the transition to mist by height within that frame. This put part of the lower curtain in the mist region and left foam on the upper shelf pulsing as falling water.

Each tier now has its own lip and impact coordinates and its own timing offset. Reflections accelerate down the painted strands, break at the landing and spread across the foamy shelf. A few pixel-sized droplets follow short arcs from each impact. The rock sprite stays fixed and the water material keeps the painted alpha, including at the shared edge of rock and water.

Review the rendered motion after editing either sprite. Compare samples 8, 22 and 36 pixels below each lip. The bright crest should arrive at the samples in order, and cover the second 14-pixel interval faster. Inspect the side rock around each opening for seams or motion. The 100-frame WebGL review at 20 samples per second registered delays of three frames and two frames on each drop. Gameplay and the downstream current are unchanged.
