#!/usr/bin/env python3
"""Fit the generated heads to the current Foxtrot neck sockets."""

import argparse
import json
import shutil
from pathlib import Path

from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parents[2]
REVIEW = ROOT / "art/review/sluice-current-heads-v1"
OUTPUT = ROOT / "archive/art/runtime/sluice-current-heads-v1"
OLIVE = ((45, 54, 40), (57, 67, 50), (69, 79, 53), (81, 91, 62),
         (94, 104, 68), (106, 114, 75), (114, 122, 79), (125, 133, 85),
         (140, 149, 98), (155, 164, 109), (171, 179, 120))
INK = (19, 21, 16)

# Atlas order. Origin in the generated cell, corresponding native landmark,
# uniform scale, and the generated rows containing the main wrap or knot.
# Forward views register the visible iris. Rear views register the nape.
POSES = {
    "up": ((221, 234), (44, 51), 0.32, 231, (306, 209, 375, 298)),
    "up-right": ((205, 245), (34, 58), 0.32, 219, (265, 220, 335, 310)),
    "right": ((271, 168), (105, 47), 0.33, 231, (218, 250, 300, 331)),
    "down-right": ((215, 171), (105, 52), 0.305, 221, (94, 235, 169, 313)),
    "down": ((226, 174), (54, 66), 0.34, 254, (70, 201, 139, 267)),
    "down-left": ((207, 166), (43, 52), 0.325, 231, (65, 109, 109, 195)),
    "left": ((179, 167), (39, 49), 0.33, 230, (292, 94, 351, 171)),
    "up-left": ((238, 251), (52, 58), 0.31, 232, (303, 132, 380, 226)),
}


# The jaw stays in the original registered cels. The seam masks cover the
# wrap edge, the new tie, and the former tie position.
KNOT_RETOUCH = {
    "right": ((87, 194, 137, 279), (
        (37, 59), (53, 59), (61, 64), (70, 69), (83, 74), (106, 75),
        (111, 82), (111, 119), (37, 119))),
    "down-right": ((69, 199, 135, 280), (
        (53, 60), (70, 60), (78, 67), (89, 71), (104, 76), (126, 81),
        (122, 91), (97, 96), (82, 100), (53, 100))),
}
KNOT_REVIEW = ROOT / "art/review/sluice-current-knots-v1"
KNOT_OUTPUT = ROOT / "archive/art/runtime/sluice-current-heads-v2"


def fit_cell(sheet, index, size, origin, landmark, scale):
    col, row = index % 4, index // 4
    cell = sheet.crop((col * sheet.width // 4, row * sheet.height // 2,
                       (col + 1) * sheet.width // 4, (row + 1) * sheet.height // 2))
    shift_x, shift_y = (start - end / scale for start, end in zip(origin, landmark))
    return cell.transform(size, Image.Transform.AFFINE,
                          (1 / scale, 0, shift_x, 0, 1 / scale, shift_y),
                          Image.Resampling.NEAREST)


def cloth_components(head, origin, landmark, scale, wrap_row, tie):
    warm_pixels = set()
    for y in range(head.height):
        for x in range(head.width):
            r, g, b, alpha = head.getpixel((x, y))
            # Require enough ochre saturation to keep the cream jaw out of
            # the dye mask, including the darker pixels at the muzzle rim.
            if alpha >= 172 and r >= 75 and r - g >= 19 and b < 0.70 * g:
                warm_pixels.add((x, y))
    groups = []
    while warm_pixels:
        first = warm_pixels.pop()
        pending = [first]
        component = {first}
        while pending:
            x, y = pending.pop()
            neighbors = warm_pixels.intersection((x + dx, y + dy)
                                                for dx in (-1, 0, 1) for dy in (-1, 0, 1))
            warm_pixels.difference_update(neighbors)
            component.update(neighbors)
            pending.extend(neighbors)
        groups.append(component)

    left, top, right, bottom = tie
    cloth = max(groups, key=len).copy()
    for group in groups:
        mean_x = sum(x + 0.5 for x, _ in group) / len(group)
        mean_y = sum(y + 0.5 for _, y in group) / len(group)
        sx = origin[0] + (mean_x - landmark[0]) / scale
        sy = origin[1] + (mean_y - landmark[1]) / scale
        if sy >= wrap_row or (left <= sx < right and top <= sy < bottom):
            cloth.update(group)
    return cloth


def separate_paint(head, cloth):
    shades = Image.new("RGBA", head.size)
    for y in range(head.height):
        for x in range(head.width):
            r, g, b, alpha = head.getpixel((x, y))
            if alpha < 172:
                head.putpixel((x, y), (0, 0, 0, 0))
                continue
            if (x, y) in cloth:
                level = min(146, max(63, round(g * 128 / 153)))
                shades.putpixel((x, y), (level, 0, 0, 255))
            elif max(r, g, b) <= 46:
                r, g, b = INK
            elif r <= g + 11 and g >= b + 9:
                r, g, b = min(OLIVE, key=lambda color: abs(color[1] - g))
            head.putpixel((x, y), (r, g, b, 255))
    return shades


def seat_collar(head, shades, cap):
    """Continue the generated fabric into the measured body end where it intersects."""
    footprint = set(map(tuple, cap))
    missing = sorted(point for point in footprint if not head.getpixel(point)[3])
    if not missing:
        return 0
    paint = head.copy()
    tint = shades.copy()
    candidates = [(x, y) for y in range(head.height) for x in range(head.width)
                  if tint.getpixel((x, y))[3]]
    bridge = Image.new("L", head.size)
    draw = ImageDraw.Draw(bridge)
    for x, y in missing:
        nearest = min(candidates, key=lambda point: (point[0] - x) ** 2 + (point[1] - y) ** 2)
        draw.line(((x, y), nearest), fill=255)
    for y in range(head.height):
        for x in range(head.width):
            at = x, y
            if bridge.getpixel(at) and not paint.getpixel(at)[3]:
                nearest = min(candidates, key=lambda point: (point[0] - x) ** 2 + (point[1] - y) ** 2)
                head.putpixel(at, paint.getpixel(nearest))
                shades.putpixel(at, tint.getpixel(nearest))
    return len(missing)


def main():
    guide = json.loads((REVIEW / "registration.json").read_text())
    grid = Image.open(REVIEW / "generated-head-grid.png").convert("RGBA")
    revision = Image.open(REVIEW / "revised-head-grid.png").convert("RGBA")
    OUTPUT.mkdir(parents=True, exist_ok=True)
    for index, (facing, (origin, landmark, scale, wrap_row, tie)) in enumerate(POSES.items()):
        spec = guide[facing]
        head = fit_cell(revision if facing == "down-left" else grid, index,
                        tuple(spec["size"]), origin, landmark, scale)
        shades = separate_paint(head, cloth_components(head, origin, landmark, scale, wrap_row, tie))
        missing = seat_collar(head, shades, spec["neck_cap"])
        print(f"{facing} {head.getbbox()} · {missing} covered collar texels")
        head.save(OUTPUT / f"{facing}-head-fill.png")
        shades.save(OUTPUT / f"{facing}-bandana-shades.png")


def retouch_knots():
    guide = json.loads((REVIEW / "registration.json").read_text())
    sheet = Image.open(KNOT_REVIEW / "knot-retouch-atlas.png").convert("RGBA")
    KNOT_OUTPUT.mkdir(parents=True, exist_ok=True)
    for index, (facing, (origin, landmark, scale, wrap_row, _)) in enumerate(POSES.items()):
        fill_path = OUTPUT / f"{facing}-head-fill.png"
        mask_path = OUTPUT / f"{facing}-bandana-shades.png"
        fill_target = KNOT_OUTPUT / fill_path.name
        mask_target = KNOT_OUTPUT / mask_path.name
        if facing not in KNOT_RETOUCH:
            shutil.copyfile(fill_path, fill_target)
            shutil.copyfile(mask_path, mask_target)
            continue
        tie, polygon = KNOT_RETOUCH[facing]
        spec = guide[facing]
        size = tuple(spec["size"])
        current = Image.open(fill_path).convert("RGBA")
        current_mask = Image.open(mask_path).convert("RGBA")
        retouched = fit_cell(sheet, index, size, origin, landmark, scale)
        new_mask = separate_paint(
            retouched, cloth_components(retouched, origin, landmark, scale, wrap_row, tie))

        edit = Image.new("L", size)
        ImageDraw.Draw(edit).polygon(polygon, fill=255)
        # Use the new cloth and its dark edge. Keep cream, olive and the
        # facial ink above the tie, even where the mask reaches the jaw.
        for x in range(size[0]):
            if facing == "right":
                jaw = round(59 + min(15, max(0, x - 56) * 0.42))
            else:
                jaw = round(59 + min(22, max(0, x - 70) * 0.44))
            for y in range(jaw):
                if current.getpixel((x, y))[3] and not current_mask.getpixel((x, y))[3]:
                    edit.putpixel((x, y), 0)
        current.paste(retouched, (0, 0), edit)
        current_mask.paste(new_mask, (0, 0), edit)
        seat_collar(current, current_mask, spec["neck_cap"])
        current.save(fill_target)
        current_mask.save(mask_target)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--retouch-knots", action="store_true")
    (retouch_knots if parser.parse_args().retouch_knots else main)()
