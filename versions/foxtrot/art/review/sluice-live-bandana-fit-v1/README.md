# Bandana fit against the current Foxtrot render

[Current eight headings](current-eight-headings.png) · [Neck close-ups](neck-comparison.png) · [Full board comparisons](board-comparison.png)

The source is the current default Godot scene, `sluice_twelve_pose_turns.tscn`, at a 495 × 495 board raster. The [capture index](current/index.json) distinguishes the nine poses sampled from actual East → South → West playback from the three northern poses rendered in the scene’s artwork gallery.

Read the neck guide clockwise. Cyan K marks the intended attachment of the knot on the snake’s right flank. Gold T marks the triangle’s root on the opposite flank. The triangle hangs down under gravity, so its tip may sit away from T. The white dot is the registered neck socket. The colored line lengths are for visibility.

The [eight individual studies](studies/) use the corresponding full-board Godot capture as the edit source. The [ImageGen prompts](prompts.md) preserve the instructions for each pass.

The fourth comparison panel shows the RGB difference between the capture and the proposed edit after resizing the edit to the native board dimensions. All eight edits change pixels outside the marked neck area. This makes them useful as cloth studies with the real pose in context. They have no runtime asset references.

[Pixel comparison results](registration-check.json) · [Godot capture script](capture-source.gd.txt)
