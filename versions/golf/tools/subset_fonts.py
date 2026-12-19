"""Rebuild compact CJK fallback fonts after editing translations. See docs/LOCALIZATION.md."""
from pathlib import Path
from fontTools import subset

root = Path(__file__).resolve().parents[1]
folder = root / "localization"
for locale, region in [("ja", "jp"), ("ko", "kr"), ("zh_CN", "sc")]:
    text = (folder / (locale + ".po")).read_text() + (folder / "languages.gd").read_text()
    chars = "".join(sorted({c for c in text if ord(c) >= 0x2000}))
    subset.main([str(root / "build/fonts" / (region + ".otf")),
                 "--text=" + chars, "--no-hinting", "--layout-features=",
                 "--output-file=" + str(folder / "fonts" / (locale + ".otf"))])
