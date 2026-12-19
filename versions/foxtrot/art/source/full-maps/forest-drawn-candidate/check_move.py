"""Check the native Godot relocation captures against the completely vacated frame."""
import json
from pathlib import Path
import numpy as np
from PIL import Image
R=Path(__file__).resolve().parent/'review'
images=[Image.open(R/(k+'.png')).convert('RGB') for k in ('lab-from','lab-to','lab-vacated')]
a,b,empty=[np.asarray(im) for im in images]
old=np.any(a!=empty,axis=2);new=np.any(b!=empty,axis=2)
assert old.any() and new.any() and not (old&new).any()
assert (a[new]==empty[new]).all() and (b[old]==empty[old]).all()
# A single native translation must explain every changed silhouette pixel.
assert np.array_equal(old[:-10,:-700],new[10:,700:])
closed=np.asarray(Image.open(R/'godot.png').convert('RGB'))
opened=np.asarray(Image.open(R/'open-gate.png').convert('RGB'))
y,x=np.nonzero(np.any(closed!=opened,axis=2))
assert len(y) and x.min()>630 and x.max()<830 and y.max()<200
images[0].save(R/'relocation.webp',save_all=True,append_images=images[1:],lossless=True,duration=[1100,1100,850],loop=0)
(R/'move-check.json').write_text(json.dumps(dict(vacated_pixels_exact=True,unchanged_fixed_neighbors=True,translation=[700,10],moved_pixels=int(old.sum()),gate_change_bounds=[int(x.min()),int(y.min()),int(x.max()+1),int(y.max()+1)]),indent=2))
