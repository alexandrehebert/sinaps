"""Compose Forest proofs and export independent plant and landmark sprites."""

import argparse
from io import BytesIO
import json
import os
from pathlib import Path
import re
from tempfile import mkdtemp

from PIL import Image, ImageChops, ImageDraw, ImageOps

from prepare_forest_campaign import ART, PITCH, art, cell_xy, compose_populated, place

PROJECT = Path(__file__).resolve().parents[2]
SOURCE = PROJECT / "art/source/full-maps/forest-kit-v1"
TEXTURES = ART / "biomes"
LIBRARY = TEXTURES / "forest-kit-v1"
LIBRARY_PATH = LIBRARY.relative_to(PROJECT).as_posix()
KIT_REFERENCE = re.compile(r'\bres://' + re.escape(LIBRARY_PATH) + r'/[^"\s\x27]*')
UID_REFERENCE = re.compile(r'uid://[a-z0-9]+')
RUNTIME_SUFFIXES = {".tscn", ".tres", ".gd", ".gdshader", ".gdshaderinc"}
# Both groups store planting pivots in board pixels. The foreground uses a
# fixed draw order. Only a separate, static DepthScenery needs actor clipping.
PLANT_LAYERS = (("scenery", "."), ("foreground", "Foreground"))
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
    validate_layout(layout_name, kit, layout)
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
    for layer, parent in PLANT_LAYERS:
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


def validate_layout(name, kit, layout):
    def pair(value, label):
        if not isinstance(value, list) or len(value) != 2 or any(type(axis) is not int for axis in value):
            raise ValueError(f"{name}: {label} must contain two integer coordinates")
        return value

    if kit["cell_pitch"] != PITCH:
        raise ValueError("Forest kit pixels must use the gameplay cell pitch")
    columns, rows = pair(layout["board"], "board")
    if min(columns, rows) <= 0 or min(pair(layout["margin"], "margin")) < 0:
        raise ValueError(f"{name}: board dimensions must be positive and margins nonnegative")
    anchors = {"start": layout["start"], "exit": layout["exit"]}
    anchors.update({label: layout[label] for label in ("key", "fruit") if label in layout})
    vortices = layout.get("vortices")
    if "vortices" in layout and (not isinstance(vortices, list) or len(vortices) != 2
                                or vortices[0] == vortices[1]):
        raise ValueError(f"{name}: expected two distinct vortex anchors")
    for group in ("vortices", "plates", "arrows"):
        anchors.update({f"{group}[{index}]": cell for index, cell in enumerate(layout.get(group, ()))})
    for label, value in anchors.items():
        x, y = pair(value, label)
        min_y = -1 if label == "exit" else 0
        if not (0 <= x < columns and min_y <= y < rows):
            raise ValueError(f"{name}: {label} is outside the board")
    if "gate_panel" in layout:
        pair(layout["gate_panel"], "gate_panel")


def campaign_maps(kit):
    maps = kit.get("maps")
    if not isinstance(maps, dict) or not maps or any(not isinstance(path, str) for path in maps.values()):
        raise ValueError("Forest kit maps must declare the scene path for each layout")
    layouts = {path.stem for path in SOURCE.glob("*.json")} - {"kit"}
    if layouts != maps.keys():
        raise ValueError(f"Forest manifest must name one scene for every layout "
                         f"(missing layouts: {sorted(maps.keys() - layouts)}, "
                         f"unregistered layouts: {sorted(layouts - maps.keys())})")
    if len(set(maps.values())) != len(maps):
        raise ValueError("Forest layouts must point to distinct campaign scenes")
    if any(not path.startswith("game/") or ".." in Path(path).parts or not path.endswith(".tscn")
           for path in maps.values()):
        raise ValueError("Forest manifest maps must use project-relative game scene paths")
    return maps


def validate_map_bindings(name, scene, has_channel):
    resources = dict(re.findall(
        r'^\[ext_resource [^\n]*path="res://([^"]+)"[^\n]*id="([^"]+)"\]$', scene, re.MULTILINE))

    def require(target, label, pattern, text):
        resource_id = resources.get(f"{LIBRARY_PATH}/{target}")
        if resource_id is None or not re.search(pattern.format(re.escape(resource_id)), text, re.MULTILINE):
            raise ValueError(f"{name} must bind {target} to {label} in its campaign scene")

    nodes = re.split(r"^(?=\[node )", scene, maxsplit=2, flags=re.MULTILINE)
    require("floor.png", "repeatable_floor", r'^repeatable_floor = ExtResource\("{}"\)$',
            nodes[1] if len(nodes) > 1 else "")
    require(f"{name}.tscn", "Board/ForestScenery",
            r'^\[node name="ForestScenery" parent="Board" [^\n]*instance=ExtResource\("{}"\)\]$', scene)
    if has_channel:
        floor = re.search(r'^\[node name="Floor" parent="\."[^\n]*\]\n([^\[]*)',
                          scene, re.MULTILINE)
        material = re.search(r'^material = SubResource\("([^"]+)"\)$', floor[1], re.MULTILINE) if floor else None
        shader = re.search(
            rf'^\[sub_resource type="ShaderMaterial" id="{re.escape(material[1])}"\]\n([^\[]*)',
            scene, re.MULTILINE) if material else None
        if shader is None or not re.search(r'^shader_parameter/has_floor_channel = true$', shader[1], re.MULTILINE):
            raise ValueError(f"{name} must enable its channel in the material used by Floor")
        require(f"{name}-channel.png", "Floor ground_painting",
                r'^shader_parameter/ground_painting = ExtResource\("{}"\)$', shader[1])


FIRST_BITES_PREVIEW = "debug/sluice/sluice_first_bites_greybox.tscn"


def validate_preview(scene, maps):
    """Allow the original overlay only while Game remains an untouched instance."""
    board = "res://" + maps["first-bites"]
    declaration = f'[ext_resource type="PackedScene" path="{board}" id="1"]'
    instance = '[node name="Game" parent="." instance=ExtResource("1")]'
    lines = [line.strip() for line in scene.splitlines() if line.strip()]
    # Keep the board declaration and the entire instance section exact. The
    # diagnostic siblings can still change their drawing and hint properties.
    headers = [line for line in lines if line.startswith("[")]
    expected = [
        declaration,
        '[ext_resource type="Script" path="res://debug/sluice/sluice_first_bites_greybox.gd" id="2"]',
        '[node name="FirstBitesGreybox" type="Node2D"]',
        instance,
        '[node name="Greybox" type="Node2D" parent="."]',
        '[node name="ModeHint" type="Label" parent="."]',
    ]
    if (headers[1:] != expected or lines[1:6] != expected[:5]
            or scene.count(board) != 1 or scene.count('ExtResource("1")') != 1):
        raise ValueError(f"Unexpected Forest board or override in {FIRST_BITES_PREVIEW}")


def validate_consumers(outputs, maps, project=PROJECT):
    """Resolve exact references against the staged kit, before replacing any outputs."""
    library = project / LIBRARY_PATH
    staged = {path.relative_to(project).as_posix(): data for path, data in outputs.items()
              if path.parent == library}
    generated_scenes = {f"{LIBRARY_PATH}/{name}.tscn" for name in maps}
    dependent_scenes = {path: name for name, path in maps.items()}
    if not generated_scenes <= staged.keys():
        raise ValueError(f"Missing staged Forest scenery: {sorted(generated_scenes - staged.keys())}")
    uids = {}
    for import_file in library.glob("*.import"):
        uid = UID_REFERENCE.search(import_file.read_text())
        if uid:
            target = import_file.with_suffix("").relative_to(project).as_posix()
            uids[uid.group()] = target

    runtime = {}
    for directory in ("game", "debug"):
        root = project / directory
        if not root.is_dir():
            raise ValueError(f"Missing Forest dependency scan root: {root}")
        for file in root.rglob("*"):
            if file.suffix in RUNTIME_SUFFIXES:
                path = file.relative_to(project).as_posix()
                if path not in generated_scenes:
                    runtime[path] = file.read_text()
    if not dependent_scenes.keys() <= runtime.keys():
        raise ValueError(f"Missing Forest map scenes: {sorted(dependent_scenes.keys() - runtime.keys())}")
    runtime.update({path: staged[path].decode() for path in generated_scenes})
    # Inherited or instanced campaign boards also consume the kit. A second
    # map needs an explicit layout, even if its only link is the base scene.
    campaign_scene_paths = {"res://" + path for path in dependent_scenes}
    for path, scene in sorted(runtime.items()):
        references = {reference.removeprefix("res://") for reference in KIT_REFERENCE.findall(scene)}
        references.update(uids[uid] for uid in UID_REFERENCE.findall(scene) if uid in uids)
        if path in dependent_scenes:
            name = dependent_scenes[path]
            required = {f"{LIBRARY_PATH}/{name}.tscn", f"{LIBRARY_PATH}/floor.png"}
            channel_path = f"{LIBRARY_PATH}/{name}-channel.png"
            if channel_path in staged:
                required.add(channel_path)
            if references != required:
                raise ValueError(f"{name} Forest dependencies in {path}: "
                                 f"missing {sorted(required - references)}, unexpected {sorted(references - required)}")
            validate_map_bindings(name, scene, channel_path in staged)
        elif path == FIRST_BITES_PREVIEW and not references:
            validate_preview(scene, maps)
        elif path not in generated_scenes:
            if references or (path.endswith((".tscn", ".tres"))
                              and any(scene_path in scene for scene_path in campaign_scene_paths)):
                raise ValueError(f"Unregistered Forest kit consumer {path}: {sorted(references)}")
        missing = references - staged.keys()
        if missing:
            raise ValueError(f"{path} references missing staged Forest outputs: {sorted(missing)}")


def validated_outputs():
    kit = json.loads((SOURCE / "kit.json").read_text())
    maps = campaign_maps(kit)
    outputs = render_all(sorted(maps))
    validate_consumers(outputs, maps)
    for name, scene in maps.items():
        _, layout = read_layout(name)
        channel = landmarks(layout).get("channel")
        if channel and f"shader_parameter/ground_painting_origin = Vector2{channel[1]}" not in (
                PROJECT / scene).read_text():
            raise ValueError(f"{name} floor channel origin differs from its cropped artwork: {channel[1]}")
    return maps, outputs


def check_outputs(outputs):
    for path, content in outputs.items():
        if path.suffix == ".tscn":
            matches = path.read_bytes() == content
        else:
            with Image.open(path) as actual, Image.open(BytesIO(content)) as expected:
                matches = actual.size == expected.size and not ImageChops.difference(
                    actual.convert("RGBA"), expected.convert("RGBA")).getbbox(alpha_only=False)
        if not matches:
            raise ValueError(f"{path} differs from the staged Forest kit bake")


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
    parser.add_argument("layout", nargs="?", help="single-map builds are unsafe; use --all")
    parser.add_argument("--all", action="store_true", help="rebuild every Forest kit map")
    parser.add_argument("--check", action="store_true", help="compare staged outputs without publishing")
    args = parser.parse_args()
    if args.layout or not args.all:
        parser.error("single-map builds can leave shared outputs inconsistent; use --all")
    try:
        maps, outputs = validated_outputs()
        if args.check:
            check_outputs(outputs)
        else:
            publish(outputs)
    except (OSError, ValueError, KeyError) as error:
        parser.exit(1, f"Forest kit: {error}\n")
    action = "Verified" if args.check else "Rebuilt"
    print(f"{action} {len(outputs)} outputs for {', '.join(sorted(maps))}.")


if __name__ == "__main__":
    main()
