"""Assemble native-size review plates from the disposable Godot capture."""
import argparse
import json
from pathlib import Path

from PIL import Image, ImageChops, ImageDraw, ImageFont

MAPS = [("first_bites", "First Bites"), ("portal_crossing", "Portal Crossing")]
INK = "#172622"
PAPER = "#efe6cc"
FRAME = (1106, 876)
PAD = 18
TITLE_HEIGHT = 40


def font(size):
    for path in ("/System/Library/Fonts/Helvetica.ttc", "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf"):
        if Path(path).is_file():
            return ImageFont.truetype(path, size)
    return ImageFont.load_default(size=size)


def read(frames, name):
    with Image.open(frames / f"{name}.png") as image:
        return image.convert("RGB")


def captioned(rows):
    width = max(sum(image.width + PAD for _, image in row) for row in rows) + PAD
    height = sum(max(image.height for _, image in row) + TITLE_HEIGHT + PAD for row in rows) + PAD
    sheet = Image.new("RGB", (width, height), INK)
    title = font(20)
    writer = ImageDraw.Draw(sheet)
    y = PAD
    for row in rows:
        x = PAD
        for label, image in row:
            writer.text((x, y), label, font=title, fill=PAPER)
            sheet.paste(image, (x, y + TITLE_HEIGHT))
            x += image.width + PAD
        y += TITLE_HEIGHT + max(image.height for _, image in row) + PAD
    return sheet


def view(image):
    x, y = (image.width - FRAME[0]) // 2, (image.height - FRAME[1]) // 2
    return image.crop((x, y, x + FRAME[0], y + FRAME[1]))


def annotate(image, layout):
    x, y = map(int, layout["origin"])
    pitch = int(layout["pitch"])
    rows = layout["walkable"]
    cols = len(rows[0])
    assert pitch == 62 and all(len(row) == cols for row in rows)
    assert image.size == tuple(layout["viewport"])
    assert (x, y) == ((image.width - cols * pitch) // 2, (image.height - len(rows) * pitch) // 2)
    line = (171, 227, 226, 101)
    center = (171, 227, 226, 148)
    rust = (246, 155, 122, 175)
    gold = (254, 220, 143, 255)
    labels = font(15)
    grid = Image.new("RGBA", image.size)
    draw = ImageDraw.Draw(grid)
    for row, cells in enumerate(rows):
        for col, cell in enumerate(cells):
            left, top = x + col * pitch, y + row * pitch
            middle = (left + pitch // 2, top + pitch // 2)
            if cell == "#":
                draw.rectangle((left, top, left + pitch, top + pitch), fill=(128, 47, 25, 58))
                draw.text(middle, "×", anchor="mm", font=labels, fill=rust)
            else:
                draw.line((middle[0] - 2, middle[1], middle[0] + 2, middle[1]), fill=center)
                draw.line((middle[0], middle[1] - 2, middle[0], middle[1] + 2), fill=center)
    for col in range(cols + 1):
        left = x + col * pitch
        draw.line((left, y, left, y + len(rows) * pitch), fill=line)
        if col < cols:
            draw.text((left + 4, y - 18), str(col), fill=center, font=labels)
    for row in range(len(rows) + 1):
        top = y + row * pitch
        draw.line((x, top, x + cols * pitch, top), fill=line)
        if row < len(rows):
            draw.text((x - 19, top + 4), str(row), fill=center, font=labels)
    markers = [(layout["head"], "S"), (layout["door"], "E")]
    markers += [(layout[key], label) for key, label in (("key", "K"), ("blue", "B"), ("amber", "A"))
                if layout[key] != [-1, -1]]
    markers += [(food[:2], "F" + str(index + 1)) for index, food in enumerate(layout["food"])]
    exit_col, exit_row = layout["door"]
    for row in (exit_row, exit_row + 1):
        left, top = x + exit_col * pitch, y + row * pitch
        draw.rectangle((left, top, left + pitch, top + pitch), outline=gold, width=2)
    for (col, row), mark in markers:
        left, top = x + col * pitch + 4, y + row * pitch + 4
        draw.rounded_rectangle((left, top, left + 24, top + 20), radius=3, fill=(23, 38, 34, 220))
        draw.text((left + 12, top + 10), mark, anchor="mm", fill=gold, font=labels)
    result = image.convert("RGBA")
    result.alpha_composite(grid)
    return result.convert("RGB")


def build(frames, output):
    clean = []
    grid = []
    framing = []
    actors = []
    for key, title in MAPS:
        clean.append((title, read(frames, key + "_clean")))
        layout_text = (frames / (key + ".json")).read_text()
        layout = json.loads(layout_text)
        (output / (key + "-registration.json")).write_text(json.dumps(layout, indent=2) + "\n")
        grid.append((title, annotate(read(frames, key + "_spawn_proposal"), layout)))
        framing.append([(title + " / Current game", view(read(frames, key + "_spawn_current"))),
                        (title + " / Proposal with game actors", view(read(frames, key + "_spawn_proposal")))])
        area = (250, 356, 930, 852) if key == "first_bites" else (238, 373, 1022, 576)
        current = read(frames, key + "_spawn_current").crop(area)
        candidate = read(frames, key + "_clean").crop(area)
        shadow_off = read(frames, key + "_shadow_off").crop(area)
        assert ImageChops.difference(candidate, shadow_off).getbbox(), f"{title} has no visible shadow contribution"
        actors.append([(title + " / Current game", current),
                       (title + " / Game actors on proposal", candidate),
                       ("Proposal / Shadows hidden for comparison", shadow_off)])

    motion = []
    for key, label, area in [
        ("first_bites_turn", "First Bites / Turning north", (278, 526, 740, 862)),
        ("first_bites_turn_late", "First Bites / Late bend", (278, 526, 740, 862)),
        ("portal_crossing_intake", "Portal Crossing / Intake", (272, 365, 1007, 567)),
        ("portal_crossing_split", "Portal Crossing / Emergence", (272, 365, 1007, 567)),
        ("portal_crossing_sealed", "Portal Crossing / Tail clear", (414, 151, 1090, 567)),
    ]:
        motion.append([(label + " / Current", read(frames, key + "_current").crop(area)),
                       (label + " / Proposal", read(frames, key + "_proposal").crop(area))])

    for name, rows in [
        ("clean-proposals-at-1x", [clean]),
        ("grid-and-boundary-at-1x", [grid]),
        ("campaign-comparison-at-1x", framing),
        ("actors-and-shadows-at-1x", actors),
        ("motion-comparison-at-1x", motion),
    ]:
        captioned(rows).save(output / (name + ".webp"), lossless=True, method=4)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("frames", type=Path)
    parser.add_argument("output", type=Path)
    args = parser.parse_args()
    args.output.mkdir(parents=True, exist_ok=True)
    build(args.frames, args.output)
