"""Build a separate, fresh First Bites project from the preserved feasibility stager."""
import sys,subprocess,shutil
from pathlib import Path
from PIL import Image
root=Path(__file__).resolve().parent
dest=Path(sys.argv[1]).resolve()
subprocess.run([sys.executable,str(root.parents[1]/'stage.py'),str(dest)],check=True)
proof=dest/'proof'
for path in (root/'kit').glob('*.png'):shutil.copy2(path,proof/path.name)
for name in ('scene.gd','placements.json'):shutil.copy2(root/name,proof/name)
cfg=dest/'project.godot'
cfg.write_text(cfg.read_text().replace('res://proof/prototype.gd','res://proof/scene.gd').replace('Foxtrot First Bites Layer Study','First Bites Painted Composition Review 03'))
# Align food by its visible center and foot on the painted slab. The engine
# uses the same atlas for per-section cover and a separate matching shadow atlas.
for mode in ('idle','shadows'):
    path=proof/f'forage-{mode}.png'
    atlas=Image.open(path).convert('RGBA')
    for i in range(3):
        box=(i*96,0,(i+1)*96,96)
        source=Image.open(proof/'painted-berries.png').convert('RGBA') if i==1 else atlas.crop(box)
        source=source.crop(source.getbbox())
        if i==1 and mode=='shadows':
            shadow=Image.new('RGBA',source.size,'white')
            shadow.putalpha(source.getchannel('A'))
            source=shadow
        cel=Image.new('RGBA',(96,96))
        cel.paste(source,((96-source.width)//2,70-source.height))
        atlas.paste(cel,box)
    atlas.save(path)
