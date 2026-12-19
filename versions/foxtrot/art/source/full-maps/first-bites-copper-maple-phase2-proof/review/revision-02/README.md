# First Bites · revised Phase 2 visual review

[Open the visual review](review.html) · [Play the local prototype](http://127.0.0.1:59234/) · [Approved Phase 1 painting](../../../first-bites-copper-maple-phase1-v2/first-bites-clean.png) · [Rejected Phase 2 capture](../ready.png)

The review runs Foxtrot’s First Bites player scene in a disposable Godot project. Arrow keys or WASD steer, R restarts, C toggles the west upright crown, and G reveals clean soil. The only new workspace material for this revision is this review directory.

![First Bites, native review aperture](reviewed/native.png)

| View | Evidence |
|---|---|
| Full-frame renders | [1106 × 876 campaign viewport](reviewed/campaign.png) · [1460 × 888 Phase 1 aperture](reviewed/native.png) · [1440 × 900 wide](reviewed/wide.png) · [480 × 800 portrait fit](reviewed/tall.png) · [portrait at logical 1×](reviewed/tall-logical-1x.png) |
| Registration | [Fresh capture after the resize check](reviewed/native-confirm.png) · [Grid, boundary and pickups](reviewed/registered.png) · [boundary-on/off measurement](reviewed/measurements.json) · [live geometry](reviewed/native-layout.json) |
| Native details | [Charlie, fruit, altars, crown sockets, rooted trunks and gate](reviewed/native-details.png) · [full west edge](reviewed/left-edge.png) · [full east edge](reviewed/right-edge.png) · [unobstructed Charlie](reviewed/charlie-stone.png) |
| Layer and state checks | [Bare soil](reviewed/ground.png) · [crown lifted](reviewed/crown-off.png) · [cleared berry altar](reviewed/altar-cleared.png) · [opening panels](reviewed/gate.webp) |
| Depth and motion | [Normal shadow-on passage](reviewed/shadow-on-run.webp) · [far pose](reviewed/far-shadow-on.png) and [cover disabled](reviewed/far-cover-disabled.png) · [near pose](reviewed/near-shadow-on.png) · [real-time capture timestamps and shadow state](reviewed/live-run.json) · [original 25-segment shadow-off diagnostic](../depth-registered.png) |

## What changed and how it was checked

| Defect | Cause in the rejected proof | Change and evidence |
|---|---|---|
| Gate and tree clipping | The 380 × 220 frame was placed at y = −46 in the native capture. Tree placements put large, independently scaled pieces beyond the screen. | The gate is registered from its sill on column 6. Its padded 191 × 112 frame starts at y = 53 in the campaign aperture. The title ends at y = 46. Visible tree bounds were tested against all four logical viewports. A continuous shaded verge carries woodland floor material through the edges. The upright trees remain complete. |
| Crowns dominated the board | Both old crown exports had the same alpha silhouette. A 342 px source became nearly 500 px wide at the largest placement. | Three separately drawn silhouettes have an asymmetric spreading bough, upright taper and low fork. Their main crowns are 211, 172 and 188 px wide before transparent gutters. Smaller stands use dedicated native bakes. The low-contrast floor verge supplies visual continuity between the trees. |
| HUD and scenery competed | Perimeter placements ignored the occupied HUD regions. | Placement reserves space for the existing title, minimap, joystick and lower status. The alpha audit found zero upright-sprite pixels intersecting the checked controls in the four ready views. The floor material continues beneath the HUD. The dragged joystick can move during play. |
| Uneven pixel spacing | The old boundary itself already measured 62 px. The old kit was reduced and enlarged in preparation, placed with fractional sprite scales, and rotated at rest. Foxtrot also uses fractional viewport fitting when needed. | New placed layers have unit runtime scale, integer pivots and nearest sampling. Wind uses integer displacement. The arch’s 10,584 opaque texels match its full native screen region exactly. Texture import uses lossless compression, no mipmaps and no size limit. The original and revised left/right dash centers both measure 331.5 and 1127.5. Adding the two 5 px insets gives (796 + 10) / 13 = **62.00 px per cell**. The revised vertical centers are 169.5 and 717.5, giving (548 + 10) / 9 = **62.00 px**. |
| Uneven forage registration | The old atlas gave each fruit a different side bearing and foot height. The crabapple was centered about 5 px east of its sprite origin. | All three visible bounds are centered to within half a pixel, with the last alpha row 17 px below the sprite origin. Original visible fruit pixels and alpha are preserved. The revised berry is the art sample. Pear and crabapple are existing Foxtrot placeholders. [Atlas evidence](reviewed/atlas-audit.json) |
| Tight bounds, pivots and contacts | The prior source crops discarded transparent margins and scaled the pieces about manually chosen pivots. The individual crops did not establish full-map clearance. | Crown and trunk each have an attachment point. Each new opaque component is imported with a 2 px transparent gutter, except the existing forage atlas and original depth stone. Crown motion leaves the trunk and computed contact shadow rooted. The gate frame stays fixed while the door travels inside its opening. Native details, edge strips and the unobstructed Charlie control show the silhouettes together. |
| 7 FPS in the old still | The still recorded one HUD reading from a headless SwiftShader capture. There is no frame-time trace for that instant. | Timed the final Web export with GPU and software rendering and a software scenery-hidden control. The [performance report](performance.md) records the rendering backend, frame counts, late frames and limitations. |
| Only a shadowless staged depth test | The earlier test moved one stone into the board and explicitly hid the cast shadow. | The revised stone sits at the west clearing edge in regular play. The normal physics loop steers Charlie around it on adjacent rows. The recording includes the cast shadow throughout. Separate matched-pose captures toggle the stone’s per-section cover. The winning-route trace collects all three items and reaches (6, −1). [Route states](reviewed/route.json) |

### Anchor legend

In the overlay, gold follows Godot’s actual dash polylines, pale blue marks 62 px grid lines, the white cross is the cell center, and the cyan ring is the rendered sprite origin. The 8 px lift comes from the existing altar pose. On each altar, the 25 px center span immediately beneath the fruit foot is fully opaque. The unobstructed ready-pose actor comparison gives a 160 × 130 px visible Charlie silhouette, including the facing, tail and bandana. Coordinates below are in the 1460 × 888 frame.

| Item | Cell | Center | Sprite origin | Last visible fruit row |
|---|---|---|---|---|
| Berries | (3, 2) | (544, 320) | (544, 312) | 329 |
| Pear, placeholder | (9, 2) | (916, 320) | (916, 312) | 329 |
| Crabapple, placeholder | (6, 6) | (730, 568) | (730, 560) | 577 |

### Render path and limits

The scene uses a centered board Control. Its translation is integral at rest. Native, campaign and wide views each render one logical pixel per output pixel at device pixel ratio 1. Portrait fits a logical 1106 × 1843 view into 480 × 800, approximately 0.434× or 26.91 screen pixels per cell. In a single running session, portrait → wide → portrait → native returned the same logical origins and kept the layer count stable. [Resize trace](reviewed/resize.json)

Integer rounding of the logical height accounts for the small difference between the measured width and height ratios. The companion logical portrait preserves native scale for inspection. A full 806 px board cannot fit across 480 physical pixels at 1×.

The reusable trees, gate treatment and independently authored verge are an interpretation of the approved composition. G reveals uninterrupted soil below the static verge and movable pieces. Leaf litter in the verge is static. The project retains Foxtrot’s live Gold Charlie, eyes, cloth, shadows and pickup reactions. The proof samples one stone for actor depth and one player profile. Portal Crossing and full-family production are outside this review.

### Inputs and reproduction

The [approved painting](../../../first-bites-copper-maple-phase1-v2/first-bites-clean.png), [original ready frame](../ready.png), [old motion](../forage-motion.webp), [old layer evidence](../layer-evidence.png), [original placement code](../../prototype.gd), [old preparation](../../prepare.py), copied Godot import metadata, Foxtrot scene layout, atlas and boundary drawing code were inspected. New source sheets, prompts and an import example are under [sources](sources/). The runnable overlay is [revision.gd](revision.gd). [Exact capture commands](commands.md) and [measurement program](measure.py) accompany the evidence.

Visual approval is pending.
