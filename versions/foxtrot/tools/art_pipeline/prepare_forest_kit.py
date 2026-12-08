"""Compose Forest proofs and export independent plant and landmark sprites."""

import argparse
from io import BytesIO
import json
import os
from pathlib import Path
from tempfile import mkdtemp

from PIL import Image, ImageChops, ImageDraw, ImageOps

from prepare_forest_campaign import ART, PITCH, art, cell_xy, compose_populated, place

SOURCE = Path(__file__).resolve().parents[2] / "art/source/full-maps/forest-kit-v1"
TEXTURES = ART / "biomes"
LIBRARY = TEXTURES / "forest-kit-v1"
LEAF_PIECES = {"fern", "fan-fern", "upright-fern", "creeping-fern", "woodland-shrub",
              "ground-leaves", "broadleaf", "crown", "low-crown", "broadleaf-bush"}


def load_texture(name):
    with Image.open(TEXTURES / name) as image:
        return image.convert("RGBA")


def extract_piece(painting, spec, *, plant=False):
    # Trace on the same two-pixel grid as the registered First Bites artwork.
    mask = Image.new("L", (painting.width // 2, painting.height // 2))
    ImageDraw.Draw(mask).polygon([(x // 2, y // 2) for x, y in spec["cutout"]], fill=255)
    mask = mask.resize(painting.size, Image.Resampling.NEAREST)
    crop = mask.getbbox()
    mask = mask.crop(crop)
    sprite = painting.crop(crop)
    if plant:
        # The traced outline selects a plant. The olive range removes the
        # soil and cast shadow that were painted in the gaps between fronds.
        red, green, blue, _ = sprite.split()
        leaf_color = ImageChops.subtract(green, blue).point(lambda value: 255 if value >= 20 else 0)
        warm_soil = ImageChops.subtract(red, green).point(lambda value: 0 if value > 16 else 255)
        mask = ImageChops.multiply(mask, ImageChops.multiply(leaf_color, warm_soil))
    sprite.putalpha(mask)
    # Anchors are stored in coordinates of the source texture.
    anchor = tuple(value - start for value, start in zip(spec["anchor"], crop[:2], strict=True))
    return sprite, anchor


def attach_pieces(name, root, attachments, pieces):
    sprite, anchor = root
    layers = [(sprite, -anchor[0], -anchor[1])]
    for part, x, y in attachments:
        sprite, anchor = pieces[part]
        layers.append((sprite, x - anchor[0], y - anchor[1]))
    left = min(x for _, x, _ in layers)
    top = min(y for _, _, y in layers)
    right = max(x + sprite.width for sprite, x, _ in layers)
    bottom = max(y + sprite.height for sprite, _, y in layers)
    result = Image.new("RGBA", (right - left, bottom - top))
    for index, (sprite, x, y) in enumerate(layers):
        position = x - left, y - top
        if index:
            bounds = (*position, position[0] + sprite.width, position[1] + sprite.height)
            existing = result.getchannel("A").crop(bounds)
            if ImageChops.multiply(existing, sprite.getchannel("A")).getbbox() is None:
                raise ValueError(f"{name} has a detached foliage attachment.")
        result.alpha_composite(sprite, position)
    return result, (-left, -top)


def landmarks(layout):
    spec = layout.get("landmarks")
    if spec is None:
        return {}
    painting = load_texture(spec["source"])
    ox, oy = spec["origin"]
    pieces = {}
    for name in ("channel", "gate"):
        if name not in spec:
            continue
        alpha = Image.new("L", painting.size)
        ImageDraw.Draw(alpha).polygon([(x - ox, y - oy) for x, y in spec[name]], fill=255)
        bounds = alpha.getbbox()
        sprite = painting.crop(bounds)
        sprite.putalpha(alpha.crop(bounds))
        pieces[name] = sprite, (ox + bounds[0], oy + bounds[1])
    return pieces


def floor_tile(kit):
    sample = load_texture(kit["scenery_source"]).crop(tuple(kit["floor_sample"]))
    width, height = sample.size
    floor = Image.new("RGB", (2 * width, 2 * height))
    floor.paste(sample, (0, 0))
    floor.paste(ImageOps.mirror(sample), (width, 0))
    floor.paste(ImageOps.flip(sample), (0, height))
    floor.paste(ImageOps.mirror(ImageOps.flip(sample)), (width, height))
    return floor.convert("RGBA")


def repeat_floor(kit, layout):
    width, height = layout["board"]
    mx, my = layout["margin"]
    floor = floor_tile(kit)
    canvas = Image.new("RGBA", (width * PITCH + 2 * mx, height * PITCH + 2 * my))
    for y in range(my % floor.height - floor.height, canvas.height, floor.height):
        for x in range(mx % floor.width - floor.width, canvas.width, floor.width):
            canvas.paste(floor, (x, y))
    return canvas


def library(kit):
    painting = load_texture(kit["scenery_source"])
    pieces = {name: extract_piece(painting, spec, plant=name in LEAF_PIECES)
              for name, spec in kit["pieces"].items()}
    attached_only = set()
    for name, spec in kit["pieces"].items():
        attachments = spec.get("attachments", ())
        if attachments:
            attached_only.update(part for part, _, _ in attachments)
            pieces[name] = attach_pieces(name, pieces[name], attachments, pieces)
    return pieces, attached_only


def placements(ground, layout, pieces, attached_only, layer):
    margin_x, margin_y = layout["margin"]
    for name, x, y, *reflection in layout.get(layer, ()):
        if name in attached_only:
            raise ValueError(f"{name} must be attached to its parent scenery.")
        piece, (anchor_x, anchor_y) = pieces[name]
        if reflection and reflection[0]:
            piece = ImageOps.mirror(piece)
            anchor_x = piece.width - anchor_x
        left, top = x + margin_x - anchor_x, y + margin_y - anchor_y
        visible = piece.getchannel("A").getbbox()
        if visible is None or left + visible[0] < 0 or top + visible[1] < 0 \
                or left + visible[2] > ground.width or top + visible[3] > ground.height:
            raise ValueError(f"{name} at ({x}, {y}) must fit entirely on the canvas.")
        yield name, piece, (left, top), (x, y), bool(reflection and reflection[0])


def read_layout(layout_name):
    return json.loads((SOURCE / "kit.json").read_text()), json.loads((SOURCE / f"{layout_name}.json").read_text())


def build(layout_name="the-key"):
    kit, layout = read_layout(layout_name)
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
    if not (0 <= exit_x < columns and -1 <= exit_y < rows):
        raise ValueError(f"{layout_name} puts the exit outside the board and its north edge.")
    margin = layout["margin"]
    ground = repeat_floor(kit, layout)
    proof = ground.copy()
    artwork = landmarks(layout)
    for sprite, (x, y) in artwork.values():
        proof.alpha_composite(sprite, (x + margin[0], y + margin[1]))
    if channel := artwork.get("channel"):
        sprite, (x, y) = channel
        reflected = ImageOps.flip(sprite)
        proof.alpha_composite(reflected, (x + margin[0], y + margin[1] - sprite.height))
        proof.alpha_composite(reflected, (x + margin[0], y + margin[1] + sprite.height))
    pieces, attachment_parts = library(kit)
    for _, sprite, corner, _, _ in placements(ground, layout, pieces, attachment_parts, "scenery"):
        proof.alpha_composite(sprite, corner)
    painted_map = layout_name if "gate_panel" in layout else None
    plates = load_texture("forest-painted-threefold-gate-plates.png") if layout.get("plates") else None
    proof = compose_populated(proof, layout, plates, painted_map=painted_map, margin=margin)
    if "preview_altars" in layout:
        altars = art("biomes/forest-moss-altars")
        fruit = art("forage/sluice-forage-idle")
        for x, y, index in layout["preview_altars"]:
            center = cell_xy((x, y), margin)
            size = altars.height
            place(proof, altars.crop((index * size, 0, (index + 1) * size, size)), center)
            place(proof, fruit.crop((index * 96, 0, (index + 1) * 96, 96)), (center[0], center[1] - 8))
    for _, sprite, corner, _, _ in placements(ground, layout, pieces, attachment_parts, "foreground"):
        proof.alpha_composite(sprite, corner)
    return proof.convert("RGB")


def scenery_scene(layout_name):
    kit, layout = read_layout(layout_name)
    ground = repeat_floor(kit, layout)
    pieces, attachment_parts = library(kit)
    nodes = []
    artwork = landmarks(layout)
    resources = {f"{layout_name}-{name}": sprite for name, (sprite, _) in artwork.items()}
    if "gate" in artwork:
        _, position = artwork["gate"]
        nodes.extend(("", '[node name="GateSurround" type="Sprite2D" parent="."]',
                      f"position = Vector2{position}", "centered = false",
                      f'texture = ExtResource("{layout_name}-gate")'))
    for layer, parent in (("scenery", "."), ("foreground", "Foreground")):
        if layer == "foreground":
            nodes.extend(("", '[node name="Foreground" type="Node2D" parent="."]', "z_index = 1"))
        for index, (name, _, _, root, mirror) in enumerate(
                placements(ground, layout, pieces, attachment_parts, layer), 1):
            sprite, (ax, ay) = pieces[name]
            resources[name] = sprite
            phase = (root[0] * 0.013 + root[1] * 0.007) % 6.283
            nodes.extend(("", f'[node name="{name.title()}{index}" type="Sprite2D" parent="{parent}"]',
                          f"position = Vector2{root}", f"offset = Vector2({-ax}, {-ay})", "centered = false",
                          f'texture = ExtResource("{name}")', 'material = SubResource("Wind")',
                          f"instance_shader_parameters/wind_phase = {phase:.3f}"))
            if mirror:
                nodes.append("scale = Vector2(-1, 1)")
    scene_textures = [name for name in resources if name != f"{layout_name}-channel"]
    header = [f"[gd_scene load_steps={len(scene_textures) + 3} format=3]", "",
              '[ext_resource type="Shader" path="res://game/sluice/play/forest_plant_wind.gdshader" id="wind"]']
    for name in scene_textures:
        path = f"res://game/sluice/art/biomes/forest-kit-v1/{name}.png"
        header.append(f'[ext_resource type="Texture2D" path="{path}" id="{name}"]')
    header.extend(("", '[sub_resource type="ShaderMaterial" id="Wind"]',
                   "resource_local_to_scene = true", 'shader = ExtResource("wind")',
                   "", '[node name="ForestScenery" type="Node2D"]', "texture_filter = 1",
                   'material = SubResource("Wind")'))
    return "\n".join(header + nodes) + "\n", resources


def add_output(outputs, path, data):
    if path in outputs and outputs[path] != data:
        raise ValueError(f"Forest maps produced conflicting shared output: {path}")
    outputs[path] = data


def image_bytes(image, format, **options):
    output = BytesIO()
    image.save(output, format=format, **options)
    return output.getvalue()


def render_all(layouts):
    outputs = {}
    for name in layouts:
        add_output(outputs, SOURCE / f"{name}-populated.webp",
                   image_bytes(build(name), "WEBP", lossless=True))
        scene, resources = scenery_scene(name)
        add_output(outputs, LIBRARY / f"{name}.tscn", scene.encode())
        for texture, sprite in resources.items():
            add_output(outputs, LIBRARY / f"{texture}.png",
                       image_bytes(sprite, "PNG", optimize=True))
    kit, _ = read_layout(layouts[0])
    add_output(outputs, LIBRARY / "floor.png",
               image_bytes(floor_tile(kit).convert("RGB"), "PNG", optimize=True))
    return outputs


def publish(outputs):
    # Stage beside each destination so each replacement stays on its filesystem.
    staging = {}
    staged = {}
    backups = {}
    preserve_recovery = False
    try:
        for index, (path, data) in enumerate(outputs.items()):
            if path.parent not in staging:
                staging[path.parent] = Path(mkdtemp(prefix=".forest-bake-", dir=path.parent))
            directory = staging[path.parent]
            staged[path] = directory / f"{index}.new"
            staged[path].write_bytes(data)
            if path.exists():
                backups[path] = directory / f"{index}.old"
                backups[path].write_bytes(path.read_bytes())

        replaced = []
        try:
            for path, temporary in staged.items():
                os.replace(temporary, path)
                replaced.append(path)
        except BaseException as error:
            failures = []
            for path in reversed(replaced):
                try:
                    if path in backups:
                        os.replace(backups[path], path)
                    else:
                        path.unlink()
                except OSError as rollback_error:
                    backup = backups.get(path)
                    failures.append(f"{path}: {rollback_error}"
                                    + (f" (original: {backup})" if backup else " (new file)"))
            if failures:
                preserve_recovery = True
                raise RuntimeError(
                    f"Forest bake failed ({error}); rollback also failed: {'; '.join(failures)}. "
                    f"Recovery files remain in: {', '.join(map(str, staging.values()))}"
                ) from error
            raise
    finally:
        if not preserve_recovery:
            for path in (*staged.values(), *backups.values()):
                path.unlink(missing_ok=True)
            for directory in staging.values():
                directory.rmdir()


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    layouts = sorted(path.stem for path in SOURCE.glob("*.json") if path.name != "kit.json")
    parser.add_argument("layout", nargs="?", choices=layouts,
                        help="single-map builds are unsafe; use --all")
    parser.add_argument("--all", action="store_true", help="rebuild every Forest kit map")
    args = parser.parse_args()
    if args.layout or not args.all:
        parser.error("single-map builds can leave shared outputs inconsistent; use --all")
    if not layouts:
        parser.error("no Forest kit layouts found")
    outputs = render_all(layouts)
    LIBRARY.mkdir(exist_ok=True)
    publish(outputs)
    print(f"Rebuilt {len(layouts)} Forest maps and {len(outputs)} outputs.")


if __name__ == "__main__":
    main()
