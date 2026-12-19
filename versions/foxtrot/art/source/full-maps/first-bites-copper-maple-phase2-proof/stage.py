"""Build a separate First Bites review project. Run with Foxtrot's Python."""
import argparse
from pathlib import Path
import shutil
from tempfile import TemporaryDirectory
from PIL import Image

HERE=Path(__file__).resolve().parent
PROJECT=HERE.parents[3]
SCENE='res://game/sluice/play/sluice_first_bites.tscn'

def build(destination):
    dest=destination.resolve()
    if dest.exists() or dest.is_relative_to(PROJECT):
        raise SystemExit('Choose a new folder outside the Foxtrot project.')
    dest.parent.mkdir(parents=True,exist_ok=True)
    with TemporaryDirectory(dir=dest.parent) as scratch:
        stage=Path(scratch)/'project';stage.mkdir()
        for name in ('game','debug','localization','tools/pages'):
            shutil.copytree(PROJECT/name,stage/name)
        for name in ('tools/Launch-foxtrot.command','tools/prepare-macos-app.py',
                     'tests/check_first_bites_routes.gd','tests/check_snake_motion.gd'):
            (stage/name).parent.mkdir(exist_ok=True)
            shutil.copy2(PROJECT/name,stage/name)
        proof=stage/'proof'
        shutil.copytree(HERE/'kit',proof,ignore=shutil.ignore_patterns('doors.png'))
        shutil.copy2(HERE/'prototype.gd',proof)
        project=(PROJECT/'project.godot').read_text()
        import re
        project=re.sub(r'^run/main_scene(?:\.foxtrot_player)?=.*$',lambda m:m[0].split('=')[0]+'="'+SCENE+'"',project,flags=re.M)
        project=project.replace('SINAPS Foxtrot','Foxtrot First Bites Layer Study')
        (stage/'project.godot').write_text(project+'\n[autoload]\nFirstBitesProof="*res://proof/prototype.gd"\n')
        presets=(PROJECT/'export_presets.cfg').read_text()
        presets=re.sub(r'(?m)^export_files=PackedStringArray\(.*\)$','export_files=PackedStringArray("'+SCENE+'")',presets)
        (stage/'export_presets.cfg').write_text(presets.replace('include_filter="','include_filter="proof/*,'))
        forage=stage/'game/sluice/art/forage'
        berry=Image.open(proof/'berries.png').convert('RGBA')
        cel=Image.new('RGBA',(96,96));cel.paste(berry,((96-berry.width)//2,6))
        for kind in ('idle','shadows'):
            sheet=Image.open(forage/f'sluice-forage-{kind}.png').convert('RGBA')
            paint=cel.copy()
            if kind=='shadows':
                paint=Image.new('RGBA',cel.size,'white');paint.putalpha(cel.getchannel('A'))
            sheet.paste(paint,(96,0));sheet.save(proof/f'forage-{kind}.png')
        game=stage/'game/sluice/play/sluice_game.gd'
        code=game.read_text()
        for kind in ('idle','shadows'):
            code=code.replace(f'res://game/sluice/art/forage/sluice-forage-{kind}.png',f'res://proof/forage-{kind}.png')
        game.write_text(code)
        stage.rename(dest)
    print(dest)

if __name__=='__main__':
    args=argparse.ArgumentParser(description=__doc__);args.add_argument('destination',type=Path)
    build(args.parse_args().destination)
