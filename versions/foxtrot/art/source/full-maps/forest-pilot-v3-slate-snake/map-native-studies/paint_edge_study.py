"""Paint broad, irregular planes and selective edges for the map-only studies."""

from pathlib import Path
import runpy

from PIL import Image, ImageChops, ImageDraw


ROOT = Path(__file__).resolve().parent
OLD = runpy.run_path(str(ROOT / "draw_studies.py"))
OUTPUT = ROOT / "edge-study"

# Closed silhouettes in two-native-pixel artwork coordinates. The filled
# surface meets the map wherever no separate shaded plane reaches the edge.
BACK = [
    (12, 77), (19, 75), (23, 73), (33, 72), (37, 71), (49, 71), (54, 69),
    (61, 69), (66, 68), (72, 64), (76, 63), (76, 60), (81, 57), (83, 52),
    (88, 48), (93, 41), (100, 38), (103, 36), (113, 36), (117, 34),
    (124, 35), (128, 37), (139, 39), (144, 41), (153, 42), (158, 41),
]
HEADS = {
    "fern": [
        (162, 36), (168, 33), (174, 32), (180, 32), (185, 34), (191, 35),
        (194, 38), (199, 40), (202, 43), (202, 46), (198, 49), (198, 51),
        (192, 53), (183, 55), (165, 55), (160, 56),
    ],
    "limestone": [
        (160, 37), (163, 33), (167, 33), (168, 29), (181, 29), (186, 31),
        (190, 32), (190, 35), (196, 37), (200, 41), (200, 45), (203, 46),
        (201, 50), (196, 51), (193, 54), (186, 55), (173, 56), (163, 55),
    ],
}
BELLY = [
    (154, 57), (147, 58), (139, 57), (130, 55), (122, 55), (118, 54),
    (112, 56), (109, 60), (107, 61), (106, 66), (102, 70), (97, 73),
    (94, 76), (86, 78), (84, 80), (75, 82), (63, 82), (54, 81),
    (51, 80), (44, 79), (37, 77), (27, 77), (25, 76), (21, 77),
]

# Body planes follow the bend in broad, interlocking patches rather than as
# evenly spaced stripes. Facial planes have a different rhythm from the body.
UPPER = [
    (25, 74), (35, 71), (51, 70), (59, 69), (66, 68), (70, 65), (75, 65),
    (78, 59), (83, 56), (87, 48), (94, 42), (100, 37), (115, 33),
    (127, 35), (141, 39), (149, 42), (164, 40), (166, 44), (157, 47),
    (148, 46), (145, 47), (136, 44), (130, 45), (125, 42), (119, 44),
    (114, 43), (109, 46), (105, 46), (100, 50), (100, 53), (94, 55),
    (94, 59), (91, 60), (88, 65), (84, 66), (84, 69), (78, 70),
    (77, 73), (69, 74), (67, 76), (54, 76), (48, 74), (45, 75), (33, 74),
]
LOWER = [
    (12, 77), (23, 75), (39, 75), (47, 77), (64, 79), (72, 77), (80, 77),
    (83, 74), (88, 74), (93, 70), (97, 68), (99, 64), (104, 61), (107, 55),
    (113, 51), (119, 51), (123, 49), (132, 50), (135, 52), (149, 53),
    (157, 51), (163, 53), (174, 52), (188, 53), (197, 48), (202, 46),
    (207, 62), (146, 70), (103, 88), (26, 86),
]
DARK_CONTACT = [
    [(79, 81), (84, 77), (92, 75), (100, 69), (105, 61), (111, 58),
     (111, 63), (104, 73), (100, 75), (94, 80), (84, 83)],
    [(169, 55), (172, 53), (186, 53), (193, 51), (196, 51), (200, 48),
     (201, 49), (197, 54), (188, 56), (176, 57)],
]
STUDIES = {
    "fern": {
        "title": "Fern",
        "palette": ("#6f8776", "#89a08a", "#a2b097", "#566d62", "#49574d", "#363f38"),
        "head_light": [(155, 42), (163, 37), (169, 33), (181, 31), (188, 34),
                       (191, 36), (188, 39), (178, 38), (174, 41), (171, 41),
                       (167, 44), (163, 43)],
        "brow": [(174, 36), (178, 33), (183, 33), (185, 35), (191, 36),
                 (187, 37), (181, 37), (177, 39), (172, 39)],
    },
    "limestone": {
        "title": "Limestone",
        "palette": ("#a7896c", "#c4a27b", "#dbba89", "#876b57", "#705648", "#4f4038"),
        "head_light": [(156, 42), (161, 39), (164, 33), (170, 33), (172, 29),
                       (181, 28), (186, 31), (190, 35), (188, 38), (182, 38),
                       (179, 40), (176, 39), (171, 42), (165, 42), (160, 44)],
        "brow": [(166, 34), (171, 34), (172, 30), (181, 29), (185, 32),
                 (177, 32), (176, 34), (174, 34), (173, 36), (166, 37)],
    },
}


def paint(name):
    study = STUDIES[name]
    base, light, high, lower, contact, ink = study["palette"]
    silhouette = Image.new("L", OLD["SIZE"])
    ImageDraw.Draw(silhouette).polygon(BACK + HEADS[name] + BELLY, fill=255)
    actor = Image.new("RGBA", silhouette.size, base)
    draw = ImageDraw.Draw(actor)
    draw.polygon(LOWER, fill=lower)
    draw.polygon(UPPER, fill=light)
    for points in DARK_CONTACT:
        draw.polygon(points, fill=contact)
    draw.polygon(study["head_light"], fill=light)
    draw.polygon(study["brow"], fill=high)
    draw.polygon([(92, 46), (95, 42), (100, 40), (104, 37), (114, 36),
                  (118, 38), (110, 39), (106, 41), (101, 42), (100, 45), (96, 45)], fill=high)
    draw.polygon([(174, 41), (178, 39), (182, 39), (184, 41), (184, 44),
                  (181, 46), (177, 45), (175, 44)], fill=contact)
    draw.polygon([(177, 41), (181, 40), (183, 42), (182, 44), (178, 44)], fill="#b7ae83")
    draw.rectangle((180, 41, 181, 43), fill=ink)
    draw.point((179, 41), fill="#d1c6a0")
    draw.rectangle((194, 44, 195, 44), fill=contact)
    actor.putalpha(silhouette)
    return actor


def bake(name, ground):
    actor = paint(name)
    shadow = Image.new("RGBA", actor.size)
    draw = ImageDraw.Draw(shadow)
    color = (83, 55, 57, 86)
    draw.polygon([(16, 77), (34, 76), (66, 80), (84, 78), (95, 74), (102, 68),
                  (111, 58), (123, 54), (145, 56), (156, 57), (140, 62),
                  (117, 62), (113, 68), (105, 74), (99, 79), (93, 81), (81, 86),
                  (68, 86), (51, 84), (45, 81), (28, 81), (22, 79)], fill=color)
    draw.polygon([(153, 54), (175, 52), (196, 48), (203, 47), (206, 49), (206, 52),
                  (200, 55), (195, 56), (190, 59), (172, 60), (164, 58)], fill=color)
    scene = ground.copy()
    scene.alpha_composite(OLD["scale"](Image.alpha_composite(shadow, actor), 2), OLD["PLACEMENT"])
    OLD["scale"](actor, 2).save(OUTPUT / f"{name}-sprite.png")
    scene.convert("RGB").save(OUTPUT / f"{name}-first-bites.webp", lossless=True)
    return scene.convert("RGB")


def main():
    OUTPUT.mkdir(exist_ok=True)
    ground = OLD["ground"]()
    boards = {name: bake(name, ground) for name in STUDIES}
    crop = OLD["SCENE_AREA"]
    old = Image.open(ROOT / "art" / "sage-first-bites.webp").convert("RGB")
    scene_row = [
        ("Earlier Fern", old.crop(crop)),
        ("Fern / revised edges", boards["fern"].crop(crop)),
    ]
    material_row = [
        ("Map fern and roots", ground.crop((86, 488, 314, 661)).convert("RGB")),
        ("Map limestone", ground.crop((660, 810, 906, 997)).convert("RGB")),
        ("Limestone / revised edges", boards["limestone"].crop(crop)),
    ]
    plates = runpy.run_path(str(OLD["MAPS"] / "forest-pilot-v1" / "review-v2" / "build-plates.py"))
    plates["captioned"]([scene_row, material_row]).save(OUTPUT / "comparison-at-1x.webp", lossless=True)
    enlarged = [
        ("Earlier Fern", OLD["scale"](old.crop((620, 648, 756, 729)), 3)),
        ("Revised Fern", OLD["scale"](boards["fern"].crop((620, 648, 756, 729)), 3)),
    ]
    detail = [
        ("Fern leaf edge", OLD["scale"](ground.crop((159, 522, 295, 603)).convert("RGB"), 3)),
        ("Limestone edge", OLD["scale"](ground.crop((704, 823, 840, 904)).convert("RGB"), 3)),
    ]
    plates["captioned"]([enlarged, detail]).save(OUTPUT / "edges-at-3x.webp", lossless=True)


if __name__ == "__main__":
    main()
