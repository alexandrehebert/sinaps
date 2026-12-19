"""Build a fresh isolated gameplay project. Copy the live actor/forage sources verbatim."""
from pathlib import Path
import sys,shutil,re
D=Path(__file__).resolve().parent;F=D.parents[3];S=D.parent/'forest-maple-slice-01'
T=Path(sys.argv[1]).resolve()
if T.is_relative_to(F):raise SystemExit('Use a new external staging directory')
T.mkdir(exist_ok=False,parents=True)
for folder in ['game','debug','localization','tools/pages']:shutil.copytree(F/folder,T/folder)
for n in ['Launch-foxtrot.command','prepare-macos-app.py']:shutil.copy2(F/'tools'/n,T/'tools'/n)
for folder in ('sprites','prefabs'):
    shutil.copytree(S/folder,T/folder);shutil.copytree(D/folder,T/folder,dirs_exist_ok=True)
for n in ['shade.gdshader','study.gd']:shutil.copy2(S/n,T/n)
for n in ['forest_map.gd','shutter.gdshader','install.gd','inspect.gd']:shutil.copy2(D/n,T/n)
scene='res://game/sluice/play/sluice_first_bites.tscn'
config=re.sub(r'(?m)^(run/main_scene(?:\.foxtrot_player)?)=.*$',lambda m:f'{m[1]}="{scene}"',(F/'project.godot').read_text())
(T/'project.godot').write_text(config.replace('SINAPS Foxtrot','First Bites Maple Review')+'\n[autoload]\nMapReview="*res://install.gd"\nReviewCapture="*res://inspect.gd"\n')
export=re.sub(r'(?m)^export_files=PackedStringArray\(.*\)$','export_files=PackedStringArray("'+scene+'","res://prefabs/first-bites-map.tscn")',(F/'export_presets.cfg').read_text())
(T/'export_presets.cfg').write_text(export)
