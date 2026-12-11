# Portal Crossing · Autumn Falls

[Approved composition](portal-crossing-pines.png) · [Playable Debug scene](../../../../../debug/sluice/autumn/maple/crossing/portal_crossing.tscn) · [Native frame](review/clean.png) · [Boundary](review/boundary.png) · [Grid](review/grid.png)

The [original layout](references/portal_crossing.json) uses a 62 px pitch and origin (255, 260). The blocked columns span x627–751, between the blue and amber centers at (534, 477) and (844, 477). The key sits at (968, 477) below the gate at (968, 260). The river follows the center of the gap. Changes here apply to Foxtrot Debug. The embedded campaign still uses its original channel.

## Source and layers

The [original study](portal-crossing.png) used the [starting layout](references/clean.png) and the two earlier maps. The [first prompt](prompt.txt), [pine revision](pine-prompt.txt) and [component prompts](sprites-prompt.txt) preserve that sequence. See the [independent pine pieces](pines.png) and [current texture](current.png). Run the Foxtrot launcher with the headless script res://art/source/full-maps/autumn-sanctuary-v1/portal-crossing-study/extract.gd and reimport when the registered sources change.

The current flows beneath individually placed banks and stones. The two curtains of falling water share a clock and sit in openings in the ledge. The three evergreen scenes separate branch motion from bark, roots and shadows. The gate shares Lantern Garden’s panels and low seal with the tiled roof from First Bites. Keep the opening directly registered to the sill. An inherited gate variant lost its opening offsets during web export, so check the [insertion](review/insert.png), [sliding panels](review/opening.png) and [open passage](review/open.png) in a rendered build.

Compare [wind](review/wind.png), [hidden litter](review/no_leaves.png), [hidden scenery](review/soil.png), [transit](review/split.png), [wide](review/wide.png) and [portrait](review/tall.png). The [overlap test](review/overlap.png) deliberately moves Charlie underneath the canopy outside the normal route.

## Gate and waterfall silhouettes

The earlier posts and three cropped bark sprites met along straight edges at a different roof height from First Bites. The waterfall crop also included portions of the old maple canopy. Both seams were visible at gameplay zoom. The crossing now uses a [single hollow trunk with separate crowns](../../../../../debug/sluice/autumn/maple/crossing/hollow_maple.tscn) and a complete two-tier spring. The trunk has its own outer silhouette and opening. The low lock, wooden panels and tiled roof retain their gameplay positions.

The [transparent landmark sheet](housing-and-spring.png) derives from the approved populated pine study. Run the additional headless [landmark bake](bake_landmarks.gd) to rebuild the trunk, rock and two water curtains. Sample the spring once before separating its water, and keep all three sprites registered at the same origin. Only the two water sprites receive the shimmer material.

Review the [housing and spring together](review/landmarks.png) at native scale. Compare the [closed](review/gate0.png), [partly open](review/gate50.png) and [open](review/gate100.png) gateway. The rendered check compares the passage and carved plinths with the gate isolated over bare soil in all three states.

## Vortex shading

The Forest portal atlas includes opaque soil from its source painting. On autumn ground that soil left a dull disk around each spiral. The [autumn extraction tool](../../../../../tools/art_pipeline/prepare_autumn_vortex.py) keeps the throat and colored folds from all eight frames. The floor shader darkens the visible ground toward each center before the lens bends it. When updating the source palette, render both the open blue mouth and sealed amber mouth at 1× and check that the local soil texture continues through both. The [matched crops](review/vortex-before-after.png) show the previous treatment above and the current treatment below.

## West bank clearing

The first arrangement crowded a carved tablet, a broken block and three overlapping root silhouettes onto the same strip of ground. The revised clearing keeps one copper maple to the west and a pine beside the spring, with an open patch of soil between them. A small fan of ferns and sedge follows the edge. Keep the fallen leaves and walkable boundary visible when placing new scenery here.

## River surface motion

The [five-second study and populated review](river-motion/README.md) show the current following the painted turquoise ribbon, waterfall outflow and first-stone wake in Foxtrot Debug. The campaign river is unchanged.

The west bank uses the tall pine variant with the same root contact and a larger silhouette. Its leader flexes at a fixed branch joint. In the [wind detail](review/pine-wind.webp), only this pine receives the varying wind sample so its stationary lower boughs can be checked against the soil.

The [waterfall motion review](waterfall-motion/README.md) supersedes the shared shimmer treatment. The two registered curtains have individual timing and impact heights, with sparse spray over each landing.
