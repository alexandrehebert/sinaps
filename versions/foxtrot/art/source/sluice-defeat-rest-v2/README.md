# Foxtrot defeat poses

The [ImageGen source sheet](directions.png) reads right, left, down and up in
row order. It uses the [right-facing study](../sluice-defeat-rest-v1.png) as a
reference. The [generation prompt](directions-prompt.txt) records the request.

The [native sprite pack](../../../game/sluice/art/heads/defeat/) contains four
160 × 112 transparent PNGs at one texture pixel per viewport pixel. Each
sprite includes the scarf and ink. The preparation pass uses a 50% alpha
cutoff and nearest-neighbor sampling to preserve hard pixel edges.

Placement in the continuous game can use
[registration.json](../../../game/sluice/art/heads/defeat/registration.json).
The direction keys match the final cardinal heading. All coordinates are in
pixels from the PNG's top left. For a top-left-aligned sprite, subtract
`rail_socket` from the head's ground point to position the PNG. Add that
sprite origin to the top left of `neck_seat` to get the body mesh's fitting
rect. For a wall collision, clamp the translated `opaque_bounds` inside the
board before calculating the fitting rect. Rect arrays are in `[x, y, width,
height]` order.

During the loss pose, the sprite can replace the live head and scarf together.
It already includes the X eyes in the visible views. The body can use the
existing loss grayscale setting. Use nearest texture filtering.
