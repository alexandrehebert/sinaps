"""Register the main visible paint stroke to the full Debug map and bake its lookup."""
from pathlib import Path
import math
from PIL import Image
import numpy as np

HERE = Path(__file__).resolve().parent
FOXTROT = next(parent for parent in HERE.parents if (parent / "project.godot").exists())
TARGET = FOXTROT / "debug/sluice/autumn/maple/crossing"
# (tile row, stroke center). Measured on the 170 x 256 native current sprite.
KNOTS = [(0,100),(6,91),(15,70),(22,59),(28,55),(33,56),(41,64),
         (49,77),(57,94),(64,107),(70,114),(76,115),(82,112),(90,107),
         (97,100),(104,84),(112,71),(119,65),(125,61),(131,59),(136,62),
         (143,73),(149,85),(155,100),(161,113),(168,120),(174,121),
         (180,115),(186,105),(194,94),(201,78),(209,62),(215,55),
         (221,51),(227,52),(232,59),(239,72),(246,89),(251,100),(255,104)]
y,x=np.array(KNOTS,dtype=float).T
m=np.gradient(x,y)
rows=np.arange(256)
j=np.clip(np.searchsorted(y,rows,side="right")-1,0,len(y)-2)
h=y[j+1]-y[j]
t=(rows-y[j])/h
cx=(2*t**3-3*t**2+1)*x[j]+(t**3-2*t**2+t)*h*m[j]+(-2*t**3+3*t**2)*x[j+1]+(t**3-t**2)*h*m[j+1]
dist=np.r_[0,np.cumsum(np.hypot(1,np.diff(cx)))]
# Review the trace on the whole populated board before deriving runtime data.
path=" ".join(f'{689-85+cx[r%256]:.2f},{260+r}' for r in range(-14,650))
(HERE/'painted-flow.svg').write_text(f'''<svg xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink" width="1440" height="954" viewBox="0 0 1440 954">
<title>Painted current centerline on the native Portal Crossing composition</title>
<image width="1440" height="954" xlink:href="clean.webp"/>
<polyline points="{path}" fill="none" stroke="#ffd355" stroke-width="1.4" stroke-dasharray="4 4"/>
</svg>''')
# Two bytes preserve subpixel distance. One period fits exactly end to end.
length=dist[-1]+math.hypot(1,cx[0]-cx[-1])
phase=np.rint(dist/length*65535).astype(int)
data=np.stack((np.rint(cx),phase//256,phase%256),axis=-1).astype('uint8')
Image.fromarray(data[None,:,:]).save(TARGET/'painted-flow.png')
print(f"Painted path length per 256 rows: {length:.1f} pixels.")
