"""Extract Foxtrot gates and registered terrain from their full-map designs."""

import argparse
import json

from PIL import Image, ImageChops, ImageDraw, ImageFilter

from prepare_campaign_scenery import LAVA_CROP, sample_volcanic
from prepare_campaign_doors import FRAME_SIZE, FULL_MAPS, SHUTTER_RECT, polygon_mask
from prepare_sluice_terrain import OUTPUT, ROOT, validate

SOURCE = ROOT / "art/source/biome-doors-in-context-v1"
FOREST_DOOR = ROOT / "art/source/first-bites-root-door-v3"
FOREST_CLOSED_MAP = FULL_MAPS / "forest-recessed-closed.png"
FOREST_GENERATED_OPENING = (724, 177, 812, 275)
MAPS = ("forest", "volcanic", "urban", "sea", "tropical", "temple")
GROUND_COLORS = 48
FOREST_FRAME_SIZE = (288, 184)
FOREST_FRAME_OFFSET = (-144, -156)
DEFAULT_CREST = ((87, 26), (93, 21), (99, 26), (93, 32))


def forest_art(plan):
    with Image.open(SOURCE / "forest.png") as raw:
        painting = raw.convert("RGB")
    size = tuple(plan["size"])
    logical = painting.resize((size[0] // 2, size[1] // 2), Image.Resampling.NEAREST)
    ground = logical.quantize(colors=GROUND_COLORS, dither=Image.Dither.NONE)
    ground = ground.resize(size, Image.Resampling.NEAREST)

    x, y = plan["contact"]
    fx, fy = x + FOREST_FRAME_OFFSET[0], y + FOREST_FRAME_OFFSET[1]
    frame_rect = (fx, fy, fx + FOREST_FRAME_SIZE[0], fy + FOREST_FRAME_SIZE[1])
    panel_rect = (x - 68, y - 94, x + 68, y + 50)
    outline = polygon_mask(painting.size, plan["outer"])
    opening = polygon_mask(painting.size, plan["opening"])
    silhouette = ImageChops.subtract(outline, opening).resize(size, Image.Resampling.NEAREST).crop(frame_rect)
    passage = opening.resize(size, Image.Resampling.NEAREST).crop(panel_rect)
    frame = ground.convert("RGBA").crop(frame_rect)
    frame.putalpha(silhouette)
    shadow = Image.new("RGBA", frame.size, "white")
    shadow.putalpha(silhouette)
    crest = Image.new("L", frame.size)
    ImageDraw.Draw(crest).polygon([(138, 57), (144, 52), (150, 57), (144, 63)], fill=192)
    glow = Image.new("RGBA", frame.size, "white")
    glow.putalpha(ImageChops.multiply(crest, silhouette))
    recess = ground.convert("RGBA").crop(panel_rect)
    recess.putalpha(passage)

    with Image.open(FOREST_DOOR / "forest-closed-generated.png") as generated:
        wooden_face = generated.convert("RGB").crop(FOREST_GENERATED_OPENING)
    left, top, right, bottom = opening.getbbox()
    closed = painting.copy()
    wood = wooden_face.resize((right - left, bottom - top), Image.Resampling.NEAREST)
    closed.paste(wood, (left, top))
    face = closed.resize(size, Image.Resampling.NEAREST).crop(panel_rect)
    face = face.resize((68, 72), Image.Resampling.NEAREST)
    face = face.quantize(colors=28, dither=Image.Dither.NONE)
    face = face.resize(recess.size, Image.Resampling.NEAREST).convert("RGBA")
    face.putalpha(passage)
    keyed = face.copy()
    # Forest Court keeps a small carved keyway at the existing key contact.
    ink = ImageDraw.Draw(keyed)
    ink.ellipse((66, 61, 71, 66), fill="#232117")
    ink.polygon([(68, 65), (69, 65), (72, 70), (65, 70)], fill="#232117")
    atlas = Image.new("RGBA", (272, 144))
    atlas.paste(keyed, (0, 0))
    atlas.paste(face, (136, 0))

    composition = ground.convert("RGBA")
    composition.alpha_composite(face, panel_rect[:2])
    return ground, composition.convert("RGB"), frame, shadow, glow, recess, atlas


def bake_forest(plan):
    ground, closed, frame, shadow, glow, recess, atlas = forest_art(plan)
    # Register both full-map states before publishing the extracted runtime layers.
    ground.convert("RGB").save(FULL_MAPS / "forest.png", optimize=True)
    closed.save(FOREST_CLOSED_MAP, optimize=True)
    atlas.save(FOREST_DOOR / "forest-registered-faces.png", optimize=True)
    for suffix, image in (("map-ground", ground), ("exit", frame), ("exit-shadow", shadow),
                          ("exit-glow", glow), ("open", recess)):
        image.save(OUTPUT / f"forest-{suffix}.png", optimize=True)


def fitted_cutout(image, outline, mouth, seam):
    """Register the arch to the 62 px opening and the shared 8 px footing."""
    outer_left, outer_top, outer_right, outer_bottom = outline.getbbox()
    left, top, right, _ = mouth.getbbox()
    width = right - left
    # Side roots and buttresses may be much wider than the gameplay aperture.
    west = min(61, round((left - outer_left) * 62 / width))
    east = min(61, round((outer_right - right) * 62 / width))
    rows = (outer_top, top, seam, outer_bottom)
    anchor_rows = (7, 54, 128, min(141, 128 + max(0, outer_bottom - seam)))
    columns = (outer_left, left, right, outer_right)
    anchor_columns = (62 - west, 62, 124, 124 + east)
    result = Image.new(image.mode, FRAME_SIZE)
    for src_y, next_y, dst_y, end_y in zip(rows, rows[1:], anchor_rows, anchor_rows[1:]):
        for src_x, next_x, dst_x, end_x in zip(columns, columns[1:], anchor_columns, anchor_columns[1:]):
            if end_y > dst_y and end_x > dst_x and next_y > src_y and next_x > src_x:
                tile = image.crop((src_x, src_y, next_x, next_y))
                tile = tile.resize((end_x - dst_x, end_y - dst_y), Image.Resampling.NEAREST)
                result.paste(tile, (dst_x, dst_y))
    return result


def crest_mask(solid, plan):
    band = Image.new("L", solid.size)
    points = [tuple(point) for point in plan.get("frame_crest", DEFAULT_CREST)]
    ImageDraw.Draw(band).polygon(points, fill=192)
    return ImageChops.multiply(band, solid)


def bake_frame(biome, picture, plan):
    outline = polygon_mask(picture.size, plan["outer"])
    mouth = ImageChops.multiply(outline, polygon_mask(picture.size, plan["opening"]))
    layers = [
        fitted_cutout(image, outline, mouth, plan["seam"])
        for image in (picture, ImageChops.subtract(outline, mouth), mouth)
    ]
    paint, solid, recess_alpha = layers
    frame = paint.quantize(colors=40, dither=Image.Dither.NONE).convert("RGBA")
    frame.putalpha(solid)
    shadow = Image.new("RGBA", FRAME_SIZE, "white")
    shadow.putalpha(solid)
    recess = paint.convert("RGBA")
    recess.putalpha(recess_alpha)
    recess = recess.crop(SHUTTER_RECT)
    # Preserve a small gameplay indicator on the door's visible lintel.
    glow = Image.new("RGBA", FRAME_SIZE, "white")
    glow.putalpha(crest_mask(solid, plan))
    for suffix, sprite in (("exit", frame), ("exit-shadow", shadow), ("open", recess), ("exit-glow", glow)):
        sprite.save(OUTPUT / f"{biome}-{suffix}.png", optimize=True)
    return frame, recess


def align_footing(terrain, source_row, contact_row):
    """Reposition the paving near the door while retaining the surrounding map."""
    upper = max(0, min(source_row, contact_row) - 57)
    lower = min(terrain.height, max(source_row, contact_row) + 57)
    aligned = terrain.copy()
    for start, end, dst, stop in ((upper, source_row, upper, contact_row),
                                 (source_row, lower, contact_row, lower)):
        strip = terrain.crop((0, start, terrain.width, end))
        strip = strip.resize((terrain.width, stop - dst), Image.Resampling.NEAREST)
        aligned.paste(strip, (0, dst))
    return aligned


def native_ground(biome, picture, plan):
    with Image.open(SOURCE / f"{biome}-ground.png") as clean:
        clean = clean.convert("RGB").resize(picture.size, Image.Resampling.NEAREST)
    # Preserve the exact authored environment outside the gate retouch.
    mask = Image.new("L", picture.size)
    left, top, right, bottom = polygon_mask(picture.size, plan["outer"]).getbbox()
    ImageDraw.Draw(mask).rectangle((left - 12, top - 12, right + 12, bottom + 12), fill=255)
    underlay = Image.composite(clean, picture, mask.filter(ImageFilter.GaussianBlur(4)))

    size = tuple(plan["size"])
    logical = (size[0] // 2, size[1] // 2)
    if biome == "volcanic":
        fitted = sample_volcanic(underlay, logical)
        split = picture.height // 2
        source_row = round((plan["seam"] - split) * logical[1] / (picture.height - split))
    else:
        fitted = underlay.resize(logical, Image.Resampling.NEAREST)
        source_row = round(plan["seam"] * logical[1] / picture.height)
    fitted = align_footing(fitted, source_row, (plan["contact"][1] + 8) // 2)
    if biome == "volcanic":
        # Keep the original river paint aligned with its liquid coverage.
        with Image.open(OUTPUT / "volcanic-campaign-ground.png") as registered:
            chasm = registered.convert("RGB").resize(logical, Image.Resampling.NEAREST)
        left, _, right, _ = LAVA_CROP
        weight = Image.new("L", logical)
        ImageDraw.Draw(weight).rectangle((left - 10, 0, right + 10, logical[1] - 1), fill=255)
        fitted = Image.composite(chasm, fitted, weight.filter(ImageFilter.GaussianBlur(3)))
    indexed = fitted.quantize(colors=GROUND_COLORS, dither=Image.Dither.NONE)
    return indexed.resize(size, Image.Resampling.NEAREST)


def same_visible_pixels(left, right):
    blank = Image.new("RGBA", left.size)
    left = Image.alpha_composite(blank, left)
    right = Image.alpha_composite(blank, right)
    return ImageChops.difference(left, right).getbbox(alpha_only=False) is None


def check_map(biome, plan):
    size = tuple(plan["size"])
    ground_path = OUTPUT / f"{biome}-map-ground.png"
    with Image.open(ground_path) as ground:
        validate(ground.convert("RGB"), size, GROUND_COLORS, ground_path.name)
        expected = ground.convert("RGBA")
    master = FULL_MAPS / f"{biome}.png"
    x, y = plan["contact"]
    frame_offset = FOREST_FRAME_OFFSET if biome == "forest" else (-93, -120)
    for layer, offset in (("exit", frame_offset), ("open", (-68, -94))):
        with Image.open(OUTPUT / f"{biome}-{layer}.png") as sprite:
            expected.alpha_composite(sprite.convert("RGBA"), (x + offset[0], y + offset[1]))
    with Image.open(master) as composition:
        if composition.size != size or ImageChops.difference(composition.convert("RGB"), expected.convert("RGB")).getbbox():
            raise ValueError(f"{master.name} must show the current in-game gate on its registered map.")
    if "frame_crest" in plan:
        with (Image.open(OUTPUT / f"{biome}-exit.png") as frame,
              Image.open(OUTPUT / f"{biome}-exit-glow.png") as glow):
            if ImageChops.difference(crest_mask(frame.getchannel("A"), plan), glow.getchannel("A")).getbbox():
                raise ValueError(f"The {biome} exit glow must match its registered crest.")
    for suffix in (".png", "-ground.png", "-reference.png", ".prompt.txt", "-ground.prompt.txt"):
        if not (SOURCE / f"{biome}{suffix}").is_file():
            raise ValueError(f"Missing {biome} full-map source artifact {suffix}.")
    if biome == "forest":
        for source in ("forest-edit-reference.png", "forest-closed-generated.png", "forest-closed.prompt.txt",
                       "forest-half-open-generated.png", "forest-half-open.prompt.txt"):
            if not (FOREST_DOOR / source).is_file():
                raise ValueError(f"Missing Forest gate source {source}.")
        _, _, _, _, _, recess, faces = forest_art(plan)
        width, height = recess.size
        for index, (sheet, static) in enumerate((("shutter", "locked"), ("keyless-shutter", "keyless"))):
            face = faces.crop((index * width, 0, (index + 1) * width, height))
            with Image.open(OUTPUT / f"forest-{sheet}.png") as cels:
                first = cels.crop((0, 0, width, height))
                middle = cels.crop((2 * width, height, 3 * width, 2 * height))
                last = cels.crop((7 * width, height, 8 * width, 2 * height))
            with Image.open(OUTPUT / f"forest-{static}.png") as still:
                if not (same_visible_pixels(first, face) and same_visible_pixels(still, face)
                        and same_visible_pixels(last, recess)):
                    raise ValueError(f"The Forest {sheet} must match the registered closed and open poses.")
            left, center, right = (45, 91), (68, 91), (92, 91)
            if (middle.getpixel(center) != recess.getpixel(center)
                    or any(middle.getpixel(hinge_side) == recess.getpixel(hinge_side)
                           for hinge_side in (left, right))):
                raise ValueError(f"The Forest {sheet} must open from the center between both leaves.")
        with Image.open(OUTPUT / "forest-door-swing-shadow.png") as shadow:
            middle = shadow.crop((2 * width, height, 3 * width, 2 * height)).getchannel("A")
            last = shadow.crop((7 * width, height, 8 * width, 2 * height)).getchannel("A")
            if any(middle.getpixel(point) != alpha for point, alpha in
                   ((left, 255), (center, 0), (right, 255))) or last.getbbox():
                raise ValueError("The Forest door shadow must follow the swinging leaves.")
        with Image.open(OUTPUT / "forest-keyless.png") as door:
            expected.alpha_composite(door.convert("RGBA"), (x - 68, y - 94))
        with Image.open(FOREST_CLOSED_MAP) as closed:
            if closed.size != size or ImageChops.difference(closed.convert("RGB"), expected.convert("RGB")).getbbox():
                raise ValueError("First Bites must match the closed full-map pose.")


def bake_map(biome, plan):
    with Image.open(SOURCE / f"{biome}.png") as raw:
        picture = raw.convert("RGB")
    frame, recess = bake_frame(biome, picture, plan)
    ground = native_ground(biome, picture, plan)
    ground.save(OUTPUT / f"{biome}-map-ground.png", optimize=True)
    composition = ground.convert("RGBA")
    x, y = plan["contact"]
    composition.alpha_composite(frame, (x - 93, y - 120))
    composition.alpha_composite(recess, (x - 68, y - 94))
    composition.convert("RGB").save(FULL_MAPS / f"{biome}.png", optimize=True)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true", help="Validate the registered map artwork and source files.")
    parser.add_argument("--biome", choices=MAPS, help="Process a single map.")
    parser.add_argument("--bake-only", action="store_true", help="Publish layers before generating shutter cels.")
    arguments = parser.parse_args()
    plans = json.loads((SOURCE / "registration.json").read_text(encoding="utf-8"))
    names = (arguments.biome,) if arguments.biome else MAPS
    for biome in names:
        if not arguments.check:
            if biome == "forest":
                bake_forest(plans[biome])
            else:
                bake_map(biome, plans[biome])
        if not arguments.bake_only:
            check_map(biome, plans[biome])
    if not arguments.bake_only:
        print("Verified full-map art for " + ", ".join(names) + ".")


if __name__ == "__main__":
    main()
