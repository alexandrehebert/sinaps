#!/usr/bin/env python3
"""Export the representative Epsilon Web scene with its pinned toolchain.

Install the release template listed in web-toolchain.json first. Downloads and
publishing are deliberately separate from this local build command.
"""

from __future__ import annotations

import argparse
import configparser
import gzip
import hashlib
import json
from pathlib import Path
import re
import shutil
import subprocess
import sys
import tempfile
from typing import Any


PROJECT = Path(__file__).resolve().parents[1]
TOOLCHAIN = Path(__file__).with_name("web-toolchain.json")
ERROR_LINE = re.compile(r"(?:SCRIPT ERROR:|\bERROR:|\bFAIL(?:ED)?\b)")
REQUIRED_OUTPUTS = ("index.html", "index.js", "index.wasm", "index.pck")
ALPHA_BORDER_SETTING = re.compile(
    rb"(?m)^(process/fix_alpha_border[ \t]*=[ \t]*)true(?=[ \t]*\r?$)"
)


class ExportError(RuntimeError):
    """The build cannot be accepted as a working Web export."""


def sha256(path: Path) -> str:
    digest = hashlib.sha256()
    with path.open("rb") as source:
        for block in iter(lambda: source.read(1024 * 1024), b""):
            digest.update(block)
    return digest.hexdigest()


def validate_version(output: str, expected: str) -> None:
    if expected not in output.splitlines():
        raise ExportError(f"Expected Godot {expected}; received {output.strip()!r}")


def validate_template(project: Path, toolchain: dict[str, Any]) -> Path:
    spec = toolchain["release_template"]
    template = project / spec["path"]
    if not template.is_file():
        raise ExportError(
            f"Missing matching Web template: {template}\n"
            f"Extract templates/web_nothreads_release.zip from {toolchain['template_archive']['url']}\n"
            f"Verify archive SHA-256: {toolchain['template_archive']['sha256']}"
        )
    actual = sha256(template)
    if actual != spec["sha256"]:
        raise ExportError(f"Web template SHA-256 mismatch: expected {spec['sha256']}, got {actual}")
    return template


def validate_preset(project: Path, toolchain: dict[str, Any]) -> None:
    config = configparser.ConfigParser(interpolation=None)
    config.read(project / "export_presets.cfg")
    section = next(
        (
            name
            for name in config.sections()
            if re.fullmatch(r"preset\.\d+", name)
            and config[name].get("name") == json.dumps(toolchain["preset"])
        ),
        None,
    )
    if section is None or config[section].get("platform") != '"Web"':
        raise ExportError(f"Missing Web preset {toolchain['preset']!r}")
    options = config[f"{section}.options"] if f"{section}.options" in config else {}
    if options.get("variant/thread_support") != "false":
        raise ExportError("Web proof must explicitly disable variant/thread_support")
    expected_path = "res://" + toolchain["release_template"]["path"]
    if options.get("custom_template/release") != json.dumps(expected_path):
        raise ExportError(f"Web proof must use pinned custom_template/release={expected_path}")


def run_engine(launcher: Path, arguments: list[str], log: Path) -> str:
    result = subprocess.run(
        [str(launcher), *arguments], capture_output=True, text=True, check=False
    )
    output = result.stdout + result.stderr
    log.write_text(output, encoding="utf-8")
    failures = ERROR_LINE.findall(output)
    if result.returncode != 0 or failures:
        tail = "\n".join(output.splitlines()[-30:])
        raise ExportError(f"Godot failed (exit {result.returncode}); see {log}\n{tail}")
    return result.stdout


def normalize_pixel_imports(project: Path) -> list[str]:
    """Keep imported export PNG pixels identical to their authored sources.

    Godot's alpha-border repair can change faint edge pixels as well as hidden
    RGB. Existing checkout metadata overrides project importer defaults, so fix
    that single setting after discovery without changing any other recipe byte.
    """
    changed = []
    for path in sorted((project / "art/exports").rglob("*.png.import")):
        if not path.is_file() or path.is_symlink():
            continue
        original = path.read_bytes()
        normalized = ALPHA_BORDER_SETTING.sub(rb"\1false", original)
        if normalized != original:
            path.write_bytes(normalized)
            changed.append(path.relative_to(project).as_posix())
    return changed


def artifact_report(directory: Path, toolchain: dict[str, Any]) -> dict[str, Any]:
    for name in REQUIRED_OUTPUTS:
        path = directory / name
        if not path.is_file() or path.stat().st_size == 0:
            raise ExportError(f"Export did not produce a nonempty {name}")
    artifacts = []
    for path in sorted(directory.iterdir()):
        if path.is_file() and path.suffix != ".log" and path.name != "build-report.json":
            artifacts.append(
                {
                    "path": path.name,
                    "bytes": path.stat().st_size,
                    "sha256": sha256(path),
                    "gzip_bytes": len(gzip.compress(path.read_bytes(), mtime=0)),
                }
            )
    return {
        "schema_version": 1,
        "engine_version": toolchain["engine_version"],
        "preset": toolchain["preset"],
        "release_template_sha256": toolchain["release_template"]["sha256"],
        "thread_support": False,
        "artifacts": artifacts,
        "total_bytes": sum(item["bytes"] for item in artifacts),
        "gzip_total_bytes": sum(item["gzip_bytes"] for item in artifacts),
        "gzip_note": "Deterministic gzip size estimates; hosting must enable compression.",
        "verification": "Export structure and toolchain only; browser and device checks are separate.",
    }


def export(project: Path, output: Path, toolchain: dict[str, Any]) -> dict[str, Any]:
    validate_template(project, toolchain)
    validate_preset(project, toolchain)
    launcher = project / "tools/godot.sh"
    output.parent.mkdir(parents=True, exist_ok=True)
    log_root = project / ".godot/web-export-logs"
    log_root.mkdir(parents=True, exist_ok=True)
    # Preserve diagnostics even when a failed staging directory is discarded.
    logs = Path(tempfile.mkdtemp(prefix="build-", dir=log_root))
    # Empty staging prevents stale files from disguising an unsuccessful export.
    with tempfile.TemporaryDirectory(prefix=".web-export-", dir=output.parent) as temp:
        stage = Path(temp)
        version = run_engine(launcher, ["--version"], logs / "version.log")
        validate_version(version, toolchain["engine_version"])
        common = ["--headless", "--path", str(project)]
        run_engine(launcher, [*common, "--import"], logs / "import.log")
        normalized = normalize_pixel_imports(project)
        if normalized:
            run_engine(launcher, [*common, "--import"], logs / "reimport.log")
        run_engine(
            launcher,
            [*common, "--export-release", toolchain["preset"], str(stage / "index.html")],
            logs / "export.log",
        )
        report = artifact_report(stage, toolchain)
        report["texture_import"] = {
            "process/fix_alpha_border": False,
            "normalized_count": len(normalized),
            "normalized_files": normalized,
        }
        (stage / "build-report.json").write_text(
            json.dumps(report, indent=2, sort_keys=True) + "\n", encoding="utf-8"
        )
        output.mkdir(parents=True, exist_ok=True)
        for path in stage.iterdir():
            shutil.copy2(path, output / path.name)
        for path in logs.iterdir():
            shutil.copy2(path, output / path.name)
    return report


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", type=Path, default=PROJECT / ".tools/web-proof-v1")
    args = parser.parse_args()
    toolchain = json.loads(TOOLCHAIN.read_text(encoding="utf-8"))
    try:
        report = export(PROJECT, args.output.resolve(), toolchain)
    except (ExportError, OSError, KeyError, ValueError) as error:
        print(f"Web export failed: {error}", file=sys.stderr)
        return 1
    print(
        f"PASS: {len(report['artifacts'])} Web files, {report['total_bytes']:,} bytes "
        f"({report['gzip_total_bytes']:,} estimated gzip bytes)\n"
        f"Build report: {args.output.resolve() / 'build-report.json'}"
    )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
