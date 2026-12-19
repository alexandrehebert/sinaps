"""Stage in a new external destination, using the preserved proof as the baseline."""
from pathlib import Path
import sys, subprocess, shutil
from PIL import Image
root=Path(__file__).resolve().parent
baseline=root.parents[1]
def install(target):
    proof=target/'proof'
    for png in (root/'kit').glob('*.png'): shutil.copy2(png,proof/png.name)
    shutil.copy2(root/'revision.gd',proof)
    cfg=target/'project.godot'
    cfg.write_text(cfg.read_text().replace('res://proof/prototype.gd','res://proof/revision.gd').replace('Foxtrot First Bites Layer Study','First Bites Registration Review 02'))
    for key in ('idle','shadows'):
        path=proof/f'forage-{key}.png'
        atlas=Image.open(path).convert('RGBA')
        for ix in range(3):
            box=(ix*96,0,(ix+1)*96,96)
            cel=atlas.crop(box)
            # Use visible color bounds as the ground contact for both sprite and shadow.
            ref=Image.open(proof/'forage-idle.png').crop(box) if key=='idle' else cel
            trimmed=cel.crop(ref.getbbox())
            clean=Image.new('RGBA',(96,96))
            clean.paste(trimmed,((96-trimmed.width)//2,66-trimmed.height))
            atlas.paste(clean,box)
        atlas.save(path)
if __name__=='__main__':
    target=Path(sys.argv[1]).resolve()
    subprocess.run([sys.executable,str(baseline/'stage.py'),str(target)],check=True)
    install(target)
