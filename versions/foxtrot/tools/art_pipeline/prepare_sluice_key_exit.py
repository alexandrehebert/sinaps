"""Register the Sluice key, carry overlays and paired door sprites."""

import json
from pathlib import Path

from PIL import Image, ImageChops, ImageDraw, ImageFilter, ImageFont

ROOT = Path(__file__).resolve().parents[2]
SOURCE = ROOT / "art/source/sluice-key-exit-v1"
GAME_ART = ROOT / "game/sluice/art"
OUTPUT = GAME_ART / "key-exit-v1"
REVIEW = ROOT / "art/review/sluice-key-exit-v1"
DOOR_CANVAS = (176, 144)
THRESHOLD = (88, 128)
OPENING_X = (44, 132)
MOUTH_CAVITY = (36, 24, 29, 255), (62, 39, 45, 255)

# Mouth search point in the opening cel and the counterclockwise tilt of the key.
# The five rear-facing cels keep the key fully occluded by the head.
CARRY = {
    "right": ((126, 56), 149),
    "right-down-early": ((124, 59), 142),
    "down-right": ((128, 65), 133),
    "right-down-late": ((116, 67), 125),
    "down": ((54, 86), 44),
    "left-down-late": ((44, 67), 49),
    "down-left": ((28, 67), 41),
    "left-down-early": ((35, 60), 34),
    "left": ((20, 57), 27),
    "left-up-early": ((57, 78), 23),
    "right-up-early": ((120, 78), 155),
}


def load(path):
    with Image.open(path) as image:
        return image.convert("RGBA")


def hard_edges(image, cutoff=128):
    image.putalpha(image.getchannel("A").point(lambda value: 255 if value >= cutoff else 0))
    return image


def native_paint(image, width):
    height = round(image.height * width / image.width)
    return hard_edges(image.resize((width, height), Image.Resampling.LANCZOS), 165)


def ink(image):
    solid = image.getchannel("A")
    # Keep the key's narrow shaft and the door's edge highlights intact.
    outer = solid.filter(ImageFilter.MaxFilter(3))
    outlined = Image.new("RGBA", image.size, "#39231f")
    outlined.putalpha(outer)
    outlined.alpha_composite(image)
    return outlined


def at(image, size, position):
    canvas = Image.new("RGBA", size)
    canvas.alpha_composite(image, position)
    return canvas


def door_frames():
    sheet = hard_edges(load(SOURCE / "exit-door.png"))
    half = sheet.width // 2
    states = [sheet.crop((x, 0, x + half, sheet.height)) for x in (0, half)]
    bounds = ImageChops.lighter(*(state.getchannel("A") for state in states)).getbbox()
    doors = []
    for state in states:
        paint = native_paint(state.crop(bounds), 152)
        frame = ink(at(paint, DOOR_CANVAS, (12, 6)))
        doors.append(frame)
    # Share the masonry and the lip exactly between states. Blend only on the
    # inside bevel of the jambs where the shutter meets the stone.
    opening = Image.new("L", DOOR_CANVAS)
    ImageDraw.Draw(opening).polygon(
        [(41, 56), (57, 43), (119, 43), (135, 56), (135, 131), (41, 131)], fill=255,
    )
    doors[0] = Image.composite(doors[0], doors[1], opening.filter(ImageFilter.GaussianBlur(1)))
    return doors


def mouth_rows(head, x, y, radius):
    return [
        row for row in range(max(0, y - radius), min(head.height, y + radius + 1))
        if head.getpixel((x, row)) in MOUTH_CAVITY
    ]


def carry_overlay(key, head, grip, angle):
    key_paint = native_paint(key, 35)
    # The grip is at 58% of the source key's width, between the two collars.
    padded = at(key_paint, (56, 56), (28 - 20, 28 - key_paint.height // 2))
    turned = ink(padded.rotate(angle, resample=Image.Resampling.NEAREST))
    origin = (grip[0] - 28, grip[1] - 28)

    # Remove the key pixels covered by the upper lip. Retain the entire
    # silhouette wherever the key extends beyond the head.
    for x in range(turned.width):
        head_x = origin[0] + x
        if not 0 <= head_x < head.width:
            continue
        upper_lip = min(mouth_rows(head, head_x, grip[1], 9), default=grip[1])
        for y in range(max(0, upper_lip - origin[1])):
            if head.getpixel((head_x, origin[1] + y))[3] >= 128:
                turned.putpixel((x, y), (0, 0, 0, 0))

    bounds = turned.getbbox()
    return turned.crop(bounds), (origin[0] + bounds[0], origin[1] + bounds[1])


def preview(key, doors, carry):
    board = load(GAME_ART / "board.png")
    font = ImageFont.load_default(size=14)
    panel = Image.new("RGB", (520, 330), "#30231f")
    draw = ImageDraw.Draw(panel)
    draw.text((10, 7), "Foxtrot · Key and exit", fill="#ffdfa6", font=font)

    for index, (door, label) in enumerate(zip(doors, ("Locked", "Open"))):
        tile = board.crop((0, 0, 245, 158))
        tile.alpha_composite(door, (122 - THRESHOLD[0], 141 - THRESHOLD[1]))
        x = 10 + 255 * index
        panel.paste(tile, (x, 29))
        draw.text((x, 191), label, fill="#ffdfa6", font=font)

    labels = ("On the floor", "Gripped · right", "Gripped · turn", "Gripped · down")
    for index, label in enumerate(labels):
        tile = board.crop((62, 62, 183, 160))
        if index == 0:
            tile.alpha_composite(key, (60 - key.width // 2, 49 - key.height // 2))
        else:
            facing = ("right", "right-down-late", "down")[index - 1]
            head, overlay, offset = carry[facing]
            bounds = head.getbbox()
            x = 60 - (bounds[0] + bounds[2]) // 2
            y = 40 - (bounds[1] + bounds[3]) // 2
            tile.alpha_composite(ink(head), (x, y))
            tile.alpha_composite(overlay, (x + offset[0], y + offset[1]))
        x = 10 + index * 126
        panel.paste(tile, (x, 209))
        draw.text((x, 311), label, fill="#ffdfa6", font=font)

    panel.save(REVIEW / "key-and-exit-native.png", optimize=True)


def main():
    REVIEW.mkdir(parents=True, exist_ok=True)
    (OUTPUT / "carry").mkdir(parents=True, exist_ok=True)
    key = hard_edges(load(SOURCE / "key.png"))
    key = key.crop(key.getbbox())
    pickup = ink(at(native_paint(key, 38), (44, 22), (3, 4)))
    pickup.save(OUTPUT / "key-pickup.png", optimize=True)
    doors = door_frames()
    for state, image in zip(("locked", "open"), doors):
        image.save(OUTPUT / f"door-{state}.png", optimize=True)

    carry = {}
    placements = {}
    for facing, ((x, y), angle) in CARRY.items():
        head = load(GAME_ART / "heads/bite" / f"{facing}-opening.png")
        rows = mouth_rows(head, x, y, 14)
        if not rows:
            raise ValueError(f"{facing} has no mouth pixels near {(x, y)}")
        grip = (x, rows[len(rows) // 2])
        overlay, offset = carry_overlay(key, head, grip, angle)
        overlay.save(OUTPUT / "carry" / f"{facing}.png", optimize=True)
        carry[facing] = (head, overlay, offset)
        placements[facing] = {"top_left": offset, "grip": grip}

    manifest = {
        "pickup_anchor": (22, 11),
        "door": {
            "canvas": DOOR_CANVAS,
            "anchor": THRESHOLD,
            "opening_x": OPENING_X,
            "front_region": (0, THRESHOLD[1], DOOR_CANVAS[0], DOOR_CANVAS[1] - THRESHOLD[1]),
            "placement_cells": (3, 2),
        },
        "carry": placements,
    }
    (OUTPUT / "placement.json").write_text(json.dumps(manifest, indent=2) + "\n")
    preview(pickup, doors, carry)


if __name__ == "__main__":
    main()
