"""Place the approved Forest vortex paint on registered, populated map plates."""

import argparse
from math import hypot

from PIL import Image, ImageDraw, ImageFilter

from prepare_vortex_paint import SOURCE, smoothstep

ART = SOURCE / "forest-court-portal-seal"
COURTS = SOURCE / "forest-vortex-courts"
CAMPAIGN = SOURCE / "forest-vortex-campaign"
PATCH_RADIUS = 100
NATIVE_SCALE = 1.14
SHADE_RADIUS = 93
GROUND_SHADE = 0.36
SEALED_SHADE_SCALE = 0.74
MOUTHS = ((397, 483), (1017, 855))
# Light and shadow colors for the two floor ribbons in each material.
MATERIALS = {
    "desert": ((236, 201, 139), (146, 103, 56)),
    "snow": ((204, 240, 250), (98, 155, 185)),
    "volcanic": ((163, 151, 165), (73, 64, 80)),
    "urban": ((171, 162, 139), (83, 87, 79)),
}
CAMPAIGN_MAPS = {
    "portal-crossing": (((367, 504), (677, 504)), MATERIALS["snow"]),
    "vortex-riff": (((1049, 438), (1607, 438)), MATERIALS["volcanic"]),
}
# Loose traces around the muted, outer ridges in the approved painting.
BLUE_RIDGE = [(-68, 11), (-56, 3), (-35, 20), (-17, 28), (2, 40), (26, 32),
              (47, 19), (50, 24), (28, 45), (7, 51), (-23, 40), (-42, 28), (-65, 15)]
AMBER_RIDGE = [(-72, 22), (-54, 9), (-38, 15), (-16, 29), (12, 40), (36, 34),
               (65, 15), (77, 10), (69, 24), (41, 43), (13, 54), (-13, 48), (-61, 16)]


def donor_patch(file_name, center):
    # Sample the generated painting once, with the same scale as the Forest atlas.
    cx, cy = center
    half = PATCH_RADIUS / NATIVE_SCALE
    size = 2 * PATCH_RADIUS
    with Image.open(ART / file_name) as painting:
        return painting.convert("RGB").resize(
            (size, size), Image.Resampling.LANCZOS, box=(cx - half, cy - half, cx + half, cy + half),
        )


def ridge_mask(amber, size):
    mask = Image.new("L", (size, size))
    trace = AMBER_RIDGE if amber else BLUE_RIDGE
    ImageDraw.Draw(mask).polygon(
        [(PATCH_RADIUS + x * NATIVE_SCALE, PATCH_RADIUS + y * NATIVE_SCALE) for x, y in trace],
        fill=255,
    )
    return mask.filter(ImageFilter.GaussianBlur(3))


def painted_mouth(paint, light, shadow, amber, opened):
    side = paint.width
    ridge = ridge_mask(amber, side)
    output = Image.new("RGBA", paint.size)
    pixels = []
    for index, color in enumerate(paint.getdata()):
        red, green, blue = color
        x, y = index % side, index // side
        radius = hypot(x + 0.5 - PATCH_RADIUS, y + 0.5 - PATCH_RADIUS)
        if amber:
            current = smoothstep(15, 66, red - green) * smoothstep(75, 150, red)
            current = max(current, smoothstep(130, 200, red) * smoothstep(40, 105, red - blue))
        else:
            current = smoothstep(2, 40, blue - red) * smoothstep(53, 110, blue)
        if opened:
            current = max(current, 1 - smoothstep(17, 24, radius))
        tone = smoothstep(62, 164, (red + green + blue) / 3)
        ridge_color = tuple(round(dark + (bright - dark) * tone) for bright, dark in zip(light, shadow))
        # Tint the forest substrate where it forms the ridge. Keep the luminous paint itself.
        coverage = ridge.getpixel((x, y)) / 255 * smoothstep(72, 118, max(color))
        coverage *= (1 - current) * 0.82
        opacity = current + coverage
        weight = current / opacity if opacity else 0
        blended = tuple(round(base + (ink - base) * weight) for base, ink in zip(ridge_color, color))
        alpha = opacity * (1 - smoothstep(76, 98, radius))
        pixels.append((*blended, round(255 * alpha)))
    output.putdata(pixels)
    return output


def compose(plate, mouths, patches):
    composition = plate.copy()
    for (cx, cy), patch in zip(mouths, patches):
        composition.paste(patch, (cx - PATCH_RADIUS, cy - PATCH_RADIUS), patch)
    return composition


def shade_floor(plate, mouths, amber_scale):
    composition = plate.copy()
    for (cx, cy), scale in zip(mouths, (1.0, amber_scale)):
        mask = Image.new("L", (2 * SHADE_RADIUS, 2 * SHADE_RADIUS))
        mask.putdata([
            round(255 * GROUND_SHADE * scale * (1 - smoothstep(31, SHADE_RADIUS, hypot(x, y))))
            for y in range(-SHADE_RADIUS, SHADE_RADIUS)
            for x in range(-SHADE_RADIUS, SHADE_RADIUS)
        ])
        composition.paste((0, 0, 0), (cx - SHADE_RADIUS, cy - SHADE_RADIUS), mask)
    return composition


def compose_maps(directory, maps, shade_preview=False):
    blue = donor_patch("open.png", (373, 421))
    amber = donor_patch("open.png", (930, 841))
    sealed = donor_patch("amber-sealed.png", (930, 841))
    for name, (mouths, (light, shadow)) in maps.items():
        with Image.open(directory / f"{name}-plate.webp") as source:
            plate = source.convert("RGB")
        entry = painted_mouth(blue, light, shadow, amber=False, opened=True)
        exit_open = painted_mouth(amber, light, shadow, amber=True, opened=True)
        exit_sealed = painted_mouth(sealed, light, shadow, amber=True, opened=False)
        for state, exit_paint, amber_scale in (
            ("open", exit_open, 1.0),
            ("sealed", exit_sealed, SEALED_SHADE_SCALE),
        ):
            floor = shade_floor(plate, mouths, amber_scale) if shade_preview else plate
            suffix = f"shaded-{state}" if shade_preview else state
            compose(floor, mouths, (entry, exit_paint)).save(directory / f"{name}-{suffix}.webp", lossless=True)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--campaign", action="store_true", help="Compose the opening campaign maps.")
    parser.add_argument("--shade-preview", action="store_true", help="Include the runtime ground shade.")
    options = parser.parse_args()
    if options.campaign:
        compose_maps(CAMPAIGN, CAMPAIGN_MAPS, options.shade_preview)
    else:
        compose_maps(COURTS, {name: (MOUTHS, material) for name, material in MATERIALS.items()}, options.shade_preview)
