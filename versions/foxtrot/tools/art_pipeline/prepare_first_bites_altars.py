"""Register the full-map altar artwork and bake the runtime atlas."""
from PIL import Image, ImageDraw, ImageFilter

from prepare_first_bites_expanded import MAPS, ROOT, SOURCE as CLEARING, edge_paint

SOURCE = MAPS / "first-bites-moss-altars-v1"
OUTPUT = ROOT / "game/sluice/art/biomes/forest-moss-altars.png"
CEL_SIZE = 184
CROP_SIZE = (240, 112)
ALTAR_SCALE = 0.8
# Registered fruit anchors on the native-sized reference, in atlas order.
ANCHORS = ((680, 586), (494, 400), (866, 462))
# The live fruit is raised by the height of the stone tread.
FRUIT_LIFT = 8
FRUIT_CELL = 96

# Trace each stone and its moss fringe in fruit atlas order (apple, berries, pear).
CUTS = (
    ((658, 644), [(-7, 61), (9, 55), (23, 39), (39, 28), (57, 23), (74, 16),
                  (108, 12), (136, 14), (155, 20), (177, 26), (187, 35), (196, 48),
                  (208, 58), (215, 65), (199, 76), (178, 77), (169, 84), (151, 83),
                  (141, 91), (112, 94), (84, 93), (74, 88), (57, 88), (39, 99),
                  (23, 96), (16, 87), (1, 84), (-8, 76)]),
    ((441, 430), [(-7, 60), (11, 52), (24, 35), (38, 31), (47, 24), (68, 22),
                  (83, 14), (106, 13), (133, 16), (153, 22), (170, 26), (182, 34),
                  (192, 47), (207, 61), (192, 67), (184, 75), (161, 81), (144, 81),
                  (139, 89), (114, 92), (86, 90), (73, 84), (62, 83), (48, 91),
                  (34, 86), (17, 85), (7, 78), (-7, 77)]),
    ((872, 502), [(-7, 62), (13, 51), (17, 34), (36, 27), (50, 18), (65, 18),
                  (84, 13), (103, 12), (126, 13), (149, 20), (165, 25), (178, 33),
                  (190, 45), (196, 55), (212, 62), (202, 73), (182, 74), (170, 84),
                  (148, 85), (138, 91), (114, 93), (86, 91), (75, 84), (58, 86),
                  (42, 91), (28, 86), (10, 86), (-5, 76)]),
)


def main():
    with Image.open(SOURCE / "reference.png") as reference, Image.open(SOURCE / "clean-plate.png") as plate:
        # The generation has a larger canvas than the registered gameplay map.
        # Match the full map's scale before restoring its 2 × 2 pixel grid.
        map_scale = reference.width / plate.width
        half_size = tuple(round(pixels * map_scale * ALTAR_SCALE / 2) for pixels in CROP_SIZE)
        native_size = tuple(pixels * 2 for pixels in half_size)
        layers = []
        for ((x, y), outline), (anchor_x, anchor_y) in zip(CUTS, ANCHORS):
            left = x - 8
            stone = plate.crop((left, y, left + CROP_SIZE[0], y + CROP_SIZE[1])).convert("RGBA")
            alpha = Image.new("L", stone.size)
            ImageDraw.Draw(alpha).polygon([(px + 8, py) for px, py in outline], fill=255)
            stone.putalpha(alpha.filter(ImageFilter.GaussianBlur(4.0)))
            stone = stone.resize(half_size, Image.Resampling.BOX)
            stone.putalpha(stone.getchannel("A").point(lambda a: a if a >= 22 else 0))
            stone = stone.resize(native_size, Image.Resampling.NEAREST)
            offset_x = round((left * map_scale - anchor_x) * ALTAR_SCALE / 2) * 2
            offset_y = round(((y * map_scale - anchor_y) * ALTAR_SCALE - FRUIT_LIFT) / 2) * 2
            layers.append((stone, offset_x, offset_y))

    ground = Image.open(MAPS / "forest-soft-wind-recessed-closed.png").convert("RGBA")
    edge = edge_paint(Image.open(CLEARING / "generated.png").convert("RGB"), ground.size)
    composition = Image.alpha_composite(ground, edge)
    fruit = Image.open(ROOT / "game/sluice/art/forage/sluice-forage-idle.png").convert("RGBA")
    for index, ((stone, offset_x, offset_y), (anchor_x, anchor_y)) in enumerate(zip(layers, ANCHORS)):
        composition.alpha_composite(stone, (anchor_x + offset_x, anchor_y + offset_y))
        item = fruit.crop((index * FRUIT_CELL, 0, (index + 1) * FRUIT_CELL, FRUIT_CELL))
        composition.alpha_composite(item, (anchor_x - FRUIT_CELL // 2, anchor_y - FRUIT_CELL // 2 - FRUIT_LIFT))
    composition.convert("RGB").save(SOURCE / "registered.webp", lossless=True)

    atlas = Image.new("RGBA", (len(layers) * CEL_SIZE, CEL_SIZE))
    for index, (stone, offset_x, offset_y) in enumerate(layers):
        atlas.paste(stone, (index * CEL_SIZE + CEL_SIZE // 2 + offset_x, CEL_SIZE // 2 + offset_y))
    atlas.save(OUTPUT, optimize=True)


if __name__ == "__main__":
    main()
