#!/usr/bin/env python3
"""Register scarf-free skin and an independent bandana at the existing head origins."""

from PIL import Image, ImageChops, ImageFilter

from register_current_heads import KNOT_OUTPUT, OLIVE, POSES, ROOT, fit_cell


REVIEW = ROOT / "art/review/sluice-layered-heads-v1"
OUTPUT = ROOT / "archive/art/runtime/sluice-layered-heads-v1"


def prepare_skin(raw):
    skin = Image.new("RGBA", raw.size)
    for y in range(raw.height):
        for x in range(raw.width):
            r, g, b, alpha = raw.getpixel((x, y))
            if alpha < 172:
                continue
            if r <= g + 11 and g >= b + 9:
                r, g, b = min(OLIVE, key=lambda color: abs(color[1] - g))
            skin.putpixel((x, y), (r, g, b, 255))
    return skin


def peel_skin_rim(skin):
    # The shared head/body shader inks the outline. Keep dark interior
    # features and remove the baked edge that would cut across the neck.
    paint = skin.copy()
    alpha = paint.getchannel("A")
    edge = ImageChops.subtract(alpha, alpha.filter(ImageFilter.MinFilter(5)))
    for y in range(skin.height):
        for x in range(skin.width):
            pixel = paint.getpixel((x, y))
            if not edge.getpixel((x, y)) or max(pixel[:3]) > 54:
                continue
            neighbors = [
                (dx * dx + dy * dy, px, py)
                for dy in range(-4, 5) for dx in range(-4, 5)
                if 0 <= (px := x + dx) < skin.width and 0 <= (py := y + dy) < skin.height
                and paint.getpixel((px, py))[3] and max(paint.getpixel((px, py))[:3]) > 54
            ]
            if neighbors:
                _, px, py = min(neighbors)
                skin.putpixel((x, y), paint.getpixel((px, py)))


def main():
    atlas = Image.open(REVIEW / "bare-head-source.png").convert("RGBA")
    OUTPUT.mkdir(parents=True, exist_ok=True)
    for index, (facing, (origin, landmark, scale, _, _tie)) in enumerate(POSES.items()):
        dressed = Image.open(KNOT_OUTPUT / f"{facing}-head-fill.png").convert("RGBA")
        dye = Image.open(KNOT_OUTPUT / f"{facing}-bandana-shades.png").convert("RGBA")
        bare = prepare_skin(fit_cell(atlas, index, dressed.size, origin, landmark, scale))
        peel_skin_rim(bare)

        # Include the cloth hem and the dark crease around the tied ends.
        # The dye remains clipped to the original painted fabric pixels.
        cloth = dressed.copy()
        cloth_alpha = ImageChops.multiply(
            dressed.getchannel("A"), dye.getchannel("A").filter(ImageFilter.MaxFilter(5)))
        cloth.putalpha(cloth_alpha)
        bare.save(OUTPUT / f"{facing}-skin.png")
        cloth.save(OUTPUT / f"{facing}-cloth.png")
        dye.save(OUTPUT / f"{facing}-dye.png")


if __name__ == "__main__":
    main()
