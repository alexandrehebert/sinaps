"""Draw the Foxtrot mechanism review atlas at one texture pixel per game pixel."""

from pathlib import Path

from PIL import Image, ImageChops, ImageDraw


ROOT = Path(__file__).resolve().parents[3]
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
SLATE = "#747263"
OLIVE = "#6c7745"
LEAF = "#a2a664"
MOSS = "#3c482e"
SHADOW = (51, 27, 24, 76)


class Cel:
    def __init__(self):
        self.paint = Image.new("RGBA", SIZE)
        self.shadow = Image.new("RGBA", SIZE)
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
        alpha = self.paint.getchannel("A")
        outer = inner = alpha
        for x, y in ((1, 0), (0, 1), (-1, 0), (0, -1), (2, 0), (0, 2),
                     (-2, 0), (0, -2), (1, 1), (-1, 1), (1, -1), (-1, -1)):
            neighbor = Image.new("L", SIZE)
            neighbor.paste(alpha, (x, y))
            outer = ImageChops.lighter(outer, neighbor)
            inner = ImageChops.darker(inner, neighbor)
        self.shadow.paste(INK, (0, 0, *SIZE), outer)
        self.shadow.paste(INNER_INK, (0, 0, *SIZE), alpha)
        self.shadow.paste(self.paint, (0, 0), inner)
        return self.shadow


def chevron(cel, color, y):
    cel.poly(color, (-11, y), (0, y + 6), (11, y), (11, y + 4),
             (0, y + 10), (-11, y + 4))


def exit_door(cel, opened):
    cel.ground(-57, -6, 64, 16)
    cel.poly(RECESS, (-52, 0), (-52, -51), (-40, -69), (-28, -76),
             (28, -76), (40, -69), (52, -51), (52, 0))
    # Keep the stepped lintel and gateposts in the same place across states.
    cel.poly(CLAY, (-57, 1), (-57, -45), (-51, -45), (-51, -58),
             (-39, -58), (-39, -68), (-26, -68), (-26, -79),
             (26, -79), (26, -68), (39, -68), (39, -58),
             (51, -58), (51, -45), (57, -45), (57, 1),
             (44, 1), (44, -41), (36, -51), (27, -56), (-27, -56),
             (-36, -51), (-44, -41), (-44, 1))
    cel.poly(SAND, (-54, -3), (-54, -46), (-48, -46), (-48, -56),
             (-37, -56), (-37, -66), (-23, -66), (-23, -76),
             (23, -76), (23, -66), (37, -66), (37, -56),
             (48, -56), (48, -49), (36, -55), (27, -60),
             (-27, -60), (-39, -54), (-48, -42), (-48, -3))
    cel.rect(CHALK, -20, -76, 20, -74)
    cel.rect(CHALK, -53, -42, -51, -13)
    cel.rect(PLUM, 52, -41, 55, -4)
    cel.poly(CHALK, (-45, -45), (-42, -49), (-34, -52), (-37, -48))
    cel.poly(SAND, (48, -19), (51, -19), (51, -12), (48, -15))
    chevron(cel, RECESS, -72)
    chevron(cel, RECESS, -63)
    cel.poly(PLUM, (-44, -7), (44, -7), (52, 1), (52, 7), (-52, 7), (-52, 1))
    cel.poly(SAND, (-42, -5), (42, -5), (48, 1), (-48, 1))
    if opened:
        cel.poly(PLUM, (-40, -12), (-31, -19), (31, -19), (40, -12),
                 (43, -5), (-43, -5))
        cel.rect(CHALK, -32, -1, 29, 1)
    else:
        cel.poly(PLUM, (-41, -9), (-41, -41), (-31, -51), (31, -51),
                 (41, -41), (41, -9))
        cel.poly(BRONZE, (-37, -13), (-37, -39), (-29, -47), (29, -47),
                 (37, -39), (37, -13))
        cel.poly(SAND, (-34, -36), (-27, -44), (-14, -44), (-21, -41), (-29, -41))
        cel.poly(CLAY, (13, -15), (35, -15), (35, -23), (31, -19), (20, -19))
        cel.poly(GOLD, (-7, -29), (0, -36), (7, -29), (0, -22))
        cel.rect(RECESS, -2, -31, 2, -26)
        cel.rect(RECESS, -1, -28, 1, -24)


def floor_mount(cel, top=SAND):
    cel.ground(-23, -6, 30, 18)
    cel.poly(PLUM, (-23, -9), (-17, -15), (17, -15), (23, -9),
             (23, 7), (17, 13), (-17, 13), (-23, 7))
    cel.poly(top, (-21, -8), (-16, -13), (16, -13), (21, -8),
             (21, 3), (16, 8), (-16, 8), (-21, 3))
    cel.poly(CHALK, (-15, -12), (8, -12), (8, -10), (-9, -10), (-13, -8), (-17, -8))
    cel.poly(CLAY, (12, 7), (18, 4), (19, 4), (16, 9), (6, 9), (8, 7))


def spikes(cel, raised):
    floor_mount(cel, SLATE)
    cel.rect(RECESS, -17, -6, 17, 5)
    for x in (-12, 0, 12):
        tip = -24 if raised else -2
        cel.poly(SAND, (x - 5, 3), (x - 1, tip + 3), (x + 1, tip), (x + 5, 3))
        if raised:
            cel.poly(CREAM, (x - 4, 1), (x + 1, tip), (x + 1, -3))


def briar(cel, sprung):
    cel.ground(-20, -6, 27, 16)
    cel.poly(MOSS, (-22, 0), (-17, -10), (-9, -14), (10, -14),
             (20, -7), (22, 2), (15, 10), (-13, 10))
    if sprung:
        cel.poly(OLIVE, (-21, -3), (-22, -22), (-16, -31), (-14, -20),
                 (-5, -16), (0, -5), (7, -15), (21, -23),
                 (22, -7), (15, 5), (-15, 5))
        cel.poly(LEAF, (-19, -19), (-16, -26), (-13, -15), (-6, -11),
                 (-12, -9), (-18, -13))
        cel.poly(LEAF, (5, -5), (9, -11), (18, -17), (14, -8))
        cel.poly(CREAM, (-13, -11), (-6, -9), (-7, -3))
        cel.poly(CREAM, (7, -8), (11, -11), (11, -4))
    else:
        cel.poly(OLIVE, (-19, -3), (-12, -10), (2, -10), (9, -6),
                 (17, -6), (17, -1), (9, 4), (-12, 4))
        cel.poly(LEAF, (-14, -4), (-11, -9), (-7, -11), (1, -10),
                 (5, -7), (-3, -7), (-8, -4))
        cel.poly(SAND, (8, 0), (12, -3), (17, -4), (15, -1))


def vent(cel, blowing):
    floor_mount(cel)
    cel.poly(RECESS, (-16, -4), (-10, -9), (10, -9), (16, -4),
             (12, 4), (-12, 4))
    cel.rect(CLAY, -14, -4, 14, -2)
    if blowing:
        cel.poly("#a5a49a", (-3, 2), (-9, -7), (-9, -16), (-16, -23),
                 (-16, -31), (-11, -37), (-11, -43), (-5, -49),
                 (8, -49), (15, -43), (15, -35), (21, -29),
                 (21, -22), (16, -16), (8, -15), (6, -4), (3, 2))
        cel.poly("#e9dfc4", (-6, -35), (-7, -43), (-2, -47), (7, -46),
                 (11, -42), (10, -34), (16, -28), (15, -23),
                 (6, -21), (2, -25), (-7, -25), (-11, -29))
        cel.poly("#d2c6af", (-5, -18), (1, -16), (3, -10), (0, -3))


def diamond(cel, color, x, y, radius):
    cel.poly(color, (x - radius, y), (x, y - radius), (x + radius, y), (x, y + radius))


def plate(cel, pressed):
    floor_mount(cel)
    y = 0 if pressed else -4
    cel.poly(RECESS, (-15, -6), (15, -6), (18, 1), (12, 6), (-12, 6), (-18, 1))
    cel.rect(BRONZE if pressed else PLUM, -13, y - 4, 13, y + 4)
    diamond(cel, CREAM if pressed else GOLD, 0, y, 6)


def gate(cel, opened):
    for x in (-48, 48):
        cel.ground(x - 7, -3, x + 13, 12)
        cel.poly(CLAY, (x - 7, 4), (x - 7, -33), (x - 4, -37),
                 (x + 4, -37), (x + 7, -33), (x + 7, 4))
        cel.rect(SAND, x - 5, -29, x - 2, 0)
        cel.rect(CHALK, x - 4, -33, x + 4, -30)
    y = -35 if opened else -8
    cel.poly(PLUM, (-49, y), (49, y), (49, y + 10), (45, y + 14),
             (-45, y + 14), (-49, y + 10))
    cel.rect(BRONZE, -45, y + 2, 45, y + 6)
    diamond(cel, GOLD, 0, y + 6, 6)


def bridge(cel, extended):
    cel.poly(RECESS, (-21, -35), (21, -35), (21, 35), (-21, 35))
    cel.rect(PLUM, -19, -32, -16, 32)
    cel.rect(SLATE, 13, -29, 18, 30)
    for y in (-35, 25):
        cel.rect(PLUM, -23, y, 23, y + 10)
        cel.rect(SAND, -20, y + 2, 19, y + 5)
    for y in ((-26, -9, 8) if extended else (-25,)):
        cel.rect(CLAY, -16, y, 16, y + 15)
        cel.rect(BRONZE, -13, y + 1, 13, y + 10)
        cel.poly(CHALK, (-12, y + 2), (5, y + 2), (5, y + 4),
                 (-5, y + 4), (-9, y + 5), (-12, y + 5))


def key(cel, collected):
    if collected:
        return
    cel.ground(-13, 0, 20, 10)
    cel.poly(GOLD, (-17, -3), (-14, -8), (-6, -8), (-2, -4), (15, -4),
             (15, 4), (10, 4), (10, 2), (6, 2), (6, 5), (1, 5), (1, 1),
             (-2, 1), (-6, 5), (-14, 5), (-17, 1))
    cel.rect(RECESS, -12, -4, -8, 0)
    cel.rect(CREAM, -1, -2, 12, -1)


def main():
    # Rows group each mechanism's two registered cels.
    painters = (exit_door, spikes, briar, vent, plate, gate, bridge, key)
    width, height = SIZE
    atlas = Image.new("RGBA", (width * 2, height * len(painters)))
    for row, paint in enumerate(painters):
        for column in range(2):
            cel = Cel()
            paint(cel, bool(column))
            atlas.paste(cel.finish(), (column * width, row * height))
    atlas.save(ROOT / "archive/art/runtime/debug/mechanisms-v2/mechanisms.png", optimize=True)


if __name__ == "__main__":
    main()
