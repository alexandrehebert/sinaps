from pathlib import Path
import shutil,sys
D=Path(__file__).resolve().parent
dest=Path(sys.argv[1]);dest.mkdir(exist_ok=False,parents=True)
for folder in ('prefabs','sprites'):shutil.copytree(D/folder,dest/folder)
for name in ('study.gd','shade.gdshader'):shutil.copy2(D/name,dest/name)
fox=D.parents[3]
(dest/'tools').mkdir()
for name in ('Launch-foxtrot.command','prepare-macos-app.py'):shutil.copy2(fox/'tools'/name,dest/'tools'/name)
(dest/'game/startup').mkdir(parents=True);shutil.copy2(fox/'game/startup/sinaps.icns',dest/'game/startup/sinaps.icns')
(dest/'project.godot').write_text('''config_version=5
[application]
config/name="First Bites · maple threshold slice"
run/main_scene="res://prefabs/first-bites-slice.tscn"
[display]
window/size/viewport_width=782
window/size/viewport_height=266
window/stretch/mode="canvas_items"
[rendering]
renderer/rendering_method="gl_compatibility"
textures/canvas_textures/default_texture_filter=0
''')
(dest/'export_presets.cfg').write_text('''[preset.0]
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
