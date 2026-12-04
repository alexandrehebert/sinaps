#!/usr/bin/env python3
"""Register the two drawn Right to Down inbetweens at the gameplay socket."""

from pathlib import Path

from PIL import Image, ImageChops, ImageDraw

from retouch_sluice_muzzle import IDLE_NOSTRILS, accent_nostrils, retouch_cream


ROOT = Path(__file__).resolve().parents[2]
HEADS = ROOT / "game/sluice/art/heads"
SOURCE = ROOT / "art/source/sluice-right-down-head-poses-v1"
CANVAS = (160, 152)
SOCKET = (90, 90)
JAW_EDGES = {
    "early": [(68, 65), (75, 67), (81, 73), (88, 74), (96, 76),
              (113, 76), (122, 75), (131, 72), (138, 68)],
    "late": [(58, 69), (66, 73), (73, 78), (80, 81), (88, 83),
             (98, 84), (111, 84), (119, 82), (125, 79), (132, 73), (135, 69)],
}
# Native-pixel offsets of the collar's upper edge. The knot and hanging hem
# keep their original placement while the wrap follows the new jaw.
COLLAR_OFFSETS = {
    "late": [(60, 0), (66, -8), (74, -7), (85, -6), (94, -5),
             (104, -2), (115, 2), (123, 5), (124, 0)],
}
HEM_ROW = 106
WRAP_EDGES = {
    "early": [(64, 66), (70, 64), (75, 66), (83, 71), (91, 73),
              (101, 74), (112, 74), (116, 75)],
    "late": [(61, 71), (66, 72), (75, 77), (85, 81), (95, 82),
             (107, 82), (115, 81), (122, 79)],
}


def register_pose(pose, x_center, bottom, width):
    head = Image.open(SOURCE / f"{pose}.png").convert("RGBA")
    head.putalpha(head.getchannel("A").point(lambda alpha: 255 if alpha >= 128 else 0))
    head = head.crop(head.getbbox())
    # Scale both axes together so the painted anatomy is preserved.
    height = round(head.height * width / head.width)
    head = head.resize((width, height), Image.Resampling.NEAREST)
    layer = Image.new("RGBA", CANVAS)
    layer.paste(head, (x_center - width // 2, bottom - height))
    # Trim at the painted jaw edge so the body mesh supplies the throat.
    edge = JAW_EDGES[pose]
    cut = Image.new("L", CANVAS)
    ImageDraw.Draw(cut).polygon(
        [*edge, (edge[-1][0], CANVAS[1] - 1), (edge[0][0], CANVAS[1] - 1)],
        fill=255,
    )
    layer.putalpha(ImageChops.subtract(layer.getchannel("A"), cut))
    facing = f"right-down-{pose}"
    retouch_cream(layer, facing)
    accent_nostrils(layer, IDLE_NOSTRILS[facing])
    layer.save(HEADS / f"{facing}-skin.png")

    if pose == "early":
        # Bridge the diagonal and profile silhouette. The profile donor
        # was too deep and placed the tie farther back than both neighbors.
        layers = fit_cloth_sprite("down-right", (54, 61, 117, 117))
    else:
        down_socket = (54, 100)
        offset = tuple(target - origin for target, origin in zip(SOCKET, down_socket))
        layers = {}
        for name in ("cloth", "dye"):
            texture = Image.open(HEADS / f"down-{name}.png").convert("RGBA")
            layer = Image.new("RGBA", CANVAS)
            layer.paste(texture, offset)
            layers[name] = layer
        fit_collar(layers, COLLAR_OFFSETS[pose])
    trace_wrap_edge(layers, WRAP_EDGES[pose])
    for name, layer in layers.items():
        layer.save(HEADS / f"right-down-{pose}-{name}.png")


def fit_cloth_sprite(donor, bounds):
    """Scale a neighboring cloth drawing into a traced pose envelope."""
    sources = {name: Image.open(HEADS / f"{donor}-{name}.png").convert("RGBA")
               for name in ("cloth", "dye")}
    source_bounds = sources["cloth"].getbbox()
    left, top, right, bottom = bounds
    layers = {}
    for name, source in sources.items():
        layer = Image.new("RGBA", CANVAS)
        layer.paste(source.crop(source_bounds).resize(
            (right - left, bottom - top), Image.Resampling.NEAREST), (left, top))
        layers[name] = layer
    return layers


def fit_collar(layers, offsets):
    alpha = layers["cloth"].getchannel("A")
    for (left, start), (right, end) in zip(offsets, offsets[1:]):
        for x in range(left, right):
            bounds = alpha.crop((x, 0, x + 1, HEM_ROW)).getbbox()
            if bounds is None:
                continue
            top = bounds[1]
            fitted_top = top + round(start + (end - start) * (x - left) / (right - left))
            for layer in layers.values():
                strip = layer.crop((x, top, x + 1, HEM_ROW))
                strip = strip.resize((1, HEM_ROW - fitted_top), Image.Resampling.NEAREST)
                layer.paste((0, 0, 0, 0), (x, min(top, fitted_top), x + 1, HEM_ROW))
                layer.paste(strip, (x, fitted_top))


def widen_wrap(layers, anchors):
    """Resample the cloth and dye at the same whole-pixel columns."""
    for name, source in layers.items():
        result = source.copy()
        for (old_left, new_left), (old_right, new_right) in zip(anchors, anchors[1:]):
            strip = source.crop((old_left, 0, old_right, CANVAS[1]))
            strip = strip.resize((new_right - new_left, CANVAS[1]), Image.Resampling.NEAREST)
            result.paste(strip, (new_left, 0))
        layers[name] = result


def trace_wrap_edge(layers, crest):
    """Draw the visible collar seam along the jaw while retaining the lower hem."""
    alpha = layers["cloth"].getchannel("A")
    for (left, left_y), (right, right_y) in zip(crest, crest[1:]):
        for x in range(left, right):
            bounds = alpha.crop((x, 0, x + 1, CANVAS[1])).getbbox()
            if bounds is None:
                continue
            _, top, _, bottom = bounds
            fitted_top = round(left_y + (right_y - left_y) * (x - left) / (right - left))
            if fitted_top == top or fitted_top >= bottom:
                continue
            # Keep the triangle and its bottom folds intact. Taper the shift
            # into the middle of the wrap when there's room below the crease.
            fixed_row = min(bottom, max(top, fitted_top) + 17)
            for layer in layers.values():
                strip = layer.crop((x, top, x + 1, fixed_row))
                strip = strip.resize((1, fixed_row - fitted_top), Image.Resampling.NEAREST)
                layer.paste((0, 0, 0, 0), (x, min(top, fitted_top), x + 1, fixed_row))
                layer.paste(strip, (x, fitted_top))


if __name__ == "__main__":
    register_pose("early", 100, 86, 79)
    register_pose("late", 95, 94, 79)
