#!/usr/bin/env python3
"""Register painted cel art onto each captured full-length turn composition."""

import argparse
import json
from pathlib import Path

from PIL import Image, ImageChops, ImageDraw, ImageFont


PROJECT = Path(__file__).resolve().parents[2]
RUNTIME = PROJECT / "archive/art/runtime"
STUDIES = PROJECT / "art/source/sluice-b-full-snake-turns-v21"
DIRECTIONS = ("east", "south", "west", "north")
WIDTH, HEIGHT = 528, 528
# Each mask follows the cloth edge where the source's long body meets the neck.
REAR_STUDIES = {
    -22.5: ("east-north", (982, 101, 1208, 307), (1020, 242), 0.41,
            [(1009, 227), (1018, 242), (1025, 258), (1036, 276), (1069, 307)]),
    -45: ("east-north", (998, 401, 1190, 630), (1075, 574), 0.47,
          [(1020, 533), (1034, 551), (1044, 574), (1054, 595), (1087, 630)]),
    -67.5: ("east-north", (1016, 724, 1163, 954), (1089, 908), 0.50,
            [(1035, 877), (1047, 887), (1063, 916), (1104, 954)]),
    -90: ("north", (438, 44, 585, 191), (512, 172), 0.52, None),
    -112.5: ("west-north", (229, 713, 396, 957), (313, 904), 0.49,
             [(384, 868), (366, 894), (353, 916), (317, 957)]),
    -135: ("west-north", (213, 407, 424, 640), (350, 582), 0.43,
           [(413, 529), (399, 551), (384, 579), (366, 607), (337, 640)]),
    -157.5: ("west-north", (195, 110, 441, 326), (401, 255), 0.38,
             [(426, 210), (413, 233), (406, 258), (394, 279), (350, 326)]),
}
# Use the same paint as the active Godot scene for the front and profiles.
FRONT_STUDIES = {
    0: ("east", 0), 22.5: ("east", 3), 45: ("east", 5),
    67.5: ("east", 8), 90: ("east", 11),
    112.5: ("west", 3), 135: ("west", 6), 157.5: ("west", 8),
    180: ("west", 11),
}


def load_head_art():
    atlas = {
        side: Image.open(RUNTIME / f"sluice-b-factory-{side}-painted-edge-v20.png").convert("RGBA")
        for side in ("east", "west")
    }
    heads = {
        angle: (atlas[side].crop((index * 144, 0, (index + 1) * 144, 152)), (54, 83))
        for angle, (side, index) in FRONT_STUDIES.items()
    }
    for angle, (source, crop, socket, scale, edge) in REAR_STUDIES.items():
        image = Image.open(STUDIES / f"{source}-study.png").convert("RGBA").crop(crop)
        mask = image.getchannel("A").point(lambda alpha: 255 if alpha >= 160 else 0)
        if edge:
            fence = Image.new("L", image.size)
            fence_x = crop[0] if angle > -90 else crop[2]
            points = [(fence_x, edge[0][1]), *edge, (fence_x, crop[3])]
            ImageDraw.Draw(fence).polygon([(x - crop[0], y - crop[1]) for x, y in points], fill=255)
            mask = ImageChops.subtract(mask, fence)
        else:
            # The body begins between the rear scarf corners.
            ImageDraw.Draw(mask).polygon([(57, 147), (63, 126), (84, 125), (92, 147)], fill=0)
        image.putalpha(mask)
        image = image.resize(tuple(round(side * scale) for side in image.size), Image.Resampling.NEAREST)
        heads[angle] = (image, tuple(round((point - start) * scale) for point, start in zip(socket, crop)))
    return heads


def turns():
    for incoming, start in enumerate(DIRECTIONS):
        for sweep in (-1, 1):
            end = DIRECTIONS[(incoming + sweep) % 4]
            name = f"{start}-to-{end}"
            yield name, [
                (f"straight-{start}" if step == 0 else
                 f"straight-{end}" if step == 4 else f"{name}-{step + 1:02d}",
                 (incoming * 90 + sweep * step * 22.5 + 180) % 360 - 180)
                for step in range(5)
            ]


def painted_frame(body_path, pose, piece):
    frame = Image.open(body_path).convert("RGBA")
    art, anchor = piece
    socket = pose["socket"]
    alpha = frame.getchannel("A")
    body_box = alpha.getbbox()
    if body_box is None:
        raise ValueError(f"Missing body in {body_path}")
    origin = tuple(round(point) - pinned for point, pinned in zip(socket, anchor))
    art_box = art.getchannel("A").getbbox()
    if (origin[0] + art_box[0] < 0 or origin[1] + art_box[1] < 0
            or origin[0] + art_box[2] > WIDTH or origin[1] + art_box[3] > HEIGHT):
        raise ValueError(f"Cropped head in {body_path}")
    frame.alpha_composite(art, origin)
    bounds = frame.getchannel("A").getbbox()
    if not bounds or not (0 < bounds[0] < bounds[2] < WIDTH and 0 < bounds[1] < bounds[3] < HEIGHT):
        raise ValueError(f"Cropped snake in {body_path}")
    return frame


def make_sheet(destination, entries, tile, font):
    tile_size = tile.width
    bar = 23
    background = (42, 34, 28)
    sheet = Image.new("RGB", (5 * (tile_size + 4) + 4, len(entries) * (tile_size + bar + 4) + 4), background)
    draw = ImageDraw.Draw(sheet)
    for row, (name, keys) in enumerate(entries):
        top = 4 + row * (tile_size + bar + 4)
        left, right = name.split("-to-")
        for index, key in enumerate(keys):
            x = 4 + index * (tile_size + 4)
            if index == 0:
                label = f"{left.title()} to {right.title()}   /   1 Start"
            elif index == 4:
                label = "5 Exit"
            else:
                label = f"{index + 1} Hold"
            draw.text((x + 5, top + 3), label, font=font, fill=(255, 228, 191))
            snake = Image.open(destination / key).resize(tile.size, Image.Resampling.NEAREST)
            panel = tile.copy()
            panel.paste(snake, mask=snake.getchannel("A"))
            sheet.paste(panel, (x, top + bar))
    return sheet


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("bodies", type=Path)
    parser.add_argument("output", type=Path)
    args = parser.parse_args()
    poses = json.loads((args.bodies / "index.json").read_text())
    heads = load_head_art()
    (args.output / "frames").mkdir(parents=True, exist_ok=True)
    records = {}
    used = set()
    for name, sequence in turns():
        records[name] = []
        for key, angle in sequence:
            file = f"frames/{key}.png"
            if key not in used:
                angle = 180 if angle == -180 else angle
                frame = painted_frame(args.bodies / f"{key}.png", poses[key], heads[angle])
                frame.save(args.output / file)
                used.add(key)
            records[name].append(file)
    assert len(records) == 8 and all(len(row) == 5 for row in records.values())
    assert len(used) == 28 and used == poses.keys()
    assert all(pose["body_length"] == 312.0 for pose in poses.values())
    # The four endpoint files are the straight-travel assets reused across turns.
    straight = {direction: f"frames/straight-{direction}.png" for direction in DIRECTIONS}
    for name, files in records.items():
        start, end = name.split("-to-")
        assert files[0] == straight[start] and files[-1] == straight[end]
    (args.output / "index.json").write_text(json.dumps({"straight_travel": straight, "turns": records}, indent=2) + "\n")

    base = Image.open(args.bodies / "board.png").convert("RGB")
    tile = base.resize((224, 224), Image.Resampling.NEAREST)
    font = ImageFont.load_default(size=14)
    for entry in records.items():
        make_sheet(args.output, [entry], tile, font).save(args.output / f"{entry[0]}.png")
    make_sheet(args.output, list(records.items()), tile, font).save(args.output / "all-eight-turns.png")
    print("Verified eight turns, five poses each, 28 unique full-snake images and four shared endpoints.")


if __name__ == "__main__":
    main()
