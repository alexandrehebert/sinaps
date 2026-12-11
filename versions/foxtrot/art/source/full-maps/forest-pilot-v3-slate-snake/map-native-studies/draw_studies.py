"""Draw original snake concepts on a two-native-pixel grid and stage art reviews."""

from math import hypot
from pathlib import Path
import json
import runpy

from PIL import Image, ImageDraw


ROOT = Path(__file__).resolve().parent
MAPS = ROOT.parents[1]
PILOT = MAPS / "forest-pilot-v3"
SIZE = (220, 100)
PLACEMENT = (330, 604)
SCENE_AREA = (306, 639, 779, 811)

# Body stations are spine points and radii on the 2 px artwork grid.
CURVE = (
    ((14, 76), (39, 66), (78, 89), (92, 67), 0, 11),
    ((92, 67), (103, 51), (108, 37), (132, 42), 11, 12),
    ((132, 42), (154, 48), (160, 51), (177, 46), 12, 11),
)

# Each head is painted from contact-side shadow to the upward-facing planes.
# Coordinates are shared with the body, in two-native-pixel units.
DESIGNS = {
    "slate": {
        "title": "Slate",
        "colors": ("#333c41", "#435354", "#53676c", "#728788", "#9baba0"),
        "head": (
            (0, [(152,43),(157,36),(165,32),(180,28),(190,29),(197,34),(198,39),(206,44),(207,50),(202,55),(191,58),(168,57),(158,54)]),
            (1, [(152,42),(159,36),(169,33),(191,31),(196,35),(199,41),(206,45),(206,50),(201,53),(190,55),(171,55),(158,52)]),
            (2, [(153,41),(161,34),(174,30),(189,29),(197,34),(197,39),(205,44),(206,47),(195,48),(188,44),(174,45),(166,49),(156,48)]),
            (3, [(157,37),(168,33),(179,29),(190,29),(196,34),(192,36),(182,36),(174,38),(166,38),(162,40),(156,40)]),
            (4, [(169,33),(179,30),(189,30),(192,32),(177,32),(173,34),(166,34)]),
            (2, [(175,49),(183,46),(189,46),(195,49),(204,48),(204,51),(196,53),(185,53),(175,54),(168,52)]),
        ),
        "eye": (185, 40, "alert", "#b6bc92"),
    },
    "sage": {
        "title": "Fern",
        "colors": ("#364741", "#4e665a", "#647d6d", "#839f88", "#9cb49a"),
        "head": (
            (0, [(151,46),(155,39),(165,30),(175,28),(189,32),(200,37),(207,42),(207,46),(201,52),(186,57),(169,57),(158,54)]),
            (1, [(151,44),(157,38),(167,30),(178,30),(192,34),(201,38),(207,43),(205,47),(197,51),(188,54),(172,54),(157,51)]),
            (2, [(153,40),(161,34),(169,30),(177,28),(190,32),(198,36),(205,41),(203,45),(195,47),(186,46),(175,48),(164,49),(154,46)]),
            (3, [(158,38),(166,32),(172,29),(178,29),(188,32),(196,35),(198,38),(188,37),(177,38),(170,41),(160,42),(155,43)]),
            (4, [(164,34),(172,30),(178,30),(185,32),(177,32),(172,34),(166,35)]),
            (2, [(187,49),(195,47),(202,46),(200,49),(193,51),(180,53),(174,53),(178,51)]),
        ),
        "eye": (186, 39, "round", "#c9bd92"),
    },
    "limestone": {
        "title": "Limestone",
        "colors": ("#5b4544", "#816457", "#a7896e", "#c4a47d", "#dfbd8c"),
        "head": (
            (0, [(152,46),(156,36),(161,29),(171,27),(185,28),(194,32),(201,38),(204,44),(205,49),(201,55),(193,58),(175,58),(162,55),(156,51)]),
            (1, [(153,45),(157,36),(164,30),(174,28),(186,30),(196,34),(200,39),(204,45),(204,50),(199,54),(191,55),(178,55),(162,52),(155,49)]),
            (2, [(154,44),(157,37),(164,30),(176,28),(187,31),(194,33),(200,38),(202,42),(204,45),(199,48),(192,47),(183,48),(174,51),(162,50),(155,47)]),
            (3, [(158,37),(165,30),(175,28),(185,30),(191,34),(193,37),(183,37),(174,39),(168,43),(159,44),(155,44)]),
            (4, [(163,34),(168,30),(176,29),(183,31),(183,33),(173,33),(165,37),(159,39)]),
            (3, [(182,49),(191,46),(199,47),(203,46),(202,50),(197,52),(186,52),(179,53),(176,52)]),
        ),
        "eye": (184, 39, "calm", "#d4a270"),
    },
    "root": {
        "title": "Bark",
        "colors": ("#403337", "#5d3f3e", "#795047", "#9a5f51", "#b77b60"),
        "head": (
            (0, [(150,44),(155,36),(164,30),(175,25),(184,27),(190,33),(199,35),(206,40),(208,47),(205,54),(194,59),(177,59),(160,55)]),
            (1, [(151,44),(157,36),(164,31),(175,27),(183,28),(189,33),(199,36),(206,41),(207,48),(203,53),(194,56),(177,57),(160,53)]),
            (2, [(152,42),(158,35),(166,30),(175,26),(182,28),(188,33),(197,35),(204,39),(206,44),(202,47),(194,46),(186,47),(176,51),(163,50),(154,47)]),
            (3, [(154,41),(159,34),(167,30),(176,26),(182,28),(185,33),(175,34),(171,36),(169,41),(161,43)]),
            (4, [(163,34),(171,29),(177,27),(180,29),(175,31),(168,34),(163,37),(159,38)]),
            (3, [(182,49),(191,46),(200,47),(205,45),(204,50),(196,53),(185,53),(177,55),(174,53)]),
        ),
        "eye": (186, 39, "calm", "#d5aa74"),
    },
}


def stations():
    for p0, p1, p2, p3, start, end in CURVE:
        for step in range(51):
            t = step / 50
            u = 1 - t
            point = [
                u**3 * a + 3 * u * u * t * b + 3 * u * t * t * c + t**3 * d
                for a, b, c, d in zip(p0, p1, p2, p3)
            ]
            dx, dy = [
                u * u * (b - a) + 2 * u * t * (c - b) + t * t * (d - c)
                for a, b, c, d in zip(p0, p1, p2, p3)
            ]
            radius = start + (end - start) * t
            normal = (-dy / hypot(dx, dy) * radius, dx / hypot(dx, dy) * radius)
            yield point, normal


def stripe(draw, path, upper, lower, color):
    def edge(points, depth):
        return [(round(x + depth * nx), round(y + depth * ny)) for (x, y), (nx, ny) in points]

    draw.polygon(edge(path, upper) + edge(reversed(path), lower), fill=color)


def eye(draw, x, y, mood, highlight):
    def shape(points, color):
        draw.polygon([(x + dx, y + dy) for dx, dy in points], fill=color)

    if mood == "round":
        shape([(-4,1),(-3,-3),(0,-4),(3,-2),(3,2),(1,4),(-2,4)], "#343634")
        shape([(-2,0),(-1,-2),(1,-2),(2,0),(1,2),(-1,2)], highlight)
    elif mood == "alert":
        shape([(-5,-2),(-1,-1),(3,-2),(3,1),(1,3),(-2,3),(-4,1)], "#2d3336")
        shape([(-3,0),(0,1),(2,0),(1,2),(-2,2)], highlight)
    else:
        shape([(-4,1),(-3,-2),(1,-3),(3,-1),(3,2),(0,3),(-2,3)], "#3e3433")
        shape([(-2,0),(-1,-1),(2,-1),(2,1),(0,2),(-2,2)], highlight)
    draw.point((x + 1, y), fill="#2c3030")
    draw.point((x - 1, y), fill="#ded1ac")


def paint(name, design):
    colors = design["colors"]
    body = Image.new("RGBA", SIZE)
    draw = ImageDraw.Draw(body)
    path = list(stations())
    stripe(draw, path, -1.0, 1.0, colors[0])
    stripe(draw, path, -1.0, 0.72, colors[1])
    stripe(draw, path, -1.0, 0.32, colors[2])
    # Intermittent wide facet clusters leave the rest of the curve quiet.
    for section, depth in (((20, 64), -0.48), ((70, 112), -0.33), ((114, 148), -0.54)):
        stripe(draw, path[slice(*section)], -0.90, depth, colors[3])
    for idx, points in design["head"]:
        draw.polygon([(head_x(x), y) for x, y in points], fill=colors[idx])
    x, y, mood, highlight = design["eye"]
    eye(draw, head_x(x), y, mood, highlight)
    nose = {"slate": (201, 45), "sage": (202, 42), "limestone": (199, 44), "root": (202, 43)}
    nose_x, nose_y = nose[name]
    draw.point((head_x(nose_x), nose_y), fill=colors[0])
    return body


def head_x(x):
    # Register the authored head profiles against the map's 76 px shutter.
    # The eye itself retains its full drawn footprint after placement.
    return 154 + round((x - 154) * 0.75)


def scale(image, factor):
    return image.resize((image.width * factor, image.height * factor), Image.Resampling.NEAREST)


def stage(image):
    shadow = Image.new("RGBA", SIZE, "#54393d")
    shadow.putalpha(image.getchannel("A").point(lambda alpha: 84 if alpha else 0))
    placed = Image.new("RGBA", (SIZE[0] + 4, SIZE[1] + 4))
    placed.alpha_composite(shadow, (3, 3))
    placed.alpha_composite(image)
    return scale(placed, 2)


def ground():
    spec = json.loads((PILOT / "registration.json").read_text())["first_bites"]
    multiplier = spec["scale"]
    x, y = spec["translation"]
    with Image.open(PILOT / "first-bites-cleanup.png") as image:
        return image.convert("RGBA").transform(
            tuple(spec["canvas"]), Image.Transform.AFFINE,
            (1 / multiplier, 0, -x / multiplier, 0, 1 / multiplier, -y / multiplier),
            Image.Resampling.NEAREST,
        )


def main():
    output = ROOT / "art"
    output.mkdir(exist_ok=True)
    plates = runpy.run_path(str(MAPS / "forest-pilot-v1" / "review-v2" / "build-plates.py"))
    board = ground()
    reviews = []
    details = []
    for name, design in DESIGNS.items():
        actor = paint(name, design)
        native = scale(actor, 2)
        assert native.resize(actor.size, Image.Resampling.NEAREST).tobytes() == actor.tobytes()
        native.save(output / f"{name}-snake.png")
        scene = board.copy()
        scene.alpha_composite(stage(actor), PLACEMENT)
        scene.convert("RGB").save(output / f"{name}-first-bites.webp", lossless=True, method=4)
        reviews.append((design["title"], scene.crop(SCENE_AREA).convert("RGB")))
        # Same composition coordinates and magnification for every face.
        details.append((design["title"], scale(scene.crop((624, 649, 765, 735)).convert("RGB"), 3)))
    materials = [
        (title, board.crop(area).convert("RGB"))
        for title, area in (
            ("Fern", (115, 525, 285, 659)),
            ("Limestone and gate", (590, 122, 765, 256)),
            ("Root shadow", (2, 510, 169, 644)),
            ("Blue-gray canopy", (235, 25, 417, 159)),
        )
    ]
    plates["captioned"]([reviews[:2], reviews[2:], materials]).save(output / "four-snakes-at-1x.webp", lossless=True)
    plates["captioned"]([details[:2], details[2:]]).save(output / "four-faces-at-3x.webp", lossless=True)


if __name__ == "__main__":
    main()
