"""Stage into a new external project. Preserve the stock game and art-source trees."""
import shutil,subprocess,sys
from pathlib import Path
root=Path(__file__).resolve().parent
target=Path(sys.argv[1]).resolve()
# Reuse revision 03's exact forage atlas preparation and standalone game setup.
subprocess.run([sys.executable,str(root.parent/'revision-03/stage.py'),str(target)],check=True)
proof=target/'proof'
# This new staging area has one owner. Retain only its live forage dependencies.
for file in proof.iterdir():
    if file.is_file() and file.name not in ['forage-idle.png','forage-shadows.png']:file.unlink()
shutil.copytree(root/'kit',proof/'kit')
for name in ('kit.json','forest.gd','scene.gd','aperture.gdshader'):shutil.copy2(root/name,proof/name)
cfg=target/'project.godot'
cfg.write_text(cfg.read_text().replace('First Bites Painted Composition Review 03','First Bites Component Review 04'))
# All study foliage shares one wind phase. Avoid reserving a hardware
# instance-uniform slot per sprite for a parameter that never differs here.
wind=(target/'game/sluice/play/forest_plant_wind.gdshader').read_text()
(proof/'review_wind.gdshader').write_text(wind.replace('instance uniform float wind_phase','uniform float wind_phase'))
