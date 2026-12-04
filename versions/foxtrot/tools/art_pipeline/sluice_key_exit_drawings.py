"""Native pixel drawings for the current Sluice key and exit door."""

from PIL import Image, ImageChops, ImageDraw


SIZE = (136, 144)
ANCHOR = (68, 94)

INK = "#131510"
INNER_INK = "#1e2219"
CREAM = "#f1dcaa"
GOLD = "#e5ab52"
BRONZE = "#ab7442"
SAND = "#c89461"
CHALK = "#dfb987"
CLAY = "#976344"
PLUM = "#63443d"
RECESS = "#352c29"
SHADOW = (51, 27, 24, 76)
FLOOR_CLAY = (241, 140, 84)  # Dominant painted color in board-repeat.png.


class Cel:
    def __init__(self, size=SIZE):
        self.paint = Image.new("RGBA", size)
        self.shadow = Image.new("RGBA", size)
        self.draw = ImageDraw.Draw(self.paint)

    def poly(self, color, *points):
        self.draw.polygon([(x + ANCHOR[0], y + ANCHOR[1]) for x, y in points], fill=color)

    def rect(self, color, left, top, right, bottom):
        self.draw.rectangle(
            (left + ANCHOR[0], top + ANCHOR[1], right + ANCHOR[0], bottom + ANCHOR[1]),
            fill=color,
        )

    def ground(self, left, top, right, bottom):
        ImageDraw.Draw(self.shadow).ellipse(
            (left + ANCHOR[0], top + ANCHOR[1], right + ANCHOR[0], bottom + ANCHOR[1]),
            fill=SHADOW,
        )

    def finish(self):
        # Match the game's source-body ink stencil, including the diagonal taps.
        size = self.paint.size
        alpha = self.paint.getchannel("A")
        outer = inner = alpha
        for x, y in ((1, 0), (0, 1), (-1, 0), (0, -1), (2, 0), (0, 2),
                     (-2, 0), (0, -2), (1, 1), (-1, 1), (1, -1), (-1, -1)):
            neighbor = Image.new("L", size)
            neighbor.paste(alpha, (x, y))
            outer = ImageChops.lighter(outer, neighbor)
            inner = ImageChops.darker(inner, neighbor)
        self.shadow.paste(INK, (0, 0, *size), outer)
        self.shadow.paste(INNER_INK, (0, 0, *size), alpha)
        self.shadow.paste(self.paint, (0, 0), inner)
        return self.shadow


DOOR_OPENING = (
    (-31, 11), (-31, -34), (-29, -46), (-24, -55), (-16, -62), (-8, -66),
    (7, -66), (15, -62), (23, -55), (28, -46), (30, -34), (30, 11),
)


def door_paving():
    """Paint the foundation and worn approach on a 3 × 2 grid of 62 px tiles."""
    image = Image.new("RGBA", (186, 124))
    draw = ImageDraw.Draw(image)

    def tone(exposure, alpha):
        return (*(min(255, round(channel * exposure)) for channel in FLOOR_CLAY), alpha)

    # Footing blocks share the map's grout seams and retain its tile texture.
    draw.polygon(((5, 3), (58, 2), (60, 59), (8, 59), (3, 52), (3, 8)),
                 fill=tone(0.87, 142))
    draw.polygon(((126, 2), (179, 3), (183, 8), (183, 53), (177, 59), (125, 59)),
                 fill=tone(0.85, 142))
    draw.polygon(((64, 2), (121, 2), (122, 57), (117, 59), (67, 59), (64, 53)),
                 fill=tone(0.82, 162))
    draw.line(((41, 6), (42, 25), (31, 34), (31, 54)), fill=tone(0.52, 112), width=1)
    draw.line(((151, 13), (149, 30), (162, 39), (167, 53)), fill=tone(0.52, 112), width=1)
    draw.line(((7, 5), (34, 5)), fill=tone(1.06, 166), width=1)
    draw.line(((151, 5), (178, 5), (180, 8)), fill=tone(1.05, 160), width=1)
    draw.line(((15, 58), (50, 58)), fill=tone(1.05, 142), width=1)
    draw.line(((134, 58), (169, 58)), fill=tone(1.05, 142), width=1)

    # The flush threshold is part of the paving. Worn blocks continue beyond
    # it, with a broken grout line and softer paint near the far end.
    draw.polygon(((61, 43), (125, 43), (123, 51), (119, 54), (66, 54), (62, 51)),
                 fill=tone(0.48, 198))
    draw.polygon(((64, 48), (121, 48), (117, 54), (67, 54)),
                 fill=tone(0.84, 198))
    draw.line(((67, 55), (116, 55)), fill=tone(1.05, 183), width=2)
    draw.polygon(((64, 64), (121, 64), (122, 90), (113, 96), (67, 94), (64, 86)),
                 fill=tone(0.87, 156))
    draw.polygon(((67, 96), (92, 96), (90, 120), (67, 119)), fill=tone(0.95, 118))
    draw.polygon(((94, 96), (119, 94), (118, 112), (109, 117), (93, 119)),
                 fill=tone(0.90, 107))
    draw.line(((65, 65), (93, 65), (99, 67), (120, 66)), fill=tone(1.05, 142), width=1)
    draw.line(((68, 94), (81, 94), (86, 96), (96, 96), (113, 94)), fill=tone(0.61, 127), width=1)
    return image


def exit_door(cel):
    """Draw the fixed stonework around the tile-sized opening."""
    cel.ground(-40, 1, -28, 9)
    cel.ground(28, 1, 41, 9)
    cel.poly(CLAY, (-40, 5), (-40, -34), (-38, -48), (-32, -59),
             (-24, -68), (-13, -73), (-6, -76), (6, -76), (13, -73),
             (24, -68), (32, -59), (38, -48), (40, -34), (40, 5))
    cel.poly(SAND, (-38, 1), (-38, -34), (-36, -48), (-30, -58),
             (-23, -66), (-12, -71), (-6, -74), (6, -74), (12, -71),
             (23, -66), (30, -58), (36, -48), (37, -34), (37, 1))
    cel.poly(CHALK, (-36, -25), (-36, -39), (-33, -50), (-26, -59),
             (-18, -65), (-10, -68), (-15, -64), (-21, -59),
             (-28, -51), (-32, -43), (-34, -34), (-34, -25))
    cel.poly(CLAY, (18, -67), (28, -60), (34, -50), (37, -38),
             (37, 1), (34, 1), (34, -37), (31, -47), (26, -56))
    cel.rect(PLUM, -38, -22, -31, -21)
    cel.rect(PLUM, 30, -22, 37, -21)
    cel.poly(CLAY, (-29, -55), (-27, -58), (-22, -53), (-24, -50))
    cel.poly(CLAY, (26, -58), (28, -56), (23, -50), (21, -51))
    cel.poly(CHALK, (-6, -74), (6, -74), (5, -68), (-5, -68))
    cel.poly(PLUM, (-4, -72), (0, -70), (4, -72), (4, -71), (0, -68), (-4, -71))
    cel.poly(RECESS, *DOOR_OPENING)
    cel.poly(PLUM, (-31, -2), (-24, -18), (23, -18), (30, -2))


def door_shutter(cel):
    """Draw the bronze panel separately so it can lift behind the arch."""
    cel.poly(PLUM, (-31, -5), *DOOR_OPENING[1:-1], (30, -5))
    cel.poly(BRONZE, (-28, -8), (-28, -34), (-26, -45), (-21, -54),
             (-14, -60), (-7, -63), (6, -63), (13, -60), (20, -54),
             (25, -45), (27, -34), (27, -8))
    cel.poly(SAND, (-26, -36), (-23, -46), (-17, -54), (-8, -60),
             (7, -60), (12, -58), (-7, -58), (-17, -51), (-22, -44))
    cel.rect(CLAY, -24, -12, 23, -9)
    cel.poly(GOLD, (-6, -28), (0, -34), (6, -28), (0, -22))
    cel.rect(RECESS, -2, -30, 2, -27)
    cel.rect(RECESS, -1, -27, 1, -24)


def key(cel):
    cel.ground(-13, 0, 20, 10)
    cel.poly(GOLD, (-17, -3), (-14, -8), (-6, -8), (-2, -4), (15, -4),
             (15, 4), (10, 4), (10, 2), (6, 2), (6, 5), (1, 5), (1, 1),
             (-2, 1), (-6, 5), (-14, 5), (-17, 1))
    cel.rect(RECESS, -12, -4, -8, 0)
    cel.rect(CREAM, -1, -2, 12, -1)


def key_from_above(paint):
    """Keep the key's length and show the blade edge-on, hiding its teeth."""
    image = paint.copy()
    x, y = ANCHOR
    image.paste((0, 0, 0, 0), (x - 2, 0, image.width, image.height))
    draw = ImageDraw.Draw(image)
    draw.polygon(((x - 2, y - 5), (x + 14, y - 5), (x + 15, y - 4),
                  (x + 15, y), (x + 14, y + 1), (x - 2, y + 1)), fill=GOLD)
    draw.line((x, y - 3, x + 13, y - 3), fill=CREAM)
    return image


def key_bow_paint():
    """Paint the exposed key at four depths. The packer adds the key outline."""
    shapes = (
        (((6, 0), (8, 0), (8, 3), (10, 4), (10, 6), (9, 7),
          (5, 7), (4, 6), (4, 4), (6, 3)), (5, 4, 7), (6, 5, 8)),
        (((6, 0), (8, 0), (8, 1), (10, 2), (10, 4), (4, 4),
          (4, 2), (6, 1)), (5, 2, 7), (6, 3, 8)),
        (((6, 0), (8, 0), (9, 1), (9, 2), (5, 2), (5, 1)),
         (6, 1, 7), (7, 2, 8)),
        (((6, 0), (8, 0), (8, 1), (6, 1)), (6, 0, 7), (7, 1, 7)),
    )
    for shape, highlight, opening in shapes:
        frame = Image.new("RGBA", (15, 11))
        draw = ImageDraw.Draw(frame)
        draw.polygon(shape, fill=GOLD)
        left, y, right = highlight
        draw.line((left, y, right, y), fill=CREAM)
        left, y, right = opening
        draw.line((left, y, right, y), fill=RECESS)
        yield frame
