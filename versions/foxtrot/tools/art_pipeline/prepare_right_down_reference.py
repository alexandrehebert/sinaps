#!/usr/bin/env python3
"""Register full horizontal-to-Down references from the original-art cutouts."""

import argparse
from math import atan2, hypot, pi
from pathlib import Path

from PIL import Image, ImageChops, ImageDraw, ImageFilter

PROJECT = Path(__file__).resolve().parents[2]
ART = PROJECT / "archive/art/runtime/sluice-source-milestone-v1"
BOARD = (495, 495)
INK = (19, 21, 16, 255)

COMPARISON = PROJECT / "debug/sluice/art"


def source(name):
    return Image.open(ART / f"{name}.png").convert("RGBA")


def head_plate(diagonal):
    head = source(f"{diagonal}-head-fill")
    cloth = source(f"{diagonal}-bandana-shades")
    result = Image.new("RGBA", head.size)
    alpha = head.getchannel("A")
    for y in range(head.height):
        for x in range(head.width):
            if alpha.getpixel((x, y)) < 128:
                continue
            shade, _, _, cloth_alpha = cloth.getpixel((x, y))
            fill = head.getpixel((x, y))[:3]
            if cloth_alpha > 127:
                fill = tuple(min(255, round(c * shade / 128)) for c in (224, 145, 57))
            for radius in (3, 4):
                if any(
                    not (0 <= x + dx < head.width and 0 <= y + dy < head.height)
                    or alpha.getpixel((x + dx, y + dy)) < 128
                    for dx in range(-radius, radius + 1)
                    for dy in range(-radius, radius + 1)
                    if dx * dx + dy * dy <= radius * radius
                ):
                    fill = INK[:3] if radius == 3 else tuple(
                        round(ink * 0.58 + paint * 0.42) for ink, paint in zip(INK, fill)
                    )
                    break
            result.putpixel((x, y), (*fill, 255))
    return result


def body_plate(left):
    strip = source("play-native-body" if left else "play-right-native-body")
    body = Image.new("RGBA", BOARD)
    # The straight lane ends at (377, 94). Trace a circular flank far
    # enough under the bandana to cover the cropped end of the painting.
    for y in range(70, 137):
        for x in range(87, 427):
            longitudinal = x + 0.5 - 89.33334
            cross = y + 0.5 - 94
            if x >= 377:
                dx, dy = x + 0.5 - 377, 124 - (y + 0.5)
                angle = atan2(dx, dy)
                if angle > pi * 0.31:
                    continue
                longitudinal = 377 - 89.33334 + 30 * angle
                cross = 30 - hypot(dx, dy)
            taper = min(1, longitudinal / 44)
            half_width = 0.85 + 17.15 * taper**2 * (3 - 2 * taper)
            if longitudinal >= 0 and abs(cross) <= half_width:
                row = min(35, int((0.5 + cross / (2 * half_width)) * 36))
                board_x = 497 - x if left else x
                body.putpixel((board_x, y), strip.getpixel((round(longitudinal), row)))

    shape = body.getchannel("A")
    rim = shape.filter(ImageFilter.MaxFilter(5))
    outline = Image.new("RGBA", BOARD, INK)
    outline.putalpha(rim)
    outline.alpha_composite(body)
    return outline


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--left", action="store_true", help="Build Left → Down.")
    left = parser.parse_args().left
    body = body_plate(left)
    # Board-space light: one footprint, united with the drop from the body.
    footprint = Image.new("L", BOARD)
    footprint.paste(body.getchannel("A"), (2, 13))
    ellipse = Image.new("L", BOARD)
    ImageDraw.Draw(ellipse).ellipse((68, 109, 141, 142) if left else (372, 109, 448, 142), fill=255)
    shadow = Image.new("RGBA", BOARD, (76, 38, 33, 0))
    shadow.putalpha(ImageChops.lighter(footprint, ellipse).point(lambda v: v * 153 // 255))
    shadow.alpha_composite(body)
    diagonal = "diagonal" if left else "diagonal-right"
    shadow.alpha_composite(head_plate(diagonal), (52, 16) if left else (302, 16))
    facing = "left" if left else "right"
    shadow.save(COMPARISON / f"diagonal-{facing}-down-reference.png")


if __name__ == "__main__":
    main()
