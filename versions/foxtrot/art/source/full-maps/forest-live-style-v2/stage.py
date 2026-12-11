"""Paint the native Forest surfaces and stage the complete isolated prototype."""

import argparse
import json
import math
from pathlib import Path
import random
from shutil import copyfile
from tempfile import TemporaryDirectory

from PIL import Image, ImageDraw, ImageFilter
import numpy as np


HERE = Path(__file__).resolve().parent
FOXTROT = HERE.parents[3]
SOURCE = HERE.parent / "forest-kit-v1"
TARGET = "review/forest_live_v2"
PITCH = 62
# Native, deliberately restrained ramps around the live brown soil and olive moss.
EARTH = ((65, 48, 37), (73, 53, 42), (83, 60, 46), (92, 67, 50),
         (103, 74, 55), (114, 83, 59), (124, 92, 66))
MOSS = ((64, 65, 39), (74, 73, 41), (84, 82, 43), (95, 92, 46),
        (105, 100, 48), (116, 111, 54))
SLATE = ("#473c32", "#6c5e48", "#7c6e53", "#545748")


def field(size, lattice, seed):
    rng = np.random.default_rng(seed)
    samples = rng.integers(0, 256, size=lattice[::-1], dtype=np.uint8)
    image = Image.fromarray(samples).resize(size, Image.Resampling.BICUBIC)
    return np.asarray(image, dtype=np.float32) / 255


def clusters(size, margin, placements, seed):
    matte = Image.new("L", size)
    painter = ImageDraw.Draw(matte)
    rng = random.Random(seed)
    for x, y, horizontal, vertical in placements:
        points = []
        for step in range(23):
            angle = step * math.tau / 23
            edge = rng.uniform(0.77, 1.12)
            points.append(((x + margin[0] + math.cos(angle) * horizontal * edge) / 2,
                           (y + margin[1] + math.sin(angle) * vertical * edge) / 2))
        painter.polygon(points, fill=255)
    return matte


def ravine_skirt(size, margin, project):
    source = project / "game/sluice/art/biomes/forest-kit-v1/vortex-riff-channel.png"
    with Image.open(source) as river:
        alpha = np.asarray(river.convert("RGBA").getchannel("A"))
    y = (np.arange(size[1]) * 2 - margin[1] + 255) % (2 * alpha.shape[0])
    y = np.where(y < alpha.shape[0], y, 2 * alpha.shape[0] - 1 - y)
    shape = Image.fromarray(alpha[y, ::2]).point(lambda value: 255 if value > 124 else 0)
    exterior = Image.new("L", size)
    exterior.paste(shape, ((833 + margin[0]) // 2, 0))
    bed = exterior.filter(ImageFilter.MaxFilter(19)).filter(ImageFilter.GaussianBlur(7))
    return np.asarray(bed, dtype=np.float32) / 255


def grounded_roots(size, layout, margin):
    contact = Image.new("L", size)
    maker = ImageDraw.Draw(contact)
    for item, px, py, *_ in layout["scenery"]:
        if item not in ("oak", "forked-oak"):
            continue
        x, y = (px + margin[0]) // 2, (py + margin[1]) // 2
        maker.polygon([(x - 37, y), (x - 15, y - 6), (x + 3, y - 8),
                       (x + 25, y - 4), (x + 36, y + 4), (x + 19, y + 9),
                       (x - 9, y + 6), (x - 18, y + 9)], fill=68)
    return np.asarray(contact.filter(ImageFilter.GaussianBlur(3)), dtype=np.float32) / 255


def paint(name, model, layout, output, project, seed):
    # This is the author's drawing grid, with one addressable block per 2 native pixels.
    # All existing sprite and landmark artwork is kept at its original pitch.
    board = layout["board"]
    margin = [((value + 174 + 1) // 2) * 2 for value in layout["margin"]]
    native = tuple(cells * PITCH + 2 * pad for cells, pad in zip(board, margin))
    assert all(dimension % 2 == 0 for dimension in native)
    size = tuple(dimension // 2 for dimension in native)
    fine = field(size, (size[0] // 7, size[1] // 5), seed)
    rough = field(size, (size[0] // 23, size[1] // 17), seed + 23)
    broad = field(size, (size[0] // 110, size[1] // 100), seed + 94)
    light = np.zeros(size[::-1], dtype=np.float32)
    yy, xx = np.ogrid[:size[1], :size[0]]
    for x, y, horizontal, vertical in model["light"]:
        ellipse = ((xx * 2 - margin[0] - x) / horizontal) ** 2 + ((yy * 2 - margin[1] - y) / vertical) ** 2
        light = np.maximum(light, np.maximum(0.0, 1 - ellipse) ** 1.6)
    base = 2.9 + (fine - 0.5) * 0.54 + (rough - 0.5) * 0.52 + (broad - 0.5) * 1.72 + light * 0.72
    level = np.clip(np.rint(base), 0, len(EARTH) - 1).astype(np.uint8)
    mat = clusters(size, margin, model["moss"], seed)
    softened = np.asarray(mat.filter(ImageFilter.GaussianBlur(3)), dtype=np.float32) / 255
    moss = softened + (rough - 0.5) * 0.73 + (fine - 0.5) * 0.17
    moss_index = np.clip(np.rint((moss - 0.48) * 2.35 + broad * 1.9), 0, len(MOSS) - 1).astype(np.uint8)
    paint_rgb = np.where((moss > 0.50)[:, :, None], np.asarray(MOSS, dtype=np.uint8)[moss_index],
                         np.asarray(EARTH, dtype=np.uint8)[level])
    if name == "vortex-riff":
        damp = ravine_skirt(size, margin, project) * (0.65 + rough * 0.35)
        damp = (np.rint(damp * 4.0) / 4.0 * 0.62)[:, :, None]
        paint_rgb = np.rint(paint_rgb * (1 - damp) + np.array([58, 57, 47]) * damp)
    contact = grounded_roots(size, layout, margin)
    paint_rgb = np.rint(paint_rgb * (1 - contact[:, :, None])).astype(np.uint8)
    image = Image.fromarray(paint_rgb)
    draw = ImageDraw.Draw(image)
    for px, py, rx, ry in model["slate"]:
        x, y, w, h = (px + margin[0]) // 2, (py + margin[1]) // 2, rx // 2, ry // 2
        draw.polygon([(x-w, y), (x-w//2, y-h), (x+w//3, y-h), (x+w, y-h//4),
                      (x+w//2, y+h), (x-w//2, y+h//2)], fill=SLATE[0])
        draw.polygon([(x-w+1, y-1), (x-w//2, y-h), (x+w//3, y-h), (x+w-2, y-h//4),
                      (x+w//3, y+h//3), (x-w//3, y+h//3)], fill=SLATE[1])
        draw.polygon([(x-w+2, y-1), (x-w//2, y-h), (x+w//3, y-h), (x+w//2, y-h//2),
                      (x-w//3, y-h//2)], fill=SLATE[2])
        draw.line([(x+w//5, y-h//2), (x+w//3, y-1), (x+w//2, y)], fill=SLATE[3])
    array = np.asarray(image)
    native_texels = np.repeat(np.repeat(array, 2, axis=0), 2, axis=1)
    for dx, dy in ((1, 0), (0, 1), (1, 1)):
        assert np.array_equal(native_texels[::2, ::2], native_texels[dy::2, dx::2])
    Image.fromarray(native_texels).save(output / f"{name}.png")
    return margin


def stage(project, capture):
    project = project.resolve()
    if project == FOXTROT or FOXTROT in project.parents:
        raise ValueError("Use a separate disposable Foxtrot project.")
    designs = json.loads((HERE / "layouts.json").read_text())
    if set(designs) != {"first-bites", "the-key", "portal-crossing", "vortex-riff", "threefold-gate"}:
        raise ValueError("All five campaign maps must be registered.")
    layouts = {name: json.loads((SOURCE / f"{name}.json").read_text()) for name in designs}
    for model in designs.values():
        if not (project / f"game/sluice/play/{model['scene']}.tscn").is_file():
            raise FileNotFoundError(model["scene"])
    shader = project / "game/sluice/play/sluice_floor.gdshader"
    shader_source = shader.read_text()
    declaration = "uniform bool use_repeatable_floor = false;"
    sample = "vec4 tile = texture(TEXTURE, fract(board_tiles * 62.0 * TEXTURE_PIXEL_SIZE));"
    if shader_source.count(declaration) != 1 or shader_source.count(sample) != 1:
        raise ValueError("The current floor shader no longer matches the review binding.")
    shader_source = shader_source.replace(declaration, declaration + """
uniform bool pilot_floor_enabled = false;
uniform vec2 pilot_floor_origin = vec2(0.0);""").replace(sample, sample + """
		if (pilot_floor_enabled) {
			vec2 board_pixel = board_uv * board_cells * 62.0;
			vec2 image_pixel = board_pixel - pilot_floor_origin;
			tile = texture(TEXTURE, clamp(image_pixel * TEXTURE_PIXEL_SIZE,
				TEXTURE_PIXEL_SIZE * 0.5, 1.0 - TEXTURE_PIXEL_SIZE * 0.5));
		}""")
    destination = project / TARGET
    destination.parent.mkdir(parents=True, exist_ok=True)
    if destination.exists():
        raise FileExistsError(destination)
    with TemporaryDirectory(dir=destination.parent) as temporary:
        output = Path(temporary) / "complete"
        output.mkdir()
        rows = []
        for seed, (name, model) in enumerate(designs.items(), 270):
            level = layouts[name]
            scene = "res://game/sluice/play/" + model["scene"] + ".tscn"
            texture = ""
            if "moss" in model:
                x, y = paint(name, model, level, output, project, seed)
                texture = f', "texture_path": "res://{TARGET}/{name}.png", "origin": Vector2({-x}, {-y})'
            mx, my = level["margin"]
            vw, vh = (d * PITCH + 2 * margin for d, margin in zip(level["board"], level["margin"]))
            rows.append(f'\t"{scene}": {{"name": "{name}", "view": Vector2i({vw}, {vh}), '
                        f'"board_origin": Vector2({mx}, {my}){texture}}},')
        (output / "catalog.gd").write_text("extends RefCounted\nconst MAPS := {\n" + "\n".join(rows) + "\n}\n")
        for filename in ("material.gd", "player.gd", "capture.gd", "capture.tscn"):
            copyfile(HERE / f"{filename}.in", output / filename)
        output.rename(destination)
    shader.write_text(shader_source)
    config = project / "project.godot"
    settings = config.read_text()
    if capture:
        settings = "\n".join(
            f'{line.split("=", 1)[0]}="res://{TARGET}/capture.tscn"'
            if line.startswith("run/main_scene") else line for line in settings.splitlines()
        ) + "\n"
    else:
        entry = f'ForestLiveV2="*res://{TARGET}/player.gd"'
        if "[autoload]" in settings:
            settings = settings.replace("[autoload]", "[autoload]\n\n" + entry, 1)
        else:
            settings += "\n[autoload]\n\n" + entry + "\n"
    config.write_text(settings)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("project", type=Path)
    parser.add_argument("--capture", action="store_true")
    args = parser.parse_args()
    stage(args.project, args.capture)
