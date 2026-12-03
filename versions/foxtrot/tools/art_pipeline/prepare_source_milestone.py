#!/usr/bin/env python3
"""Extract native, unpainted layers from Alexandre's six-panel Sluice screenshot."""

import argparse
import math
from collections import deque
from pathlib import Path
from shutil import copyfile
from tempfile import TemporaryDirectory

from PIL import Image, ImageChops, ImageDraw, ImageFilter, ImageStat

FOXTROT = Path(__file__).resolve().parents[2]
MATTES = FOXTROT / "art/source/sluice-b-full-snake-turns-v23/mattes"
REGISTERED = FOXTROT / "archive/art/runtime/sluice-b-full-snake-v23/head"
DIAGONAL_SOURCE = FOXTROT / "art/source/sluice-diagonal-full-pose-v1.png"
OUTPUT = FOXTROT / "archive/art/runtime/sluice-source-milestone-v1"

PANEL = 495
HEAD_SIZE = (144, 152)
BODY_SIZE = (312, 30)
PANEL_X = 1034
# The older matte registration starts one pixel earlier than the visible board.
MATTE_X = 1033
POSES = {
    "down": ("south", 9, (1326, 263)),
    "left": ("west", 521, (1117, 778)),
}
TURN_HEAD_ORIGIN = (792, 778)
# Rightmost scarf texel per native row on the flattened source. At the few
# rows where body and cloth ink touch, the matte follows the cloth contour
# through the join. These coordinates select paint without recoloring it.
WRAP_RIGHT_EDGES = {
    "left": (62, (
        104, 103, 102, 101, 101, 101, 101, 101, 101, 102,
        101, 98, 98, 98, 98, 98, 98, 98, 97, 96,
        96, 96, 96, 96, 95, 94, 93, 93, 93, 93,
        93, 92, 91, 90, 89, 88, 89, 88, 87, 86,
        86, 85, 84, 83, 82, 81, 81, 80, 79, 79,
        76, 77, 76, 75, 74, 72,
    )),
    "turn": (74, (
        108, 107, 105, 103, 102, 102, 102, 102, 102, 100,
        100, 99, 99, 99, 99, 98, 97, 97, 97, 97,
        96, 95, 95, 95, 94, 93, 92, 91, 91, 90,
        90, 89, 88, 87, 86, 86, 85, 84, 83, 83,
        82, 81, 80, 78, 78, 76, 74, 74, 73, 71,
        70, 69, 69, 67, 66, 66, 64, 64, 65,
    )),
}
# These narrow regions contain the painted cast shadow outside the silhouette.
# The shadow stays in reference coordinates and retains the original composite RGB.
SHADOW_AREAS = {
    "down": [(94, 228), (348, 225), (368, 247), (368, 299), (386, 336),
             (388, 370), (354, 399), (307, 382), (294, 344), (325, 295),
             (323, 252), (108, 253)],
    "left": [(88, 343), (312, 350), (335, 336), (340, 116), (371, 145),
             (372, 325), (361, 355), (333, 385), (102, 386), (97, 373)],
}
# The tail-to-neck spine is traced on the source Down panel, in original pixels.
SOURCE_SPINE = [
    (1127, 232), (1140, 232), (1160, 231), (1344, 231), (1360, 232),
    (1369, 235), (1377, 242), (1381, 252), (1382, 264), (1382, 290),
]
# Native centerlines from tail tip through the exposed body to the neck socket.
# The last part of each path is covered by the head in the assembled sprite.
NATIVE_SPINES = {
    "down": [(1116, 232), (1339, 232), (1354, 233), (1367, 236), (1377, 246),
             (1381, 256), (1381, 312), (1380, 346)],
    "right": [(101, 116), (100, 144), (100, 197), (101, 215),
              (108, 229), (121, 237), (133, 239), (320, 239)],
    "left": [(1361, 628), (1375, 634), (1383, 647), (1385, 673), (1385, 820),
             (1383, 838), (1375, 850), (1365, 857), (1353, 860), (1171, 861)],
}


def image_with_alpha(source, alpha):
    transparent = Image.new("RGBA", source.size)
    transparent.paste(source.convert("RGBA"), (0, 0), alpha)
    transparent.putalpha(alpha)
    return transparent


def binary_alpha(image):
    return image.getchannel("A").point(lambda value: 255 if value >= 172 else 0)


def shadow_mask(reference, silhouette, pose):
    area = Image.new("L", reference.size)
    ImageDraw.Draw(area).polygon(SHADOW_AREAS[pose], fill=255)
    mask = Image.new("L", reference.size)
    for y in range(reference.height):
        for x in range(reference.width):
            if area.getpixel((x, y)) and not silhouette.getpixel((x, y)):
                red, green, blue = reference.getpixel((x, y))
                # Shadow darkens the terracotta while leaving its warm color visible.
                if 80 <= red < 192 and 32 <= green < 126 and red - green >= 21 and red - blue >= 28:
                    mask.putpixel((x, y), 255)
    return mask


def clear_board(source, reference, covered):
    board = reference.copy()
    # Match board positions across the six copies. The rectangles exclude the
    # three painted spans (tail, body, head) and nearby shadow in each donor.
    donors = [
        ((9, 9), [(70, 101, 127, 255), (85, 204, 350, 265), (290, 157, 411, 274)]),
        ((522, 9), [(58, 126, 114, 255), (74, 203, 349, 265), (296, 157, 421, 275)]),
        ((1034, 9), [(76, 194, 381, 256), (320, 211, 385, 398), (282, 275, 406, 404)]),
        ((9, 521), [(73, 192, 378, 254), (319, 208, 382, 390), (280, 271, 403, 414)]),
        ((522, 521), [(139, 127, 369, 190), (314, 133, 374, 377), (264, 273, 391, 396)]),
        ((1034, 521), [(75, 267, 374, 390), (319, 98, 380, 371)]),
    ]
    def cleared_samples(x, y):
        return [
            source.getpixel((ox + x, oy + y)) for (ox, oy), regions in donors
            if not any(x1 <= x <= x2 and y1 <= y <= y2 for x1, y1, x2, y2 in regions)
        ]

    for y in range(reference.height):
        for x in range(reference.width):
            if not covered.getpixel((x, y)):
                continue
            colors = cleared_samples(x, y)
            if not colors:
                # A nearby row at the same phase of the terracotta tile.
                colors = cleared_samples(x, y - 64) if y >= 64 else []
                if not colors and y < PANEL - 64:
                    colors = cleared_samples(x, y + 64)
            if not colors:
                colors = [source.getpixel((9 + x, 9 + y % 64))]
            colors.sort()
            board.putpixel((x, y), colors[len(colors) // 2])
    return board


def extract_pose(source, pose, output):
    direction, panel_y, head_origin = POSES[pose]
    upper_left = (PANEL_X, panel_y)
    reference = source.crop((*upper_left, PANEL_X + PANEL, panel_y + PANEL))
    matte = binary_alpha(Image.open(MATTES / f"straight-{direction}.png"))
    silhouette = Image.new("L", reference.size)
    silhouette.paste(matte, (MATTE_X - PANEL_X, 0))

    local = Image.new("L", reference.size)
    head_matte = binary_alpha(Image.open(REGISTERED / f"straight-{direction}.png"))
    head_offset = tuple(origin - start for origin, start in zip(head_origin, upper_left))
    local.paste(head_matte, head_offset)
    head_alpha = ImageChops.multiply(local, silhouette)
    body_alpha = ImageChops.subtract(silhouette.filter(ImageFilter.MaxFilter(3)), head_alpha)
    body_alpha = ImageChops.lighter(body_alpha, shadow_mask(reference, silhouette, pose))
    covered = ImageChops.lighter(head_alpha, body_alpha)

    board = clear_board(source, reference, covered)
    body = image_with_alpha(reference, body_alpha)
    head = image_with_alpha(reference, head_alpha)
    head_x, head_y = head_offset
    runtime = head.crop((head_x, head_y, head_x + HEAD_SIZE[0], head_y + HEAD_SIZE[1]))

    combined = Image.alpha_composite(Image.alpha_composite(board.convert("RGBA"), body), head)
    assert combined.convert("RGB").tobytes() == reference.tobytes()
    variants = {"reference": reference, "board": board, "body": body, "head": head, "runtime": runtime}
    for variant, image in variants.items():
        image.save(output / f"{pose}-{variant}.png")
    # Preserve the character paint separately from the original floor colors
    # so the grid-aligned view can translate it without carrying grout pixels.
    paint_alpha = ImageChops.subtract(silhouette, head_alpha)
    image_with_alpha(reference, paint_alpha).save(output / f"{pose}-grid-body.png")
    shadow = Image.new("L", reference.size)
    candidate_shadow = shadow_mask(reference, silhouette, pose)
    for y in range(reference.height):
        for x in range(reference.width):
            if not candidate_shadow.getpixel((x, y)):
                continue
            floor_red = board.getpixel((x, y))[0]
            red = reference.getpixel((x, y))[0]
            if floor_red >= 181 and floor_red - red >= 38:
                alpha = min(155, round(255 * (floor_red - red) / (floor_red - 76)))
                shadow.putpixel((x, y), alpha)
    shadow = shadow.filter(ImageFilter.MaxFilter(3)).filter(ImageFilter.MedianFilter(3))
    shadow_layer = Image.new("RGBA", reference.size, (76, 38, 33, 0))
    shadow_layer.putalpha(shadow)
    shadow_layer.save(output / f"{pose}-grid-shadow.png")
    print(f"{pose}: original and independent layers match pixel for pixel; runtime bounds {runtime.getbbox()}")


def turn_head(source):
    # The middle panel of the bottom row already paints the head looking into
    # the turn. Trace the outside edge of the face and wrap, leaving its body
    # and cast shadow on the board. Registration is a native-pixel crop.
    origin_x, origin_y = TURN_HEAD_ORIGIN
    outline = [
        (792, 837), (800, 828), (811, 814), (825, 807), (837, 802),
        (850, 802), (864, 806), (876, 816), (883, 829), (884, 845),
        (890, 839), (897, 835), (903, 841), (904, 849), (896, 855),
        (894, 869), (882, 885), (872, 898), (856, 911), (843, 900),
        (834, 886), (822, 870), (811, 869), (800, 861), (792, 852),
    ]
    frame = source.crop((origin_x, origin_y, origin_x + HEAD_SIZE[0], origin_y + HEAD_SIZE[1]))
    mask = Image.new("L", HEAD_SIZE)
    ImageDraw.Draw(mask).polygon([(x - origin_x, y - origin_y) for x, y in outline], fill=255)
    # The terracotta is warmer and redder than this panel's orange cloth.
    # Trim board or shadow caught by the hand-traced silhouette outside its core.
    interior = mask.filter(ImageFilter.MinFilter(7))
    for y in range(mask.height):
        for x in range(mask.width):
            if not mask.getpixel((x, y)) or interior.getpixel((x, y)):
                continue
            red, green, blue = frame.getpixel((x, y))
            if (red >= 202 and red - green > 75 and green < 155) or (
                90 < red < 165 and 38 < green < 96 and 28 < blue < 77 and red - green > 32
            ):
                mask.putpixel((x, y), 0)
    ImageDraw.floodfill(mask, (45, 60), 128)
    return image_with_alpha(frame, mask.point(lambda value: 255 if value == 128 else 0))


def restore_live_ink(sprite, source, pose):
    """Recover source ink clipped by the live head and wrap cutout."""
    result = sprite.copy()
    alpha = sprite.getchannel("A")
    origin = TURN_HEAD_ORIGIN if pose == "turn" else POSES[pose][2]
    crowns = {"down": (24, 92, 57), "turn": (2, 91, 59), "left": (1, 85, 49)}

    def ink_if_missing(x, y, color):
        red, green, blue, opacity = sprite.getpixel((x, y))
        if opacity and (max(red, green, blue) > 63 or red + green + blue > 138):
            result.putpixel((x, y), (*color, opacity))

    def copy_source_edge(x, y, direction, outer_limit, fallback, color):
        dx, dy = direction
        colors = {}
        dark_runs = []
        for offset in range(-5, outer_limit + 1):
            point_x, point_y = x + offset * dx, y + offset * dy
            rgb = source.getpixel((origin[0] + point_x, origin[1] + point_y))
            if 0 <= point_x < sprite.width and 0 <= point_y < sprite.height:
                colors[offset] = rgb
                if max(rgb) <= 66 and sum(rgb) <= 150:
                    if dark_runs and dark_runs[-1][-1] == offset - 1:
                        dark_runs[-1].append(offset)
                    else:
                        dark_runs.append([offset])
        paint = [run for run in dark_runs if len(run) >= 2 and run[0] <= 2 and run[-1] >= -1]
        if paint:
            run = min(paint, key=lambda offsets: (min(abs(offset) for offset in offsets), -len(offsets)))
            # The gap before an outward ink run is source cloth/skin, so
            # restore those original pixels too instead of leaving a halo.
            if run[-1] > 0:
                for offset in range(1, run[-1] + 1):
                    point = (x + offset * dx, y + offset * dy)
                    if not alpha.getpixel(point):
                        result.putpixel(point, (*colors[offset], 255))
            return
        for offset in range(fallback):
            point_x, point_y = x - offset * dx, y - offset * dy
            if 0 <= point_x < sprite.width and 0 <= point_y < sprite.height:
                ink_if_missing(point_x, point_y, color)

    left, right, bottom = crowns[pose]
    for x in range(left, right):
        edge = next((y for y in range(bottom + 1) if alpha.getpixel((x, y))), None)
        if edge is not None:
            copy_source_edge(x, edge, (0, -1), 2, 3, (25, 28, 19))

    # Put the original painted scarf and its outline on the cel. Only the
    # alpha boundary is traced; Godot draws these pixels as part of the head.
    if pose in WRAP_RIGHT_EDGES:
        first, edges = WRAP_RIGHT_EDGES[pose]
        for y, edge in enumerate(edges, start=first):
            old_edge = max(x for x in range(sprite.width) if alpha.getpixel((x, y)))
            for x in range(edge + 1, old_edge + 1):
                result.putpixel((x, y), (0, 0, 0, 0))
            for x in range(old_edge + 1, edge + 1):
                rgb = source.getpixel((origin[0] + x, origin[1] + y))
                result.putpixel((x, y), (*rgb, 255))
    return result


def register_turn_head(sprite):
    """Fit the turn cel to the Left head using only native source colors."""
    registered = Image.new("RGBA", sprite.size)
    # Measured rows for the crown, eye, jaw and scarf tip in the source cels.
    turn_rows = (22, 62, 94, 132)
    left_rows = (18, 49, 77, 117)
    width = 107
    for index in range(1, len(turn_rows)):
        first, last = turn_rows[index - 1:index + 1]
        top, bottom = left_rows[index - 1:index + 1]
        for y in range(top, bottom + int(index == len(turn_rows) - 1)):
            source_y = round(first + (y - top) * (last - first) / (bottom - top))
            row = sprite.crop((0, source_y, 113, source_y + 1))
            registered.paste(row.resize((width, 1), Image.Resampling.NEAREST), (0, y))
    return registered


def uniform_diagonal_head(source):
    """Extract the painted head and bandana from the full diagonal reference."""
    source = source.convert("RGBA")
    alpha = source.getchannel("A").point(lambda value: 255 if value >= 128 else 0)
    full_height = alpha.getbbox()[3] - alpha.getbbox()[1]
    crop = Image.new("L", source.size)
    # Trace the crown where it overlaps the top of the neck. Everywhere
    # else the generated silhouette already isolates the face and scarf.
    ImageDraw.Draw(crop).polygon([
        (430, 955), (498, 911), (547, 897), (558, 893), (601, 893),
        (611, 897), (626, 902), (641, 909), (651, 917), (661, 925),
        (765, 950), (765, 1230), (430, 1230),
    ], fill=255)
    source.putalpha(ImageChops.multiply(alpha, crop))
    head = source.crop(source.getbbox())
    scale = 346 / full_height
    native_size = (round(head.width * scale), round(head.height * scale))
    sprite = Image.new("RGBA", HEAD_SIZE)
    sprite.paste(head.resize(native_size, Image.Resampling.NEAREST), (0, 18))
    return sprite


def head_palette_layers(sprite, pose):
    """Keep the original silhouette and separate the paint from the exterior ink."""
    fill = sprite.copy()
    alpha = sprite.getchannel("A")
    inset = alpha.filter(ImageFilter.MinFilter(3))
    dark = {
        (x, y)
        for y in range(sprite.height) for x in range(sprite.width)
        if alpha.getpixel((x, y)) and max(sprite.getpixel((x, y))[:3]) < 61
    }
    perimeter = deque((x, y, 0) for x, y in dark if not inset.getpixel((x, y)))
    exterior = {(x, y) for x, y, _ in perimeter}
    while perimeter:
        x, y, depth = perimeter.popleft()
        if depth == 4:
            continue
        for point in ((x - 1, y), (x + 1, y), (x, y - 1), (x, y + 1)):
            if point in dark and point not in exterior:
                exterior.add(point)
                perimeter.append((*point, depth + 1))
    for x, y in exterior:
        neighbors = [
            (dx * dx + dy * dy, -int(inset.getpixel((x + dx, y + dy))), dy, dx)
            for dx in range(-6, 7) for dy in range(-6, 7)
            if 0 <= x + dx < sprite.width and 0 <= y + dy < sprite.height
            and alpha.getpixel((x + dx, y + dy)) and (x + dx, y + dy) not in dark
        ]
        if neighbors:
            _, _, dy, dx = min(neighbors)
            fill.putpixel((x, y), sprite.getpixel((x + dx, y + dy)))

    cloth_regions = {
        "down": [(0, 52), (23, 52), (23, 83), (39, 95), (70, 95), (86, 79),
                 (95, 71), (96, 145), (0, 145)],
        "right": [(41, 38), (67, 38), (76, 63), (103, 74), (113, 78), (113, 128), (39, 128)],
        "left": [(18, 78), (58, 73), (81, 59), (92, 39), (113, 39), (113, 128), (18, 128)],
        "diagonal": [(12, 73), (37, 71), (59, 64), (69, 55), (76, 39),
                     (100, 39), (100, 121), (12, 121)],
    }
    # Match the middle paint of the scarf across the three source drawings.
    green_mid = {"down": 139.0, "left": 145.0, "right": 145.0, "diagonal": 175.0}[pose]
    cloth = Image.new("L", sprite.size)
    ImageDraw.Draw(cloth).polygon(cloth_regions[pose], fill=255)
    palette = Image.new("RGBA", sprite.size)
    for y in range(sprite.height):
        for x in range(sprite.width):
            if not cloth.getpixel((x, y)):
                continue
            # Only original cloth can be tinted. Repairing the rim can borrow
            # nearby paint, and those borrowed pixels do not define the mask.
            red, green, blue, opacity = sprite.getpixel((x, y))
            if opacity and red - green > 24 and blue < green * 0.64:
                shade = min(255, round(green / green_mid * 128))
                palette.putpixel((x, y), (shade, 0, 0, 255))
    return fill, palette


def body_paint(source):
    matte = binary_alpha(Image.open(MATTES / "straight-south.png"))
    origin = (MATTE_X, POSES["down"][1])
    distances = [0.0]
    for start, end in zip(SOURCE_SPINE, SOURCE_SPINE[1:]):
        distances.append(distances[-1] + math.dist(start, end))
    paint = Image.new("RGB", BODY_SIZE)
    segment = 0
    for x in range(paint.width):
        station = distances[-1] * x / (paint.width - 1)
        while segment + 1 < len(SOURCE_SPINE) - 1 and station > distances[segment + 1]:
            segment += 1
        start, end = SOURCE_SPINE[segment:segment + 2]
        length = distances[segment + 1] - distances[segment]
        along = (station - distances[segment]) / length
        center = tuple(a + (b - a) * along for a, b in zip(start, end))
        normal = (-(end[1] - start[1]) / length, (end[0] - start[0]) / length)
        samples = []
        for half_pixel in range(-38, 39):
            sx, sy = (round(coord + side * half_pixel / 2) for coord, side in zip(center, normal))
            if matte.getpixel((sx - origin[0], sy - origin[1])):
                rgb = source.getpixel((sx, sy))
                # Drop the black perimeter: the live mesh receives its own outline.
                if max(rgb) > 79 or sum(rgb) >= 177:
                    samples.append(rgb)
        if not samples:
            raise ValueError(f"No interior source paint at {center}")
        if len(samples) > 32:
            samples = samples[2:-2]
        for y in range(paint.height):
            paint.putpixel((x, y), samples[round((len(samples) - 1) * y / (paint.height - 1))])
    return paint


def cream_color(color):
    red, green, blue = color
    return red >= 148 and green >= 125 and blue >= 81 and 5 <= red - green <= 51 and green - blue <= 81


def native_body_paint(source, pose):
    if pose == "right":
        direction, panel_y, head_origin = "east", 9, (266, 158)
        matte_x = 9
    else:
        direction, panel_y, head_origin = POSES[pose]
        matte_x = MATTE_X
    matte = binary_alpha(Image.open(MATTES / f"straight-{direction}.png"))
    head = binary_alpha(Image.open(REGISTERED / f"straight-{direction}.png"))
    line = NATIVE_SPINES[pose]
    distances = [0.0]
    for start, end in zip(line, line[1:]):
        distances.append(distances[-1] + math.dist(start, end))
    # One column per source pixel along the trail. Leave room at the hidden
    # neck to clamp the end without rescaling the visible diamond spacing.
    pitch_width = math.ceil(distances[-1]) + 1
    paint = Image.new("RGB", (pitch_width, 36))
    flank = Image.new("RGB", paint.size)
    segment = 0
    last_rows = [(91, 98, 65)] * paint.height
    belly_at_top = pose != "down"

    def olive_color(color):
        red, green, blue = color
        return red - green <= 16 and green - blue >= 5

    def sample_section(rows, native_flank, hidden_neck):
        first, last = rows[0][0], rows[-1][0]
        measured_span = last - first
        if hidden_neck:
            # A narrow section beside the cloth is only partially visible in
            # the source. Keep those texels at their original rows and borrow
            # olive from the preceding section for the covered part.
            visible = dict(rows)
            return [visible.get(row, last_rows[row] if not cream_color(last_rows[row])
                                else last_rows[paint.height - 1 - row])
                    for row in range(paint.height)]
        if native_flank and measured_span >= 10:
            # Keep the diamonds at their native cross-body positions. Mirror
            # only the small edge padding inside the source paint so it does
            # not repeat an identical color across several screen pixels.
            result = []
            flank_rows = [(row, color) for row, color in rows if olive_color(color)] or rows
            for row in range(paint.height):
                sample_row = row
                candidates = rows
                if row < first:
                    sample_row = min(last, first + (first - row))
                    candidates = flank_rows
                elif row > last:
                    sample_row = max(first, last - (row - last))
                    candidates = flank_rows
                result.append(min(candidates, key=lambda entry: abs(entry[0] - sample_row))[1])
            return result
        # Keep the scute-side texels at native width. Distribute the rest of
        # the measured cross-section across the flank instead of padding its
        # outer rows with one repeated sample at every longitude.
        keep = min(11, measured_span // 3)
        result = []
        for index in range(paint.height):
            distance = index if belly_at_top else paint.height - 1 - index
            source_distance = float(distance)
            if distance > keep:
                source_distance = keep + (distance - keep) * (measured_span - keep) / (paint.height - 1 - keep)
            sample_row = first + source_distance if belly_at_top else last - source_distance
            color = min(rows, key=lambda row: abs(row[0] - sample_row))[1]
            result.append(color)
        return result

    for x in range(paint.width):
        station = min(float(x), distances[-1])
        while segment + 1 < len(line) - 1 and station > distances[segment + 1]:
            segment += 1
        start, end = line[segment:segment + 2]
        length = distances[segment + 1] - distances[segment]
        along = (station - distances[segment]) / length
        center = tuple(a + (b - a) * along for a, b in zip(start, end))
        normal = (-(end[1] - start[1]) / length, (end[0] - start[0]) / length)
        if pose == "right":
            normal = (-normal[0], -normal[1])
        rows = []
        for y in range(paint.height):
            offset = y - (paint.height - 1) / 2
            # An even-width strip lands on half-pixels. Round them in a
            # consistent direction so a vertical section gets distinct
            # source columns instead of alternating duplicated samples.
            sx, sy = (math.floor(coord + side * offset + 0.5) for coord, side in zip(center, normal))
            local_x, local_y = sx - head_origin[0], sy - head_origin[1]
            if 0 <= local_x < head.width and 0 <= local_y < head.height and head.getpixel((local_x, local_y)):
                continue
            color = source.getpixel((sx, sy))
            if matte.getpixel((sx - matte_x, sy - panel_y)) and sum(color) >= 160:
                rows.append((y, color))
        if rows:
            last_rows = sample_section(rows, abs(normal[0]) > 0.84 or (pose == "right" and normal[1] <= -0.98),
                                       pose == "left" and x > paint.width - 90)
        elif x > paint.width // 2:
            # The exposed paint ends at the head matte. Extend a quiet olive
            # fill underneath it instead of stretching the final diamond.
            last_rows = [(91, 98, 65)] * paint.height
        olive_rows = [(row, color) for row, color in enumerate(last_rows) if olive_color(color)]
        if pose == "down" and normal[1] >= 0.995 and rows:
            if x < 43:
                # Invert the live taper when sampling the entire painted
                # cross-section. Mixing scaled and native rows here produced
                # two cream traces on a single edge of the tail.
                fraction = x / 43
                taper = fraction * fraction * (3 - 2 * fraction)
                half_width = 0.85 + (17.5 - 0.85) * taper
                for row in range(paint.height):
                    native_row = math.floor(17.5 + (2 * (row + 0.5) / paint.height - 1) * half_width)
                    last_rows[row] = min(rows, key=lambda entry: abs(entry[0] - native_row))[1]
                olive_rows = [(row, color) for row, color in enumerate(last_rows) if olive_color(color)]
            else:
                # Keep the painted belly rows at their native thickness
                # through the rest of the straight span.
                source_rows = dict(rows)
                for row in range(23, paint.height):
                    if row - 1 in source_rows:
                        last_rows[row] = source_rows[row - 1]
                    elif cream_color(last_rows[row]) and olive_rows:
                        last_rows[row] = min(olive_rows, key=lambda entry: abs(entry[0] - row))[1]
        if pose == "left" and abs(normal[1]) >= 0.98 and rows:
            # The mesh carries the shoulder lift. Keep the stripe at a fixed
            # depth through the straight span and into the rising silhouette.
            scutes = [color for row, color in rows if row <= 12 and cream_color(color)]
            for row in range(13):
                if cream_color(last_rows[row]) and olive_rows:
                    last_rows[row] = min(olive_rows, key=lambda entry: abs(entry[0] - row))[1]
            for row, color in enumerate(scutes[:6], start=3):
                last_rows[row] = color
        if pose == "right" and x >= paint.width - 27:
            # The scarf occludes the last columns in the painting. Carry
            # the intact stripe into the covered neck at the same depth;
            # the runtime collar contour supplies its upward curve.
            donor_x = x - 35
            olive_rows = [(row, color) for row, color in olive_rows if not cream_color(color)]
            for row, color in enumerate(last_rows):
                if cream_color(color):
                    if olive_rows:
                        last_rows[row] = min(olive_rows, key=lambda entry: abs(entry[0] - row))[1]
                    else:
                        last_rows[row] = paint.getpixel((donor_x, 14))
            for row in range(5, 10):
                last_rows[row] = paint.getpixel((donor_x, row))
        for y, color in enumerate(last_rows):
            paint.putpixel((x, y), color)
            # Only remove the cream paint at the expected belly edge. Keep
            # the same samples for the texture and markings everywhere else.
            near_belly = y >= 23 if pose == "down" else y <= 12
            if near_belly and cream_color(color):
                # The opposite flank supplies a distinct sample per texel.
                # A single substitute row made visible bars on the vertical.
                opposite = paint.height - 1 - y
                olive = min(olive_rows, key=lambda row: abs(row[0] - opposite))[1] if olive_rows else (91, 98, 65)
                flank.putpixel((x, y), olive)
            else:
                flank.putpixel((x, y), color)
    return paint, flank


def belly_separator_profile(painted_belly, seam_columns):
    """Separate the original scute seams from the longitudinal paint."""
    base = painted_belly.copy()
    radius = 2
    relief = [[0.0] * (2 * radius + 1) for _ in range(base.height)]
    for center in seam_columns:
        for y in range(base.height):
            left = painted_belly.getpixel((center - radius - 1, y))
            right = painted_belly.getpixel((center + radius + 1, y))
            for index, offset in enumerate(range(-radius, radius + 1)):
                x = center + offset
                t = (index + 1) / (2 * radius + 2)
                clean = tuple(round(a + (b - a) * t) for a, b in zip(left, right))
                marked = painted_belly.getpixel((x, y))
                relief[y][index] += max(0, clean[1] - marked[1])
                base.putpixel((x, y), clean)
    # Strengthen the sampled contrast and support it on the neighboring
    # texels so the seam is readable at 1×. Leave the lower cream edge intact.
    seam = []
    for row in relief[:-1]:
        shades = [round(value * 1.25 / len(seam_columns)) for value in row]
        shoulder = round(shades[radius] * 0.45)
        for index in (radius - 1, radius + 1):
            shades[index] = max(shades[index], shoulder)
        seam.append(tuple(shades))
    seam.append((0,) * (2 * radius + 1))
    return base, seam


def play_body_paint(down, down_olive, painted_belly, seam_columns):
    """Carry complete painted belly rows along the flexible body."""
    paint = down.copy()
    cream = Image.new("RGBA", down.size)
    stripe_start, tail_shoulder, socket = 20, 43, 312
    period = 2 * (painted_belly.width - 1)
    belly_base, seam = belly_separator_profile(painted_belly, seam_columns)
    seam_spacing = 22
    seam_radius = len(seam[0]) // 2
    # Use the original palette, but keep tiny taper pixels from alternating
    # between the brightest highlights and the darkest pieces of shading.
    belly_rows = range(painted_belly.height - 1, -1, -1)
    taper_colors = [
        tuple(ImageStat.Stat(painted_belly.crop((0, y, painted_belly.width, y + 1))).median)
        for y in belly_rows
    ]

    def pale_flank_pixel(color):
        red, green, blue = color
        return green >= 125 and blue >= 81 and red - green <= 51

    for x in range(socket + 1):
        # Reflect at the ends of the donor strip to keep its original pixel
        # pitch. The mesh narrows the cream toward the tail tip.
        phase = (x - tail_shoulder) % period
        stripe_x = min(phase, period - phase)
        donor = painted_belly if x < tail_shoulder else belly_base
        scutes = [donor.getpixel((stripe_x, y)) for y in belly_rows]
        if x >= tail_shoulder:
            seam_x = (x - tail_shoulder) % seam_spacing - seam_spacing // 2
            if abs(seam_x) <= seam_radius:
                scutes = [tuple(max(0, component - seam[y][seam_radius + seam_x]) for component in color)
                          for y, color in zip(belly_rows, scutes)]
        for row in range(23, paint.height):
            paint.putpixel((x, row), down_olive.getpixel((x, row)))
        if x < tail_shoulder:
            # Inverse sampling can duplicate pale highlights on the lower
            # flank, beside the stripe and below the gold tail marking.
            olive = [paint.getpixel((x, row)) for row in range(18, 28)
                     if not pale_flank_pixel(paint.getpixel((x, row)))]
            for row in range(22, paint.height):
                if pale_flank_pixel(paint.getpixel((x, row))):
                    paint.putpixel((x, row), olive[-1] if olive else (91, 98, 65))
            blend = max(0.0, (x - 27) / (tail_shoulder - 27))
            scutes = [tuple(round(a + (b - a) * blend) for a, b in zip(soft, original))
                      for soft, original in zip(taper_colors, scutes)]
        if x < stripe_start:
            # At this width the stripe would rasterize as isolated pixels.
            continue
        # The mesh makes the stripe rise at the neck. Keep the paint at a
        # fixed depth along the strip so it does not introduce a second bend.
        for depth, color in enumerate(scutes, start=3):
            row = paint.height - 1 - depth
            cream.putpixel((x, row), (*color, 255))
    composite = Image.alpha_composite(paint.convert("RGBA"), cream).convert("RGB")
    return composite, paint, cream


def vertical_body_paint(source, width):
    # Pair the marking centers in the playable strip with the full painted
    # cross-sections of the vertical tail, from the bottom-right source panel.
    marks = [(19, 686), (75, 733), (120, 780), (164, 686),
             (214, 733), (252, 780), (290, 733)]
    paint = Image.new("RGB", (width, 32))
    for x in range(width):
        center, source_center = min(marks, key=lambda mark: abs(x - mark[0]))
        source_y = source_center + max(-19, min(23, x - center))
        for row in range(paint.height):
            source_x = 1369 + row
            # The head and body outlines are applied in Godot. Reflect only
            # the couple of pixels beyond the ink-free source crop.
            source_x = max(source_x, 2 * 1372 - source_x)
            source_x = min(source_x, 2 * 1397 - source_x)
            paint.putpixel((x, row), source.getpixel((source_x, source_y)))
    return paint


def prepare_right(source, output):
    """Cut the actual right profile from the original top-left painting."""
    reference = source.crop((9, 9, 9 + PANEL, 9 + PANEL))
    silhouette = binary_alpha(Image.open(MATTES / "straight-east.png"))
    head_origin = (257, 149)  # Panel-local crop at the registered source socket.
    head_alpha = Image.new("L", reference.size)
    head_alpha.paste(binary_alpha(Image.open(REGISTERED / "straight-east.png")), head_origin)
    head_alpha = ImageChops.multiply(head_alpha, silhouette)
    head = image_with_alpha(reference, head_alpha)
    body = image_with_alpha(reference, ImageChops.subtract(silhouette, head_alpha))
    shadow = Image.new("RGBA", reference.size, (76, 38, 33, 0))
    area = Image.new("L", reference.size)
    ImageDraw.Draw(area).polygon([(67, 217), (302, 219), (313, 208), (393, 224),
                                  (397, 269), (324, 269), (81, 257)], fill=255)
    alpha = Image.new("L", reference.size)
    cleared = clear_board(source, reference, area)
    for y in range(205, 270):
        for x in range(65, 398):
            if area.getpixel((x, y)) and not silhouette.getpixel((x, y)):
                base = cleared.getpixel((x, y))[0]
                red, green, blue = reference.getpixel((x, y))
                if base >= 181 and base - red >= 38 and red - green >= 21 and red - blue >= 28:
                    alpha.putpixel((x, y), min(155, round(255 * (base - red) / (base - 76))))
    shadow.putalpha(alpha.filter(ImageFilter.MaxFilter(3)).filter(ImageFilter.MedianFilter(3)))
    runtime = head.crop((*head_origin, head_origin[0] + HEAD_SIZE[0], head_origin[1] + HEAD_SIZE[1]))
    fill, palette = head_palette_layers(runtime, "right")
    for name, image in {
        "reference": reference, "head": head,
        "grid-body": body, "grid-shadow": shadow, "head-fill": fill,
        "bandana-shades": palette,
    }.items():
        image.save(output / f"right-{name}.png")


def smooth_front_right_edge(fill, palette):
    """Round the Down cheek and cloth edge without moving the face."""
    contour = (
        (51, 89), (57, 92), (63, 94), (68, 94), (74, 93), (82, 91),
        (90, 91), (98, 89), (104, 87), (113, 83), (119, 79), (122, 76),
    )
    for (first_y, first_x), (last_y, last_x) in zip(contour, contour[1:]):
        for y in range(first_y, last_y):
            edge = round(first_x + (last_x - first_x) * (y - first_y) / (last_y - first_y))
            previous = fill.getchannel("A").crop((0, y, fill.width, y + 1)).getbbox()[2] - 1
            if edge < previous:
                for layer in (fill, palette):
                    layer.paste((0, 0, 0, 0), (edge + 1, y, previous + 1, y + 1))
            elif edge > previous:
                fill.paste(fill.getpixel((previous, y)), (previous + 1, y, edge + 1, y + 1))


def refine_runtime_faces(output):
    """Retouch the live muzzles and project the front brow mark into the turn."""
    front = Image.open(output / "down-head-fill.png").convert("RGBA")
    front_palette = Image.open(output / "down-bandana-shades.png").convert("RGBA")
    smooth_front_right_edge(front, front_palette)
    front.save(output / "down-head-fill.png")
    front_palette.save(output / "down-bandana-shades.png")
    mark = front.crop((47, 53, 57, 63))
    for y in range(mark.height):
        for x in range(mark.width):
            red, green, blue, opacity = mark.getpixel((x, y))
            if not (opacity and red > 125 and red - green > 22 and blue < green * 0.77):
                mark.putpixel((x, y), (0, 0, 0, 0))

    profiles = {
        "left": (
            (3, 3, 2, 2, 1, 1, 0, 0, 0, 0, 0, 0, 1, 1, 2, 3, 4, 4),
            ((63, 12, 16, 62), (64, 8, 17, 62), (65, 9, 17, 64)),
            (21, 38),
        ),
        "right": (
            (3, 3, 2, 2, 1, 1, 0, 0, 0, 0, 0, 1, 1, 2, 3, 4, 4, 5),
            ((63, 128, 137, 62), (64, 129, 136, 63), (65, 132, 136, 64)),
            (115, 37),
        ),
    }
    for facing, (trim_rows, mouth, brow) in profiles.items():
        path = output / f"{facing}-head-fill.png"
        fill = Image.open(path).convert("RGBA")
        # Touch only the tip contour; the eye, scale, and neck socket stay
        # in the same place. Godot reapplies its shared three-pixel rim.
        for y, trim in enumerate(trim_rows, start=47):
            for offset in range(trim):
                x = offset if facing == "left" else fill.width - 1 - offset
                fill.putpixel((x, y), (0, 0, 0, 0))
        for y, start, end, nearby in mouth:
            for x in range(start, end):
                if fill.getpixel((x, y))[3]:
                    red, green, blue, _ = fill.getpixel((x, nearby))
                    fill.putpixel((x, y), (red - 5, green - 5, blue - 5, 255))
        brow_mark = mark.resize((8, 9), Image.Resampling.NEAREST)
        if facing == "right":
            brow_mark = brow_mark.transpose(Image.Transpose.FLIP_LEFT_RIGHT)
        fill.alpha_composite(brow_mark, brow)
        fill.save(path)

    path = output / "diagonal-head-fill.png"
    fill = Image.open(path).convert("RGBA")
    fill.alpha_composite(mark.resize((8, 9), Image.Resampling.NEAREST), (18, 38))
    fill.alpha_composite(mark.resize((4, 6), Image.Resampling.NEAREST), (10, 37))
    fill.save(path)
    fill.transpose(Image.Transpose.FLIP_LEFT_RIGHT).save(output / "diagonal-right-head-fill.png")


def generate(source_path, output):
    source = Image.open(source_path).convert("RGB")
    if source.size != (1536, 1024):
        raise ValueError("Expected the original 1536×1024 six-panel image.")
    output.mkdir(parents=True, exist_ok=True)
    prepare_right(source, output)
    native_strips = {}
    for pose in ("down", "left", "right"):
        if pose != "right":
            extract_pose(source, pose, output)
        native, flank = native_body_paint(source, pose)
        native.save(output / f"{pose}-native-body.png")
        flank.save(output / f"{pose}-native-olive.png")
        native_strips[pose] = (native, flank)
    left_belly = source.crop((1244, 871, 1359, 876)).transpose(Image.Transpose.FLIP_LEFT_RIGHT)
    right_belly = source.crop((157, 248, 282, 253))
    # Hand-read seam centers in the original horizontal belly crops, with
    # the Left crop ordered from the tail toward the head.
    for prefix, belly, seams in (
        ("play", left_belly, (18, 40, 64, 86, 109)),
        ("play-right", right_belly, (21, 42, 66, 87, 108)),
    ):
        composite, base, cream = play_body_paint(*native_strips["down"], belly, seams)
        composite.save(output / f"{prefix}-native-body.png")
        base.save(output / f"{prefix}-native-base.png")
        cream.save(output / f"{prefix}-native-cream.png")
    vertical_body_paint(source, native_strips["down"][0].width).save(output / "vertical-native-body.png")
    turn_head(source).save(output / "turn-runtime.png")
    for pose in ("down", "turn", "left"):
        runtime = Image.open(output / f"{pose}-runtime.png").convert("RGBA")
        inked = restore_live_ink(runtime, source, pose)
        if pose == "turn":
            inked = register_turn_head(inked)
        inked.save(output / f"{pose}-live-ink.png")
    diagonal = uniform_diagonal_head(Image.open(DIAGONAL_SOURCE))
    diagonal.save(output / "turn-diagonal-uniform.png")
    source_art = Image.open(DIAGONAL_SOURCE).convert("RGBA")
    source_art.putalpha(source_art.getchannel("A").point(lambda value: 255 if value >= 128 else 0))
    full = source_art.crop(source_art.getbbox()).resize((92, 346), Image.Resampling.NEAREST)
    registered = Image.new("RGBA", (PANEL, PANEL))
    # Match the reference tail to frame 40 on the native left turn, then
    # reflect the character layer only. Keep the floor and guides upright.
    registered.paste(full, (360, 93))
    registered.transpose(Image.Transpose.FLIP_LEFT_RIGHT).save(
        output / "diagonal-right-reference.png")
    palette_sources = {
        "down": Image.open(output / "down-live-ink.png"),
        "diagonal": diagonal,
        "left": Image.open(output / "left-live-ink.png"),
    }
    for pose, sprite in palette_sources.items():
        fill, palette = head_palette_layers(sprite, pose)
        fill.save(output / f"{pose}-head-fill.png")
        palette.save(output / f"{pose}-bandana-shades.png")
        if pose == "diagonal":
            palette.transpose(Image.Transpose.FLIP_LEFT_RIGHT).save(
                output / "diagonal-right-bandana-shades.png")
    refine_runtime_faces(output)
    paint = body_paint(source)
    paint.save(output / "body-paint.png")
    west_flank = paint.transpose(Image.Transpose.FLIP_TOP_BOTTOM)
    # The mesh shader samples a horizontal cream section for the visible flank.
    # Keep its signal in the known horizontal part of the source through U=1.
    west_flank = west_flank.crop((12, 0, 218, BODY_SIZE[1]))
    west_flank.resize(BODY_SIZE, Image.Resampling.NEAREST).save(output / "body-west-flank.png")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("source", type=Path, help="Original 1536×1024 six-panel PNG")
    parser.add_argument("--output", type=Path, help="Keep all layers together in this output directory.")
    arguments = parser.parse_args()
    if arguments.output is not None:
        generate(arguments.source, arguments.output)
        return

    comparison = FOXTROT / "debug/sluice/art"
    comparison_files = {"diagonal-right-reference.png"}
    comparison_files.update(
        f"{facing}-{layer}.png"
        for facing in ("down", "left", "right")
        for layer in ("reference", "grid-body", "grid-shadow", "head")
    )
    with TemporaryDirectory() as staging:
        directory = Path(staging)
        generate(arguments.source, directory)
        for path in directory.glob("*.png"):
            target = comparison if path.name in comparison_files else OUTPUT
            copyfile(path, target / path.name)


if __name__ == "__main__":
    main()
