#!/usr/bin/env python3
"""Rebuild the Web proof from a cache-free source copy, without publishing it.

This is a selected source copy rather than a Git clean checkout. The copy starts
without .godot, PNG import metadata, source art, previews or editor caches. It
uses the verified release template and the exact original Godot executable.
"""

from __future__ import annotations

import configparser
import fnmatch
import json
import os
from pathlib import Path
import re
import shutil
import sys

import export_web


PROJECT = Path(__file__).resolve().parents[1]
CLEAN_SOURCE = PROJECT / ".tools/clean-web-proof-v1"
CLEAN_OUTPUT = PROJECT / ".tools/web-clean-proof-v1"
NORMAL_OUTPUT = PROJECT / ".tools/web-proof-v1"
REPORT = PROJECT / "art/previews/round-19-web-proof/v1/clean-rebuild-report.json"
EXPLICIT_INPUTS = {
    "project.godot",
    "export_presets.cfg",
    "localization/fr.po",
    "tools/godot.sh",
    "tools/export_web.py",
    "tools/web-toolchain.json",
}


def preset_inputs(project: Path, preset: str) -> tuple[list[str], list[str], list[str]]:
    config = configparser.ConfigParser(interpolation=None)
    config.read(project / "export_presets.cfg")
    section_name = next(
        name
        for name in config.sections()
        if not name.endswith(".options") and config[name].get("name") == json.dumps(preset)
    )
    section = config[section_name]
    # Godot's wildcard matching allows * to span directories, as fnmatch does.
    def read_filters(key: str) -> list[str]:
        return [part.strip() for part in json.loads(section.get(key, '""')).split(",") if part.strip()]

    files = re.findall(r'"res://([^\"]+)"', section.get("export_files", ""))
    shell = json.loads(config[f"{section_name}.options"].get("html/custom_html_shell", '""'))
    if not shell.startswith("res://"):
        raise export_web.ExportError("Clean source proof requires a project-local custom HTML shell")
    files.append(shell.removeprefix("res://"))
    return read_filters("include_filter"), read_filters("exclude_filter"), files


def source_inputs(project: Path, preset: str) -> list[Path]:
    include, exclude, explicit = preset_inputs(project, preset)
    selected = {project / relative for relative in EXPLICIT_INPUTS}
    selected.update(project / relative for relative in explicit)
    for directory in ("presentation", "data", "art/exports"):
        for path in (project / directory).rglob("*"):
            if not path.is_file() or path.name.endswith(".import"):
                continue
            relative = path.relative_to(project).as_posix()
            if any(fnmatch.fnmatchcase(relative, pattern) for pattern in include) and not any(
                fnmatch.fnmatchcase(relative, pattern) for pattern in exclude
            ):
                selected.add(path)
    missing = [str(path) for path in selected if not path.is_file()]
    if missing:
        raise export_web.ExportError("Missing source inputs: " + ", ".join(missing))
    return sorted(selected)


def resolve_engine(project: Path) -> Path:
    configured = os.environ.get("GODOT_BIN")
    candidates = [
        Path(configured).expanduser() if configured else None,
        Path(shutil.which("godot")) if shutil.which("godot") else None,
        project / ".tools/Godot.app/Contents/MacOS/Godot",
        Path("/Applications/Godot.app/Contents/MacOS/Godot"),
    ]
    for path in candidates:
        if path is not None and path.is_file() and os.access(path, os.X_OK):
            return path.resolve()
    raise export_web.ExportError("Cannot resolve original Godot executable; set GODOT_BIN")


def verified_payload(directory: Path) -> dict:
    report = json.loads((directory / "build-report.json").read_text(encoding="utf-8"))
    for artifact in report["artifacts"]:
        path = directory / artifact["path"]
        if path.stat().st_size != artifact["bytes"] or export_web.sha256(path) != artifact["sha256"]:
            raise export_web.ExportError(f"Build report does not match current payload: {path}")
    return report


def compare_payloads(normal: dict, clean: dict) -> list[dict]:
    normal_files = {item["path"]: item for item in normal["artifacts"]}
    clean_files = {item["path"]: item for item in clean["artifacts"]}
    comparisons = []
    for name in sorted(normal_files.keys() | clean_files.keys()):
        old = normal_files.get(name, {})
        new = clean_files.get(name, {})
        comparisons.append(
            {
                "path": name,
                "normal_bytes": old.get("bytes"),
                "clean_bytes": new.get("bytes"),
                "normal_sha256": old.get("sha256"),
                "clean_sha256": new.get("sha256"),
                "identical": bool(old and new and old["bytes"] == new["bytes"] and old["sha256"] == new["sha256"]),
            }
        )
    return comparisons


def rebuild() -> dict:
    toolchain = json.loads(export_web.TOOLCHAIN.read_text(encoding="utf-8"))
    normal = verified_payload(NORMAL_OUTPUT)
    template = export_web.validate_template(PROJECT, toolchain)
    engine = resolve_engine(PROJECT)
    inputs = source_inputs(PROJECT, toolchain["preset"])
    # This fixed, generated scratch directory belongs to this helper. Replacing
    # it guarantees a second run also starts without caches from its first run.
    if CLEAN_SOURCE.exists():
        shutil.rmtree(CLEAN_SOURCE)
    CLEAN_SOURCE.mkdir(parents=True)
    sources = []
    for source in inputs:
        relative = source.relative_to(PROJECT)
        destination = CLEAN_SOURCE / relative
        destination.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(source, destination)
        sources.append(
            {"path": relative.as_posix(), "bytes": destination.stat().st_size, "sha256": export_web.sha256(destination)}
        )
    before_import = {
        "godot_cache_present": (CLEAN_SOURCE / ".godot").exists(),
        "import_metadata_file_count": sum(1 for _ in CLEAN_SOURCE.rglob("*.import")),
        "source_art_present": (CLEAN_SOURCE / "art/source").exists(),
        "preview_directory_present": (CLEAN_SOURCE / "art/previews").exists(),
    }
    if any(before_import.values()):
        raise export_web.ExportError("Cache-free source copy unexpectedly contains excluded inputs")
    copied_template = CLEAN_SOURCE / toolchain["release_template"]["path"]
    copied_template.parent.mkdir(parents=True, exist_ok=True)
    shutil.copy2(template, copied_template)
    export_web.validate_template(CLEAN_SOURCE, toolchain)
    previous_engine = os.environ.get("GODOT_BIN")
    os.environ["GODOT_BIN"] = str(engine)
    try:
        clean = export_web.export(CLEAN_SOURCE, CLEAN_OUTPUT, toolchain)
    finally:
        if previous_engine is None:
            os.environ.pop("GODOT_BIN", None)
        else:
            os.environ["GODOT_BIN"] = previous_engine
    comparisons = compare_payloads(normal, clean)
    same = sum(item["identical"] for item in comparisons)
    changed_inputs = [
        item["path"]
        for item in sources
        if not (PROJECT / item["path"]).is_file() or export_web.sha256(PROJECT / item["path"]) != item["sha256"]
    ]
    result = {
        "schema_version": 1,
        "method": "Cache-free selected source copy; this is not a Git clean checkout.",
        "source_directory": CLEAN_SOURCE.relative_to(PROJECT).as_posix(),
        "source_file_count": len(sources),
        "source_files": sources,
        "before_import": before_import,
        "template_sha256": export_web.sha256(copied_template),
        "engine_version": clean["engine_version"],
        "normal_output_directory": NORMAL_OUTPUT.relative_to(PROJECT).as_posix(),
        "clean_output_directory": CLEAN_OUTPUT.relative_to(PROJECT).as_posix(),
        "normal_total_bytes": normal["total_bytes"],
        "clean_total_bytes": clean["total_bytes"],
        "clean_texture_import": clean["texture_import"],
        "artifact_comparison": comparisons,
        "all_payload_files_identical": same == len(comparisons),
        "source_inputs_changed_during_build": changed_inputs,
        "outcome": (
            f"Export succeeded from a cache-free source copy. {same}/{len(comparisons)} payload files are byte-identical "
            "to the normal proof; differing generated identifiers may affect packed files. Browser and real-device checks are separate."
        ),
    }
    REPORT.parent.mkdir(parents=True, exist_ok=True)
    REPORT.write_text(json.dumps(result, indent=2, sort_keys=True) + "\n", encoding="utf-8")
    return result


def main() -> int:
    try:
        result = rebuild()
    except (export_web.ExportError, OSError, KeyError, ValueError, StopIteration) as error:
        print(f"Cache-free Web rebuild failed: {error}", file=sys.stderr)
        return 1
    print(f"PASS: {result['source_file_count']} source files, {result['clean_total_bytes']:,} output bytes\n{result['outcome']}\nReport: {REPORT}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
