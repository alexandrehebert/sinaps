"""Extract registered First Bites scenery groups from the approved painting."""
from pathlib import Path
import json
import numpy as np
from PIL import Image, ImageDraw, ImageFilter

HERE = Path(__file__).resolve().parent
SOURCE = HERE.parents[2] / "first-bites-copper-maple-phase1-v2"
KIT = HERE / "kit"
painting = Image.open(SOURCE / "first-bites-clean.png").convert("RGB")
art = painting.copy()
placements = {}

def mask_polygon(points):
    mask = Image.new("L",art.size)
    ImageDraw.Draw(mask).polygon(points,fill=255)
    return mask

def layer(name,image,mask):
    box=mask.getbbox()
    piece=image.crop(box).convert("RGBA")
    piece.putalpha(mask.crop(box))
    piece.save(KIT/(name+".png"))
    placements[name]=box[:2]

# Expose clean clay beneath the illustrated Charlie and its painted shadow.
actor=mask_polygon([(328,697),(333,616),(348,590),(364,594),(376,619),(382,657),
    (399,659),(411,644),(425,620),(468,615),(503,634),(512,676),(509,711),
    (462,734),(419,727),(381,722),(334,717)]).filter(ImageFilter.GaussianBlur(4))
art.paste(art.crop((533,620,734,778)),(316,581),actor.crop((316,581,517,739)))

# The fruit is separable from the slab. Reconstruct only the covered back lip
# and upper face from the original slab's adjacent left/right material.
items=[
    ("berries",490,260,[(20,45),(20,35),(23,29),(27,25),(31,22),(40,21),(48,24),(54,16),(60,10),(67,9),(71,13),(69,20),(64,25),(72,26),(79,31),(82,36),(81,43),(85,47),(85,55),(81,62),(76,67),(63,69),(56,74),(45,74),(39,71),(31,70),(25,65),(23,60),(20,56)],50,14,87),
    ("pear",865,265,[(21,44),(24,39),(30,37),(35,40),(39,41),(44,38),(49,30),(50,23),(43,18),(43,12),(47,10),(54,13),(59,14),(66,13),(72,16),(78,21),(81,29),(79,34),(73,35),(74,44),(72,53),(65,62),(56,67),(38,68),(28,62),(22,55)],45,18,79),
    ("crabapple",678,511,[(22,44),(23,36),(29,30),(35,26),(41,25),(39,20),(42,16),(48,18),(51,18),(56,12),(64,8),(74,9),(81,10),(81,17),(77,24),(69,29),(66,31),(72,39),(74,48),(70,57),(63,64),(56,68),(41,68),(32,64),(25,57)],43,19,76)]
for name,x,y,points,rim,lx,rx in items:
    mask=mask_polygon([(x+u,y+v) for u,v in points])
    if name=='berries':
        layer("painted-berries",painting,mask)
    erase=mask.filter(ImageFilter.MaxFilter(15))
    # Remove the old contact shadow too. It belongs to the lifted fruit.
    ImageDraw.Draw(erase).ellipse((x+20,y+54,x+83,y+78),fill=255)
    rows=np.array(art)
    original=rows.copy()
    hole=np.array(erase)>0
    for py in np.where(hole.any(axis=1))[0]:
        xs=np.where(hole[py])[0]
        left,right=xs.min()-1,xs.max()+1
        for px in xs:
            frac=(px-left)/(right-left)
            if py<y+rim:
                c0,c1=original[py,left].astype(float),original[py,right].astype(float)
                # Adjacent polished stone cannot donate uncovered dirt.
                if c0[0]>145 or c0[1]>60:c0=original[py,x-43].astype(float)
                if c1[0]>145 or c1[1]>60:c1=original[py,x+110].astype(float)
                color=c0*(1-frac)+c1*frac
            else:
                depth=py-y-rim
                if depth==0:color=(88,41,19)
                elif depth<=2:color=(232,147,61)
                elif depth<=4:color=(247,163,70)
                elif depth>=26:color=(234,142,52)
                else:color=(208+int(6*frac),111+int(5*frac),38)
            rows[py,px]=color
    art=Image.fromarray(rows)

# Outer boundary traces run in bare clay beyond the connected forest silhouettes.
# Inside the frame nothing is scaled or moved. The registration is in PNG pixels.
north=[(0,0),(1459,0),(1459,177),(1196,193),(1100,189),(1020,195),(919,193),
       (838,188),(716,185),(648,195),(535,195),(462,194),(333,191),(248,202),(0,193)]
west=[(0,130),(241,158),(266,197),(201,236),(187,318),(217,346),(271,384),
      (302,431),(257,451),(220,453),(200,494),(166,522),(175,584),(208,630),
      (246,660),(253,710),(202,721),(213,748),(270,754),(292,814),(275,887),(0,887)]
east=[(1459,140),(1233,154),(1160,200),(1190,245),(1284,274),(1304,296),
      (1212,316),(1184,369),(1187,404),(1250,412),(1294,430),(1314,465),(1241,495),
      (1228,565),(1183,586),(1168,651),(1148,698),(1202,717),(1190,733),(1118,754),
      (1069,786),(1055,853),(1051,887),(1459,887)]
south=[(0,887),(0,844),(224,829),(320,841),(374,813),(428,805),(493,834),
       (552,837),(593,791),(646,783),(703,791),(743,832),(802,832),(862,847),
       (892,811),(942,809),(1000,837),(1090,838),(1193,814),(1459,829),(1459,887)]
masks={}
for name,pts in [('maple-gate',north),('west-bank',west),('east-bank',east),('near-bank',south)]:
    masks[name]=mask_polygon(pts)
# A unique altar includes its matching grasses, shadows, substrate and loose leaves.
for name,x,y in [('berry-altar',544,320),('pear-altar',916,320),('apple-altar',730,568)]:
    masks[name]=mask_polygon([(x-90,y+22),(x-67,y-7),(x-49,y-16),(x+51,y-16),
      (x+75,y-1),(x+87,y+26),(x+57,y+57),(x-53,y+49),(x-88,y+44)])
# The dark passage is beneath two independent panels. The arch, crown and
# spreading root structure stay together in one registered landmark.
aperture=mask_polygon([(667,169),(667,92),(671,77),(681,59),(693,48),(705,42),(716,39),
                       (737,39),(751,43),(765,52),(779,68),(787,86),(787,169)])
for i,(name,l,r) in enumerate([('left-door',0,728),('right-door',729,1459)]):
    half=aperture.copy()
    d=ImageDraw.Draw(half)
    if i==0:d.rectangle((729,0,1459,887),fill=0)
    else:d.rectangle((0,0,728,887),fill=0)
    layer(name,art,half)
layer('passage',Image.new('RGB',art.size,(47,24,25)),aperture)
# Disjoint masks prevent overdraw or pasted duplicate foliage.
union=np.zeros((888,1460),bool)
for name,mask in masks.items():
    own=np.array(mask)>0
    own &= ~union
    visible=own & ~(np.array(aperture)>0) if name=='maple-gate' else own
    layer(name,art,Image.fromarray(visible.astype('uint8')*255))
    union |= own
rows=np.array(art)
# Fill buried terrain with local exposed ground. Preserve every exposed pixel,
# including the directional light on the northwest shoulder of the clearing.
for y in range(888):
    row=~union[y]
    if row.any():
        xs=np.where(row)[0]
        nearest=np.searchsorted(xs,np.arange(1460)).clip(0,len(xs)-1)
        left=xs[np.maximum(0,nearest-1)];right=xs[nearest]
        donor=np.where(np.arange(1460)-left<right-np.arange(1460),left,right)
        rows[y,~row]=rows[y,donor[~row]]
valid_rows=np.where((~union).sum(axis=1)>120)[0]
for y in np.where((~union).sum(axis=1)==0)[0]:
    rows[y]=rows[valid_rows[np.abs(valid_rows-y).argmin()]]
Image.fromarray(rows).save(KIT/'ground.png')
# The approved portrait presentation used this isotropic portrait extension.
portrait=Image.open(SOURCE/'first-bites-portrait-master.png').convert('RGB')
portrait=portrait.resize((1106,round(portrait.height*1106/portrait.width)),Image.Resampling.NEAREST)
portrait.crop((0,0,1106,477)).save(KIT/'portrait-north.png')
south_strip=portrait.crop((0,1365,1106,portrait.height))
extended=Image.new('RGB',(1106,1843-1365))
extended.paste(south_strip)
for y in range(south_strip.height,extended.height):
    extended.paste(south_strip.crop((0,south_strip.height-1,1106,south_strip.height)),(0,y))
extended.save(KIT/'portrait-south.png')
placements.update({'ground':(0,0),'portrait-north':(177,-477),'portrait-south':(177,888)})
(HERE/'placements.json').write_text(json.dumps(placements,indent=2))
