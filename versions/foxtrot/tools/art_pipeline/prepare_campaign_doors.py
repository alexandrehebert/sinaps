"""Register the painted campaign doors and their full-map keyhole designs."""

from PIL import Image, ImageChops, ImageDraw, ImageFilter

from prepare_sluice_terrain import OUTPUT, ROOT

SOURCE = ROOT / "art/source/campaign-scenery-v1"
SHUTTER_SOURCE = ROOT / "art/source/campaign-shutters-v1"
KEYHOLE_SOURCE = ROOT / "art/source/campaign-keyholes-v1"
FULL_MAPS = ROOT / "art/source/full-maps"
FRAME_SIZE = (186, 142)
SHUTTER_RECT = (25, 26, 161, 170)
SHUTTER_SIZE = (136, 144)
KEYHOLE_SIZE = (21, 21)
KEYHOLE_ORIGIN = (58, 56)

# The cut line, round part of the keyway, and registered size of each generated fitting.
KEYHOLES = {
    "desert": ([(757, 217), (760, 210), (765, 207), (773, 207), (777, 213), (779, 221),
                (776, 228), (776, 237), (760, 237), (760, 228), (757, 225)],
               (767, 220), (13, 17)),
    "snow": ([(1038, 214), (1043, 210), (1048, 207), (1056, 207), (1062, 211),
              (1066, 217), (1066, 227), (1063, 232), (1058, 236), (1046, 236),
              (1041, 233), (1038, 228)], (1052, 220), (17, 17)),
    "volcanic": ([(762, 977), (767, 973), (772, 975), (781, 975), (786, 973),
                  (790, 977), (789, 983), (785, 990), (782, 990), (780, 988),
                  (772, 988), (768, 990), (765, 989), (765, 984), (762, 981)],
                 (776, 980), (19, 13)),
}

# Source coordinates trace the masonry or ice perimeter and the dark doorway in the map.
DOORS = {
    "desert": {
        # The reference footing is at source row 259, which lands at row 230 after the ground bake.
        "map_contact": (680, 222),
        "shutter_crop": (733, 197, 802, 278),
        "opening_bounds": (727, 153, 812, 259),
        "frame": [(655, 259), (656, 248), (662, 237), (675, 230), (680, 220),
                  (680, 155), (674, 155), (674, 139), (683, 137), (683, 127),
                  (704, 127), (706, 114), (731, 114), (733, 101), (803, 101),
                  (806, 114), (828, 114), (835, 124), (851, 124), (862, 135),
                  (868, 138), (868, 155), (859, 158), (859, 224), (866, 229),
                  (867, 236), (878, 245), (882, 259)],
        "opening": [(727, 264), (727, 193), (729, 181), (734, 171), (742, 164),
                    (752, 158), (762, 153), (778, 153), (790, 156), (801, 163),
                    (807, 172), (811, 184), (812, 196), (812, 264)],
        "glow_bands": [(738, 104, 802, 107), (711, 116, 827, 119), (682, 140, 861, 142)],
    },
    "snow": {
        "map_contact": (920, 223),
        "shutter_crop": (1017, 182, 1086, 264),
        "opening_bounds": (1013, 135, 1096, 239),
        "frame": [(933, 233), (940, 221), (945, 208), (952, 202), (956, 203),
                  (957, 171), (965, 160), (971, 142), (974, 111), (977, 91),
                  (983, 94), (994, 110), (1008, 87), (1017, 65), (1032, 94),
                  (1044, 83), (1054, 74), (1068, 86), (1081, 95), (1095, 65),
                  (1109, 100), (1120, 110), (1134, 93), (1138, 102),
                  (1140, 146), (1146, 155), (1155, 162), (1155, 203),
                  (1164, 206), (1172, 217), (1178, 232), (1169, 239),
                  (1096, 241), (1020, 241), (949, 238)],
        "opening": [(1013, 245), (1013, 174), (1014, 163), (1018, 154), (1025, 146),
                    (1035, 140), (1045, 136), (1054, 135), (1066, 136),
                    (1077, 142), (1085, 149), (1092, 158), (1095, 169),
                    (1096, 178), (1096, 245)],
        "glow_bands": [(1040, 97, 1068, 120)],
    },
}


def polygon_mask(size, outline):
    mask = Image.new("L", size)
    ImageDraw.Draw(mask).polygon(outline, fill=255)
    return mask


def register_keyhole(biome):
    outline, anchor, size = KEYHOLES[biome]
    with Image.open(KEYHOLE_SOURCE / f"{biome}.png") as full_map:
        mask = polygon_mask(full_map.size, outline)
        left, top, right, bottom = mask.getbbox()
        bounds = (left, top, right, bottom)
        fitting = full_map.convert("RGB").crop(bounds).resize(size, Image.Resampling.NEAREST)
        fitting = fitting.quantize(colors=18, dither=Image.Dither.NONE).convert("RGBA")
        fitting.putalpha(mask.crop(bounds).resize(size, Image.Resampling.NEAREST))
    x = 10 - round((anchor[0] - left) * size[0] / (right - left))
    y = 10 - round((anchor[1] - top) * size[1] / (bottom - top))
    socket = Image.new("RGBA", KEYHOLE_SIZE)
    socket.alpha_composite(fitting, (x, y))
    socket.save(KEYHOLE_SOURCE / f"{biome}-registered-keyhole.png", optimize=True)

    # On a locked approach, light just the cut bevel so the dark keyway remains visible.
    alpha = socket.getchannel("A")
    rim = ImageChops.subtract(alpha, alpha.filter(ImageFilter.MinFilter(3)))
    warning = Image.new("RGBA", KEYHOLE_SIZE, (255, 103, 67))
    warning.putalpha(rim.point(lambda value: round(value * 0.78)))
    warning.save(OUTPUT / f"{biome}-keyhole-warning.png", optimize=True)
    return socket


def register_shutter(biome, layout, socket):
    with Image.open(SHUTTER_SOURCE / f"{biome}.png") as full_map:
        slab = full_map.convert("RGB").crop(layout["shutter_crop"])
    slab = slab.resize((64, 78), Image.Resampling.NEAREST)
    slab = slab.quantize(colors=28, dither=Image.Dither.NONE).convert("RGB")
    face = Image.new("RGB", SHUTTER_SIZE, slab.getpixel((32, 76)))
    face.paste(slab, (36, 27))
    keyed = face.convert("RGBA")
    keyed.alpha_composite(socket, KEYHOLE_ORIGIN)
    keyed = keyed.convert("RGB")

    atlas = Image.new("RGB", (SHUTTER_SIZE[0] * 2, SHUTTER_SIZE[1]))
    atlas.paste(keyed, (0, 0))
    atlas.paste(face, (SHUTTER_SIZE[0], 0))
    atlas.save(SHUTTER_SOURCE / f"{biome}-registered-faces.png", optimize=True)
    return keyed


def bake_door(biome, painting, layout, socket):
    left, top, right, bottom = layout["opening_bounds"]
    # Center the one-cell mouth on the shared key socket and place the feet at the ground seam.
    step_x = (right - left) / 62
    step_y = (bottom - top) / 74
    affine = (step_x, 0, left - 62 * step_x, 0, step_y, top - 54 * step_y)

    paint = painting.transform(FRAME_SIZE, Image.Transform.AFFINE, affine, Image.Resampling.NEAREST)
    outline = polygon_mask(painting.size, layout["frame"])
    passage = polygon_mask(painting.size, layout["opening"])
    passage = ImageChops.multiply(passage, outline)
    solid = ImageChops.subtract(outline, passage)
    solid = solid.transform(FRAME_SIZE, Image.Transform.AFFINE, affine, Image.Resampling.NEAREST)
    passage = passage.transform(FRAME_SIZE, Image.Transform.AFFINE, affine, Image.Resampling.NEAREST)

    frame = paint.quantize(colors=36, dither=Image.Dither.NONE).convert("RGBA")
    frame.putalpha(solid)
    frame.save(OUTPUT / f"{biome}-exit.png", optimize=True)

    shadow = Image.new("RGBA", FRAME_SIZE, "white")
    shadow.putalpha(solid)
    shadow.save(OUTPUT / f"{biome}-exit-shadow.png", optimize=True)

    recess = paint.convert("RGBA")
    recess.putalpha(passage)
    recess = recess.crop(SHUTTER_RECT)
    recess.save(OUTPUT / f"{biome}-open.png", optimize=True)

    glow = Image.new("L", painting.size)
    draw = ImageDraw.Draw(glow)
    for region in layout["glow_bands"]:
        draw.rectangle(region, fill=220)
    if biome == "snow":
        # Select the approved snowflake paint inside the crest, rather than drawing a second symbol.
        bright = painting.convert("L").point(lambda value: 255 if value >= 194 else 0)
        glow = ImageChops.multiply(glow, bright)
    glow = glow.transform(FRAME_SIZE, Image.Transform.AFFINE, affine, Image.Resampling.NEAREST)
    crest = Image.new("RGBA", FRAME_SIZE, "white")
    crest.putalpha(ImageChops.multiply(glow, solid))
    crest.save(OUTPUT / f"{biome}-exit-glow.png", optimize=True)

    with Image.open(OUTPUT / f"{biome}-campaign-ground.png") as ground:
        composition = ground.convert("RGBA")
    with Image.open(OUTPUT.parent / "key-exit-v2/door-shutter-shadow.png") as shadow_sheet:
        panel = shadow_sheet.getchannel("A").crop((0, 0, *SHUTTER_SIZE)).point(
            lambda alpha: 255 if alpha > 127 else 0
        )
    shutter = register_shutter(biome, layout, socket)
    panel = ImageChops.multiply(panel, recess.getchannel("A"))
    closed_recess = recess.copy()
    closed_recess.paste(shutter, mask=panel)
    x, y = layout["map_contact"]
    composition.alpha_composite(frame, (x - 93, y - 120))
    composition.alpha_composite(closed_recess, (x - 68, y - 94))
    composition.convert("RGB").save(FULL_MAPS / f"{biome}.png", optimize=True)


def main():
    sockets = {biome: register_keyhole(biome) for biome in KEYHOLES}
    for biome, layout in DOORS.items():
        with Image.open(SOURCE / f"{biome}-concept.png") as source:
            bake_door(biome, source.convert("RGB"), layout, sockets[biome])
    print("Registered the campaign doors and keyholes from the full-map artwork.")


if __name__ == "__main__":
    main()
