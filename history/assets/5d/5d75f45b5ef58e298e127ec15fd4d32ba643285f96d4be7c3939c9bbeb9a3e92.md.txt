# Charlie original-art triangular bandana — v2

Alexandre rejected v1’s thin red strip, mismatched pixel style/outline and missing triangular front flap. V2 restores the broad coral bib and gold motif from the retained artwork. **Bandana · B** still toggles it on the integrated map.

![Reference / rejected v1 / revised v2 at nearest 4×](reference-previous-revised-4x-v1.png)

**Left: original approved East painting. Middle: rejected v1. Right: current v2.** The reference head is aligned at approximately the same 0.75 source scale; it is a visual comparison, not a claim that the current head painting is identical. Only cropping, nearest enlargement and comparison layout are applied here.

[Six-second native turn movie](bandana-triangle-v2.mp4) · [16 paired headings](headings-dressed-above-bare-final-v1.png) · [Current map](desktop-bandana-control-final-v1.png) · [One-cell stress pose](map-tight-length-1-final-v1.png) · [Reverse turn](map-route-1-dressed-final-v1.png).

## Artwork and attachment

The lower gold-bearing triangle was previously treated as another loose end. The new exporter reassembles the retained `snake-rig-v2/bandana-collar.png` and `bandana-tip-1.png` into one broad bib; `bandana-tip-0.png` is the small upper tied flap. Their decoded RGBA recomposes the retained full master exactly. The 28×55 bib and 20×19 bow are crops only: no regenerated paint, recoloring or asset resampling. This retains the original matte coral folds, pixel clusters, plum border and gold embroidery. No new image-generation prompt was used.

The collar still samples the actual flexible neck 25 native px behind the skull, including lift, taper and width modulation. The knot stays on the same negative local normal with 0.5px cloth thickness. Eleven cross sections fit the 9px wrap. Its folds also come from the original cloth; a roughly one-native-pixel plum hem separates fabric from skin, where the whole-snake outer outline cannot draw an internal boundary.

The bib uses uniform scale `(half_width + 0.5) / 18.45`, approximately 0.732 on normal necks, close to the head’s 0.75 source scale. It hangs screen-down and never rotates upside down in West. Its ventral-surface visibility eases away toward North. Only the small upper flap orbits around the fixed anatomical knot. There is no complete-garment mirror, heading-based root swap, z-order switch or cloth clock. The existing head alpha occludes the garment. In down-facing views most of the bib can be hidden by the skull, leaving upper folds and bow visible; review the native atlas before artistic acceptance.

## Verification

[Independent geometry/art/control checks](geometry-checks-worker-v1.json) pass **789,588 checks / 11,586 poses**, including 563 full-rig updates, all 31 actual head-frame boundaries, three map routes, five lengths, 0/6/12px lift and dense actual-garment turn samples. Root and center errors are zero; maximum vertex movement across a tiny head-frame boundary is 0.00013648px. All 278,064 inspected triangles are finite, nondegenerate and consistently wound within each mesh. Original bib palette, 919 opaque source pixels, 73 gold-class pixels, triangular point, downward hang, continuous visibility, pause/seek/toggle and map mode preferences pass. Dense garment-only samples supplement full-rig checks rather than being claimed as full body rebuilds.

Native macOS Godot 4.6.3 Compatibility / Apple M1 Pro passes 16 paired dressed/bare headings, three paired map turns, short/long bodies, exact paused map pixels and exact toggle restoration. Independent visual review confirms the restored profile triangle and attached short-body fit; it does not grant artistic approval. The final hem revision is covered by the final native capture and package check; its geometry is unchanged from the independent geometry sweep.

All 18 required engine suites pass. The isolated exported map resourcepack loads the three cloth images and hem shader, moves the garment, toggles it and remembers the choice across map-mode recreation. The six-second 744×764 / 24fps film keeps the approved 48px grid. All 144 native PNG frames are retained in [the CRC/SHA256-verified archive](native-frames-v1.zip); H264 duration, dimensions and independent decoded proof pass.

V1 and the first v2 native trial remain preserved. This revision changes presentation only. Final artistic approval, arbitrary playable steering/collision, feeding, Web/WebGL and real-phone acceptance remain open; the separate deferred jaw/belly alignment issue remains open. No commit, push or deployment was requested or performed.
