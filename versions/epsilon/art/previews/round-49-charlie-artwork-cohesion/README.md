# Gameplay artwork proportions and coherent skin — v2

The reference is Charlie inside the gameplay board of the original round-01 artwork, at matched ~48px head width. The previous body was22.5px across; the final body is26px, compared with approximately25px in the source. Original head size,6px head lift and32px local rise remain. No bandana is present.

## Visual review

- [Previous above / revised below, East left / diagonal right](review-before-after-detail-4x-v2.png).
- [Original gameplay-board crop left / current prototype right](review-original-reference-v2.png). Source crop is1:1; the historical bandana remains only in the reference.
- [Before/after movie](artwork-cohesion-v2.mp4): genuine frozen round48 baseline left/current right, both6px lift; native above/4× detail below. Eight seconds,768×384,24fps, double-left then tight-S, simulation0.65/0.4 speed.
- [32 headings](review-directions-v2.png), [tight bends at6/10/12px](review-tight-bends-v2.png), [workshop](review-workshop-v2.png).
- Open `versions/epsilon/tools/launchers/Launch-charlie-2d.command`. Existing route/length/height/pause/guides/Subtle motion controls remain.

## Artwork and movement

The initial broad-striped retained body strip did not match the reference's rounded diamonds. The final renderer crops the exact original gameplay body at(1290,419,48,28), samples green rows4.5–23.5 and cream rows25.5–27.5, and repeats over48px. Source PNGs remain untouched. A private head-led skin shader preserves earlier prototypes. A bounded feather of body pigment into only the green rear skull softens the material break. Alpha, amber eyes, cream jaw and dark facial ink remain original. No rigid neck is added.

Body/tail wave increases to0.55px plus0.20tailpx, maximum measured0.723px, with0.7%width modulation. The tip and final24px under the head remain anchored. Green scale pigment shifts at most0.50sourcepx longitudinally/0.30crosswise, while crown elasticity is increased from0.35 to0.60sourcepx times its bounded envelope. All motion uses travelled distance and freezes on pause; no wall-clock shader TIME is used. The logical ground trail, cell turns, head yaw selector, local lift and tail-length rule are preserved.

## Checks and provenance

Independent actual-mesh review passes7,685,533assertions across7,566poses/3,134,424triangles, with zero projected/ground folds and exact0px ground/attachment/tip/effective-height error. Native final v2 covers32headings,ninebends,fullUI,exactpause/runtimehashes, zero alpha differences and8,671GPU-classified protected face pixels with zero differences. A native texture-only probe changes851pigment pixels with identical vertices and zero alpha differences, establishing pigment movement independently of body motion. Pure motion math passes105,516assertions. All18requiredGodot suites pass again after final shader integration.72protected original art/path/height/tail/shared-shader states match the factory baseline. FinalH264duration/dimensions/decoded proof pass;384authoritativePNGframes from both iterations are CRC/source-SHA archived. Updated native macOSGodot4.6.3Compatibility/M1Pro workshop process88887 and clean startup were observed.

v1 media and runtime copies preserve the initial thicker body with the old long-stroke strip, before the actual gameplay tile was chosen. Its screenshot-RGB face classifier falsely reported55differences on semi-transparent pixels. Retained GPU-mask probes classify original source texels before compositing and confirm protection; final v2 uses that correct classifier. The original alpha comparison was always exact. Component diagnostic parse failures and over-tight numerical derivative tolerances remain retained and are not labelled passing. Exact source-row and tile studies document sampling decisions. No new AI raster generation was needed; all painting is retained original artwork.

## Remaining visual limits

The head remains somewhat darker/finer than the body in some yaw drawings. Rear feathering improves the join but does not create a perfectly shared painted all-angle master. The small48px body tile repeats, especially visible at4×. Final artistic approval, exact all-angle artwork match, original tail-tip extraction, collision/feeding clearance, arena lighting and Web/phone acceptance remain open. No commit,push or deployment was performed.
