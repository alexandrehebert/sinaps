#!/usr/bin/env python3
"""Place registered full-snake artwork on the Sluice grid with turn guides."""

import argparse
import json
import math
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

from assemble_full_snake_art import DIRECTIONS, turns
from register_full_snake_art import RUNTIME, SIZE

EDGE = 332
BAR = 38
GUTTER = 7
TRAVEL = (136, 226, 233)
GAZE = (255, 207, 108)
INK = (44, 30, 24)
CAPTION = (255, 235, 210)


def arrow(draw, origin, unit, length, color):
    vx, vy = unit
    x, y = origin
    tip = x + vx * length, y + vy * length
    base = tip[0] - vx * 12, tip[1] - vy * 12
    barbs = [(base[0] - vy * 5, base[1] + vx * 5),
             (base[0] + vy * 5, base[1] - vx * 5)]
    draw.line((origin, tip), fill=INK, width=6)
    draw.line((origin, tip), fill=color, width=3)
    draw.polygon((tip, *barbs), fill=color, outline=INK, width=1)


def pose_panel(board, key, angle, position, caption_font, guide_font, spec, with_guides):
    panel = Image.new("RGB", (EDGE, EDGE + BAR), INK)
    canvas = board.copy()
    sprite = Image.open(RUNTIME / "full" / f"{key}.png").convert("RGBA")
    shade = sprite.getchannel("A").point(lambda pixel: round(pixel * 0.41))
    shadow = Image.new("RGBA", sprite.size, (74, 38, 26))
    shadow.putalpha(shade)
    canvas.alpha_composite(shadow, (1, 7))
    canvas.alpha_composite(sprite)
    canvas = canvas.resize((EDGE, EDGE), Image.Resampling.NEAREST)
    panel.paste(canvas, (0, BAR))
    draw = ImageDraw.Draw(panel)
    draw.text((10, 8), caption_font, fill=CAPTION, font=guide_font)
    draw.text((EDGE - 11, 8), position, fill=CAPTION, font=guide_font, anchor="ra")
    if with_guides:
        scale = EDGE / SIZE
        path = [(round(x * scale), round(y * scale) + BAR) for x, y in spec["artwork_spine"]]
        for x, y in path[::2]:
            draw.ellipse((x - 1, y - 1, x + 1, y + 1), fill=TRAVEL, outline=INK)
        x0, y0 = path[-5]
        x1, y1 = path[-1]
        distance = math.hypot(x1 - x0, y1 - y0)
        travel = (x1 - x0) / distance, (y1 - y0) / distance
        gaze = math.cos(math.radians(angle)), math.sin(math.radians(angle))
        sx, sy = spec["artwork_socket"]
        # Show vectors near the lower corner so they leave the painted rim free.
        arrow(draw, (51, EDGE + BAR - 45), travel, 22, TRAVEL)
        arrow(draw, (111, EDGE + BAR - 45), gaze, 22, GAZE)
        draw.text((34, EDGE + BAR - 21), "Travel", fill=TRAVEL, stroke_width=1, stroke_fill=INK, font=guide_font)
        draw.text((98, EDGE + BAR - 21), "Gaze", fill=GAZE, stroke_width=1, stroke_fill=INK, font=guide_font)
        px, py = round(sx * scale), round(sy * scale) + BAR
        draw.ellipse((px - 3, py - 3, px + 3, py + 3), fill=GAZE, outline=INK, width=1)
    return panel


def contact_sheet(rows):
    cell_width = EDGE + GUTTER
    cell_height = EDGE + BAR + GUTTER
    sheet = Image.new("RGB", (5 * cell_width + GUTTER, len(rows) * cell_height + GUTTER), (35, 27, 24))
    for y, row in enumerate(rows):
        for x, frame in enumerate(row):
            sheet.paste(frame, (GUTTER + x * cell_width, GUTTER + y * cell_height))
    return sheet


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("board", type=Path)
    parser.add_argument("output", type=Path)
    args = parser.parse_args()
    args.output.mkdir(parents=True, exist_ok=True)
    records = json.loads((RUNTIME / "registration.json").read_text())
    expected = {key for _, poses in turns() for key, _ in poses}
    assert expected == set(records) and len(expected) == 28
    board = Image.open(args.board).convert("RGBA").resize((SIZE, SIZE), Image.Resampling.NEAREST)
    font = ImageFont.load_default(size=15)
    index = {"straight": {direction: f"straight-{direction}" for direction in DIRECTIONS}, "turns": {}}
    for use_guides in [False, True]:
        rows = []
        for name, poses in turns():
            labels = name.replace("-to-", " → ").title().replace(" → ", " to ")
            frames = []
            for number, (key, angle) in enumerate(poses, 1):
                status = "Start" if number == 1 else "Exit" if number == 5 else "Turn"
                frames.append(pose_panel(board, key, angle, f"{number}/5  {status}",
                                         labels, font, records[key], use_guides))
            suffix = "-guides" if use_guides else ""
            contact_sheet([frames]).save(args.output / f"{name}{suffix}.png")
            rows.append(frames)
            index["turns"][name] = [{"artwork": key, "gaze_degrees": angle} for key, angle in poses]
        suffix = "-guides" if use_guides else ""
        contact_sheet(rows).save(args.output / f"all-turns{suffix}.png")
    (args.output / "index.json").write_text(json.dumps(index, indent=2) + "\n")
    print("Saved all 40 guide positions and all 40 clean grid panels.")


if __name__ == "__main__":
    main()
