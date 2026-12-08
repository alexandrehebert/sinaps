"""Fit the painted biome rings around Foxtrot's native portal artwork."""

from math import atan2, cos, hypot, sin, tau

from PIL import Image, ImageChops, ImageDraw, ImageFilter

from prepare_sluice_biome_mechanisms import (
    BIOMES, CAMPAIGN_BIOMES, HOUSING_COLORS, OUTPUT, ROOT, crisp_sprite,
)
from prepare_sluice_upright_portals import ART, ENERGY_FRAMES, ENERGY_SIZE

SOURCE = ROOT / "art/source/biome-fitted-portal-housings-v2"
HOUSING_SIZE = (128, 160)
HOUSING_OFFSET = (-64, -152)
CENTER = (64, 86)
RAYS = 360
DIRECTIONS = [(cos(tau * step / RAYS), sin(tau * step / RAYS)) for step in range(RAYS)]


def portal_body():
    """Register the largest aperture shared by the two native energy sprites."""
    body = Image.new("L", HOUSING_SIZE)
    for frame in ENERGY_FRAMES[:2]:
        with Image.open(ART / "native" / frame) as energy:
            mask = energy.getchannel("A").point(lambda alpha: 255 if alpha >= 128 else 0)
        # Select the connected interior and rim, leaving detached sparks free.
        ImageDraw.floodfill(mask, (ENERGY_SIZE[0] // 2, CENTER[1]), 127)
        mask = mask.point(lambda value: 255 if value == 127 else 0)
        registered = Image.new("L", HOUSING_SIZE)
        registered.paste(mask, (-54 - HOUSING_OFFSET[0], -152 - HOUSING_OFFSET[1]))
        body = ImageChops.lighter(body, registered)
    return body


def ray_intervals(mask, center):
    """Find the first and last painted positions along each radial line."""
    pixels = mask.load()
    intervals = []
    for dx, dy in DIRECTIONS:
        hits = []
        for distance in range(max(mask.size)):
            x = round(center[0] + dx * distance)
            y = round(center[1] + dy * distance)
            if not (0 <= x < mask.width and 0 <= y < mask.height):
                break
            if pixels[x, y]:
                hits.append(distance)
        intervals.append((hits[0], hits[-1]) if hits else None)
    return intervals


def source_profiles(paint):
    alpha = paint.getchannel("A").point(lambda value: 255 if value >= 160 else 0)
    center = ((paint.width - 1) / 2, (paint.height - 1) / 2)
    profiles = ray_intervals(alpha, center)
    if sum(interval is not None for interval in profiles) < RAYS * 0.85:
        raise ValueError("The housing painting needs a near-continuous ring around its center")
    # A narrow decorative break can use the nearest piece of the painted rim.
    valid = [index for index, interval in enumerate(profiles) if interval is not None]
    nearest = [index if interval else min(valid, key=lambda ray: abs((ray - index + 180) % RAYS - 180))
               for index, interval in enumerate(profiles)]
    filled = [profiles[index] for index in nearest]
    smoothed = []
    for ray, index in enumerate(nearest):
        nearby = [filled[(ray + shift) % RAYS] for shift in (-2, -1, 0, 1, 2)]
        smoothed.append((DIRECTIONS[index], *(sum(values) / len(values) for values in zip(*nearby))))
    return center, smoothed


def fit_housing(paint, aperture):
    alpha = paint.getchannel("A").point(lambda value: 255 if value >= 160 else 0)
    bounds = alpha.getbbox()
    if bounds is None:
        raise ValueError("The housing painting is empty")
    paint = paint.crop(bounds)
    paint.thumbnail((256, 320), Image.Resampling.BOX)
    source_center, profiles = source_profiles(paint)
    source_pixels = paint.load()
    output = Image.new("RGBA", HOUSING_SIZE)
    output_pixels = output.load()
    scale = min(HOUSING_SIZE[0] / paint.width, HOUSING_SIZE[1] / paint.height)
    for y in range(output.height):
        for x in range(output.width):
            dx, dy = x - CENTER[0], y - CENTER[1]
            ray = round(atan2(dy, dx) * RAYS / tau) % RAYS
            portal_edge = aperture[ray][1]
            direction, start, end = profiles[ray]
            # The lip sits under the glow and the lower sill meets the floor.
            inner = portal_edge - 4
            reach = max(7, min(13, (end - start) * scale))
            reach = min(reach, 7 + 6 * (1 - max(0, DIRECTIONS[ray][1]) ** 6))
            outer = portal_edge + reach
            distance = hypot(dx, dy)
            if not inner <= distance <= outer:
                continue
            u = (distance - inner) / (outer - inner)
            sample = start + 1.5 + (end - start - 3) * u
            sx = round(source_center[0] + direction[0] * sample)
            sy = round(source_center[1] + direction[1] * sample)
            color = source_pixels[sx, sy]
            if color[3] < 160:
                # Preserve the continuous lip through transparent chips in the source.
                sx = round(source_center[0] + direction[0] * (start + end) / 2)
                sy = round(source_center[1] + direction[1] * (start + end) / 2)
                color = source_pixels[sx, sy]
            # Put a dark ink step on the outside and leave the luminous lip facing the portal.
            ink = 0.57 if outer - distance < 1.4 else 1.0
            output_pixels[x, y] = (*(round(channel * ink) for channel in color[:3]), 255)
    alpha = output.getchannel("A")
    interior = alpha.filter(ImageFilter.MinFilter(3))
    paint = Image.composite(output.filter(ImageFilter.MedianFilter(3)), output, interior)
    return crisp_sprite(paint, HOUSING_SIZE, HOUSING_COLORS)


def main():
    aperture = ray_intervals(portal_body(), CENTER)
    for biome in (*CAMPAIGN_BIOMES, *BIOMES):
        with Image.open(SOURCE / f"{biome}.png") as original:
            housing = fit_housing(original.convert("RGBA"), aperture)
        housing.save(OUTPUT / f"{biome}-portal-housing-v2.png", optimize=True)
    print("Fitted the eight painted biome housings to the current portal artwork.")


if __name__ == "__main__":
    main()
