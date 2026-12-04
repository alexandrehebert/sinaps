#!/usr/bin/env python3
"""Build registered personality cels from the current Sluice snake artwork."""

import argparse
import math
from pathlib import Path

from PIL import Image, ImageChops, ImageDraw, ImageFilter

from retouch_sluice_muzzle import retouch_cream_spans


FOXTROT = Path(__file__).resolve().parents[2]
ART = FOXTROT / "game/sluice/art"
HEADS = ART / "heads"
FALLEN = {
    facing: HEADS / "defeat/shadowed-eyes" / f"{facing}.png"
    for facing in ("right", "down", "left")
}
FALLEN["up"] = HEADS / "defeat/pixel-bandana/up.png"

# Primary visible eye, side toward the cheek, and optional far eye.
FACE = {
    "right": ((107, 47), -1, None),
    "right-down-early": ((107, 50), -1, (135, 48)),
    "down-right": ((106, 52), -1, (140, 50)),
    "right-down-late": ((90, 57), -1, (125, 56)),
    "down": ((34, 66), -1, (74, 66)),
    "left-down-late": ((70, 57), 1, (35, 56)),
    "down-left": ((44, 53), 1, (12, 51)),
    "left-down-early": ((52, 50), 1, (24, 48)),
    "left": ((40, 50), 1, None),
    "left-up-early": ((56, 62), 1, None),
    "right-up-early": ((124, 61), -1, None),
}

# The scale and marking ramps share a cream underside so the scutes
# continue directly into each jaw.
LOOKS = {
    "coral": ((163, 88, 116), (103, 48, 74)),
    "cyan": ((68, 91, 105), (186, 204, 194)),
    "ivory": ((113, 91, 113), (213, 183, 154)),
}
REPEAT_START = 81
REPEAT_WIDTH = 49
SELECTOR_SIZE = (976, 704)
# Registration in the selector crop. The two marks on the purple snout
# and the freckles on Coral's cheek sit outside these cream paint spans.
CORAL_SELECTOR_MUZZLE = tuple(
    (y, start, end)
    for top, bottom, start, end in ((374, 383, 696, 706), (372, 380, 723, 731))
    for y in range(top, bottom)
)


def tint(tone, delta):
    return tuple(max(0, min(255, channel + delta)) for channel in tone)


def skin(pixel):
    r, g, b, a = pixel
    return a and g >= r - 8 and g >= b + 8


def cream(pixel):
    r, g, b, a = pixel
    return a > 230 and r > 165 and g > 144 and b >= r * 0.64


def block_of_speckles(x, y):
    return (x * 17 + y * 11 + x * y * 7) % 47 < 3


def amber(pixel):
    r, g, b, a = pixel
    return a > 204 and r >= 143 and r - g > 25 and g > b and b < 125


def paint_eye(image, center, outward, look, squint):
    """Repaint the iris and pupil together so the lid has a continuous edge."""
    cx, cy = center
    pixels = image.load()
    rows = {}
    for y in range(max(0, cy - 5), min(image.height, cy + 6)):
        iris = [x for x in range(max(0, cx - 9), min(image.width, cx + 10)) if amber(pixels[x, y])]
        if len(iris) >= 2:
            rows[y] = (iris[0], iris[-1])
    if not rows or max(right - left for left, right in rows.values()) < 4:
        return

    skin_tone = LOOKS[look][0]
    last_lid_row = max(rows) - 2
    for y, (left, right) in rows.items():
        for x in range(left, right + 1):
            r, g, b, a = pixels[x, y]
            distance = (x - cx) * outward
            if look == "cyan":
                # The upper rim descends toward the muzzle in every angle.
                lid = cy - 1 - round(distance * 0.46)
            elif look == "ivory":
                # The corners lift slightly around the heavy, curved lid.
                lid = cy + 1 - round((distance / 5) ** 2)
            else:
                lid = cy - 1 - round(distance * 0.22) if squint else cy - 6
            lid = min(lid, last_lid_row)
            if y <= lid and a > 204:
                pixels[x, y] = (*tint(skin_tone, -50 if y == lid else -18), a)
            elif look == "coral" and amber((r, g, b, a)):
                pixels[x, y] = (*tint((r, g, b), 8), a)


def reshape_crown(image, box, face, look):
    left, top, right, _ = box
    x_mid = (left + right) * 0.5
    # Keep the lower crown, eyes, muzzle and neck registration untouched.
    end = min(top + 25, face[0][1] - 9) if face else top + 23
    source = image.copy()
    pixels = image.load()
    for y in range(top, end):
        weight = (end - y) / (end - top)
        for x in range(max(0, left - 4), min(image.width, right + 4)):
            if look == "cyan":
                source_x = x
                source_y = y - round(4 * weight)
            else:
                width_delta = 0.12 if look == "coral" else -0.12
                source_x = round(x_mid + (x - x_mid) / (1 + width_delta * weight))
                source_y = y
            pixels[x, y] = (
                source.getpixel((source_x, source_y))
                if 0 <= source_x < image.width and 0 <= source_y < image.height
                else (0, 0, 0, 0)
            )


def paint_head(source, facing, box, look):
    result = source.convert("RGBA")
    face = FACE.get(facing)
    reshape_crown(result, box, face, look)
    pixels = result.load()
    tone, mark = LOOKS[look]
    eyes = [eye for eye in (face[0], face[2]) if eye is not None] if face else []
    for y in range(result.height):
        for x in range(result.width):
            r, g, b, a = pixels[x, y]
            # Charlie's golden forehead marks lie above the iris, including
            # the sliver on the far side of some three-quarter cels.
            gold = eyes and y < face[0][1] - 3 and r > 112 and r - g > 13 and g - b > 18
            if gold:
                gold = all(abs(x - ex) > 10 or abs(y - ey) > 6 for ex, ey in eyes)
            if skin(pixels[x, y]) or (a and gold):
                shade = (g - 119) if not gold else 1
                color = tint(tone, shade)
                if look == "ivory" and y < box[1] + 23 and shade > -32 and block_of_speckles(x // 2, y // 2):
                    color = tint(mark, -20)
                pixels[x, y] = (*color, a)
    if not face:
        return result

    (eye_x, eye_y), cheek_side, _ = face
    if look == "coral":
        # The elevated brow and freckles stay on the lit cheek as it turns.
        brow = Image.new("1", result.size)
        lift = 3 if cheek_side == -1 else 0
        ImageDraw.Draw(brow).line(
            [(eye_x - 8, eye_y - 10 - lift), (eye_x - 4, eye_y - 13 - lift),
             (eye_x + 2, eye_y - 13 - lift), (eye_x + 7, eye_y - 10 - lift)],
            fill=1, width=2,
        )
        for y in range(eye_y - 18, eye_y - 8):
            for x in range(eye_x - 9, min(result.width, eye_x + 9)):
                if brow.getpixel((x, y)) and pixels[x, y][3] > 230:
                    pixels[x, y] = (*tint(tone, -57), pixels[x, y][3])
        for dx, dy in ((11, 12), (16, 11), (18, 15), (13, 16)):
            x, y = eye_x + cheek_side * dx, eye_y + dy
            for px, py in ((x, y), (x + 1, y), (x, y + 1)):
                if 0 <= px < result.width and 0 <= py < result.height and cream(pixels[px, py]):
                    pixels[px, py] = (178, 126, 73, pixels[px, py][3])

    for eye_index, eye in enumerate(eyes):
        outward = cheek_side if eye_index == 0 else -cheek_side
        paint_eye(result, eye, outward, look, squint=outward == -1)

    return result


def paint_back(source, look):
    result = source.convert("RGBA")
    tone, mark = LOOKS[look]
    for x in range(result.width):
        phase = (x - REPEAT_START) % REPEAT_WIDTH
        for y in range(result.height):
            r, g, b, a = result.getpixel((x, y))
            if not a:
                continue
            # Remove the old diamond ramp before drawing the new markings.
            detail = g - 111 if skin((r, g, b, a)) else ((phase * 13 + y * 17) % 9) - 4
            distance = abs(y - 15)
            on_mark = {
                "coral": 6 < phase - (y % 5 < 2) < 35 - distance // 2 and distance < 12,
                "cyan": distance < 11 and 14 <= phase + distance <= 17 and distance != 7,
                "ivory": block_of_speckles(phase // 2, y // 2) and 3 < phase < 46,
            }
            shade = tint(mark if on_mark[look] else tone, detail)
            result.putpixel((x, y), (*shade, a))
    return result


def paint_fallen(source, look):
    image = source.convert("RGBA")
    box = image.getbbox()
    pixels = image.load()
    for y in range(box[1], box[1] + 25):
        for x in range(box[0], box[2]):
            r, g, b, a = pixels[x, y]
            if a > 220 and 80 < g < 165:
                if look == "coral" and abs(x - (box[0] + box[2]) / 2) < 19:
                    pixels[x, y] = (*tint((88, 87, 83), (g - 120) // 2), a)
                elif look == "cyan" and 15 <= abs(x - (box[0] + box[2]) / 2) + y - box[1] <= 18:
                    pixels[x, y] = (171, 170, 164, a)
                elif look == "ivory" and block_of_speckles(x // 2, y // 2):
                    pixels[x, y] = (175, 172, 168, a)
    return image


def save(image, path):
    path.parent.mkdir(parents=True, exist_ok=True)
    image.save(path)


def dye_coral_portrait(portrait):
    pixels = portrait.load()
    tone, mark = LOOKS["coral"]
    # The olive paint falls inside this crop and is distinct from the warm
    # tiles, cream scutes, amber eyes and coral cloth.
    for y in range(154, 462):
        for x in range(92, 801):
            red, green, blue = pixels[x, y]
            if green >= 37 and green >= red - 19 and green >= blue + 14:
                weight = max(0, min(1, (green - 73) / 55))
                detail = green - round(73 + 55 * weight)
                base = tuple(round(dark + (light - dark) * weight)
                             for light, dark in zip(tone, mark))
                pixels[x, y] = tint(base, detail)


def dye_blue_bandana(portrait):
    # Bound the dye to the knot and drape in the registered crop.
    cloth = Image.new("1", portrait.size)
    outline = ImageDraw.Draw(cloth)
    outline.polygon([(486, 425), (515, 414), (515, 378), (550, 378),
                     (559, 389), (555, 459), (510, 460)], fill=1)
    outline.polygon([(555, 434), (577, 461), (601, 477), (635, 492),
                     (674, 500), (711, 504), (752, 498), (657, 611),
                     (554, 499)], fill=1)
    pixels = portrait.load()
    mask = cloth.load()
    left, top, right, bottom = cloth.getbbox()
    for y in range(top, bottom):
        for x in range(left, right):
            red, green, blue = pixels[x, y]
            if mask[x, y] and green >= blue - 3 and blue - red >= 15:
                shade = green / 176
                pixels[x, y] = tuple(min(255, round(channel * shade))
                                     for channel in (132, 193, 250))


def load_selector_painting(look):
    source = FOXTROT / "art/source/sluice-selector-portraits-v1" / f"{look}.png"
    width, height = SELECTOR_SIZE
    with Image.open(source) as original:
        crop_width = min(original.width, round(original.height * width / height))
        crop_height = min(original.height, round(original.width * height / width))
        left = (original.width - crop_width) // 2
        top = (original.height - crop_height) // 2
        crop = original.crop((left, top, left + crop_width, top + crop_height))
        return crop.convert("RGB").resize(SELECTOR_SIZE, Image.Resampling.NEAREST)


def prepare_selector_backdrop():
    width, height = SELECTOR_SIZE
    wall_height = 96
    floor_size = (width, height - wall_height)
    backdrop = Image.new("RGB", SELECTOR_SIZE)
    backdrop.paste(load_selector_painting("gold").crop((0, 0, width, wall_height)))
    # Map the Sluice tiles beneath Charlie's original stone wall. The shared
    # perspective denominator makes both tile width and row height grow
    # toward the foreground.
    center_x = width / 2
    source_x, source_y = (248, 55)
    scale_x, scale_y = (0.38, 0.78)
    depth = 0.00075
    with Image.open(ART / "board.png") as board:
        floor = board.convert("RGB").transform(
            floor_size, Image.Transform.PERSPECTIVE,
            (scale_x, source_x * depth, source_x - center_x * scale_x,
             0, scale_y + source_y * depth, source_y, 0, depth),
            Image.Resampling.NEAREST,
        )
    shade = Image.new("L", (1, floor.height))
    shade.putdata([max(0, 60 - row // 2) for row in range(floor.height)])
    floor = Image.composite(Image.new("RGB", floor_size, (65, 36, 31)), floor,
                            shade.resize(floor_size, Image.Resampling.NEAREST))
    backdrop.paste(floor, (0, wall_height))
    save(backdrop, ART / "personalities/portrait-backdrop.png")


def selector_silhouette(portrait):
    # The dark outer ink is closed at this scale. Restrict the flood fill to
    # the subject area to avoid the dark wall and keep the connected silhouette.
    left, top, right, bottom = (65, 130, 820, 625)
    red, green, blue = portrait.crop((left, top, right, bottom)).split()
    brightest = ImageChops.lighter(ImageChops.lighter(red, green), blue)
    ink = brightest.point(lambda value: 255 if value < 73 else 0)
    ink = ink.filter(ImageFilter.MaxFilter(5)).filter(ImageFilter.MinFilter(5))
    ImageDraw.floodfill(ink, (0, 0), 128)
    enclosed = ink.point(lambda value: 0 if value == 128 else 255)
    head = (665 - left, 340 - top)
    if enclosed.getpixel(head) == 0:
        raise ValueError("The selector portrait has a gap in its outline")
    ImageDraw.floodfill(enclosed, head, 128)
    mask = Image.new("L", portrait.size)
    mask.paste(enclosed.point(lambda value: 255 if value == 128 else 0), (left, top))
    return mask


def selector_shadow(mask):
    # Offset the trail's shadow and put a separate contact shadow under the
    # raised head. Translucency lets the common tile seams show through.
    shadow = Image.new("L", mask.size)
    shadow.paste(mask.crop((0, 0, 555, mask.height - 17)), (6, 17))
    head_shadow = Image.new("L", (122, 53))
    ImageDraw.Draw(head_shadow).ellipse((0, 0, 121, 52), fill=255)
    head_shadow = head_shadow.resize((244, 106), Image.Resampling.NEAREST)
    shadow.paste(head_shadow, (530, mask.getbbox()[3] - 92), head_shadow)
    layer = Image.new("RGBA", mask.size, (53, 27, 26))
    layer.putalpha(shadow.point(lambda value: value * 104 // 255))
    return layer


def prepare_selector(look):
    portrait = load_selector_painting(look)
    mask = selector_silhouette(portrait)
    if look == "coral":
        retouch_cream_spans(portrait, CORAL_SELECTOR_MUZZLE)
        dye_coral_portrait(portrait)
    elif look == "cyan":
        dye_blue_bandana(portrait)
    snake = Image.new("RGBA", portrait.size)
    snake.paste(portrait, mask=mask)
    layer = Image.alpha_composite(selector_shadow(mask), snake)
    save(layer, ART / "personalities" / look / "portrait.png")


def build_sprite_set(look):
    profile = ART / "personalities" / look
    for idle_path in sorted(HEADS.glob("*-skin.png")):
        facing = idle_path.stem.removesuffix("-skin")
        with Image.open(idle_path) as idle:
            box = idle.getbbox()
            save(paint_head(idle, facing, box, look), profile / "heads" / idle_path.name)
        for phase in ("opening", "open", "close", "chew", "chew-relaxed"):
            bite_path = HEADS / "bite" / f"{facing}-{phase}.png"
            with Image.open(bite_path) as bite:
                save(paint_head(bite, facing, box, look), profile / "bite" / bite_path.name)
    for facing, path in FALLEN.items():
        with Image.open(path) as fallen:
            save(paint_fallen(fallen, look), profile / "defeat" / f"{facing}.png")
    with Image.open(ART / "body/source-back-paint.png") as back:
        save(paint_back(back, look), profile / "back.png")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("profiles", nargs="+", choices=sorted([*LOOKS, "gold"]))
    profiles = parser.parse_args().profiles
    prepare_selector_backdrop()
    for profile_name in profiles:
        if profile_name != "gold":
            build_sprite_set(profile_name)
        prepare_selector(profile_name)
