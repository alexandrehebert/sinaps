"""Stage a fresh standalone art-only project. No game scenes or previous candidates are imported."""
import shutil,sys
from pathlib import Path
D=Path(__file__).resolve().parent
target=Path(sys.argv[1]).resolve()
target.mkdir(exist_ok=False,parents=True)
for folder in ('sprites','prefabs'):shutil.copytree(D/folder,target/folder)
for p in [*D.glob('*.gd'),*D.glob('*.gdshader')]:shutil.copy2(p,target/p.name)
fox=D.parents[3]
(target/'tools').mkdir()
for name in ['Launch-foxtrot.command','prepare-macos-app.py']:shutil.copy2(fox/'tools'/name,target/'tools'/name)
(target/'game/startup').mkdir(parents=True)
shutil.copy2(fox/'game/startup/sinaps.icns',target/'game/startup/sinaps.icns')
(target/'project.godot').write_text('''config_version=5
[application]
config/name="Forest · drawn sprite study"
run/main_scene="res://prefabs/first-bites.tscn"
[display]
window/size/viewport_width=1460
window/size/viewport_height=888
[rendering]
renderer/rendering_method="gl_compatibility"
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
