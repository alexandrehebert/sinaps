#!/usr/bin/env python3
"""Reconcile the reviewed Foxtrot source and enumerated runtime artwork."""

import ast
from collections import Counter, defaultdict
import hashlib
import json
from pathlib import Path
import re
import sys

from PIL import Image


PROJECT = Path(__file__).resolve().parents[3]
REPO = PROJECT.parents[1]
EVIDENCE = Path(__file__).resolve().parent
GRAPH = EVIDENCE / "foxtrot-static-dependencies.json"
OUTPUT = EVIDENCE / "active-file-review.jsonl"
ART_PIPELINE = PROJECT / "tools/art_pipeline"
records = defaultdict(set)


def add(path, reason):
    path = Path(path)
    if not path.is_file():
        raise FileNotFoundError(f"{reason}: {path}")
    records[path.relative_to(REPO).as_posix()].add(reason)


def project_file(path, reason):
    add(PROJECT / path, reason)


def python_imports(roots, reason):
    pending = [ART_PIPELINE / f"{name}.py" for name in roots]
    visited = set()
    while pending:
        path = pending.pop()
        if path in visited:
            continue
        visited.add(path)
        project_file(path.relative_to(PROJECT), reason)
        for node in ast.walk(ast.parse(path.read_text(encoding="utf-8"), filename=str(path))):
            if isinstance(node, ast.Import):
                names = [item.name.split(".")[0] for item in node.names]
            elif isinstance(node, ast.ImportFrom) and node.module:
                names = [node.module.split(".")[0]]
            else:
                continue
            for name in names:
                dependency = ART_PIPELINE / f"{name}.py"
                if dependency.is_file() and dependency not in visited:
                    pending.append(dependency)


def string_list(source, constant):
    match = re.search(rf"const {constant} := (\[[^\n]+\])", source)
    if not match:
        raise ValueError(f"Cannot find {constant}")
    return ast.literal_eval(match.group(1))


def artwork():
    art = (PROJECT / "game/sluice/presentation/sluice_art.gd").read_text()
    socket_block = art.split("const SOCKETS := {", 1)[1].split("\n}", 1)[0]
    facings = re.findall(r'"([^"]+)": Vector2\(', socket_block)
    bite = (PROJECT / "game/sluice/play/sluice_bite_art.gd").read_text()
    suffixes = string_list(bite, "SUFFIXES")
    profiles = string_list(
        (PROJECT / "game/startup/bandana/bandana_choice.gd").read_text(), "ART_PROFILES"
    )
    if len(facings) != 16 or len(set(facings)) != 16 or len(suffixes) != 5:
        raise ValueError("Reconcile changed head or bite facing definitions")
    if profiles != ["", "coral", "cyan", "ivory"]:
        raise ValueError("Reconcile changed personality profiles")
    for facing in facings:
        project_file(f"game/sluice/art/heads/{facing}-skin.png", "dynamic-default-head")
        project_file(f"game/sluice/art/heads/bandana/{facing}-dye.png", "dynamic-bandana")
        for suffix in suffixes:
            project_file(f"game/sluice/art/heads/bite/{facing}-{suffix}.png", "default-bite-cel")
        for profile in profiles[1:]:
            project_file(f"game/sluice/art/personalities/{profile}/heads/{facing}-skin.png",
                         "dynamic-personality-head")
            for suffix in suffixes:
                project_file(f"game/sluice/art/personalities/{profile}/bite/{facing}-{suffix}.png",
                             "dynamic-personality-bite")
    for profile in ["gold", *profiles[1:]]:
        project_file(f"game/sluice/art/personalities/{profile}/portrait.png", "dynamic-portrait")
    for profile in profiles[1:]:
        project_file(f"game/sluice/art/personalities/{profile}/back.png", "dynamic-personality-back")
        for facing in ["right", "down", "left", "up"]:
            project_file(f"game/sluice/art/personalities/{profile}/defeat/{facing}.png",
                         "dynamic-personality-defeat")
    for facing in ["right", "down", "left"]:
        project_file(f"game/sluice/art/heads/defeat/shadowed-eyes/{facing}.png", "default-defeat")

    placement = PROJECT / "game/sluice/art/key-exit-v2/placement.json"
    project_file(placement.relative_to(PROJECT), "debug-dynamic-key-placement-data")
    carried = json.loads(placement.read_text())["carry"]
    if set(carried) != set(facings):
        raise ValueError("Key carry placement and head facings differ")
    for facing in carried:
        project_file(f"game/sluice/art/key-exit-v2/carry/{facing}.png", "dynamic-key-carry")
    for name in ["door-locked", "door-open", "door-paving", "door-monument", "key-pickup"]:
        project_file(f"game/sluice/art/key-exit-v2/{name}.png", "debug-dynamic-key-exit")

    debug_art = "debug/sluice/art"
    for facing in ["down", "left", "right"]:
        for layer in ["reference", "grid-body", "grid-shadow", "head"]:
            project_file(f"{debug_art}/{facing}-{layer}.png", "debug-cardinal-reference")
    for facing in ["up", "up-east-lane"]:
        for layer in ["floor-shadow", "sprite"]:
            project_file(f"{debug_art}/{facing}-{layer}.png", "debug-up-reference")
    for facing in ["up-left", "up-right", "from-up-left", "from-up-right"]:
        for layer in ["floor-shadow", "sprite", "artwork"]:
            project_file(f"{debug_art}/{facing}-{layer}.png", "debug-diagonal-reference")
    for name in ["diagonal-right-reference", "diagonal-left-down-reference",
                 "diagonal-right-down-reference"]:
        project_file(f"{debug_art}/{name}.png", "debug-diagonal-reference")

    for biome in ["forest", "desert", "snow", "volcanic", "urban", "sea", "tropical", "temple"]:
        project_file(f"game/sluice/art/biomes/{biome}-terrain-rim.png", "optional-biome-rim-fallback")


def main():
    graph = json.loads(GRAPH.read_text())
    for path in graph["reachable_resources"]:
        project_file(path, "initial-literal-runtime-graph")
    for directory in ["game", "debug"]:
        for path in sorted((PROJECT / directory).rglob("*")):
            if not path.is_file() or path.suffix not in {
                ".gd", ".tscn", ".tres", ".gdshader", ".gdshaderinc"
            }:
                continue
            add(path, "runtime-or-debug-text-scope")
            for name in re.findall(r'res://([^"\s]+\.png)', path.read_text(encoding="utf-8")):
                project_file(name, "literal-image-in-runtime-or-debug-text")
    artwork()
    python_imports(["prepare_forest_kit", "check_map_registration",
                    "check_sluice_pixel_art", "prepare_biome_map_doors"],
                   "art-check-or-forest-bake-import")
    python_imports(["prepare_directional_bites", "prepare_snake_personalities",
                    "prepare_sluice_key_exit", "prepare_sluice_biome_forage"],
                   "character-key-forage-art-import")
    for path in sorted((PROJECT / "tests").iterdir()):
        if path.is_file() and path.suffix in {".gd", ".tscn"}:
            add(path, "current-test")
    for path in [
        "project.godot", "export_presets.cfg", "localization/en.po", "localization/fr.po",
        "tools/Launch-foxtrot.command", "tools/Launch-first-bites-debug.command",
        "tools/Launch-compact-portal-playtest.command", "tools/prepare-macos-app.py",
        "tools/verify.py", "tools/build-pages.sh", "tools/serve-web.py",
        "tools/pages/foxtrot.html", "tools/pages/index.html", "tools/pages/mobile-worker.js",
        "tools/pages/manifest.webmanifest", "tools/pages/icon-192.png",
        "tools/pages/icon-512.png", "tools/pages/social-preview.png",
        "tools/capture_source_milestone.gd", "tools/compose_source_turn_review.py",
        "tools/art_pipeline/prepare_sluice_biomes.gd",
        "tools/art_pipeline/sluice_biome_drawings.gd",
        "tools/art_pipeline/prepare_sluice_repeating_floor.gd",
    ]:
        project_file(path, "configuration-packaging-or-documented-current-tool")
    for path in (PROJECT / "art/source/full-maps/forest-kit-v1").glob("*.json"):
        add(path, "current-forest-authoring-data")
    for path in [".github/workflows/deploy-pages.yml", ".github/workflows/publish-foxtrot-playtest.yml"]:
        add(REPO / path, "foxtrot-workflow")

    result = []
    for name, reasons in sorted(records.items()):
        path = REPO / name
        data = path.read_bytes()
        row = {"path": name, "scope": sorted(reasons), "bytes": len(data),
               "sha256": hashlib.sha256(data).hexdigest()}
        if path.suffix.lower() == ".png":
            with Image.open(path) as image:
                image.verify()
            with Image.open(path) as image:
                row["image_size"] = list(image.size)
                image.load()
            row["review"] = "decoded-image-not-individual-visual-review"
        elif path.suffix.lower() in {".svg", ".icns"}:
            row["review"] = "indexed-art-not-individual-visual-review"
        else:
            row["review"] = "source-or-data-reviewed"
        result.append(row)
    serialized = "".join(json.dumps(row, sort_keys=True) + "\n" for row in result)
    if sys.argv[1:] == ["--check"]:
        if OUTPUT.read_text() != serialized:
            raise SystemExit("Active-file review differs from current files; reconcile before regenerating.")
    elif not sys.argv[1:]:
        OUTPUT.write_text(serialized)
    else:
        raise SystemExit("Usage: reconcile-active-files.py [--check]")
    print(json.dumps({"files": len(result), "review": dict(Counter(row["review"] for row in result)),
                      "scope": dict(Counter(reason for row in result for reason in row["scope"]))},
                     indent=2, sort_keys=True))


if __name__ == "__main__":
    main()
