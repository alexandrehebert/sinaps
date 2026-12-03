#!/usr/bin/env python3
"""Prepare the accepted Left → Up artwork for the Godot palette and review."""

from pathlib import Path
from shutil import copyfile

from PIL import Image, ImageOps

ROOT = Path(__file__).resolve().parents[2]
REVIEW = ROOT / "art/review/sluice-source-left-up-art-v1"
RUNTIME = ROOT / "archive/art/runtime/sluice-source-milestone-v1"

COMPARISON = ROOT / "debug/sluice/art"


def prepare(facing):
    head = Image.open(REVIEW / f"source/{facing}-head-native.png").convert("RGBA")
    mask = Image.new("RGBA", head.size)
    for y in range(head.height):
        for x in range(head.width):
            red, green, blue, alpha = head.getpixel((x, y))
            if alpha == 255 and red - green > 24 and blue < green * 0.70:
                mask.putpixel((x, y), (128, 0, 0, 255))
    head.save(RUNTIME / f"{facing}-head-fill.png")
    mask.save(RUNTIME / f"{facing}-bandana-shades.png")

    # The accepted plate contains the floor and cast shadow. Lift the
    # opaque character into its own layer without changing any edge pixel.
    plate = Image.open(REVIEW / f"{facing}-artwork.png").convert("RGBA")
    sprite = Image.open(REVIEW / f"{facing}-sprite.png").convert("RGBA")
    plate.putalpha(ImageOps.invert(sprite.getchannel("A")))
    plate.save(COMPARISON / f"{facing}-floor-shadow.png")
    for layer in ("artwork", "sprite"):
        filename = f"{facing}-{layer}.png"
        copyfile(REVIEW / filename, COMPARISON / filename)


if __name__ == "__main__":
    for pose in ("up-left", "up"):
        prepare(pose)
