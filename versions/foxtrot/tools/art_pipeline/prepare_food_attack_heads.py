#!/usr/bin/env python3
"""Register the food-attack faces against the current eight Foxtrot head poses."""

import json
from pathlib import Path

from PIL import Image

from register_current_heads import POSES, fit_cell


ROOT = Path(__file__).resolve().parents[2]
SOURCE = ROOT / "art/source/sluice-current-food-attack-grid-v1.png"
BASE = ROOT / "archive/art/runtime/sluice-current-heads-v2"
OUTPUT = ROOT / "archive/art/runtime/sluice-current-food-attack-v1"
REGISTRATION = ROOT / "art/review/sluice-current-heads-v1/registration.json"

# Bounds are local to the already registered native sprite. They cover only
# the mouth and lower lip so every other new-face pixel remains identical to
# the currently approved head and scarf art.
MOUTH_PATCHES = {
    "right": (118, 59, 137, 75),
    "down-right": (117, 65, 141, 85),
    "down": (46, 85, 68, 105),
    "down-left": (17, 73, 39, 94),
    "left": (7, 69, 36, 93),
}

ATLAS_ORDER = list(POSES)
HEADINGS = {
    "up": [0, -1],
    "up-right": [0.7071, -0.7071],
    "right": [1, 0],
    "down-right": [0.7071, 0.7071],
    "down": [0, 1],
    "down-left": [-0.7071, 0.7071],
    "left": [-1, 0],
    "up-left": [-0.7071, -0.7071],
}


def main() -> None:
    source = Image.open(SOURCE).convert("RGBA")
    registration = json.loads(REGISTRATION.read_text())
    OUTPUT.mkdir(parents=True, exist_ok=True)
    directions = {}

    for index, (facing, (origin, landmark, scale, _wrap_row, _tie)) in enumerate(POSES.items()):
        base_path = BASE / f"{facing}-head-fill.png"
        base = Image.open(base_path).convert("RGBA")
        patch = MOUTH_PATCHES.get(facing)
        if patch:
            attack = fit_cell(source, index, base.size, origin, landmark, scale)
            base.paste(attack.crop(patch), patch[:2])

        filename = f"{facing}-head-attack.png"
        base.save(OUTPUT / filename)
        directions[facing] = {
            "texture": filename,
            "size": list(base.size),
            "heading": HEADINGS[facing],
            "socket": registration[facing]["socket"],
            "attack_visible": patch is not None,
            "attack_patch": list(patch) if patch else None,
        }

    manifest = {
        "version": 1,
        "source": "sluice-current-heads-v2",
        "source_atlas": "art/source/sluice-current-food-attack-grid-v1.png",
        "atlas_order": ATLAS_ORDER,
        "directions": directions,
    }
    (OUTPUT / "poses.json").write_text(json.dumps(manifest, indent=2) + "\n")

    verification = {"frames": len(directions), "per_frame": {}, "changed_outside_patch": 0}
    for facing, frame in directions.items():
        idle = Image.open(BASE / f"{facing}-head-fill.png").convert("RGBA")
        attack = Image.open(OUTPUT / frame["texture"]).convert("RGBA")
        changed = outside = 0
        for y in range(idle.height):
            for x in range(idle.width):
                if idle.getpixel((x, y)) == attack.getpixel((x, y)):
                    continue
                changed += 1
                patch = frame["attack_patch"]
                if not patch or x < patch[0] or y < patch[1] or x >= patch[2] or y >= patch[3]:
                    outside += 1
        verification["changed_outside_patch"] += outside
        verification["per_frame"][facing] = {
            "size": frame["size"],
            "socket": frame["socket"],
            "attack_visible": frame["attack_visible"],
            "changed_pixels": changed,
            "changed_outside_patch": outside,
        }
        if outside or (frame["attack_visible"] and not changed) or (not frame["attack_visible"] and changed):
            raise RuntimeError(f"Unexpected pixels changed in {facing}")
    (OUTPUT / "verification.json").write_text(json.dumps(verification, indent=2) + "\n")
    print(f"Wrote {len(directions)} registered attack sprites to {OUTPUT}")


if __name__ == "__main__":
    main()
