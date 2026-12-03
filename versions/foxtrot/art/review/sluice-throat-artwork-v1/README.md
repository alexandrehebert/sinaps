# Throat curve paintover

[Full two-pose artwork](paintover.png) · [Current native Godot renders](godot-source.png) · [Neck close-ups](join-comparison.png)

The paintover targets the last part of the body. The straight flank holds its
line until the upward bend. The body edges and cream stripe follow the bend
into the green throat beneath the jaw. In the current render, the crease and
stripe break are concentrated at the connection. In the paintover, the rise
begins before the connection, and the last visible cream pixels continue
along that curve.

Use the painted bend as the shape target. Fit a horizontal entry tangent
and an ascending tangent at the throat to the existing grid and head placement.
Keep the exposed width across that curve and carry the existing paint along it.
The close-ups resize the generated board to match the native board for review.
The paintover gives the intended shape at approximately the same scale.

## ImageGen prompt

Precise Foxtrot pixel-art paintover of two adjacent equal square game screenshots (left faces left, right faces right), as reference artwork for a game developer. Preserve their full original layouts, orange tile backgrounds, the two tail and far corner positions, profile heads, dark outlines, olive body and centered ochre diamonds. Make only the conspicuous front neck section easier to read. Main correction: the horizontal body centerline stays straight along its existing row for most of the body, then follows ONE visible smooth rounded bend UPWARD in the last roughly 40–50 native pixels, progressively changing tangent, ending underneath and aligned with the green throat under the cream chin. The rising segment should be clearly visible as a short arc, like the beginning of a quarter circle, with a soft horizontal tangent at the start and an up-diagonal tangent just before it goes behind the throat. The green throat is the projection beneath the jaw and is the endpoint; do not run the body flat into the side of the face or behind the eye. Preserve original full visible body thickness perpendicular to the curve, smooth parallel inside and outside contours of the bend, and keep the cream belly stripe following that same curve and rising cleanly under the green throat. There is one continuous silhouette and no internal outline crossing the joint, no pinch, hook, bump, switchback or stretched diamond. The same geometry works in mirror for Left and Right. Keep both profile snakes scarf-free, no accessories. Preserve native coarse crisp pixel art, original angle, head proportions, palette and idealized natural continuity. Both full snakes and backgrounds remain visible, equal canvas pair, no text, arrows or annotations.
