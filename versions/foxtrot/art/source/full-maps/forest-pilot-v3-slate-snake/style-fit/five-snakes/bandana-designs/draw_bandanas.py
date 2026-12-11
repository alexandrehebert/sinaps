"""Author five original right-facing cloth cels, then stage a disposable review."""

import argparse
import json
from pathlib import Path
from shutil import copyfile

from PIL import Image, ImageDraw


ROOT = Path(__file__).resolve().parent
CEL = (145, 152)
# Polygons describe new cloth geometry in native cel coordinates. The
# wrap at each neck occupies the existing 145 × 152 px attachment plane.
DESIGNS = {
    "willow": {
        "label": "Willow / twin ribbons", "color": "#7b9ca5", "tip": [42, 98],
        "planes": [
            (1, [(72, 71), (56, 75), (47, 80), (28, 82), (32, 88), (49, 88), (60, 83), (72, 77)]),
            (3, [(31, 83), (46, 82), (53, 78), (63, 75), (65, 77), (56, 80), (48, 85), (33, 86)]),
            (1, [(73, 73), (60, 79), (57, 89), (41, 95), (40, 101), (48, 102), (64, 95), (75, 78)]),
            (2, [(71, 77), (65, 84), (60, 92), (44, 98), (44, 95), (58, 87), (61, 79)]),
            (0, [(60, 60), (67, 59), (81, 66), (94, 70), (107, 69), (109, 77),
                 (103, 84), (89, 84), (75, 79), (64, 75), (59, 71)]),
            (3, [(62, 60), (68, 61), (83, 68), (97, 72), (108, 71), (105, 76),
                 (96, 78), (81, 75), (70, 71), (61, 68)]),
            (2, [(61, 69), (69, 68), (75, 72), (74, 78), (69, 81), (62, 77)]),
            (4, [(63, 70), (69, 70), (72, 72), (70, 74), (64, 73)]),
        ],
    },
    "flint": {
        "label": "Flint / square bib", "color": "#b78447", "tip": [85, 105],
        "planes": [
            (0, [(59, 62), (66, 62), (84, 71), (109, 68), (110, 77), (103, 81),
                 (105, 96), (100, 101), (91, 107), (76, 107), (71, 102), (73, 84), (63, 78)]),
            (2, [(77, 76), (86, 80), (101, 75), (103, 96), (96, 101), (76, 104), (75, 98)]),
            (1, [(93, 80), (101, 77), (102, 96), (97, 100), (93, 100)]),
            (4, [(76, 98), (91, 98), (100, 94), (100, 97), (91, 101), (77, 102)]),
            (3, [(60, 62), (67, 63), (83, 71), (95, 73), (109, 70), (108, 75),
                 (98, 79), (84, 78), (71, 72), (62, 72)]),
            (1, [(61, 70), (68, 69), (73, 72), (72, 79), (66, 82), (59, 78)]),
            (3, [(61, 72), (66, 71), (69, 73), (66, 76), (61, 75)]),
        ],
    },
    "limestone": {
        "label": "Limestone / forked pennant", "color": "#779c8b", "tip": [79, 113],
        "planes": [
            (0, [(62, 63), (70, 61), (88, 69), (108, 69), (111, 76), (105, 82),
                 (106, 95), (101, 113), (97, 115), (90, 101), (85, 109),
                 (77, 117), (74, 113), (73, 98), (75, 82), (66, 77)]),
            (2, [(76, 79), (88, 81), (101, 77), (103, 87), (98, 109), (91, 96),
                 (81, 111), (77, 113), (76, 98)]),
            (1, [(88, 84), (102, 79), (103, 87), (98, 109), (94, 100), (95, 89)]),
            (4, [(78, 97), (82, 100), (85, 103), (82, 106), (77, 102)]),
            (3, [(63, 63), (69, 62), (89, 71), (107, 71), (106, 76),
                 (94, 79), (83, 77), (66, 72)]),
            (1, [(62, 70), (71, 69), (77, 75), (71, 81), (62, 78)]),
            (4, [(65, 71), (72, 71), (74, 74), (70, 76), (66, 75)]),
        ],
    },
    "bramble": {
        "label": "Bramble / diagonal sash", "color": "#baa58b", "tip": [49, 103],
        "planes": [
            (0, [(66, 70), (80, 74), (83, 81), (76, 86), (69, 87), (60, 102),
                 (48, 109), (40, 100), (41, 93), (53, 89), (58, 76)]),
            (2, [(67, 73), (75, 75), (77, 80), (67, 86), (59, 100),
                 (49, 105), (43, 98), (45, 94), (54, 92), (61, 78)]),
            (1, [(63, 82), (69, 80), (64, 90), (59, 100), (48, 105),
                 (47, 102), (56, 97)]),
            (0, [(58, 60), (66, 58), (83, 67), (95, 73), (111, 71), (112, 76),
                 (106, 83), (93, 87), (83, 84), (71, 76), (60, 74)]),
            (3, [(61, 60), (66, 60), (82, 69), (96, 75), (110, 73), (106, 78),
                 (98, 81), (89, 80), (77, 75), (61, 67)]),
            (2, [(62, 70), (69, 69), (77, 73), (77, 80), (69, 84), (60, 79)]),
            (4, [(63, 72), (68, 71), (74, 74), (72, 77), (66, 76)]),
        ],
    },
    "lichen": {
        "label": "Lichen / rolled kerchief", "color": "#aa6b60", "tip": [103, 102],
        "planes": [
            (0, [(61, 62), (71, 62), (87, 69), (107, 67), (113, 71), (112, 80),
                 (108, 84), (117, 92), (115, 100), (111, 103), (103, 107),
                 (92, 106), (81, 101), (76, 93), (76, 84), (67, 80), (61, 76)]),
            (2, [(77, 79), (89, 79), (106, 75), (106, 83), (114, 92), (113, 98),
                 (104, 103), (95, 103), (83, 98), (80, 90)]),
            (1, [(83, 89), (90, 92), (98, 98), (112, 93), (114, 97), (105, 103),
                 (95, 104), (86, 101), (81, 94)]),
            (4, [(87, 92), (94, 93), (99, 96), (108, 94), (110, 96),
                 (106, 98), (97, 100), (91, 98)]),
            (3, [(62, 62), (72, 63), (87, 71), (100, 72), (111, 69), (112, 73),
                 (108, 77), (98, 79), (87, 77), (74, 72), (63, 69)]),
            (1, [(59, 70), (67, 67), (75, 72), (77, 79), (72, 83), (64, 82), (58, 77)]),
            (4, [(61, 71), (67, 70), (72, 72), (70, 76), (64, 76)]),
        ],
    },
}


def draw_cel(design):
    # Author shade and alpha directly for the production dye shader. Its
    # neutral red of 128 multiplies the selected dye by one.
    tones = (66, 86, 110, 132, 153)
    low_res = Image.new("RGBA", (73, 76))
    brush = ImageDraw.Draw(low_res)
    for tone, points in design["planes"]:
        shade = tones[tone]
        brush.polygon([(x // 2, y // 2) for x, y in points], fill=(shade, shade, shade, 255))
    return low_res.resize((146, 152), Image.Resampling.NEAREST).crop((0, 0, *CEL))


def stage_preview(project):
    project = project.resolve()
    foxtrot = ROOT.parents[6]
    if project == foxtrot or foxtrot in project.parents or not (project / "review/native.tscn").is_file():
        raise ValueError("Pass a staged Foxtrot review project outside the source tree")
    review = project / "review"
    assets = review / "forest-cels"
    assets.mkdir(exist_ok=True)
    for name in DESIGNS:
        for layer in ("head", "body"):
            copyfile(ROOT.parent / "cels" / f"{name}-{layer}.png", assets / f"{name}-{layer}.png")
        copyfile(ROOT / "cels" / f"{name}-dye.png", assets / f"{name}-dye.png")
    fixture = (ROOT.parent / "rig-preview.gd.in").read_text()
    start = fixture.index("const DESIGN :=")
    end = fixture.index("\n\n\nfunc _run", start)
    colors = "\n".join(f'\t"{key}": Color("{item["color"]}"),' for key, item in DESIGNS.items())
    tips = "\n".join(f'\t"{key}": Vector2({item["tip"][0]}, {item["tip"][1]}),' for key, item in DESIGNS.items())
    fixture = fixture[:start] + f"const DESIGN := {{\n{colors}\n}}\nconst TIPS := {{\n{tips}\n}}" + fixture[end:]
    old = '\t\tsnake._dye.set_shader_parameter(&"bandana_color", DESIGN[key])'
    if fixture.count(old) != 1:
        raise ValueError("Stock pose fixture changed at the cloth attachment")
    fixture = fixture.replace(old, '''		var cloth := load(path + "-dye.png") as Texture2D
		if cloth == null or cloth.get_size() != head.get_size() or cloth.resource_path == CLOTH.resource_path:
			push_error("Rig preview failed: missing or incompatible original bandana " + key)
			return
		snake._bandana.texture = cloth
		snake._dye.set_shader_parameter(&"cloth_tip", TIPS[key])
		snake._dye.set_shader_parameter(&"bandana_color", DESIGN[key])
		print("LAYOUT:cloth_" + key + ":", JSON.stringify({
			"texture": cloth.resource_path, "size": [cloth.get_width(), cloth.get_height()],
			"tip": [TIPS[key].x, TIPS[key].y], "stock": cloth.resource_path == CLOTH.resource_path,
		}))''')
    fixture = fixture.replace("PASS: five Forest head fits, common legal rail and stock right bandana.",
                              "PASS: five original Forest bandanas on the common legal rail.")
    (review / "new-bandanas.gd").write_text(fixture)
    scene = review / "native.tscn"
    text = scene.read_text()
    for source in ("native.gd", "rig-preview.gd", "new-bandanas.gd"):
        text = text.replace("res://review/" + source, "res://review/new-bandanas.gd")
    scene.write_text(text)


def main(project):
    output = ROOT / "cels"
    output.mkdir(exist_ok=True)
    shapes = set()
    for name, design in DESIGNS.items():
        cloth = draw_cel(design)
        alpha = cloth.getchannel("A")
        assert alpha.getpixel(tuple(design["tip"])) == 255, name
        shapes.add(alpha.tobytes())
        cloth.save(output / f"{name}-dye.png")
    assert len(shapes) == len(DESIGNS)
    metadata = {key: {field: entry[field] for field in ("label", "color", "tip")}
                for key, entry in DESIGNS.items()}
    (output / "designs.json").write_text(json.dumps(metadata, indent=2) + "\n")
    if project is not None:
        stage_preview(project)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--project", type=Path)
    main(parser.parse_args().project)
