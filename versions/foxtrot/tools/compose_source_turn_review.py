#!/usr/bin/env python3
"""Make guided four-pane reviews from a native Foxtrot source-milestone capture."""

import argparse
from pathlib import Path

from PIL import Image, ImageChops, ImageDraw, ImageFont, ImageOps

SCRIPT_ROOT = Path(__file__).resolve().parents[1]
ART = SCRIPT_ROOT / "art/runtime/sluice-source-milestone-v1"
PANEL = (495, 495)


def compose(directory, pose, artwork_label, diagonal_art="diagonal-right-reference.png", mirror=False):
    def captured(kind):
        return Image.open(directory / f"{pose}-{kind}.png").convert("RGBA")

    if pose == "diagonal" and diagonal_art:
        floor = Image.open(directory / "floor.png").convert("RGBA")
        artwork = Image.open(ART / diagonal_art).convert("RGBA")
        original = Image.alpha_composite(floor, ImageOps.mirror(artwork) if mirror else artwork)
        original.save(directory / "diagonal-original-native.png")
    else:
        original = captured("original-native")
    static = captured("static-native")
    live = captured("live-native")
    guides = captured("guide")
    assert original.size == static.size == live.size == guides.size == PANEL
    if pose == "diagonal" and diagonal_art and diagonal_art.endswith("-down-reference.png"):
        # Pillow and the native GPU round the translucent shadow differently.
        alpha = Image.open(ART / diagonal_art).getchannel("A")
        shadow_only = alpha.point(lambda value: 255 if 0 < value < 255 else 0)
        registration = ImageChops.difference(original, static).convert("RGB")
        assert all(high <= 1 for _, high in registration.getextrema())
        assert ImageChops.multiply(registration, ImageOps.invert(shadow_only).convert("RGB")).getbbox() is None
    else:
        assert original.tobytes() == static.tobytes()

    delta = ImageChops.difference(original.convert("RGB"), live.convert("RGB"))
    delta.save(directory / f"{pose}-pixel-diff.png")
    difference = ImageOps.colorize(
        delta.convert("L").point(lambda value: min(3 * value, 255)), (29, 24, 23), (255, 159, 113)
    )
    sheet = Image.new("RGB", (1020, 1074), (50, 35, 34))
    draw = ImageDraw.Draw(sheet)
    font = ImageFont.load_default(size=19)
    panels = (
        (artwork_label, original, (10, 36)),
        ("Godot static reconstruction", static, (515, 36)),
        ("Godot live render", live, (10, 569)),
        ("Artwork vs live pixel diff", difference, (515, 569)),
    )
    for label, image, (x, y) in panels:
        sheet.paste(Image.alpha_composite(image.convert("RGBA"), guides), (x, y))
        draw.text((x, y - 27), f"{pose.capitalize()} · {label}", font=font, fill=(255, 224, 170))
    sheet.save(directory / f"{pose}-four-panel-comparison.png")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("capture", type=Path)
    parser.add_argument("--route", choices=("down-left", "down-right", "right-down", "left-down", "left-up", "right-up", "up-left", "up-right"),
                        default="down-right")
    args = parser.parse_args()
    poses = (
        ("down", "Original paint on grid"),
        ("diagonal", "Reflected full-snake artwork"),
        ("right", "Original paint on grid"),
    )
    diagonal_art = "diagonal-right-reference.png"
    if args.route == "down-left":
        poses = (
            ("down", "Original paint on grid"),
            ("diagonal", "Derived full-snake artwork"),
            ("left", "Original paint on grid"),
        )
    if args.route in ("left-down", "right-down"):
        facing = args.route.split("-")[0]
        poses = (
            (facing, "Original paint on grid"),
            ("diagonal", "Derived full-snake artwork"),
            ("down", "Original paint on grid"),
        )
        diagonal_art = f"diagonal-{facing}-down-reference.png"
    if args.route == "left-up":
        poses = (
            ("left", "Original paint on grid"),
            ("diagonal", "Approved up-left artwork"),
            ("up", "Approved straight Up artwork"),
        )
        diagonal_art = None
    if args.route == "right-up":
        poses = (
            ("right", "Original paint on grid"),
            ("diagonal", "Derived up-right artwork"),
            ("up", "Derived Up artwork on right lane"),
        )
        diagonal_art = None
    if args.route.startswith("up-"):
        exit_facing = args.route.split("-")[1]
        poses = (
            ("up", "Derived Up artwork" if exit_facing == "left" else "Approved Up artwork"),
            ("diagonal", "Derived full-snake artwork"),
            (exit_facing, "Original paint on grid"),
        )
        diagonal_art = None
    for pose, label in poses:
        compose(args.capture, pose, label, diagonal_art, mirror=args.route == "down-left")


if __name__ == "__main__":
    main()
