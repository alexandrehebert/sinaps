# Even head outline between turn and straight poses

The previous shared outline applied the same stroke to every drawing, but
the painted crown still had a dark band inside it. For the final west
profile, 47 of 47 sampled columns had another dark pixel immediately
inside the authored edge. At west pose 09, 34 of 43 columns had one.
That gave the final crown a heavier line in motion.

The factory's `clean_crown_rim` recipe replaces the dark band at the crown
with adjacent green paint before Godot adds the shared two-pixel stroke.
The alpha masks and the pixels below the crown treatment match the
previous version in all 24 cels. The validation uses the opaque silhouette
for crown motion so a change in paint does not register as movement.

- [Matched west-turn and straight-profile close-ups](../art/review/animation-factory-east-to-south-crown-rim-v6/west-crown-poses.png)
- [Native side-by-side at 60 fps](../art/review/animation-factory-east-to-south-crown-rim-v6/motion-before-after-60fps.mp4)
- [Crown sample counts](../art/review/animation-factory-east-to-south-crown-rim-v6/crown-rim-check.json)
- [Native validation](../art/review/animation-factory-east-to-south-crown-rim-v6/validation.json)

The earlier v5 playback is on the left. The current default is on the
right. Both use the same seven held drawings per turn and the same
travel timing. [V6 manifest](east-to-south-crown-rim-v6.json)
