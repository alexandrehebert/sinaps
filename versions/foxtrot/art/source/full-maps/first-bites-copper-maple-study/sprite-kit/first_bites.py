"""Generate an isolated, playable First Bites project from registered kit parts."""
import argparse
from pathlib import Path
import re
import shutil
from tempfile import TemporaryDirectory

from PIL import Image, ImageOps
from build import HERE, PROJECT, NEAREST
from copper_paint import build_character
from painting_kit import run as install_painting

MAPLE = Path("debug/sluice/autumn/maple")
SCENE = "res://game/sluice/play/sluice_first_bites.tscn"
# Each source is fitted uniformly to the registered component's native canvas.
FAMILIES = {
    "forest": {
        "crown-crimson": "crown_crimson", "crown-copper": "crown_copper", "trunk": "trunk_curl trunk_elder",
        "root": "root_east root_west", "fern": "fern", "grass": "tuft", "bush": "bush",
        "moss-block": "block", "boulder": "boulder", "leaf-scarlet": "scarlet",
        "leaf-amber": "tangerine honey curled"},
    "woodland": {
        "wine-crown": "crown_garnet", "honey-crown": "crown_gold crown_amber", "rust-bough": "crown_rust",
        "fork-trunk": "trunk_fork", "lean-trunk": "trunk_lean", "root-runner": "root_runner root_tip",
        "sapling": "sapling", "broken-column": "column", "stone-tablet": "tablet",
        "bracken": "bracken frond fan", "sedge": "sedge", "moss-log": "giant_collar"},
    "gate": {
        "buttress-east": "giant_east post_right", "buttress-west": "giant_west post_left",
        "moss": "moss_east moss_west moss_post", "panel-left": "panel_left",
        "panel-right": "panel_right", "ring": "ring_left ring_right", "beam": "beam roof",
        "arch": "arch", "offering-stone": "dais plinth terrace"},
}
SOURCES = {target: HERE/family/(name+".png") for family,group in FAMILIES.items()
           for name,targets in group.items() for target in targets.split()}


def fitted(path, size, name):
    source = Image.open(path).convert("RGBA")
    if name in ("root_east","moss_east"):
        source = ImageOps.mirror(source)
    image = Image.new("RGBA",size)
    fit = ImageOps.contain(source,size,NEAREST)
    x = (size[0]-fit.width)//2
    image.alpha_composite(fit,(x,size[1]-fit.height))
    return image


def shadow_resource(size):
    return f'''[gd_resource type="GradientTexture2D" format=3]

[sub_resource type="Gradient" id="ink"]
offsets = PackedFloat32Array(0, 0.55, 1)
colors = PackedColorArray(0.12, 0.07, 0.09, 0.54, 0.15, 0.08, 0.10, 0.32, 0.15, 0.08, 0.10, 0)

[resource]
gradient = SubResource("ink")
width = {size[0]}
height = {size[1]}
fill = 1
fill_from = Vector2(0.5, 0.5)
fill_to = Vector2(1, 0.5)
'''


def scenery(dest):
    scene_root = dest/MAPLE
    sprites = scene_root/"sprites"
    copper = sprites/"copper"
    copper.mkdir()
    dependencies = [scene_root/"first_bites.tscn"]
    seen = set()
    textures = set()
    while dependencies:
        scene = dependencies.pop()
        if scene in seen:
            continue
        seen.add(scene)
        source = scene.read_text()
        for ref in re.findall(r'path="res://([^"]+)"', source):
            path = dest/ref
            if path.suffix == ".tscn":
                dependencies.append(path)
            elif path.suffix == ".png" and path.parent == sprites:
                textures.add(path)
                replacement = path.stem+".tres" if path.name.startswith("shade_") else path.name
                source = source.replace(ref,str(Path(ref).parent/"copper"/replacement))
        scene.write_text(source)
    for target in sorted(textures):
        size = Image.open(target).size
        if target.stem.startswith("shade_"):
            (copper/(target.stem+".tres")).write_text(shadow_resource(size))
        else:
            sprite = fitted(SOURCES[target.stem],size,target.stem)
            if target.stem == "giant_collar":
                # Keep the complete crown beam above the 124 x 132 clear passage.
                sprite = Image.new("RGBA",size)
                beam = ImageOps.contain(Image.open(SOURCES[target.stem]),(size[0],148),NEAREST)
                sprite.alpha_composite(beam,((size[0]-beam.width)//2,148-beam.height))
            sprite.save(copper/target.name)
    # Stamp the leaf crest over the fixed stone arch at the keystone.
    arch = Image.open(copper/"arch.png").convert("RGBA")
    crest = Image.open(HERE/"gate/crest.png").convert("RGBA")
    bounds = arch.getbbox()
    arch.alpha_composite(crest,((arch.width-crest.width)//2,bounds[1]))
    arch.save(copper/"arch.png")
    tile = Image.open(HERE/"terrain/umber-soil.png")
    floor = Image.new("RGB",Image.open(sprites/"soil.png").size)
    for y in range(0,floor.height,tile.height):
        for x in range(0,floor.width,tile.width):
            floor.paste(tile,(x,y))
    floor.save(sprites/"soil.png")
    # Reuse the registered layout and its weather, gate and Y-sort owners.
    # Additional flowers live at fixed out-of-bounds forest feet.
    scene = scene_root/"first_bites.tscn"
    content = scene.read_text()
    content = content.replace('[node name="MapleSanctuary"', '[ext_resource type="Texture2D" path="res://debug/sluice/autumn/maple/sprites/copper_flowers.png" id="flowers"]\n\n[node name="MapleSanctuary"', 1)
    shutil.copyfile(HERE/"forest/flowers.png",sprites/"copper_flowers.png")
    for i,(x,y) in enumerate([(-78,145),(-104,481),(878,268),(936,520)]):
        content += f'\n[node name="CopperFlowers{i}" type="Sprite2D" parent="Grounded/Woodland"]\ntexture = ExtResource("flowers")\nposition = Vector2({x}, {y})\n'
    scene.write_text(content)
    # The wind system reads airborne leaf art from a separate atlas.
    forest = dest/"debug/sluice/autumn/forest.gd"
    source = forest.read_text()
    line = 'leaf.texture = Atlas.get_piece("red-leaf" if index%2 == 0 else "gold-leaf")'
    assert source.count(line)==1
    source = source.replace(line, '''leaf.texture = preload("res://debug/sluice/autumn/maple/sprites/copper/scarlet.png") if index%2 == 0 else preload("res://debug/sluice/autumn/maple/sprites/copper/honey.png")''')
    forest.write_text(source)


def actors(dest):
    art = dest/"game/sluice/art"
    folder = art/"forage"
    idle = Image.open(folder/"sluice-forage-idle.png").convert("RGBA")
    shadows = Image.open(folder/"sluice-forage-shadows.png").convert("RGBA")
    for i,name in enumerate(["crabapple","berries","pear"]):
        cel = Image.open(HERE/"forage"/(name+".png")).convert("RGBA")
        idle.paste(cel,(i*96,0))
        shade = Image.new("RGBA",cel.size,"white")
        shade.putalpha(cel.getchannel("A"))
        shadows.paste(shade,(i*96,0))
    idle.save(folder/"sluice-forage-idle.png")
    shadows.save(folder/"sluice-forage-shadows.png")


def build(dest):
    dest = dest.resolve()
    if dest.exists() or (dest.is_relative_to(PROJECT) and dest.parent != PROJECT/".godot/copper-maple"):
        raise SystemExit("Choose a new destination outside the Foxtrot source project.")
    dest.parent.mkdir(parents=True,exist_ok=True)
    with TemporaryDirectory(dir=dest.parent) as scratch:
        stage = Path(scratch)/"project"
        stage.mkdir()
        for name in ("game","debug","localization"):
            shutil.copytree(PROJECT/name,stage/name)
        for name in ("tools/Launch-foxtrot.command","tools/prepare-macos-app.py",
                     "tests/check_first_bites_routes.gd","tests/check_maple_composition.gd"):
            (stage/name).parent.mkdir(exist_ok=True)
            shutil.copy2(PROJECT/name,stage/name)
        shutil.copy2(HERE/"export_expression_bank.gd",stage/"tests")
        shutil.copy2(HERE/"check_painting.gd",stage/"tests")
        shutil.copy2(PROJECT/"export_presets.cfg",stage)
        shutil.copytree(PROJECT/"tools/pages",stage/"tools/pages")
        project = (PROJECT/"project.godot").read_text()
        project = project.replace("res://debug/sluice/debug_startup.tscn",SCENE)
        project = project.replace('run/main_scene.foxtrot_player="res://game/startup/bandana/bandana_landing.tscn"',f'run/main_scene.foxtrot_player="{SCENE}"')
        (stage/"project.godot").write_text(project.replace("SINAPS Foxtrot","SINAPS Copper Maple Study"))
        scenery(stage)
        actors(stage)
        build_character(stage)
        install_painting(stage)
        # First Bites fruit already owns its perimeter. Godot's default CanvasGroup
        # composites the painted cels without adding the shared two-band forage effect.
        game = stage/"game/sluice/play/sluice_game.gd"
        code = game.read_text().replace("func _setup_placed_food() -> void:",
            "func _setup_placed_food() -> void:\n\tif session.intro_level == Session.IntroLevel.FORAGE:\n\t\t_forage.get_parent().material = null")
        game.write_text(code)
        snake = stage/"game/sluice/play/session_snake.gd"
        code = snake.read_text().replace('_body_ink.set_shader_parameter("source_body_ink", true)',
            '_body_ink.set_shader_parameter("copper_single_edge", true)').replace(
            '_head_ink.set_shader_parameter("ink_skin", true)','_head_ink.set_shader_parameter("raw_skin", true)').replace(
            '_head_ink.set_shader_parameter("raw_skin", defeated)','_head_ink.set_shader_parameter("raw_skin", true)')
        snake.write_text(code)
        shader = stage/"game/sluice/presentation/materials/sluice_outline.gdshader"
        code = shader.read_text().replace("uniform bool source_body_ink", "uniform bool copper_single_edge = false;\nuniform bool source_body_ink")
        marker = "} else if (source_body_ink) {"
        code = code.replace(marker, """} else if (copper_single_edge) {
        if (painted.a >= painted_threshold) {
            COLOR *= vec4(painted.rgb / max(painted.a, 0.0001), painted.a);
        } else {
            vec4 n = textureLod(group_texture, SCREEN_UV + x, 0.0);
            n = max(n, textureLod(group_texture, SCREEN_UV - x, 0.0));
            n = max(n, textureLod(group_texture, SCREEN_UV + y, 0.0));
            n = max(n, textureLod(group_texture, SCREEN_UV - y, 0.0));
            COLOR *= adjacent > 0.0 && max(max(n.r,n.g),n.b) > 0.24 ? ink : vec4(0.0);
        }
    """ + marker)
        shader.write_text(code)
        shutil.copy2(HERE/"copper_hud.gdshader",stage/"game/sluice/play/hud_glass.gdshader")
        shell=stage/"game/sluice/play/sluice_game_shell.tscn"
        layout=shell.read_text().replace('[node name="FoxtrotShell"', '''[sub_resource type="StyleBoxFlat" id="CopperReadout"]
bg_color = Color(0.18, 0.07, 0.08, 0.68)
expand_margin_left = 4.0
expand_margin_right = 4.0

[sub_resource type="FontVariation" id="CopperType"]
variation_embolden = 0.65

[node name="FoxtrotShell"''')
        for name in ("Title","Score","Version","FrameRate","Caption","Status"):
            layout=re.sub(r'(\[node name="'+name+r'" type="Label"[^\n]*\]\n)',r'\1theme_override_styles/normal = SubResource("CopperReadout")\ntheme_override_fonts/font = SubResource("CopperType")\n',layout)
        shell.write_text(layout)
        stage.rename(dest)
    print(dest/"project.godot")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("destination", type=Path)
    build(parser.parse_args().destination)
