#!/usr/bin/env python3
"""Build the eight Foxtrot head fills and common bandana shade masks."""

import json
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter

ROOT = Path(__file__).resolve().parents[2]
ORIGINAL = ROOT / "archive/art/runtime/sluice-source-milestone-v1"
OUTPUT = ROOT / "archive/art/runtime/sluice-head-turnaround-v2"
REVIEW = ROOT / "art/review/sluice-head-turnaround-v1"

# Direction, existing source name, and native gameplay socket.
POSES = (
    ("up-left", "up-left", (52, 58)),
    ("up", "up", (44, 51)),
    ("up-right", "up-right", (34, 58)),
    ("right", "right", (90, 81)),
    ("down-right", "diagonal-right", (97, 86)),
    ("down", "down", (54, 100)),
    ("down-left", "diagonal", (47, 86)),
    ("left", "left", (54, 83)),
)

OLIVE = (
    (45, 54, 40), (57, 67, 50), (69, 79, 53), (81, 91, 62),
    (94, 104, 68), (106, 114, 75), (114, 122, 79), (125, 133, 85),
    (140, 149, 98), (155, 164, 109), (171, 179, 120), (182, 188, 129),
)
CREAM = ((148, 127, 89), (174, 151, 106), (198, 175, 127),
         (219, 190, 139), (232, 208, 156), (244, 219, 166), (248, 229, 181))
GOLD = ((104, 71, 33), (134, 91, 44), (162, 110, 51),
        (191, 127, 55), (214, 151, 66), (233, 175, 85), (248, 198, 115))
CLOTH_SHADES = (65, 76, 88, 100, 110, 120, 128, 137, 146, 155, 165)
REFERENCE_CLOTH_GREEN = (96, 137, 161)
REAR_CROWN_ACCENTS = {"up-left": (42, 36), "up": (49, 37), "up-right": (58, 38)}
# Optical landmarks on each native canvas. The far eye is foreshortened,
# and the rear views hide the eyes and snout behind the crown.
EYES = {
    "left": ((39, 49, 21, 15),),
    "right": ((105, 47, 21, 15),),
    "down-left": ((38, 52, 20, 14), (7, 49, 9, 11)),
    "down-right": ((105, 52, 20, 14), (136, 49, 9, 11)),
    "down": ((37, 66, 20, 15), (74, 66, 20, 15)),
}
NOSTRILS = {
    "left": ((12, 52),),
    "right": ((131, 50),),
    "down-left": ((15, 58), (22, 59)),
    "down-right": ((128, 58), (121, 59)),
    "down": ((51, 77), (60, 77)),
}
KNOTS = {
    "up-left": (85, 47), "up": (81, 58), "up-right": (76, 58),
    "right": (48, 50), "down-right": (59, 50), "down": (8, 65),
    "down-left": (84, 50), "left": (101, 49),
}
# Keep the original projection through the near profiles. Narrow the
# widest rear crowns and shorten the tall Down crown about the socket.
CROWN_SCALE = {"up": (0.96, 1.0), "up-right": (0.95, 0.95), "down": (1.0, 0.97)}
LIT_CROWN = {
    "up-left": (46, 18), "up": (47, 18), "up-right": (48, 18),
    "right": (104, 35), "down-right": (110, 36), "down": (56, 46),
    "down-left": (34, 36), "left": (42, 35),
}


def nearest_green(value, palette):
    return min(palette, key=lambda color: abs(color[1] - value))


def material_color(rgb):
    red, green, blue = rgb
    if red >= 145 and 4 <= red - green <= 62 and blue > green * 0.63:
        return nearest_green(green, CREAM)
    if red >= 100 and red - green >= 24 and green > blue * 1.26:
        return nearest_green(green, GOLD)
    if green >= 49 and green >= blue + 9 and red <= green + 15:
        return nearest_green(green, OLIVE)
    return rgb


def load_pose(source):
    if source != "up-right":
        return (
            Image.open(ORIGINAL / f"{source}-head-fill.png").convert("RGBA"),
            Image.open(ORIGINAL / f"{source}-bandana-shades.png").convert("RGBA"),
        )
    raw = Image.open(REVIEW / "source/up-right-imagegen.png").convert("RGBA")
    alpha = raw.getchannel("A").point(lambda opacity: 255 if opacity >= 128 else 0)
    raw.putalpha(alpha)
    head = raw.crop(alpha.getbbox())
    head = head.resize((88, round(head.height * 88 / head.width)), Image.Resampling.NEAREST)
    mask = Image.new("L", head.size)
    mask.putdata([
        255 if opacity and red - green > 24 and blue < green * 0.70 else 0
        for red, green, blue, opacity in head.getdata()
    ])
    return head, Image.merge("RGBA", (mask, mask, mask, mask))


def shade_anchors(head, cloth):
    greens = sorted(pixel[1] for pixel, coverage in zip(head.getdata(), cloth.getdata()) if coverage[3])
    return [greens[round((len(greens) - 1) * quantile)] for quantile in (0.20, 0.55, 0.90)]


def cloth_shade(green, anchors):
    # Match the shadow, midtone, and highlight bands to the original
    # profile/front family. Keep each drawing's fold and knot geometry.
    segment = int(green >= anchors[1])
    low, high = anchors[segment:segment + 2]
    ref_low, ref_high = REFERENCE_CLOTH_GREEN[segment:segment + 2]
    normalized = ref_low + (green - low) * (ref_high - ref_low) / max(1, high - low)
    return min(CLOTH_SHADES, key=lambda shade: abs(shade - normalized * 128 / 145))


def match_rear_crown_accent(head, facing):
    if facing not in REAR_CROWN_ACCENTS:
        return
    center_x, center_y = REAR_CROWN_ACCENTS[facing]
    for y in range(center_y - 4, center_y + 5):
        for x in range(center_x - 4, center_x + 5):
            pixel = head.getpixel((x, y))
            if pixel[:3] in (OLIVE[6], OLIVE[7]) and pixel[3]:
                head.putpixel((x, y), (*OLIVE[6], pixel[3]))


def fit_crown(head, mask, socket, facing):
    sx, sy = CROWN_SCALE.get(facing, (1.0, 1.0))
    if sx == sy == 1.0:
        return head, mask
    transform = (1 / sx, 0, socket[0] * (1 - 1 / sx),
                 0, 1 / sy, socket[1] * (1 - 1 / sy))
    return tuple(layer.transform(layer.size, Image.Transform.AFFINE, transform, Image.Resampling.NEAREST)
                 for layer in (head, mask))


def remove_painted_rim(head, mask):
    inner = head.getchannel("A").filter(ImageFilter.MinFilter(9))
    sample = head.copy()
    shade = mask.copy()
    for y in range(head.height):
        for x in range(head.width):
            pixel = sample.getpixel((x, y))
            touches_canvas_rim = min(x, y, head.width - 1 - x, head.height - 1 - y) < 3
            if not pixel[3] or (inner.getpixel((x, y)) and not touches_canvas_rim) or max(pixel[:3]) >= 53:
                continue
            donors = [
                (dx * dx + dy * dy, x + dx, y + dy)
                for dx in range(-7, 8) for dy in range(-7, 8)
                if 0 <= x + dx < head.width and 0 <= y + dy < head.height
                and (near := sample.getpixel((x + dx, y + dy)))[3] and max(near[:3]) >= 60
            ]
            if donors:
                _, donor_x, donor_y = min(donors)
                head.putpixel((x, y), sample.getpixel((donor_x, donor_y)))
                mask.putpixel((x, y), shade.getpixel((donor_x, donor_y)))


def clean_eye_region(head, x, y, width, height):
    for row in range(max(0, y - height // 2 - 2), min(head.height, y + height // 2 + 3)):
        for col in range(max(0, x - width // 2 - 4), min(head.width, x + width // 2 + 5)):
            red, green, blue, alpha = head.getpixel((col, row))
            if alpha and (max(red, green, blue) < 74 or (red - green >= 25 and blue < green * 0.68)):
                head.putpixel((col, row), (*OLIVE[3], alpha))


def paint_eye(head, x, y, width, height):
    eye = Image.new("RGBA", (23, 15))
    draw = ImageDraw.Draw(eye)
    draw.polygon(((0, 7), (3, 3), (8, 1), (14, 1), (20, 4), (22, 7),
                  (20, 11), (15, 13), (7, 13), (2, 10)), fill=(25, 28, 18, 255))
    draw.polygon(((3, 7), (6, 4), (11, 3), (17, 4), (19, 7), (18, 10),
                  (13, 12), (7, 11), (4, 9)), fill=(*GOLD[4], 255))
    draw.polygon(((7, 5), (11, 4), (16, 5), (17, 7), (14, 8), (8, 8)),
                 fill=(*GOLD[5], 255))
    draw.polygon(((11, 3), (12, 4), (13, 7), (12, 10), (11, 12), (10, 8), (10, 5)),
                 fill=(28, 27, 16, 255))
    draw.line(((9, 5), (9, 7)), fill=(250, 216, 143, 255))
    eye = eye.resize((width, height), Image.Resampling.NEAREST)
    for row in range(height):
        for col in range(width):
            at = (x - width // 2 + col, y - height // 2 + row)
            if 0 <= at[0] < head.width and head.getpixel(at)[3] and eye.getpixel((col, row))[3]:
                head.putpixel(at, eye.getpixel((col, row)))


def crown_highlight(head, facing):
    x, y = LIT_CROWN[facing]
    for row, left, right in ((-2, -5, 4), (-1, -10, 6), (0, -13, 10), (1, -7, 5)):
        for col in range(x + left, x + right + 1):
            pixel = head.getpixel((col, y + row))
            if pixel[:3] in OLIVE[6:11] and pixel[3]:
                shade = OLIVE[9] if row in (-1, 0) else OLIVE[8]
                head.putpixel((col, y + row), (*shade, pixel[3]))


def round_knot(head, mask, facing):
    x, y = KNOTS[facing]
    # Replace the outer end of the knot. Retain the inner tie segment.
    left, _, right, _ = head.getchannel("A").getbbox()
    side = 1 if x > (left + right) / 2 else -1
    for row in range(y - 9, y + 10):
        for col in range(max(0, x - 9), min(head.width, x + 10)):
            dx, dy = col - x, row - y
            leftover_left_tie = facing == "left" and dx >= -5 and dy >= 4
            if (dx * side >= -3 or leftover_left_tie) and dx * dx + dy * dy > 7 * 7:
                if leftover_left_tie or mask.getpixel((col, row))[3] or max(head.getpixel((col, row))[:3]) < 53:
                    head.putpixel((col, row), (0, 0, 0, 0))
                    mask.putpixel((col, row), (0, 0, 0, 0))
            elif dx * dx + dy * dy <= 7 * 7:
                shade = 155 if dx + dy < -3 else (128 if dy < 3 else 100)
                color = tuple(min(255, round(channel * shade / 128)) for channel in (224, 145, 57))
                head.putpixel((col, row), (*color, 255))
                mask.putpixel((col, row), (shade, 0, 0, 255))


def prepare():
    OUTPUT.mkdir(parents=True, exist_ok=True)
    manifest = {}
    for facing, source, socket in POSES:
        head, mask = load_pose(source)
        anchors = shade_anchors(head, mask)
        shades, pixels = [], []
        for paint, coverage in zip(head.getdata(), mask.getdata()):
            red, green, blue, alpha = paint
            if alpha and coverage[3]:
                shade = cloth_shade(green, anchors)
                shades.append((shade, 0, 0, 255))
                # Keep the filled texture useful in an editor without the shader.
                pixels.append(tuple(min(255, round(channel * shade / 128))
                                    for channel in (224, 145, 57)) + (alpha,))
            else:
                shades.append((0, 0, 0, 0))
                pixels.append((*material_color((red, green, blue)), alpha) if alpha else (0, 0, 0, 0))
        head.putdata(pixels)
        mask.putdata(shades)
        head, mask = fit_crown(head, mask, socket, facing)
        remove_painted_rim(head, mask)
        for eye in EYES.get(facing, ()):
            clean_eye_region(head, *eye)
        for eye in EYES.get(facing, ()):
            paint_eye(head, *eye)
        for x, y in NOSTRILS.get(facing, ()):
            color = OLIVE[3] if head.getpixel((x, y))[1] > 173 else OLIVE[1]
            head.putpixel((x, y), (*color, 255))
            head.putpixel((x + 1, y), (*(CREAM[2] if color == OLIVE[3] else OLIVE[2]), 255))
        crown_highlight(head, facing)
        match_rear_crown_accent(head, facing)
        round_knot(head, mask, facing)
        if facing == "up":
            # The old tie leaves one detached pixel above the round knot.
            head.putpixel((83, 50), (0, 0, 0, 0))
            mask.putpixel((83, 50), (0, 0, 0, 0))
        remove_painted_rim(head, mask)
        head.save(OUTPUT / f"{facing}-head-fill.png")
        mask.save(OUTPUT / f"{facing}-bandana-shades.png")
        manifest[facing] = {"socket": socket, "size": head.size, "source": source}
    (OUTPUT / "poses.json").write_text(json.dumps(manifest, indent=2) + "\n")


if __name__ == "__main__":
    prepare()
