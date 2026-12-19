"""Check the singular gettext catalogs and collect messages used before Godot loads."""
import ast
from pathlib import Path
import re

ROOT = Path(__file__).resolve().parents[1]
LOADER = ("Install", "Tap Share, then Add to Home Screen.", "Back",
          "Game download", "Loading…", "Loading %d%%", "Starting…", "Try again",
          "Could not check the latest release.", "Invalid release information.",
          "The update is still publishing. Try again shortly.", "Could not download the game.",
          "Your browser needs %s", "Could not start SINAPS.")


def read_po(path):
    result = {}
    for entry in re.split(r"\n\s*\n", path.read_text(encoding="utf-8").strip()):
        lines = [line for line in entry.splitlines() if not line.startswith("#")]
        if not lines:
            continue
        if "#, fuzzy" in entry:
            raise ValueError(f"{path}: unresolved translation")
        split = next(i for i, line in enumerate(lines) if line.startswith("msgstr "))
        key = ast.literal_eval(" ".join(lines[:split])[6:])
        value = ast.literal_eval(" ".join(lines[split:])[7:])
        if not key:
            if "Language: " + path.stem + "\n" not in value:
                raise ValueError(f"{path}: incorrect language")
            continue
        if not value or key in result or re.findall(r"%[ds%]", key) != re.findall(r"%[ds%]", value):
            raise ValueError(f"{path}: check translation and placeholders for {key}")
        result[key] = value
    return result


def loader_messages():
    catalogs = {p.stem: read_po(p) for p in sorted((ROOT / "localization").glob("*.po"))}
    expected = catalogs["en"].keys()
    project = (ROOT / "project.godot").read_text()
    for locale, catalog in catalogs.items():
        if expected != catalog.keys() or f"localization/{locale}.po" not in project:
            raise ValueError(f"Check {locale} registration and keys: {expected ^ catalog.keys()}")
    for file in ("ui/hud.gd", "ui/landing.gd", "ui/result.gd", "levels/catalog.gd", "levels/classic.gd"):
        for key in re.findall(r'(?:tr\(|"(?:title|hint)": )"([^"]+)"', (ROOT / file).read_text()):
            if key not in expected:
                raise ValueError(f"{file}: missing translation for {key}")
    return {code: {k: labels[k] for k in LOADER} for code, labels in catalogs.items()}


if __name__ == "__main__":
    print(f"Checked {len(loader_messages())} catalogs")
