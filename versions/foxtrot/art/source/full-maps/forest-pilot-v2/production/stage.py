"""Bake both Forest feasibility maps together in a disposable Foxtrot project."""

import argparse
import json
from pathlib import Path
import runpy
from shutil import copyfile
from tempfile import TemporaryDirectory

from PIL import Image, ImageChops, ImageDraw, ImageFilter


ROOT = Path(__file__).resolve().parent
ACTIVE_PROJECT = ROOT.parents[4]
# The organic ownership boundary stays in quiet soil beyond the wet bank.
RIVER_OUTLINE = [
    (612, 0), (628, 158), (601, 326), (626, 488), (608, 645),
    (622, 830), (610, 1008), (635, 1199), (926, 1199), (901, 1032),
    (918, 858), (905, 677), (924, 512), (915, 338), (928, 176), (910, 0),
]


def require_identical(original, rebuilt, description):
    if ImageChops.difference(original.convert("RGB"), rebuilt.convert("RGB")).getbbox():
        raise ValueError(f"{description} did not preserve registered colors")
    if ImageChops.difference(original.getchannel("A"), rebuilt.getchannel("A")).getbbox():
        raise ValueError(f"{description} did not preserve registered opacity")


def luminance(rgb):
    red, green, blue = rgb[:3]
    return (54 * red + 183 * green + 19 * blue) // 256


def highlight_percentile(image):
    values = sorted(luminance(pixel) for pixel in image.getdata() if pixel[3] >= 248)
    return values[int((len(values) - 1) * 0.9)]


def shade_fern(plant):
    """Repaint olive midtones and honey highlights at the registered pitch."""
    shaded = plant.copy()
    pixels = []
    for red, green, blue, alpha in plant.getdata():
        # Keep the existing cool cores. Remap the conspicuously yellow
        # upper leaves to the darker olive-gold range of Forest undergrowth.
        value = luminance((red, green, blue))
        weight = min(1, max(0, (value - 83) / 117))
        pixels.append((
            max(0, round(red - 49 * weight)),
            max(0, round(green - 36 * weight)),
            min(255, round(blue + 7 * weight)),
            alpha,
        ))
    shaded.putdata(pixels)
    if shaded.size != plant.size or shaded.getchannel("A").tobytes() != plant.getchannel("A").tobytes():
        raise ValueError("Fern color pass changed the native silhouette")
    return shaded


def make_fern(output, metadata, palette):
    with Image.open(ROOT / metadata["source"]) as source:
        source = source.convert("RGBA")
    alpha = source.getchannel("A")
    shape = alpha.point(lambda value: 255 if value >= 32 else 0)
    if shape.getbbox() is None or alpha.getextrema()[0] != 0 or alpha.getextrema()[1] < 248:
        raise ValueError("Fern source needs a real transparent silhouette")
    source.putalpha(alpha.point(lambda value: 0 if value < 32 else min(255, round(value * 255 / 248))))
    plant = source.crop(shape.getbbox())
    width = metadata["native_width"]
    scale = plant.width / width
    height = round(plant.height / scale)
    plant = plant.transform(
        (width, height), Image.Transform.AFFINE, (scale, 0, 0, 0, scale, 0),
        Image.Resampling.NEAREST,
    )
    # The small transparent margin lets the ground-contact layer extend below the fronds.
    canvas = Image.new("RGBA", (width, height + 8))
    canvas.paste(plant)
    original_luma = highlight_percentile(canvas)
    if palette == "restrained":
        canvas = shade_fern(canvas)
    final_luma = highlight_percentile(canvas)
    if palette == "restrained" and final_luma > original_luma - 20:
        raise ValueError("Restrained fern must lower the brightest native pixel clusters")
    alpha = canvas.getchannel("A")
    front_mask = Image.new("L", canvas.size)
    ImageDraw.Draw(front_mask).polygon(
        [tuple(point) for point in metadata["foreground_outline"]], fill=255,
    )
    back, front = canvas.copy(), canvas.copy()
    back.putalpha(ImageChops.multiply(alpha, ImageChops.invert(front_mask)))
    front.putalpha(ImageChops.multiply(alpha, front_mask))
    if not back.getchannel("A").getbbox() or not front.getchannel("A").getbbox():
        raise ValueError("Both fern layers must contain foliage")
    # Compare composited pixels on opaque soil to ignore RGB in empty texels.
    soil = Image.new("RGBA", canvas.size, "#775437")
    original = Image.alpha_composite(soil, canvas)
    rebuilt = Image.alpha_composite(Image.alpha_composite(soil, back), front)
    require_identical(original, rebuilt, "Fern layer split")
    contact_alpha = Image.new("L", canvas.size)
    ImageDraw.Draw(contact_alpha).polygon(
        [tuple(point) for point in metadata["contact"]], fill=105,
    )
    contact = Image.new("RGBA", canvas.size, "#342815")
    contact.putalpha(contact_alpha.filter(ImageFilter.GaussianBlur(2)))
    point = tuple(metadata["pivot"])
    if alpha.getpixel(point) < 248 or contact.getchannel("A").getpixel(point) < 64:
        raise ValueError("The fern root pivot must sit on visible plant and contact pixels")
    for name, image in (("fern-back", back), ("fern-front", front),
                        ("fern-cover", canvas), ("fern-contact", contact)):
        image.save(output / f"{name}.png")
    return {
        "size": list(canvas.size),
        "opaque_width": alpha.getbbox()[2] - alpha.getbbox()[0],
        "palette": palette,
        "highlight_percentile_before": original_luma,
        "highlight_percentile_after": final_luma,
    }


def split_water(painted, output):
    source = painted.convert("RGBA")
    coverage = Image.new("L", source.size)
    ImageDraw.Draw(coverage).polygon(RIVER_OUTLINE, fill=255)
    # The thresholds remain inside the existing painted soil. The build restores
    # exactly the pixels that the fully opaque middle takes ownership of.
    feather = coverage.filter(ImageFilter.GaussianBlur(6))
    overlay = source.copy()
    overlay.putalpha(feather)
    soil = source.copy()
    soil.putalpha(ImageChops.invert(feather.point(lambda value: 255 if value == 255 else 0)))
    rebuilt = Image.alpha_composite(soil, overlay)
    require_identical(source, rebuilt, "Portal Crossing transition split")
    soil.save(output / "portal-crossing-soil.png")
    overlay.crop(feather.getbbox()).save(output / "portal-crossing-riverbank.png")
    rebuilt.save(output / "portal_crossing.png")
    return {"riverbank_bounds": list(feather.getbbox()), "recomposed_exact": True}


def stage(project, palette="original"):
    project = project.resolve()
    if project == ACTIVE_PROJECT or ACTIVE_PROJECT in project.parents:
        raise ValueError("Use a disposable copy outside the Foxtrot source tree")
    metadata = json.loads((ROOT / "placements.json").read_text())
    if set(metadata["shared_maps"]) != set(metadata["maps"]) or set(metadata["maps"]) != {
        "first_bites", "portal_crossing",
    }:
        raise ValueError("Shared fern requires both First Bites and Portal Crossing")
    for spec in metadata["maps"].values():
        scene = project / spec["scene"].removeprefix("res://")
        if not scene.is_file():
            raise FileNotFoundError(scene)
    review = project / "review"
    review.mkdir(exist_ok=True)
    destination = review / "production"
    if destination.exists():
        raise FileExistsError(f"Use a clean review destination: {destination}")
    config = project / "project.godot"
    lines = config.read_text().splitlines()
    if sum(line.startswith("run/main_scene=") for line in lines) != 1:
        raise ValueError("Expected one default scene in the disposable project")
    presets = project / "export_presets.cfg"
    exported = presets.read_text()
    if exported.count('include_filter=""') != 1:
        raise ValueError("Expected an isolated all-resources Web preset with an empty include filter")
    with TemporaryDirectory(dir=review) as scratch:
        work = Path(scratch)
        output = work / "production"
        output.mkdir()
        metadata["fern"].update(make_fern(output, metadata["fern"], palette))
        source_bake = ROOT.parent / "viewport" / "bake-surroundings.py"
        runpy.run_path(str(source_bake))["bake"](work)
        copyfile(work / "first_wide.png", output / "first_bites.png")
        with Image.open(work / "portal_wide.png") as painted:
            metadata["maps"]["portal_crossing"].update(split_water(painted, output))
        for name in ("capture.gd", "capture.tscn", "fern-depth.gdshader"):
            copyfile(ROOT / f"{name}.in", output / name)
        # GDScript reads this via FileAccess. Export this JSON along with the review.
        (output / "production-layout.json").write_text(json.dumps(metadata, indent=2) + "\n")
        output.rename(destination)
    config.write_text("\n".join(
        'run/main_scene="res://review/production/capture.tscn"'
        if line.startswith("run/main_scene=") else line for line in lines
    ) + "\n")
    presets.write_text(exported.replace(
        'include_filter=""', 'include_filter="review/production/production-layout.json"', 1,
    ))
    print("Staged First Bites and Portal Crossing together in", destination)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("project", type=Path)
    parser.add_argument("--fern-palette", choices=("original", "restrained"), default="original")
    args = parser.parse_args()
    stage(args.project, args.fern_palette)
