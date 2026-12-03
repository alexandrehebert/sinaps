# Charlie in eight directions

This standalone sprite study uses the [original SINAPS Twilight artwork](../../versions/epsilon/art/previews/round-01/a-twilight-v1.png) as its sole visual reference. It keeps the jade scales, ivory jaw, amber eyes and coral bandana in a new pixel-art treatment.

The [source atlas](snake-atlas-v1.png) is the unmodified 1254 × 1254 PNG from the built-in image generator. The [generation prompt](prompt-v1.txt) records the exact request. The 24 individual exports in [sprites](sprites/) are centered on 256 × 256 transparent canvases at the original drawing scale. The [crop report](crop-report-v1.txt) records their source rectangles.

Angles increase clockwise from screen right. Columns run left to right in each group. Each group has a row of heads, a row of straight bodies, and a row of tails.

| Atlas rows | First column | Second column | Third column | Fourth column |
| --- | --- | --- | --- | --- |
| 1–3 | 000° E | 045° SE | 090° S | 135° SW |
| 4–6 | 180° W | 225° NW | 270° N | 315° NE |

A tail filename uses the heading of the snake. Its tip points in the opposite direction. The export centering is for artwork review. Segment attachment, turns and in-engine appearance remain unverified.
