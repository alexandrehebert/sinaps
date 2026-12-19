# SINAPS localization

Open Pause → Settings → Language or press **L**. Select a language by name or use the arrows and Enter. Automatic matches the browser or operating system by language, including French for fr-CA, Brazilian Portuguese for pt and Simplified Chinese for zh. Unsupported languages use English. Your choice applies immediately and is saved in the local profile. The packaged Web loader mirrors the choice in local storage so the first frame can use it before Godot starts.

## Editing

Each locale has a [gettext PO file](../localization/) with the same English message IDs. The [English catalog](../localization/en.po) is the reference. Keep UTF-8 encoding, the Language header and any %d, %s and %% placeholders. Use singular entries for the current checker. Translate level titles and failure reasons at draw time. Keep the original strings in level definitions, saves, tests and recordings so a language change cannot invalidate progress. Developer diagnostics stay in English.

To add a language, register its PO file in [project.godot](../project.godot), add its native name in [languages.gd](../localization/languages.gd), check the numeric separator in the HUD, and extend the browser check. Run `python3 tools/catalogs.py` from this version directory. The Web build injects a small set of startup messages from the same files via [catalogs.py](../tools/catalogs.py). Always package with `tools/web` for localized loading text. Raw editor Web exports and the JavaScript-disabled browser notice use English during startup.

## Font coverage

The included [font subsets](../localization/fonts/) are derived from Noto Sans CJK Regular 2.004, © 2014–2021 Adobe, under the [SIL Open Font License 1.1](../localization/fonts/OFL.txt). Full sources are [Japanese](https://github.com/notofonts/noto-cjk/blob/main/Sans/OTF/Japanese/NotoSansCJKjp-Regular.otf), [Korean](https://github.com/notofonts/noto-cjk/blob/main/Sans/OTF/Korean/NotoSansCJKkr-Regular.otf) and [Simplified Chinese](https://github.com/notofonts/noto-cjk/blob/main/Sans/OTF/SimplifiedChinese/NotoSansCJKsc-Regular.otf). The bundled subsets are sufficient for normal builds. To refresh after editing those translations, put the source files in `build/fonts` as `jp.otf`, `kr.otf` and `sc.otf`. With FontTools installed, run `python3 tools/subset_fonts.py`, then rebuild. The game prioritizes the chosen language’s glyph forms.

## Verification

Run `tools/check` for catalog parity, placeholders, automatic fallback, live language selection, profile stability and gameplay. With `tools/web --serve` running and Playwright available, run `node tools/check-languages.cjs`. The script uses an isolated browser profile. It checks French Canadian detection, all twelve options, the saved Chinese setting after reload, and Automatic. Inspect the portrait and landscape captures under `build/review/lang-*` for clipped labels or missing glyphs. Match engine and template versions for the exported ICU data.
