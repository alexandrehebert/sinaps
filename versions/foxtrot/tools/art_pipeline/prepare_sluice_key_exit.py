"""Build the current Sluice key, its carry overlays and paired exit door sprites."""

import json
from pathlib import Path

from PIL import Image, ImageChops, ImageDraw, ImageFilter, ImageFont, ImageOps
from sluice_key_exit_drawings import (
    ANCHOR, DOOR_OPENING, INNER_INK, SIZE, Cel, door_paving, door_shutter, exit_door,
    key as draw_key, key_bow_paint, key_from_above,
)

ROOT = Path(__file__).resolve().parents[2]
GAME_ART = ROOT / "game/sluice/art"
OUTPUT = GAME_ART / "key-exit-v2"
REVIEW = ROOT / "art/review/sluice-key-exit-v2"
DOOR_FLOOR_INSET = 18
# Position of the closed mouth and the clockwise blade angle in each registered cel.
CARRY = {
    "right": ((133, 64), 0),
    "right-down-early": ((128, 65), 22.5),
    "down-right": ((130, 70), 45),
    "right-down-late": ((116, 75), 67.5),
    "down": ((54, 85), 90),
    "left-down-late": ((42, 75), 112.5),
    "down-left": ((26, 71), 135),
    "left-down-early": ((29, 66), 157.5),
    "left": ((15, 65), 180),
    "left-up-early": ((50, 72), 202.5),
    "up-left": ((24, 30), 225),
    "left-up-late": ((73, 62), 247.5),
    "up": ((44, 19), 270),
    "right-up-late": ((109, 65), 292.5),
    "up-right": ((62, 30), 315),
    "right-up-early": ((131, 73), 337.5),
}


def load(path):
    with Image.open(path) as image:
        return image.convert("RGBA")


def ink(image):
    solid = image.getchannel("A")
    inner = solid.filter(ImageFilter.MaxFilter(3))
    outlined = Image.new("RGBA", image.size, INNER_INK)
    outlined.putalpha(inner)
    outlined.alpha_composite(image)
    return outlined


def at(image, size, position):
    canvas = Image.new("RGBA", size)
    canvas.alpha_composite(image, position)
    return canvas


def outlined_key_bows():
    frames = [key_without_shadow(paint) for paint in key_bow_paint()]
    width, height = frames[0].size
    sheet = Image.new("RGBA", (width, height * len(frames)))
    for index, frame in enumerate(frames):
        sheet.paste(frame, (0, index * height))
    return sheet


def key_without_shadow(paint):
    cel = Cel(paint.size)
    cel.paint.alpha_composite(paint)
    return cel.finish()


def open_door_cover(door):
    # The jambs and lintel occlude the snake. The dark opening and the
    # center of the sill let its fading paint show through.
    cover = door.getchannel("A")
    draw = ImageDraw.Draw(cover)
    for x in range(door.width):
        top = next((y for y in range(ANCHOR[1]) if cover.getpixel((x, y)) >= 128), None)
        if top is not None and top > 0:
            # The opening continues into the wall. Prevent the stretched
            # crown from reappearing above the stone as Charlie jumps in.
            draw.line((x, 0, x, top - 1), fill=255)
    draw.polygon([(x + ANCHOR[0], y + ANCHOR[1]) for x, y in DOOR_OPENING], fill=0)
    mask = Image.new("RGBA", door.size)
    mask.putalpha(cover)
    return mask


def door_frames():
    arch = Cel()
    exit_door(arch)
    opened = arch.finish()
    x, y = ANCHOR
    opened.paste((0, 0, 0, 0), (x - 31, y - 4, x + 31, SIZE[1]))
    shutter = Cel()
    door_shutter(shutter)
    aperture = Image.new("L", SIZE)
    ImageDraw.Draw(aperture).polygon([(x + ANCHOR[0], y + ANCHOR[1]) for x, y in DOOR_OPENING], fill=255)
    positions = [(0, 0), (-2, 0), (2, -1), (-1, 0), (0, 0)]
    positions.extend((0, -lift) for lift in (2, 6, 13, 21, 29, 38, 47, 55, 61, 65, 67))
    columns = 8
    sheet = Image.new("RGBA", (SIZE[0] * columns, SIZE[1] * 2))
    frames = []
    for index, position in enumerate(positions):
        panel = at(shutter.paint, SIZE, position)
        panel.putalpha(ImageChops.multiply(panel.getchannel("A"), aperture))
        frame = Image.alpha_composite(opened, panel)
        sheet.paste(frame, (index % columns * SIZE[0], index // columns * SIZE[1]))
        frames.append(frame)
    return frames[0], opened, sheet


def carry_overlay(key, head, grip, angle, rear_facing):
    center = 48
    size = (2 * center, 2 * center)
    x, y = ANCHOR
    # The frontal bite closes across the neck. From behind, the bow sits
    # farther under the muzzle, with its rear edge registered to the grip.
    hold_x = x - 16 if rear_facing else x - 1
    padded = at(key, size, (center - hold_x, center - (y - 2)))
    if 90 < angle < 270:
        # Roll the blade before turning left so its teeth still face the floor.
        padded = ImageOps.flip(padded)
    pivot_offset = 0.5 if angle == 90 else -0.5
    pivot = (center + pivot_offset, center + pivot_offset)
    options = {"resample": Image.Resampling.NEAREST, "center": pivot}
    origin = (grip[0] - center, grip[1] - center)
    head_alpha = head.getchannel("A").crop((*origin, origin[0] + size[0], origin[1] + size[1]))

    if rear_facing:
        overlay = padded.rotate(-angle, **options)
        overlay.putalpha(ImageChops.subtract(overlay.getchannel("A"), head_alpha))
        return overlay, origin

    # Trim the finished outline at the mouth as a single edge. A cut before
    # adding ink would leave an outlined end cap between the blade and the jaw.
    padded.paste((0, 0, 0, 0), (0, 0, center, size[1]))
    lip_overlap = padded.copy()
    # Taper only over the muzzle. In diagonal poses the shaft clears the
    # silhouette sooner on one side, where its full outline must still show.
    for depth, radius in enumerate((2, 3, 5)):
        x = center + depth
        lip_overlap.paste((0, 0, 0, 0), (x, 0, x + 1, center - radius))
        lip_overlap.paste((0, 0, 0, 0), (x, center + radius, x + 1, size[1]))
    blade = Image.composite(lip_overlap.rotate(-angle, **options),
                            padded.rotate(-angle, **options), head_alpha)
    contact = Image.new("RGBA", size)
    ImageDraw.Draw(contact).line((center - 1, center - 1, center - 1, center + 1), fill="#614c39")
    contact = contact.rotate(-angle, **options)
    contact.putalpha(ImageChops.multiply(contact.getchannel("A"), head_alpha))
    contact.alpha_composite(blade)
    return contact, origin


def preview(key, doors, paving, carry):
    board = load(GAME_ART / "board.png")
    font = ImageFont.load_default(size=14)
    panel = Image.new("RGB", (520, 218 + 4 * 122), "#30231f")
    draw = ImageDraw.Draw(panel)
    draw.text((10, 7), "Foxtrot · Key and exit", fill="#ffdfa6", font=font)

    for index, (door, label) in enumerate(zip(doors, ("Locked", "Open"))):
        tile = board.crop((0, 0, 245, 158))
        tile.alpha_composite(paving, (122 - 93, 94 - 31))
        tile.alpha_composite(door, (122 - ANCHOR[0], 94 + DOOR_FLOOR_INSET - ANCHOR[1]))
        x = 10 + 255 * index
        panel.paste(tile, (x, 29))
        draw.text((x, 191), label, fill="#ffdfa6", font=font)

    key = key.crop(key.getbbox())
    panel.paste(key, (466, 1), key)
    for index, (facing, (head, overlay, offset)) in enumerate(carry.items()):
        tile = board.crop((62, 62, 183, 161))
        head = ink(head)
        left, top, right, bottom = head.getbbox()
        x = (tile.width - min(left, offset[0]) - max(right, offset[0] + overlay.width)) // 2
        y = (tile.height - min(top, offset[1]) - max(bottom, offset[1] + overlay.height)) // 2
        tile.alpha_composite(head, (x, y))
        tile.alpha_composite(overlay, (x + offset[0], y + offset[1]))
        column = 10 + index % 4 * 126
        row = 214 + index // 4 * 122
        panel.paste(tile, (column, row))
        draw.text((column, row + 102), facing.replace("-", " "), fill="#ffdfa6", font=font)

    panel.save(REVIEW / "key-and-exit-native.png", optimize=True)


def main():
    REVIEW.mkdir(parents=True, exist_ok=True)
    (OUTPUT / "carry").mkdir(parents=True, exist_ok=True)
    key = Cel()
    draw_key(key)
    pickup = key.finish()
    pickup.save(OUTPUT / "key-pickup.png", optimize=True)
    outlined_key_bows().save(OUTPUT / "key-in-lock.png", optimize=True)
    locked, opened, opening = door_frames()
    locked.save(OUTPUT / "door-locked.png", optimize=True)
    opened.save(OUTPUT / "door-open.png", optimize=True)
    opening.save(OUTPUT / "door-opening.png", optimize=True)
    open_door_cover(opened).save(OUTPUT / "door-open-cover.png", optimize=True)
    paving = door_paving()
    paving.save(OUTPUT / "door-paving.png", optimize=True)

    held_key = key_without_shadow(key.paint)
    held_key_from_above = key_without_shadow(key_from_above(key.paint))
    carry = {}
    placements = {}
    for facing, (grip, angle) in CARRY.items():
        head = load(GAME_ART / "heads/bite" / f"{facing}-close.png")
        rear_facing = 225 <= angle <= 315
        blade = held_key_from_above if facing in ("up", "down") else held_key
        overlay, origin = carry_overlay(blade, head, grip, angle, rear_facing)
        bounds = overlay.getbbox()
        overlay = overlay.crop(bounds)
        offset = (origin[0] + bounds[0], origin[1] + bounds[1])
        overlay.save(OUTPUT / "carry" / f"{facing}.png", optimize=True)
        carry[facing] = (head, overlay, offset)
        placements[facing] = {"top_left": offset, "grip": grip}

    manifest = {
        "pickup_anchor": ANCHOR,
        "door": {"canvas": SIZE, "anchor": ANCHOR, "floor_inset": DOOR_FLOOR_INSET},
        "carry": placements,
    }
    (OUTPUT / "placement.json").write_text(json.dumps(manifest, indent=2) + "\n")
    # Static resource references keep all sixteen overlays in the player pack.
    lines = [
        "extends RefCounted",
        "## Generated by tools/art_pipeline/prepare_sluice_key_exit.py.",
        "",
        f'const CARRY := "res://game/sluice/art/{OUTPUT.name}/carry/"',
        "const FRAMES := {",
    ]
    for facing, placement in placements.items():
        x, y = placement["top_left"]
        lines.append(f'\t"{facing}": [preload(CARRY + "{facing}.png"), Vector2({x}, {y})],')
    lines.append("}")
    (ROOT / "game/sluice/play/sluice_key_art.gd").write_text("\n".join(lines) + "\n")
    preview(pickup, (locked, opened), paving, carry)


if __name__ == "__main__":
    main()
