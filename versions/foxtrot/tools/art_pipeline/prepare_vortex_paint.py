"""Cut floor-vortex animation cels from Foxtrot's populated map paintings."""

import argparse
import json
from math import atan2, cos, hypot, sin

from PIL import Image, ImageChops, ImageDraw, ImageFilter

from prepare_sluice_vortex_surfaces import LOGICAL_SIZE, OUTPUT, ROOT

SOURCE = ROOT / "art/source/full-maps"
REGISTRATION = SOURCE / "vortex-paint-registration.json"
NATIVE_SIZE = LOGICAL_SIZE * 2
FRAME_COUNT = 7
IRIS_FRAME_COUNT = 13
SEAL_FRAME_COUNT = 8
MOUTH_COUNT = 2
PAINT_COLORS = 32


def smoothstep(start, end, value):
    fraction = min(1.0, max(0.0, (value - start) / (end - start)))
    return fraction * fraction * (3.0 - 2.0 * fraction)


def cut_paint(entry, closed):
    cx, cy = entry["center"]
    half = LOGICAL_SIZE / entry["scale"]
    with Image.open(SOURCE / entry["painting"]) as source:
        paint = source.convert("RGB").resize(
            (LOGICAL_SIZE, LOGICAL_SIZE), Image.Resampling.LANCZOS,
            box=(cx - half, cy - half, cx + half, cy + half),
        )
    if not closed:
        # Merge isolated texels into the neighboring paint before reducing the palette.
        paint = Image.blend(paint, paint.filter(ImageFilter.MedianFilter(3)), 0.52)
        paint = paint.filter(ImageFilter.GaussianBlur(0.30))
    left, top, right, bottom = entry.get("bounds", [-82, -82, 82, 82])
    ice_seams = entry.get("ice_seams", False)
    blue_seams = entry.get("blue_seams", False)
    seam_opacity = entry.get("opacity", 1.0)
    colors = []
    values = []
    for index, (red, green, blue) in enumerate(paint.getdata()):
        x = index % LOGICAL_SIZE * 2 + 1 - LOGICAL_SIZE
        y = index // LOGICAL_SIZE * 2 + 1 - LOGICAL_SIZE
        radius = hypot(x, y / 0.88)
        edge = 1 - smoothstep(43, 77, radius)
        clearance = min(x - left, y - top, right - x, bottom - y)
        ice_glint = smoothstep(-38, 14, red - blue) * smoothstep(135, 192, red) if ice_seams else 0.0
        if closed:
            # Keep the warm fissures. The real floor shows between them.
            amber = min(red - blue, (green - blue) * 1.5)
            ember = smoothstep(12, 52, amber) * smoothstep(115, 188, red)
            opacity = max(ice_glint, ember) * edge * seam_opacity
        else:
            # Fade entire painted folds into the substrate with contiguous coverage.
            opacity = 1 - smoothstep(21, 57, radius)
        opacity *= smoothstep(0, 14, clearance)
        values.append(round(opacity * 255))
        # Give the source's narrow glints enough color to survive two-pixel sampling.
        cobalt = smoothstep(3, 36, blue - red) if blue_seams else 0.0
        colors.append(tuple(round(min(255, max(0, channel))) for channel in (
            red + ice_glint * 23 - cobalt * 5,
            green + cobalt * 7,
            blue - ice_glint * 68 + cobalt * 12,
        )))

    alpha = Image.new("L", paint.size)
    alpha.putdata(values)
    if closed and ice_seams:
        widened = alpha.filter(ImageFilter.MaxFilter(3)).point(lambda value: round(value * 0.48))
        alpha = ImageChops.lighter(alpha, widened)
    if closed:
        alpha = alpha.filter(ImageFilter.GaussianBlur(0.65))
    alpha = alpha.point(lambda value: round(value / 17) * 17)
    # Spend the palette on visible paint rather than neighboring props or scenery.
    visible = [color for color, coverage in zip(colors, alpha.getdata()) if coverage >= 34]
    palette_source = Image.new("RGB", (len(visible), 1))
    palette_source.putdata(visible)
    palette = palette_source.quantize(colors=PAINT_COLORS, dither=Image.Dither.NONE)
    paint.putdata(colors)
    paint = paint.quantize(palette=palette, dither=Image.Dither.NONE).convert("RGBA")
    paint.putalpha(alpha)
    return paint


def dormant_paint(open_paint):
    """Leave only quiet raised folds where the walkable floor closes over the mouth."""
    light = open_paint.convert("L")
    highlights = ImageChops.subtract(light, light.filter(ImageFilter.GaussianBlur(3)))
    coverage = ImageChops.multiply(highlights, open_paint.getchannel("A"))
    coverage = coverage.filter(ImageFilter.GaussianBlur(0.8)).point(
        lambda value: min(115, round(value * 4.0)),
    )
    dormant = open_paint.copy()
    dormant.putalpha(coverage)
    return dormant


def opening_frames(open_paint, closed_paint):
    yield closed_paint
    for index in range(1, FRAME_COUNT - 1):
        progress = index / (FRAME_COUNT - 1)
        width = round(LOGICAL_SIZE * (0.24 + 0.76 * progress))
        if width % 2:
            width -= 1
        depth = open_paint.resize((width, width), Image.Resampling.LANCZOS)
        depth = depth.rotate((1.0 - progress) * 14, Image.Resampling.BICUBIC)
        frame = closed_paint.copy()
        frame.putalpha(frame.getchannel("A").point(lambda alpha: round(alpha * (1.0 - progress))))
        origin = (LOGICAL_SIZE - width) // 2
        frame.alpha_composite(depth, (origin, origin))
        alpha = frame.getchannel("A")
        paint = frame.convert("RGB").quantize(colors=PAINT_COLORS, dither=Image.Dither.NONE).convert("RGBA")
        paint.putalpha(alpha)
        yield paint
    yield open_paint


def iris_radius(throat, angle):
    """Intersect a ray from the center with the marked throat polygon."""
    dx, dy = cos(angle), sin(angle)
    for (x, y), (next_x, next_y) in zip(throat, throat[1:] + throat[:1]):
        edge_x, edge_y = next_x - x, next_y - y
        denominator = dx * edge_y - dy * edge_x
        if denominator > 0:
            fraction = (x * dy - y * dx) / denominator
            if 0 <= fraction <= 1:
                return (x * edge_y - y * edge_x) / denominator
    raise ValueError("The iris throat must enclose its center in clockwise order")


def iris_frames(entry):
    """Pull the overlapping painted blades behind their fixed rim to reveal the shaft."""
    cx, cy = entry["center"]
    scale = entry["scale"]
    rim_x, rim_y = entry["iris"]["rim"]
    throat = [(x - cx, y - cy) for x, y in entry["iris"]["throat"]]
    with Image.open(SOURCE / entry["painting"]) as source:
        half = NATIVE_SIZE / 2 / scale
        paint = source.convert("RGB").resize(
            (NATIVE_SIZE, NATIVE_SIZE), Image.Resampling.LANCZOS,
            box=(cx - half, cy - half, cx + half, cy + half),
        )
    center = NATIVE_SIZE // 2

    def sample(x, y):
        return paint.getpixel((round(center - 0.5 + x * scale), round(center - 0.5 + y * scale)))

    geometry = []
    for y in range(LOGICAL_SIZE):
        for x in range(LOGICAL_SIZE):
            dx = (2 * x + 1 - center) / scale
            dy = (2 * y + 1 - center) / scale
            angle = atan2(dy, dx)
            distance = hypot(dx, dy)
            rim_fraction = hypot(dx / rim_x, dy / rim_y)
            rim_radius = 1 / hypot(cos(angle) / rim_x, sin(angle) / rim_y)
            coverage = 1.0 - smoothstep(1.14, 1.60, rim_fraction)
            geometry.append((dx, dy, angle, distance, rim_radius, round(coverage * 15) * 17))

    # Share one palette across the timeline so the ice rim never changes color.
    visible = [sample(x, y) for x, y, _, _, _, alpha in geometry if alpha]
    palette_source = Image.new("RGB", (len(visible), 1))
    palette_source.putdata(visible)
    palette = palette_source.quantize(colors=PAINT_COLORS, dither=Image.Dither.NONE)
    alpha = Image.new("L", (LOGICAL_SIZE, LOGICAL_SIZE))
    alpha.putdata([coverage for _, _, _, _, _, coverage in geometry])
    for index in range(IRIS_FRAME_COUNT):
        progress = index / (IRIS_FRAME_COUNT - 1)
        colors = []
        for x, y, angle, distance, rim_radius, coverage in geometry:
            if coverage == 0:
                colors.append(visible[0])
                continue
            if distance >= rim_radius or progress == 1:
                colors.append(sample(x, y))
                continue
            turn = 0.46 * (1 - progress)
            tip_radius = iris_radius(throat, angle + turn) * progress
            if distance < tip_radius:
                # Keep the shaft in place as the blades uncover it.
                shaft_radius = iris_radius(throat, angle)
                depth = min(distance, shaft_radius - 1)
                colors.append(sample(cos(angle) * depth, sin(angle) * depth))
                continue
            across_blade = (distance - tip_radius) / (rim_radius - tip_radius)
            paint_angle = angle + turn * (1 - smoothstep(0, 1, across_blade))
            paint_tip = iris_radius(throat, paint_angle)
            paint_rim = 1 / hypot(cos(paint_angle) / rim_x, sin(paint_angle) / rim_y)
            depth = paint_tip + across_blade * (paint_rim - paint_tip)
            colors.append(sample(cos(paint_angle) * depth, sin(paint_angle) * depth))
        cel = Image.new("RGB", (LOGICAL_SIZE, LOGICAL_SIZE))
        cel.putdata(colors)
        cel = cel.quantize(palette=palette, dither=Image.Dither.NONE).convert("RGBA")
        cel.putalpha(alpha)
        yield cel


def black_hole_paint(entry, size, painting):
    cx, cy = entry["center"]
    half = size / entry["scale"]
    with Image.open(SOURCE / painting) as source:
        return source.convert("RGB").resize(
            (size, size), Image.Resampling.LANCZOS,
            box=(cx - half, cy - half, cx + half, cy + half),
        )


def registered_floor_mask(entry, size, paint):
    plate = black_hole_paint(entry, size, entry["plate"])
    difference = ImageChops.difference(plate, paint)
    if "sealed" in entry:
        sealed = black_hole_paint(entry, size, entry["sealed"])
        difference = ImageChops.lighter(difference, ImageChops.difference(plate, sealed))
    red, green, blue = difference.split()
    mask = ImageChops.lighter(ImageChops.lighter(red, green), blue).point(
        lambda value: 255 if value > 4 else 0,
    )
    center = size // 2
    ImageDraw.Draw(mask).ellipse((center - 12, center - 12, center + 11, center + 11), fill=255)
    return mask


def paint_palette(paint, ink, mask=None):
    if mask is not None:
        colors = [color for color, opacity in zip(paint.getdata(), mask.getdata()) if opacity >= 34]
        paint = Image.new("RGB", (len(colors), 1))
        paint.putdata(colors)
    palette = paint.quantize(colors=PAINT_COLORS - 1, dither=Image.Dither.NONE)
    palette.putpalette(palette.getpalette()[:3 * (PAINT_COLORS - 1)] + list(ink))
    return palette


def black_hole_cel(entry, size):
    paint = black_hole_paint(entry, size, entry["painting"])
    fade_start, fade_end = entry.get("fade", [44, 76])
    alpha = Image.new("L", paint.size)
    alpha.putdata([
        round(15 * (1 - smoothstep(fade_start, fade_end, hypot(x, y)))) * 17
        for y in range(1 - size, size, 2)
        for x in range(1 - size, size, 2)
    ])
    # Keep a separate swatch for the small dark center even when the crop contains more ice.
    ink = paint.getpixel((size // 2, size // 2))
    if "plate" in entry:
        alpha = ImageChops.multiply(alpha, registered_floor_mask(entry, size, paint))
        palette = paint_palette(paint, ink, alpha)
    else:
        palette = paint_palette(paint.crop(alpha.getbbox()), ink)
    cel = paint.quantize(palette=palette, dither=Image.Dither.NONE).convert("RGBA")
    cel.putalpha(alpha)
    return cel


def sealing_frames(entry, opened):
    size = opened.width
    open_paint = black_hole_paint(entry, size, entry["painting"])
    closed_paint = black_hole_paint(entry, size, entry["sealed"])
    alpha = opened.getchannel("A")
    center = (size - 1) / 2
    # Keep both the black core and the sealed ice in the palette across the transition.
    samples = Image.new("RGB", (size * 2, size))
    samples.paste(open_paint, (0, 0))
    samples.paste(closed_paint, (size, 0))
    mask = None
    if "plate" in entry:
        mask = Image.new("L", samples.size)
        mask.paste(alpha, (0, 0))
        mask.paste(alpha, (size, 0))
    ink = open_paint.getpixel((size // 2, size // 2))
    palette = paint_palette(samples, ink, mask)
    for frame in range(SEAL_FRAME_COUNT - 1):
        aperture = frame / (SEAL_FRAME_COUNT - 1)
        pixels = []
        for y in range(size):
            for x in range(size):
                dx, dy = x - center, y - center
                radius = 2 * hypot(dx, dy)
                # The ice outside the crown keeps the same seams through the entire close.
                outer = smoothstep(65, 86, radius)
                blend = max(outer, aperture * smoothstep(25, 38, radius))
                color = tuple(round(a + (b - a) * blend) for a, b in zip(
                    closed_paint.getpixel((x, y)), open_paint.getpixel((x, y)),
                ))
                if aperture > 0 and radius < 26 * aperture:
                    # The opaque hole and lit lip contract together inside the sealed floor.
                    pull = 1 - smoothstep(22, 26, radius / aperture)
                    throat = open_paint.getpixel((round(center + dx / aperture), round(center + dy / aperture)))
                    color = tuple(round(a + (b - a) * pull) for a, b in zip(color, throat))
                pixels.append(color)
        cel = Image.new("RGB", opened.size)
        cel.putdata(pixels)
        cel = cel.quantize(palette=palette, dither=Image.Dither.NONE).convert("RGBA")
        cel.putalpha(alpha)
        yield cel
    yield opened


def frame_count(cels):
    if any("sealed" in entry for entry in cels):
        return SEAL_FRAME_COUNT
    if cels[0].get("black_hole"):
        return 1
    return IRIS_FRAME_COUNT if "iris" in cels[0] else FRAME_COUNT


def atlas_cel_size(cels):
    return cels[0].get("cel_size", NATIVE_SIZE)


def build_atlas(cels):
    count = frame_count(cels)
    native = atlas_cel_size(cels)
    size = native // 2
    atlas = Image.new("RGBA", (size * count, size * MOUTH_COUNT))
    for mouth, entry in enumerate(cels[:MOUTH_COUNT]):
        if entry.get("black_hole"):
            opened = black_hole_cel(entry, size)
            frames = sealing_frames(entry, opened) if "sealed" in entry else (opened,) * count
        elif "iris" in entry:
            frames = iris_frames(entry)
        else:
            open_paint = cut_paint(entry, closed=False)
            closed_paint = cut_paint(cels[2], closed=True) if mouth == 1 and len(cels) == 3 else dormant_paint(open_paint)
            frames = opening_frames(open_paint, closed_paint)
        for index, frame in enumerate(frames):
            atlas.paste(frame, (index * size, mouth * size))
    return atlas.resize((native * count, native * MOUTH_COUNT), Image.Resampling.NEAREST)


def main():
    registration = json.loads(REGISTRATION.read_text())
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("maps", nargs="*", metavar="MAP")
    args = parser.parse_args()
    maps = args.maps or list(registration)
    for name in maps:
        if name not in registration:
            parser.error(f"unknown map: {name}")
        build_atlas(registration[name]).save(OUTPUT / f"{name}-vortex-paint.png", optimize=True)
    print(f"Registered {len(maps)} populated-map vortex atlases.")


if __name__ == "__main__":
    main()
