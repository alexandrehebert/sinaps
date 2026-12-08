"""Compose Portal Crossing's spindrift and glacier light in the full live map."""

import argparse
from math import exp, pi, sin
from random import Random

from PIL import Image, ImageDraw

from prepare_the_key_ambience import OUTPUT, SOURCE, at_native_scale

# Origin of the 15 × 7 board in the registered 1106 × 1008 capture.
ORIGIN = (88, 287)
GLINTS = ((18, 24), (136, 52), (246, 42), (377, 89), (480, 141),
          (544, 18), (662, 64), (893, 111), (768, 357), (351, 367))


def spindrift():
    image = Image.new("RGBA", (311, 84))
    for x in range(image.width):
        u = x / (image.width - 1)
        fade = sin(pi * u) ** 1.35
        for y in range(image.height):
            v = y / (image.height - 1)
            path = 0.71 - 0.41 * u + 0.07 * sin(u * 10)
            body = exp(-((v - path) / 0.135) ** 2)
            lift = exp(-((v - path + 0.16 + 0.045 * sin(u * 19)) / 0.095) ** 2)
            thin = exp(-((v - path - 0.10 + 0.06 * sin(u * 28)) / 0.035) ** 2)
            texture = 0.72 + 0.2 * sin(u * 67 - v * 22) + 0.08 * sin(u * 26 + v * 47)
            density = fade * texture * (0.70 * body + 0.54 * lift + 0.26 * thin)
            image.putpixel((x, y), (206, 230, 247, round(118 * density / 3) * 3))
    return at_native_scale(image)


def gorge_haze():
    layer = Image.new("RGBA", (60, 232))
    for y in range(layer.height):
        v = y / (layer.height - 1)
        for x in range(layer.width):
            u = x / (layer.width - 1)
            center = 0.53 + 0.13 * sin(v * 14.0) - 0.048 * sin(v * 39.0)
            plume = exp(-((u - center) / 0.24) ** 2)
            strip = exp(-((u - center + 0.13) / 0.15) ** 2)
            density = sin(pi * v) * sin(pi * u) ** 1.55 * (0.65 * plume + 0.28 * strip)
            density *= 0.80 + 0.20 * sin(v * 30.0 - u * 4.0)
            layer.putpixel((x, y), (146, 185, 217, round(105 * density / 3) * 3))
    return at_native_scale(layer)


def ice_glint(frame):
    cel = Image.new("RGBA", (11, 9))
    pen = ImageDraw.Draw(cel)
    reach = (0, 1, 3, 4, 3, 2, 1)[frame]
    pen.line((5 - reach, 4, 5 + reach, 4), fill=(177, 224, 246, 211))
    pen.line((5, 4 - max(0, reach - 1), 5, 4 + max(0, reach - 1)), fill=(194, 232, 250, 224))
    pen.point((5, 4), fill=(242, 249, 253, 255))
    if frame == 3:
        pen.point((2, 2), fill=(175, 218, 244, 200))
    return cel


def place(painting, layer, x, y, strength):
    tinted = layer.copy()
    tinted.putalpha(layer.getchannel("A").point(lambda alpha: round(alpha * strength)))
    painting.alpha_composite(tinted, (ORIGIN[0] + x, ORIGIN[1] + y))


def show_flakes(painting):
    rng = Random(410)
    sky = Image.new("RGBA", painting.size)
    pen = ImageDraw.Draw(sky)
    for _ in range(115):
        x = rng.randrange(18, painting.width - 12)
        y = rng.randrange(110, painting.height - 78)
        if (x - 282) ** 2 + (y - 478) ** 2 < 62 ** 2 or (x - 800) ** 2 + (y - 496) ** 2 < 51 ** 2:
            continue
        length = rng.choice((1, 1, 2, 3, 4, 6))
        pen.line((x, y, x + length, y - length // 3),
                 fill=(225, 240, 252, rng.randrange(68, 172)), width=rng.choice((1, 1, 2)))
    painting.alpha_composite(sky)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--compose-only", action="store_true")
    args = parser.parse_args()
    with Image.open(SOURCE / "snow-exit-shadow/portal-crossing.webp") as source:
        painting = source.convert("RGBA")
    drift, canyon = spindrift(), gorge_haze()
    place(painting, canyon, 374, -12, 0.76)
    place(painting, drift, -155, -37, 0.95)
    place(painting, drift, 214, 106, 0.77)
    place(painting, drift, 475, 303, 0.91)
    for index in (0, 3, 5, 8):
        x, y = GLINTS[index]
        place(painting, at_native_scale(ice_glint(3)), x - 11, y - 9, 0.82)
    show_flakes(painting)
    painting.save(SOURCE / "portal-crossing-spindrift.webp", lossless=True)
    if args.compose_only:
        return
    drift.save(OUTPUT / "snow-shelf-spindrift.png", optimize=True)
    canyon.save(OUTPUT / "snow-chasm-haze.png", optimize=True)
    strip = Image.new("RGBA", (11 * 7, 9))
    for frame in range(7):
        strip.paste(ice_glint(frame), (frame * 11, 0))
    at_native_scale(strip).save(OUTPUT / "snow-ice-glint.png", optimize=True)


if __name__ == "__main__":
    main()
