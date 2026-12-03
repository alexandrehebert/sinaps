# Sluice bandana continuity and jaw clearance

[All eight turns at their five sprite positions](all-eight-rated-poses.png) · [Score grid for all 440 Game frames](score-grid.png) · [Before-and-after jaw clearance](jaw-clearance.png)

The Game captures use the finished outline and the revised bandana sprites.
The cloth starts below the visible jaw so its expanded rim meets the face
edge. The sixteen registered bandanas share the same drape and folds.
The visible part of the tie narrows as it passes behind the head, and the
triangle point advances in increments of at most about six native pixels
relative to the head socket.

## Numbered Game sheets

| Entry | Turns |
| --- | --- |
| Down | [Down → Left](down-left.png) · [Down → Right](down-right.png) |
| Right | [Right → Down](right-down.png) · [Right → Up](right-up.png) |
| Left | [Left → Down](left-down.png) · [Left → Up](left-up.png) |
| Up | [Up → Left](up-left.png) · [Up → Right](up-right.png) |

Each sheet contains 55 captured frames, sampled at 60 Hz. Read left to right,
then down. Gold marks the first frame of a new sprite. Each image carries a
frame ID, sprite number and board tile. Frame IDs are specific to this
capture. Game timing has changed since the earlier review.

## Ratings

The score is a visual judgment. Pose realism contributes 50 points. It
accounts for jaw clearance, believable knot attachment and the shape of
the drape. The two neighboring sprites contribute 25 points each. These
account for movement of the knot and tip, and how the silhouette changes at
the swap. At a clip boundary the single available comparison is weighted
twice. Frames holding the same sprite share the transition score. The
realism score improves once the body settles under the exit collar.

- DR-022 scored 91. The smaller profile triangle and rear knot carry through
  from the diagonal, with the larger outline below the cream jaw.
- DL-007 scored 92. The collar follows the underside of the cheek with a
  gradual change in tie size toward the diagonal.
- RU-002 and UR-009 scored 83. The knot now tucks out of view through
  Right → Up, but that first profile-to-rear turn still reads more abruptly.
  The Up → Right diagonal also has a tighter shoulder contour than the
  neighboring sprites.

[Per-frame scores and component values](frame-scores.json) · [Sprite preparation script](../../../tools/art_pipeline/prepare_continuous_bandana.py)

## Shared neck outline

[Game comparison with separate and shared outlines](shared-neck-outline.png)

The body, bandana and head now share one outline in Game and Debug.
The collar tucks underneath the head paint, so the larger outline follows
the combined exterior. In the tested Down → Left, Down → Right and Right →
Down frames, the dark seam below the cream jaw measured two native pixels
after the change, compared with five in the earlier captures. The numbered
sheets above show the earlier lowered-collar build.

## Bandana edge over the body

[Game comparison with the bandana edge restored](bandana-edge-over-body.png)

The bandana uses the same outline material as the body. Its edge remains
visible where the cloth crosses the body. The head masks the bandana and
its ink where they overlap. In the Left → Up sample, the restored edge is
four native pixels across on a measured row, matching the exterior edge
on the other side of the cloth. Debug and Game use the same layering.

## Up-right collar curve

[UR-012 and RU-012 before and after smoothing](up-right-collar-curve.png)

The Up-right head trim originally began partway across the lower head edge.
It jumped upward by six pixels at column 17, and the bandana followed that
step. The revised trace starts at the flank and follows a continuous curve
under the head. Game captures show the correction in both turn directions.
