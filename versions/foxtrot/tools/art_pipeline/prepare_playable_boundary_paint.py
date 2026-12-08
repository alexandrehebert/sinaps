"""Register generated full-map edge paint to the Foxtrot gameplay grid."""
from pathlib import Path

import numpy as np
from PIL import Image

from map_registration import cover_painting, place_painting
from prepare_campaign_scenery import volcanic_lava_coverage

ROOT = Path(__file__).resolve().parents[2]
MAPS = ROOT / "art/source/full-maps"
SOURCE = MAPS / "painted-boundaries"
REGISTERED = SOURCE / "uniform-registration"
RUNTIME = ROOT / "game/sluice/art/biomes"
BIOMES = ("forest", "desert", "snow", "volcanic", "urban", "sea", "tropical", "temple")

# Each pair gives the gameplay rectangle and the matching points in the generated
# painting after scaling it to the original canvas size.
CAMPAIGN = {
    "forest": ("forest-closed.png", "forest-map-ground", (401, 245, 959, 741),
               (376, 274, 985, 746), None, 680),
    "desert": ("desert-wind.png", "desert-campaign-ground", (401, 230, 959, 726),
               (348, 240, 1013, 745), None, 680),
    "snow": ("snow.png", "snow-campaign-ground", (207, 231, 1137, 665),
             (207, 231, 1137, 665), (579, 703), 920),
    "volcanic": ("volcanic-lava-v2.png", "volcanic-map-ground", (228, 231, 2460, 665),
                 (199, 213, 2490, 675), (1220, 1468), None),
}


def native_grid(size):
    width, height = size
    return np.ogrid[1:height:2, 1:width:2][::-1]


def fade(start, end, distance):
    weight = np.clip((distance - start) / (end - start), 0, 1)
    return weight * weight * (3 - 2 * weight)


def box_distance(x, y, box):
    left, top, right, bottom = box
    return np.maximum(np.maximum(left - x, x - right), np.maximum(top - y, y - bottom))


def rgba_paint(image, strength):
    half = (image.width // 2, image.height // 2)
    paint = image.resize(half, Image.Resampling.BOX).convert("RGBA")
    paint.putalpha(Image.fromarray(np.rint(strength * 255).astype("uint8")))
    return paint.resize(image.size, Image.Resampling.NEAREST)


def render_campaign(name, config, *, save_compositions=False):
    original_name, runtime_name, box, painted_box, gap, door = config
    original = Image.open(MAPS / original_name).convert("RGBA")
    generated = Image.open(SOURCE / f"{name}-generated.png").convert("RGB")
    generated = cover_painting(generated, original.size)
    x, y = native_grid(original.size)
    left, top, right, bottom = box
    src_left, src_top, src_right, src_bottom = painted_box
    # Fit all four edges with one scale and align the centers of the two rectangles.
    scale = ((right - left) + (bottom - top)) / ((src_right - src_left) + (src_bottom - src_top))
    offset = ((left + right - (src_left + src_right) * scale) / 2,
              (top + bottom - (src_top + src_bottom) * scale) / 2)
    paint = place_painting(generated, original.size, scale, offset)
    edge = box_distance(x, y, box)
    if gap:
        bank = np.minimum(x - gap[0], gap[1] - x)
        if name == "volcanic":
            # The lava coverage is registered to the painter's original river edge.
            bank_clearance = fade(12, 72, np.maximum(gap[0] - x, x - gap[1]))
        else:
            edge = np.maximum(edge, bank)
            bank_clearance = 1
    else:
        bank_clearance = 1
    strength = fade(-30, -4, edge) * (1 - fade(24, 76, edge)) * bank_clearance * 0.86
    if door is not None:
        clearance = np.maximum(fade(72, 134, abs(x - door)), fade(28, 65, abs(y - top)))
        strength *= clearance
    overlay = rgba_paint(paint, strength)
    if save_compositions:
        Image.alpha_composite(original, overlay).convert("RGB").save(
            REGISTERED / f"{name}.webp", lossless=True)
        if name == "forest":
            opened = Image.open(MAPS / "forest.png").convert("RGBA")
            Image.alpha_composite(opened, overlay).convert("RGB").save(
                REGISTERED / "forest-open.webp", lossless=True)
    ground = Image.open(RUNTIME / f"{runtime_name}.png").convert("RGBA")
    ground = Image.alpha_composite(ground, overlay).convert("RGB")
    if name == "volcanic":
        ground.putalpha(volcanic_lava_coverage())
    return f"{name}-painted-edge-ground.png", ground


def render_courts(*, save_compositions=False):
    atlas = Image.open(SOURCE / "courts-generated.png").convert("RGB")
    width, height = 1536, 1400
    x, y = native_grid((width, height))
    spans = [(9, 17), (13, 15), (17, 11), (19, 7)]
    edge = np.minimum.reduce([
        np.maximum(abs(x - width / 2) - cols * 31, abs(y - height / 2) - rows * 31)
        for cols, rows in spans
    ])
    # Leave ample clearance for the existing raised gate and the off-board joystick.
    gate = np.maximum(fade(78, 144, abs(x - width / 2)), fade(20, 62, abs(y - 173)))
    strength = fade(-32, -8, edge) * (1 - fade(24, 60, edge)) * gate * 0.58
    # Crop the source panels at their dividers, retaining the original viewport gutters.
    row_edges = (0, 423, 846)
    col_edges = (0, 465, 929, 1394, 1858)
    crop = (114, 108, 1422, 1292)
    for i, name in enumerate(BIOMES):
        row, col = divmod(i, 4)
        panel = atlas.crop((col_edges[col], row_edges[row], col_edges[col + 1], row_edges[row + 1]))
        painting = cover_painting(panel, (width, height))
        overlay = rgba_paint(painting, strength)
        if save_compositions:
            original = Image.open(MAPS / "biome-portal-fractures" / f"{name}.webp").convert("RGBA")
            Image.alpha_composite(original, overlay).convert("RGB").save(
                REGISTERED / f"{name}-court.webp", lossless=True)
        layer = overlay.crop(crop)
        layer = Image.composite(layer, Image.new("RGBA", layer.size), layer.getchannel("A").point(
            lambda alpha: 255 if alpha else 0))
        yield f"{name}-court-edge-paint.png", layer


def main():
    REGISTERED.mkdir(exist_ok=True)
    layers = [render_campaign(name, config, save_compositions=True) for name, config in CAMPAIGN.items()]
    layers.extend(render_courts(save_compositions=True))
    for name, image in layers:
        image.save(RUNTIME / name, optimize=True)


if __name__ == "__main__":
    main()
