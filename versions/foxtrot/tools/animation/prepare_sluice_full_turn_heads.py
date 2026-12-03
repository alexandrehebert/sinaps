"""Cut the Foxtrot v19 heads from the original full-snake art sheets."""

import argparse

from PIL import Image, ImageDraw

from animation_factory import PROJECT, extract, source_path, write_json


SOURCE = "art/source/sluice-b-full-turn-v19"
CONCEPTS = "art/review/sluice-b-bandana-turn-concepts-v17"
SOURCES = {
    "approved": {"image": f"{CONCEPTS}/full-turn.png", "prompt": f"{CONCEPTS}/full-turn-prompt.txt"},
    "left-study": {"image": f"{CONCEPTS}/down-to-left.png", "prompt": f"{CONCEPTS}/down-to-left-prompt.txt"},
    "east": {"image": f"{SOURCE}/east-to-south-missing-angles.png",
             "prompt": f"{SOURCE}/east-to-south-missing-angles-prompt.txt"},
    "west": {"image": f"{SOURCE}/south-to-west-missing-angles.png",
             "prompt": f"{SOURCE}/south-to-west-missing-angles-prompt.txt"},
}
HEAD_SIZE = 160
SUFFIX = "full-turn-art-v19"
CUTOUTS = f"{SOURCE}/head-cutouts.png"
# Register the skull to the existing smooth profile-to-front travel.
# Values are reference positions within the 144-by-152 runtime cel.
CROWN_X = (
    (87, 85, 82, 79, 75, 71, 67, 63, 60, 57, 55, 53),
    (81, 81, 80, 78, 76, 72, 70, 66, 66, 64, 63, 62),
)

# Cuts are in source-sheet pixels. The crop includes paint around the jaw,
# collar, and tie. Its open side stops inside the neck that Godot draws.
EAST_START = [(304, 198), (325, 186), (346, 173), (377, 170), (406, 182), (417, 208),
              (413, 222), (399, 234), (374, 238), (354, 271), (342, 273), (322, 244),
              (312, 221), (302, 210)]
SOUTH = [(1325, 310), (1344, 302), (1360, 290), (1396, 290), (1414, 305), (1426, 332),
         (1420, 367), (1401, 399), (1384, 405), (1359, 386), (1344, 361), (1336, 340),
         (1325, 337)]
WEST_END = [(1111, 824), (1124, 808), (1149, 792), (1174, 792), (1198, 802),
            (1208, 818), (1225, 810), (1235, 828), (1225, 837), (1216, 853),
            (1208, 875), (1193, 898), (1169, 878), (1152, 855), (1126, 849),
            (1111, 840)]
WEST_STUDY = [(1104, 494), (1107, 473), (1125, 452), (1150, 447), (1181, 449),
              (1197, 467), (1205, 499), (1198, 522), (1177, 543), (1150, 559),
              (1141, 566), (1127, 549), (1113, 517), (1100, 511)]
WEST_STUDY_DIAGONAL = [(1791, 488), (1812, 463), (1839, 448), (1868, 448), (1890, 458),
                      (1900, 492), (1901, 512), (1881, 537), (1856, 559), (1845, 559),
                      (1820, 535), (1814, 523), (1795, 515), (1789, 503)]


def panel_box(index):
    column, row = index % 5, index // 5
    left, right = round(column * 1983 / 5), round((column + 1) * 1983 / 5)
    top, bottom = round(row * 793 / 2), round((row + 1) * 793 / 2)
    return [left, top, right - left, bottom - top]


def east_profile(index, knot_x, join_y):
    return "east", panel_box(index), [
        (knot_x-14, join_y-43), (knot_x+105, join_y-43), (knot_x+105, join_y+86),
        (knot_x-5, join_y+86), (knot_x+8, join_y+34), (knot_x+4, join_y+9),
        (knot_x-13, join_y+3),
    ], f"east-angle-{index+2:02d}"


def down_head(source, index, crown, left, right, bottom, socket_x):
    return source, panel_box(index), [
        (left, crown+24), (socket_x-21, crown+3), (socket_x-8, crown),
        (socket_x+14, crown), (socket_x+29, crown+11), (right, crown+30), (right, bottom),
        (left, bottom),
    ], f"{source}-angle-{index+2:02d}"


def west_profile(index, center, crown, tie_right):
    return "west", panel_box(index), [
        (center-70, crown-4), (center+12, crown-3), (center+25, crown+3),
        (center+34, crown+12), (center+43, crown+25), (tie_right, crown+30),
        (tie_right, crown+45), (center+43, crown+49), (center+31, crown+111),
        (center-70, crown+111),
    ], f"west-angle-{index+2:02d}"


EAST = [
    ("approved", [9, 9, 496, 494], EAST_START, "approved-east"),
    *[east_profile(i, *coords) for i, coords in enumerate(
        ((270, 187), (663, 187), (1056, 187), (1448, 188), (1841, 187), (266, 581)))],
    down_head("east", 6, 575, 645, 744, 680, 698),
    down_head("east", 7, 609, 1027, 1125, 712, 1080),
    down_head("east", 8, 628, 1422, 1519, 737, 1477),
    down_head("east", 9, 645, 1815, 1912, 752, 1870),
    ("approved", [1034, 9, 494, 494], SOUTH, "approved-south"),
]
WEST = [
    EAST[-1],
    down_head("west", 0, 233, 252, 345, 345, 299),
    down_head("west", 1, 233, 635, 740, 345, 686),
    ("left-study", [715, 13, 687, 716], WEST_STUDY, "approved-down-left"),
    down_head("west", 3, 240, 1408, 1517, 350, 1469),
    down_head("west", 4, 242, 1796, 1905, 352, 1861),
    ("left-study", [1416, 13, 687, 716], WEST_STUDY_DIAGONAL, "approved-left-diagonal"),
    *[west_profile(i, *coords) for i, coords in enumerate(
        ((645, 636, 705), (1014, 636, 1081), (1380, 636, 1453), (1750, 636, 1820)), start=6)],
    ("approved", [1034, 521, 494, 494], WEST_END, "approved-west"),
]

# These finer cuts follow the painted outline where it touches floor moss.
# The previous revision keeps its original masks for exact reproduction.
PAINTED_EDGE_CUTS = {
    "approved-south": [
        *SOUTH[:6], (1420, 367), (1412, 370), (1410, 374), (1409, 377),
        (1406, 380), (1405, 383), (1402, 385), (1399, 388), (1397, 390),
        (1389, 396), (1384, 402), *SOUTH[9:],
    ],
    "approved-down-left": [
        *WEST_STUDY[:6], (1198, 499), (1197, 503), (1197, 507), (1200, 510),
        (1199, 513), (1197, 517), (1194, 521), (1191, 525), (1189, 527),
        (1185, 531), (1181, 535), *WEST_STUDY[8:],
    ],
    "approved-left-diagonal": [
        *WEST_STUDY_DIAGONAL[:6], (1897, 503), (1897, 511), (1894, 521),
        *WEST_STUDY_DIAGONAL[7:],
    ],
    "approved-west": [
        *WEST_END[:6], (1216, 816), (1219, 822), (1222, 824), (1224, 829),
        (1225, 832), (1221, 836), *WEST_END[9:],
    ],
}


def largest_piece(mask):
    pixels = mask.load()
    pending = {(x, y) for y in range(mask.height) for x in range(mask.width) if pixels[x, y]}
    largest = []
    while pending:
        seed = pending.pop()
        stack = [seed]
        component = [seed]
        while stack:
            x, y = stack.pop()
            for neighbor in ((x-1, y), (x+1, y), (x, y-1), (x, y+1)):
                if neighbor in pending:
                    pending.remove(neighbor)
                    stack.append(neighbor)
                    component.append(neighbor)
        if len(component) > len(largest):
            largest = component
    clean = Image.new("L", mask.size)
    ImageDraw.Draw(clean).point(largest, fill=255)
    return clean


def cut_head(sheet, cut, blue_matte):
    left = min(x for x, _ in cut)
    top = min(y for _, y in cut)
    right = max(x for x, _ in cut) + 1
    bottom = max(y for _, y in cut) + 1
    image = sheet.crop((left, top, right, bottom))
    alpha = Image.new("L", image.size)
    ImageDraw.Draw(alpha).polygon([(x-left, y-top) for x, y in cut], fill=255)
    coverage = alpha.load()
    pixels = image.load()
    candidates = set()
    for y in range(image.height):
        for x in range(image.width):
            r, g, b, _ = pixels[x, y]
            matte = (b > 45 and b > 1.12*r and b > 1.05*g) if blue_matte else (
                r > 63 and r > 1.39*g and b > 0.52*g)
            if not coverage[x, y] or matte:
                candidates.add((x, y))
    # The matte and the orange cloth can share colors. Only remove
    # background that can be reached from outside the source outline.
    outside = [p for p in candidates
               if p[0] in (0, image.width-1) or p[1] in (0, image.height-1)]
    candidates.difference_update(outside)
    while outside:
        x, y = outside.pop()
        coverage[x, y] = 0
        for neighbor in ((x-1, y), (x+1, y), (x, y-1), (x, y+1)):
            if neighbor in candidates:
                candidates.remove(neighbor)
                outside.append(neighbor)
    alpha = largest_piece(alpha)
    image.putalpha(alpha)
    return image, alpha.getbbox()


def observed_landmarks(head, bounds, angle):
    left, top, right, floor = bounds
    alpha = head.getchannel("A")
    crown_x = [x for x in range(left, right) if any(alpha.getpixel((x,y)) for y in range(top, top+3))]
    tip_x = [x for x in range(left, right) if any(alpha.getpixel((x,y)) for y in range(floor-3, floor))]
    cream = Image.new("L", head.size)
    cream.putdata([255 if a and r >= 116 and g >= 95 and b > 0.63*r
                   and 0 <= r-g <= 66 else 0 for r,g,b,a in head.getdata()])
    muzzle = largest_piece(cream).getbbox()
    x0, y0, x1, y1 = muzzle
    # Track a consistent visible feature within each viewing sector.
    # The measurement is a marker for comparing cuts at the same yaw.
    if angle < 49:
        nose_x, observation = x1-1, "right cream edge"
    elif angle > 131:
        nose_x, observation = x0, "left cream edge"
    else:
        nose_x, observation = (x0+x1)/2, "cream muzzle midpoint"
    return ({"crown": [sum(crown_x)/len(crown_x), top], "nose": [nose_x, (y0+y1)/2],
             "jaw": [(x0+x1)/2, y1-1], "triangle": [sum(tip_x)/len(tip_x), floor-1]}, observation)


def main(painted_edge=False):
    suffix = "painted-edge-v20" if painted_edge else SUFFIX
    cutouts = f"{SOURCE}/head-cutouts-painted-edge-v20.png" if painted_edge else CUTOUTS
    manifest = PROJECT / f"animation/east-to-south-{suffix}.json"
    native_scene = ("archive/turn_studies/sluice_twelve_pose_turns_painted_edge_v20.tscn" if painted_edge
                    else "archive/turn_studies/sluice_twelve_pose_turns_full_turn_art_v19.tscn")
    snake_path = "Panel/Snake" if painted_edge else "Panel/SnakeRaster/Snake"
    sheets = {key: extract({"image": value["image"]}) for key, value in SOURCES.items()}
    atlases = Image.new("RGBA", (12 * HEAD_SIZE, 2 * HEAD_SIZE))
    turns = []
    for corner, sequence in enumerate((EAST, WEST)):
        turn = {"id": ("east-to-south", "south-to-west")[corner], "playback": "held",
                "socket": ([54, 83], [82, 83])[corner],
                "omit_poses": ([2, 3, 5, 7, 8, 10, 11], [2, 3, 5, 6, 8, 10, 11])[corner],
                "poses": []}
        for index, (source, panel, outline, artwork_id) in enumerate(sequence):
            if painted_edge:
                outline = PAINTED_EDGE_CUTS.get(artwork_id, outline)
            head, bounds = cut_head(sheets[source], outline, source in ("east", "west"))
            scale = (84 if artwork_id in ("approved-east", "approved-west") else 88) / (bounds[3] - bounds[1])
            position = (index * HEAD_SIZE, corner * HEAD_SIZE)
            atlases.paste(head, position)
            top = bounds[1]
            angle = corner*90 + index*90/11
            landmarks, observation = observed_landmarks(head, bounds, angle)
            socket = [landmarks["crown"][0] + (turn["socket"][0] - CROWN_X[corner][index]) / scale,
                      top + 61 / scale]
            points = [landmarks["crown"], landmarks["nose"], landmarks["jaw"],
                      [socket[0], round(socket[1], 2)]]
            turn["poses"].append({
                "pose": index + 1, "gaze_degrees": angle,
                "artwork_id": artwork_id, "full_snake": {"source": source, "crop": panel},
                "original": {**SOURCES[source], "crop": panel},
                "raster": {"image": cutouts, "crop": [*position, *head.size],
                           "socket": socket, "scale": scale},
                "landmarks": landmarks, "warp_points": points,
                "nose_observation": observation,
                "nose_note": "Measured on the largest connected cream jaw area.",
                "visibility": {},
            })
        turns.append(turn)
    atlases.save(source_path(cutouts))
    write_json(manifest, {
        "schema_version": 2, "id": f"east-to-south-{suffix}",
        "approved_source": SOURCES["approved"]["image"], "canvas": [144, 152],
        "cloth": {"triangle": "right", "knot": "left"},
        "full_snake_sources": SOURCES, "turns": turns,
        "native": {"scene": f"res://{native_scene}", "viewport": [528, 568],
                   **({"verify_painted_pixels": True} if painted_edge else {}),
                   "tile_pitch": 64, "grid_origin": [27, 35],
                   "turns": [{"id": turn["id"], "head": f"{snake_path}/{head}",
                              "entry_degrees": corner*90, "sweep_degrees": 90}
                             for corner, (turn, head) in enumerate(zip(turns, ("EastHead", "Head")))]},
        "thresholds": {"max_landmark_step_px": 14, "max_palette_step_rgb": 46,
                       "backward_tolerance_px": 1, "max_socket_error_px": 0.01,
                       "max_runtime_face_step_px": 8},
    })


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--painted-edge", action="store_true", help="Build the v20 cleaned source edges")
    main(parser.parse_args().painted_edge)
