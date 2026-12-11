"""Fit five authored right-facing concept cutouts to the existing head cel."""

import argparse
from collections import deque
from pathlib import Path

from PIL import Image, ImageDraw


ROOT = Path(__file__).resolve().parent
MAPS = ROOT.parents[2]
FOXTROT = MAPS.parents[2]
PAINTINGS = {
    "willow": ([(830, 702), (852, 696), (863, 693), (883, 694), (912, 706),
                (956, 726), (958, 731), (948, 738), (928, 744), (871, 746),
                (852, 745), (830, 754)], ("#465449", "#607260", "#7d8e72", "#a0ae8b")),
    "flint": ([(829, 694), (849, 684), (866, 678), (894, 680), (919, 688),
               (941, 703), (957, 716), (957, 733), (946, 743), (932, 750),
               (893, 751), (854, 742), (829, 758)], ("#39424a", "#52636b", "#74888c", "#a2b2b0")),
    "limestone": ([(824, 697), (839, 687), (862, 681), (886, 682), (911, 688),
                  (927, 707), (953, 720), (957, 733), (950, 750), (937, 758),
                  (907, 759), (879, 752), (853, 749), (824, 759)],
                 ("#7f614f", "#a3805f", "#c8a070", "#e9c38d")),
    "bramble": ([(826, 699), (849, 688), (876, 684), (895, 690), (919, 704),
                (932, 719), (951, 730), (954, 735), (947, 742), (928, 750),
                (905, 755), (867, 749), (845, 758), (826, 763)],
               ("#482e32", "#673f3e", "#935647", "#bc775a")),
    "lichen": ([(831, 709), (850, 698), (867, 690), (891, 691), (915, 695),
               (940, 708), (959, 723), (958, 743), (949, 754), (932, 763),
               (895, 764), (859, 752), (831, 769)], ("#344743", "#4f685e", "#6f8972", "#a0a66b")),
}


def cut_head(name, polygon, colors, baseline, cel):
    with Image.open(ROOT / f"{name}.png") as image:
        image = image.convert("RGBA")
    mask = Image.new("L", image.size)
    ImageDraw.Draw(mask).polygon(polygon, fill=255)
    rect = mask.getbbox()
    head = image.crop(rect)
    mask = mask.crop(rect)
    # Clear clay along the matte. The cut is local to a selected outline and
    # leaves the source painting and unrelated ground pixels untouched.
    source = baseline.crop(rect)
    neighbors = [(0, -1), (0, 1), (-1, 0), (1, 0)]
    matte = Image.new("L", head.size)
    queue = deque()
    for y in range(head.height):
        for x in range(head.width):
            if mask.getpixel((x, y)) and max(
                abs(a - b) for a, b in zip(head.getpixel((x, y))[:3], source.getpixel((x, y)))
            ) < 24:
                matte.putpixel((x, y), 255)
                if any(
                    not (0 <= x + dx < head.width and 0 <= y + dy < head.height)
                    or mask.getpixel((x + dx, y + dy)) == 0 for dx, dy in neighbors
                ):
                    queue.append((x, y))
    # Remove only background reachable from the cut edge. Tonal matches
    # inside cheeks and eyes are paint, even when they resemble clay.
    while queue:
        x, y = queue.popleft()
        if not matte.getpixel((x, y)):
            continue
        matte.putpixel((x, y), 0)
        mask.putpixel((x, y), 0)
        for dx, dy in neighbors:
            px, py = x + dx, y + dy
            if 0 <= px < head.width and 0 <= py < head.height and matte.getpixel((px, py)):
                queue.append((px, py))
    head.putalpha(mask)
    head = head.crop(mask.getbbox())
    factor = min(85 / head.width, 59 / head.height)
    head = head.resize((round(head.width * factor), round(head.height * factor)), Image.Resampling.NEAREST)
    fitted = Image.new("RGBA", cel)
    # A native underside plane covers the game mesh's existing right skin seat.
    ImageDraw.Draw(fitted).polygon([(68, 56), (76, 52), (94, 51), (106, 55),
                                   (107, 65), (99, 70), (82, 69), (70, 64)], fill=colors[1])
    fitted.alpha_composite(head, (142 - head.width, 76 - head.height))
    # Ease the back of the skull into the neck instead of exposing a vertical
    # cut where the source full-body painting entered the crop.
    ImageDraw.Draw(fitted).polygon([(0, 0), (87, 0), (82, 29), (75, 33), (69, 41),
                                   (64, 46), (59, 55), (56, 60), (0, 64)],
                                  fill=(0, 0, 0, 0))
    seat = fitted.getchannel("A").crop((89, 62, 95, 64))
    if seat.getextrema()[0] < 128:
        raise ValueError(f"{name}: right skin seat is not covered")
    return fitted


def body_strip(colors):
    deep, shadow, top, light = colors
    patch = Image.new("RGB", (49, 36), deep)
    draw = ImageDraw.Draw(patch)
    draw.polygon([(0, 0), (48, 0), (48, 24), (41, 24), (33, 26), (26, 23), (20, 24),
                  (16, 27), (12, 26), (8, 23), (0, 24)], fill=shadow)
    draw.polygon([(0, 0), (48, 0), (48, 15), (41, 16), (35, 14), (27, 17), (22, 16),
                  (15, 19), (11, 17), (8, 15), (0, 15)], fill=top)
    draw.polygon([(0, 0), (48, 0), (48, 7), (44, 7), (38, 5), (34, 5), (29, 9),
                  (23, 9), (20, 7), (17, 10), (12, 10), (8, 6), (0, 7)], fill=light)
    draw.polygon([(11, 13), (15, 10), (22, 10), (22, 6), (27, 6), (28, 9), (33, 9),
                  (32, 14), (28, 14), (27, 18), (20, 19), (17, 16), (12, 16)], fill=top)
    strip = Image.new("RGB", (312, 36), deep)
    for x in range(81 - 49 * 2, strip.width, 49):
        strip.paste(patch, (x, 0))
    return strip


def build(output):
    output.mkdir(parents=True, exist_ok=True)
    with Image.open(MAPS / "forest-pilot-v3/first-bites-cleanup.png") as source:
        baseline = source.convert("RGB")
    with Image.open(FOXTROT / "game/sluice/art/heads/right-skin.png") as source:
        cel = source.size
    for name, (polygon, colors) in PAINTINGS.items():
        cut_head(name, polygon, colors, baseline, cel).save(output / f"{name}-head.png")
        body_strip(colors).save(output / f"{name}-body.png")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("output", type=Path)
    build(parser.parse_args().output)
