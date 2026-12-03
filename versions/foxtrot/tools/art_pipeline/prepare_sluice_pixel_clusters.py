"""Paint Sluice B's eye, skin and cloth clusters on a 2×2 source-pixel grid."""

import json
from pathlib import Path

from PIL import Image, ImageDraw


FOXTROT = Path(__file__).resolve().parents[2]
RUNTIME = FOXTROT / "archive/art/runtime"
CELL = (144, 152)
GRID = (72, 76)
NEAREST = Image.Resampling.NEAREST
GREEN = ("#344820", "#405522", "#506727", "#627b2e", "#789039", "#91a54d")
GOLD = ("#846129", "#b5832d", "#d5a338", "#efc457")
CLOTH = ("#68401d", "#8e521f", "#ad6820", "#d48b24", "#ecae39", "#f7cc62")
EYE = {"d": "#282317", "p": "#161911", "a": "#b87528", "g": "#edb34a", "h": "#ffdfa1"}
PROFILE = (" dddd  ", "daggadd", " dhpga ", "  ddd  ")
TURN_EYE = ("dd   ", "dagd ", " dhpd", "  dad", "   d ")


def rgb(swatch):
    return tuple(bytes.fromhex(swatch[1:]))


def luma(pixel):
    red, green, blue, *_ = pixel
    return (299 * red + 587 * green + 114 * blue) / 1000


def green_skin(pixel):
    red, green, blue, alpha = pixel
    return alpha >= 128 and green >= red * 1.04 and green >= blue * 1.48 and green > 43


def warm(pixel):
    red, green, blue, alpha = pixel
    return alpha >= 128 and red >= 75 and red > green * 1.12 and blue < red * 0.56


def stepped(value, ramp, thresholds):
    return rgb(ramp[sum(value >= cut for cut in thresholds)])


def interior(source, x, y):
    return all(source[x+dx, y+dy][3] >= 128 for dx, dy in (
        (0, 0), (-1, 0), (1, 0), (0, -1), (0, 1)))


def paint_eye(image, source, eye, pattern, flip):
    cx, cy = (int(value) // 2 for value in eye)
    # Clean away the previous iris and lid inside the footprint, leaving
    # the jaw and silhouette to their own layers of paint.
    for y in range(cy - 2, cy + 3):
        for x in range(cx - 4, cx + 5):
            old = source[x, y]
            if interior(source, x, y) and (warm(old) or luma(old) < 56):
                image.putpixel((x, y), (*rgb(GREEN[1 if y < cy else 2]), old[3]))
    for row, line in enumerate(pattern):
        line = line[::-1] if flip else line
        for column, swatch in enumerate(line):
            if swatch == " ":
                continue
            x = cx + column - len(line) // 2
            y = cy + row - 2
            if interior(source, x, y):
                image.putpixel((x, y), (*rgb(EYE[swatch]), 255))


def paint_cel(cel, landmarks, faces_west):
    raster = cel.resize(GRID, NEAREST)
    source = raster.copy().load()
    tip_x, tip_y = (value / 2 for value in landmarks["triangle"])
    eyes = [eye for eye in (landmarks["eye_near"], landmarks["eye_far"]) if eye]
    brow_y = min(eye[1] for eye in eyes) / 2
    for y in range(1, GRID[1] - 1):
        cloth = [x for x in range(1, GRID[0] - 1) if warm(source[x, y])]
        flap = [x for x in cloth if y >= tip_y - 11 and abs(x - tip_x) <= 15]
        for x in range(1, GRID[0] - 1):
            original = source[x, y]
            if green_skin(original):
                value = luma(original)
                neighbors = [luma(source[x+dx, y+dy])
                             for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1))
                             if green_skin(source[x+dx, y+dy])]
                if neighbors:
                    value = (2 * value + sum(neighbors) / len(neighbors)) / 3
                color = stepped(value, GREEN, (65, 82, 102, 123, 148))
            elif x in flap:
                # The broad fold follows the neck at the top, then narrows
                # into a diagonal ridge down to the existing scarf tip.
                span = max(1, flap[-1] - flap[0])
                across = (x - flap[0]) / span
                if not faces_west:
                    across = 1 - across
                depth = tip_y - y
                value = luma(original)
                if value < 82:
                    color = rgb(CLOTH[1])
                elif 0.30 <= across <= 0.57 and depth >= 2:
                    color = rgb(CLOTH[4 if depth >= 5 else 3])
                elif across <= 0.25 or (depth >= 8 and value < 125):
                    color = rgb(CLOTH[2])
                else:
                    color = rgb(CLOTH[3])
            elif warm(original):
                is_marking = y < brow_y and any(green_skin(source[x+dx, y+dy])
                                                  for dx,dy in ((-1, 0), (1, 0), (0, -1), (0, 1)))
                if is_marking:
                    color = stepped(luma(original), GOLD, (105, 131, 171))
                else:
                    color = stepped(luma(original), CLOTH, (67, 92, 118, 146, 183))
            else:
                continue
            raster.putpixel((x, y), (*color, original[3]))

    for eye in eyes:
        flip = eye[0] > sum(point[0] for point in eyes) / len(eyes) if len(eyes) == 2 else faces_west
        paint_eye(raster, source, eye, TURN_EYE if len(eyes) == 2 else PROFILE, flip)

    # Copy only genuinely redrawn color blocks back into the registered cel.
    # Keep its original alpha mask and unedited paint at native precision.
    result = cel.copy()
    for y in range(GRID[1]):
        for x in range(GRID[0]):
            pixel = raster.getpixel((x, y))
            if pixel == source[x, y]:
                continue
            for sy in (2*y, 2*y+1):
                for sx in (2*x, 2*x+1):
                    alpha = cel.getpixel((sx, sy))[3]
                    if alpha >= 128:
                        result.putpixel((sx, sy), (*pixel[:3], alpha))
    return result


def paint_scale_strip():
    small = Image.new("RGBA", (40, 11))
    draw = ImageDraw.Draw(small)
    for y, color in enumerate((GREEN[0], GREEN[1], GREEN[2], GREEN[2], GREEN[3], GREEN[3],
                               GREEN[2], GREEN[2], GREEN[1], GREEN[1], GREEN[0])):
        draw.line((0, y, 39, y), fill=color)
    for x in (9, 29):
        draw.polygon([(x, 0), (x+5, 4), (x+3, 7), (x, 9), (x-3, 7), (x-5, 4)],
                     fill=GOLD[0])
        draw.polygon([(x, 0), (x+4, 3), (x+3, 6), (x, 7), (x-4, 4)], fill=GOLD[2])
        draw.polygon([(x, 1), (x+2, 3), (x, 5), (x-2, 4)], fill=GOLD[3])
        draw.line((x+9, 2, x+10, 2), fill=GOLD[1])
        draw.point((x+10, 1), fill=GOLD[2])
        draw.line((x+7, 9, x+8, 9), fill=GOLD[1])
    with Image.open(RUNTIME / "sluice-b-exact-poses-v1.png") as atlas:
        strip = atlas.crop((161, 214, 241, 244)).convert("RGBA")
    strip.paste(small.resize((80, 22), NEAREST))
    strip.save(RUNTIME / "sluice-b-body-pixel-clusters-v8.png")


def main():
    manifest = json.loads((FOXTROT / "animation/east-to-south-crown-rim-v6.json").read_text())
    painted_south = None
    for turn, direction in zip(manifest["turns"], ("east", "west")):
        with Image.open(RUNTIME / f"sluice-b-factory-{direction}-chin-v7.png") as atlas:
            atlas = atlas.convert("RGBA")
        for index, pose in enumerate(turn["poses"]):
            x = index * CELL[0]
            cel = atlas.crop((x, 0, x + CELL[0], CELL[1]))
            if direction == "west" and index == 0:
                # The same south drawing uses a socket 28 source pixels right.
                art = Image.new("RGBA", CELL)
                art.paste(painted_south, (28, 0))
            else:
                art = paint_cel(cel, pose["landmarks"], direction == "west")
            atlas.paste(art, (x, 0))
            if direction == "east" and index == len(turn["poses"]) - 1:
                painted_south = art
        atlas.save(RUNTIME / f"sluice-b-factory-{direction}-pixel-clusters-v8.png")
    paint_scale_strip()


if __name__ == "__main__":
    main()
