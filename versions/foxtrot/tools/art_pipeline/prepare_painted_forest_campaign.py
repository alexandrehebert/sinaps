"""Register the populated Forest paintings and split their moving layers."""
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

from map_registration import place_painting, shutter_frames

PROJECT = Path(__file__).resolve().parents[2]
SOURCE = PROJECT / "art/source/full-maps/forest-campaign-painted-v1"
OUTPUT = PROJECT / "game/sluice/art/biomes"

# All crop coordinates are in the source picture. Only the final uniform
# scale and the board origin change the static map's coordinate system.
MAPS = {
    "the-key": {
        "scale": 0.76, "origin": (-262, -193), "sill": (712, 254),
        "arch": ((656, 253), (656, 177), (664, 161), (680, 148),
                 (698, 141), (726, 141), (750, 151), (763, 168), (768, 185), (768, 253)),
        "lock": (713, 210),
        "clears": (((342, 572, 572, 803), (508, 345)), ((737, 645, 803, 693), (745, 709))),
    },
    "portal-crossing": {
        "source": "portal-crossing-simple-forest-populated.png",
        "scale": 0.735, "origin": (-39, -205), "sill": (1023, 279),
        "arch": ((978, 278), (978, 201), (985, 181), (1000, 167), (1016, 160),
                 (1035, 160), (1050, 168), (1064, 183), (1069, 204), (1069, 278)),
        "lock": (1022, 230),
        "clean_plate": "portal-crossing-simple-forest-terrain.png",
        "plate_clears": ((117, 430, 338, 651), (354, 448, 539, 612),
                         (742, 443, 951, 633), (957, 495, 1040, 554)),
    },
    "vortex-riff": {
        "source": "vortex-riff-keyhole-populated.png",
        "scale": 1.34, "origin": (-265, -255), "sill": (1748, 283),
        "arch": ((1715, 282), (1715, 230), (1720, 219), (1733, 210), (1744, 206),
                 (1757, 207), (1770, 214), (1778, 225), (1781, 234), (1781, 282)),
        "lock": (1748, 254),
        "clears": (((162, 281, 315, 427), (348, 394)), ((384, 304, 460, 377), (395, 398)),
                   ((735, 279, 887, 416), (435, 376)), ((1150, 272, 1310, 421), (1270, 376)),
                   ((1445, 420, 1500, 459), (1435, 383))),
        "arrows": ((527, 348), (672, 348), (1328, 348), (1470, 348),
                   (1611, 437), (1752, 438), (1754, 348)),
    },
    "threefold-gate": {
        "scale": 0.84, "origin": (-77, -146), "sill": (719, 321),
        "arch": ((672, 320), (672, 244), (679, 229), (693, 217), (711, 211),
                 (731, 211), (748, 219), (761, 231), (765, 245), (765, 320)),
        "clears": (((103, 702, 410, 845), (421, 602)), ((454, 801, 561, 905), (769, 831)),
                   ((281, 381, 428, 485), (419, 488)), ((871, 467, 1009, 574), (929, 667)),
                   ((573, 749, 718, 855), (689, 679))),
        "plates": ((355, 435), (941, 522), (647, 799)),
    },
}


def clean_patch(image, bounds, donor, *, source=None):
    """Feather clean floor under a baked-in moving subject."""
    left, top, right, bottom = bounds
    width, height = right - left, bottom - top
    donor_x, donor_y = donor
    patch = (image if source is None else source).crop(
        (donor_x, donor_y, donor_x + width, donor_y + height))
    mask = Image.new("L", (width, height))
    feather = min(12, min(width, height) // 6)
    ImageDraw.Draw(mask).rounded_rectangle((feather, feather, width - feather - 1,
                                            height - feather - 1), radius=feather, fill=255)
    mask = mask.filter(ImageFilter.GaussianBlur(feather / 2))
    image.paste(patch, (left, top), mask)


def place_at_board(point, origin, scale):
    return tuple(round(axis * scale + offset) for axis, offset in zip(point, origin, strict=True))


def gate_layers(painting, arch, registered, scale, target):
    polygon = [place_at_board(point, (0, 0), scale) for point in arch]
    xs, ys = zip(*polygon)
    box = min(xs), min(ys), max(xs) + 1, max(ys) + 1
    frames = shutter_frames(registered, {"crop": box, "aperture": polygon})
    width, height = frames[0].size
    atlas = Image.new("RGBA", (width * len(frames), height))
    for index, frame in enumerate(frames):
        atlas.paste(frame, (index * width, 0))
    atlas.save(target, optimize=True)

    # Replace the shutter in the still backdrop with the recessed passage.
    mask = Image.new("L", painting.size)
    ImageDraw.Draw(mask).polygon(arch, fill=255)
    left, top, right, bottom = mask.getbbox()
    aperture = painting.crop((left, top, right, bottom))
    colors = np.asarray(aperture, dtype=float)
    shade = np.linspace(0.08, 0.49, aperture.height)[:, None, None]
    aperture = Image.fromarray(np.uint8(colors * shade + np.array([11, 13, 10])))
    painting.paste(aperture, (left, top), mask.crop((left, top, right, bottom)).filter(ImageFilter.GaussianBlur(0.6)))
    return box[:2]


def controls(original, centers, scale, *, plate):
    # Extract small rings or engravings. Maintain the art's proportions
    # and place each sprite on its own existing gameplay anchor.
    width, height = (100, 76) if plate else (56, 44)
    atlas = Image.new("RGBA", (width * 2, height * len(centers)) if plate else (width * len(centers), height))
    for index, (x, y) in enumerate(centers):
        cel = place_painting(original, (width, height), scale,
                             (width / 2 - x * scale, height / 2 - y * scale)).convert("RGBA")
        alpha = Image.new("L", cel.size)
        inset = 3 if plate else 5
        ImageDraw.Draw(alpha).ellipse((inset, inset, width - inset - 1, height - inset - 1), fill=255)
        cel.putalpha(alpha.filter(ImageFilter.GaussianBlur(2)))
        if plate:
            pressed = cel.copy()
            ink = Image.new("RGBA", cel.size)
            ImageDraw.Draw(ink).ellipse((28, 26, 72, 46), fill=(94, 202, 132, 148))
            pressed.alpha_composite(ink.filter(ImageFilter.GaussianBlur(4)))
            atlas.paste(cel, (0, index * height))
            atlas.paste(pressed, (width, index * height))
        else:
            atlas.paste(cel, (index * width, 0))
    return atlas


def bake(output=OUTPUT, *, report=True):
    for name, map_art in MAPS.items():
        with Image.open(SOURCE / map_art.get("source", f"{name}-populated.png")) as image:
            original = image.convert("RGB")
        painting = original.copy()
        for bounds, donor in map_art.get("clears", ()):
            clean_patch(painting, bounds, donor)
        if "clean_plate" in map_art:
            with Image.open(SOURCE / map_art["clean_plate"]) as plate:
                for bounds in map_art["plate_clears"]:
                    clean_patch(painting, bounds, bounds[:2], source=plate)
        for x, y in map_art.get("arrows", ()):
            clean_patch(painting, (x - 29, y - 25, x + 29, y + 25), (x - 25, y + 40))
        scale, origin = map_art["scale"], map_art["origin"]
        size = tuple(round(side * scale) for side in painting.size)
        registered_closed = place_painting(original, size, scale, (0, 0))
        gate_xy = gate_layers(painting, map_art["arch"], registered_closed, scale,
                              output / f"forest-painted-{name}-shutter.png")
        ground = place_painting(painting, size, scale, (0, 0))
        ground.save(output / f"forest-painted-{name}-ground.png", optimize=True)
        if "plates" in map_art:
            controls(original, map_art["plates"], scale, plate=True).save(
                output / "forest-painted-threefold-gate-plates.png", optimize=True)
        if "arrows" in map_art:
            controls(original, map_art["arrows"], scale, plate=False).save(
                output / "forest-painted-vortex-riff-arrows.png", optimize=True)
        door_position = tuple(pixel + shift for pixel, shift in zip(gate_xy, origin, strict=True))
        lock = place_at_board(map_art.get("lock", map_art["sill"]), origin, scale)
        sill = place_at_board(map_art["sill"], origin, scale)
        keyhole = (lock[0] - sill[0], lock[1] - sill[1] + 8)
        if report:
            print(name, "origin", origin, "panel", door_position, "keyhole", keyhole, "sill", sill, "size", size)


if __name__ == "__main__":
    bake()
