"""Build matched-scale previews from the original-cloth Godot capture."""

import argparse
import json
from pathlib import Path
import runpy

from PIL import Image


ROOT = Path(__file__).resolve().parent
SHARED = ROOT.parents[3] / "forest-pilot-v1/review-v2/build-plates.py"
PLATES = runpy.run_path(str(SHARED))


def build(frames):
    baseline = json.loads((ROOT.parent / "rig-review/rig.json").read_text())
    rig = json.loads((frames / "rig.json").read_text())
    for field in ("occupied_head_first", "posed_socket", "head_cell_center", "pitch", "right_socket_px", "cel"):
        if baseline[field] != rig[field]:
            raise ValueError(f"Preview changed the stock rig's {field}")
    designs = json.loads((ROOT / "cels/designs.json").read_text())
    output = ROOT / "review"
    output.mkdir(exist_ok=True)
    rows, details, checks = [], [], {}
    for name, design in designs.items():
        evidence = json.loads((frames / f"cloth_{name}.json").read_text())
        if evidence["stock"] or evidence["size"] != rig["cel"] or evidence["tip"] != design["tip"]:
            raise ValueError(f"{name}: wrong cloth or registration in renderer")
        if not evidence["texture"].endswith(f"/{name}-dye.png"):
            raise ValueError(f"{name}: renderer used the wrong bandana")
        checks[name] = evidence
        image = PLATES["read"](frames, name)
        rows.append((design["label"], image.crop((510, 580, 762, 755))))
        detail = image.crop((578, 602, 717, 712))
        detail = detail.resize((detail.width * 2, detail.height * 2), Image.Resampling.NEAREST)
        details.append((design["label"], detail))
        image.save(output / f"{name}-first-bites.webp", lossless=True, method=4)
    for name, panels in (("five-original-bandanas", rows), ("bandana-details-at-2x", details)):
        PLATES["captioned"]([panels[:3], panels[3:]]).save(output / f"{name}.webp", lossless=True, method=4)
    (output / "fit-check.json").write_text(json.dumps({"rig": rig, "cloth": checks}, indent=2) + "\n")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("frames", type=Path)
    build(parser.parse_args().frames)
