# Maple Sanctuary · First Bites Debug

[Populated game](review/first_bites_clean.png) · [Playable boundary](review/first_bites_boundary.png) · [Registration](review/first_bites_grid.png) · [Sprite inventory](review/gallery.png) · [Scenery hidden](review/soil_and_actors.png)

The [approved painting](../maple-sanctuary-study/first-bites.png) sets the palette, light, silhouettes and scale. The [editable map](../../../../../debug/sluice/autumn/maple/first_bites.tscn) defines the runtime composition. The floor contains soil alone. The earlier flattened prototype selected foliage by color and moved loose leaves with branches. Its textures are archived in `previous/` outside the game import path.

## Low offering stones

The [offering slabs](review/low-altars.png) retain the painted top bevel and only 5–7 px of plain sandstone beneath it. The bake removes 18 px from the original front and omits the carved leaf. A short contact shadow and loose leaves sit at soil level. Keep the top edge and fruit anchors fixed. Check the occupied and [empty](review/open.png) stones after baking.

## The First Bites giant maple

The [giant maple](../../../../../debug/sluice/autumn/maple/first_bites_giant.tscn) is a one-off landmark. The generic elder left a gap above the roof and its roots did not follow the posts. Three bark pieces now follow the [original painting](../maple-sanctuary-study/first-bites.png) at native scale. The collar wraps the roof. Two mossy buttresses continue the flared jambs. The crown sprites, leaf accents and ground shadows remain separate.

Keep the tree and gate as siblings at the same sill, with the tree first in draw order. The reusable gate still owns all door motion. Check the [doorway detail](review/gate-detail.png) against the [open passage](review/open.png) after changing either scene. The composition test checks sill alignment, draw order and the full 124 × 132 px opening for stray bark.

### Continuous doorway floor

An opaque brown threshold ended at the sill, drawing a straight seam across the lit soil. The gate now casts a gradient shadow over the same terrain and exit lighting that continue beneath the arch. Its last few pixels are fully transparent. Keep the recess behind both panels. The rendered Maple test hides the recess at half and full travel and checks that the sill pixels stay identical while the interior changes.

### Root and moss details

The post contours stopped at the stone base and the debug guide drew across the artwork. The [sill scene](../../../../../debug/sluice/autumn/maple/components/sill_roots.tscn) draws four small roots, three moss pieces and contact shadows in front of the housing. The guide sits on the soil, below the scenery. The root tips extend 16–21 pixels into the first row. Keep the central 80 pixels clear and keep all decoration separate from collision and door travel.

The original painted bark has softer transitions than the surrounding kit. The extraction pass adds bounded contrast along native bark ridges without sampling transparent neighbors or amplifying fine grain. Compare the clean and boundary views at 1× after a bake, then inspect both open jambs. The first row must remain walkable.

## Build another clearing

1. Establish the populated design at gameplay scale. Draw the gate at the actual sill and give the player route clear space. Start a Node2D with [forest_layer.gd](../../../../../debug/sluice/autumn/maple/forest_layer.gd) at board origin. Use the [soil](../../../../../debug/sluice/autumn/maple/sprites/soil.png) for the ground.
2. Instance [components](../../../../../debug/sluice/autumn/maple/components/) in draw order. Place distant groves first. Put trees, architecture, stones and plants under the shared Y-sorted Grounded node. Enable Y sorting on its organizational groups and leave each component internally ordered. Use each root or stone foot as its origin. Place loose leaves, offerings and foreground boughs in their own layers. Place local sunlight over the canopy gap. Keep scale uniform. Mirror a whole tree if needed. Keep the light direction consistent.
3. Place by the anchors below. Edit a component to revise every instance. To make a new variant, compose it from the same sprites and save a new scene. Leave actor positions, pickups and collision to the session. Bind interactive objects once layout is known.
4. Pass gameplay time to `apply_wind(seconds)`. A negative sample restores rest. Call `refresh_foliage()` after adding or removing instances at runtime. Only individual crowns and rooted plants carry the foliage script. Some distant boughs remain still. Airborne particles belong to weather.
5. Check the composition with all props hidden and again with only the ground leaves hidden. Verify calm, gust, empty altars, gate travel, restart and both [wide](review/first-bites.png) and [tall](review/portrait.png) framing.

| Component | Placement and ownership |
| --- | --- |
| Seven maple variants | Root contact at the origin. Separate trunk, contact shade and crown sprites. Groves group individually editable crowns. |
| Ferns, grass, bushes and saplings | Stem base. Fronds rotate around that point. Contact shade stays fixed. |
| Blocks, columns, tablets and boulders | Foot of the stone. Independent ground shadow. |
| Four fallen leaf variants | Center of each leaf, with its own shade. No wind script. |
| Three altars | Cell center. Tread, shade, plants and leaves are independent. Fruit belongs to the game. |
| Gate | Sill midpoint. Roof, beam, posts and arch stay still. The aperture clips only its two sliding panels. Each ring is a child of its panel. The session controls [travel](review/opening.png) and the [open state](review/open.png). |

[Native registration](review/first_bites.json) uses 62 px cells and board origin (301, 280). Berries (3, 2), apple (6, 6) and pear (9, 2) stay fixed. The gate spans 124 px around (704, 280). This Debug scene leaves embedded campaign views and Portal Crossing on their existing art.

## Sources and checks

[Extraction](extract.gd) traces the gate from the approved composition and the empty altar faces from its [underpaint](../maple-sanctuary-study/underpaint.png). Hidden wood behind the rings is restored before assembly. The [source sheets](sources/) reconstruct complete crowns, trunks, plants, loose props and soil from the reference using the [saved prompts](sources/prompts.json). These silhouettes and the lighting differ slightly from the painting. Ordinary sprite transparency defines the contours. No scene texture supplies motion. The [gallery](gallery.gd) shows all 53 non-terrain textures at native size.

Run from Foxtrot when rebuilding the sprites, then review the registered captures.

```sh
tools/Launch-foxtrot.command --headless --script res://art/source/full-maps/autumn-sanctuary-v1/maple-kit/extract.gd
tools/Launch-foxtrot.command --headless --editor --import --quit
tools/Launch-foxtrot.command --headless --script res://tests/check_maple_composition.gd
tools/Launch-foxtrot.command --headless --script res://tests/check_portal_traversal.gd
```

The [rendered wind check](../../../../../tests/check_maple_wind.gd) needs a renderer. With transient weather frozen, the two WebGL samples changed 22,427 and 39,429 pixels in the canopy and zero pixels in three ground patches. Hiding GroundLeaves removed 1,255, 620 and 861 pixels from those patches. Recheck the sample locations after changing the layout. These counts describe this capture and are separate from device performance testing.

## Depth and silhouette review

Drawing all ruins after trees made stones sit on nearby crowns. Drawing trees by group also put distant roots in front of closer shrubs. Keep them on the same ground plane and inspect both west rock groups and the northeast roots in the [native frame](review/first_bites_boundary.png). Move each prop by its ground contact. Keep trunks and contact shadows together at ground level.

Filtering straight RGB before thresholding alpha preserved pale matte pixels. The importer filters premultiplied colors, restores opaque pixels and replaces neutral fringe with neighboring pigment. The composition test checks exposed bark and masonry pixels after import. Inspect the [sprite sheet](review/gallery.png) against dark ground before accepting new cuts.

The earlier short post outlines cut across the grain and moss. The [gate housing](review/gate-detail.png) now follows the original taper of each exposed root below the sill. Keep the relief and contour registered to the painting when revising the beam or frame. Inspect the closed, moving and open states at the same scale.

## Forest pines

The [Portal Crossing pine study](../portal-crossing-study/portal-crossing-pines.png) introduces three reusable silhouettes for review. Use the tall, open pine beside a vertical landmark, the narrow sapling in a gap between maples, and the low sweeping bough to frame a foreground corner. Keep the clearing open and let maple crowns dominate. Carry the dark green needle shadows and sunlit olive tips into fern clusters and damp stone moss.

The [pine](../../../../../debug/sluice/autumn/maple/components/pine.tscn), [sapling](../../../../../debug/sluice/autumn/maple/components/young_pine.tscn) and [bough](../../../../../debug/sluice/autumn/maple/components/pine_branch.tscn) are reusable scenes. Anchor each tree at the trunk foot and the sweeping branch at its joint. Separate static bark and roots from wind-driven needle clusters. Sort nearby ferns by their own ground contacts and leave loose leaves and shadows independent. Check each silhouette over clean soil and in front of red foliage before reuse.

## Player and leaf depth

The old scene drew loose leaves after rooted scenery and the entire canopy before the snake. That put floor leaves on treetops and Charlie above overhanging branches. The shared forest layer puts GroundLeaves first, then scenery. Drifting leaves pass over the stream and behind rooted trees. NearCanopy and overhanging crowns draw above the snake. Keep ground shadows, trunks and ferns in their original foot order.

Check the controlled overlaps on [First Bites](review/first_bites_overlap.png), [The Key](../key-garden/review/overlap.png) and [Portal Crossing](../portal-crossing-study/review/overlap.png). The capture moves Charlie beneath a branch to expose the draw order. Run the composition and rendered wind checks after adding foliage. Sample visible litter away from moving fronds, then hide GroundLeaves to prove that each patch contains an independent leaf.

The mature pine trunk has transparent padding below its roots. Align the lowest solid root tip to the tree origin and center the contact shadow beneath the root flare. Using the texture rectangle as the foot left a visible gap on the west bank. The composition test measures the painted tip and checks that solid wood covers the shadow center.

The [tall pine](../../../../../debug/sluice/autumn/maple/components/tall_pine.tscn) uses crown and trunk sprites sampled 20% larger from the original sheet. Inland pines share the leader motion: the upper needle tiers bend from a fixed joint and ease back with a smaller secondary sway. The old whole-crown translation made the lower boughs slide over the trunk. Sample a gust and still weather together to check the joint, lower boughs, roots and contact shadow.
