#!/usr/bin/env python3
"""Register the first eight-direction paintings on Foxtrot's live head socket."""

from PIL import Image

from register_full_snake_art import FOXTROT, head_sprite, matte_for


SOURCE = FOXTROT / "art/review/sluice-snake-eight-directions-v1/poses"
OUTPUT = FOXTROT / "archive/art/runtime/sluice-initial-heads-v2"

# Each contour trims the incoming stretch of body behind the painted
# head and scarf. The game's existing body covers that region. Match
# each painted crown to its previous on-screen width with uniform scale.
POSES = {
    "up": ((247, 161), 0.82, [(190, 85), (310, 85), (310, 179), (265, 174),
                         (245, 189), (225, 190), (190, 167)]),
    "up-right": ((328, 215), 0.76, [(267, 129), (410, 129), (410, 262), (333, 259),
                                   (323, 233), (308, 225), (306, 213), (278, 215)]),
    "right": ((340, 286), 0.93, [(317, 196), (450, 196), (450, 330), (349, 330),
                           (342, 284), (336, 266), (325, 258), (317, 247)]),
    "down-right": ((300, 323), 0.78, [(343, 246), (415, 246), (415, 370), (272, 370),
                                (280, 294), (292, 282), (306, 286), (308, 274),
                                (315, 263), (333, 253)]),
    "down": ((240, 335), 0.88, [(181, 278), (313, 278), (313, 400), (181, 400)]),
    "down-left": ((168, 315), 0.87, [(85, 248), (153, 248), (170, 255),
                               (182, 264), (191, 277), (205, 270), (215, 302),
                               (215, 369), (85, 369)]),
    "left": ((114, 286), 0.92, [(45, 196), (172, 196), (169, 255), (156, 264),
                          (151, 278), (145, 292), (130, 305), (124, 329), (45, 329)]),
    "up-left": ((154, 208), 0.88, [(86, 128), (223, 128), (223, 211), (182, 224),
                             (164, 227), (152, 241), (136, 247), (86, 247)]),
}


def main():
    OUTPUT.mkdir(parents=True, exist_ok=True)
    for direction, (socket, scale, polygon) in POSES.items():
        with Image.open(SOURCE / f"{direction}.png") as original:
            paint = original.convert("RGBA")
        head = head_sprite(paint, matte_for(paint), {"socket": socket, "head_mask": polygon}, scale)
        head.save(OUTPUT / f"{direction}.png")


if __name__ == "__main__":
    main()
