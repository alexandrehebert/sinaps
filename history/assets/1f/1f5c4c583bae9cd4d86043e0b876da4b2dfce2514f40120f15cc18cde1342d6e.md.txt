# Bandana placement and assembled-direction concepts — v3

## Current comparison: back or one side

![Upper-back option above / fixed-flank option below](placement-options-nearest2x-v1.png)

Both rows show East, South, West and North in that order. **Top row: compact triangle resting on the upper back, pointing toward the tail. Bottom row: triangle resting on one flank.** Alexandre questioned whether the hanging bib would ever look natural and suggested these alternatives during the concept work. The current recommendation is the compact upper-back option: it has body support and reads in every direction. Give the South view clear flat folds/contact so it cannot read as a pointed hat; register one explicit knot in North, where two ends currently suggest separate ties. The flank option is quieter but must disappear as that side turns away; its West pose illustrates this. The South flank view exposes very little panel, so exact all-angle side registration is still unresolved.

These are assembled appearance proposals, not a user-approved final choice or a stable animated garment. Knot placement, consistent material-side attachment and camera occlusion still need registered landmarks and motion review. No runtime replacement is made in this pass.

## Earlier hanging-bib exploration

Alexandre rejected v2’s placement: the triangle belongs under the neck and the knot over it. This pass generates the assembled snake first, fitting the cloth to each head/neck view as one image. It changes no game renderer or runtime artwork binding.

![Eight complete directional snake concepts](overview-nearest2x-v2.png)

The first preview shows East, Southeast, South, Southwest, then West, Northwest, North and Northeast. The upper/dorsal knot and lower/ventral triangular bib are designed for the camera in each pose. In rear views, the neck naturally conceals the ventral triangle; it is not painted on the green back. Both profile views keep the knot above the neck and gold triangle below the throat instead of rotating the garment upside down.

## All 32 intended head-view slots

[All 32 concepts at reference tile density](all32-concepts-native-density-v2.png).

| Sheet | Intended headings, clockwise from East | Enlarged preview |
| --- | --- | --- |
| 1 | 0, 15, 30, 45, 52.5, 60, 67.5, 75° | [Eight assemblies](masters-01-nearest2x-v2.png) |
| 2 | 90, 97.5, 105, 120, 127.5, 135, 150, 165° | [Eight assemblies](masters-02-nearest2x-v2.png) |
| 3 | 180, 195, 210, 225, 232.5, 240, 247.5, 255° | [Eight assemblies, revision 2](masters-03-nearest2x-v2.png) |
| 4 | 270, 285, 292.5, 300, 307.5, 315, 330, 345° | [Eight assemblies](masters-04-nearest2x-v2.png) |

Each sheet reads left-to-right across its first row, then its second row. The combined montage reads eight slots per row. These are **intended view assignments**, not measured generated yaw or registered production sprites. The native reference manifest preserves every source head ID/angle. The retained 127.5° study still has a concept slot, but remains excluded from current runtime selection.

The built-in image-generation tool made seven original images: one overview, four eight-pose sheets, a second version of sheet 3 and the later back-versus-flank comparison. All raw outputs, [exact prompts](../../source/round-59-bandana-masters/generation-manifest.json), native bare references and capture/calibration source are preserved. The original approved East painting supplies coral cloth, gold motif and outline reference. Current native bare snake renders supply the 32 head-view targets.

## Fit review and limits

The assembled direction reads more consistently: broad bib below the throat, snug wrap, small upper knot, visible cream jaw, and no obvious cloth across eyes or mouth. Independent visual review covers the overview and all 32 first-version slots. It flagged an abrupt 240°→247.5° rear-view change in sheet 3; a targeted second generation reduces the exposed bib at 240° and retains a small ventral side edge at 247.5°. This improves the static progression, but knot registration and intermediate motion still need checking. [Independent review](independent-review-v1.txt).

Generation also repaints some heads, eyes, cream shapes and scale clusters despite the preservation prompt. Fine yaw spacing is approximate, and some adjacent poses look nearly identical. The generated originals are softer than exact native sprite pixels. Nearest-only density previews show their appearance at the original 192px reference-tile density, with a separate nearest 2× enlargement. This is a calibration preview, not proof of original pixel identity or final art approval.

After selecting a placement, the implementation stage is to register an accepted assembled cloth drawing to each retained head, preserve the skull artwork and flexible neck, extract matched layers and record knot/bib landmarks. Check both turn senses, actual head-frame boundaries, short bodies, raised poses and intermediate frames before replacing the current runtime. Static concepts cannot establish absence of teleportation, production alpha masks, gameplay, Web or phone behavior.

## Actual checks

Native macOS Godot 4.6.3 Compatibility / Apple M1 Pro captured all 32 bare reference poses at the existing 48px grid. The final calibration verifies visible green snake pixels in every one of 32 montage cells. PNG headers, sizes and SHA256 provenance are recorded; the bandana class, hem shader, rig, map controls/arena and export preset match the task baseline. No runtime changes, cloth extraction or motion tests were made. No engine-regression claim is attached to the generated concepts.

The first montage helper hit an RGB/RGBA blit mismatch and its all-32 image is invalid; its source/log/output are retained as failed evidence. Final **v2 density previews** convert to RGBA8 and pass cell-content checks. The earlier per-sheet/overview v1 exports remain archived; use the v2 preview links above. [Artifact checks](artifact-checks-v2.json) · [Final calibration](calibration-checks-v2.json).
