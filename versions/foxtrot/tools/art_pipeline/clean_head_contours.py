#!/usr/bin/env python3
"""Clean and register the Foxtrot head contours from the previous turnaround."""

import json
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter, ImageOps

from prepare_head_turnaround import KNOTS, OLIVE, remove_painted_rim

ROOT = Path(__file__).resolve().parents[2]
SOURCE = ROOT / "archive/art/runtime/sluice-head-turnaround-v2"
OUTPUT = ROOT / "archive/art/runtime/sluice-head-turnaround-v3"
CROWN_SIZE = (80, 62)
CROWN_ORIGINS = {"down": (14, 31), "up": (4, 0)}
CROWN_CROPS = {"down": (16, 30, 94, 95), "up": (1, 0, 86, 56)}
KNOT_RADIUS = 6
COLLAR_BRIDGES = {
    "down": ((24, 76), (85, 76), (90, 94), (87, 105), (23, 105), (19, 94)),
    "up": ((20, 46), (71, 46), (76, 56), (74, 69), (17, 69), (14, 54)),
    "up-right": ((18, 47), (74, 47), (77, 61), (71, 70), (20, 70), (13, 56)),
}


def load_pose(facing):
    return tuple(Image.open(SOURCE / f"{facing}-{layer}.png").convert("RGBA")
                 for layer in ("head-fill", "bandana-shades"))


def set_coverage(head, shades, before):
    """Fill newly smoothed edge pixels from their nearest painted neighbors."""
    after = head.getchannel("A")
    reference, tint = head.copy(), shades.copy()
    for y in range(head.height):
        for x in range(head.width):
            if not after.getpixel((x, y)):
                shades.putpixel((x, y), (0, 0, 0, 0))
            elif not before.getpixel((x, y)):
                neighbors = [
                    (dx * dx + dy * dy, x + dx, y + dy)
                    for dx in range(-3, 4) for dy in range(-3, 4)
                    if 0 <= x + dx < head.width and 0 <= y + dy < head.height
                    and before.getpixel((x + dx, y + dy))
                ]
                if neighbors:
                    _, px, py = min(neighbors)
                    head.putpixel((x, y), (*reference.getpixel((px, py))[:3], 255))
                    shades.putpixel((x, y), tint.getpixel((px, py)))


def smooth_matte(head, shades):
    before = head.getchannel("A").point(lambda a: 255 if a >= 128 else 0)
    padded = ImageOps.expand(before, border=2)
    cleaned = padded.filter(ImageFilter.MedianFilter(3))
    head.putalpha(cleaned.crop((2, 2, head.width + 2, head.height + 2)))
    set_coverage(head, shades, before)


def crown(facing, head, shades):
    """Sample the original face, with both halves registered to one template."""
    matte = Image.new("L", CROWN_SIZE)
    draw = ImageDraw.Draw(matte)
    draw.ellipse((0, 0, 79, 61), fill=255)
    left, top, right, bottom = CROWN_CROPS[facing]
    piece = Image.new("RGBA", CROWN_SIZE)
    for y in range(piece.height):
        sy = top + round(y * (bottom - top - 1) / (piece.height - 1))
        for x in range(piece.width // 2, piece.width):
            if not matte.getpixel((x, y)):
                continue
            sx = left + round(x * (right - left - 1) / (piece.width - 1))
            # The scarf can cross the original crown crop near the edge.
            for px in range(sx, (left + right) // 2 - 1, -1):
                color = head.getpixel((px, sy))
                if color[3] and not shades.getpixel((px, sy))[3]:
                    break
            else:
                color = (*OLIVE[3], 255)
            piece.putpixel((x, y), (*color[:3], 255))
            piece.putpixel((piece.width - 1 - x, y), (*color[:3], 255))
    return piece


def replace_cardinal_crown(facing, head, shades):
    before, tint = head.copy(), shades.copy()
    face = crown(facing, before, tint)
    origin = CROWN_ORIGINS[facing]
    bottom = origin[1] + face.height
    # Keep the neck and cloth beneath the template. Clear the old crown
    # while preserving the tether on the same side as the source view.
    for y in range(bottom + 3):
        for x in range(head.width):
            if before.getpixel((x, y))[3] and not tint.getpixel((x, y))[3]:
                head.putpixel((x, y), (0, 0, 0, 0))
    close_collar(facing, head, shades)
    head.alpha_composite(face, origin)
    for y in range(face.height):
        for x in range(face.width):
            if face.getpixel((x, y))[3]:
                shades.putpixel((origin[0] + x, origin[1] + y), (0, 0, 0, 0))


def paint_cloth(head, shades, at, shade, knot=False):
    fill = tuple(min(255, round(c * shade / 128)) for c in (224, 145, 57))
    head.putpixel(at, (*fill, 255))
    shades.putpixel(at, (shade, 255 if knot else 0, 0, 255))


def close_collar(facing, head, shades):
    bridge = Image.new("L", head.size)
    ImageDraw.Draw(bridge).polygon(COLLAR_BRIDGES[facing], fill=255)
    x0, y0, x1, y1 = bridge.getbbox()
    for y in range(y0, y1):
        for x in range(x0, x1):
            pixel = head.getpixel((x, y))
            old_ink = facing == "down" and y >= 95 and max(pixel[:3]) < 53
            if bridge.getpixel((x, y)) and (not pixel[3] or old_ink):
                paint_cloth(head, shades, (x, y), 108)


def replace_knot(facing, head, shades):
    x, y = KNOTS[facing]
    body_x = (head.getbbox()[0] + head.getbbox()[2]) / 2
    outward = 1 if x >= body_x else -1
    # Erase the old node and stray outline on the far side of the tie.
    for yy in range(y - 10, y + 12):
        for xx in range(max(0, x - 11), min(head.width, x + 12)):
            outside_tie = (xx - x) * outward >= -4 or (facing == "left" and xx >= x - 7 and yy >= y + 2)
            if outside_tie and (facing not in ("up-right",) or shades.getpixel((xx, yy))[3]):
                head.putpixel((xx, yy), (0, 0, 0, 0))
                shades.putpixel((xx, yy), (0, 0, 0, 0))
    # Only a short cloth tie overlaps the disk. Its exposed side stays round.
    for yy in range(y - 6, y + 9):
        for xx in range(max(0, x - 10), min(head.width, x + 11)):
            dx, dy = xx - x, yy - y
            disk = dx * dx + dy * dy <= KNOT_RADIUS * KNOT_RADIUS
            tie = -9 <= dx * outward < -3 and -1 <= dy <= 5
            if disk or tie:
                shade = 151 if disk and dx + dy < -3 else (128 if dy < 2 else 108)
                paint_cloth(head, shades, (xx, yy), shade, knot=disk)


def clean_profile_tie(head, shades):
    # The original profile has a shelf under the tie. Use a short stepped
    # curve through the shoulder so the small knot has an open silhouette.
    edge = (94, 95, 96, 97, 98, 99, 100, 100, 100, 100,
            99, 99, 98, 98, 98, 97, 97, 97, 97, 96)
    for y, right in enumerate(edge, start=55):
        for x in range(94, 108):
            if shades.getpixel((x, y))[1]:
                continue
            if x > right:
                head.putpixel((x, y), (0, 0, 0, 0))
                shades.putpixel((x, y), (0, 0, 0, 0))
            elif not head.getpixel((x, y))[3]:
                paint_cloth(head, shades, (x, y), 108)


def mark_knot_edge(facing, shades):
    center_x, center_y = KNOTS[facing]
    offsets = [(x, y) for x in range(-2, 3) for y in range(-2, 3) if x * x + y * y <= 4]
    for y in range(shades.height):
        for x in range(shades.width):
            shade, knot, _, alpha = shades.getpixel((x, y))
            if not knot:
                continue
            dx, dy = x - center_x, y - center_y
            if dx * dx + dy * dy > KNOT_RADIUS * KNOT_RADIUS:
                shades.putpixel((x, y), (shade, 0, 0, alpha))
                continue
            rim = any((dx + ox) ** 2 + (dy + oy) ** 2 > KNOT_RADIUS ** 2 for ox, oy in offsets)
            shades.putpixel((x, y), (shade, 255, 255 if rim else 0, alpha))


def mirror_pose(layers, source_socket, target_socket):
    result = []
    for layer in layers:
        reflected = Image.new("RGBA", (145, layer.height))
        reflected.paste(ImageOps.mirror(layer), (target_socket[0] + source_socket[0] - layer.width + 1,
                                                target_socket[1] - source_socket[1]))
        result.append(reflected)
    return tuple(result)


def mirror_rear_crown(source, target, source_socket, target_socket):
    head, shades = source
    face = head.copy()
    for y in range(face.height):
        for x in range(face.width):
            if y >= 57 or shades.getpixel((x, y))[3]:
                face.putpixel((x, y), (0, 0, 0, 0))
    face = ImageOps.mirror(face)
    head, shades = target
    for y in range(62):
        for x in range(head.width):
            if not shades.getpixel((x, y))[3]:
                head.putpixel((x, y), (0, 0, 0, 0))
    close_collar("up-right", head, shades)
    offset = (target_socket[0] + source_socket[0] - face.width + 1,
              target_socket[1] - source_socket[1])
    head.alpha_composite(face, offset)
    for y in range(head.height):
        for x in range(head.width):
            fx, fy = x - offset[0], y - offset[1]
            if 0 <= fx < face.width and 0 <= fy < face.height and face.getpixel((fx, fy))[3]:
                shades.putpixel((x, y), (0, 0, 0, 0))
    remove_painted_rim(head, shades)


def prepare():
    OUTPUT.mkdir(parents=True, exist_ok=True)
    manifest = json.loads((SOURCE / "poses.json").read_text())
    sprites = {}
    for facing in ("up-left", "up", "up-right", "down", "down-left", "left"):
        head, shades = load_pose(facing)
        smooth_matte(head, shades)
        replace_knot(facing, head, shades)
        if facing == "left":
            clean_profile_tie(head, shades)
        if facing in CROWN_ORIGINS:
            replace_cardinal_crown(facing, head, shades)
        remove_painted_rim(head, shades)
        sprites[facing] = head, shades
    mirror_rear_crown(sprites["up-left"], sprites["up-right"],
                      manifest["up-left"]["socket"], manifest["up-right"]["socket"])
    for facing, (_, shades) in sprites.items():
        mark_knot_edge(facing, shades)
    for facing, opposite in (("right", "left"), ("down-right", "down-left")):
        sprites[facing] = mirror_pose(sprites[opposite], manifest[opposite]["socket"], manifest[facing]["socket"])
    for facing, info in manifest.items():
        for suffix, layer in zip(("head-fill", "bandana-shades"), sprites[facing]):
            layer.save(OUTPUT / f"{facing}-{suffix}.png")
        info["size"] = sprites[facing][0].size
    (OUTPUT / "poses.json").write_text(json.dumps(manifest, indent=2) + "\n")


if __name__ == "__main__":
    prepare()
