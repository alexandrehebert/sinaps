# Painted edges at the full game raster

The earlier scene applied a shared stroke to cels with an existing
painted outline. It then presented the snake on a 2× grid. The extra
ink thickened the rim and the coarser grid amplified its steps.

The current scene draws the registered head and cloth colors at one
pixel per game-raster pixel, at the same on-screen size. A thin mesh
edge defines the moving body and tail. The source registration also
trims floor moss around the down-facing flap and west-turn cuts.

- [Artwork, previous Godot render and revised render](../art/review/sluice-b-painted-edge-v20/outline-comparison.png)
- [Matched replay at 60 fps](../art/review/sluice-b-painted-edge-v20/motion-before-after-60fps.mp4)
- [Factory pixel comparison](../art/review/sluice-b-painted-edge-v20/validation.json)

The factory uses the [painted-edge manifest](east-to-south-painted-edge-v20.json).
Native validation matched all 1,365,726 opaque head and bandana pixels
against the registered cels over 313 frames at 60 fps, with zero findings.
The replay uses the same sockets, timing and held cels as v19. Godot
also verified the five- and three-pose cadence and the raster preview
switch. The source sheet is scaled during registration to fit the route.
Godot draws the body along the live mesh.
The [v19 scene](../archive/turn_studies/sluice_twelve_pose_turns_full_turn_art_v19.tscn)
keeps the earlier raster and shared stroke available.
