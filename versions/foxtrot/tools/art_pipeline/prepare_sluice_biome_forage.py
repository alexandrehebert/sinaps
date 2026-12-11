"""Draw the biome forage at native pitch and extend the registered v2 atlases."""

from pathlib import Path

from PIL import Image, ImageColor, ImageDraw

from prepare_sluice_forage_entrances import empty, pose, FRAMES
from prepare_sluice_forage_reactions import crushed, crumb_pixels, pixel_out, PIXEL_FRAMES
from prepare_sluice_forage_v2 import CEL_SIZE, SHADOW_SIZE, food_shadow, native_cel, shadow_cel

ART = Path(__file__).resolve().parents[2] / "game/sluice/art"
OUTPUT = ART / "forage"
INK = "#34242c"
LEAF = ("#3d562e", "#698139", "#a4b75a")
CREAM = ("#ac7847", "#e2b577", "#ffe4ae")

# Rows follow Item in sluice_forage_catalog.gd, beginning after the three insects.
# Each drawing has separate shade, midtone, and highlight paint.
FOOD = (
    ("green apple", "apple", ("#526427", "#8cae36", "#e0df75")),
    ("lingonberries", "berries", ("#7e2639", "#c84455", "#ffd8aa")),
    ("cloudberries", "berries", ("#985621", "#e99b31", "#ffe2a0")),
    ("chanterelle", "chanterelle", ("#935124", "#dc912d", "#ffdb81")),
    ("oyster mushroom", "oyster", ("#625879", "#a89db0", "#f3d7b9")),
    ("red prickly pear", "cactus", ("#7a244a", "#c64364", "#f7b48e")),
    ("dates", "dates", ("#612d25", "#ad592e", "#e6a15e")),
    ("golden dates", "dates", ("#855025", "#d69233", "#ffdc93")),
    ("agave pod", "agave", ("#2c5450", "#4a8980", "#a2c79d")),
    ("pine nuts", "nuts", CREAM),
    ("morel", "morel", ("#633925", "#a46537", "#e1ac76")),
    ("purple sweet potato", "tuber", ("#612843", "#9e4660", "#eb9f8c")),
    ("golden sweet potato", "tuber", ("#85372c", "#c16536", "#f3a861")),
    ("pretzel", "pretzel", ("#71351d", "#bf6927", "#f6b970")),
    ("dumpling", "dumpling", ("#ac7349", "#eac492", "#fff1cb")),
    ("sesame bun", "bun", ("#8c481f", "#d28a38", "#ffd397")),
    ("mussel", "mussel", ("#34304e", "#5f638d", "#aab2c8")),
    ("scallop", "scallop", ("#985969", "#da9b99", "#ffe0ba")),
    ("sea grapes", "kelp", ("#254e45", "#478c66", "#ace292")),
    ("shrimp", "shrimp", ("#9b4138", "#e87960", "#ffd4ad")),
    ("mango", "mango", ("#994138", "#e68b31", "#ffdb69")),
    ("rambutan", "rambutan", ("#742b49", "#c24957", "#f2aa78")),
    ("bananas", "bananas", ("#957128", "#dabb45", "#fff099")),
    ("pomegranate", "pomegranate", ("#762335", "#b73d48", "#ffc192")),
    ("green mussel", "mussel", ("#2d4e40", "#559771", "#b8d48a")),
    ("salmon roe", "roe", ("#a8412f", "#ec7841", "#ffdda1")),
    ("sea lettuce", "sea lettuce", ("#264c46", "#54895b", "#abe093")),
)


class Painting:
    def __init__(self):
        self.image = Image.new("RGBA", (48, 48))
        self.draw = ImageDraw.Draw(self.image)

    def round(self, bounds, colors):
        """Paint an upper-left bevel and a broad shaded lower-right edge."""
        x, y, r, b = bounds
        shade, base, light = colors
        self.draw.ellipse(bounds, fill=INK)
        self.draw.ellipse((x + 1, y + 1, r - 1, b - 1), fill=shade)
        self.draw.ellipse((x + 1, y + 1, r - 3, b - 3), fill=base)
        self.draw.arc((x + 2, y + 2, r - 4, b - 4), 202, 274, fill=light, width=2)

    def shape(self, outline, face, colors):
        shade, base, _ = colors
        self.draw.polygon(outline, fill=shade, outline=INK)
        self.draw.polygon(face, fill=base)

    def leaf(self, coordinates):
        start, top, tip, bottom = coordinates
        self.draw.polygon(coordinates, fill=LEAF[0], outline=INK)
        self.draw.polygon((start, top, tip), fill=LEAF[1])
        self.draw.line((start, tip), fill=LEAF[2])

    def sprite(self):
        image = self.image.resize((CEL_SIZE, CEL_SIZE), Image.Resampling.NEAREST)
        return native_cel(image, image.size)


def paint(kind, colors):
    art = Painting()
    d = art.draw
    shade, base, light = colors
    round_form, shape, leaf = art.round, art.shape, art.leaf

    if kind in ("apple", "mango", "pomegranate", "rambutan", "cactus"):
        if kind == "apple":
            d.line(((24, 18), (24, 11), (27, 9)), fill="#916039", width=2)
            leaf(((24, 13), (29, 7), (37, 8), (32, 13)))
            shape(((10, 22), (13, 17), (19, 14), (24, 16), (30, 14), (36, 18),
                   (38, 26), (35, 33), (30, 37), (25, 36), (20, 37), (14, 34), (10, 28)),
                  ((11, 22), (15, 18), (19, 16), (24, 18), (30, 16), (35, 19),
                   (35, 27), (31, 32), (25, 34), (17, 33), (12, 28)), colors)
            d.line(((14, 23), (17, 20), (20, 19)), fill=light, width=2)
            d.line(((24, 17), (29, 17), (31, 16)), fill=shade)
        elif kind == "mango":
            leaf(((22, 15), (17, 8), (9, 9), (14, 13)))
            shape(((20, 13), (29, 11), (36, 15), (39, 22), (37, 29), (30, 35),
                   (15, 37), (10, 34), (10, 28), (15, 24), (16, 18)),
                  ((21, 15), (29, 13), (35, 17), (36, 24), (30, 30), (21, 34),
                   (13, 34), (12, 30), (18, 24), (18, 19)), colors)
            d.polygon(((21, 18), (29, 14), (27, 18), (22, 20), (19, 26), (18, 23)), fill=light)
        else:
            round_form((11, 13, 37, 37), colors)
            if kind == "pomegranate":
                shape(((21, 15), (17, 8), (22, 10), (25, 6), (27, 10), (32, 8), (29, 15)),
                      ((21, 12), (25, 9), (27, 12), (30, 11), (28, 14), (22, 14)), colors)
                d.line(((18, 23), (21, 20), (24, 20)), fill=light, width=2)
                d.line(((28, 28), (31, 24), (32, 21)), fill=shade)
            elif kind == "cactus":
                for x, y in ((15, 23), (19, 29), (21, 15), (26, 22), (28, 32), (33, 26), (32, 17)):
                    d.line(((x - 1, y + 1), (x, y - 2)), fill="#ffe0a4")
                    d.point((x, y + 1), fill=shade)
                leaf(((26, 15), (26, 9), (31, 8), (30, 14)))
            else:
                for x, y, dx, dy in ((11, 24, -5, -2), (12, 19, -4, -4), (15, 15, -2, -5),
                                      (20, 14, -1, -6), (25, 14, 1, -6), (30, 15, 3, -5),
                                      (34, 17, 5, -4), (36, 22, 5, -2), (36, 27, 5, 1),
                                      (33, 32, 5, 3), (28, 36, 3, 4), (21, 36, 0, 4),
                                      (16, 34, -3, 4), (12, 30, -5, 2), (22, 22, -2, -4),
                                      (29, 24, 3, -3), (20, 29, -3, 1), (29, 31, 2, 1)):
                    tip = (x + dx, y + dy)
                    d.line(((x, y), tip), fill=shade, width=2)
                    d.point(tip, fill=light)
    elif kind in ("berries", "dates", "kelp", "nuts", "roe"):
        if kind not in ("nuts", "roe"):
            d.line(((12, 28), (22, 23), (25, 17), (26, 9), (32, 6)), fill=LEAF[0], width=3)
            leaf(((25, 18), (26, 11), (35, 9), (32, 15)))
        if kind == "berries":
            for box in ((12, 19, 24, 30), (24, 16, 35, 27), (21, 23, 32, 35),
                        (9, 25, 21, 35), (30, 26, 39, 37), (17, 28, 28, 39)):
                round_form(box, colors)
                x, y, r, b = box
                d.line(((r - 4, b - 3), (r - 2, b - 4)), fill=shade)
        elif kind == "roe":
            for box in ((10, 22, 21, 33), (19, 15, 30, 26), (28, 20, 39, 31),
                        (14, 28, 25, 39), (23, 25, 34, 37), (20, 21, 29, 31)):
                round_form(box, colors)
        elif kind == "dates":
            for box in ((11, 16, 23, 34), (25, 15, 36, 32), (19, 21, 32, 40)):
                round_form(box, colors)
                x, y, r, b = box
                d.line(((x + 5, y + 6), (x + 4, y + 11), (x + 5, b - 4)), fill=shade)
                d.line(((x + 8, y + 9), (x + 9, b - 5)), fill=base)
        elif kind == "nuts":
            for x, y in ((26, 9), (10, 16), (25, 23), (14, 26)):
                shape(((x, y + 3), (x + 4, y), (x + 9, y + 2), (x + 13, y + 10),
                       (x + 12, y + 14), (x + 8, y + 15), (x + 4, y + 12)),
                      ((x + 1, y + 3), (x + 5, y + 1), (x + 8, y + 4),
                       (x + 11, y + 11), (x + 7, y + 13), (x + 4, y + 10)), colors)
                d.line(((x + 3, y + 4), (x + 5, y + 7)), fill=light, width=2)
        else:
            for x, y, size in ((15, 16, 7), (22, 16, 7), (29, 19, 6), (11, 22, 7),
                               (18, 22, 8), (25, 24, 8), (32, 25, 6), (12, 28, 7),
                               (19, 30, 8), (26, 32, 7), (16, 34, 6)):
                round_form((x, y, x + size, y + size), colors)
    elif kind in ("chanterelle", "oyster", "morel"):
        if kind == "oyster":
            for x, y in ((15, 9), (7, 15), (19, 20)):
                shape(((x, y + 10), (x + 4, y + 5), (x + 12, y + 2), (x + 19, y + 3),
                       (x + 23, y + 7), (x + 21, y + 12), (x + 14, y + 16), (x + 7, y + 17)),
                      ((x + 2, y + 10), (x + 7, y + 5), (x + 15, y + 4),
                       (x + 19, y + 5), (x + 20, y + 8), (x + 12, y + 12), (x + 6, y + 13)), colors)
                for dx, dy in ((11, 6), (15, 7), (17, 10), (14, 13)):
                    d.line(((x + 6, y + 13), (x + dx, y + dy)), fill=light)
        elif kind == "morel":
            shape(((20, 23), (30, 24), (28, 32), (29, 39), (23, 41), (17, 38), (20, 31)),
                  ((21, 26), (26, 26), (25, 35), (26, 38), (20, 38), (19, 36)), CREAM)
            shape(((13, 21), (15, 14), (20, 7), (24, 6), (29, 9), (34, 16),
                   (36, 25), (33, 30), (23, 32), (16, 28)),
                  ((15, 21), (18, 13), (23, 8), (29, 11), (32, 18),
                   (33, 26), (29, 29), (23, 30), (17, 27)), colors)
            for x, y in ((22, 11), (26, 14), (19, 16), (23, 20), (29, 20), (18, 23), (26, 26)):
                d.polygon(((x - 2, y), (x, y - 2), (x + 3, y), (x + 2, y + 3), (x - 1, y + 3)),
                          fill=shade)
                d.line(((x - 1, y + 3), (x + 2, y + 3)), fill=light)
        else:
            shape(((15, 13), (20, 21), (25, 25), (29, 19), (34, 19), (33, 26), (27, 32),
                   (26, 38), (21, 40), (17, 37), (19, 29), (14, 25), (9, 17)),
                  ((13, 16), (18, 20), (22, 28), (27, 26), (32, 21), (30, 27),
                   (24, 31), (23, 37), (19, 38), (21, 29), (17, 25)), colors)
            for x, y in ((13, 16), (16, 19), (30, 22), (34, 19)):
                d.line(((x, y), (x + (4 if x < 20 else -6), y + 8)), fill=light)
            shape(((7, 14), (10, 10), (16, 10), (20, 8), (26, 12), (29, 16), (25, 20),
                   (19, 19), (14, 22), (8, 19)),
                  ((8, 14), (11, 12), (16, 12), (20, 10), (26, 14), (26, 17),
                   (20, 17), (14, 19), (9, 17)), colors)
            d.line(((10, 14), (15, 14), (20, 12), (23, 13)), fill=light)
            round_form((26, 14, 40, 24), colors)
    elif kind in ("agave", "tuber"):
        if kind == "agave":
            leaf(((22, 32), (11, 20), (9, 10), (19, 21)))
            leaf(((24, 36), (33, 21), (39, 16), (35, 28)))
            shape(((17, 27), (17, 18), (21, 10), (27, 8), (32, 13), (32, 23), (28, 34),
                   (20, 39), (16, 37)),
                  ((19, 26), (19, 18), (23, 11), (27, 10), (30, 14), (29, 23), (25, 33),
                   (19, 37), (18, 35)), colors)
            for y in (14, 20, 26, 32):
                x = 24 - (y - 18) // 5
                d.line(((x - 4, y), (x, y + 3), (x + 5, y)), fill=light)
        else:
            shape(((8, 31), (9, 27), (15, 23), (18, 16), (24, 11), (30, 10), (37, 13),
                   (40, 18), (37, 22), (31, 25), (29, 31), (23, 36), (15, 38)),
                  ((10, 30), (16, 25), (20, 17), (25, 13), (30, 12), (36, 15),
                   (37, 18), (29, 23), (26, 30), (21, 34), (14, 35)), colors)
            d.line(((19, 23), (22, 17), (27, 15), (30, 15)), fill=light, width=2)
            for x, y in ((14, 29), (23, 27), (28, 19), (33, 18), (19, 32)):
                d.line(((x, y), (x + 2, y + 1)), fill=shade)
    elif kind == "pretzel":
        loop = ((23, 28), (28, 24), (31, 19), (30, 15), (28, 14), (24, 15),
                (16, 21), (13, 25), (13, 28), (15, 32), (20, 33), (28, 33),
                (33, 31), (36, 28), (35, 24), (32, 21), (23, 15), (20, 14),
                (16, 15), (15, 18), (15, 21), (19, 25), (25, 29))
        for width, color, lift in ((6, INK, 0), (4, shade, 0), (3, base, -1)):
            d.line(tuple((x, y + lift) for x, y in loop), fill=color, width=width, joint="curve")
        for x, y in ((16, 17), (18, 21), (19, 30), (27, 30), (32, 26), (28, 16), (24, 25)):
            d.line(((x, y), (x + 1, y)), fill=light)
    elif kind in ("dumpling", "bun"):
        if kind == "bun":
            round_form((8, 14, 40, 36), colors)
            d.arc((11, 18, 36, 33), 5, 173, fill=CREAM[0], width=2)
            for x, y, dx in ((15, 20, 1), (20, 17, 0), (24, 20, -1), (29, 18, 1),
                             (33, 22, 1), (20, 23, -1), (12, 24, 1), (27, 24, 0)):
                d.line(((x, y), (x + dx, y + 1)), fill=light)
        else:
            shape(((7, 29), (10, 24), (15, 22), (16, 18), (21, 17), (23, 13), (28, 14),
                   (31, 17), (35, 18), (36, 22), (40, 25), (40, 31), (36, 36), (14, 37), (8, 34)),
                  ((9, 28), (15, 24), (18, 20), (23, 19), (25, 15), (30, 18), (34, 20),
                   (34, 24), (38, 27), (35, 31), (26, 35), (14, 35), (9, 32)), colors)
            for x, y in ((16, 25), (20, 22), (25, 18), (30, 21), (34, 25)):
                d.line(((x, y), (x + 2, y + 3), (x + 2, y + 5)), fill=shade)
                d.line(((x - 1, y + 1), (x, y + 3), (x, y + 5)), fill=light)
    elif kind in ("mussel", "scallop", "shrimp"):
        if kind == "mussel":
            shape(((9, 35), (10, 26), (18, 15), (30, 9), (37, 11), (41, 16),
                   (39, 25), (30, 33), (18, 39), (10, 39)),
                  ((11, 34), (12, 27), (20, 17), (31, 11), (36, 13), (37, 17),
                   (34, 25), (28, 30), (17, 36), (12, 36)), colors)
            d.line(((12, 33), (18, 24), (27, 18), (35, 16), (38, 18)), fill=light, width=2)
            d.line(((16, 35), (23, 29), (32, 25), (37, 21)), fill=shade)
            d.line(((16, 37), (24, 35), (34, 29)), fill=CREAM[0])
        elif kind == "scallop":
            shape(((15, 35), (11, 30), (7, 22), (9, 16), (12, 15), (15, 11),
                   (20, 11), (24, 8), (28, 10), (32, 10), (36, 14), (39, 15),
                   (42, 21), (38, 29), (33, 35), (29, 38), (20, 38)),
                  ((15, 33), (9, 22), (11, 17), (15, 16), (17, 13), (21, 13),
                   (24, 10), (29, 12), (32, 12), (36, 16), (39, 20), (36, 28), (31, 33),
                   (27, 36), (21, 36)), colors)
            for x, y in ((11, 19), (17, 14), (24, 12), (31, 14), (37, 18)):
                d.line(((x, y), ((x + 24) // 2, (y + 32) // 2), (24, 34)), fill=light, width=2)
            d.line(((20, 36), (28, 36)), fill=shade, width=2)
        else:
            d.line(((16, 20), (9, 15), (5, 17)), fill=base)
            d.line(((17, 18), (11, 11), (5, 11)), fill=light)
            shape(((11, 22), (16, 14), (24, 11), (33, 13), (38, 19), (39, 26), (36, 32),
                   (30, 36), (25, 36), (18, 40), (18, 35), (13, 34), (18, 30), (25, 31),
                   (30, 28), (31, 23), (28, 20), (23, 20), (20, 24)),
                  ((14, 21), (18, 15), (24, 13), (32, 15), (36, 20), (37, 25), (33, 31),
                   (27, 34), (20, 37), (20, 33), (26, 33), (32, 29), (33, 22),
                   (29, 18), (23, 18), (18, 22)), colors)
            for points in (((24, 13), (24, 18)), ((31, 15), (29, 19)), ((36, 20), (33, 23)),
                           ((36, 26), (33, 26)), ((33, 31), (30, 30)), ((27, 34), (26, 32))):
                d.line(points, fill=light)
            d.rectangle((17, 18, 18, 19), fill=INK)
    elif kind == "sea lettuce":
        shape(((23, 38), (17, 35), (12, 31), (8, 30), (6, 26), (8, 22), (13, 21), (12, 17),
               (8, 14), (10, 10), (15, 9), (20, 12), (21, 7), (27, 5), (32, 7), (31, 13),
               (36, 12), (40, 14), (41, 19), (38, 23), (42, 26), (40, 31), (35, 33), (30, 33),
               (28, 36)),
              ((23, 36), (19, 32), (10, 29), (8, 26), (10, 24), (15, 22), (14, 16),
               (10, 14), (12, 11), (15, 11), (21, 15), (23, 9), (27, 7), (30, 9), (29, 16),
               (36, 14), (39, 16), (39, 19), (35, 24), (40, 27), (38, 29), (33, 31),
               (28, 31), (25, 35)), colors)
        for edge in (((11, 12), (16, 14), (20, 20), (23, 34)),
                     ((26, 10), (25, 16), (25, 25), (23, 34)),
                     ((36, 16), (33, 21), (28, 27), (23, 34)),
                     ((12, 26), (18, 26), (23, 34))):
            d.line(edge, fill=light)
    elif kind == "bananas":
        for x, y in ((6, 11), (8, 16), (10, 21)):
            shape(((x, y + 3), (x + 3, y + 1), (x + 6, y + 7), (x + 14, y + 10),
                   (x + 22, y + 8), (x + 28, y + 2), (x + 30, y + 3), (x + 28, y + 11),
                   (x + 22, y + 17), (x + 14, y + 18), (x + 6, y + 15), (x + 2, y + 10)),
                  ((x + 2, y + 4), (x + 5, y + 8), (x + 14, y + 12), (x + 22, y + 10),
                   (x + 28, y + 5), (x + 26, y + 11), (x + 21, y + 15), (x + 13, y + 16),
                   (x + 6, y + 13)), colors)
            d.line(((x + 7, y + 11), (x + 14, y + 14), (x + 20, y + 13)), fill=light)
            d.point((x + 2, y + 5), fill=INK)
    else:
        raise ValueError(f"Unknown drawing {kind}")
    return art.sprite()


def extend(name, output, width, height):
    atlas = Image.new("RGBA", (width, height))
    with Image.open(ART / f"sluice-forage-{name}.png") as original:
        atlas.paste(original.convert("RGBA"))
    return output, atlas


def bake():
    OUTPUT.mkdir(exist_ok=True)
    rows = 15 + len(FOOD)
    idle_height = (6 + (len(FOOD) + 3) // 4) * CEL_SIZE
    packed_height = rows * CEL_SIZE
    sheets = (
        extend("v2", "idle", 4 * CEL_SIZE, idle_height),
        extend("v2-shadows", "shadows", 4 * CEL_SIZE, idle_height),
        extend("entrances", "entrances", 2 * FRAMES * CEL_SIZE, packed_height),
        extend("entrance-shadows", "entrance-shadows", FRAMES * CEL_SIZE, packed_height),
        extend("reactions", "reactions", (FRAMES + PIXEL_FRAMES) * CEL_SIZE, packed_height),
        extend("splashes", "splashes", 64, rows * 16),
    )
    idle, shadows, entrances, entrance_shadows, reactions, splashes = (atlas for _, atlas in sheets)
    dry_foods = ("agave", "pretzel", "bun", "mussel", "scallop", "nuts", "morel")
    for index, (_, kind, colors) in enumerate(FOOD):
        item = 15 + index
        body = paint(kind, colors)
        shadow = food_shadow(body, item)
        ground = body.getbbox()[3] - 1
        position = (index % 4 * CEL_SIZE, (6 + index // 4) * CEL_SIZE)
        idle.paste(body, position)
        shadows.paste(shadow, position)

        for frame in range(FRAMES):
            lift = (-12, -8, -4, 0, -2, -1, 0, 0)[frame]
            scale = (1.0, 1.0, 1.0, 0.86, 1.04, 1.02, 0.98, 1.0)[frame]
            pitch = (-10, -8, -4, 0, 4, -2, 0, 0)[frame]
            position = (frame * CEL_SIZE, item * CEL_SIZE)
            sprite = body if frame == FRAMES - 1 else pose(body, (48, ground), (0, lift), (1, scale), pitch)
            entrances.paste(sprite, position)
            footprint = pose(shadow, scale=(1 + lift / 50, 1)).getchannel("A")
            entrance_shadows.paste(
                shadow_cel(footprint.resize((SHADOW_SIZE, SHADOW_SIZE), Image.Resampling.NEAREST)), position)
            flecks = empty()
            if 3 <= frame <= 6:
                draw = ImageDraw.Draw(flecks)
                spread = 2 * (frame - 3)
                tint = (*ImageColor.getrgb(colors[1]), 200 - spread * 20)
                for dx, dy in ((-18 - spread, 2), (16 + spread, 0), (9 + spread, 4)):
                    x, y = 48 + dx, ground + dy
                    draw.line(((x, y), (x + 2, y)), fill=tint)
            entrances.paste(flecks, ((FRAMES + frame) * CEL_SIZE, item * CEL_SIZE))

            impact = crushed(body, item, frame, colors=(48, *colors), dry=kind in dry_foods)
            reactions.paste(impact, position)

        crumbs = crumb_pixels(impact, item)
        for frame in range(PIXEL_FRAMES):
            reactions.paste(pixel_out(crumbs, frame), ((FRAMES + frame) * CEL_SIZE, item * CEL_SIZE))

        for frame, size in enumerate((12, 8, 5, 3)):
            stamp = Image.new("RGBA", (16, 16))
            draw = ImageDraw.Draw(stamp)
            x, y = (16 - size) // 2, (16 - size) // 2
            draw.polygon(((x, y + size // 2), (x + size // 2, y), (x + size, y + 1),
                          (x + size - 1, y + size // 2), (x + 2, y + size)), fill=colors[0])
            draw.polygon(((x + 1, y + size // 2), (x + size // 2, y + 1),
                          (x + size - 1, y + 1), (x + 2, y + size - 1)), fill=colors[1])
            draw.line(((x + 1, y + size // 2), (x + size // 2, y + 1)), fill=colors[2])
            splashes.paste(stamp, (frame * 16, item * 16))

    for name, atlas in sheets:
        atlas.save(OUTPUT / f"sluice-forage-{name}.png", optimize=True)


if __name__ == "__main__":
    bake()
