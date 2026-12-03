#!/usr/bin/env python3
"""Render clean and guided boards from fixed-grid transparent Foxtrot artwork."""

import argparse
import json
import math
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

from assemble_full_snake_art import turns
from prepare_sluice_grid_art import BOARD, BOARD_PAD
from review_full_snake_art import (BAR, CAPTION, EDGE, GAZE, INK, TRAVEL,
                                   arrow, contact_sheet)


def pose_panel(board, full, spec, caption, hold, yaw, font, guided):
    sprite = full.crop((BOARD_PAD, BOARD_PAD, BOARD_PAD + BOARD, BOARD_PAD + BOARD))
    footprint = sprite.getchannel("A").point(lambda pixel: round(pixel * 0.41))
    shadow = Image.new("RGBA", sprite.size, (74, 38, 26))
    shadow.putalpha(footprint)
    scene = board.copy()
    scene.alpha_composite(shadow, (1, 7))
    scene.alpha_composite(sprite)
    panel = Image.new("RGB", (EDGE, EDGE + BAR), INK)
    panel.paste(scene.resize((EDGE, EDGE), Image.Resampling.NEAREST), (0, BAR))
    draw = ImageDraw.Draw(panel)
    draw.text((10, 9), caption, fill=CAPTION, font=font)
    draw.text((EDGE - 11, 9), hold, fill=CAPTION, font=font, anchor="ra")
    if not guided:
        return panel

    scale = EDGE / BOARD

    def show(point):
        return round((point[0] - BOARD_PAD) * scale), BAR + round((point[1] - BOARD_PAD) * scale)

    path = [show(point) for point in spec["artwork_spine"]]
    end, previous = path[-1], path[max(0, len(path) - 5)]
    dx, dy = end[0] - previous[0], end[1] - previous[1]
    travel_angle = math.atan2(dy, dx)
    for x, y in path[::2]:
        draw.ellipse((x-1, y-1, x+1, y+1), fill=TRAVEL, outline=INK)
    px, py = show(spec["artwork_socket"])
    draw.ellipse((px-3, py-3, px+3, py+3), fill=GAZE, outline=INK)
    for right, label, angle, color in ((51, "Travel", travel_angle, TRAVEL),
                                       (111, "Gaze", math.radians(yaw), GAZE)):
        arrow(draw, (right, EDGE + BAR - 44), (math.cos(angle), math.sin(angle)), 20, color)
        draw.text((right, EDGE + BAR - 21), label, fill=color, stroke_width=1,
                  stroke_fill=INK, anchor="ma", font=font)
    return panel


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("board", type=Path)
    parser.add_argument("runtime", type=Path)
    parser.add_argument("output", type=Path)
    parser.add_argument("--poses", type=Path, help="Optional board-local registration of gallery slots")
    parser.add_argument("--main-route", action="store_true")
    args = parser.parse_args()
    args.output.mkdir(parents=True, exist_ok=True)
    registration = json.loads((args.runtime / "registration.json").read_text())
    if args.poses:
        registration.update(json.loads(args.poses.read_text()))
    board = Image.open(args.board).convert("RGBA")
    if board.size != (BOARD, BOARD):
        raise ValueError(f"Use the exact {BOARD} × {BOARD} Foxtrot board.")
    font = ImageFont.load_default(size=15)
    index = {}
    for guided in (False, True):
        rows = {}
        for name, poses in turns():
            if args.main_route and name not in ("east-to-south", "south-to-west"):
                continue
            frames = []
            records = []
            for number, (cel, yaw) in enumerate(poses, 1):
                slot = f"{name}-{number:02d}"
                texture = args.runtime / "full" / f"{slot}.png"
                with Image.open(texture) as artwork:
                    status = "Start" if number == 1 else "Exit" if number == 5 else "Turn"
                    frames.append(pose_panel(board, artwork.convert("RGBA"), registration.get(slot) or registration[cel],
                                             name.replace("-to-", " to ").title(), f"{number}/5  {status}", yaw, font, guided))
                records.append({"file": f"full/{slot}.png", "facing_art": cel, "gaze_degrees": yaw})
            index[name] = records
            rows[name] = frames
            suffix = "-guides" if guided else ""
            contact_sheet([frames]).save(args.output / f"{name}{suffix}.png")
        suffix = "-guides" if guided else ""
        group = "east-south-west" if args.main_route else "all-turns"
        contact_sheet(list(rows.values())).save(args.output / f"{group}{suffix}.png")
    (args.output / ("main-route.json" if args.main_route else "index.json")).write_text(
        json.dumps(index, indent=2) + "\n")
    print(f"Saved {5 * len(index)} whole-snake positions against the unchanged board.")


if __name__ == "__main__":
    main()
