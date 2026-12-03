# Shared head and body outline

The previous review drew the head's extra outline into its atlas and
darkened a two-pixel strip inside the body's texture. That produced
different contours and left the tail tip dependent on the strip art.

The current scene composites the head and body first. The outline shader
inks one pixel inside and one outside their combined silhouette with the
same color. The contour follows the exposed exterior at the neck, bend
and tip. The authored face, scarf and scale details are still visible
inside the rim. [Godot CanvasGroup documentation](https://docs.godotengine.org/en/4.6/classes/class_canvasgroup.html)

- [West exit at matched scale](../art/review/animation-factory-east-to-south-shared-outline-v5/west-exit-outlines.png)
- [Native side-by-side at 60 fps](../art/review/animation-factory-east-to-south-shared-outline-v5/motion-before-after-60fps.mp4)
- [Native side-by-side at quarter speed](../art/review/animation-factory-east-to-south-shared-outline-v5/motion-before-after-quarter-speed.mp4)
- [Native validation](../art/review/animation-factory-east-to-south-shared-outline-v5/validation.json)

The left view is the previous [v4 scene](../archive/turn_studies/sluice_twelve_pose_turns_outline_v4.tscn).
The right view is the current default. The
[v5 manifest](east-to-south-shared-outline-v5.json) binds the shared-outline
scene and the same seven held poses per turn. Artistic approval is pending.
