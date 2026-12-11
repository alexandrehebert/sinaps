# Vortex Riff · Golden Ridge

[Approved painting](vortex-riff.png) · [Playable Debug composition](review/clean.webp) · [Ravine fog in motion](review/fog-motion.webp) · [Actual boundary](review/boundary.webp) · [Registered grid](review/grid.webp) · [Scenery hidden](review/soil_actors.webp)

Golden Ridge develops the [Windcut Ravine study](../README.md). The [live layout guide](../references/layout-reference.png), [prior painting](../windcut-ravine.png) and [Forest materials](../references/forest-reference.png) informed the [full-map prompt](prompt.txt). The complete source remains unchanged. The playable scene uses the [editable placements](../../../../../../debug/sluice/autumn/maple/ridge/vortex_pass.tscn) and independently placeable Forest kit components.

## Registration and depth

The ravine center is the midpoint of the session’s blocked range. Four cells at 62 px give a 248 px gap. The ravine sprite includes a narrow earth fringe on either lip. Its irregular silhouette stays between the neighboring walkable cell centers. The blue and amber vortices remain at (13, 3) and (22, 3). The gold light follows the key at (27, 5), and the housing meets the existing animated shutter at the sill of (33, 1). Three carvings mark the blue entrance, the turn toward the key, and the final turn toward the gate. Two overlapping currents carry violet fog down the center of the ravine over a 16-second cycle. Low-power mode uses the resting mist. Movement, pickups, their spawn rules, vortex effects, and exit timing are unchanged.

The floor contains only soil. Fallen leaves sit below the plants, trees sort by their roots, and the southern canopy can occlude Charlie. Reuse the grounded pine component for small trees. A separated shadow and trunk made the earlier young-pine placement appear suspended. When adding variants, inspect root contact at native scale with wind on and off. The bent pine uses the existing upper-needle motion and keeps its roots fixed. The arch, rooted housing and moving shutter are separate. Its dark recess grades into the soil as the shutter opens.

## Source and checks

The [tree and housing sheet](parts/trees-gate.png) and [ravine strip](parts/ravine.png) were generated from the approved painting. Their prompts are beside them. [The bake](bake.py) crops and uniformly scales each asset, extracts the three directional carvings from the approved painting, and reuses the previous maps’ clean soil at native pitch. Run it with Foxtrot’s project Python. Component scenes own the pivots and draw order.

The WebGL review used the playable scene, installed its Debug composition inside a review viewport, fixed the initial seed and hid the HUD. The [layout](review/layout.json) records the native board coordinates. The [wide](review/wide.webp), [tall](review/tall.webp), and [open shutter](review/open.webp) views supplement the whole map. The open view isolates the final frame of the existing shutter. The path through key collection and normal opening is covered by the portal traversal test. The embedded campaign scene retains its own scenery.

## Dense forest revision

The [revised full-map painting](dense-forest/composition.png) brings the woods up to the route on both banks. The [previous playable view](dense-forest/before.webp) had a single row of widely spaced trees in the foreground. At the scrolling camera’s scale the spaces between their crowns exposed large patches of bare soil.

The editable scene now places continuous groves behind the individual trees, staggers the trees along each clearing, and gathers ferns, shrubs and mossy rocks at their feet. The forest wraps around the west and east ends. All placements are fixed. When changing forest density, check the [starting camera](review/wide.webp), [portrait view](review/tall.webp), and [full route with its grid](review/grid.webp) so that the portals, southern key and gate approach remain visible.

## Vortex soil

[Blue and amber portal comparison](review/vortex-soil.png)

The gray circle came from the campaign portal paint and floor lens settings that Vortex Riff inherited. The Autumn Forest kit owns the transparent spiral marks, soil shading and floor lens settings. It applies them whenever the session declares floor vortices. Selecting the style by map name previously allowed new levels to inherit the campaign paint. The traversal check verifies the floor texture and material settings on both Debug paths.

## Portrait forest coverage

The fixed outer groves stopped inside the taller camera frame. This exposed soil above the northern crowns and between the southern trees and the distant woods. A layer of individually drawn Forest crowns now extends behind both rows. Its positions are fixed in board coordinates. Resizing or scrolling updates which crowns are drawn when the camera crosses a canopy cell boundary.

Check the 1020 × 1542 portrait views at the [west clearing](review/portrait_west.webp), [ravine](review/portrait_ravine.webp) and [eastern gate](review/portrait_east.webp). Inspect the top and bottom edges as well as the route through the center.

## Southern tree overlap

The outer red crowns previously shared one background draw call, so their draw order could not follow individual trees' positions along the southern edge. Southern bank crowns now use the same ground-foot Y sort as the pines, birches and maples. A crown rooted closer to the camera can cover a farther trunk, while a closer tree can cover a farther crown. Crowns crossing the ravine footprint stay behind the cliff artwork. Check the lower tree line in the [portrait comparison](review/southern-depth.webp).
