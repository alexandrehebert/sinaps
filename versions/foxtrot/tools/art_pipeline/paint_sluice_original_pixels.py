"""Draw Charlie's Sluice B sprites directly at the presentation pixel pitch."""

import argparse
from pathlib import Path

from PIL import Image, ImageChops, ImageDraw


RUNTIME = Path(__file__).resolve().parents[2] / "archive/art/runtime"
SIZE = (72, 76)
NEAREST = Image.Resampling.NEAREST
INK = "#282724"
FOREST = "#31463b"
FERN = "#466341"
LEAF = "#618348"
MOSS = "#819650"
LIME = "#a6ad61"
GOLD_SHADE = "#a27842"
GOLD = "#d0a04b"
GOLD_LIGHT = "#ecce78"
JAW_SHADE = "#938360"
JAW_MID = "#ccba88"
JAW_LIGHT = "#efdcaa"
CLOTH_DARK = "#663c39"
CLOTH_SHADE = "#9c5435"
CLOTH = "#cc7a3a"
CLOTH_LIGHT = "#ecac52"
CLOTH_GLINT = "#f4c675"
SILHOUETTE_INK = (20, 24, 14, 255)

# Crown, cheek and jaw paths, followed by the scarf flap and its raised fold.
# These are the authored side, three-quarter and frontal designs in scene
# order. West-side coordinates are in the east strip's socket space.
EAST = {
    "head": [(31, 20), (35, 14), (42, 11), (51, 11), (58, 15), (62, 20), (64, 23),
             (64, 29), (61, 33), (55, 35), (45, 35), (37, 34), (30, 30), (29, 25)],
    "light": [(31, 23), (34, 16), (41, 12), (49, 12), (54, 14), (58, 18), (55, 20),
              (49, 20), (43, 23), (37, 25)],
    "jaw": [(34, 26), (39, 25), (45, 27), (51, 26), (57, 25), (62, 24),
            (64, 26), (63, 29), (60, 32), (53, 33), (44, 33), (38, 32), (34, 30)],
    "scarf": [(24, 30), (30, 30), (38, 32), (44, 33), (41, 39), (38, 43),
              (34, 48), (30, 45), (27, 41), (26, 36), (23, 35)],
    "fold": [(26, 34), (30, 34), (36, 36), (41, 35), (38, 39), (35, 41), (34, 46),
             (32, 43), (30, 39)],
}
EAST_DIAGONAL = {
    "head": [(22, 20), (25, 14), (32, 11), (40, 12), (46, 15), (50, 20), (54, 25),
             (54, 31), (51, 35), (46, 37), (37, 38), (29, 36), (22, 31), (21, 25)],
    "light": [(23, 23), (25, 16), (32, 12), (39, 13), (43, 15), (46, 19), (43, 21),
              (37, 21), (33, 24), (28, 27)],
    "jaw": [(24, 28), (28, 27), (33, 30), (40, 30), (46, 28), (51, 27),
            (53, 30), (52, 33), (48, 35), (43, 36), (36, 36), (30, 34), (26, 32)],
    "scarf": [(19, 31), (25, 31), (33, 34), (43, 35), (39, 40), (35, 44),
              (32, 49), (27, 45), (25, 42), (23, 36), (19, 35)],
    "fold": [(22, 35), (27, 36), (33, 38), (39, 37), (36, 41), (33, 42), (32, 47),
             (29, 44), (27, 40)],
}
SOUTH = {
    "head": [(14, 21), (17, 14), (23, 10), (30, 10), (36, 13), (39, 17), (41, 23),
             (41, 29), (38, 34), (34, 38), (27, 40), (21, 37), (15, 32), (13, 26)],
    "light": [(15, 22), (18, 15), (23, 11), (29, 11), (34, 13), (37, 17), (34, 20),
              (29, 20), (25, 23), (18, 25)],
    "jaw": [(15, 27), (17, 30), (22, 33), (27, 33), (32, 32), (38, 27),
            (40, 27), (39, 31), (36, 35), (32, 37), (27, 38), (22, 36), (17, 32)],
    "scarf": [(11, 31), (17, 31), (24, 34), (37, 34), (36, 40), (30, 45),
              (24, 50), (20, 46), (17, 42), (15, 38), (11, 36)],
    "fold": [(15, 35), (21, 36), (27, 38), (34, 36), (32, 41), (27, 43), (24, 48),
             (21, 45), (19, 40)],
}
WEST_DIAGONAL = {
    "head": [(10, 18), (14, 13), (20, 11), (27, 11), (33, 14), (36, 19), (37, 24),
             (35, 31), (31, 35), (25, 37), (17, 37), (10, 36), (6, 32), (7, 25)],
    "light": [(9, 24), (12, 16), (19, 12), (26, 12), (30, 15), (32, 18), (29, 21),
              (23, 20), (19, 23), (12, 26)],
    "jaw": [(8, 28), (11, 29), (16, 31), (23, 30), (29, 28), (33, 26),
            (34, 28), (32, 32), (29, 34), (23, 35), (16, 35), (10, 34), (8, 32)],
    "scarf": [(13, 32), (17, 33), (25, 32), (36, 28), (35, 35), (32, 41),
              (22, 47), (19, 44), (18, 40), (17, 37), (14, 37)],
    "fold": [(17, 35), (22, 35), (29, 33), (34, 31), (32, 37), (27, 40), (23, 45),
             (21, 42), (20, 38)],
}
WEST = {
    "head": [(10, 17), (14, 13), (19, 11), (25, 11), (31, 14), (33, 18), (33, 24),
             (32, 29), (27, 33), (20, 34), (12, 34), (3, 33), (-4, 30), (-4, 27)],
    "light": [(1, 25), (6, 19), (12, 14), (18, 12), (24, 12), (28, 14), (29, 18),
              (25, 19), (17, 20), (9, 24)],
    "jaw": [(-4, 28), (0, 27), (7, 27), (14, 25), (21, 24), (26, 26),
            (28, 28), (26, 31), (21, 32), (16, 32), (10, 33), (2, 33), (-3, 31)],
    "scarf": [(13, 31), (18, 32), (24, 31), (33, 26), (33, 32), (31, 39),
              (22, 46), (19, 43), (18, 39), (17, 36), (14, 35)],
    "fold": [(17, 34), (22, 34), (27, 32), (31, 29), (30, 35), (27, 39), (22, 44),
             (21, 41), (20, 37)],
}


def between(first, second, phase):
    return tuple(round(a + (b - a) * phase) for a, b in zip(first, second))


def offset(points, x=0, y=0):
    return [(px + x, py + y) for px, py in points]


def eye(draw, center, face, far=False):
    x, y = center
    if far:
        shape = [(-3, -1), (-2, -3), (1, -3), (3, -1), (2, 2), (-1, 2)]
    else:
        shape = [(-5, -1), (-3, -3), (0, -4), (4, -3), (5, -1),
                 (3, 2), (0, 3), (-3, 2)]
    draw.polygon(offset(shape, x, y + 1), fill=FOREST)
    draw.polygon(offset(shape, x, y), fill=INK)
    draw.polygon(offset([(-3, 0), (-2, -1), (1, -2), (3, -1), (2, 1), (-1, 2)],
                        x, y), fill=GOLD_SHADE)
    draw.line((x - 2, y + 1, x + 2, y + 1), fill=GOLD)
    pupil = x + face
    draw.line((pupil, y - 2, pupil, y + 1), fill=INK)
    draw.point((pupil - 1, y - 1), fill="#fff1cc")
    draw.point((x - 2, y + 1), fill=GOLD_LIGHT)


def marking(draw, x, y, short=False):
    shape = [(0, -2), (2, -1), (2, 1), (0, 2), (-2, 1), (-2, -1)]
    if short:
        shape = [(0, -1), (2, 0), (0, 1), (-1, 0)]
    draw.polygon(offset(shape, x, y), fill=GOLD_SHADE)
    draw.line((x - 1, y, x + 1, y - 1), fill=GOLD)
    draw.point((x - 1, y - 1), fill=GOLD_LIGHT)


def paint_knot(draw, x, y, width, direction=1, compact=False, simple=False):
    def at(points):
        return [(x + direction * dx, y + dy) for dx, dy in points]

    if simple:
        reach = max(2, round(width * 4 / 9))
        draw.polygon(at([(-reach, -1), (-reach+1, -3), (-1, -4),
                         (1, -2), (1, 0), (0, 2), (-2, 2), (-reach, 1)]),
                     fill=CLOTH_SHADE)
        draw.line(at([(-reach+1, -1), (-1, -2)]), fill=CLOTH_LIGHT)
        return
    if compact:
        width = max(3, round(width * 2 / 3))
        draw.polygon(at([(-width, -2), (1-width, -4), (-2, -5), (1, -3),
                         (3, 0), (2, 3), (-1, 5), (-width+1, 5),
                         (-width, 3), (-2, 1), (-width, 0)]), fill=CLOTH_SHADE)
        draw.polygon(at([(-width+1, -2), (-2, -4), (0, -3), (-1, -1),
                         (-width+1, -1)]), fill=CLOTH_LIGHT)
        draw.line(at([(-width+1, 3), (-2, 2), (0, 1)]), fill=CLOTH)
        draw.point(at([(-2, -3)])[0], fill=CLOTH_GLINT)
        return

    draw.polygon(at([(-width, -4), (-width+2, -7), (-2, -7), (3, -2),
                     (5, 1), (1, 4), (-4, 4), (-width, 1)]), fill=CLOTH_SHADE)
    draw.polygon(at([(-width+1, -4), (-width+3, -6), (-3, -6), (0, -3),
                     (-2, -1), (-6, -1)]), fill=CLOTH_LIGHT)
    draw.polygon(at([(-width+1, 6), (-4, 2), (2, 2), (3, 6), (-1, 9),
                     (-width+2, 9)]), fill=CLOTH_SHADE)
    draw.line(at([(-width+2, 6), (-5, 5), (-2, 5)]), fill=CLOTH_GLINT)
    draw.line(at([(-width+1, 0), (-4, 0), (0, 2)]), fill=CLOTH)
    draw.line(at([(-width+3, -5), (-4, -5), (-3, -4)]), fill=CLOTH_GLINT)


def draw_pose_layers(first, second, phase, eye_points, knot, face, nostrils,
                     translation=0, fitted_bandana=False, outlined_bandana=False,
                     knot_peek=None, mirrored_knot=None, compact_knot=False,
                     simple_knot=False):
    image = Image.new("RGBA", SIZE)
    draw = ImageDraw.Draw(image)
    forms = {name: offset([between(a, b, phase) for a, b in zip(points, second[name])],
                          translation)
             for name, points in first.items()}
    # The knot is tucked behind the head and the wide folded part is visible
    # under the jaw. Its shaded hem runs around the edge of the same flap.
    if knot_peek:
        x, y, reach = knot_peek
        x += translation
        draw.polygon(offset([(-2, 2), (-1, -1), (reach - 1, -3), (reach, -2),
                             (reach, 0), (reach - 2, 2), (0, 3)], x, y),
                     fill=CLOTH_SHADE)
        draw.line(offset([(0, 0), (reach - 1, -2)], x, y), fill=CLOTH)
    if knot:
        x, y, width = knot
        paint_knot(draw, x + translation, y, width, compact=compact_knot, simple=simple_knot)
    if mirrored_knot:
        x, y, width = mirrored_knot
        paint_knot(draw, x + translation, y, width, direction=-1,
                   compact=compact_knot, simple=simple_knot)
    draw.polygon(forms["scarf"], fill=CLOTH_SHADE)
    draw.polygon(forms["fold"], fill=CLOTH_LIGHT)
    draw.line(forms["fold"][2:4], fill=CLOTH_GLINT)
    draw.line(forms["fold"][4:7], fill=CLOTH, width=2)
    if fitted_bandana:
        collar = forms["collar"]
        draw.polygon(collar, fill=CLOTH_SHADE)
        if outlined_bandana:
            draw.polygon([*offset(collar[1:4], y=1), collar[5], collar[6]], fill=CLOTH)
            draw.line(offset(collar[1:4], y=1), fill=CLOTH_LIGHT)
            # Turn the highlight down the flank, then seat the hanging
            # panel below the shallow shadow of the folded wrap.
            draw.line([between(collar[3], collar[6], 0.25),
                       between(collar[4], collar[6], 0.48),
                       between(collar[5], collar[7], 0.48)], fill=CLOTH_LIGHT)
            draw.line([between(collar[5], collar[7], 0.20),
                       between(collar[6], collar[2], 0.14),
                       between(collar[7], collar[4], 0.22)], fill=CLOTH_DARK)
        else:
            draw.line(offset(collar[1:4], y=1), fill=CLOTH_LIGHT)
            draw.line(collar[1:4], fill="#382922")
            draw.line(collar[4:8], fill=CLOTH_DARK)
    else:
        draw.line(forms["scarf"][5:9], fill=CLOTH_DARK)
        draw.line(forms["scarf"][1:5], fill=CLOTH_DARK, width=2)

    head = forms["head"]
    light = forms["light"]
    jaw = forms["jaw"]
    face_image = Image.new("RGBA", SIZE)
    draw = ImageDraw.Draw(face_image)
    draw.polygon(head, fill=FERN)
    draw.polygon([head[7], *head[8:13], jaw[0], jaw[3], jaw[5]], fill=FOREST)
    draw.polygon(light, fill=LEAF)
    draw.polygon([*light[1:5], (light[4][0] - 2, light[4][1] + 2),
                  (light[2][0], light[2][1] + 4), (light[1][0], light[1][1] + 1)],
                 fill=MOSS)
    draw.line([light[1], light[2], light[3]], fill=LIME)
    flare_x, flare_y = light[2]
    draw.line([(flare_x - 2, flare_y + 3), (flare_x, flare_y + 2),
               (flare_x + 3, flare_y + 2)], fill=LIME)
    draw.point((flare_x - 3, flare_y + 4), fill=MOSS)
    for index, point in enumerate((light[8], light[7], light[4])):
        mx, my = point
        marking(draw, mx, my - (1 if index != 1 else 3), short=index != 1)
    draw.polygon(jaw, fill=JAW_MID)
    draw.polygon([*jaw[:7], jaw[8], (jaw[10][0], jaw[10][1] - 2), jaw[12]],
                 fill=JAW_LIGHT)
    draw.line(jaw[8:13], fill=JAW_SHADE)
    ridge = max(jaw[:7], key=lambda point: point[0] * face) if face else jaw[3]
    rx, ry = ridge
    draw.line([(rx - face, ry + 1), (rx - 3 * face, ry + 1),
               (rx - 5 * face, ry + 2)], fill="#fff1c4")
    for index, point in enumerate(eye_points):
        eye(draw, (point[0] + translation, point[1]), face,
            far=(len(eye_points) == 2 and index == 1 and face != 0))
    for x, y in nostrils:
        if fitted_bandana and face == 0:
            draw.point((x + translation, y), fill=FOREST)
        else:
            draw.line((x + translation, y, x + translation + 1, y), fill=INK)
        draw.point((x + translation, y - 1), fill=MOSS)
    if face:
        beak = max(jaw, key=lambda p: p[0] * face)
        x, y = beak
        draw.line([(x, y + 3), (x - 2 * face, y + 4), (x - 6 * face, y + 4)], fill=JAW_SHADE)
    head_mask = Image.new("L", SIZE)
    ImageDraw.Draw(head_mask).polygon(head, fill=255)
    face_image.putalpha(ImageChops.multiply(face_image.getchannel("A"), head_mask))
    return image, face_image


EAST_EYES = [[(49, 23)], [(47, 24)], [(46, 25)], [(43, 25)], [(40, 26)], [(37, 26)],
             [(35, 26), (47, 25)], [(32, 26), (45, 25)], [(28, 27), (41, 26)],
             [(25, 26), (38, 26)], [(22, 26), (36, 26)], [(19, 26), (34, 26)]]
WEST_EYES = [[(19, 26), (34, 26)], [(33, 26), (18, 26)], [(31, 26), (15, 26)],
             [(29, 26), (14, 26)], [(27, 26), (13, 26)], [(25, 26)], [(23, 26)],
             [(20, 25)], [(18, 25)], [(16, 24)], [(15, 23)], [(14, 23)]]
EAST_KNOT = [(24, 27, 9), (24, 27, 8), (24, 27, 8), (23, 27, 8), (21, 27, 8),
             (19, 27, 8), (17, 27, 7), (15, 27, 6), (13, 26, 6), (12, 26, 6),
             (10, 26, 6), (8, 26, 7)]
EAST_NOSE = [[(60, 24)], [(58, 25)], [(56, 25)], [(53, 26)], [(50, 27)], [(47, 28)],
             [(44, 29)], [(40, 30)], [(35, 30)], [(32, 31), (36, 31)],
             [(29, 31), (33, 31)], [(25, 32), (29, 32)]]
WEST_NOSE = [[(25, 32), (29, 32)], [(24, 32), (28, 32)], [(20, 31), (24, 32)],
             [(17, 31), (21, 31)], [(15, 31), (19, 30)], [(13, 29)], [(10, 29)],
             [(7, 28)], [(4, 28)], [(1, 28)], [(-1, 27)], [(-2, 27)]]


def reflect_face(image, source_axis, target_axis):
    """Flip around registered pixel columns while preserving the cel size."""
    flipped = Image.new("RGBA", SIZE)
    flipped.paste(image.transpose(Image.Transpose.FLIP_LEFT_RIGHT),
                  (target_axis + source_axis - (SIZE[0] - 1), 0))
    return flipped


def centered_front(image, axis):
    """Keep one authored half of the face and reflect it at the socket."""
    half = Image.new("RGBA", SIZE)
    half.paste(image.crop((0, 0, axis + 1, SIZE[1])))
    half.alpha_composite(reflect_face(half, axis, axis))
    return half


def ink_cloth_edge(cloth):
    """Ink the cloth's own perimeter before occlusion by the jaw."""
    alpha = cloth.getchannel("A")
    interior = alpha.copy()
    for x, y in ((-1, 0), (1, 0), (0, -1), (0, 1)):
        interior = ImageChops.darker(interior, ImageChops.offset(alpha, x, y))
    cloth.paste(SILHOUETTE_INK, (0, 0, *SIZE), ImageChops.subtract(alpha, interior))


def save_heads(symmetric=False, fitted_bandana=False, outlined_bandana=False,
               west_knot=False, matched_knots=False, compact_knots=False,
               broad_flap=False, stable_flap=False):
    south = None
    east_faces = []
    south_forms = SOUTH
    west_forms = WEST
    if symmetric:
        south_forms = {**SOUTH,
                       "scarf": [(11, 31), (17, 31), (24, 34), (37, 34), (36, 40), (32, 45),
                                 (27, 50), (22, 46), (17, 42), (15, 38), (11, 36)],
                       "fold": [(15, 35), (21, 36), (27, 38), (34, 36), (32, 41),
                                (29, 43), (27, 48), (23, 45), (19, 40)]}
        west_forms = {**WEST,
                      "scarf": [(13, 31), (18, 32), (24, 31), (28, 29), (30, 33), (29, 39),
                                (22, 46), (19, 43), (18, 39), (17, 36), (14, 35)],
                      "fold": [(17, 34), (22, 34), (27, 32), (28, 31), (28, 35),
                               (26, 39), (22, 44), (21, 41), (20, 37)]}
    east_forms = EAST
    east_diagonal = EAST_DIAGONAL
    west_diagonal = WEST_DIAGONAL
    if fitted_bandana:
        east_forms = {**EAST, "collar": [(22, 30), (27, 30), (32, 31), (41, 32),
                                        (42, 34), (36, 36), (30, 36), (25, 34)]}
        east_diagonal = {**EAST_DIAGONAL, "collar": [(18, 30), (23, 30), (30, 32), (41, 34),
                                                      (41, 36), (34, 38), (28, 36), (22, 34)]}
        south_forms = {**south_forms, "collar": [(10, 28), (15, 29), (23, 33), (37, 34),
                                                 (35, 37), (29, 40), (21, 38), (15, 34)]}
        west_diagonal = {**WEST_DIAGONAL,
                         "scarf": [(16, 32), (20, 34), (25, 34), (34, 31), (33, 37), (30, 42),
                                   (24, 47), (20, 44), (18, 41), (17, 37), (16, 35)],
                         "fold": [(18, 35), (22, 36), (27, 36), (32, 33), (30, 38),
                                  (27, 41), (24, 45), (21, 42), (20, 39)],
                         "collar": [(15, 31), (19, 32), (25, 32), (35, 30),
                                    (35, 33), (30, 36), (24, 38), (18, 36)]}
        west_forms = {**west_forms,
                      "scarf": [(15, 32), (19, 33), (25, 33), (31, 30), (31, 35), (29, 40),
                                (24, 46), (20, 43), (19, 40), (18, 36), (16, 35)],
                      "fold": [(18, 34), (23, 35), (27, 34), (30, 32), (29, 36),
                               (27, 39), (24, 44), (22, 41), (21, 37)],
                      "collar": [(16, 31), (20, 32), (26, 31), (32, 29),
                                 (33, 32), (30, 35), (24, 37), (19, 35)]}
    if outlined_bandana:
        # The wrap follows the measured neck silhouette. The right edge
        # turns down around the raised flank as the snake exits west.
        east_forms = {**east_forms,
                      "collar": [(21, 31), (24, 28), (28, 28), (34, 29),
                                 (39, 32), (35, 36), (29, 39), (24, 38)]}
        west_diagonal = {**west_diagonal,
                         "scarf": [(18, 32), (21, 33), (25, 34), (32, 31), (32, 36), (30, 40),
                                   (24, 46), (21, 43), (19, 41), (18, 37), (17, 35)],
                         "fold": [(19, 35), (22, 36), (27, 36), (31, 33), (30, 38),
                                  (27, 41), (24, 44), (22, 42), (20, 38)],
                         "collar": [(17, 30), (21, 29), (26, 29), (30, 28),
                                    (33, 31), (31, 35), (27, 38), (21, 38)]}
        west_forms = {**west_forms,
                      "scarf": [(22, 32), (25, 33), (29, 32), (33, 31), (33, 36), (31, 40),
                                (26, 46), (23, 44), (21, 41), (21, 37), (21, 35)],
                      "fold": [(23, 35), (26, 36), (30, 35), (32, 33), (32, 37),
                               (29, 41), (26, 44), (24, 42), (23, 38)],
                      "collar": [(19, 29), (22, 25), (26, 24), (30, 26),
                                 (34, 32), (33, 36), (29, 39), (23, 37)]}
    if broad_flap:
        east_forms = {**east_forms,
                      "scarf": [(22, 31), (28, 30), (36, 31), (46, 33), (44, 38),
                                (40, 43), (34, 50), (30, 46), (26, 41), (24, 37), (22, 35)],
                      "fold": [(24, 34), (29, 35), (36, 36), (43, 35), (41, 39),
                               (38, 42), (34, 48), (31, 44), (28, 40)]}
        east_diagonal = {**east_diagonal,
                         "scarf": [(18, 32), (25, 31), (34, 33), (44, 35), (42, 40),
                                   (38, 45), (32, 51), (27, 46), (23, 42), (20, 37), (18, 35)],
                         "fold": [(21, 35), (27, 37), (34, 38), (41, 37), (39, 42),
                                  (36, 45), (32, 49), (29, 46), (25, 41)]}
        south_forms = {**south_forms,
                       "scarf": [(11, 32), (17, 31), (24, 33), (41, 34), (39, 41),
                                 (34, 47), (27, 53), (22, 49), (17, 44), (14, 39), (11, 36)],
                       "fold": [(15, 36), (21, 38), (28, 39), (37, 37), (36, 42),
                                (31, 47), (27, 51), (23, 48), (19, 42)]}
        # The side collars and folds sit at matching heights on the
        # mirrored neck profiles. Keep the shared south drape in place.
        for name in ("scarf", "fold", "collar"):
            west_forms[name] = [(54 - x, y) for x, y in east_forms[name]]
            west_diagonal[name] = [(54 - x, y) for x, y in east_diagonal[name]]
    if stable_flap:
        # Match each front vertex to the same edge of the west flap.
        # Mirroring coordinates alone swaps the corners and collapses the
        # cloth during the first part of the interpolation.
        west_entry = {
            **west_diagonal,
            "scarf": [(10, 35), (17, 32), (26, 31), (36, 32), (35, 38),
                      (29, 45), (22, 51), (17, 47), (14, 42), (12, 39), (11, 36)],
            "fold": [(14, 36), (19, 37), (26, 36), (33, 35), (32, 40),
                     (27, 45), (22, 49), (19, 45), (16, 40)],
            "collar": [(13, 33), (17, 31), (24, 30), (34, 30),
                       (35, 34), (30, 37), (23, 38), (16, 36)],
        }
    for direction, keys in (("east", (east_forms, east_diagonal, south_forms)),
                            ("west", (south_forms, west_diagonal, west_forms))):
        atlas = Image.new("RGBA", (12 * SIZE[0], SIZE[1]))
        for index in range(12):
            key = min(index // 5, 1)
            phase = (index - 5 * key) / (5 if key == 0 else 6)
            if direction == "west" and index == 0:
                cel = Image.new("RGBA", SIZE)
                cel.paste(south, (14, 0))
            elif direction == "west":
                # A small part of the far-side knot clears the rising neck
                # late in the turn. Draw it behind the existing wrap.
                knot_peek = {8: (29, 30, 3), 9: (30, 29, 4),
                             10: (30, 28, 4), 11: (31, 28, 5)}.get(index) if west_knot else None
                mirrored_knot = None
                if matched_knots or compact_knots or broad_flap:
                    east_x, east_y, east_width = EAST_KNOT[0]
                    # At full west, reflect the east knot about the same
                    # 27-pixel socket column used to reflect the face.
                    mirrored_knot = {8: (28, 30, 5), 9: (29, 29, 6), 10: (30, 28, 8),
                                     11: (54 - east_x, east_y, east_width)}.get(index)
                pose_forms = (south_forms, west_entry) if stable_flap and index < 5 else keys[key:key+2]
                cel, face = draw_pose_layers(*pose_forms, phase, WEST_EYES[index],
                                             (7, 26, 5) if index == 1 and not broad_flap else None,
                                             0 if index <= 2 else -1, WEST_NOSE[index], 14,
                                             fitted_bandana=fitted_bandana,
                                             outlined_bandana=outlined_bandana,
                                             knot_peek=knot_peek, mirrored_knot=mirrored_knot,
                                             compact_knot=compact_knots, simple_knot=broad_flap)
                if symmetric:
                    face = reflect_face(east_faces[11 - index], 27, 41)
                if outlined_bandana:
                    ink_cloth_edge(cel)
                cel.alpha_composite(face)
            else:
                frontal_fix = fitted_bandana and index == 11
                eyes = [(20, 26), (34, 26)] if frontal_fix else EAST_EYES[index]
                nostrils = [(25, 32)] if frontal_fix else EAST_NOSE[index]
                cel, face = draw_pose_layers(*keys[key:key+2], phase, eyes,
                                             EAST_KNOT[index], 1 if index < 9 else 0, nostrils,
                                             fitted_bandana=fitted_bandana,
                                             outlined_bandana=outlined_bandana,
                                             compact_knot=compact_knots, simple_knot=broad_flap)
                if symmetric and index == 11:
                    face = centered_front(face, 27)
                if frontal_fix:
                    # The base of the knot belongs to the wrap. A one-pixel
                    # hole here makes the silhouette shader ink a dark spot.
                    ImageDraw.Draw(cel).polygon(
                        [(10, 27), (13, 27), (16, 30), (14, 33), (10, 32)],
                        fill=CLOTH_SHADE)
                east_faces.append(face)
                if outlined_bandana:
                    ink_cloth_edge(cel)
                cel.alpha_composite(face)
                if index == 11:
                    south = cel
            atlas.paste(cel, (SIZE[0] * index, 0))
        revision = "original-pixels-v9"
        if symmetric:
            revision = "balanced-faces-v10"
        if fitted_bandana:
            revision = "fitted-bandana-v11"
        if outlined_bandana:
            revision = "outlined-wrap-v12"
        if west_knot or matched_knots:
            if direction == "east":
                continue
            revision = "matched-knot-v14" if matched_knots else "knot-reveal-v13"
        if compact_knots:
            revision = "compact-knot-v15"
        if broad_flap:
            revision = "broad-flap-v16"
        if stable_flap:
            if direction == "east":
                continue
            revision = "stable-flap-v18"
        atlas.resize((atlas.width * 2, atlas.height * 2), NEAREST).save(
            RUNTIME / f"sluice-b-factory-{direction}-{revision}.png")


def save_body():
    strip = Image.new("RGBA", (40, 15), FOREST)
    draw = ImageDraw.Draw(strip)
    for x in range(-7, 43, 10):
        # Overlapping plates catch light on the upstream edge. Offset the
        # lower row and keep the golden markings on alternating plates.
        draw.polygon([(x, 1), (x+6, 0), (x+10, 2), (x+9, 5), (x+6, 7),
                      (x+2, 6), (x-1, 4)], fill=FERN)
        draw.polygon([(x, 2), (x+4, 1), (x+8, 1), (x+7, 3), (x+4, 4), (x+1, 4)], fill=LEAF)
        draw.line((x+1, 2, x+4, 1), fill=MOSS)
        draw.polygon([(x+4, 7), (x+8, 5), (x+12, 6), (x+14, 8), (x+11, 10),
                      (x+7, 10)], fill=FERN)
        draw.line((x+7, 7, x+11, 6), fill=LEAF)
    for x in (7, 27):
        draw.polygon(offset([(0, -3), (4, -1), (4, 1), (1, 4), (-2, 3), (-3, 0)],
                            x, 5), fill=GOLD_SHADE)
        draw.polygon(offset([(0, -2), (3, -1), (2, 1), (0, 2), (-2, 0)], x, 5), fill=GOLD)
        draw.line(offset([(-2, 0), (-1, -1), (0, -1)], x, 5), fill=GOLD_LIGHT)
    for x in range(-2, 40, 5):
        draw.polygon([(x, 11), (x+4, 11), (x+4, 12), (x+3, 13), (x, 13)], fill=JAW_MID)
        draw.line((x, 11, x+3, 11), fill=JAW_LIGHT)
        draw.line((x, 13, x+3, 13), fill=JAW_SHADE)
    draw.line((0, 14, 39, 14), fill=INK)
    strip.resize((80, 30), NEAREST).save(RUNTIME / "sluice-b-body-original-pixels-v9.png")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    mode = parser.add_mutually_exclusive_group()
    mode.add_argument("--symmetric", action="store_true", help="Paint the v10 balanced faces")
    mode.add_argument("--bandana", action="store_true", help="Paint the v11 fitted bandana")
    mode.add_argument("--outlined-wrap", action="store_true", help="Paint the v12 outlined wrap")
    mode.add_argument("--west-knot", action="store_true", help="Paint the v13 west-facing knot reveal")
    mode.add_argument("--matched-knots", action="store_true", help="Paint the v14 matching profile knots")
    mode.add_argument("--compact-knot", action="store_true", help="Paint the v15 compact knot")
    mode.add_argument("--broad-flap", action="store_true", help="Paint the v16 broad flap and small tie")
    mode.add_argument("--stable-flap", action="store_true", help="Paint the v18 front-to-west flap")
    args = parser.parse_args()
    broad = args.broad_flap or args.stable_flap
    outlined = (args.outlined_wrap or args.west_knot or args.matched_knots
                or args.compact_knot or broad)
    fitted = args.bandana or outlined
    save_heads(symmetric=args.symmetric or fitted, fitted_bandana=fitted,
               outlined_bandana=outlined, west_knot=args.west_knot, matched_knots=args.matched_knots,
               compact_knots=args.compact_knot, broad_flap=broad, stable_flap=args.stable_flap)
    if not (args.symmetric or fitted):
        save_body()
