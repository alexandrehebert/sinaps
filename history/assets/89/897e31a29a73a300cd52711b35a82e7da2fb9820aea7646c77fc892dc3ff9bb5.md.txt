# Directional bandana sprites with opposed continuous attachments

Status: implemented for visual review. The placement constraint is requested by Alexandre; final artistic acceptance remains separate.

## Context

The v1 strip lost the original cloth silhouette. V2 kept a downward bib and a separately orbiting knot, so their anatomical relationship changed through turns. Generated assembled concepts subsequently mixed back/flank placements, duplicated apparent ties and inconsistent visibility. Numeric root continuity alone did not catch these visible defects. Alexandre selected one side triangle, usually covering the cream neck, and exactly one knot on the opposite side, fitted per retained head direction and checked in motion.

## Decision

Keep one projected ventrolateral material coordinate and its exact opposite. At the actual flexible neck 30 native px behind the skull, use the displayed center C, local ground tangent t, normal n=(-t.y,t.x) and current tapered/modulated half-width w. Define `d = w * (0.75 * (n.x, 0.20*n.y) + (0, 0.60))`. The triangle root is `C+d`; the single knot root is `C-d`. The ventral contribution stays positive for all headings. This is an explicit 2D volume projection, not a new 3D simulation. There is no head-frame side selection, full-garment mirror, heading-conditioned layer swap or opacity fade.

Reuse the retained coral/gold paint. Export wrap, triangular panel and one connected knot assembly separately for all 32 retained head IDs, each with a raster registration matrix and source root. The extra 127.5° study receives assets for direct inspection but stays omitted by the existing runtime selector. Preserve the original head pixels and current body/neck geometry.

At runtime, vertices remain in continuous material coordinates on the actual neck, independent of discrete head artwork. Per-frame texture UVs use the recorded registration matrix. The atlas may change with the head ID while the triangle and knot geometry/root pair stay continuous. The wrap follows sampled curved body cross sections. The triangle lies along the flank toward the trailing body; the knot's small ends extend away from its opposed attachment.

## Evidence and limits

Acceptance checks inspect both source alpha and actual native raster output: one connected knot assembly, visible cloth near each declared root, opposite rendered attachment patches, separate final triangle/knot contributions, profile cream overlap, protected face pixels, frame-boundary centroid/coverage changes, short/tight curved poses and recorded turns. Root metadata and passing source tests cannot substitute for this inspection. Keep pause/seek/toggle, export packaging and final art acceptance distinct.

[Implementation and evidence](../../versions/epsilon/art/previews/round-60-bandana-directional/README.md). Native macOS evidence does not establish Web/phone behavior or arbitrary gameplay collision clearance.
