"""Compose a populated Forest map and bake its static ground from approved pieces."""

import argparse
import json
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter, ImageOps

from prepare_forest_campaign import ART, MARGIN_X, MARGIN_Y, PITCH, compose_populated, plate_atlas

SOURCE = Path(__file__).resolve().parents[2] / "art/source/full-maps/forest-kit-v1"
TEXTURES = ART / "biomes"
GROUND = "forest-kit-v1-the-key-ground.png"


def load_texture(name):
    with Image.open(TEXTURES / name) as image:
        return image.convert("RGBA")


def extract_piece(spec):
    if "painting" in spec:
        with Image.open(SOURCE.parent / spec["painting"]) as image:
            texture = image.convert("RGBA")
    else:
        texture = load_texture(spec["texture"])
    if "cutout" in spec:
        mask = Image.new("L", texture.size)
        ImageDraw.Draw(mask).polygon([tuple(point) for point in spec["cutout"]], fill=255)
        texture.putalpha(mask)
        crop = mask.getbbox()
    else:
        crop = tuple(spec["crop"])
    sprite = texture.crop(crop)
    # Anchors are stored in coordinates of the source texture.
    anchor = tuple(value - start for value, start in zip(spec["anchor"], crop[:2], strict=True))
    scale = spec.get("native_scale", 1)
    if scale != 1:
        sprite = sprite.transform(tuple(round(axis * scale) for axis in sprite.size),
                                  Image.Transform.AFFINE, (1 / scale, 0, 0, 0, 1 / scale, 0),
                                  Image.Resampling.NEAREST)
        anchor = tuple(round(value * scale) for value in anchor)
    return sprite, anchor


def tiled(texture, size, origin=(0, 0)):
    canvas = Image.new("RGBA", size)
    for y in range(origin[1] % texture.height - texture.height, size[1], texture.height):
        for x in range(origin[0] % texture.width - texture.width, size[0], texture.width):
            canvas.paste(texture, (x, y))
    return canvas


def compose_terrain(kit, layout):
    width, height = layout["board"]
    size = width * PITCH + 2 * MARGIN_X, height * PITCH + 2 * MARGIN_Y
    exterior = tiled(load_texture(kit["exterior"]), size)
    ground = Image.blend(exterior, Image.new("RGBA", size, "#23231b"), 0.63)
    material = kit["floor"]
    floor_sprite = load_texture(material["texture"]).crop(tuple(material["crop"]))
    phase_x, phase_y = layout["floor_phase"]
    floor = tiled(floor_sprite, size, (MARGIN_X - phase_x, MARGIN_Y - phase_y))
    edge = Image.new("L", size)
    draw = ImageDraw.Draw(edge)
    for region in layout["floor_regions"]:
        draw.polygon([(x + MARGIN_X, y + MARGIN_Y) for x, y in region], fill=255)
    ground.paste(floor, (0, 0), edge.filter(ImageFilter.GaussianBlur(4)))

    pieces = {name: extract_piece(spec) for name, spec in kit["pieces"].items()}
    for name, x, y, *reflection in layout["scenery"]:
        piece, (anchor_x, anchor_y) = pieces[name]
        if reflection and reflection[0]:
            piece = ImageOps.mirror(piece)
            anchor_x = piece.width - 1 - anchor_x
        ground.alpha_composite(piece, (x + MARGIN_X - anchor_x, y + MARGIN_Y - anchor_y))
    return ground


def build(layout_name="the-key"):
    kit = json.loads((SOURCE / "kit.json").read_text())
    layout = json.loads((SOURCE / f"{layout_name}.json").read_text())
    if kit["cell_pitch"] != PITCH:
        raise ValueError("Forest kit pixels must use the gameplay cell pitch.")
    columns, rows = layout["board"]
    for marker in ("start", "key"):
        if marker not in layout:
            continue
        x, y = layout[marker]
        if not (0 <= x < columns and 0 <= y < rows):
            raise ValueError(f"{layout_name} puts {marker} outside the clearing.")
    exit_x, exit_y = layout["exit"]
    if not (0 <= exit_x < columns and exit_y == -1):
        raise ValueError(f"{layout_name} needs a north-facing exit above the clearing.")
    ground = compose_terrain(kit, layout)
    populated = compose_populated(ground, layout, plate_atlas() if layout.get("plates") else None)
    return populated.convert("RGB"), ground.convert("RGB")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    layouts = sorted(path.stem for path in SOURCE.glob("*.json") if path.name != "kit.json")
    parser.add_argument("layout", nargs="?", default="the-key", choices=layouts)
    name = parser.parse_args().layout
    populated, ground = build(name)
    populated.save(SOURCE / f"{name}-populated.webp", lossless=True)
    ground.save(TEXTURES / f"forest-kit-v1-{name}-ground.png", optimize=True)


if __name__ == "__main__":
    main()
