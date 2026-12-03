# Bandana fit review

[Score grid for all 440 frames](score-grid.png)

These are visual fit scores out of 100 for the [numbered Game captures](../README.md).
I considered how closely the collar follows the jaw, how well it covers the visible
neck join, and how it moves from the preceding frame. A frame can score lower
because the knot jumps on entry to that sprite. Adjacent frames with the same
visible fit share a score.

| Score | Visual reading |
| --- | --- |
| 90–100 | Collar reads as anchored at the neck. |
| 75–89 | Minor edge, placement, or continuity concern. |
| 60–74 | Questionable fit or noticeable movement at a swap. |
| Below 60 | Clear visual glitch, such as a side jump or a large shift in the wrap. |

| Frame | Score | Finding |
| --- | ---: | --- |
| LD-012 | 40 | Knot jumps from the rear right edge of the head to the left edge between C2 and C3. |
| RU-002 | 40 | Knot jumps from left to right at entry to C2. |
| UR-025 | 40 | Knot jumps from right to left at entry to C5. |
| DL-019 | 45 | Knot jumps from the left edge to the right edge at entry to C4. |
| DR-019 | 55 | Triangle widens and drops on the swap. Dark stray pixels show beneath the knot here and in following right-facing frames. |
| RD-019 | 55 | Knot and upper cloth jump outward and the triangle widens at entry to C4. |
| LD-019 | 55 | Knot drops and the triangle widens abruptly at entry to C4. |

## Scored image sheets

- [Down → Left](down-left.png) · [Down → Right](down-right.png)
- [Right → Down](right-down.png) · [Right → Up](right-up.png)
- [Left → Down](left-down.png) · [Left → Up](left-up.png)
- [Up → Left](up-left.png) · [Up → Right](up-right.png)

## DR-022 and DL-007 follow-up

[Before-and-after Game crops](dr-022-dl-007-before-after.png)

- `DR-022` uses the near-profile Right/Down cloth. Stray pixels from the profile
  donor extended below the knot. The revised sprite trims those pixels from
  both cloth and dye.
- `DL-007` uses the near-vertical Left/Down cloth. Its upper edge crossed the
  cream cheek beside the knot. The revised edge follows the lower jaw. The
  frame also shows the character midway through a blink.

## Pose continuity reassessment

[Earlier fix and revised sprites alongside their neighboring Game poses](dr-022-dl-007-neighbor-comparison.png)

The reassessment weights the realism of the individual pose and its continuity
equally. For realism, check the attachment, perspective and cloth shape.
For continuity, check the knot, the triangle tip and the collar against both
neighboring sprites. A pose held across several frames can look stable from
frame to frame and still jump when the sprite changes.

| Frame | Earlier fix | Revised | Visual reason |
| --- | ---: | ---: | --- |
| DR-022 | 45 | 85 | The former triangle hung lower and farther back than the adjacent drawings. The revised tip sits between their head-relative positions, and the knot follows the rear edge of the neck. |
| DL-007 | 45 | 75 | The revised drape is slightly foreshortened, the tie angles toward the following diagonal, and the blink has a single crease on each eye. The knot still rises quickly into the diagonal. |

These scores apply to the two recaptured frames. The score grid above documents
the original captures.
