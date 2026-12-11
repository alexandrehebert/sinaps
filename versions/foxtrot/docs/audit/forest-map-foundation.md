# Foxtrot Forest map foundation

> Historical snapshot. See the [stabilization record](stabilization-2026-12-10.md)
> for current ownership, dependency checks and verification limits.

This change uses the current campaign maps and textures. The working
compositions from the previous visual proposal remain available for review.

## Gameplay and artwork registration

| Owner | Data |
| --- | --- |
| [Gameplay session](../../game/sluice/play/sluice_session.gd) and campaign scenes | Walkable cells, chasms, playable routes, start, goal and mechanics. Expanded layouts use their scene's `map_rows`. |
| [Forest kit manifest](../../art/source/full-maps/forest-kit-v1/kit.json) and per-map JSON | Owning scene for each kit layout, mirrored gameplay anchors for the proof, source crops and native planting pivots. |
| Each campaign scene | Specific repeating floor, scenery scene and optional map-local channel texture. The floor resource selects the repeating shader path. |

The shared floor used to preload in the controller for all boards, so that
load alone could not identify the maps that used it. The five consumers now
declare it directly. The kit stages every layout, rejects unexpected
consumers and missing staged resources, and checks channel origins before
publication. The check scans active Godot text resources for literal paths
and known imported texture UIDs. Keep resource references literal and
register new maps before using kit assets. [Build and check commands](../../art/source/full-maps/forest-kit-v1/README.md)

The runtime registration check compares all five live boards against their
walkability and visual anchors. It also checks the actual key, door and
vortex positions, the plant roles, resource assignments, rooting positions
and native sprite transforms. The route suite includes all 240 possible
First Bites fruit layouts and Portal Crossing's gap collision, crossing,
key pickup and exit. The Portal Crossing regression tests that the amber
mouth stays open while the tail is within the tether reach and releases
after it clears.

The first bake guard counted declared resources even if a map had lost the
property that used them. The build now checks the floor, scenery and channel
bindings. The bake tests remove the floor binding while leaving its resource
declaration and require the build to reject it.

The first registration test read sprite-local pivots, which could miss a
shift of a whole scenery layer. It now compares anchors and plant transforms
in board coordinates. A temporary one-pixel shift of the First Bites scenery
root passed the old check and failed the revised check.

## Depth ownership and reversible comparison

- **Back** owns the floor, river or ravine, and Forest kit `scenery` sprites.
  Their selected pivot is a board-space rooting point. Their draw order is
  below Charlie.
- **Front** owns the Forest kit `foreground` sprites. They draw above the
  actor and keep their existing independent wind motion.
- **Depth scenery** is a stationary board-local sprite with a native rectangle
  and a `ground_y` pivot in board pixels. Individual snake sections use
  their own rail contact positions against that pivot and clip only where
  the sprite's alpha covers them. An entire snake can cross both sides.
  Whole-node sorting still works for one-point props where applicable.

The [rendered First Bites depth fixture](../../tests/check_forest_section_depth.gd)
uses an existing oak texture and grows one snake along two playable rails.
At the same pose it renders the oak with ordinary draw order, attaches the
per-section cover, and removes it again. Pixel comparisons require the far
reach to disappear behind the oak, the near reach to remain visible in
front, and the final image to match the original draw order. This fixture
is independent of the campaign and provides the reversible comparison
without changing the shipped scenery.

The old depth setup kept stale scenery bounds when the cover was removed,
even as the packed mask atlas was rebuilt. The setup now clears the
optional bounds and registers the sprite's own rectangle when present.
The fixture checks the cleared bounds as well as the restored pixels.
Keep the per-section mask for this case and retain the existing portal and
pickup masks.

## Portal presentation

[Portal pools](../../game/sluice/play/sluice_portal_pools.gd) calculate the
painted aperture motion from session queries and the two visual mouth
positions. The game controller applies the sampled values across the floor,
shadows and session. The session still owns the crossing rails and tail
clearance.

The [Portal Crossing fixture](../../tests/check_portal_crossing_overlap.gd)
renders intake, emergence and the sealed exit in the existing campaign
scene. It compares the same pose with and without the snake and its shadow
to check that both halves remain visible and the middle of the river stays
clear. It also checks both open vortex cores and runs the split-body
comparison at native, wide and tall sizes.

Run the [Foxtrot verification runner](../../VERIFICATION.md#pick-checks-for-the-change)
for scripted and rendered checks. The rendered test scenes use a virtual
display in CI. The folder identified by `--output` contains the logs and
comparison frames for the oak and Portal Crossing tests.

## Verification results

- The full headless Godot suite passed, including selectors, all five
  campaign maps, and the extended Portal Crossing regression. The isolated
  player-pack smoke loaded the five Forest maps and their runtime resources.
- The kit check reproduced 24 staged outputs. Ten bake tests passed,
  including undeclared path, UID and inherited-scene consumers, missing
  staged outputs, shared output conflicts and publication rollback.
- The First Bites foreground, the long-body oak comparison, and Jade
  Galleries overlap checks passed in a temporary Godot WebGL fixture
  package in windowless Chrome. The oak check classified 3,352 far and
  1,225 near overlap pixels with zero mismatches. Removing the cover
  restored the original comparison pixels.
- The Portal Crossing fixture passed at 1106 × 876, 1340 × 760 and
  980 × 1100 in windowless Chrome. All three frames showed actor pixels
  on both banks and zero actor or shadow pixels in the middle of the river.
  The same portal region was pixel-identical before and after the extraction
  at intake, emergence and resealing.
- Native Player, desktop Web and mobile Web exports built successfully.
  Headless smoke checks of all three isolated packs loaded all five Forest
  maps. Native rendered input, mobile touch and physical-device frame-rate
  measurements remain open.
