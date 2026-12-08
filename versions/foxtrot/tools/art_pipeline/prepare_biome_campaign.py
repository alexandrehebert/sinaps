"""Compose the expansion maps and register their artwork and scenes."""

import argparse
import json

from PIL import Image, ImageColor, ImageDraw, ImageFilter, ImageOps

from map_registration import place_painting, shutter_frames
from prepare_sluice_terrain import OUTPUT, ROOT
from prepare_urban_drainworks import SOURCE as DRAINWORKS, switchyard_art

SOURCE = ROOT / "art/source/full-maps/biome-campaign"
MATERIAL_STUDY = SOURCE / "material-study"
UNIFORM = SOURCE / "uniform-registration"
PLAY = ROOT / "game/sluice/play"
CELL = 62
MARGIN = 144
PLATE_SIZE = (52, 36)
PLATE_OFFSET = (-26, -18)


def texture(biome, layer):
    return Image.open(OUTPUT / f"{biome}-{layer}.png").convert("RGBA")


def center(cell):
    return tuple(MARGIN + coordinate * CELL + CELL // 2 for coordinate in cell)


def place(image, sprite, anchor, offset):
    image.alpha_composite(sprite, tuple(a + b for a, b in zip(anchor, offset)))


def plate_layer(size, anchors, pressed):
    """Paint the bronze plate and its green inset directly at each map anchor."""
    layer = Image.new("RGBA", size)
    draw = ImageDraw.Draw(layer)
    for cell in anchors:
        left, top = (a + b for a, b in zip(center(cell), PLATE_OFFSET))

        def polygon(points, color):
            draw.polygon([(left + x * 2, top + y * 2) for x, y in points], fill=color)

        def rectangle(bounds, color):
            x1, y1, x2, y2 = bounds
            draw.rectangle((left + x1 * 2, top + y1 * 2, left + x2 * 2 - 1, top + y2 * 2 - 1),
                           fill=color)

        polygon([(4, 1), (21, 1), (25, 5), (25, 13), (21, 17), (4, 17), (0, 13), (0, 5)],
                "#2a1e24")
        polygon([(4, 2), (20, 2), (24, 6), (24, 12), (20, 16), (4, 16), (1, 12), (1, 6)],
                "#805943")
        polygon([(5, 3), (20, 3), (23, 6), (23, 11), (20, 14), (5, 14), (2, 11), (2, 6)],
                "#c29059")
        polygon([(6, 4), (19, 4), (22, 7), (22, 11), (19, 14), (6, 14), (3, 11), (3, 7)],
                "#423236")
        inset = 2 if pressed else 0
        polygon([(7, 4 + inset), (18, 4 + inset), (21, 7 + inset), (21, 11),
                 (18, 14), (7, 14), (4, 11), (4, 7 + inset)], "#27765f" if pressed else "#686045")
        polygon([(8, 5 + inset), (17, 5 + inset), (19, 7 + inset), (19, 10),
                 (17, 12), (8, 12), (6, 10), (6, 7 + inset)], "#59bd85" if pressed else "#aa8754")
        polygon([(12, 7), (16, 9), (12, 12), (8, 9)], "#a5ed9b" if pressed else "#725e41")
        for x in (2, 21):
            rectangle((x, 7, x + 3, 10), "#baffad" if pressed else "#5f4638")
    return layer


def anchors_for(layout, markers):
    return [(x, y) for y, row in enumerate(layout["rows"])
            for x, tile in enumerate(row) if tile in markers]


def wide_temple_art(folder, layout):
    """Register one full painting without deforming the scenery or the board."""
    placement = json.loads((folder / "placement.json").read_text())
    size = tuple(placement["size"])
    origin = tuple(placement["board_origin"])
    source = ImageOps.fit(Image.open(folder / "populated.png").convert("RGB"), size)
    backing = ImageOps.fit(Image.open(folder / "backing.png").convert("RGB"), size)
    door_registration = placement.get("door_registration")
    if door_registration is not None:
        door_x, door_y = anchors_for(layout, "E")[0]
        target = (origin[0] + door_x * CELL + CELL // 2, origin[1] + (door_y + 1) * CELL)
        dx, dy = (end - start for end, start in zip(target, door_registration["source_anchor"]))
        bounds = tuple(door_registration["bounds"])
        left, top, right, bottom = bounds
        feather = Image.new("L", (right - left, bottom - top))
        ImageDraw.Draw(feather).rectangle((26, 26, feather.width - 27, feather.height - 27), fill=255)
        feather = feather.filter(ImageFilter.GaussianBlur(8))
        # Move the masonry and sill together in both states. Feather only
        # their surroundings so the actual doorway keeps its drawn proportions.
        for painting in (source, backing):
            painting.paste(painting.crop(bounds), (left + dx, top + dy), feather)
    replacement = Image.new("L", size)
    draw = ImageDraw.Draw(replacement)
    for bounds in placement["fruit_patch_bounds"]:
        draw.rectangle(bounds, fill=255)
    plate_patch = placement.get("plate_patch")
    if plate_patch is not None:
        draw.rectangle(plate_patch["source"], fill=255)
    replacement = replacement.filter(ImageFilter.GaussianBlur(4))
    ImageDraw.Draw(replacement).polygon(placement["shutter"]["aperture"], fill=255)
    ground = Image.composite(backing, source, replacement)
    if plate_patch is not None:
        patch = source.crop(plate_patch["source"])
        feather = Image.new("L", patch.size)
        ImageDraw.Draw(feather).ellipse((4, 4, patch.width - 5, patch.height - 5), fill=255)
        ground.paste(patch, tuple(plate_patch["destination"]), feather.filter(ImageFilter.GaussianBlur(4)))

    def native_pixels(image, palette=None):
        logical = image.resize((size[0] // 2, size[1] // 2), Image.Resampling.BOX)
        if palette is not None:
            logical = logical.quantize(palette=palette, dither=Image.Dither.NONE)
        else:
            logical = logical.quantize(colors=128, dither=Image.Dither.NONE)
        return logical, logical.convert("RGBA").resize(size, Image.Resampling.NEAREST)

    palette, ground = native_pixels(ground)
    _, closed = native_pixels(source, palette)
    socket = placement["shutter"]
    shutter = shutter_frames(closed, socket), tuple(socket["crop"][:2])
    plate_cels = []
    for (x, y), polygon in zip(anchors_for(layout, "P"), placement["plate_faces"], strict=True):
        # The collars and their contact shadows stay in the map. Recolor only
        # the inset bronze beneath the snake when a plate is depressed.
        left = origin[0] + x * CELL + 30 - 44
        top = origin[1] + y * CELL + 30 - 38
        raised = ground.crop((left, top, left + 88, top + 76))
        logical = raised.resize((44, 38), Image.Resampling.NEAREST)
        mask = Image.new("L", logical.size)
        ImageDraw.Draw(mask).polygon([((px - left) // 2, (py - top) // 2) for px, py in polygon], fill=255)
        jade = ImageOps.colorize(logical.convert("L"), "#193425", "#9adfa2", mid="#478b59",
                                 blackpoint=28, whitepoint=128, midpoint=72).convert("RGBA")
        pressed = Image.composite(jade, logical, mask).resize(raised.size, Image.Resampling.NEAREST)
        plate_cels.append((raised, pressed))
    return ground, shutter, plate_cels, origin


def patch_mask(size, feather):
    mask = Image.new("L", size)
    ImageDraw.Draw(mask).rectangle((feather, feather, size[0] - feather - 1,
                                    size[1] - feather - 1), fill=255)
    return mask.filter(ImageFilter.GaussianBlur(feather / 3))


def registered_world(layout, name, placement):
    """Retouch the populated composition, then separate the moving artwork."""
    if name == "switchyard":
        return switchyard_art(layout)
    size = (len(layout["rows"][0]) * CELL + 2 * MARGIN, len(layout["rows"]) * CELL + 2 * MARGIN)
    scale = placement["scale"]
    offset = placement["offset"]
    closed = Image.open(MATERIAL_STUDY / f"{name}-closed.png").convert("RGB")
    opened = Image.open(MATERIAL_STUDY / f"{name}-open.png").convert("RGB")
    if "clean_gate_source" in placement:
        gate = Image.open(SOURCE / placement["clean_gate_source"]).convert("RGB")
    else:
        gate = opened.copy()

    door_x, door_y = anchors_for(layout, "E")[0]
    door = (MARGIN + door_x * CELL + CELL // 2, MARGIN + (door_y + 1) * CELL - 8)
    socket = placement["door"]
    shift = tuple(round((target - translation) / scale - point)
                  for target, translation, point in zip(door, offset, socket["sill"]))
    bounds = socket["surround"]
    target = tuple(position + delta for position, delta in zip(bounds[:2], shift))
    for painting in (closed, opened, gate):
        patch = painting.crop(bounds)
        painting.paste(patch, target, patch_mask(patch.size, 22))

    def point_on_board(point):
        return tuple((value + delta) * scale + translation
                     for value, delta, translation in zip(point, shift, offset))

    left, top = point_on_board(socket["crop"][:2])
    right, bottom = point_on_board(socket["crop"][2:])
    shutter = {
        "crop": (2 * int(left // 2), 2 * int(top // 2), 2 * int(-(-right // 2)), 2 * int(-(-bottom // 2))),
        "aperture": [point_on_board(point) for point in socket["aperture"]],
    }
    keyhole = tuple(round(value - anchor) for value, anchor in zip(point_on_board(socket["keyhole"]), door))

    # Keep the populated map as the source for the shutter and terrain.
    populated = place_painting(closed, size, scale, offset, fill=layout["backdrop"])
    clean = closed.copy()
    replacement = Image.new("L", clean.size)
    draw = ImageDraw.Draw(replacement)
    for cutout in placement["pickups"]:
        draw.rectangle(cutout, fill=255)
    clean.paste(opened, (0, 0), replacement.filter(ImageFilter.GaussianBlur(5)))
    for bounds, sample in placement.get("portal_backing", ()):
        patch = clean.crop(sample)
        mask = Image.new("L", patch.size)
        ImageDraw.Draw(mask).ellipse((3, 3, patch.width - 4, patch.height - 4), fill=255)
        clean.paste(patch, tuple(bounds), mask.filter(ImageFilter.GaussianBlur(3)))
    clean = place_painting(clean, size, scale, offset, fill=layout["backdrop"])
    gate = place_painting(gate, size, scale, offset, fill=layout["backdrop"])
    logical_size = tuple(span // 2 for span in size)
    method = Image.Quantize.MAXCOVERAGE if placement.get("preserve_accent_colors") else Image.Quantize.MEDIANCUT
    palette = clean.resize(logical_size, Image.Resampling.BOX).quantize(
        colors=placement["terrain_colors"], method=method, dither=Image.Dither.NONE)

    def native_pixels(painting):
        logical = painting.resize(logical_size, Image.Resampling.BOX)
        return logical.quantize(palette=palette, dither=Image.Dither.NONE).convert("RGBA").resize(
            size, Image.Resampling.NEAREST)

    ground = palette.convert("RGBA").resize(size, Image.Resampling.NEAREST)
    frames = shutter_frames(native_pixels(populated), shutter, pixel_pitch=2)
    origin = shutter["crop"][:2]
    ground.paste(native_pixels(gate).crop(shutter["crop"]), origin, frames[0].getchannel("A"))
    return populated, ground, (frames, origin), keyhole


def save_composition(layout, ground, plates=None, pressed=False, destination=SOURCE, shutter=None,
                     origin=(MARGIN, MARGIN), painted_plates=()):
    biome = layout["biome"]
    anchors = {tile: (x, y) for y, row in enumerate(layout["rows"])
               for x, tile in enumerate(row) if tile in "EKBA12345"}
    composition = ground.copy()
    def anchor(cell):
        return tuple(start + coordinate * CELL + CELL // 2 for start, coordinate in zip(origin, cell))

    if plates is not None:
        composition.alpha_composite(plates)
    for cell, cels in zip(anchors_for(layout, "P"), painted_plates):
        width, height = cels[0].size
        place(composition, cels[int(pressed)], anchor(cell), (-width // 2 - 1, -height // 2 - 1))
    door_x, door_y = anchor(anchors["E"])
    door = (door_x, door_y + CELL // 2 - 8)
    if shutter is not None:
        panel, panel_origin = shutter
        place(composition, panel, panel_origin, (0, 0))
    else:
        state = "open" if pressed else ("locked" if "K" in anchors else "keyless")
        place(composition, texture(biome, "exit"), door, (-93, -120))
        place(composition, texture(biome, state), door, (-68, -94))
    if "K" in anchors and not pressed:
        key = Image.open(OUTPUT.parent / "key-exit-v2/key-pickup.png").convert("RGBA")
        place(composition, key, anchor(anchors["K"]), (-68, -94))
    if "1" in anchors and not pressed:
        forage = Image.open(OUTPUT.parent / "forage/sluice-forage-idle.png").convert("RGBA")
        for marker, index in zip("12345", (1, 0, 2, 3, 5)):
            if marker in anchors:
                x, y = index % 4 * 96, index // 4 * 96
                cel = forage.crop((x, y, x + 96, y + 96))
                place(composition, cel, anchor(anchors[marker]), (-48, -48))
    for marker, color in (("B", "#65d7f4"), ("A", "#f1ad58")):
        if marker in anchors:
            vortex = texture(biome, "vortex-surface")
            place(composition, vortex, center(anchors[marker]), (-82, -82))
            accent = Image.new("RGBA", (54, 54))
            ImageDraw.Draw(accent).arc((5, 9, 48, 44), 5, 327, fill=color, width=2)
            place(composition, accent.resize((108, 108), Image.Resampling.NEAREST),
                  center(anchors[marker]), (-54, -54))
    suffix = "-open" if pressed else ""
    composition.convert("RGB").save(destination / f"{layout['scene']}{suffix}.webp", lossless=True)


def foreground_mask(name, size, contour=None, exclude=None):
    contours = json.loads((UNIFORM / f"{name}-foreground.json").read_text())
    mask = Image.new("L", (size[0] // 2, size[1] // 2))
    draw = ImageDraw.Draw(mask)
    for label, points in contours.items():
        if label == exclude or (contour is not None and label != contour):
            continue
        draw.polygon([(x // 2, y // 2) for x, y in points], fill=255)
    return mask.resize(size, Image.Resampling.NEAREST)


def foreground_layer(name, ground, *, contour=None, exclude=None):
    """Extract foreground stone at its original position and 2px pitch."""
    mask = foreground_mask(name, ground.size, contour=contour, exclude=exclude)
    bounds = mask.getbbox()
    layer = ground.crop(bounds)
    layer.putalpha(mask.crop(bounds))
    return layer, bounds[:2]


def register(layout, ground, plate_layers, shutter=None, origin=(MARGIN, MARGIN), painted_plates=(),
             keyhole_offset=None):
    biome = layout["biome"]
    scene = layout["scene"]
    ground_path = f"res://game/sluice/art/biomes/{scene}-ground.png"
    ground.convert("RGB").save(OUTPUT / f"{scene}-ground.png", optimize=True)
    rows = ", ".join(json.dumps(row) for row in layout["rows"])
    backdrop = ", ".join(f"{channel / 255:.6g}" for channel in ImageColor.getrgb(layout["backdrop"]))
    node = layout["title"].replace(" ", "")
    has_pair = any("B" in row for row in layout["rows"])
    portal_setting = "bidirectional_vortices = true\n" if has_pair else ""
    growth_setting = f'fruit_growth = {layout["fruit_growth"]}\n' if "fruit_growth" in layout else ""
    fruit_setting = "single_map_fruit = true\n" if layout.get("single_map_fruit") else ""
    clearance = layout.get("exit_guide_clearance")
    guide_setting = f'exit_guide_clearance = Rect2({", ".join(map(str, clearance))})\n' if clearance else ""
    resources = ""
    foreground_node = ""
    depth = layout.get("depth_scenery")
    if "foreground" in layout:
        foreground, (left, top) = foreground_layer(layout["foreground"], ground,
                                                   exclude=depth["contour"] if depth else None)
        foreground_name = f"{scene}-foreground.png"
        foreground.save(OUTPUT / foreground_name, optimize=True)
        resources += (f'[ext_resource type="Texture2D" path="res://game/sluice/art/biomes/'
                      f'{foreground_name}" id="8"]\n')
        foreground_node = f"""
[node name="ForegroundScenery" type="Sprite2D" parent="Board"]
z_index = 1
position = Vector2({left - origin[0]}, {top - origin[1]})
texture = ExtResource("8")
centered = false
"""
    if depth:
        scenery, (left, top) = foreground_layer(layout["foreground"], ground, contour=depth["contour"])
        scenery_name = f"{scene}-depth-scenery.png"
        scenery.save(OUTPUT / scenery_name, optimize=True)
        resources += (f'[ext_resource type="Texture2D" path="res://game/sluice/art/biomes/'
                      f'{scenery_name}" id="9"]\n')
        foreground_node += f"""
[node name="DepthScenery" type="Sprite2D" parent="Board"]
position = Vector2({left - origin[0]}, {top - origin[1]})
texture = ExtResource("9")
centered = false
metadata/ground_y = {depth["ground_y"]}
"""
    plate_resources = ""
    plate_nodes = ""
    exit_resource = '[ext_resource type="PackedScene" path="res://game/sluice/play/sluice_court_exit.tscn" id="2"]'
    exit_node = '[node name="CourtExit" parent="Board" index="5" instance=ExtResource("2")]\n'
    if shutter is not None:
        frames, (left, top) = shutter
        width, height = frames[0].size
        atlas = Image.new("RGBA", (width * len(frames), height))
        for index, frame in enumerate(frames):
            atlas.paste(frame, (index * width, 0))
        atlas_name = f"{scene}-shutter.png"
        atlas.save(OUTPUT / atlas_name, optimize=True)
        atlas_id = "7" if keyhole_offset is not None else "2"
        atlas_resource = (f'[ext_resource type="Texture2D" path="res://game/sluice/art/biomes/'
                          f'{atlas_name}" id="{atlas_id}"]')
        painted_exit = f"""[node name="PaintedExit" type="Sprite2D" parent="Board"]
z_index = 1
position = Vector2({left - origin[0]}, {top - origin[1]})
texture = ExtResource("{atlas_id}")
centered = false
hframes = {len(frames)}
"""
        if keyhole_offset is None:
            exit_resource = atlas_resource
            exit_node = painted_exit
        else:
            resources += atlas_resource + "\n"
            exit_node += "\n" + painted_exit
            exit_node += f"metadata/keyhole_offset = Vector2({keyhole_offset[0]}, {keyhole_offset[1]})\n"
    if plate_layers or painted_plates:
        plate_anchors = anchors_for(layout, "P")
        if painted_plates:
            cels = painted_plates
        else:
            x, y = (a + b for a, b in zip(center(plate_anchors[0]), PLATE_OFFSET))
            width, height = PLATE_SIZE
            cels = [tuple(layer.crop((x, y, x + width, y + height)) for layer in plate_layers)]
        width, height = cels[0][0].size
        sheet = Image.new("RGBA", (width * 2, height * len(cels)))
        for row, states in enumerate(cels):
            for column, cel in enumerate(states):
                sheet.paste(cel, (column * width, row * height))
        sheet.save(OUTPUT / f"{scene}-plates.png", optimize=True)
        resources += (f'[ext_resource type="Texture2D" path="res://game/sluice/art/biomes/'
                      f'{scene}-plates.png" id="6"]\n')
        plate_nodes = '\n[node name="PressurePlates" type="Node2D" parent="Board" index="1"]\n'
        for index, (x, y) in enumerate(plate_anchors, 1):
            sprite_texture = 'ExtResource("6")'
            offset = ""
            if painted_plates:
                sprite_texture = f'SubResource("Plate{index}")'
                plate_resources += f'''
[sub_resource type="AtlasTexture" id="Plate{index}"]
atlas = ExtResource("6")
region = Rect2(0, {(index - 1) * height}, {width * 2}, {height})
'''
                offset = "offset = Vector2(-1, -1)\n"
            plate_nodes += f'''
[node name="Plate{index}" type="Sprite2D" parent="Board/PressurePlates"]
position = Vector2({x * CELL + CELL // 2}, {y * CELL + CELL // 2})
texture = {sprite_texture}
{offset}hframes = 2
'''
    ground_shading = "shader_parameter/painted_ground_overhang_shade = 0.0\n" if keyhole_offset is not None else ""
    load_steps = (7 + bool(plate_layers or painted_plates) + len(painted_plates)
                  + (keyhole_offset is not None) + bool(foreground_node) + bool(depth))
    (PLAY / f"{scene}.tscn").write_text(f"""[gd_scene load_steps={load_steps} format=3]

[ext_resource type="PackedScene" path="res://game/sluice/play/sluice_board.tscn" id="1"]
{exit_resource}
[ext_resource type="Resource" path="res://game/sluice/art/biomes/{biome}.tres" id="3"]
[ext_resource type="Shader" path="res://game/sluice/play/sluice_floor.gdshader" id="4"]
[ext_resource type="Texture2D" path="{ground_path}" id="5"]
{resources}
{plate_resources}
[sub_resource type="ShaderMaterial" id="ShaderMaterial_ground"]
resource_local_to_scene = true
shader = ExtResource("4")
shader_parameter/use_ground_painting = true
shader_parameter/ground_painting = ExtResource("5")
{ground_shading}shader_parameter/ground_painting_origin = Vector2(-{origin[0]}, -{origin[1]})
shader_parameter/ground_painting_backdrop = Color({backdrop}, 1)

[node name="Foxtrot{node}" instance=ExtResource("1")]
{portal_setting}extra_board_padding = Vector2i(88, 128)
biome = ExtResource("3")
{guide_setting}{growth_setting}{fruit_setting}map_rows = PackedStringArray({rows})

[node name="Floor" parent="." index="0"]
material = SubResource("ShaderMaterial_ground")
{plate_nodes}
{exit_node}{foreground_node}
[node name="Title" parent="." index="3"]
text = "sinaps · {layout["title"]}"
""", encoding="utf-8")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--register", action="store_true", help="Bake runtime ground and register scenes.")
    parser.add_argument("--scene", help="Compose only this scene.")
    args = parser.parse_args()
    placements = json.loads((UNIFORM / "placement.json").read_text())
    layouts = json.loads((SOURCE / "layouts.json").read_text())
    if args.scene and not any(layout["scene"] == args.scene for layout in layouts):
        parser.error(f"Unknown expansion scene: {args.scene}")
    for layout in layouts:
        if args.scene and layout["scene"] != args.scene:
            continue
        name = layout["scene"].removeprefix("sluice_")
        shutter = None
        keyhole_offset = None
        painted_plates = ()
        origin = (MARGIN, MARGIN)
        if layout.get("wide_painting"):
            destination = SOURCE / layout["painting_folder"]
            ground, shutter, painted_plates, origin = wide_temple_art(destination, layout)
        else:
            destination = DRAINWORKS if name == "switchyard" else UNIFORM
            populated, ground, shutter, keyhole_offset = registered_world(layout, name, placements[name])
            populated.save(destination / f"{name}-populated.webp", lossless=True)
            if "foreground" in layout:
                mask = foreground_mask(layout["foreground"], populated.size)
                tint = Image.new("RGB", populated.size, "#65c6cd")
                if depth := layout.get("depth_scenery"):
                    depth_mask = foreground_mask(layout["foreground"], populated.size, contour=depth["contour"])
                    tint.paste("#efb066", (0, 0, *populated.size), depth_mask)
                marked = Image.blend(populated.convert("RGB"), tint, 0.47)
                Image.composite(marked, populated.convert("RGB"), mask).save(
                    destination / f"{name}-foreground-review.webp", quality=90)
        anchors = anchors_for(layout, "P")
        plate_layers = [plate_layer(ground.size, anchors, pressed) for pressed in (False, True)] \
            if anchors and not painted_plates else []
        save_composition(layout, ground, plate_layers[0] if plate_layers else None,
                         destination=destination, shutter=(shutter[0][0], shutter[1]) if shutter else None,
                         origin=origin, painted_plates=painted_plates)
        if plate_layers or painted_plates or keyhole_offset is not None:
            save_composition(layout, ground, plate_layers[1] if plate_layers else None,
                             pressed=True, destination=destination,
                             shutter=(shutter[0][-1], shutter[1]) if shutter else None,
                             origin=origin, painted_plates=painted_plates)
        if args.register:
            register(layout, ground, plate_layers, shutter, origin, painted_plates, keyhole_offset)


if __name__ == "__main__":
    main()
