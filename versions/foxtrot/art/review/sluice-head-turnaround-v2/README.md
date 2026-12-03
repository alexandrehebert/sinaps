# Matched Foxtrot heads and bandanas

[Eight heads rendered in Godot](head-turnaround.png) ·
[Native transparent atlas with the Godot outline](head-atlas-native.png) ·
[Transparent fills without the outline](head-fills-no-outline.png) ·
[Blue bandana test](head-turnaround-blue.png)

The [sprite generator](../../../tools/art_pipeline/prepare_head_turnaround.py)
builds a new set from the original head art. It fits the widest rear
crowns and the tallest front crown around their existing sockets.
One olive, cream and gold palette carries across the views. The crown
highlight follows the pose, and the three rear accents use the same
olive shade. One gold eye template provides the shape, slit pupil and
light accent. The positions follow the facing angle. The far eye
narrows on the front diagonals and the rear views hide both eyes.
The neutral front keeps two small nostrils, with only visible details
drawn as the head turns. There are no drawn mouths.

One cloth shade ramp and round knot shape are shared across the
bandanas. Each view places its knot where the art exposes the tie.
The source fills carry no outer ink. The Godot shader draws one 3 px
outline from the silhouettes. The [earlier turnaround](../sluice-head-turnaround-v1/README.md)
preserves the first version and the raw up-right source.

[All five native replays](all-five-live.mp4) ·
[Left → Up entry comparison](left-up-entry-four-panel-comparison.png) ·
[45° comparison](left-up-diagonal-four-panel-comparison.png) ·
[Up exit comparison](left-up-exit-four-panel-comparison.png)

All five native replays passed at 214 frames and 7 px of tail
clearance. The eight-cel color test verified that blue recolors
only the cloth. The source fills were also checked against the
same circular 3 px edge used by the shader for any retained dark ink.
The Left → Up original and static plates and sampled live body
pixels match the previous version.
