#!/usr/bin/env python3
"""Cross-check catalogue bindings and preserve the approved forest artwork."""
import hashlib
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


def read(path):
    return json.loads(path.read_text())


def main():
    catalogue = read(ROOT / "data/design/food-catalogue.json")
    seen = set()
    for biome in catalogue["biomes"]:
        manifest_path = ROOT / f'art/exports/food-production-v1/{biome["id"]}/food-atlas.json'
        manifest = read(manifest_path)
        ids = {food["id"] for food in biome["foods"]}
        assert len(ids) == 8 and not seen & ids
        seen |= ids
        assert ids == set(manifest["frames"])
        assert (manifest["cell_size"], manifest["frame_size"], manifest["max_silhouette"]) == (48, 56, 49)
        assert manifest["runtime_ready"] is False
        assert (ROOT / manifest["source"]).is_file()
        for food in biome["foods"]:
            binding = food["production_review"]
            assert binding["manifest"] == str(manifest_path.relative_to(ROOT))
            assert binding["frame"] == food["id"]
            frame = manifest["frames"][food["id"]]
            assert frame["body_bounds_reviewed"]
            assert frame["effect_id"] == "standard_growth"
    assert len(seen) == 72
    for food in ("blueberry", "rosehip", "slug_amber"):
        original = ROOT / f"art/exports/arena-review-v4/food/{food}-v2.png"
        copy = ROOT / f"art/exports/food-production-v1/twilight_forest/{food}.png"
        assert hashlib.sha256(original.read_bytes()).digest() == hashlib.sha256(copy.read_bytes()).digest(), food
    mechanism = read(ROOT / "art/exports/mechanisms-v1/manifest.json")
    assert mechanism["cell_size"] == 48 and mechanism["runtime_ready"] is False
    assert len(mechanism["frames"]) >= 20
    for frame in mechanism["frames"].values():
        assert (ROOT / "art/exports/mechanisms-v1" / frame["image"]).is_file()
        assert len(frame["anchor"]) == 2 and len(frame["footprint"]) == 2
    print("PASS · 72 catalogue bindings, 9 production manifests, approved forest byte identity and mechanism inventory")


if __name__ == "__main__":
    main()
