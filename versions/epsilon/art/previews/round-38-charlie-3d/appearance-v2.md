# Charlie 3D appearance study v2

A visual refinement of the isolated continuous 3D prototype. The same fixed camera, 48 px horizontal cells and substantial body radius remain in use; this does not replace the approved 2D arena renderer or establish a production art pipeline.

![Current workshop](workshop-appearance-v2-final.png)

[30-second native replay](turns-appearance-v2-final.mp4) · [Native-size before/after](comparison-appearance-v2.png) · [Dressed/bare turns](turns-appearance-v2-final.png) · [Short and plain silhouettes](shorts-appearance-v2-final.png)

## Appearance changes

The original East artwork guides the amber eye, blunt wedge snout, olive palette and small patterned neck cloth. The 3D snout is fuller toward its end; the lower jaw follows it. Pupil position now accounts for the overhead camera instead of disappearing behind the iris. The surface groups muted olive and blue-green passages across multiple irregular scale cells, with quieter seams and lighter ventral scutes. Body thickness is unchanged.

The collar has slight raised folds and a burgundy/coral treatment with a simple gold diamond stitch. A small geometric knot joins shorter rooted tips. Only the closed collar receives an inverted-hull outline: applying that technique to open triangles had painted the cloth tips black. No cloth simulation or customization is implemented. The stitch is a procedural placeholder, not a reproduction of the approved embroidery.

The comparison is **v1 left / v2 right**, both full native 744 × 640 captures at time 4.20 seconds on route 0. No independent character resizing, painted corrections or bitmap generation is used. The same experimental camera remains approximately 59.3° above the floor, with 48 horizontal / about 41.3 vertical pixels per cell. It still needs evaluation against the approved arena camera.

## Verification

- All 18 existing Epsilon suites passed ([combined log](suites-appearance-v2.txt), [component reports](engine-checks-appearance-v2/)).
- Independent geometry: 3,360 poses, 10,712,832 triangle examinations, zero reversed/degenerate faces ([report](geometry-appearance-v2.txt)). This audits the continuous anatomical mesh; it is not a collision or garment-clearance certification.
- Native macOS Godot 4.6.3 Compatibility/M1 Pro: 24 paired dressed/bare turn states, 16 short/plain states, identical paused pixels, unchanged runtime source hashes ([report](native-checks-appearance-v2-final.json), [log](native-appearance-v2-final.txt)).
- All 30 green skull samples are byte-identical during held-tail growth, with cosmetic bite disabled for that isolated comparison ([readback](growth-surface-appearance-v2-final.json)).
- Native replay: 720 frames, 24 fps, 30 seconds, 744 × 640 H.264, encoded and independently decoded for duration/dimension/proof checks ([report](turns-appearance-v2-final.json)). Source PNGs are preserved in a CRC-checked ZIP with every frame hash verified ([archive report](native-frame-archive-appearance-v2.json)).

V2a retains a raised-brow trial which obscured the eyes. V2b removes those brows but still has weak pupil visibility and bright cloth. V2c refines the pupil and palette; final v2 removes the open-tip inverted outline. Their distinct captures/logs are retained. A Pillow comparison attempt could not run because Pillow was unavailable; the retained Swift assembler performs the actual native-size comparison successfully.

## Next review

Review the face in front, side and rear turns at game size, the dressed/bare neck, and the short snakes. The head remains a procedural approximation of Charlie; painterly finish, expressive feeding, matching arena shadows and final production modeling remain open. The forest scene, arbitrary player steering, collisions, Web/phone acceptance and performance measurement are unchanged pending work. Passing engine checks does not establish artistic approval.

Launch [the native workshop](../../../tools/launchers/Launch-charlie-3d.command). The existing launcher now opens v2; the original v1 sources and media remain frozen in [its change record](../../../../../history/changes/r24-01-charlie-3d-prototype-v1.md).

The next implementation milestone is a playable comparison using Epsilon's actual steering and collision rules, retaining a renderer switch. Camera matching and performance must be evaluated there before production adoption.
