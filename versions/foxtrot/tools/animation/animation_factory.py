#!/usr/bin/env python3
"""Build Foxtrot's turn guides, registered artwork, and native review evidence."""

import argparse
import json
import math
import os
from pathlib import Path
import shutil
import subprocess
import tempfile

from PIL import Image, ImageChops, ImageDraw, ImageFont

from animation_route import plan_route


PROJECT = Path(__file__).resolve().parents[2]
LAUNCH = PROJECT / "tools/Launch-foxtrot.command"
CAPTURE = "res://tools/animation/capture_animation_factory.gd"
NEAREST = Image.Resampling.NEAREST
INK = "#302621"
PALETTE = {"travel": "#8ceafa", "gaze": "#ffe180", "socket": "#fff5d9"}
LANDMARK_COLORS = {
    "nose": "#ff656d", "crown": "#faaff4", "eye_near": "#8ceafa",
    "eye_far": "#72a9ff", "jaw": "#d4f1c7", "triangle": "#ffe180", "knot": "#ff9a58",
}
FONT = ImageFont.load_default(size=13)
FPS = 60
POSES = 12


def require(condition, message):
    if not condition:
        raise ValueError(message)


def read_json(path):
    return json.loads(path.read_text())


def write_json(path, data):
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(data, indent=2) + "\n")


def source_path(path):
    result = (PROJECT / path).resolve()
    require(result.is_relative_to(PROJECT), f"Asset lies outside Foxtrot: {path}")
    return result


def open_image(path):
    with Image.open(path) as image:
        return image.convert("RGBA")


def crop_image(image, crop, description):
    x, y, width, height = crop
    require(x >= 0 and y >= 0 and width > 0 and height > 0
            and x + width <= image.width and y + height <= image.height,
            f"Crop goes outside {description}: {x, y, width, height}")
    return image.crop((x, y, x + width, y + height))


def extract(spec):
    image = open_image(source_path(spec["image"]))
    return crop_image(image, spec.get("crop", [0, 0, *image.size]), spec["image"])


def point(value):
    return tuple(map(round, value))


def corner_file(corner, pose):
    return f"corner-{corner:02d}-pose-{pose:02d}"


def load_manifest(path):
    manifest = read_json(path)
    require(manifest["schema_version"] in (1, 2), "Unsupported turn manifest schema")
    for turn in manifest.get("turns", []):
        poses = turn["poses"]
        omitted = turn.get("omit_poses", [])
        require(not omitted or (turn.get("playback") == "held"
                                and len(set(omitted)) == len(omitted)
                                and all(type(index) is int and 1 < index < POSES for index in omitted)),
                f"{turn['id']} can omit only distinct interior poses in held playback")
        require([p["pose"] for p in poses] == list(range(1, POSES + 1)),
                f"{turn['id']} requires 12 ordered artwork poses")
        sweep = poses[-1]["gaze_degrees"] - poses[0]["gaze_degrees"]
        require(abs(sweep) == 90, f"{turn['id']} must span 90 signed degrees")
        require(all(abs(p["gaze_degrees"] - poses[0]["gaze_degrees"] - sweep * i / 11) < 0.0001
                    for i, p in enumerate(poses)), f"{turn['id']} keys must span equal angular intervals")
    return manifest


def full_snake_panels(manifest):
    """Resolve the original whole-character panel for each v2 pose."""
    if manifest["schema_version"] == 1:
        return {}
    sources = manifest.get("full_snake_sources")
    require(isinstance(sources, dict) and sources, "Register v2 artwork from full_snake_sources")
    images = {}
    for name, source in sources.items():
        require(isinstance(source, dict)
                and all(isinstance(source.get(field), str) and source[field].strip()
                        for field in ("image", "prompt")),
                f"Full-snake source {name} requires an image and exact prompt")
        prompt = source_path(source["prompt"])
        require(prompt.is_file() and prompt.stat().st_size > 0, f"Missing full-snake prompt {source['prompt']}")
        images[name] = open_image(source_path(source["image"]))

    panels = {}
    for corner, turn in enumerate(manifest["turns"], start=1):
        for pose in turn["poses"]:
            panel = pose.get("full_snake")
            description = f"{turn['id']} pose {pose['pose']}"
            require(isinstance(panel, dict) and isinstance(panel.get("source"), str)
                    and panel["source"] in images, f"{description} requires a known full-snake source")
            crop = panel.get("crop")
            require(isinstance(crop, list) and len(crop) == 4 and all(type(value) is int for value in crop),
                    f"{description} requires a whole-pixel full-snake crop")
            source = sources[panel["source"]]
            image = crop_image(images[panel["source"]], crop, f"{description} ({source['image']})")
            provenance = {"source": panel["source"], "crop": crop,
                          "image": source["image"], "prompt": source["prompt"]}
            panels[(corner, pose["pose"])] = (image, provenance)
    return panels


def run_godot(mode, manifest, output):
    width, height = read_json(manifest)["native"]["viewport"]
    flags = ["--headless"] if mode == "plan" else ["--resolution", f"{width}x{height}", "--max-fps", "120"]
    subprocess.run([str(LAUNCH), *flags, "--script", CAPTURE, "--", mode,
                    str(manifest), str(output)], check=True)


def grid(draw, size, origin, pitch):
    ox, oy = point([coord - pitch / 2 for coord in origin])
    for x in range(ox % pitch, size[0], pitch):
        draw.line((x, 0, x, size[1]), fill="#63483b")
    for y in range(oy % pitch, size[1], pitch):
        draw.line((0, y, size[0], y), fill="#63483b")


def arrow(draw, origin, color, degrees, length):
    angle = math.radians(degrees)
    dx, dy = math.cos(angle), math.sin(angle)
    x, y = origin
    tip = (x + dx * length, y + dy * length)
    base = (tip[0] - 9 * dx, tip[1] - 9 * dy)
    draw.line([origin, base], fill=INK, width=4)
    draw.line([origin, base], fill=color, width=2)
    draw.polygon([tip, (base[0] - 4 * dy, base[1] + 4 * dx),
                  (base[0] + 4 * dy, base[1] - 4 * dx)], fill=color)


def guide(draw, key, offset=(0, 0), path=True):
    def xy(p):
        return p[0] + offset[0], p[1] + offset[1]

    if path:
        draw.line([xy(p) for p in key["body_path"]], fill="#bb9e85", width=3)
        for cell in key["cells"]:
            x, y = xy(cell)
            draw.rectangle((x - 5, y - 5, x + 5, y + 5), outline="#bb9e85")
    x, y = xy(key["socket"])
    arrow(draw, (x, y), PALETTE["gaze"], key["gaze_degrees"], 76)
    arrow(draw, (x, y), PALETTE["travel"], key["travel_degrees"], 48)
    draw.ellipse((x - 4, y - 4, x + 4, y + 4), fill=INK)
    draw.ellipse((x - 2, y - 2, x + 2, y + 2), fill=PALETTE["socket"])


def caption(image, label):
    draw = ImageDraw.Draw(image)
    draw.rectangle((0, 0, image.width, 23), fill=INK)
    draw.text((7, 4), label, font=FONT, fill="#fff5d9")


def sheet(cards, columns, path):
    require(cards, f"No cards for {path.name}")
    width, height = cards[0].size
    gap = 4
    rows = math.ceil(len(cards) / columns)
    result = Image.new("RGB", (columns * (width + gap) - gap, rows * (height + gap) - gap), INK)
    for index, card in enumerate(cards):
        require(card.size == (width, height), "Review card sizes differ")
        result.paste(card, ((index % columns) * (width + gap), (index // columns) * (height + gap)))
    path.parent.mkdir(parents=True, exist_ok=True)
    result.save(path)


def by_corner(plan):
    groups = {}
    for key in plan["poses"]:
        groups.setdefault(int(key["corner"]), []).append(key)
    return groups


def create_plan(manifest, manifest_path, output):
    if "route" in manifest:
        layout = manifest["layout"]
        plan = plan_route(manifest["route"], layout["tile_pitch"], layout["body_length"])
        plan["panel_size"] = layout["panel_size"]
        start = plan["poses"][0]["station"]
        speed = float(layout.get("travel_px_per_second", 64))
        require(math.isfinite(speed) and speed > 0, "Travel speed must be positive")
        for key in plan["poses"]:
            key["seconds"] = (key["station"] - start) / speed
        plan["seconds"] = plan["poses"][-1]["seconds"]
        plan["panel_origin"] = layout.get("panel_origin", [16, 38])
        plan["viewport"] = manifest.get("native", {}).get("viewport", [528, 568])
        write_json(output / "plan.json", plan)
    else:
        require("native" in manifest, "A route or native scene is required")
        run_godot("plan", manifest_path, output)
        plan = read_json(output / "plan.json")
    for corner, keys in by_corner(plan).items():
        cards = []
        for key in keys:
            card = Image.new("RGB", point(plan["panel_size"]), "#4f382a")
            grid(ImageDraw.Draw(card), card.size, plan["grid_origin"], int(plan["tile_pitch"]))
            draw = ImageDraw.Draw(card)
            draw.line([point(p) for p in plan["rail_path"]], fill="#795f50", width=1)
            guide(draw, key)
            caption(card, f"{manifest['id']}  |  {key['turn']}  {int(key['pose']):02d}    "
                          f"T {key['travel_degrees']:.1f}°   G {key['gaze_degrees']:.1f}°")
            cards.append(card)
        sheet(cards, 4, output / f"corner-{corner:02d}-guides.png")


def registered(spec, socket, size):
    image = extract(spec)
    if "alpha_mask" in spec:
        with Image.open(source_path(spec["alpha_mask"])) as mask:
            require(mask.size == image.size, "Alpha mask must match the source crop")
            image.putalpha(mask.convert("L"))
    if "alpha_cutoff" in spec:
        cutoff = int(spec["alpha_cutoff"])
        require(1 <= cutoff <= 255, "Alpha cutoff must be between 1 and 255")
        image.putalpha(image.getchannel("A").point(lambda alpha: 255 if alpha >= cutoff else 0))
    scale = float(spec.get("scale", 1))
    require(math.isfinite(scale) and scale > 0, "Scale must be a positive uniform scalar")
    bounds = image.getchannel("A").getbbox()
    require(bounds, f"No visible paint in {spec['image']}")
    offset = point([socket[axis] - spec["socket"][axis] * scale for axis in range(2)])
    require(all(abs(offset[axis] + spec["socket"][axis] * scale - socket[axis]) <= 0.50001
                for axis in range(2)), "Registration moves the painted socket off the target")
    require(all(-0.5 <= bounds[i] * scale + offset[i]
                and bounds[i + 2] * scale + offset[i] <= size[i] + 0.5
                for i in range(2)), "Registration would clip visible paint")
    if scale != 1:
        # Inverse-map from a single scalar rather than stretching two rounded dimensions.
        image = image.transform(tuple(size), Image.Transform.AFFINE,
                                (1 / scale, 0, -offset[0] / scale, 0, 1 / scale, -offset[1] / scale),
                                resample=NEAREST)
        require(image.getchannel("A").getbbox(), "Scaling removed all visible paint")
        return image, (scale, offset)
    result = Image.new("RGBA", tuple(size))
    result.paste(image, offset)
    return result, (scale, offset)


def placed_points(points, transform):
    scale, (x, y) = transform
    return {name: [value[0] * scale + x, value[1] * scale + y] if value is not None else None
            for name, value in points.items()}


def bake_landmarks(path, rows):
    lines = ['[gd_resource type="Resource" script_class="SluiceYawLandmarks" load_steps=2 format=3]',
             '', '[ext_resource type="Script" path="res://archive/turn_studies/sluice_yaw_landmarks.gd" id="1"]',
             '', '[resource]', 'script = ExtResource("1")', 'poses = Array[PackedVector2Array]([']
    for row in rows:
        coords = ", ".join(f"{coord:.7f}" for pair in row for coord in pair)
        lines.append(f"PackedVector2Array({coords}),")
    path.write_text("\n".join(lines + ["])",""]))


def limit_outer_ink(cel, maximum_luma):
    """Darken the existing one-pixel inside edge while preserving alpha and hue."""
    require(type(maximum_luma) is int and 0 < maximum_luma < 256,
            "Interior edge luminance cap must be an integer between 1 and 255")
    pixels = cel.load()
    changed = 0
    for y in range(cel.height):
        for x in range(cel.width):
            red, green, blue, alpha = pixels[x, y]
            if alpha < 128:
                continue
            if all(0 <= nx < cel.width and 0 <= ny < cel.height and pixels[nx, ny][3] >= 128
                   for nx, ny in ((x - 1, y), (x + 1, y), (x, y - 1), (x, y + 1))):
                continue
            luma = (299 * red + 587 * green + 114 * blue) / 1000
            if luma > maximum_luma:
                pixels[x, y] = (int(red * maximum_luma / luma), int(green * maximum_luma / luma),
                                int(blue * maximum_luma / luma), alpha)
                changed += 1
    return changed


def add_outer_ink(cel, rgb):
    """Add one native pixel of ink around the existing opaque silhouette."""
    require(len(rgb) == 3 and all(type(c) is int and 0 <= c <= 255 for c in rgb),
            "Outer ink requires three integer RGB channels")
    alpha = cel.getchannel("A")
    left, top, right, bottom = alpha.getbbox()
    require(left > 0 and top > 0 and right < cel.width and bottom < cel.height,
            "Outer ink needs a transparent pixel of padding on each side")
    mask = alpha.load()
    pixels = cel.load()
    count = 0
    for y in range(top - 1, bottom + 1):
        for x in range(left - 1, right + 1):
            if mask[x, y] or not any(
                mask[nx, ny] >= 128 for nx, ny in (
                    (x - 1, y), (x + 1, y), (x, y - 1), (x, y + 1))
                if 0 <= nx < cel.width and 0 <= ny < cel.height
            ):
                continue
            pixels[x, y] = (*rgb, 255)
            count += 1
    return count


def clean_crown_rim(cel):
    """Replace the baked dark crown band with adjacent skin before Godot inks it."""
    pixels = cel.load()
    top = cel.getbbox()[1]
    # Stay above the eyes and cloth. Only use a donor from the same column
    # where the dark edge meets lit green skin.
    crown_end = min(cel.height, top + 21)
    repainted = 0
    for x in range(cel.width):
        edge = next((y for y in range(top, crown_end - 5) if pixels[x, y][3] >= 128), None)
        if edge is None:
            continue
        band = []
        for y in range(edge, min(crown_end, edge + 6)):
            red, green, blue, alpha = pixels[x, y]
            if alpha < 128:
                break
            luma = (299 * red + 587 * green + 114 * blue) / 1000
            if luma < 55:
                band.append(y)
                continue
            if green > red and green > blue * 1.4:
                for pixel_y in band:
                    pixels[x, pixel_y] = (red, green, blue, pixels[x, pixel_y][3])
                repainted += len(band)
            break
    return repainted


def register(manifest, output):
    size = manifest["canvas"]
    source_panels = full_snake_panels(manifest)
    if source_panels:
        (output / "full-snake").mkdir(parents=True, exist_ok=True)
    (output / "originals").mkdir(parents=True, exist_ok=True)
    (output / "sprites").mkdir(parents=True, exist_ok=True)
    (output / "registered").mkdir(parents=True, exist_ok=True)
    report = []
    for corner, turn in enumerate(manifest["turns"], start=1):
        socket = turn["socket"]
        require(socket == list(point(socket)), f"{turn['id']} requires a whole-pixel target socket")
        atlas = Image.new("RGBA", (size[0] * POSES, size[1]))
        warp = []
        for pose in turn["poses"]:
            index = pose["pose"]
            name = corner_file(corner, index) + ".png"
            original = pose["original"]
            if "crop" in original:
                extract(original).save(output / "originals" / name)
            else:
                shutil.copyfile(source_path(original["image"]), output / "originals" / name)
            prompt = original.get("prompt")
            if prompt:
                require(source_path(prompt).is_file(), f"Missing source prompt {prompt}")
            cel, transform = registered(pose["raster"], socket, size)
            if "underlay" in pose:
                underlay, _ = registered(pose["underlay"], socket, size)
                cel = Image.alpha_composite(underlay, cel)
            edge_cap = turn.get("interior_edge_luma_cap")
            inked = limit_outer_ink(cel, edge_cap) if edge_cap is not None and 1 < index < POSES else 0
            clean_crown = turn.get("clean_crown_rim", False)
            crown_pixels = clean_crown_rim(cel) if clean_crown else 0
            outer_rgb = turn.get("outer_ink_rgb")
            border = add_outer_ink(cel, outer_rgb) if outer_rgb is not None else 0
            atlas.paste(cel, ((index - 1) * size[0], 0))
            cel.save(output / "sprites" / name)
            landmarks = placed_points(pose["landmarks"], transform)
            warp.append(list(placed_points(dict(enumerate(pose["warp_points"])), transform).values()))
            report.append({"corner": corner, "turn": turn["id"], "pose": index,
                           "artwork_id": pose["artwork_id"], "socket": socket,
                           "landmarks": landmarks, "visibility": pose["visibility"],
                           "warp_points": warp[-1], "nose_note": pose.get("nose_note"),
                           "nose_observation": pose.get("nose_observation"), "uniform_scale": transform[0],
                           "translation": transform[1], "gaze_degrees": pose["gaze_degrees"],
                           "original": original, "cloth": pose.get("cloth", manifest["cloth"]),
                           "registered_source": pose["raster"]})
            if edge_cap is not None:
                report[-1]["outer_edge_inked_pixels"] = inked
            if outer_rgb is not None:
                report[-1]["new_outline_pixels"] = border
            if clean_crown:
                report[-1]["crown_rim_repainted_pixels"] = crown_pixels
            if source_panels:
                panel, provenance = source_panels[(corner, index)]
                panel.save(output / "full-snake" / name)
                report[-1]["full_snake"] = provenance
        prefix = output / "registered" / f"corner-{corner:02d}"
        atlas.save(prefix.with_suffix(".png"))
        bake_landmarks(prefix.with_suffix(".tres"), warp)
    write_json(output / "registration.json", report)


def ffmpeg():
    path = os.environ.get("FFMPEG") or shutil.which("ffmpeg")
    if path:
        return path
    try:
        from imageio_ffmpeg import get_ffmpeg_exe
    except ImportError as exc:
        raise ValueError("Install FFmpeg or the imageio-ffmpeg Python package") from exc
    return get_ffmpeg_exe()


def movie(frames, output, fps, source_count, hold=1):
    files = sorted(frames.glob("*.png"))
    require(source_count > 0 and [f.name for f in files] == [f"{n:06d}.png" for n in range(source_count)],
            f"Expected {source_count} contiguous frames in {frames}. Use a fresh output directory.")
    # Input is a contiguous, numbered render sequence. fps repeats existing
    # frames for slow motion and never interpolates image content.
    pattern = str(frames / "%06d.png")
    command = [ffmpeg(), "-hide_banner", "-loglevel", "error", "-y",
               "-framerate", f"{fps}/{hold}", "-i", pattern, "-vf", f"fps={fps}",
               "-c:v", "libx264", "-crf", "12", "-pix_fmt", "yuv420p",
               "-movflags", "+faststart", str(output)]
    subprocess.run(command, check=True)
    decoded = subprocess.run([ffmpeg(), "-v", "error", "-progress", "pipe:1", "-i", str(output),
                              "-map", "0:v:0", "-f", "null", "-"], check=True,
                             capture_output=True, text=True)
    frame_count = int([line.split("=")[-1].strip() for line in decoded.stdout.splitlines()
                       if line.startswith("frame=")][-1])
    require(frame_count == len(files) * hold, f"Unexpected encoded frame count in {output.name}")
    with Image.open(files[0]) as first:
        size = first.size
    return {"file": output.name, "source_frames": len(files), "encoded_frames": frame_count,
            "frame_hold": hold, "fps": fps, "viewport": size, "interpolation": "none"}


def sprite_card(cel, registration, key, plan, guided=False, landmarks=False):
    size = (240, 208)
    socket = (120, 129)
    snap = [socket[i] - registration["socket"][i] for i in range(2)]
    frame = Image.new("RGBA", size, "#4f382a")
    grid(ImageDraw.Draw(frame), size, socket, int(plan["tile_pitch"]))
    frame.alpha_composite(cel, tuple(snap))
    if landmarks:
        frame = frame.resize((size[0] * 2, size[1] * 2), NEAREST)
        draw = ImageDraw.Draw(frame)
        for name, xy in registration["landmarks"].items():
            if xy is None:
                continue
            x, y = point([(xy[i] + snap[i]) * 2 for i in range(2)])
            color = LANDMARK_COLORS[name]
            draw.ellipse((x - 3, y - 3, x + 3, y + 3), outline=color, width=2)
            draw.text((x + 5, y - 7), name.replace("_", " "), font=FONT, fill=color,
                      stroke_width=1, stroke_fill=INK)
        x, y = [v * 2 for v in socket]
        draw.line((x - 6, y, x + 6, y), fill=PALETTE["socket"], width=2)
        draw.line((x, y - 6, x, y + 6), fill=PALETTE["socket"], width=2)
    if guided:
        guide(ImageDraw.Draw(frame), key, [socket[i] - key["socket"][i] for i in range(2)], path=False)
    return frame.convert("RGB")


def review(manifest, output, previous):
    plan = read_json(output / "plan.json")
    registrations = read_json(output / "registration.json")
    keys = {(int(key["corner"]), int(key["pose"])): key for key in plan["poses"]}
    videos = []
    with tempfile.TemporaryDirectory(prefix="foxtrot-before-") as temporary:
        before = Path(temporary)
        if previous:
            register(previous, before)
        old = {(p["corner"], p["pose"]): p for p in read_json(before / "registration.json")} if previous else {}
        for corner, turn in enumerate(manifest["turns"], start=1):
            cards = {"clean": [], "guided": [], "landmarks": [], "originals": [], "before-after": []}
            frames = output / "flipbook" / f"corner-{corner:02d}"
            frames.mkdir(parents=True, exist_ok=True)
            for registration in registrations[(corner - 1) * POSES:corner * POSES]:
                index = registration["pose"]
                key = keys[corner, index]
                name = corner_file(corner, index) + ".png"
                cel = open_image(output / "sprites" / name)
                for kind in ("clean", "guided", "landmarks"):
                    card = sprite_card(cel, registration, key, plan, kind == "guided", kind == "landmarks")
                    caption(card, f"{turn['id']}  {index:02d}  {key['gaze_degrees']:.1f}°  |  {kind}")
                    cards[kind].append(card)
                cards["clean"][-1].save(frames / f"{index - 1:06d}.png")
                crop = open_image(output / "originals" / name)
                crop.thumbnail((236, 174), NEAREST)
                raw = Image.new("RGBA", (240, 208), "#4f382a")
                raw.alpha_composite(crop, ((240 - crop.width) // 2, 24 + (174 - crop.height) // 2))
                caption(raw, f"Original crop  |  {turn['id']}  {index:02d}")
                cards["originals"].append(raw.convert("RGB"))
                if (corner, index) in old:
                    previous_cel = open_image(before / "sprites" / name)
                    prior = sprite_card(previous_cel, old[(corner, index)], key, plan)
                    caption(prior, f"{previous['id']}  |  {index:02d}")
                    current = cards["clean"][-1].copy()
                    caption(current, f"{manifest['id']}  |  {index:02d}")
                    pair = Image.new("RGB", (480, 208), INK)
                    pair.paste(prior)
                    pair.paste(current, (240, 0))
                    cards["before-after"].append(pair)
            for kind, images in cards.items():
                if images:
                    sheet(images, 3 if kind == "landmarks" else 4, output / f"corner-{corner:02d}-{kind}.png")
            videos.append(movie(frames, output / f"corner-{corner:02d}-flipbook.mp4", 4, POSES))
            if cards["before-after"]:
                comparison = Path(temporary) / f"comparison-{corner}"
                comparison.mkdir()
                for index, pair in enumerate(cards["before-after"]):
                    pair.save(comparison / f"{index:06d}.png")
                videos.append(movie(comparison, output / f"corner-{corner:02d}-before-after.mp4", 4, POSES))
    write_json(output / "flipbook-video-index.json", videos)


def native_directories(output):
    for directory in ("native", "runtime", "frames/clean", "frames/guided"):
        (output / directory).mkdir(parents=True, exist_ok=True)


def native_comparisons(manifest, output):
    plan = read_json(output / "plan.json")
    native = read_json(output / "native-index.json")
    origin = plan["panel_origin"]
    registration = read_json(output / "registration.json")
    evidence = {(int(key["corner"]), int(key["pose"])): key for key in native["poses"]}
    for corner, keys in by_corner(plan).items():
        pairs = []
        details = []
        for key in keys:
            index = int(key["pose"])
            name = corner_file(corner, index)
            source = open_image(output / "sprites" / (name + ".png"))
            actual = open_image(output / "native" / (name + ".png"))
            artwork = open_image(output / "native" / (name + "-body.png"))
            socket = [key["socket"][i] + origin[i] for i in range(2)]
            anchor = registration[(corner - 1) * POSES + index - 1]["socket"]
            artwork.alpha_composite(source, point([socket[i] - anchor[i] for i in range(2)]))
            x, y = point(socket)
            box = (max(0, min(actual.width - 244, x - 122)),
                   max(0, min(actual.height - 200, y - 104)))
            crop = (*box, box[0] + 244, box[1] + 200)
            observed = evidence[corner, index]
            pair = Image.new("RGB", (488, 200), INK)
            omitted = index in native["heads"][corner - 1].get("omitted_poses", [])
            label = "Omitted art" if omitted else "Artwork"
            suffixes = [f"{label} {index:02d}   G {key['gaze_degrees']:.1f}°",
                        f"Godot {index:02d}   G {observed['godot_gaze_degrees']:.1f}°   "
                        f"cel {int(observed['sprite_index'])}"]
            for panel, frame in enumerate([artwork, actual]):
                card = frame.crop(crop)
                guide(ImageDraw.Draw(card), key, [origin[i] - box[i] for i in range(2)], path=False)
                caption(card, suffixes[panel])
                pair.paste(card, (panel * 244, 0))
            pair.save(output / "native" / (name + "-pair.png"))
            pairs.append(pair)
            closeup = actual.crop((x - 88, y - 72, x + 88, y + 48)).resize((352, 240), NEAREST)
            caption(closeup, f"{key['turn']}  {index:02d}   {key['seconds']:.3f}s   |  native 2×")
            details.append(closeup)
        sheet(pairs, 2, output / f"corner-{corner:02d}-godot-pairs.png")
        sheet(details, 3, output / f"corner-{corner:02d}-neck-corner.png")

        head = native["heads"][corner - 1]
        atlas = open_image(output / "runtime" / f"corner-{corner:02d}-atlas.png")
        size = manifest["canvas"]
        samples = []
        steps = int(head["steps"])
        held = head.get("playback") == "held"
        for frame in range(0, int(head["frames"]), 1 if held else steps):
            offsets = [0] if held or frame == int(head["frames"]) - 1 else [0, steps // 2]
            for offset in offsets:
                cel = runtime_cel(atlas, head, size, frame + offset)
                card = Image.new("RGBA", tuple(size), "#4f382a")
                card.alpha_composite(cel)
                pose = frame // steps + 1
                label = "Omitted" if pose in head.get("omitted_poses", []) else ("In-between" if offset else "Key")
                caption(card, f"{label} {pose:02d}   #{frame + offset}")
                samples.append(card.convert("RGB"))
        suffix = "held-cels" if held else "in-betweens"
        sheet(samples, 6, output / f"corner-{corner:02d}-{suffix}.png")


def capture(manifest, manifest_path, output, read_only):
    require("native" in manifest, "Native capture requires a scene binding")
    native_directories(output)
    if not read_only:
        run_godot("capture", manifest_path, output)
    native_comparisons(manifest, output)
    source_count = len(read_json(output / "native-index.json")["frames"])
    videos = []
    for style in ("clean", "guided"):
        frames = output / "frames" / style
        videos.append(movie(frames, output / f"native-{style}-60fps.mp4", FPS, source_count))
        videos.append(movie(frames, output / f"native-{style}-quarter-speed.mp4", FPS, source_count, hold=4))
    write_json(output / "native-video-index.json", videos)


def compare_motion(previous, current, focus):
    before = read_json(previous / "native-index.json")
    after = read_json(current / "native-index.json")
    count = len(after["frames"])
    require(before["fps"] == after["fps"] == FPS and len(before["frames"]) == count,
            "Compare captures with the same 60 Hz timeline")
    require(all(abs(a["seconds"] - b["seconds"]) < 0.00001
                for a, b in zip(before["frames"], after["frames"])),
            "Capture times differ")
    require(all(0 <= frame < count for frame in focus), "Focus frames lie outside the capture")
    reviews = []
    origins = [read_json(directory / "plan.json")["panel_origin"] for directory in (previous, current)]
    max_motion_delta = max((math.dist(a["actual_socket"], b["actual_socket"])
                            for a, b in zip(before["frames"], after["frames"])), default=0.0)
    with tempfile.TemporaryDirectory(prefix="foxtrot-motion-") as temporary:
        path = Path(temporary)
        for index, (old, new) in enumerate(zip(before["frames"], after["frames"])):
            name = f"{index:06d}.png"
            frames = [open_image(path / "frames/clean" / name) for path in (previous, current)]
            width, height = frames[0].size
            require(frames[1].size == frames[0].size, "Capture viewport sizes differ")
            pair = Image.new("RGB", (width * 2, height + 24), INK)
            for column, (frame, row, label) in enumerate(zip(frames, [old, new], ["Before", "After"])):
                pair.paste(frame, (column * width, 24))
                head = (before, after)[column]["heads"][int(row["sprite_corner"]) - 1]
                ImageDraw.Draw(pair).text((column * width + 8, 4),
                    f"{label}  |  {head.get('playback', 'morphed')}  |  "
                    f"{row['seconds']:.3f}s  |  cel {int(row['sprite_index'])}", font=FONT, fill="#fff5d9")
            pair.save(path / name)
            if index in focus:
                sides = []
                for frame, row, origin in zip(frames, [old, new], origins):
                    x, y = point([a + b for a, b in zip(row["socket"], origin)])
                    sides.append(frame.crop((x - 86, y - 74, x + 86, y + 48))
                                 .resize((344, 244), NEAREST))
                detail = Image.new("RGB", (688, 244), INK)
                detail.paste(sides[0])
                detail.paste(sides[1], (344, 0))
                caption(detail, f"Frame {index:03d}  {new['seconds']:.3f}s   |   Before left, after right")
                reviews.append(detail)
        videos = [movie(path, current / "motion-before-after-60fps.mp4", FPS, count),
                  movie(path, current / "motion-before-after-quarter-speed.mp4", FPS, count, hold=4)]
    if reviews:
        sheet(reviews, 2, current / "motion-focused-frames.png")
    write_json(current / "motion-comparison-index.json",
               {"videos": videos, "max_socket_difference_px": max_motion_delta, "focus_frames": focus})


def pixel_delta(a, b):
    return math.dist(a, b)


def visible_match(first, first_socket, second, second_socket):
    # Compare artwork in a common socket-relative canvas. Zero-alpha RGB
    # bytes have no visible effect. Keep alpha and all visible RGB exact.
    span = (max(first.width, second.width) * 2, max(first.height, second.height) * 2)
    layers = []
    for cel, socket in [(first, first_socket), (second, second_socket)]:
        layer = Image.new("RGBA", span)
        layer.alpha_composite(cel, tuple(span[i] // 2 - int(socket[i]) for i in range(2)))
        layers.append(layer)
    return all(ch.getbbox() is None for ch in ImageChops.difference(*layers).split())


def green_mean(cel):
    colors = [px[:3] for px in cel.getdata() if px[3] >= 128 and px[1] > 1.05 * px[0]
              and px[1] > 1.4 * px[2] and px[1] > 56]
    if not colors:
        return None
    return [sum(channel) / len(channel) for channel in zip(*colors)]


def raster_crown(cel, band, *, silhouette=False):
    points = [x for y in range(*band) for x in range(cel.width)
              if (p := cel.getpixel((x, y)))[3] > 127
              and (silhouette or (p[1] > p[0] * 1.02 and p[1] > 54))]
    return sum(points) / len(points) if points else None


def runtime_cel(atlas, head, size, frame):
    y, x = divmod(frame, int(head["columns"]))
    return atlas.crop((x * size[0], y * size[1], (x + 1) * size[0], (y + 1) * size[1]))


def painted_pixel_counts(cel, rendered, origin):
    def raster_positions(value):
        lower = math.floor(value)
        # Rasterizers can resolve a subpixel vertex at a pixel center
        # to either adjoining pixel. The complete cel must still match.
        if abs(value - lower - 0.5) <= 1 / 256:
            return lower, lower + 1
        return (math.floor(value + 0.5),)

    expected = cel.convert("RGB")
    opaque = cel.getchannel("A").point(lambda value: 255 if value == 255 else 0)
    count = opaque.histogram()[255]
    fewest_changes = count
    for x in raster_positions(origin[0]):
        for y in raster_positions(origin[1]):
            crop = rendered.crop((x, y, x + cel.width, y + cel.height)).convert("RGB")
            red, green, blue = ImageChops.difference(expected, crop).split()
            changed = ImageChops.lighter(ImageChops.lighter(red, green), blue)
            fewest_changes = min(fewest_changes, sum(ImageChops.multiply(opaque, changed).histogram()[1:]))
    return count, fewest_changes


def wrap_error(actual, expected):
    return (actual - expected + 180) % 360 - 180


def validate(manifest, output):
    plan = read_json(output / "plan.json")
    registration = read_json(output / "registration.json")
    limit = manifest["thresholds"]
    groups = by_corner(plan)
    turns = manifest["turns"]
    require(len(groups) == len(turns) and len(registration) == POSES * len(turns),
            "Plan and registration must cover the same turns")
    require(all(len(groups[index]) == POSES and groups[index][0]["turn"] == turn["id"]
                for index, turn in enumerate(turns, start=1)), "Plan and registration corner order differs")
    findings = []
    measurements = {"authored": len(registration), "pose_metrics": [], "native": False,
                    "native_pose_metrics": []}
    approval = "pending"

    def record(condition, code, corner, pose, expected, observed, stage, evidence, seconds=None):
        if not condition:
            findings.append({"check": code, "corner": corner, "turn": groups[corner][0]["turn"],
                             "pose_or_frame": pose, "seconds": seconds, "expected": expected,
                             "observed": observed, "stage": stage, "evidence": evidence})

    composed = []
    for corner, turn in enumerate(manifest["turns"], start=1):
        cels = []
        last = None
        last_projection = None
        omitted = turn.get("omit_poses", [])
        gaze_check = turn.get("gaze_check")
        for key, registered_pose in zip(groups[corner], registration[(corner - 1) * POSES:corner * POSES]):
            index = registered_pose["pose"]
            time = key.get("seconds")
            art_evidence = f"corner-{corner:02d}-landmarks.png"
            sprite = open_image(output / "sprites" / (corner_file(corner, index) + ".png"))
            cels.append(sprite)
            expected = (registered_pose["gaze_degrees"] - groups[corner][0]["gaze_degrees"])
            record(abs(wrap_error(key["gaze_degrees"], registered_pose["gaze_degrees"])) < 0.01,
                   "guide_gaze", corner, index, registered_pose["gaze_degrees"], key["gaze_degrees"],
                   "planning", f"corner-{corner:02d}-guides.png", time)
            cells = key["cells"]
            adjacent = all(abs(a[0] - b[0]) + abs(a[1] - b[1]) == plan["tile_pitch"]
                           and (a[0] == b[0] or a[1] == b[1]) for a, b in zip(cells, cells[1:]))
            record(len(cells) == 5 and len({tuple(c) for c in cells}) == 5 and adjacent,
                   "body_cells", corner, index, "five connected orthogonal grid cells", cells, "planning",
                   f"corner-{corner:02d}-guides.png", time)
            record(registered_pose["cloth"] == manifest["cloth"], "cloth_side", corner, index,
                   manifest["cloth"], registered_pose["cloth"], "artwork", art_evidence, time)
            green = green_mean(sprite)
            record(green is not None, "missing_green_ramp", corner, index,
                   "visible green scale paint", green, "artwork", f"corner-{corner:02d}-clean.png", time)
            nose = registered_pose["landmarks"]["nose"]
            crown = registered_pose["landmarks"]["crown"]
            projection = None
            if gaze_check and gaze_check["poses"][0] <= index <= gaze_check["poses"][1]:
                if "crown_band" in gaze_check:
                    measured = raster_crown(sprite, gaze_check["crown_band"])
                    if measured is not None:
                        crown = [measured, crown[1]]
                projection = sum((nose[i] - crown[i]) * gaze_check["axis"][i] for i in range(2))
            landmarks = {n: p for n, p in registered_pose["landmarks"].items() if p is not None}
            metrics = {"corner": corner, "pose": index, "sweep_degrees": expected,
                       "green_mean": green, "gaze_projection_px": projection}
            if omitted:
                metrics["included_in_playback"] = index not in omitted
            if index not in omitted:
                if projection is not None and last_projection is not None:
                    step = projection - last_projection
                    record(step >= -limit["backward_tolerance_px"], "backward_gaze", corner, index,
                           f"forward signed nose projection within {limit['backward_tolerance_px']} px",
                           round(step, 4), "artwork", art_evidence, time)
                last_projection = projection
            if last is not None:
                old_metrics, old_points, old_nose_observation = last
                for name in ("nose", "crown", "jaw", "eye_near", "eye_far"):
                    if name == "nose" and old_nose_observation != registered_pose.get("nose_observation"):
                        continue
                    if name in landmarks and name in old_points:
                        step = pixel_delta(landmarks[name], old_points[name])
                        record(step <= limit["max_landmark_step_px"], "head_jump", corner, index,
                               f"{name} step ≤ {limit['max_landmark_step_px']} px", round(step, 4),
                               "registration", art_evidence, time)
                if green is not None and old_metrics["green_mean"] is not None:
                    drift = pixel_delta(green, old_metrics["green_mean"])
                    record(drift <= limit["max_palette_step_rgb"], "palette_step", corner, index,
                           f"green ramp mean ΔRGB ≤ {limit['max_palette_step_rgb']}", round(drift, 4),
                           "artwork", f"corner-{corner:02d}-clean.png", time)
            last = metrics, landmarks, registered_pose.get("nose_observation")
            measurements["pose_metrics"].append(metrics)
        composed.append(cels)

    for index in range(1, len(composed)):
        corner = index + 1
        previous, current = manifest["turns"][index - 1:index + 1]
        same_pixels = visible_match(composed[index - 1][-1], previous["socket"],
                                    composed[index][0], current["socket"])
        expected = registration[index * POSES - 1]["artwork_id"]
        observed = registration[index * POSES]["artwork_id"]
        start = groups[corner][0]
        finish = groups[corner - 1][-1]
        record(start["socket"] == finish["socket"] and start["body_path"] == finish["body_path"]
               and start["seconds"] == finish["seconds"]
               and abs(wrap_error(start["gaze_degrees"], finish["gaze_degrees"])) < 0.01,
               "planned_handoff", corner, 1, "shared socket, body path, gaze and time",
               {"entry_socket": start["socket"], "exit_socket": finish["socket"],
                "entry_seconds": start["seconds"], "exit_seconds": finish["seconds"]},
               "planning", f"corner-{corner:02d}-guides.png", start["seconds"])
        record(same_pixels and expected == observed == previous["poses"][-1]["artwork_id"]
               == current["poses"][0]["artwork_id"], "authored_handoff", corner, 1,
               {"artwork_id": expected, "same_visible_pixels": True},
               {"artwork_id": observed, "same_visible_pixels": same_pixels}, "registration",
               f"corner-{corner:02d}-clean.png")

    native_path = output / "native-index.json"
    if native_path.is_file():
        data = read_json(native_path)
        measurements["native"] = True
        measurements["native_frames"] = len(data["frames"])
        measurements["runtime_atlases"] = data["heads"]
        atlas = [open_image(output / "runtime" / f"corner-{int(head['corner']):02d}-atlas.png")
                 for head in data["heads"]]
        for head in data["heads"]:
            corner = int(head["corner"])
            turn = turns[corner - 1]
            playback = turn.get("playback", "morphed")
            omitted = turn.get("omit_poses", [])
            record(head.get("playback", "morphed") == playback and head.get("omitted_poses", []) == omitted,
                   "playback_configuration", corner, 1,
                   {"playback": playback, "omitted_poses": omitted}, head, "Godot", "native-index.json")
            if playback == "held":
                record(head["generated"] == 0 and head["frames"] == POSES, "held_frame_count",
                       corner, 1, "exactly twelve authored cels and zero synthetic frames", head,
                       "Godot", "native-index.json")
                for index, expected_cel in enumerate(composed[corner - 1]):
                    baked = runtime_cel(atlas[corner - 1], head, manifest["canvas"], index)
                    record(visible_match(expected_cel, turn["socket"], baked, head["socket"]),
                           "held_cel_pixels", corner, index + 1, "same socket-relative authored pixels",
                           "runtime pixels differ", "Godot", f"corner-{corner:02d}-held-cels.png")
            for fold in head["folded"]:
                index = int(fold["to_pose"])
                record(False, "folded_inbetween", corner, index,
                       "positive signed area at every intermediate fraction", fold, "Godot",
                       f"corner-{corner:02d}-in-betweens.png", groups[corner][index - 1].get("seconds"))
        for index, previous in enumerate(data["heads"][:-1], start=1):
            current = data["heads"][index]
            outgoing = f"runtime/handoff-{index:02d}-out.png"
            incoming = f"runtime/handoff-{index:02d}-in.png"
            same = visible_match(open_image(output / outgoing), previous["socket"],
                                 open_image(output / incoming), current["socket"])
            record(same, "native_handoff", index + 1, 1, "same socket-relative visible pixels", same,
                   "Godot", [outgoing, incoming])
        for key in data["poses"]:
            corner, index = int(key["corner"]), int(key["pose"])
            expected = groups[corner][index - 1]
            name = f"native/{corner_file(corner, index)}-pair.png"
            gaze_error = wrap_error(key["godot_gaze_degrees"], expected["gaze_degrees"])
            socket_error = pixel_delta(key["actual_socket"], expected["socket"])
            record(abs(gaze_error) <= 0.5, "native_gaze", corner, index,
                   "gaze error ≤ 0.5°", gaze_error, "Godot", name, key["seconds"])
            record(socket_error <= limit["max_socket_error_px"], "native_socket", corner, index,
                   f"socket error ≤ {limit['max_socket_error_px']} px", socket_error, "Godot",
                   name, key["seconds"])
            head = data["heads"][corner - 1]
            wanted = (index - 1) * int(head["steps"])
            choices = {wanted}
            omitted = head.get("omitted_poses", [])
            if index in omitted:
                distances = {pose - 1: abs(pose - index) for pose in range(1, POSES + 1) if pose not in omitted}
                nearest_distance = min(distances.values())
                choices = {frame for frame, distance in distances.items() if distance == nearest_distance}
            exact = key["sprite_corner"] == corner and key["sprite_index"] in choices
            shared = index == 1 and corner > 1 and key["sprite_corner"] == corner - 1 and (
                key["sprite_index"] == data["heads"][corner - 2]["frames"] - 1)
            discrete = [frame["seconds"] for frame in data["frames"]
                        if frame["sprite_corner"] == key["sprite_corner"]
                        and frame["sprite_index"] == key["sprite_index"]]
            nearest = min(discrete, key=lambda seconds: abs(seconds - key["seconds"])) if discrete else None
            measurements["native_pose_metrics"].append({
                "corner": corner, "pose": index, "planned_seconds": expected["seconds"],
                "captured_seconds": key["seconds"], "gaze_error_degrees": gaze_error,
                "socket_error_px": socket_error, "expected_sprite": wanted,
                "selected_sprite": key["sprite_index"], "selected_corner": key["sprite_corner"],
                "shared_endpoint": shared, "nearest_60hz_selection_seconds": nearest,
                "timing_delta_seconds": nearest - expected["seconds"] if nearest is not None else None,
            })
            record(exact or shared, "native_key_selection", corner, index,
                   {"corner": corner, "sprite": sorted(choices)}, {"corner": key["sprite_corner"],
                   "sprite": key["sprite_index"]}, "Godot", name, key["seconds"])
        last = None
        prior_frame = None
        crown_steps = {}
        socket_steps = {}
        cadence = []
        verify_paint = manifest.get("native", {}).get("verify_painted_pixels", False)
        if verify_paint:
            painted = {"frames": 0, "opaque_pixels": 0, "changed_pixels": 0}
            measurements["painted_pixels"] = painted
        for frame in data["frames"]:
            corner = int(frame["sprite_corner"])
            head = data["heads"][corner - 1]
            frame_number = int(frame["frame"])
            name = "native-clean-60fps.mp4"
            if verify_paint:
                cel = runtime_cel(atlas[corner - 1], head, manifest["canvas"], int(frame["sprite_index"]))
                origin = [anchor - socket + panel for anchor, socket, panel in
                          zip(frame["actual_socket"], head["socket"], plan["panel_origin"])]
                path = f"frames/clean/{frame_number:06d}.png"
                opaque, changed = painted_pixel_counts(cel, open_image(output / path), origin)
                painted["frames"] += 1
                painted["opaque_pixels"] += opaque
                painted["changed_pixels"] += changed
                record(opaque > 0 and changed == 0, "painted_pixels", corner, frame_number,
                       "one screen pixel per opaque cel pixel with the same RGB",
                       {"opaque": opaque, "changed": changed}, "Godot", path, frame["seconds"])
            socket_error = pixel_delta(frame["actual_socket"], frame["socket"])
            record(socket_error <= limit["max_socket_error_px"], "moving_socket", corner, frame_number,
                   f"socket error ≤ {limit['max_socket_error_px']} px", socket_error, "Godot",
                   name, frame["seconds"])
            if head.get("playback") == "held":
                record(frame["sprite_index"] + 1 not in head.get("omitted_poses", []), "omitted_cel_played",
                       corner, frame_number, "an included authored cel", frame["sprite_index"] + 1,
                       "Godot", name, frame["seconds"])
            if prior_frame:
                step = pixel_delta(frame["actual_socket"], prior_frame["actual_socket"])
                socket_steps[corner] = max(step, socket_steps.get(corner, 0))
            if not cadence or (cadence[-1]["corner"], cadence[-1]["sprite"]) != (corner, frame["sprite_index"]):
                cadence.append({"corner": corner, "sprite": frame["sprite_index"],
                                "start_frame": frame_number, "end_frame": frame_number})
            else:
                cadence[-1]["end_frame"] = frame_number
            prior_frame = frame
            turn = manifest["turns"][corner - 1]
            band = turn.get("runtime_crown_band")
            if band:
                cel = runtime_cel(atlas[corner - 1], head, manifest["canvas"], int(frame["sprite_index"]))
                # Use the matte when the rim has been repainted. Paint changes
                # should not count as movement of the underlying silhouette.
                crown = raster_crown(cel, band, silhouette=turn.get("clean_crown_rim", False))
                if crown is not None:
                    crown += frame["actual_socket"][0] - head["socket"][0]
                if crown is not None and last is not None:
                    jump = abs(crown - last)
                    crown_steps[corner] = max(jump, crown_steps.get(corner, 0))
                    record(jump <= limit["max_runtime_face_step_px"], "runtime_face_jump",
                           corner, frame_number, f"world crown x step ≤ {limit['max_runtime_face_step_px']} px",
                           round(jump, 4), "Godot", name, frame["seconds"])
                last = crown
        measurements["max_world_crown_x_step_px"] = crown_steps
        if any(head.get("playback") == "held" for head in data["heads"]):
            measurements["max_socket_step_px"] = socket_steps
            measurements["sprite_holds"] = cadence

    result = {"revision": manifest["id"], "automated_status": "findings" if findings else "pass",
              "artistic_approval": approval, "measurements": measurements, "findings": findings,
              "visual_review": manifest.get("evidence", {}).get("visual_review")}
    write_json(output / "validation.json", result)
    print(f"{manifest['id']}: {len(findings)} automated finding(s). See {output / 'validation.json'}")
    return findings


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("stage", choices=["plan", "register", "review", "capture", "compare", "validate", "run"])
    parser.add_argument("manifest", type=Path)
    parser.add_argument("output", type=Path)
    parser.add_argument("--previous", type=Path)
    parser.add_argument("--previous-capture", type=Path, help="Earlier output with native PNG frames for compare")
    parser.add_argument("--focus-frame", type=int, action="append", default=[])
    parser.add_argument("--fail-on-findings", action="store_true")
    parser.add_argument("--native-ready", action="store_true",
                        help="Encode and assemble an existing native capture in the output folder")
    args = parser.parse_args()
    path, output = args.manifest.resolve(), args.output.resolve()
    try:
        manifest = load_manifest(path)
        output.mkdir(parents=True, exist_ok=True)
        if args.stage in ("plan", "run"):
            create_plan(manifest, path, output)
        if args.stage in ("register", "run"):
            register(manifest, output)
        if args.stage in ("review", "run"):
            review(manifest, output, load_manifest(args.previous) if args.previous else None)
        if args.stage in ("capture", "run"):
            capture(manifest, path, output, args.native_ready)
        if args.stage == "compare":
            require(args.previous_capture is not None, "Compare requires --previous-capture")
            compare_motion(args.previous_capture, output, args.focus_frame)
        if args.stage in ("validate", "run"):
            if validate(manifest, output) and args.fail_on_findings:
                return 1
    except (KeyError, OSError, ValueError, subprocess.CalledProcessError) as error:
        parser.exit(1, f"Animation factory: {error}\n")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
