"""Materialize a fresh standalone Godot project without importing into Foxtrot."""
import json,shutil,sys
from pathlib import Path
from PIL import Image
src=Path(__file__).resolve().parent
fox=src.parents[3]
target=Path(sys.argv[1]).resolve()
target.mkdir(exist_ok=False,parents=True)
for name in ('prefabs','assemblies'):
    dest=target/name;dest.mkdir()
    for p in (src/name).glob('*.tscn'):shutil.copy2(p,dest/p.name)
for script in ('mechanism.gd','hero.gd','verify.gd','foliage.gd'):
    shutil.copy2(src/script,target/script)
shutil.copy2(src.parent/'first-bites-copper-maple-phase2-proof/review/revision-04/aperture.gdshader',target/'aperture.gdshader')
wind=(fox/'game/sluice/play/forest_plant_wind.gdshader').read_text()
(target/'wind.gdshader').write_text(wind.replace('instance uniform float wind_phase','uniform float wind_phase'))
tex=target/'textures';tex.mkdir()
for k,p in json.loads((src/'manifest.json').read_text()).items():
    path=src/p['source']
    if p['region']:
        with Image.open(path) as im:im.crop(p['region']).save(tex/(k+'.png'))
    else:shutil.copy2(path,tex/(k+'.png'))
(target/'game/startup').mkdir(parents=True)
shutil.copy2(fox/'game/startup/sinaps.icns',target/'game/startup/sinaps.icns')
(target/'tools').mkdir()
for name in ('Launch-foxtrot.command','prepare-macos-app.py'):
    shutil.copy2(fox/'tools'/name,target/'tools'/name)
(target/'project.godot').write_text('''config_version=5
[application]
config/name="Forest component workbench"
run/main_scene="res://assemblies/first-bites.tscn"
[display]
window/size/viewport_width=1460
window/size/viewport_height=888
[rendering]
renderer/rendering_method="gl_compatibility"
textures/default_filters/use_nearest_mipmap_filter=false
textures/canvas_textures/default_texture_filter=0
''')
(target/'export_presets.cfg').write_text('''[preset.0]
name="Review"
platform="Web"
runnable=true
export_filter="all_resources"
include_filter=""
exclude_filter=""
export_path=""
[preset.0.options]
variant/thread_support=false
html/canvas_resize_policy=2
''')
