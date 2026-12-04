"""Build native-pixel entrance cels from the registered Sluice forage atlas."""

from math import sin, pi

from PIL import Image, ImageDraw

from prepare_sluice_forage_v2 import CEL_SIZE, OUTPUT as FORAGE

OUTPUT = FORAGE.with_name("sluice-forage-entrances.png")
FRAMES = 8
SIZE = (CEL_SIZE, CEL_SIZE)


def empty():
    return Image.new("RGBA", SIZE)


def cel(atlas, column, row):
    x, y = column * CEL_SIZE, row * CEL_SIZE
    return atlas.crop((x, y, x + CEL_SIZE, y + CEL_SIZE))


def split_shadow(image):
    alpha = image.getchannel("A")
    shadow = empty()
    # Restore the ground shadow under the opaque sprite so it stays on the
    # tile as the sprite lifts. Its registered perimeter is visible in the cel.
    shadow_box = alpha.point(lambda a: 255 if 0 < a < 128 else 0).getbbox()
    left, top, right, bottom = shadow_box
    ImageDraw.Draw(shadow).ellipse((left, top, right - 1, bottom - 1), fill=(71, 38, 26, 109))
    body = image.copy()
    body.putalpha(alpha.point(lambda a: 255 if a >= 128 else 0))
    return body, shadow


def pose(image, pivot=(48, 48), shift=(0, 0), scale=(1, 1), angle=0):
    x, y = pivot
    dx, dy = shift
    sx, sy = scale
    image = image.transform(SIZE, Image.Transform.AFFINE,
                            (1 / sx, 0, x - (x + dx) / sx, 0, 1 / sy, y - (y + dy) / sy))
    return image.rotate(angle, center=(x + dx, y + dy))


def sway_rows(image, start, end, amount):
    """Bend a leaf or a stem while keeping its root joined to the sprite."""
    result = empty()
    for y in range(CEL_SIZE):
        weight = max(0, min(1, (y - start) / (end - start)))
        dx = round(amount * weight)
        result.paste(image.crop((0, y, CEL_SIZE, y + 1)), (dx, y))
    return result


def berry_pose(body, frame):
    # Compress adjacent regions by different amounts to send a ripple
    # through the cluster without breaking its connecting stems.
    result = empty()
    parts = []
    for index, (left, right) in enumerate(((14, 38), (38, 56), (56, 79))):
        age = max(0, min(1, (frame - index + 1) / 4))
        width = round((right - left) * (0.54 + 0.46 * age))
        parts.append(body.crop((left, 0, right, CEL_SIZE)).resize(
            (width, CEL_SIZE), Image.Resampling.NEAREST))
    x = 14 + (65 - sum(part.width for part in parts)) // 2
    for part in parts:
        result.paste(part, (x, 0))
        x += part.width
    return result


def mangosteen_pose(body, frame):
    # Draw the lid from the rind palette, then retract it to expose the pulp.
    cover = empty()
    draw = ImageDraw.Draw(cover)
    draw.ellipse((23, 28, 74, 66), fill=(57, 32, 45, 255))
    draw.ellipse((24, 29, 72, 59), fill=(107, 52, 66, 255))
    draw.arc((26, 31, 69, 58), 185, 295, fill=(146, 76, 86, 255), width=3)
    draw.line(((29, 42), (34, 37), (43, 34), (48, 34)), fill=(175, 87, 91, 255), width=2)
    height = (1, .86, .68, .48, .28, .13, .05, 0)[frame]
    if height:
        body.alpha_composite(pose(cover, pivot=(48, 29), scale=(1, height)))
    return body


def food_pose(item, body, frame):
    t = frame / (FRAMES - 1)
    remaining = 1 - t
    ground = (48, body.getbbox()[3] - 1)
    pulse = sin(t * pi) * remaining
    if item == 0:  # Crabapple drops, then the leaf flicks.
        bent = sway_rows(body, 31, 11, (0, 0, 0, 6, -4, 2, 0, 0)[frame])
        return pose(bent, ground, shift=(0, (-8, -6, -3, 0, -2, -1, 0, 0)[frame]),
                    scale=(1 + .06 * pulse, 1 - .15 * pulse))
    if item == 1:
        return berry_pose(body, frame)
    if item == 2:  # Pear rocks around the bottom of its crescent.
        return pose(body, ground, shift=(0, (-7, -4, 0, 0, 0, 0, 0, 0)[frame]),
                    angle=(0, -5, -15, -10, 5, 2, -1, 0)[frame])
    if item == 3:  # The fig rolls toward its painted cut face.
        return pose(body, ground, shift=(round(-5 * remaining), 0),
                    scale=(1 - .23 * remaining, 1), angle=24 * remaining ** 2)
    if item == 4:  # Squash vertically around the floor seam as the cap unfolds.
        return pose(body, ground, scale=((.52, .58, .68, .80, 1.08, 1.04, .98, 1)[frame],
                                         (.17, .29, .49, .74, 1.06, 1.02, .98, 1)[frame]))
    if item == 5:  # Cherries swing below the joined stems and tap.
        return pose(body, (53, 7), shift=(0, (-9, -6, -3, 0, 0, 0, 0, 0)[frame]),
                    angle=(-16, -10, 8, 13, -6, -3, 2, 0)[frame],
                    scale=(1 - .1 * pulse, 1))
    if item == 6:  # The prickly fruit pops out, with the outline stretching at the crest.
        return pose(body, ground, shift=(0, (0, -4, -9, -7, -3, 0, 0, 0)[frame]),
                    scale=((.78, .81, .91, 1.06, 1.02, 1.04, .99, 1)[frame],
                           (.36, .51, .75, .94, 1.04, .95, 1, 1)[frame]))
    if item == 7:
        return mangosteen_pose(body.copy(), frame)
    if item == 8:  # Chestnut rolls a short arc and settles on its pale patch.
        return pose(body, ground, shift=(round(-6 * remaining ** 2), 0),
                    angle=(24, 17, 12, 7, 1, -4, 2, 0)[frame])
    if item == 9:  # The foliage is visible before the bulb pulls free.
        bent = sway_rows(body, 38, 5, (0, 0, 2, -6, 5, -2, 1, 0)[frame])
        rooted = pose(bent, ground, shift=(0, (18, 14, 9, -4, -9, -4, 0, 0)[frame]),
                      scale=(1, (.74, .8, .89, 1, 1, .98, 1, 1)[frame]))
        if frame < 3:
            rooted.paste((0, 0, 0, 0), (0, ground[1], CEL_SIZE, CEL_SIZE))
        return rooted
    if item == 10:  # Pastry lands flat; its steam is painted on the effects strip.
        return pose(body, ground, shift=(0, (-9, -7, -4, 0, -2, -1, 0, 0)[frame]),
                    scale=(1 + .08 * pulse, 1 - .13 * pulse))
    if item == 11:  # Rice squashes into the wrap and springs back.
        return pose(body, ground, shift=(0, (-7, -4, 0, 0, 0, 0, 0, 0)[frame]),
                    scale=((1, 1, 1.12, 1.08, .98, .99, 1, 1)[frame],
                           (1, 1, .81, .9, 1.04, 1.02, 1, 1)[frame]))
    raise ValueError(f"Unknown forage item {item}")


INSECTS = (
    # Atlas columns plus signed x/y offsets in native pixels.
    ((3, 0, -8), (3, 0, -6), (3, 0, -3), (0, 0, 0),
     (0, 0, 1), (0, 0, 0), (0, 0, 0), (0, 0, 0)),
    ((3, -6, -8), (2, -4, -7), (2, -2, -5), (1, -1, -3),
     (1, 0, -1), (0, 0, 0), (0, 0, 0), (0, 0, 0)),
    ((3, -7, 2), (2, -5, -6), (2, -3, -9), (1, -1, -6),
     (3, 0, 1), (3, 0, 1), (0, 0, 0), (0, 0, 0)),
)

DUST = (194, 132, 73)
GRIT = (189, 143, 103)
LEAF = (115, 133, 64)
CREAM = (247, 218, 160)
# Start frame, ground anchor, and native-pixel palette. The bits move out
# along the ground plane behind the snake.
FLECKS = {
    0: (3, (48, 67), DUST), 4: (2, (48, 62), GRIT),
    6: (2, (48, 70), GRIT), 8: (3, (44, 70), DUST),
    9: (2, (48, 67), GRIT), 12: (3, (48, 70), DUST),
    14: (4, (48, 65), DUST),
}


def detail_pose(item, frame):
    effects = empty()
    draw = ImageDraw.Draw(effects)
    if item in FLECKS:
        start, (x, y), color = FLECKS[item]
        age = frame - start
        if 0 <= age <= 4:
            for dx, dy, width in ((-18, 0, 3), (17, -1, 2), (13, 3, 2), (-10, 2, 2)):
                px = x + dx + round(dx * .17 * age)
                py = y + dy - (0, 1, 2, 1, 0)[age]
                draw.rectangle((px, py, px + width - 1, py + int(width == 3)),
                               fill=(*color, 240 - 40 * age))
    if item == 0 and 3 <= frame <= 6:
        x, y = 75 + 2 * frame, 12 - frame
        draw.line((x, y, x + 1, y + 1), fill=(*LEAF, 220))
    if item in (4, 9) and frame < 4:
        y = 63 if item == 4 else 68
        draw.line(((39, y + 1), (44, y + 1), (47, y), (53, y), (57, y + 1)),
                  fill=(77, 46, 33, 175 - 30 * frame))
    if item == 6 and 2 <= frame <= 5:
        for x, y, dx in ((32, 25, -1), (60, 29, 1), (68, 42, 1)):
            draw.line((x + dx * frame, y - frame, x + dx * (frame + 1), y - frame - 1),
                      fill=(*CREAM, 255 - frame * 24))
    if item == 10 and 3 <= frame <= 7:
        age = frame - 3
        x, y = 56 + age, 34 - age * 5
        color = (*CREAM, 180 - age * 32)
        draw.line(((x, y), (x + 2, y - 2), (x + 2, y - 4), (x + 5, y - 6)),
                  fill=color, width=2)
    if item == 11 and 2 <= frame <= 6:
        age = frame - 2
        for x, y, dx in ((39, 22, -1), (58, 22, 1)):
            draw.line((x + dx * age * 2, y - age, x + dx * age * 2 + 1, y - age - 1),
                      fill=(87, 62, 43, 255 - age * 42))
    return effects


def main():
    with Image.open(FORAGE) as source:
        atlas = source.convert("RGBA")
    result = Image.new("RGBA", (CEL_SIZE * FRAMES * 2, CEL_SIZE * 15))
    for item in range(15):
        row = item // 4 if item < 12 else item - 9
        column = item % 4 if item < 12 else 0
        resting = cel(atlas, column, row)
        body, shadow = split_shadow(resting)
        for frame in range(FRAMES):
            composite = resting
            if frame < FRAMES - 1:
                if item < 12:
                    sprite = food_pose(item, body, frame)
                else:
                    column, dx, dy = INSECTS[item - 12][frame]
                    insect, _ = split_shadow(cel(atlas, column, row))
                    sprite = pose(insect, shift=(dx, dy))
                composite = pose(shadow, pivot=(48, shadow.getbbox()[3] - 3),
                                 scale=(.78 + .22 * frame / (FRAMES - 1), 1))
                composite.alpha_composite(sprite)
            result.paste(composite, (frame * CEL_SIZE, item * CEL_SIZE))
            result.paste(detail_pose(item, frame), ((FRAMES + frame) * CEL_SIZE, item * CEL_SIZE))
    result.save(OUTPUT, optimize=True)


if __name__ == "__main__":
    main()
