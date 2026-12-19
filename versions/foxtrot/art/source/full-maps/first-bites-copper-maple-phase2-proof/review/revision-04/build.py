"""Resolve hand-traced silhouettes against native paint, author buried joins,
then bake native parts, sockets, a terrain atlas and a single-map assembly."""
import json
from pathlib import Path
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
from shapes import describe

ROOT=Path(__file__).resolve().parent
OLD=ROOT.parent/'revision-03'
KIT=ROOT/'kit'
W,H=1460,888
origin=json.loads((OLD/'placements.json').read_text())
def prior(name):
    return Image.open(OLD/'kit'/(name+'.png')).convert('RGBA')
rest=prior('ground')
for key in ['passage','left-door','right-door','maple-gate','west-bank','east-bank','near-bank','berry-altar','pear-altar','apple-altar']:
    rest.alpha_composite(prior(key),origin[key])
pixels=np.array(rest.convert('RGB'))
r,g,b=pixels.transpose(2,0,1).astype(int)
specs=[]
def add(name,family,pivot,points,owner=None,snap=4):
    specs.append(dict(name=name,family=family,anchor=pivot,points=points,parent=owner or 'world',snap=snap))
def poly(points):
    im=Image.new('L',(W,H))
    ImageDraw.Draw(im).polygon(points,fill=255)
    return im
# Low-frequency directional lighting and surface marks have separate owners.
for n,pts in [
 ('slant-light',[ (373,174),(539,182),(734,267),(619,295),(419,227)]),
 ('clay-glint',[(284,187),(355,184),(441,226),(420,233),(345,226),(300,209)]),
 ('low-light',[(223,218),(259,212),(345,245),(351,259),(273,258),(227,242)]),
 ('clay-shelf-west',[(207,274),(303,292),(437,344),(390,362),(290,346),(198,326)]),
 ('clay-shelf-mid',[(499,408),(644,422),(737,401),(802,431),(690,450),(574,443)]),
 ('clay-shelf-east',[(823,713),(946,679),(1050,639),(1037,684),(935,747),(831,753),(740,739)]),
 ('clay-fleck-pair',[(738,273),(768,273),(768,291),(739,291)]),
 ('clay-fleck-west',[(291,499),(328,500),(328,520),(291,519)]),
 ('clay-fleck-east',[(1108,402),(1148,401),(1148,426),(1108,426)])]:
    add(n,'ground-motif',pts[0],pts,snap=2)
describe(add)
allm=[];Y,X=np.ogrid[:H,:W]
# Native RGB differences drive a narrow-band edge fit around each hand trace.
# Two fronts propagate from certain interior/exterior samples into the collar.
def edge_fit(mask,margin):
    region=mask.getbbox()
    if not region:return np.zeros((H,W),bool)
    x0,y0,x1,y1=region
    box=(max(0,x0-margin-4),max(0,y0-margin-4),min(W,x1+margin+4),min(H,y1+margin+4))
    crop=mask.crop(box)
    k=2*margin+1
    inside=np.array(crop.filter(ImageFilter.MinFilter(k)))>0
    outside=np.array(crop.filter(ImageFilter.MaxFilter(k)))==0
    original=np.array(crop)>0
    if not inside.any():return np.asarray(mask)>0
    c=pixels[box[1]:box[3],box[0]:box[2]].astype(np.int16)
    def costs(seeds,prior):
        dist=np.where(seeds,0.,1e5)
        for _ in range(2*margin+2):
            best=dist.copy()
            for dy,dx in [(0,1),(0,-1),(1,0),(-1,0)]:
                s=(slice(max(0,dy),c.shape[0]+min(0,dy)),slice(max(0,dx),c.shape[1]+min(0,dx)))
                t=(slice(max(0,-dy),c.shape[0]+min(0,-dy)),slice(max(0,-dx),c.shape[1]+min(0,-dx)))
                candidate=dist[t]+2+np.max(np.abs(c[s]-c[t]),axis=2)*1.7+prior[s]*1.0
                np.minimum(best[s],candidate,out=best[s])
            dist=best
        return dist
    fg=costs(inside,~original);bg=costs(outside,original)
    result=np.zeros((H,W),bool)
    result[box[1]:box[3],box[0]:box[2]]=fg<=bg
    return result
for s in specs:
    m=edge_fit(poly(s['points']),s['snap'])
    if s['family'] in ('grass','fern'):
        # Olive pigment identifies the finger-shaped gaps between the blades.
        green=(g>b*2.8+9)&(g*2.35>r)&(g>24)
        green=np.array(Image.fromarray((green*255).astype('uint8')).filter(ImageFilter.MaxFilter(5)))>0
        m &= green
    allm.append(m)
# Add plant pigments extending outside the drawn guides to the closest fan or
# planted foot. Use the approved clearing's border only, never actor/food pixels.
border=np.zeros((H,W),bool)
for name in ['maple-gate','west-bank','east-bank','near-bank']:
    px,py=origin[name];a=np.asarray(prior(name))[:,:,3]>0
    border[py:py+a.shape[0],px:px+a.shape[1]] |= a
existing=np.logical_or.reduce(allm)
candidates=border & ~existing
red=((b>=g-2)&(r>50)&(r>g*3)) | ((r>150)&(r>g*2.15)&(b<g*.53))
# Light shafts share an orange hue. Keep classification inside canopy regions.
red &= ((X<235)|(X>1157)|(Y>785)|((Y<99)&((X<508)|(X>1010))))
green=(g>b+12)&(g*2.55>r)&(g>26)
for pick,kinds,limit in [(red,['crown','leaves'],125),(green,['rock','fern','root'],57)]:
    yy,xx=np.where(candidates & pick)
    if not len(xx):continue
    nearest=np.full(len(xx),-1);dist=np.full(len(xx),1.e8)
    for j,s in enumerate(specs):
        if s['family'] not in kinds:continue
        ax,ay=s['anchor'];dy=ay-(45 if 'crown' in kinds else 18)
        score=(xx-ax)**2+(yy-dy)**2
        take=score<dist;nearest[take]=j;dist[take]=score[take]
    for j in set(nearest):
        take=(nearest==j)&(dist<limit**2)
        allm[j][yy[take],xx[take]]=True
    candidates[yy[dist<limit**2],xx[dist<limit**2]]=False

# Separate visible material inside difficult underlaps identified on the native
# painting. These leaves, backing timbers and fronds were partly covered by
# other parts, so each gets its own planting or branch seat.
extra=[
 ('inner-west-header','gate-beam',(661,18),'628,0 703,0 681,20 656,39 630,42','copper-lintel'),
 ('inner-east-header','gate-beam',(794,18),'752,0 815,0 824,39 800,39 783,23','copper-lintel'),
 ('door-sill','gate-stone',(728,174),'660,166 792,166 798,178 775,181 676,181 654,178',None),
 ('north-fan-extended-frond','fern',(338,152),'330,136 339,104 357,86 371,72 391,69 400,73 379,83 361,104 346,145',None),
 ('maple-buried-rib','branch',(423,113),'325,157 355,125 382,95 412,83 450,72 475,57 504,33 516,14 521,0 540,0 524,44 499,70 462,96 425,118 382,133 353,163 332,175','west-maple-bole'),
 ('east-underleaf','crown',(1396,546),'1331,516 1363,493 1397,498 1415,492 1445,503 1465,495 1466,566 1446,581 1422,570 1407,596 1384,580 1363,561 1334,567',None),
 ('amber-underleaf','crown',(80,481),'-8,424 28,404 69,413 90,431 118,427 157,436 162,467 145,485 123,480 99,514 74,524 56,502 30,511 10,488 -8,497',None),
 ('near-plum-west','crown',(71,881),'-12,784 25,786 52,773 80,788 117,814 131,852 157,871 151,903 -12,903',None),
 ('near-maple-copper-rib','root',(139,837),'64,780 89,783 115,804 132,811 159,830 183,850 172,864 150,856 124,854 101,838 83,822','low-maple-foot'),
 ('north-bole-spur','root',(356,154),'322,172 335,151 350,130 369,116 389,112 382,136 367,155 348,176 328,179','west-reaching-bough')]
for name,kind,pt,points,parent in extra:
    s=dict(name=name,family=kind,anchor=pt,points=[tuple(map(int,p.split(','))) for p in points.split()],parent=parent or 'world',snap=4)
    # Backing members draw BEFORE the detailed front pieces.
    specs.insert(0,s);allm.insert(0,edge_fit(poly(s['points']),4))
# Render order is declared, with two door controllers between the bark and arch.
# Painted gate metal has separate moving hardware. Restore the wood under it.
ap=np.zeros((H,W),bool)
for name in ['passage','left-door','right-door']:
    px,py=origin[name];a=np.asarray(prior(name))[:,:,3]>0
    m=np.zeros((H,W),bool);m[py:py+a.shape[0],px:px+a.shape[1]]=a
    if name=='passage':ap=m.copy()
    specs.append(dict(name=name,family='gate-recess' if name=='passage' else 'door',anchor=(728,168),parent='world',points=[]))
    allm.append(m)
for name,x,parent in [('west-ring',713,'left-door'),('east-ring',742,'right-door')]:
    s=dict(name=name,family='gate-hardware',anchor=(x,101),parent=parent,points=[])
    specs.append(s)
    allm.append(edge_fit(poly([(x-13,106),(x-6,99),(x-3,95),(x+4,95),(x+6,102),(x+13,104),(x+14,117),(x+7,127),(x-6,129),(x-15,120)]),2))
for k,s in enumerate(specs):
    if s['name'] not in ('passage','left-door','right-door','west-ring','east-ring'):allm[k] &= ~ap

# Explicit soil-contact receiving shapes below rooted pieces. In the rest pose
# the exposed portion uses the painted contact, underneath it is authored shade.
contacts=[];cm=[]
for s,m in zip(specs,allm):
    if s['family'] not in ['rock','fern','altar-face','root','trunk']:continue
    x,y=s['anchor']; width={'rock':42,'fern':25,'altar-face':60,'root':31,'trunk':34}[s['family']]
    pts=[(x-width,y-3),(x-width+9,y-9),(x+width-10,y-8),(x+width+4,y-1),(x+width-4,y+7),(x+7,y+11),(x-width+3,y+6)]
    contacts.append(dict(name=s['name']+'-contact',family='contact',anchor=(x,y),parent='world',points=pts))
    cm.append(np.array(poly(pts))>0)
specs=contacts+specs;allm=cm+allm

# Keep only painted islands attached to each traced part. Disconnected cast
# marks below an object belong to its ground receiver, never its moving alpha.
from PIL import ImageOps
def attached(mask,point):
    yy,xx=np.where(mask)
    if not len(xx):return mask
    x0,y0=int(xx.min()),int(yy.min());x1,y1=int(xx.max()+1),int(yy.max()+1)
    raw=mask[y0:y1,x0:x1]
    closed=Image.fromarray((raw*255).astype('uint8')).filter(ImageFilter.MaxFilter(3))
    arr=np.array(closed)>0
    # Union connected scanline runs (8-neighborhood).
    parent=[];runs=[];previous=[]
    def find(n):
        while parent[n]!=n:
            parent[n]=parent[parent[n]];n=parent[n]
        return n
    for y,line in enumerate(arr):
        edges=np.flatnonzero(np.diff(np.r_[False,line,False]))
        current=[]
        for a,b in edges.reshape(-1,2):
            ix=len(parent);parent.append(ix)
            for l,r,k in previous:
                if r>=a and l<=b:parent[find(k)]=find(ix)
            current.append((a,b,ix));runs.append((y,a,b,ix))
        previous=current
    counts={}
    for _,a,b,k in runs:
        k=find(k);counts[k]=counts.get(k,0)+b-a
    best=max(counts,key=counts.get)
    largest=np.zeros_like(arr)
    for y,a,b,k in runs:
        if find(k)==best:largest[y,a:b]=True
    out=np.zeros_like(mask);out[y0:y1,x0:x1]=raw & largest
    return out
for j,(s,m) in enumerate(zip(specs,allm)):
    if s['family'] in ['crown','root','branch','fern','rock','grass','trunk','leaves']:
        allm[j]=attached(m,s['anchor'])

# Ground receivers are authored from the footprint of each silhouette. They
# continue beneath that silhouette. They have no dependency on unassigned
# differences against the finished image. Only dark earth and plum shading
# may appear in the exposed falloff. Neither light foliage nor prop fragments
# can be carried by a shadow texture.
ambient=[];am=[]
for s,m in zip(specs,allm):
    if s['family'] not in ('crown','trunk','branch','root','rock','fern'):continue
    extent={'crown':13,'trunk':7,'branch':5,'root':5,'rock':5,'fern':3}[s['family']]
    src=Image.fromarray((m*255).astype('uint8'))
    grown=src.resize((W//2,H//2),Image.Resampling.NEAREST).filter(ImageFilter.MaxFilter(extent|1)).resize((W,H),Image.Resampling.NEAREST)
    footprint=Image.new('L',(W,H));footprint.paste(grown,(4,6))
    in_shade=(r<147)&(g<60)&(b<48)
    shape=(np.array(footprint)>0) & (m | in_shade)
    ambient.append(dict(name=s['name']+'-shade',family='shade',anchor=s['anchor'],parent='world',points=[]))
    am.append(shape)
# Hand-defined sheltered soil pockets between the roots and on the rear
# banks. Restrict exposed paint to earthen shade, and complete the covered
# portions in the same shadow material. These are named landmark underlayers.
pockets=[
 ('maple-west-hollow',[(214,0),(545,0),(522,82),(465,169),(390,189),(229,180)]),
 ('maple-west-root-bed',[(414,47),(650,0),(674,159),(648,194),(511,191),(447,182)]),
 ('maple-east-root-bed',[(781,0),(992,0),(1042,108),(1032,184),(931,191),(782,186)]),
 ('maple-east-hollow',[(984,0),(1197,0),(1191,193),(1040,188),(1002,128)]),
 ('north-threshold-shadow',[(624,144),(830,145),(831,188),(618,188)]),
 ('west-lower-bank-shade',[(-10,520),(127,551),(195,644),(203,812),(196,887),(-10,900)]),
 ('east-middle-bank-shade',[(1315,389),(1468,368),(1473,652),(1205,648),(1230,523)]),
 ('south-bough-shade',[(274,837),(466,826),(570,848),(683,790),(801,843),(1022,827),(1069,887),(274,899)])]
dark=(r<114)&(g<48)&(b<46)
for name,pts in pockets:
    shape=(np.array(poly(pts))>0)&dark&border
    ambient.insert(0,dict(name=name,family='shade',anchor=pts[0],parent='world',points=pts));am.insert(0,shape)
# Each altar's soil contact follows the entire slab including the dark back rim.
for name,x,y in [('berry',544,320),('pear',916,320),('apple',730,568)]:
    pts=[(x-80,y-4),(x-48,y-22),(x+52,y-23),(x+77,y-5),(x+78,y+40),(x+35,y+48),(x-61,y+43),(x-82,y+26)]
    sh=(np.array(poly(pts))>0)&(dark | ((r<179)&(g<79)&(b<g)))
    ambient.append(dict(name=name+'-altar-bedding',family='shade',anchor=(x,y+33),parent='world',points=pts));am.append(sh)
specs=ambient+specs;allm=am+allm
# Refine the source mattes by material within hand-bounded local neighborhoods.
# This resolves thin blades and secondary leaf tips that pass behind another
# part. Never use the game capture or a render difference to generate masks.
region=border.copy()
for nm in ['berry-altar','pear-altar','apple-altar']:
    x,y=origin[nm];alpha=np.asarray(prior(nm))[:,:,3]>0
    region[y:y+alpha.shape[0],x:x+alpha.shape[1]] |= alpha
soil_like=(r>=56)&(r<=165)&(g>=18)&(g<=70)&(b<g*.86)&(b>=7)&(r>g*1.9)&(r<g*3.65)
unresolved=region & ~np.logical_or.reduce(allm) & ~soil_like
# Group seeds name physical plant/wood/stone owners. Their rectangles only
# constrain color growth. No rectangular crop is used as a sprite.
guards=[
 ('north-fan',274,50,397,175),('east-fan',1054,93,1155,184),
 ('west-fan',194,369,303,449),('cliff-fan',1257,289,1372,387),
 ('southwest-fan',140,743,273,852),('southeast-fan',1068,749,1210,867),
 ('berry-tuft-left',452,318,517,370),('pear-tuft-left',830,314,874,367),
 ('apple-tuft-left',646,566,709,617),('berry-tuft-right',588,326,631,362),
 ('apple-tuft-right',771,577,820,613),('arch-west',632,0,730,101),('arch-east',729,0,823,103),
 ('moss-round',224,111,337,183),('east-low',1184,321,1309,402),
 ('west-split',150,343,250,425),('southwest-wedge',148,632,249,719),
 ('bank-sloping-limb',0,483,200,664),('east-underleaf',1234,470,1459,612),
 ('east-copper-tip',1353,598,1460,665),('near-plum-west',0,789,155,888),
 ('south-red-east',812,818,1043,888),('south-copper-high',544,773,734,888),
 ('low-maple-foot',0,718,193,888)]
byname={s['name']:j for j,s in enumerate(specs)}
for nm,x0,y0,x1,y1 in guards:
    j=byname[nm];family=specs[j]['family']
    color={'fern':(g>b*1.9+6),'grass':(g>b*1.8+6),'crown':(r>g*2.3),'rock':(r>g*1.4),
           'branch':(r>g*1.45),'root':(r>g*1.45),'gate-stone':(r>g*1.4)}[family]
    part=unresolved[y0:y1,x0:x1] & color[y0:y1,x0:x1]
    allm[j][y0:y1,x0:x1]|=part
    unresolved[y0:y1,x0:x1]&=~part
# Trace remaining innermost edge pixels into the neighboring part. Restrict
# tinted leaf/olive paint to the appropriate material, and shadow to shade.
for width in (3,9,19,33):
    if not unresolved.any():break
    for j in reversed(range(len(specs))):
        s=specs[j];family=s['family']
        if family in ('ground-motif','door','gate-recess'):continue
        yy,xx=np.where(allm[j])
        if not len(xx):continue
        l=max(0,xx.min()-width);h=min(W,xx.max()+width+1)
        t=max(0,yy.min()-width);bott=min(H,yy.max()+width+1)
        pending=unresolved[t:bott,l:h]
        if not pending.any():continue
        allowed=(r<110)&(g<50) if family in ('shade','contact') else np.ones((1,1),bool)
        region_allowed=allowed[t:bott,l:h] if allowed.shape==(H,W) else True
        portion=Image.fromarray((allm[j][t:bott,l:h]*255).astype('uint8'))
        # Eight-neighbor growth, logarithmic passes avoid a large rank filter.
        steps=(width-1)//2
        grow=np.array(portion)>0
        for _ in range(steps):
            padded=np.pad(grow,1)
            grow=np.logical_or.reduce([padded[dy:dy+grow.shape[0],dx:dx+grow.shape[1]] for dy in (0,1,2) for dx in (0,1,2)])
        added=pending & grow & region_allowed
        allm[j][t:bott,l:h]|=added
        pending &= ~added

# The two interchangeable crown modules have a mobile leaf fan seated over a
# fitted rear bough. Keep the dark recess/overlapping neighbor on the rear
# member; the exchangeable fan has a complete opaque leaf silhouette.
for name,outline in [
 ('red-west-low',[(61,205),(73,186),(94,163),(116,153),(143,148),(158,138),(186,137),(211,145),(220,157),(213,166),(243,177),(251,198),(216,203),(211,228),(193,233),(167,213),(151,232),(135,236),(117,249),(100,222),(67,229)]),
 ('east-gold-low',[(1181,615),(1194,587),(1220,563),(1247,558),(1266,544),(1292,543),(1323,552),(1341,566),(1362,561),(1384,581),(1395,606),(1361,615),(1354,632),(1327,627),(1305,651),(1280,651),(1271,631),(1244,647),(1233,630),(1202,639),(1202,622)])]:
    j=next(i for i,s in enumerate(specs) if s['name']==name)
    original=allm[j].copy();s=specs[j]
    guide=edge_fit(poly(outline),3)
    pigment=(r>129)&(r>g*2.25)
    face=original & guide & pigment
    face=attached(face,s['anchor'])
    rear=dict(s,name=name+'-rear-bough',family='rear-bough')
    specs.insert(j,rear);allm.insert(j,original)
    allm[j+1]=face
# Piece masks overlap intentionally. For an occluded socket, hand-designed
# bark facets, leaf planes or slab material complete its buried surface.
colors={'rear-bough':['#541221','#751525','#9b1d24'],'shade':['#491f1b','#56271c','#643123'],'crown':['#661322','#931425','#c32a27'],'leaves':['#711526','#ae2828','#de3a27'],
 'trunk':['#49201c','#72331e','#984421'],'branch':['#4a201b','#693021','#954222'],
 'root':['#48221d','#70321c','#994120'],'rock':['#6a3c25','#a46631','#d59345'],
 'fern':['#634015','#8e5c17','#b37a21'],'grass':['#775018','#a56c1c','#d39836'],
 'gate-stone':['#72381e','#a75c2c','#d8954a'],'gate-beam':['#6f341e','#985029','#c17034'],
 'door':['#4e201a','#702c21','#813b24'],'gate-hardware':['#7c431d','#c08033','#e9af50'],
 'altar-face':['#6e371e','#9b4f27','#b86a2d'],'altar-cap':['#9e5522','#d4863b','#f1a651'],
 'ground-motif':['#733319','#87401d','#a34a23'],'contact':['#421e19','#50221a','#59271c'],
 'gate-recess':['#2f1819','#2f1819','#2f1819']}
idx=np.full((H,W),-1,dtype=np.int16)
for j,m in enumerate(allm):idx[m]=j
manifest={'cell_pitch':62,'origin':[327,165],'parts':{},'placements':[]}
reveal=Image.new('RGBA',(W,H))
for j,(s,m) in enumerate(zip(specs,allm)):
    ys,xs=np.where(m)
    if not len(xs):continue
    x0,y0,x1,y1=int(xs.min()),int(ys.min()),int(xs.max()+1),int(ys.max()+1)
    w,h=x1-x0,y1-y0
    cat=s['family'];name=s['name'];pal=colors[cat]
    patch=Image.new('RGB',(w,h),pal[1]);brush=ImageDraw.Draw(patch)
    if cat in ('branch','root','trunk'):
        brush.polygon([(0,0),(w,0),(w*.60,h*.44),(w*.16,h*.80),(0,h)],fill=pal[2])
        brush.polygon([(w*.55,h*.50),(w,h*.19),(w,h),(0,h)],fill=pal[0])
    elif cat=='door':
        brush.rectangle((w//2-2,0,w//2,h),fill=pal[0])
    elif cat=='contact':brush.rectangle((0,0,w,h),fill=pal[0])
    else:
        brush.polygon([(0,0),(w,0),(w*.62,h*.30),(w*.23,h*.46),(0,h*.4)],fill=pal[2])
        brush.polygon([(0,h*.83),(w*.36,h*.69),(w*.63,h*.8),(w,h*.49),(w,h),(0,h)],fill=pal[0])
    # Specific concealed planes are drawn in part-local coordinates. They
    # are underneath the approved surface and become visible on a lift/swap.
    hidden_strokes={
      'bank-upright':[('#57271c',[(.08,.02),(.27,.00),(.31,.41),(.45,.60),(.31,.54),(.16,.35)]),
          ('#a84c24',[(.54,.02),(.69,.00),(.62,.30),(.69,.55),(.52,.41)]),
          ('#59271c',[(.69,.61),(.83,.76),(.99,.84),(.88,.85),(.72,.76)])],
      'west-maple-bole':[('#ab4724',[(.21,.07),(.42,.01),(.37,.32),(.14,.60),(.22,.37)]),
          ('#4c241b',[(.58,.02),(.66,.05),(.62,.48),(.47,.78),(.50,.42)])],
      'east-maple-bole':[('#9d4827',[(.23,.00),(.34,.03),(.37,.32),(.78,.67),(.53,.56),(.31,.37)]),
          ('#52231b',[(.50,.01),(.58,.03),(.60,.28),(.86,.54),(.68,.49),(.51,.28)])],
      'red-west-low-rear-bough':[('#811426',[(.12,.59),(.25,.40),(.38,.42),(.52,.31),(.67,.43),(.77,.55),(.58,.53),(.51,.62),(.40,.51),(.32,.63)]),
          ('#53111d',[(.15,.72),(.33,.60),(.42,.68),(.55,.60),(.76,.72),(.68,.80),(.50,.72),(.39,.84),(.32,.73)])],
      'east-gold-low-rear-bough':[('#a62e19',[(.08,.55),(.27,.35),(.47,.38),(.61,.32),(.80,.45),(.91,.61),(.69,.53),(.59,.66),(.43,.51),(.29,.65)]),
          ('#7d201b',[(.11,.71),(.29,.60),(.54,.64),(.73,.58),(.89,.72),(.70,.78),(.54,.70),(.41,.85),(.33,.70)])]}
    for color,vertices in hidden_strokes.get(name,[]):
        brush.polygon([(round(u*w/2)*2,round(v*h/2)*2) for u,v in vertices],fill=color)
    image=np.array(patch)
    visible=idx[y0:y1,x0:x1]==j
    image[visible]=pixels[y0:y1,x0:x1][visible]
    # A smooth field of door planks continues behind each independently moving ring.
    if cat=='door':
        hidden=m[y0:y1,x0:x1] & ~visible
        for py,px in zip(*np.where(hidden)):
            image[py,px]=pixels[82,x0+px]
    img=Image.fromarray(image).convert('RGBA');img.putalpha(Image.fromarray((m[y0:y1,x0:x1]*255).astype('uint8')))
    img.save(KIT/(name+'.png'))
    pivot=[s['anchor'][0]-x0,s['anchor'][1]-y0]
    scope='fitted component' if cat.startswith('gate') or cat in ('door','ground-motif','contact','shade') or min(x0,y0)==0 or x1==W or y1==H else 'placeable part'
    manifest['parts'][name]={'family':cat,'size':[w,h],'pivot':pivot,'source_bounds':[x0,y0,x1,y1],
        'sockets':{},'scope':scope,'motion':'gate slide' if cat=='door' else 'inherits panel' if s['parent'] in ['left-door','right-door'] else 'wind optional' if cat in ['fern','grass','crown'] else 'static',
        'native_visible_texels':int(visible.sum()),'completed_underlap_texels':int(m.sum()-visible.sum())}
    manifest['placements'].append({'id':name,'part':name,'parent':s['parent'],'anchor':list(s['anchor']),'order':j})
for s in manifest['placements']:
    if s['parent']=='world':continue
    parent=manifest['parts'][s['parent']]
    x,y=parent['source_bounds'][:2]
    sock=s['id']+'-seat';s['socket']=sock
    parent['sockets'][sock]=[s['anchor'][0]-x,s['anchor'][1]-y]
# Keep canonical interchangeable sockets in addition to fitted attachment seats.
for n,info in manifest['parts'].items():
    f=info['family'];p=info['pivot'];w,h=info['size']
    info['sockets']['mount']=p
    if f in ['branch','trunk']:info['sockets']['canopy']=[w//2,h//4]
    if f in ['rock','altar-face']:info['sockets']['plant-west']=[2,h-3]
    if f=='altar-cap':info['sockets']['forage']=[w//2,h//2]

# Native terrain atlas: identical underground cells share one authored clean tile;
# exposed cells carry the approved local clay grade. All props and extracted
# motifs have transparent ownership masks above that clean base.
# Extend the unoccluded native soil into each buried area using normalized
# color diffusion. All exposed texels remain exact. Fade distant covered areas
# to one seamless 124px clay tile, so the same material can fill the perimeter.
seed=pixels[436:498,826:888].astype(float)
seed=np.clip(seed-np.median(seed,axis=(0,1)), -2,2)
noise=np.tile(seed,(16,24,1))[:H,:W]
base=np.clip(np.tile(seed,(2,2,1))+[90,37,22],0,255).astype('uint8')
region=border.copy()
for item in ['berry-altar','pear-altar','apple-altar']:
    x,y=origin[item];alpha=np.array(prior(item))[:,:,3]>0
    region[y:y+alpha.shape[0],x:x+alpha.shape[1]] |= alpha
# Unambiguous earth is retained; ambiguous saturated / deep-plum pixels are
# reviewed as source exceptions instead of packing scene detail into terrain.
soil_like=(r>=56)&(r<=165)&(g>=18)&(g<=70)&(b<g*.86)&(b>=7)&(r>g*1.9)&(r<g*3.65)
keep=(idx<0) & (~region | soil_like)
known=keep
field=np.full((H,W,3),[90,37,22],dtype=float)
for radius in [60,28,12,5,2]:
    def blur(channel):
        return np.asarray(Image.fromarray(channel.astype('uint8')).filter(ImageFilter.GaussianBlur(radius)),dtype=float)
    density=blur(known*255)/255
    for ch in range(3):
        total=blur(pixels[:,:,ch]*known)
        estimate=total/np.maximum(0.035,density)
        weight=np.clip((density-.06)/.35,0,1)
        field[:,:,ch]=field[:,:,ch]*(1-weight)+estimate*weight
under=np.clip(np.rint(field+noise),0,255).astype('uint8')
tiles=[];indices={};terrain=[];atlas_cols=12
for y0 in range(0,H,124):
    for x0 in range(0,W,124):
        y1=min(y0+124,H);x1=min(x0+124,W)
        tile=base.copy();vis=keep[y0:y1,x0:x1]
        tile[:y1-y0,:x1-x0]=under[y0:y1,x0:x1]
        tile[:y1-y0,:x1-x0][vis]=pixels[y0:y1,x0:x1][vis]
        key=tile.tobytes()
        if key not in indices:indices[key]=len(tiles);tiles.append(Image.fromarray(tile))
        terrain.append([x0,y0,indices[key]])
atlas=Image.new('RGB',(124*atlas_cols,124*((len(tiles)+atlas_cols-1)//atlas_cols)))
for i,t in enumerate(tiles):atlas.paste(t,(124*(i%atlas_cols),124*(i//atlas_cols)))
atlas.save(KIT/'clay-tiles.png')
manifest.update(terrain=terrain,tile_pitch=124,atlas_columns=atlas_cols,terrain_variants=len(tiles))
(ROOT/'kit.json').write_text(json.dumps(manifest,indent=2))
print(len(specs),'registered parts;',len(tiles),'distinct terrain samples')
