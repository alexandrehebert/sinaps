# Painted current in Portal Crossing

Watch the [native-scale five-second capture](painted-current.webp) between the waterfall and the first stone. The [whole scene](painted-clean.webp), [playable boundary](painted-boundary.webp) and [grid](painted-grid.webp) show the autumn Debug map at 1440 × 954.

The [previous pass](current.webp) placed glints according to distance between the banks. Its glints could cross the turquoise brushstroke even when the river outline looked correct. The [registered full-map trace](painted-flow.svg) follows the bright ribbon through its alternating left and right turns. The first stone remains at (700, 407) and the gate sill at (968, 260) on the 62-pixel grid.

The [bake script](painted-flow.py) stores the horizontal center and cumulative distance along the painted ribbon for each native row of the repeating 170 × 256 current sprite. The shader uses that same texture origin for the paint and the lookup. As a crest advances along the trace it brightens the underlying pigment. Bank width controls shading, and the separate contact wake stays attached to the stone.

If the water painting or its registration changes, retrace the curve in the populated map before rebuilding the lookup with the Foxtrot Python environment. Inspect a crest as it enters a bend, turns and leaves on the opposite diagonal. Sample successive points along the turquoise brushstroke in a rendered clip to check that their peaks arrive in downstream order. A bank-aligned direction or a single still cannot establish this.

The [original river capture](before.webp), [earlier study](flow-study.svg) and [previous populated composition](clean.webp) are preserved. Only Foxtrot Debug uses this material. Device performance has not been measured.
