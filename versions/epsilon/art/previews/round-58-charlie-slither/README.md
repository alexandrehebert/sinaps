# Charlie slither v1

Charlie now sends a side-to-side wave along the body toward the tail. Two travelled-distance waves vary the spacing and strength of each bend. The body stays seated on the floor while the head gently rises and dips around its 6 px resting lift. The neck follows the head, and the tail keeps its damped response to the body.

[Watch the native comparison](slither-before-after-v1.mp4). The previous motion is on the left and the revised motion is on the right. Both halves show the same replay times and the native 48 px cell scale. The first three seconds show a straight approach into one turn. The next three show the opposite turn. The camera crop follows the logical head in both halves so the underlying geometry is directly comparable.

- [First route comparison](comparison-route-0-after-v1.png)
- [Opposite turn comparison](comparison-route-1-after-v1.png)
- [Full board after the change](map-route-1-after-v1.png)

Use the map’s **Subtle motion** toggle to compare the animated pose with fixed head lift and unmodulated body geometry. The replay uses distance for phase, so pause and seek reproduce the same pose.

The geometry sweep covered 5,940 poses and 2,536,584 triangles across 12 route fixtures, five lengths and three lift settings. The straight-body motion reached about 3.8 px sideways and the default head lift ranged from 4.77 to 7.24 px. The map passed 495 poses, and the native before/after captures reproduced pixels exactly on pause and seek. Artistic approval and Web and phone validation remain open. [Map verification](map-checks-v1.json) · [Native verification](native-after-v1.json)
