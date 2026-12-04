"""Pack Foxtrot's mechanism drawings into a native-pixel atlas and placement index."""

import json
from pathlib import Path

from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parents[3]
SOURCE = ROOT / "archive/art/source/sluice-mechanisms-v1"
OUTPUT = ROOT / "archive/art/runtime/debug/mechanisms-v1"
CANVAS = (176, 144)
ANCHOR = (88, 112)
SOURCE_CELL = 362
APERTURE_WIDTH = 88
ALPHA_CUTOFF = 165
PHASES = ("Idle", "Warning", "Active", "Retreat")
TRAP_FAMILIES = (
    ("spikes", "Spike grate", 0.21),
    ("briar", "Snapping briar", 0.21),
    ("steam", "Steam vent", 0.20),
)
# Thresholds bound the visible opening just above the foreground stone lip.
# Coordinates are measured on the source sheet; x is local to each column.
PORTAL_FAMILIES = (
    ("teal-waygate", "Teal circle", (121, 243, 285)),
    ("ember-waygate", "Ember triangle", (131, 233, 648)),
    ("campaign-exit", "Campaign exit", (116, 247, 1012)),
)
PORTAL_STATES = ("Dormant", "Charging", "Open", "Open alternate")
EXIT_STATES = ("Locked", "Unlocking", "Open", "Open lit")
ENERGY_WINDOWS = (
    ((115, 293), (115, 200), (121, 175), (144, 151), (175, 140),
     (198, 140), (227, 150), (247, 175), (256, 201), (256, 293)),
    ((111, 654), (111, 556), (120, 534), (140, 508), (166, 494),
     (199, 494), (224, 504), (245, 529), (252, 555), (252, 654)),
)
CONTROLS = (
    ("plate-raised", "Plate raised", (0.21, 0.21), (1, 1), 20),
    ("plate-held", "Plate held", (0.21, 0.21), (1, 1), 20),
    ("toggle-off", "Diamond switch off", (0.22, 0.22), (1, 1), 20),
    ("toggle-on", "Diamond switch on", (0.22, 0.22), (1, 1), 20),
    ("gate-closed", "Diamond gate barred", None, (3, 2), 0),
    ("gate-open", "Diamond gate clear", None, (3, 2), 0),
    ("bridge-folded", "Bridge folded", (0.30, 0.36), (1, 2), 17),
    ("bridge-deployed", "Bridge deployed", (0.30, 0.36), (1, 2), 17),
    ("groove-clear", "Rolling groove clear", (0.32, 0.28), (2, 1), 21),
    ("groove-boulder", "Boulder in groove", (0.32, 0.28), (2, 1), 21),
    ("lock-closed", "Sluice lock shut", (0.22, 0.22), (1, 1), 21),
    ("lock-open", "Sluice lock open", (0.22, 0.22), (1, 1), 21),
)
SCENERY = (
    ("barrier", "Sandstone barrier", 55, 59, (1, 1)),
    ("wall", "Mossy wall", 101, 42, (2, 1)),
    ("lantern", "Lantern plinth", 43, 69, (1, 1)),
    ("drain", "Drain cover", 53, 45, (1, 1)),
    ("corner-post", "Corner post", 39, 66, (1, 1)),
    ("reeds", "Reed planter", 45, 58, (1, 1)),
    ("rubble", "Rubble", 54, 43, (1, 1)),
    ("basin", "Water basin", 55, 46, (1, 1)),
    ("marker", "Trail marker", 40, 46, (1, 1)),
    ("checkpoint", "Checkpoint shrine", 53, 61, (1, 1)),
    ("key", "Brass key", 38, 23, (1, 1)),
    ("chest", "Supply chest", 57, 49, (1, 1)),
)


def load_sheet(name):
    with Image.open(SOURCE / f"{name}.png") as source:
        sheet = source.convert("RGBA")
    sheet.putalpha(sheet.getchannel("A").point(lambda a: 255 if a >= ALPHA_CUTOFF else 0))
    return sheet


def source_region(sheet, column, top, bottom):
    start = column * SOURCE_CELL
    return sheet.crop((start, top, start + SOURCE_CELL, bottom))


def scale_nearest(cel, width, height):
    return cel.resize((round(width), round(height)), Image.Resampling.NEAREST)


def grounded(cel, scales, ground_y):
    cel = cel.crop(cel.getbbox())
    sprite = scale_nearest(cel, cel.width * scales[0], cel.height * scales[1])
    position = (ANCHOR[0] - sprite.width // 2, ANCHOR[1] + ground_y - sprite.height)
    return sprite, position


def insert_energy(stone, painted, window, row_start):
    mask = Image.new("L", stone.size)
    ImageDraw.Draw(mask).polygon([(x, y - row_start) for x, y in window], fill=255)
    return Image.composite(painted, stone, mask)


def check_threshold(cel, span, expect_transparent=False):
    left, right, y = span
    sample = cel.crop((left, y, right, y + 1))
    if expect_transparent:
        clear = all(a == 0 for _, _, _, a in sample.getdata())
    else:
        clear = all(a == 255 and r + g + b < 160 for r, g, b, a in sample.getdata())
    if not clear:
        raise ValueError(f"Opening no longer matches its threshold: {span}")


def widen_arch(cel, span, vertical_scale):
    left, right, y = span
    height = round(cel.height * vertical_scale)
    widths = (round(left * 0.31), APERTURE_WIDTH, round((cel.width - right) * 0.31))
    sprite = Image.new("RGBA", (sum(widths), height))
    start = 0
    for x0, x1, width in zip((0, left, right), (left, right, cel.width), widths):
        sprite.paste(scale_nearest(cel.crop((x0, 0, x1, cel.height)), width, height), (start, 0))
        start += width
    position = (ANCHOR[0] - widths[0] - APERTURE_WIDTH // 2, ANCHOR[1] - round(y * vertical_scale))
    return sprite, position


def frame(atlas, entries, name, label, section, index, sprite, position, footprint,
          threshold=False):
    cel = Image.new("RGBA", CANVAS)
    cel.alpha_composite(sprite, position)
    bounds = cel.getbbox()
    if not bounds or min(bounds[0], bounds[1], CANVAS[0] - bounds[2], CANVAS[1] - bounds[3]) < 1:
        raise ValueError(f"{name} exceeds the registered canvas: {bounds}")
    column, row = index % 4, index // 4
    region = [column * CANVAS[0], row * CANVAS[1], *CANVAS]
    atlas.paste(cel, tuple(region[:2]))
    data = dict(id=name, label=label, section=section, region=region,
                anchor=ANCHOR, art_bounds=bounds, placement_cells=footprint)
    if threshold:
        data["threshold"] = dict(
            y=ANCHOR[1], opening=[ANCHOR[0] - APERTURE_WIDTH // 2,
                                  ANCHOR[0] + APERTURE_WIDTH // 2],
            front=[0, ANCHOR[1], CANVAS[0], CANVAS[1] - ANCHOR[1]],
        )
    entries.append(data)


def pack_traps(atlas, entries):
    sheet = load_sheet("traps")
    cuts = (0, 345, 675, sheet.height)
    for row, (name, label, scale) in enumerate(TRAP_FAMILIES):
        for col, phase in enumerate(PHASES):
            cel = source_region(sheet, col, cuts[row], cuts[row + 1])
            # Lower stone base is the registration reference across warning and plume frames.
            sprite, position = grounded(cel, (scale, scale), 19)
            frame(atlas, entries, f"{name}-{phase.lower()}", f"{label} · {phase}", "traps",
                  row * 4 + col, sprite, position, (1, 1))


def pack_portals(atlas, entries):
    sheet = load_sheet("portals")
    cuts = (0, 360, 720, sheet.height)
    for row, (name, label, (left, right, y)) in enumerate(PORTAL_FAMILIES):
        top, bottom = cuts[row:row + 2]
        states = EXIT_STATES if row == 2 else PORTAL_STATES
        master = source_region(sheet, 0, top, bottom)
        span = (left, right, y - top)
        clear = source_region(sheet, 2, top, bottom) if row == 2 else master
        check_threshold(clear, span)
        for col, state in enumerate(states):
            painted = source_region(sheet, col, top, bottom)
            if row < 2:
                painted = insert_energy(master, painted, ENERGY_WINDOWS[row], top)
            sprite, position = widen_arch(painted, span, 0.40)
            frame(atlas, entries, f"{name}-{col + 1}", f"{label} · {state}", "portals",
                  12 + row * 4 + col, sprite, position, (3, 2), threshold=True)


def pack_controls(atlas, entries):
    sheet = load_sheet("controls")
    for index, (name, label, scales, footprint, ground_y) in enumerate(CONTROLS):
        col, row = index % 4, index // 4
        top = row * SOURCE_CELL
        cel = source_region(sheet, col, top, top + SOURCE_CELL)
        if scales is None:
            span = (128, 235, 635 - top)
            if name == "gate-open":
                check_threshold(cel, span, expect_transparent=True)
            sprite, position = widen_arch(cel, span, 0.35)
        else:
            sprite, position = grounded(cel, scales, ground_y)
        frame(atlas, entries, name, label, "controls", 24 + index,
              sprite, position, footprint, threshold=scales is None)


def pack_scenery(atlas, entries):
    sheet = load_sheet("scenery")
    for index, (name, label, width, height, footprint) in enumerate(SCENERY):
        col, row = index % 4, index // 4
        top = row * SOURCE_CELL
        cel = source_region(sheet, col, top, top + SOURCE_CELL)
        x0, y0, x1, y1 = cel.getbbox()
        scale = min(width / (x1 - x0), height / (y1 - y0))
        sprite, position = grounded(cel, (scale, scale), 9 if name == "key" else 19)
        frame(atlas, entries, name, label, "scenery", 36 + index, sprite, position, footprint)


def main():
    atlas = Image.new("RGBA", (4 * CANVAS[0], 12 * CANVAS[1]))
    entries = []
    for pack in (pack_traps, pack_portals, pack_controls, pack_scenery):
        pack(atlas, entries)
    for entry in entries:
        if entry["id"] in {"teal-waygate-1", "ember-waygate-1", "campaign-exit-3", "gate-open"}:
            x, y, _, _ = entry["region"]
            threshold = entry["threshold"]
            left, right = threshold["opening"]
            check_threshold(atlas, (x + left, x + right, y + threshold["y"]),
                            expect_transparent=entry["id"] == "gate-open")
    OUTPUT.mkdir(parents=True, exist_ok=True)
    atlas.save(OUTPUT / "mechanisms.png", optimize=True)
    metadata = dict(tile_size=62, cell_canvas=CANVAS, source_alpha_cutoff=ALPHA_CUTOFF,
                    aperture_width=APERTURE_WIDTH, frames=entries)
    (OUTPUT / "manifest.json").write_text(json.dumps(metadata, indent=2) + "\n")


if __name__ == "__main__":
    main()
