"""Lay out native Godot crops and assemble consecutive camera frames."""

import argparse
import json
from pathlib import Path
import runpy

from PIL import Image, ImageDraw

HERE = Path(__file__).resolve().parent
PLATES = runpy.run_path(str(HERE.parents[2] / "forest-pilot-v1" / "review-v2" / "build-plates.py"))
PALETTE = ("#525e3f", "#e09139", "#5c4332", "#7e7b32", "#4f3a2b", "#384e49")


def metadata(frames, name):
    return json.loads((frames / (name + ".json")).read_text())


def crop(frames, name, rectangle, follow=None):
    image = PLATES["read"](frames, name)
    state = metadata(frames, name)
    if image.size != tuple(state["size"]):
        raise ValueError(f"Render size differs from metadata for {name}")
    if follow:
        origin = [round(a + b) for a, b in zip(state[follow], state["camera"])]
        rectangle = tuple(value + origin[i % 2] for i, value in enumerate(rectangle))
    left, top, right, bottom = rectangle
    if left < 0 or top < 0 or right > image.width or bottom > image.height:
        raise ValueError(f"Crop outside {name} frame")
    return image.crop(rectangle)


def sheet(output, name, heading, rows, palette=False):
    plate = PLATES["captioned"](rows)
    final = Image.new("RGB", (plate.width, plate.height + 51 + 48 * palette), PLATES["INK"])
    final.paste(plate, (0, 51))
    writer = ImageDraw.Draw(final)
    writer.text((18, 14), heading, fill=PLATES["PAPER"], font=PLATES["font"](23))
    if palette:
        y = plate.height + 55
        for i, color in enumerate(PALETTE):
            x = 18 + i * 104
            writer.rectangle((x, y, x + 27, y + 23), fill=color)
            writer.text((x + 33, y + 2), color, fill=PLATES["PAPER"], font=PLATES["font"](14))
    final.save(output / (name + ".webp"), lossless=True, method=4)


def style_board(frames, out):
    rows = [
        [
            ("Charlie, cloth and contact shadow", crop(frames, "first_gold", (245, 642, 578, 842))),
            ("Forage, olive moss and soil", crop(frames, "first_gold", (603, 346, 914, 546))),
        ],
        [("Vortexes, wet slate and floor key", crop(frames, "portal_emergence", (416, 371, 1028, 546)))],
        [
            ("Forest roots and canopy", crop(frames, "portal_idle", (971, 131, 1284, 329))),
            ("Gate threshold and shaded wood", crop(frames, "first_gate_open", (537, 115, 835, 313))),
        ],
    ]
    sheet(out, "style-board", "Forest style board · Actual Godot Web renders · 1×", rows, palette=True)


def state_atlas(frames, out):
    identity = [
        (name, crop(frames, "first_" + name.lower(), (-128, -104, 100, 65), "head"))
        for name in ("Gold", "Coral", "Azure", "Ivory")
    ]
    turning = [
        (label, crop(frames, "first_turn_" + state, (325, 637, 653, 840)))
        for state, label in (("entry", "Turn entry"), ("middle", "Mid-bend"), ("exit", "Northbound"))
    ]
    forage = [
        (name, crop(frames, "first_gold", (x - 86, y - 82, x + 86, y + 47)))
        for name, (x, y) in (("Berries", (494, 601)), ("Crabapple", (742, 415)), ("Pear", (866, 601)))
    ]
    forage.append(("Berry bite approach", crop(frames, "first_bite", (-90, -142, 93, 59), "head")))
    sheet(out, "atlas-charlie-and-forage", "First Bites · Charlie, turns and forage · Godot Web · 1×",
          [identity, turning, forage])

    states = (("idle", "Idle"), ("approach", "Approach"), ("intake", "Intake"),
              ("emergence", "Emergence"), ("key_carried", "Tail clear"))
    mouths = [
        [(mouth + " · " + ("Sealed" if mouth == "Amber" and state == "idle" else label),
          crop(frames, "portal_" + state, (left, 358, left + 233, 595)))
         for state, label in states]
        for mouth, left in (("Blue", 418), ("Amber", 728))
    ]
    sheet(out, "atlas-portal-states", "Portal Crossing · Floor vortexes · Godot Web · 1×", mouths)

    floor_key = (("idle", "Floor key"), ("key_lift", "Approach"),
                 ("key_pickup", "Pickup"), ("key_carried", "Carried"))
    door_states = (("idle", "Locked"), ("key_insertion", "Key insertion"),
                   ("gate_opening", "Shutter opening"), ("gate_open", "Open / entry"))
    keys = [
        (label, crop(frames, "portal_" + name, (875, 390, 1059, 565))
         if name != "key_carried" else crop(frames, "portal_" + name, (-91, -144, 93, 31), "head"))
        for name, label in floor_key
    ]
    doors = [(label, crop(frames, "portal_" + name, (-114, -160, 116, 83), "door"))
             for name, label in door_states]
    sheet(out, "atlas-key-and-shutter", "Portal Crossing · Key and timber shutter · Godot Web · 1×", [keys, doors])

    materials = [
        [("First Bites · West understory", crop(frames, "first_gold", (156, 630, 460, 790))),
         ("First Bites · Moss and open soil", crop(frames, "first_gold", (552, 432, 856, 592)))],
        [("Portal Crossing · Slate and water", crop(frames, "portal_idle", (538, 277, 842, 491))),
         ("Portal Crossing · Roots and canopy", crop(frames, "portal_idle", (958, 123, 1262, 337)))],
    ]
    sheet(out, "atlas-materials", "Forest campaign · Static material variants · Godot Web · 1×", materials)


def replay(frames, output, name):
    clip = metadata(frames, name)
    states = clip["frames"]
    if [frame["index"] for frame in states] != list(range(len(states))):
        raise ValueError(f"{name} has missing camera samples")
    if any(a["station"] > b["station"] for a, b in zip(states, states[1:])):
        raise ValueError(f"{name} moves backward on the rail")
    active = [i for i, frame in enumerate(states) if frame["crossing"]]
    if not active or (len(states) - 1 - active[-1]) < 10:
        raise ValueError(f"{name} does not include transit and tail-clear recovery")
    steps = [b["camera"][0] - a["camera"][0] for a, b in zip(states, states[1:])]
    if not any(steps) or any(dx > 0 for dx, after in zip(steps, states[1:]) if not after["turned"]):
        raise ValueError(f"{name} does not make a continuous rightward approach")
    images = []
    for index, frame in enumerate(states):
        with Image.open(frames / f"{name}_{index:03d}.jpg") as image:
            if image.size != tuple(frame["size"]):
                raise ValueError(f"{name} frame {index} changes size")
            images.append(image.convert("RGB"))
    fps = clip["fps"]
    durations = [round((i + 1) * 1000 / fps) - round(i * 1000 / fps) for i in range(len(images))]
    images[0].save(output / f"{name}.webp", save_all=True, append_images=images[1:],
                   duration=durations, loop=0, quality=77, method=3)
    moments = [0, active[0], active[len(active) // 2], active[-1], len(states) - 1]
    return dict(
        fps=fps, count=len(images), viewport=states[0]["size"], duration_ms=sum(durations),
        camera_span=max(f["camera"][0] for f in states) - min(f["camera"][0] for f in states),
        largest_frame_delta=max(map(abs, steps)), first_active=active[0], last_active=active[-1],
        checkpoints=[{"frame": i, "camera": states[i]["camera"], "cell": states[i]["cell"]} for i in moments],
    )


def palette_ab(original, revised, original_layers, revised_layers, output):
    layers = json.loads((revised_layers / "production-layout.json").read_text())
    for name in ("fern-back", "fern-front", "fern-cover", "fern-contact"):
        with Image.open(original_layers / (name + ".png")) as prior, Image.open(revised_layers / (name + ".png")) as candidate:
            if prior.size != candidate.size or prior.getchannel("A").tobytes() != candidate.getchannel("A").tobytes():
                raise ValueError(f"{name} changed alpha or pitch")
    for name in ("fern-contact", "first_bites", "portal_crossing", "portal-crossing-riverbank"):
        if (original_layers / (name + ".png")).read_bytes() != (revised_layers / (name + ".png")).read_bytes():
            raise ValueError(f"Color pass altered {name}")
    rows = []
    for key, title in (("first_bites", "First Bites"), ("portal_crossing", "Portal Crossing")):
        name = key + "_motion_2"
        layout = metadata(revised, name)
        previous = metadata(original, name)
        for field in ("origin", "station", "head", "walkable", "foot"):
            if previous[field] != layout[field]:
                raise ValueError(f"Unmatched {field} for {name}")
        x, y = layout["origin"]
        _, foot_y = layout["foot"]
        rectangle = (int(x - 117), int(y + foot_y - 125), int(x + 220), int(y + foot_y + 75))
        rows.append([(title + " · Previous", PLATES["read"](original, name).crop(rectangle)),
                     ("Restrained leaf colors", PLATES["read"](revised, name).crop(rectangle))])
    sheet(output, "fern-palette-comparison", "Fern color pass · Matched Godot poses · 1×", rows)
    return layers["fern"]


def maps_ab(frames, revised, output):
    nearby = (
        ("First Bites", "first_gold", "first_bites_populated", (230, 405, 916, 844)),
        ("Portal Crossing", "portal_idle", "portal_crossing_populated", (319, 358, 1033, 594)),
    )
    rows = []
    for title, baseline, candidate, rectangle in nearby:
        rows.append([(title + " · Current game", PLATES["read"](frames, baseline).crop(rectangle)),
                     ("Layer prototype", PLATES["read"](revised, candidate).crop(rectangle))])
    sheet(output, "map-style-comparison", "Live actor and material context · Godot Web · 1×", rows)


def validate_camera_pair(frames):
    stock = metadata(frames, "riff_stock")["frames"]
    following = metadata(frames, "riff_follow")["frames"]
    fields = ("cell", "station", "phase", "crossing", "key")
    if len(stock) != len(following) or any(
        a[field] != b[field] for a, b in zip(stock, following) for field in fields
    ):
        raise ValueError("The Riff camera comparison changed the route or gameplay timing")


def outline_samples(frames):
    samples = (
        ("head crown", "first_gold", (410, 720), (0, 1), 5),
        ("body outer side", "first_gold", (292, 750), (1, 0), 5),
        ("crabapple left", "first_gold", (716, 405), (1, 0), 5),
        ("key upper shaft", "portal_idle", (981, 471), (0, 1), 4),
    )
    observations = {}
    for name, frame, (x, y), (dx, dy), count in samples:
        image = PLATES["read"](frames, frame)
        observations[name] = {
            "frame": frame, "start": [x, y], "step": [dx, dy],
            "rgb": [image.getpixel((x + dx * i, y + dy * i)) for i in range(count)],
        }
    return observations


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for name in ("frames", "previous", "revised", "original_layers", "revised_layers", "output"):
        parser.add_argument(name, type=Path)
    args = parser.parse_args()
    args.output.mkdir(parents=True, exist_ok=True)
    style_board(args.frames, args.output)
    state_atlas(args.frames, args.output)
    palette = palette_ab(args.previous, args.revised, args.original_layers, args.revised_layers, args.output)
    maps_ab(args.frames, args.revised, args.output)
    validate_camera_pair(args.frames)
    clips = {name: replay(args.frames, args.output, name) for name in ("riff_stock", "riff_follow", "portal_follow")}
    result = {"palette": palette, "clips": clips, "outline_samples": outline_samples(args.frames)}
    (args.output / "measurements.json").write_text(json.dumps(result, indent=2) + "\n")
    fields = ("index", "camera", "cell", "station", "phase", "crossing", "turned")
    traces = {
        name: [{key: frame[key] for key in fields} for frame in metadata(args.frames, name)["frames"]]
        for name in clips
    }
    (args.output / "camera-traces.json").write_text(json.dumps(traces, separators=(",", ":")) + "\n")


if __name__ == "__main__":
    main()
