"""Bake seam-free First Bites foliage bends on the current full-map artwork."""

import argparse
from math import hypot

from PIL import Image, ImageChops, ImageFilter

from prepare_first_bites_ambience import OUTPUT, native, place
from prepare_first_bites_canopy import (
    CEL, CROWNS, CROWN_CEL, CROWN_FRAMES, FRAME_COUNT, FULL_MAPS, UNDERSTORY, loose_leaf,
)

GROUND_DEPTH = FULL_MAPS / "first-bites-expanded/uniform-registration/forest-ground-depth.png"
FOLIAGE_SCENE = OUTPUT / "forest-foliage.tscn"
# The west fern moved when the edge painting was registered to the clearing.
PLANTS = UNDERSTORY[:6] + (((216, 590), (53, 65), (22, 12, 80, 72)),) + UNDERSTORY[7:]


def ground_with_depth(registered):
    with Image.open(GROUND_DEPTH) as source:
        annotated = source.convert("RGBA")
    depth = annotated.getchannel("A")
    if annotated.size != registered.size or not depth.getbbox() or sum(depth.histogram()[1:255]):
        raise ValueError("First Bites needs a full-size paint source with binary foreground depth")
    # Require a fresh annotation when the paint at or beside a foreground leaf changes.
    # Registration elsewhere on the map can continue without re-marking these plants.
    changed = ImageChops.difference(annotated.convert("RGB"), registered.convert("RGB"))
    nearby = depth.filter(ImageFilter.MaxFilter(9))
    if any(ImageChops.multiply(channel, nearby).getbbox() for channel in changed.split()):
        raise ValueError("First Bites paint changed at a foreground plant. Update its paint and alpha in "
                         f"{GROUND_DEPTH.name} before baking.")
    result = Image.composite(annotated, registered.convert("RGBA"), depth)
    result.putalpha(depth)
    return result


def ease(low, high, value):
    t = min(1.0, max(0.0, (value - low) / (high - low)))
    return t * t * (3.0 - 2.0 * t)


def crop_paint(ground, origin, size):
    x, y = (coordinate // 2 for coordinate in origin)
    return ground.crop((x, y, x + size[0], y + size[1]))


def understory_field(bounds, root):
    left, top, right, bottom = (coordinate / 2 for coordinate in bounds)
    center_x, center_y = (left + right) * 0.5, (top + bottom) * 0.5
    radius_x, radius_y = (right - left) * 0.5 + 5, (bottom - top) * 0.5 + 5
    root_x, root_y = (coordinate / 2 for coordinate in root)

    def displacement(x, y):
        distance = hypot((x - center_x) / radius_x, (y - center_y) / radius_y)
        reach = ease(1.5, 15, hypot(x - root_x, y - root_y))
        influence = reach * (1.0 - ease(0.68, 1.15, distance))
        curl = max(-1.0, min(1.0, (x - root_x) / 19.0))
        return influence * 1.6, -influence * curl * 0.9

    return displacement


def crown_field(index, root):
    root_x, root_y = (coordinate / 2 for coordinate in root)

    def displacement(x, y):
        influence = ease(9, 37, hypot(x - root_x, y - root_y)) * (1.0 - ease(43, 55, y))
        if index == 0:
            # The small upper-west sprig has its own socket where the crops meet.
            influence *= 1.0 - (1.0 - ease(26, 37, x)) * ease(27, 35, y)
        return influence * 5.1, influence * 1.35 * max(-1.0, min(1.0, (x - root_x) / 43))

    return displacement


def bend(paint, phase, field, margin, sky_edge=False, with_depth=False):
    # Sample complete leaf paint, including the veins and dark lobes. Motion
    # falls continuously to zero in the padding, so there is no moving cut line.
    result = Image.new("RGBA", paint.size)
    width, height = paint.size
    for y in range(height):
        for x in range(width):
            edge = min(x, width - 1 - x, height - 1 - y)
            if not sky_edge:
                edge = min(edge, y)
            weight = ease(2, margin, edge)
            dx, dy = field(x, y)
            sample_x = min(width - 1, max(0, round(x - phase * weight * dx)))
            sample_y = min(height - 1, max(0, round(y - phase * weight * dy)))
            color = paint.getpixel((sample_x, sample_y))
            if color != paint.getpixel((x, y)):
                # Understory alpha encodes a replacement pixel and its sampled depth.
                alpha = (170 if color[3] else 85) if with_depth else 255
                result.putpixel((x, y), (*color[:3], alpha))
    return result


def atlas(layers, size, count, margin, sky_edge=False, with_depth=False):
    strip = Image.new("RGBA", (size[0] * count, size[1] * len(layers)))
    for row, (_, patch, field) in enumerate(layers):
        for frame in range(count):
            phase = frame * 2.0 / (count - 1) - 1.0
            cell = bend(patch, phase, field, margin, sky_edge, with_depth)
            strip.paste(cell, (frame * size[0], row * size[1]))
    return native(strip)


def check_joins(ground_size, atlases):
    covered = Image.new("L", ground_size)
    for strip, size, frames, locations, sky_edge in atlases:
        width, height = (2 * axis for axis in size)
        for row, (origin, *_rest) in enumerate(locations):
            footprint = Image.new("L", (width, height))
            for frame in range(frames):
                alpha = strip.crop((frame * width, row * height,
                                    (frame + 1) * width, (row + 1) * height)).getchannel("A")
                footprint = ImageChops.lighter(footprint, alpha)
            bounds = footprint.getbbox()
            if (bounds is None or bounds[0] < 4 or bounds[2] > width - 4 or bounds[3] > height - 4
                    or (not sky_edge and bounds[1] < 4)):
                raise ValueError(f"Foliage at {origin} reaches a crop edge or has no motion")
            x, y = origin
            region = (x, y, x + width, y + height)
            prior = covered.crop(region)
            if ImageChops.multiply(prior, footprint).getbbox():
                raise ValueError(f"Foliage at {origin} overlaps another moving layer")
            covered.paste(ImageChops.lighter(prior, footprint), origin)


def foliage_layers(registered):
    ground = registered.convert("RGBA").resize(
        (registered.width // 2, registered.height // 2), Image.Resampling.NEAREST
    )
    plants = [(origin, crop_paint(ground, origin, CEL), understory_field(bounds, root))
              for origin, root, bounds in PLANTS]
    crowns = [(origin, crop_paint(ground, origin, CROWN_CEL), crown_field(index, root))
              for index, (origin, root) in enumerate(CROWNS)]
    return plants, crowns


def foliage_atlases(registered):
    plants, crowns = foliage_layers(registered)
    plant_strip = atlas(plants, CEL, FRAME_COUNT, 8, with_depth=True)
    crown_strip = atlas(crowns, CROWN_CEL, CROWN_FRAMES, 13, sky_edge=True)
    check_joins(registered.size, [
        (plant_strip, CEL, FRAME_COUNT, PLANTS, False),
        (crown_strip, CROWN_CEL, CROWN_FRAMES, CROWNS, True),
    ])
    return {"forest-understory-bend.png": plant_strip, "forest-crown-bend.png": crown_strip}


def foliage_scene():
    art = "res://game/sluice/art/biomes"
    play = "res://game/sluice/play"
    scene = [
        '[gd_scene load_steps=5 format=3]',
        '',
        f'[ext_resource type="Texture2D" path="{art}/forest-understory-bend.png" id="1"]',
        f'[ext_resource type="Texture2D" path="{art}/forest-crown-bend.png" id="2"]',
        f'[ext_resource type="Shader" path="{play}/first_bites_foliage.gdshader" id="3"]',
        '',
        '[sub_resource type="ShaderMaterial" id="ShaderMaterial_understory"]',
        'shader = ExtResource("3")',
        '',
        '[node name="Foliage" type="Node2D"]',
    ]
    for group, locations, frames, texture in (
        ("Crowns", CROWNS, CROWN_FRAMES, "2"), ("Leaves", PLANTS, FRAME_COUNT, "1")
    ):
        scene.extend(('', f'[node name="{group}" type="Node2D" parent="."]'))
        for row, ((x, y), *_) in enumerate(locations):
            scene.extend(('', f'[node name="Layer{row + 1}" type="Sprite2D" parent="{group}"]'))
            if group == "Leaves":
                scene.append('material = SubResource("ShaderMaterial_understory")')
            scene.extend((
                f'position = Vector2({x}, {y})',
                f'texture = ExtResource("{texture}")',
                'centered = false',
                f'hframes = {frames}',
                f'vframes = {len(locations)}',
                f'frame_coords = Vector2i({frames // 2}, {row})',
            ))
    return "\n".join(scene) + "\n"


def bake_foliage(ground):
    atlases = foliage_atlases(ground)
    ground.save(OUTPUT / "forest-expanded-ground.png", optimize=True)
    for name, image in atlases.items():
        image.save(OUTPUT / name, optimize=True)
    FOLIAGE_SCENE.write_text(foliage_scene())


def compose_foliage(registered):
    source = FULL_MAPS / "first-bites-moss-altars-v1"
    with Image.open(source / "registered.webp") as baseline:
        painting = baseline.convert("RGBA")
    plants, crowns = foliage_layers(registered)
    for origin, patch, field in crowns:
        painting.alpha_composite(native(bend(patch, 0.8, field, 13, sky_edge=True)), origin)
    for index, (origin, patch, field) in enumerate(plants):
        phase = (0.83, 0.5, 0.67)[index % 3]
        painting.alpha_composite(native(bend(patch, phase, field, 8)), origin)

    with Image.open(OUTPUT / "forest-canopy-shade.png") as canopy:
        place(painting, canopy.convert("RGBA"), -162, -90)
    with Image.open(OUTPUT / "forest-fog-bank.png") as bank:
        mist = bank.convert("RGBA")
    place(painting, mist, -379, -64, 0.75)
    place(painting, mist.transpose(Image.Transpose.FLIP_LEFT_RIGHT), 174, 84, 0.75)
    place(painting, mist, 3, 366, 0.75)
    with Image.open(OUTPUT / "forest-crossing-fog.png") as foreground:
        place(painting, foreground.convert("RGBA"), -230, 286, 0.85)
    for index, position in enumerate(((275, 338), (547, 237), (1127, 473), (472, 760), (880, 686))):
        painting.alpha_composite(native(loose_leaf(index % 3)), position)
    painting.convert("RGB").save(source / "registered-foliage.webp", lossless=True)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--compose-only", action="store_true")
    args = parser.parse_args()
    with Image.open(OUTPUT / "forest-expanded-ground.png") as registered:
        ground = ground_with_depth(registered)
    if args.compose_only:
        compose_foliage(ground)
    else:
        bake_foliage(ground)


if __name__ == "__main__":
    main()
