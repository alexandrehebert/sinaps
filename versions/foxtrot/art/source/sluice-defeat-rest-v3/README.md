# Foxtrot full-snake defeat artwork

[Full-size ImageGen artwork](full-right.png) · [Generation prompt](full-right-prompt.txt)

[Native sprite](full-right-native.png) is a 264 × 88 RGBA frame with a
240 × 61 painted area at (12, 14). The 50% alpha cutoff and nearest-neighbor
sampling keep the pixel edges crisp. The tail sits to the left and the head
faces right. The frame includes the head, scarf, body and tail.

For a fixed, right-facing defeat pose, align the sprite's rail socket at
(198, 60) to the board's head position and use nearest filtering. The socket
places the tail 186 pixels behind the rail anchor, matching three 62-pixel
tiles. For a loss on a bend or after growth, the full drawing can serve as
the seam and palette reference while the
[directional sprites](../sluice-defeat-rest-v2/README.md) attach to the
live body mesh.
