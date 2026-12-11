#!/usr/bin/env python3
"""Run the Foxtrot Godot checks and preserve their evidence."""

import argparse
import json
import os
from pathlib import Path
import re
import shutil
import signal
import subprocess
import tempfile


TOOLS = Path(__file__).resolve().parent
PROJECT = TOOLS.parent
LAUNCHER = TOOLS / "Launch-foxtrot.command"
GODOT_ERROR = re.compile(r"^\s*(?:SCRIPT ERROR|SHADER ERROR|ERROR):", re.MULTILINE)
SCRIPT_CHECKS = {
    "maple_composition": "PASS: Maple components preserve independent motion, anchors and gate travel.",
    "portal_traversal": "PASS: four-way steering into blue,",
    "biome_campaign": "PASS: Forest selection,",
    "forest_registration": "PASS: Forest artwork anchors and walkability match the five live campaign maps.",
    "map_layouts": "PASS: authored map rows, reset isolation and all three campaign export roots.",
    "first_bites_routes": "PASS: First Bites keeps fixed altars on restart and has a complete winning route.",
    "first_bites_greybox": "PASS: First Bites greybox switches presentation without changing the winning route.",
    "forest_greybox": "PASS: all five Forest greybox routes match the artwork presentation.",
    "forest_shell_independence": "PASS: all five diagnostic shells start without loading current-world artwork.",
    "forage_entrances": "PASS: biome forage pools, all 42 entrances and key reactions,",
    "frame_budget": "PASS: 59.94 Hz cadence,",
    "steering_corrections": "PASS: Foxtrot Game keyboard steering corrections and late wall turns.",
    "snake_motion": "PASS: quick glide, turn, growth, pause, cloth motion, and split snake meshes.",
    "bite_facings": "PASS: registered bite and chew faces, straight anticipation and two diagonal pickups.",
    "snake_personalities": "PASS: snake portraits, registered cels and selected artwork in all five Forest levels.",
    "debug_startup": "PASS: F5 splash follows wide and tall windows and opens Debug.",
}
RENDERED_CHECKS = {
    "maple_wind": "PASS: Maple crowns move while separate fallen leaves stay fixed.",
    "forest_greybox_rendering": "PASS: greybox grid and snake render at four window sizes and across portals.",
    "first_bites_foliage": "PASS: First Bites animates its own foreground sprites and draws them over Charlie.",
    "forest_section_depth": "PASS: one Forest snake passes both in front of and behind the same oak.",
    "portal_crossing_overlap": "PASS: Portal Crossing renders a split body, a clear river and a sealed amber exit.",
    "jade_galleries_foreground": "PASS: Jade Galleries foreground covers snake and food",
}


def run_check(output, name, arguments, *, rendered=False, pass_marker=None, timeout=120):
    log_path = output / f"{name}.log"
    command = [str(LAUNCHER), *arguments]
    environment = os.environ.copy()
    if rendered:
        command = [
            "xvfb-run", "-a", "-s", "-screen 0 1600x1200x24", str(LAUNCHER),
            "--display-driver", "x11", "--rendering-method", "gl_compatibility",
            "--audio-driver", "Dummy", *arguments,
        ]
        environment["LIBGL_ALWAYS_SOFTWARE"] = "1"
        environment["FOXTROT_VERIFY_FRAMES"] = str(output / name)
        (output / name).mkdir()

    with log_path.open("w", encoding="utf-8") as log:
        log.write(f"Check: {name}\nCommand: {command!r}\n\n")
        log.flush()
        try:
            process = subprocess.Popen(
                command, cwd=PROJECT, env=environment, stdout=log,
                stderr=subprocess.STDOUT, start_new_session=True,
            )
            try:
                code = process.wait(timeout=timeout)
                problem = f"exit status {code}" if code else None
            except subprocess.TimeoutExpired:
                os.killpg(process.pid, signal.SIGKILL)
                process.wait()
                problem = f"timed out after {timeout}s"
                print(problem, file=log)
        except OSError as error:
            problem = str(error)
            print(problem, file=log)

    log_text = log_path.read_text(encoding="utf-8", errors="replace")
    if problem is None and GODOT_ERROR.search(log_text):
        problem = "Godot error in log"
    if problem is None and pass_marker and pass_marker not in log_text:
        problem = "missing pass marker"
    if problem:
        print(f"FAIL {name} ({problem}). See {log_path}", flush=True)
    else:
        print(f"PASS {name}", flush=True)
    return problem is None


def record_browser_reports(output, reports):
    for number, path in enumerate(reports, start=1):
        report = json.loads(path.read_text(encoding="utf-8"))
        if not isinstance(report, dict) or report.get("status") not in {"PASS", "FAIL", "INCOMPLETE"}:
            raise ValueError(f"{path} is not a Foxtrot frame-budget report")
        for field in ("fps", "p99_ms", "max_ms", "over_18_ms"):
            if type(report.get(field)) not in (float, int):
                raise ValueError(f"{path} is missing a numeric {field}")
        destination = output / f"browser-frame-budget-{number}.json"
        destination.write_text(json.dumps(report, indent=2) + "\n", encoding="utf-8")
        print(
            f"Browser sample {report['status']} ({report.get('scene', 'unknown scene')}) "
            f"{report['fps']} FPS, p99 {report['p99_ms']} ms, max {report['max_ms']} ms, "
            f"{report['over_18_ms']} intervals over 18 ms. See {destination}",
            flush=True,
        )


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", type=Path, help="Create this directory for logs and failure frames.")
    parser.add_argument("--headless-only", action="store_true", help="Skip the rendered tests.")
    parser.add_argument(
        "--browser-report", action="append", type=Path, default=[],
        help="Record a browser frame-budget JSON sample. Repeat for multiple samples.",
    )
    args = parser.parse_args()
    if not args.headless_only and not all(shutil.which(tool) for tool in ("xvfb-run", "Xvfb", "xauth")):
        parser.error("Rendered checks require xvfb-run, Xvfb, and xauth. Use --headless-only for the scripted checks.")
    try:
        if args.output:
            output = args.output.resolve()
            output.mkdir(parents=True)
        else:
            output = Path(tempfile.mkdtemp(prefix="foxtrot-verify-"))
        print(f"Foxtrot evidence directory: {output}", flush=True)
        revision = subprocess.check_output(["git", "rev-parse", "HEAD"], cwd=PROJECT, text=True).strip()
        status = subprocess.check_output(
            ["git", "status", "--porcelain", "--", "."], cwd=PROJECT, text=True,
        )
        metadata = {
            "revision": revision,
            "foxtrot_worktree_dirty": bool(status),
            "rendered_requested": not args.headless_only,
        }
        (output / "run.json").write_text(json.dumps(metadata, indent=2) + "\n", encoding="utf-8")
        record_browser_reports(output, args.browser_report)
    except (OSError, ValueError, subprocess.CalledProcessError) as error:
        parser.exit(2, f"Could not prepare verification evidence: {error}\n")

    if not run_check(output, "import", ["--headless", "--editor", "--import", "--quit"], timeout=480):
        return 1

    passed = True
    for name, marker in SCRIPT_CHECKS.items():
        if not run_check(output, name, ["--headless", "--script", f"res://tests/check_{name}.gd"], pass_marker=marker):
            passed = False

    if args.headless_only:
        print("Rendered checks unverified (--headless-only).", flush=True)
    else:
        for name, marker in RENDERED_CHECKS.items():
            if not run_check(output, name, [f"res://tests/check_{name}.tscn"], rendered=True, pass_marker=marker):
                passed = False
    return 0 if passed else 1


if __name__ == "__main__":
    raise SystemExit(main())
