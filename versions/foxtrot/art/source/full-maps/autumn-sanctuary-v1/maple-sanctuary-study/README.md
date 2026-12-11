# First Bites · Maple Sanctuary

Historical flattened prototype. See the [current sprite kit](../maple-kit/README.md) for the Debug implementation.

The [approved composition](first-bites.png) supplies the full First Bites Debug clearing.
The [original prompt](prompt.txt) references the [fixed layout](../modular/review/fixed/first_bites_boundary.png).
The [maximized launcher](../../../../../tools/Launch-first-bites-debug.command)
passes `--full-map` to fit the painting. The standard campaign camera keeps
its shared grid pitch. Embedded views and player exports keep their Forest kit.

## Live review

[Clean 1×](review/first_bites_clean.png) · [Playable boundary](review/first_bites_boundary.png) · [Grid](review/first_bites_grid.png) · [Cell record](review/first_bites.json)

[Landscape](review/first-bites.png) · [Portrait](review/portrait.png) · [Opening](review/opening.png) · [Open](review/open.png)

The 1× captures use a 1408 × 1118 Godot Web Compatibility viewport with
the HUD hidden at the start. The direct launch captures show the HUD at
1600 × 1000 and 800 × 1200. The route collects berries, apple and pear,
travels around the upper right corner, enters the gate, wins and restarts.
These windowless renders do not measure native device performance.

## Layers and registration

From Foxtrot, run `tools/Launch-foxtrot.command --headless --script res://art/source/full-maps/autumn-sanctuary-v1/maple-sanctuary-study/bake.gd`
and then `tools/Launch-foxtrot.command --headless --editor --import --quit`.
The [bake](bake.gd) uses the [empty surfaces](underpaint.png) only under the
painted actors and shadows. It moves the intact stone groups by (+20, 0),
(−7, 0) and (0, +3) px to register their tops with the fixed cells. The
source painting stays at native scale. The [outer forest](outer-forest.png)
extends the edges uniformly, and [canopy](../maple-kit/previous/canopy.png)
continues onto unusually wide or tall displays. See [layer prompts](layers.txt).

The [runtime sheet](../maple-kit/previous/maple.png) has its
board origin at (583, 494) and sill at (986, 494). Alpha encodes foliage
motion. The floor shader slides the painted panels inside the arch and
reveals a shadowed passage using the session clock. The baked empty stones
remain below the original live fruit, snake, shadows and pickup effects.
Keep the modular altar layer off here to avoid drawing a second set of bases.
