"""Native pixel drawings for the current Sluice key and exit door."""

from PIL import Image, ImageChops, ImageDraw, ImageFilter


SIZE = (136, 144)
ANCHOR = (68, 94)
MONUMENT_SIZE = (186, 142)
MONUMENT_ANCHOR = (93, 120)
DOOR_FLOOR_INSET = 23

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
    def __init__(self, size=SIZE, anchor=ANCHOR):
        self.paint = Image.new("RGBA", size)
        self.shadow = Image.new("RGBA", size)
        self.draw = ImageDraw.Draw(self.paint)
        self.anchor = anchor

    def poly(self, color, *points):
        ax, ay = self.anchor
        self.draw.polygon([(x + ax, y + ay) for x, y in points], fill=color)

    def rect(self, color, left, top, right, bottom):
        ax, ay = self.anchor
        self.draw.rectangle(
            (left + ax, top + ay, right + ax, bottom + ay),
            fill=color,
        )

    def ground(self, left, top, right, bottom):
        ax, ay = self.anchor
        ImageDraw.Draw(self.shadow).ellipse(
            (left + ax, top + ay, right + ax, bottom + ay),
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

SUN_DISK = ((-15, -76), (-14, -81), (-10, -86), (-5, -89), (5, -89),
            (10, -86), (14, -81), (15, -76))
SUN_RAYS = (
    ((-4, -92), (-5, -104), (5, -104), (4, -92)),
    ((-10, -91), (-23, -101), (-29, -97), (-15, -88)),
    ((10, -91), (23, -101), (29, -97), (15, -88)),
    ((-18, -86), (-39, -94), (-43, -88), (-20, -81)),
    ((18, -86), (39, -94), (43, -88), (20, -81)),
)


def exit_monument():
    cel = Cel(MONUMENT_SIZE, MONUMENT_ANCHOR)
    cel.poly(CLAY, (-52, -82), (-42, -93), (-29, -103), (-12, -108),
             (-8, -110), (8, -110), (12, -108), (29, -103), (42, -93),
             (52, -82), (51, -61), (-51, -61))
    cel.poly(SAND, (-49, -81), (-40, -92), (-27, -101), (-11, -106),
             (11, -106), (27, -101), (40, -92), (49, -81), (47, -71), (-47, -71))
    cel.poly("#654436", (-44, -79), (-38, -89), (-25, -98), (-11, -104),
             (11, -104), (25, -98), (38, -89), (44, -79), (43, -74), (-43, -74))
    cel.rect(CHALK, -9, -107, 9, -105)
    for ray in SUN_RAYS:
        cel.poly("#9e6a41", *ray)
    cel.poly("#bd894b", *SUN_DISK)
    cel.rect(BRONZE, -48, -76, 48, -71)
    cel.rect(CHALK, -46, -76, 46, -75)

    for side in (-1, 1):
        def stone(color, *outline):
            cel.poly(color, *((side * x, y) for x, y in outline))

        stone(CLAY, (31, 7), (31, -54), (45, -64), (48, -81), (56, -87),
              (64, -87), (69, -78), (70, -58), (79, -52), (79, -42),
              (73, -37), (78, -18), (85, -9), (90, -7), (90, 7))
        stone(PLUM, (35, 2), (36, -53), (51, -64), (56, -78), (62, -79),
              (65, -55), (73, -44), (67, -34), (72, -18), (82, -1), (82, 2))
        stone(SAND, (56, -84), (62, -84), (66, -78), (66, -55),
              (61, -52), (56, -56))
        stone(CHALK, (57, -83), (61, -83), (63, -78), (60, -57), (57, -58))
        stone(BRONZE, (45, -63), (56, -55), (56, -38), (51, -32), (51, -14),
              (48, -10), (48, -35), (53, -39), (53, -54), (43, -61))
        stone(SAND, (51, -55), (68, -57), (76, -51), (76, -45), (50, -45))
        stone(CHALK, (52, -54), (68, -55), (73, -52), (53, -51))
        stone("#ad8058", (52, -2), (58, -13), (61, -29), (68, -30),
              (74, -16), (84, -7), (84, -2))
        stone(CHALK, (56, -5), (61, -14), (64, -26), (67, -27), (68, -15), (63, -6))
        stone(SAND, (43, 4), (43, -2), (86, -2), (87, 4))
        stone("#877041", (73, -2), (75, -5), (79, -4), (82, -5), (86, -2))
        stone("#715443", (67, -23), (69, -18), (72, -18), (70, -16), (68, -17))
    return cel.finish()


def monument_light():
    disk = Cel(MONUMENT_SIZE, MONUMENT_ANCHOR)
    disk.poly((255, 212, 121, 225), *SUN_DISK)
    disk.poly((255, 242, 183, 240), (-10, -77), (-8, -81), (-4, -85),
             (4, -85), (8, -81), (10, -77))
    rays = Cel(MONUMENT_SIZE, MONUMENT_ANCHOR)
    for ray in SUN_RAYS:
        rays.poly((255, 196, 93, 164), *ray)
    return disk.paint, rays.paint


def door_paving():
    """Paint wear and settled joints directly into the monument's floor tiles."""
    size = (186, 124)

    def tone(exposure, alpha):
        return (*(min(255, round(channel * exposure)) for channel in FLOOR_CLAY), alpha)

    # Dissolve the wear into the existing tiles instead of outlining new slabs.
    wear = Image.new("RGBA", size, (*FLOOR_CLAY, 0))
    paint = ImageDraw.Draw(wear)
    paint.polygon(((4, 33), (51, 29), (59, 41), (56, 74), (48, 86),
                   (21, 89), (8, 76)), fill=tone(0.76, 110))
    paint.polygon(((129, 37), (151, 31), (180, 34), (183, 64), (174, 81),
                   (159, 89), (133, 81), (128, 65)), fill=tone(0.80, 115))
    paint.polygon(((67, 53), (118, 53), (118, 75), (112, 88), (110, 106),
                   (101, 118), (78, 115), (73, 101), (72, 84), (65, 73)),
                  fill=tone(1.06, 185))
    image = wear.filter(ImageFilter.GaussianBlur(5))
    draw = ImageDraw.Draw(image)

    # Leave the existing grout line open, with irregular stone chips along it.
    draw.line(((6, 59), (27, 59), (28, 58), (50, 59), (59, 59)), fill=tone(0.53, 135))
    draw.line(((127, 59), (145, 59), (151, 58), (169, 59), (180, 59)), fill=tone(0.53, 135))
    draw.line(((9, 64), (20, 64), (25, 65), (34, 65)), fill=tone(1.08, 150))
    draw.line(((146, 65), (155, 64), (170, 64)), fill=tone(1.08, 150))
    draw.line(((18, 74), (25, 75), (32, 75), (38, 80)), fill=tone(0.60, 105))
    draw.line(((152, 80), (158, 76), (166, 75), (169, 72)), fill=tone(0.59, 104))

    draw.polygon(((65, 50), (120, 50), (120, 59), (65, 59)), fill=tone(0.75, 152))
    draw.line(((65, 60), (85, 60), (102, 60), (120, 59)), fill=tone(1.08, 173))

    # A worn sunrise engraving reads as part of the middle clay tile.
    draw.arc((82, 87, 103, 106), 190, 350, fill=tone(0.60, 123))
    draw.line(((81, 98), (89, 98), (93, 99), (104, 98)), fill=tone(0.64, 133))
    draw.line(((88, 96), (99, 96)), fill=tone(1.07, 136))
    for ray in (((92, 79), (92, 83)), ((82, 81), (85, 86)), ((103, 81), (101, 85)),
                ((77, 89), (81, 91)), ((108, 89), (105, 91))):
        draw.line(ray, fill=tone(0.62, 120))
    return image


def exit_door(cel):
    """Draw the fixed stonework around the tile-sized opening."""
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
    exit_lamps(cel)


def door_shutter(cel, keyhole=True):
    """Draw the bronze panel separately so it can lift behind the arch."""
    cel.poly(PLUM, (-31, -5), *DOOR_OPENING[1:-1], (30, -5))
    cel.poly(BRONZE, (-28, -8), (-28, -34), (-26, -45), (-21, -54),
             (-14, -60), (-7, -63), (6, -63), (13, -60), (20, -54),
             (25, -45), (27, -34), (27, -8))
    cel.poly(SAND, (-26, -36), (-23, -46), (-17, -54), (-8, -60),
             (7, -60), (12, -58), (-7, -58), (-17, -51), (-22, -44))
    cel.rect(CLAY, -24, -12, 23, -9)
    if keyhole:
        cel.poly(GOLD, (-6, -28), (0, -34), (6, -28), (0, -22))
        cel.rect(RECESS, -2, -30, 2, -27)
        cel.rect(RECESS, -1, -27, 1, -24)
    # Beacon and stair engraving above the existing lock.
    cel.poly("#725044", (-14, -37), (-14, -49), (-9, -55), (0, -57), (9, -55),
             (14, -49), (14, -37), (10, -35), (-10, -35))
    cel.poly("#965e3e", (-13, -38), (-13, -49), (-8, -54), (0, -56), (8, -54),
             (13, -49), (13, -38), (9, -36), (-9, -36))
    cel.poly("#dca85d", (-7, -44), (-6, -48), (-3, -50), (3, -50), (6, -48), (7, -44))
    cel.poly("#f1cd85", (-5, -44), (-5, -47), (-2, -49), (2, -49), (5, -47), (5, -44))
    cel.rect("#e5b36c", -1, -54, 1, -52)
    cel.rect("#e5b36c", -10, -48, -8, -47)
    cel.rect("#e5b36c", 8, -48, 10, -47)
    cel.rect("#f1cd85", -5, -43, 5, -42)
    cel.rect("#dca85d", -8, -41, 8, -40)
    cel.rect("#c98856", -11, -39, 11, -38)
    # Seat the bronze panel against the existing threshold.
    cel.rect("#603f33", -30, -6, 29, 2)
    cel.rect("#93613f", -28, -6, 27, -1)
    cel.rect("#c18c60", -27, -5, 26, -4)
    cel.rect("#715043", -27, -1, 26, -1)


def exit_passage():
    """Paint the stairway that appears behind the raised shutter."""
    cel = Cel()
    # The foreground stays dark. A second arch beyond the stairs catches daylight.
    cel.poly("#2a2525", *DOOR_OPENING)
    cel.poly("#40312c", (-31, -62), (-11, -55), (-12, -33), (-31, -4))
    cel.poly("#49352e", (30, -64), (10, -55), (12, -33), (30, -4))
    cel.poly("#5b3d30", (-31, -61), (-12, -55), (-11, -49), (-31, -57))
    cel.poly("#382a29", (-31, -30), (-12, -42), (-12, -40), (-31, -27))
    cel.poly("#352a28", (30, -44), (10, -49), (10, -47), (30, -40))
    cel.poly("#604237", (30, -28), (11, -40), (11, -36), (30, -25))
    cel.poly("#765140", (-13, -32), (-13, -50), (-10, -56), (-5, -59),
             (5, -59), (10, -56), (13, -50), (13, -32))
    cel.poly("#b78052", (-11, -32), (-11, -49), (-8, -54), (-4, -57),
             (4, -57), (8, -54), (11, -49), (11, -32))
    cel.poly("#e9ab61", (-9, -32), (-9, -49), (-6, -54), (-3, -55),
             (3, -55), (6, -54), (9, -49), (9, -32))
    cel.poly("#ffdf98", (-6, -33), (-6, -48), (-4, -52), (-1, -54),
             (2, -54), (5, -52), (6, -48), (6, -33))
    cel.poly("#fff1bd", (-2, -34), (-2, -53), (1, -54), (3, -52), (3, -34))
    # Receding treads lead from the shadowed opening to the light.
    cel.poly("#715045", (-27, 3), (-13, -34), (13, -34), (27, 3))
    for top, bottom, inner, outer, tread, riser in (
        (-34, -30, 12, 13, "#f4be73", "#a76f48"),
        (-29, -25, 13, 15, "#c58e5d", "#8e5f47"),
        (-24, -18, 15, 18, "#ac7754", "#77513f"),
        (-17, -9, 18, 21, "#8e614b", "#644537"),
        (-8, 3, 21, 27, "#714f43", "#513a34"),
    ):
        cel.poly(tread, (-inner, top), (inner, top), (outer, bottom), (-outer, bottom))
        cel.rect(riser, -outer, bottom-1, outer, bottom)
    cel.poly("#76503a", (-5, -30), (5, -30), (11, -8), (-11, -8))
    cel.poly("#a4734c", (-4, -32), (4, -32), (7, -23), (-7, -23))
    cel.rect("#d6a46f", -6, -29, 6, -28)
    cel.rect("#bd8b61", -8, -24, 8, -23)
    cel.rect("#9e7054", -9, -17, 9, -16)
    cel.rect("#785440", -14, -8, 14, -7)
    aperture = Image.new("L", SIZE)
    x, y = ANCHOR
    ImageDraw.Draw(aperture).polygon(
        [(x+dx, y+dy) for dx, dy in DOOR_OPENING], fill=255)
    # Leave the existing paved sill and floor visible at the bottom.
    ImageDraw.Draw(aperture).rectangle((0, y+4, SIZE[0]-1, SIZE[1]-1), fill=0)
    fade = Image.new("L", SIZE, 255)
    for dy, opacity in ((0, 229), (1, 184), (2, 123), (3, 61)):
        ImageDraw.Draw(fade).line((0, y + dy, SIZE[0] - 1, y + dy), fill=opacity)
    cel.paint.putalpha(ImageChops.multiply(aperture, fade))
    return cel.paint


def exit_lamps(cel):
    for side in (-1, 1):
        x = side * 34
        cel.rect("#674634", x-3, -25, x+3, -14)
        cel.poly("#3d2c28", (x-2, -24), (x, -26), (x+2, -24), (x+2, -15), (x-2, -15))
        cel.rect("#a26d47", x-1, -22, x+1, -16)
        cel.rect("#c28f61", x-3, -14, x+3, -13)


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
