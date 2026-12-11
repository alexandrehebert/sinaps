"""Build v3's plant/contact and Portal Crossing transition for both scenes."""

import json
from pathlib import Path
from shutil import copyfile

from PIL import Image, ImageChops, ImageDraw


ROOT = Path(__file__).resolve().parent.parent
FIXTURE = ROOT.parent / "forest-pilot-v2" / "production"
RIVER = [
    (495, 0), (446, 235), (549, 412), (548, 571), (492, 714), (480, 953),
    (952, 953), (941, 745), (858, 514), (885, 261), (919, 0),
]


def identical(original, rebuilt, title):
    if original.tobytes() != rebuilt.tobytes():
        raise ValueError(f"{title} did not recompose pixel-for-pixel")


def plant(output):
    with Image.open(ROOT / "sage-fern-source.png") as source:
        rgba = source.convert("RGBA")
    rgba.putalpha(rgba.getchannel("A").point(lambda a: 255 if a >= 192 else 0))
    whole = rgba.crop(rgba.getchannel("A").getbbox())
    scale = 206 / whole.width
    whole = whole.resize((206, round(whole.height * scale)), Image.Resampling.NEAREST)
    alpha = whole.getchannel("A")
    pivot = (68, 121)
    if alpha.getpixel(pivot) != 255:
        raise ValueError("The reusable fern's pivot must land on its opaque stem")

    # The low right frond and its stem belong to the projecting portion.
    boundary = Image.new("L", whole.size)
    ImageDraw.Draw(boundary).polygon([(64, 124), (79, 112), (101, 109), (149, 98), (154, 141), (64, 141)], fill=255)
    back, tips = whole.copy(), whole.copy()
    back.putalpha(ImageChops.multiply(alpha, ImageChops.invert(boundary)))
    tips.putalpha(ImageChops.multiply(alpha, boundary))
    if not back.getchannel("A").getbbox() or not tips.getchannel("A").getbbox():
        raise ValueError("Both plant layers must contain visible leaves")
    clay = Image.new("RGBA", whole.size, "#9a635c")
    identical(Image.alpha_composite(clay, whole),
              Image.alpha_composite(Image.alpha_composite(clay, back), tips), "Fern")

    contact = Image.new("RGBA", whole.size)
    ImageDraw.Draw(contact).polygon([(55, 121), (63, 115), (79, 115), (96, 123), (90, 128), (61, 128)],
                                    fill=(63, 39, 55, 111))
    for name, image in {"back": back, "front": tips, "cover": whole, "contact": contact}.items():
        image.save(output / f"fern-{name}.png")
    return {"pivot": pivot, "size": list(whole.size)}


def river(registered, output):
    with Image.open(registered) as source:
        painted = source.convert("RGBA")
    mask = Image.new("L", painted.size)
    ImageDraw.Draw(mask).polygon(RIVER, fill=255)
    banks, clay = painted.copy(), painted.copy()
    banks.putalpha(mask)
    clay.putalpha(ImageChops.invert(mask))
    rebuilt = Image.alpha_composite(clay, banks)
    identical(painted, rebuilt, "River and clay")
    clay.save(output / "portal-crossing-soil.png")
    banks.crop(mask.getbbox()).save(output / "portal-crossing-riverbank.png")
    rebuilt.convert("RGB").save(output / "portal_crossing.png")
    return {"riverbank_bounds": list(mask.getbbox()), "recomposed_exact": True, "ownership_polygon": RIVER}


def stage(review):
    output = review / "production"
    output.mkdir()
    spec = json.loads((FIXTURE / "placements.json").read_text())
    if set(spec["shared_maps"]) != {"first_bites", "portal_crossing"} or set(spec["maps"]) != set(spec["shared_maps"]):
        raise ValueError("Both registered Forest consumers are required for the fern build")
    spec["fern"] = plant(output)
    for name, info in spec["maps"].items():
        info["origin"] = info["native_reference_origin"]
        registered = review / f"{name}_terrain.png"
        if name == "portal_crossing":
            info.update(river(registered, output))
            copyfile(output / "portal_crossing.png", registered)
            copyfile(registered, review / "portal_wide.png")
        else:
            copyfile(registered, output / "first_bites.png")
    for name in ("capture.tscn", "fern-depth.gdshader"):
        copyfile(FIXTURE / f"{name}.in", output / name)
    script = (FIXTURE / "capture.gd.in").read_text().replace("Vector2i(1440, 900)", "Vector2i(1320, 760)")
    script = script.replace("Vector2i(980, 1100)", "Vector2i(650, 900)")
    (output / "capture.gd").write_text(script)
    (output / "production-layout.json").write_text(json.dumps(spec, indent=2) + "\n")
