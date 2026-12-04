"""Paint registered opening, bite and chew cels from Foxtrot's head layers."""

import argparse
from pathlib import Path

from PIL import Image

from retouch_sluice_muzzle import BITE_NOSTRILS, accent_nostrils


ROOT = Path(__file__).resolve().parents[2]
HEADS = ROOT / "game/sluice/art/heads"

SOURCE = ROOT / "art/source/sluice-bite-v2"

# The same painted jaw and brows are registered by the near iris (or the
# midpoint between eyes for the front cel) on each existing head canvas.
# Negative horizontal scale mirrors the expression to a left-facing pose.
VISIBLE = {
    "right-down-early": ("diagonal", (108, 50), (0.085, 0.074)),
    "left-down-early": ("diagonal", (51, 50), (-0.085, 0.074)),
    "down-right": ("diagonal", (106, 52), (0.090, 0.083)),
    "down-left": ("diagonal", (44, 53), (-0.090, 0.083)),
    "right-down-late": ("diagonal", (89, 57), (0.101, 0.085)),
    "left-down-late": ("diagonal", (70, 57), (-0.101, 0.085)),
    "down": ("front", (54, 66), (0.169, 0.148)),
}
DONOR_ANCHORS = {
    "diagonal": (817, 502),
    "front": (1808, 327),
}
# Only the near cheek is visible as the head turns away. The lower lip
# starts at these native hinge and tip pixels in the separated skin layer.
AWAY_CHEEKS = {
    "right-up-early": ((109, 85), (132, 70)),
    "left-up-early": ((73, 88), (48, 71)),
}
# Native mouth corners inside the cream muzzle, with the bow passing
# below the painted nostrils.
OPENING_LIPS = {
    "right": ((84, 62), (136, 59), 4),
    "left": ((63, 63), (9, 63), 4),
    "right-down-early": ((87, 60), (135, 63), 5),
    "left-down-early": ((73, 60), (24, 64), 5),
    "down-right": ((89, 65), (135, 72), 4),
    "down-left": ((57, 64), (15, 75), 4),
    "right-down-late": ((72, 68), (127, 74), 7),
    "left-down-late": ((88, 68), (33, 74), 7),
    "down": ((32, 85), (76, 85), 7),
    "right-up-early": ((112, 86), (130, 73), 0),
    "left-up-early": ((70, 88), (50, 74), 0),
}
# The camera sees the rear of the skull in these drawings. Let the forward
# crown flex, with the hidden mouth and the neck socket under that projection.
REAR = {
    "up": (44, 29, 5),
    "up-right": (45, 30, 4),
    "up-left": (39, 30, 4),
    "right-up-late": (94, 29, 4),
    "left-up-late": (86, 29, 4),
}
# Cheek center, falloff radii, and movement in native sprite pixels.
# The rear views show the cheek along the side of the head.
CHEW_CHEEKS = {
    "right": ((89, 71), (20, 18), (-3, 7)),
    "left": ((59, 71), (20, 18), (3, 7)),
    "right-down-early": ((89, 72), (20, 18), (-3, 7)),
    "left-down-early": ((71, 72), (20, 18), (3, 7)),
    "down-right": ((91, 73), (21, 17), (-4, 7)),
    "down-left": ((63, 73), (21, 17), (4, 7)),
    "right-down-late": ((82, 78), (23, 18), (-4, 7)),
    "left-down-late": ((78, 78), (23, 18), (4, 7)),
    "down": ((32, 87), (19, 17), (-5, 6)),
    "right-up-early": ((109, 88), (18, 15), (4, 6)),
    "left-up-early": ((74, 90), (18, 15), (-4, 6)),
    "up": ((21, 49), (17, 14), (-6, 1)),
    "up-right": ((68, 51), (17, 14), (6, 1)),
    "up-left": ((18, 48), (17, 14), (-6, 1)),
    "right-up-late": ((118, 82), (17, 17), (6, 2)),
    "left-up-late": ((61, 84), (17, 17), (-6, 2)),
}
EYES = {
    "right": ((100, 43, 15, 9),),
    "left": ((33, 46, 15, 9),),
    "right-down-early": ((100, 46, 16, 9), (135, 45, 2, 5)),
    "left-down-early": ((23, 45, 2, 5), (44, 46, 16, 9)),
    "down-right": ((99, 48, 14, 9), (136, 46, 9, 9)),
    "down-left": ((8, 46, 10, 11), (37, 49, 15, 9)),
    "right-down-late": ((82, 53, 15, 9), (120, 52, 10, 8)),
    "left-down-late": ((30, 52, 10, 8), (63, 53, 15, 9)),
    "down": ((27, 62, 15, 9), (66, 62, 16, 9)),
    "right-up-early": ((119, 57, 9, 9),),
    "left-up-early": ((53, 58, 8, 9),),
}
LID = (92, 101, 64, 255)
LID_EDGE = (49, 56, 39, 255)
MOUTH_EDGE = (36, 24, 29, 255)
MOUTH_INTERIOR = (62, 39, 45, 255)
TOOTH = (213, 193, 160, 255)


def narrow_eyes(image, eyes, side, amount, slope=0.65):
    for index, (x, y, width, height) in enumerate(eyes):
        toward_muzzle = side if side else (1 if index == 0 else -1)
        for column in range(x, x + width):
            fraction = (column - x) / max(1, width - 1)
            slant = slope * (fraction - 0.5) * toward_muzzle
            lid_end = y + round(height * (amount + slant))
            for row in range(y - 1, lid_end + 1):
                if image.getpixel((column, row))[3] < 128:
                    continue
                shade = LID_EDGE if row == lid_end else LID
                image.putpixel((column, row), shade)


def register_expression(idle, source, donor, native_anchor, scale):
    donor_x, donor_y = DONOR_ANCHORS[donor]
    anchor_x, anchor_y = native_anchor
    sx, sy = scale
    image = source.transform(idle.size, Image.Transform.AFFINE, (
        1 / sx, 0, donor_x - anchor_x / sx,
        0, 1 / sy, donor_y - anchor_y / sy,
    ), Image.Resampling.NEAREST)
    side = 1 if sx > 0 else -1
    for y in range(image.height):
        crown = min(1.0, max(0.0, (y - anchor_y + 19) / 11))
        for x in range(image.width):
            cheek = 1.0
            if donor != "front":
                cheek = min(1.0, max(0.0, ((x - anchor_x) * side + 29) / 15))
            weight = crown * cheek
            before = idle.getpixel((x, y))
            after = image.getpixel((x, y))
            # Keep the original crown and neck at the feathered edge. The
            # open silhouette itself retains the donor's transparent gape.
            if before[3] < 128 or after[3] < 128:
                color = before if weight < 0.75 or y <= anchor_y + 2 else after
            else:
                color = tuple(round(a + (b - a) * weight) for a, b in zip(before, after))
            image.putpixel((x, y), color)
    return image


def lip_bottom(image, x, seam):
    return next((y for y in range(seam, image.height)
                 if image.getpixel((x, y))[3] < 128), image.height) - 1


def open_cheek(idle, hinge, tip, bow=0, depth=5, teeth=(0.76,), *, symmetric=False):
    image = idle.copy()
    x0, y0 = hinge
    x1, y1 = tip
    side = 1 if x1 > x0 else -1
    width = abs(x1 - x0)
    tooth_offsets = {round(width * fraction) for fraction in teeth}
    rise, fall = (0.48, 0.48) if symmetric else (0.63, 0.28)
    for offset in range(1, width):
        x = x0 + side * offset
        progress = offset / width
        seam = round(y0 + (y1 - y0) * progress + 4 * bow * progress * (1.0 - progress))
        gape = round(depth * min(offset / (width * rise), (width - offset) / (width * fall), 1.0))
        bottom = original_bottom = lip_bottom(idle, x, seam)
        if symmetric:
            # Both sides of the frontal gape need the same amount of lower lip.
            bottom = min(bottom, lip_bottom(idle, x1 - side * offset, seam))
        if gape == 0 or bottom - seam < 2:
            continue
        # Lower the painted lip and reveal the mouth along the curved seam.
        for y in range(bottom, seam - 1, -1):
            image.putpixel((x, y + gape), idle.getpixel((x, y)))
        for y in range(bottom + gape + 1, original_bottom + 1):
            image.putpixel((x, y), (0, 0, 0, 0))
        for y in range(seam, seam + gape):
            color = MOUTH_EDGE if y == seam or y == seam + gape - 1 else MOUTH_INTERIOR
            image.putpixel((x, y), color)
        if offset in tooth_offsets and gape >= 4:
            image.putpixel((x, seam + 1), TOOTH)
            if gape >= 6:
                image.putpixel((x, seam), TOOTH)
    return image


def flex_crown(idle, center, width, pixels):
    image = idle.copy()
    for x in range(center - width, center + width + 1):
        top = next((y for y in range(idle.height) if idle.getpixel((x, y))[3] >= 128), None)
        if top is None:
            continue
        span = max(1, min(22, idle.height - top - 1))
        taper = 1.0 - ((x - center) / width) ** 2
        offset = round(pixels * taper)
        for y in range(top, top + span):
            shift = round(offset * (1.0 - (y - top) / span))
            image.putpixel((x, y), idle.getpixel((x, y - shift)) if y >= shift else (0, 0, 0, 0))
    return image


def left_profile(idle):
    # The approved right profile was painted as a separate head layer.
    # Mirror its action at the left eye, then retain the left crown and neck.
    right = Image.open(HEADS / "bite/right-open.png").convert("RGBA")
    left = right.transform(idle.size, Image.Transform.AFFINE, (-1, 0, 147, 0, 1, -2),
                           Image.Resampling.NEAREST)
    for y in range(left.height):
        crown = min(1.0, max(0.0, (y - 31) / 11))
        for x in range(left.width):
            weight = crown * min(1.0, max(0.0, (70 - x) / 10))
            if weight == 1.0:
                continue
            before = idle.getpixel((x, y))
            after = left.getpixel((x, y))
            if before[3] < 128 or after[3] < 128:
                color = before
            else:
                color = tuple(round(a + (b - a) * weight) for a, b in zip(before, after))
            left.putpixel((x, y), color)
    return left


def paint_opening_cels(output):
    for facing, (hinge, tip, bow) in OPENING_LIPS.items():
        idle = Image.open(HEADS / f"{facing}-skin.png").convert("RGBA")
        front = facing == "down"
        depth = 4 if facing in AWAY_CHEEKS else 8
        teeth = (0.30, 0.70) if front else (0.76,)
        opening = open_cheek(idle, hinge, tip, bow, depth, teeth, symmetric=front)
        side = 0 if front else (1 if tip[0] > hinge[0] else -1)
        narrow_eyes(opening, EYES[facing], side, 0.31, slope=0.56)
        opening.save(output / f"{facing}-opening.png")
    for facing, (center, width, _) in REAR.items():
        idle = Image.open(HEADS / f"{facing}-skin.png").convert("RGBA")
        flex_crown(idle, center, width, 1).save(output / f"{facing}-opening.png")


def bulge_cheek(closed, center, radii, offset, amount):
    image = closed.copy()
    cx, cy = center
    rx, ry = radii
    dx, dy = offset
    for y in range(max(0, cy - ry), min(closed.height, cy + ry + 1)):
        for x in range(max(0, cx - rx), min(closed.width, cx + rx + 1)):
            # Warp the original cream and outline together to keep the lips sealed.
            weight = 1 - ((x - cx) / rx) ** 2 - ((y - cy) / ry) ** 2
            if weight > 0:
                source_x = x - round(dx * weight * amount)
                source_y = y - round(dy * weight * amount)
                image.putpixel((x, y), closed.getpixel((source_x, source_y)))
    return image


def paint_chew_cels(output, closed_cels):
    for facing, (center, radii, offset) in CHEW_CHEEKS.items():
        directory = HEADS / "bite" if facing == "right" else closed_cels
        closed = Image.open(directory / f"{facing}-close.png").convert("RGBA")
        bulge_cheek(closed, center, radii, offset, 1.0).save(output / f"{facing}-chew.png")
        bulge_cheek(closed, center, radii, offset, 0.45).save(output / f"{facing}-chew-relaxed.png")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", type=Path, default=HEADS / "bite")
    mode = parser.add_mutually_exclusive_group()
    mode.add_argument("--opening-only", action="store_true")
    mode.add_argument("--chew-only", action="store_true")
    args = parser.parse_args()
    args.output.mkdir(parents=True, exist_ok=True)
    if args.chew_only:
        paint_chew_cels(args.output, HEADS / "bite")
        return
    paint_opening_cels(args.output)
    if args.opening_only:
        return
    idle = Image.open(HEADS / "left-skin.png").convert("RGBA")
    left_profile(idle).save(args.output / "left-open.png")
    closed = idle.copy()
    narrow_eyes(closed, EYES["left"], -1, 0.32)
    closed.save(args.output / "left-close.png")
    donors = {
        "diagonal": Image.open(SOURCE / "bite-down-right.png").convert("RGBA"),
        "front": Image.open(SOURCE / "bite-turnaround.png").convert("RGBA"),
    }
    for facing, (donor, anchor, scale) in VISIBLE.items():
        idle = Image.open(HEADS / f"{facing}-skin.png").convert("RGBA")
        opened = register_expression(idle, donors[donor], donor, anchor, scale)
        accent_nostrils(opened, BITE_NOSTRILS[facing])
        closed = idle.copy()
        side = 0 if donor == "front" else (1 if scale[0] > 0 else -1)
        narrow_eyes(closed, EYES[facing], side, 0.32)
        opened.save(args.output / f"{facing}-open.png")
        closed.save(args.output / f"{facing}-close.png")
    for facing, (hinge, tip) in AWAY_CHEEKS.items():
        idle = Image.open(HEADS / f"{facing}-skin.png").convert("RGBA")
        side = 1 if tip[0] > hinge[0] else -1
        opened = open_cheek(idle, hinge, tip)
        closed = idle.copy()
        narrow_eyes(opened, EYES[facing], side, 0.46)
        narrow_eyes(closed, EYES[facing], side, 0.22)
        opened.save(args.output / f"{facing}-open.png")
        closed.save(args.output / f"{facing}-close.png")
    for facing, (center, width, pixels) in REAR.items():
        idle = Image.open(HEADS / f"{facing}-skin.png").convert("RGBA")
        flex_crown(idle, center, width, pixels).save(args.output / f"{facing}-open.png")
        flex_crown(idle, center, width, 2).save(args.output / f"{facing}-close.png")
    paint_chew_cels(args.output, args.output)


if __name__ == "__main__":
    main()
