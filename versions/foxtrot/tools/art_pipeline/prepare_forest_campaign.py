#!/usr/bin/env python3
"""Compose the Forest maps from existing artwork at the 62 px gameplay pitch."""
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

PROJECT = Path(__file__).resolve().parents[2]
ART = PROJECT / "game/sluice/art"
SOURCES = PROJECT / "art/source/full-maps/forest-campaign"
PITCH = 62
MARGIN_X, MARGIN_Y = 192, 216
THREEFOLD_ROWS = (
    "###############", "########E######", "###.........###", "##.P.........##",
    "#..........P..#", "#.............#", "#...5.........#", "#...........3.#",
    "T..S...P......#", "#....1..2..4..#", "###.........###",
)
MAPS = {
    "the-key": dict(size=(9, 8), exit=(4, -1), key=(5, 5), start=(2, 5)),
    "portal-crossing": dict(size=(15, 7), exit=(11, -1), key=(11, 3), start=(2, 3),
                            gap=(6, 8), vortices=((4, 3), (9, 3))),
    "vortex-riff": dict(size=(36, 7), exit=(33, 1), key=(27, 5), start=(2, 3),
                        gap=(16, 20), vortices=((13, 3), (22, 3)), fruit=(5, 3),
                        arrows=((7, 3), (10, 3), (24, 3), (27, 3), (30, 5), (33, 5), (33, 3))),
    "threefold-gate": dict(size=(15, 11), exit=(8, 1), start=(3, 8),
                           rows=THREEFOLD_ROWS, plates=((3, 3), (11, 4), (7, 8)),
                           fruit=(5, 9), fruit_row=1),
}


def art(name):
    return Image.open(ART / f"{name}.png").convert("RGBA")


def cell_xy(cell, margin=(MARGIN_X, MARGIN_Y)):
    x, y = cell
    return margin[0] + x * PITCH + PITCH // 2, margin[1] + y * PITCH + PITCH // 2


def place(image, sprite, position, offset=None):
    x, y = position
    dx, dy = offset or (-sprite.width // 2, -sprite.height // 2)
    image.alpha_composite(sprite, (x + dx, y + dy))


def ground_for(layout, phase):
    columns, rows = layout["size"]
    width, height = columns * PITCH + MARGIN_X * 2, rows * PITCH + MARGIN_Y * 2
    x = np.arange(width) - MARGIN_X
    y = np.arange(height)[:, None] - MARGIN_Y
    floor = np.asarray(art("biomes/forest-terrain-floor"))[..., :3]
    surround = np.asarray(art("biomes/forest-terrain-exterior"))[..., :3]
    floor = floor[(y + phase * 68) % 496, (x + phase * 114) % 496]
    outside = surround[y % 496, x % 496] * 0.83
    mask = Image.new("L", (width, height))
    walkable = ImageDraw.Draw(mask)
    gap = layout.get("gap")
    terrain_rows = layout.get("rows")
    for row in range(rows):
        for column in range(columns):
            if terrain_rows and terrain_rows[row][column] in "#E":
                continue
            if gap and gap[0] <= column < gap[1]:
                continue
            left, top = MARGIN_X + column * PITCH, MARGIN_Y + row * PITCH
            walkable.rectangle((left, top, left + PITCH - 1, top + PITCH - 1), fill=255)

    # The old ice and lava gaps become dark, overgrown ravines with moss at each lip.
    if gap:
        left, right = (bound * PITCH for bound in gap)
        distance_to_bank = np.minimum(x - left, right - x)
        ravine = np.clip(distance_to_bank / 35, 0, 1)
        outside = outside * (1 - 0.60 * ravine[..., None])
    edge = np.asarray(mask.filter(ImageFilter.GaussianBlur(6)), dtype=float) / 255
    dapple = 0.96 + 0.09 * np.cos(x / 126 + y / 95 + phase) * np.cos(y / 83 - phase)
    ground = outside * (1 - edge[..., None]) + floor * (edge * dapple)[..., None]
    return Image.fromarray(np.uint8(np.clip(ground, 0, 255))).convert("RGBA")


def plate_atlas():
    source = np.array(art("biomes/sluice_threefold_gate-plates"))
    silhouette = Image.new("L", (88, 76))
    ImageDraw.Draw(silhouette).ellipse((5, 7, 82, 67), fill=255)
    alpha = np.asarray(silhouette.filter(ImageFilter.GaussianBlur(5)))
    stone = source[..., 0] >= source[..., 1]
    source[stone, 0] = source[stone, 0] * 0.76
    source[stone, 1] = source[stone, 1] * 0.96
    source[stone, 2] = np.minimum(source[stone, 2] * 1.16, 255)
    source[..., 3] = np.tile(alpha, (3, 2))
    return Image.fromarray(source)


def compose_populated(ground, layout, plates, *, painted_map=None, margin=(MARGIN_X, MARGIN_Y)):
    image = ground.copy()
    if layout.get("arrows"):
        arrows = art("biomes/forest-painted-vortex-riff-arrows" if painted_map else "vortex-riff-carvings")
        width = arrows.width // len(layout["arrows"])
        for index, cell in enumerate(layout["arrows"]):
            place(image, arrows.crop((index * width, 0, (index + 1) * width, arrows.height)), cell_xy(cell, margin))
    for index, cell in enumerate(layout.get("plates", ())):
        width = 100 if painted_map else 88
        plate = plates.crop((0, index * 76, width, (index + 1) * 76))
        place(image, plate, cell_xy(cell, margin), None if painted_map else (-45, -39))
    atlas = art("biomes/forest-portal-seal-vortex-paint")
    for index, cell in enumerate(layout.get("vortices", ())):
        frame_x = 0 if index else 7 * 232
        place(image, atlas.crop((frame_x, index * 232, frame_x + 232, (index + 1) * 232)), cell_xy(cell, margin))
    if painted_map:
        shutters = art(f"biomes/forest-painted-{painted_map}-shutter")
        position = tuple(value + pad for value, pad in zip(layout["gate_panel"], margin, strict=True))
        place(image, shutters.crop((0, 0, shutters.width // 12, shutters.height)), position, (0, 0))
    else:
        door_x, door_y = cell_xy(layout["exit"], margin)
        door = door_x, door_y + 23
        place(image, art("biomes/forest-exit"), door, (-144, -156))
        panel = "forest-locked" if "key" in layout else "forest-keyless"
        place(image, art(f"biomes/{panel}"), door, (-68, -94))
    if "key" in layout:
        place(image, art("key-exit-v2/key-pickup"), cell_xy(layout["key"], margin), (-68, -94))
    if "fruit" in layout:
        column, row = layout.get("fruit_tile", (0, layout.get("fruit_row", 0)))
        left, top = column * 96, row * 96
        fruit = art("forage/sluice-forage-idle").crop((left, top, left + 96, top + 96))
        place(image, fruit, cell_xy(layout["fruit"], margin))
    place_charlie(image, layout, margin)
    return image


def place_charlie(image, layout, margin=(MARGIN_X, MARGIN_Y)):
    # The registered head layers sit over a representative starting body.
    x, y = cell_xy(layout["start"], margin)
    points = [(x - 148, y), (x - 75, y), (x - 23, y)]
    body = ImageDraw.Draw(image)
    body.line(points, fill="#222b1e", width=30)
    body.line(points, fill="#6c7042", width=24)
    for mark_x in range(x - 133, x - 35, 28):
        body.polygon([(mark_x - 7, y), (mark_x, y - 6), (mark_x + 7, y), (mark_x, y + 6)], fill="#bea368")
    for layer in ("skin", "cloth"):
        place(image, art(f"heads/right-{layer}"), (x, y), (-90, -60))


def main():
    SOURCES.mkdir(parents=True, exist_ok=True)
    plates = plate_atlas()
    compositions = [
        (name, layout, ground_for(layout, phase))
        for phase, (name, layout) in enumerate(MAPS.items())
    ]
    for name, layout, ground in compositions:
        compose_populated(ground, layout, plates).convert("RGB").save(
            SOURCES / f"{name}.webp", lossless=True)
    for name, _, ground in compositions:
        ground.convert("RGB").save(ART / "biomes" / f"forest-{name}-ground.png", optimize=True)
    plates.save(ART / "biomes/forest-threefold-gate-plates.png", optimize=True)


if __name__ == "__main__":
    main()
