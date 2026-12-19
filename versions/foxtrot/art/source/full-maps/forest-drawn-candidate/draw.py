"""Original Forest sprite drawings. This module takes no image inputs."""
from pathlib import Path
from PIL import Image, ImageDraw
import math, random, json
ROOT=Path(__file__).resolve().parent
ART=ROOT/'sprites'
parts={}
def image(w,h):return Image.new('RGBA',(w,h))
def poly(im,c,pts):ImageDraw.Draw(im).polygon([(round(x),round(y)) for x,y in pts],fill=c)
def ellipse(im,c,box):ImageDraw.Draw(im).ellipse(tuple(round(v) for v in box),fill=c)
def record(name,im,pivot,family,sockets=None,owner='fixed',opaque=False):
    x,y=pivot
    if not opaque:
        box=im.getbbox()
        if not box:raise ValueError(name)
        im=im.crop(box);x-=box[0];y-=box[1]
    else:box=(0,0,*im.size)
    im=im.resize((im.width*2,im.height*2),Image.Resampling.NEAREST)
    im.save(ART/(name+'.png'))
    parts[name]={'size':list(im.size),'pivot':[2*x,2*y],'material':family,'owner':owner,
        'sockets':{k:[2*(i-box[0]),2*(j-box[1])] for k,(i,j) in (sockets or {}).items()}}
    parts[name]['sockets']['mount']=parts[name]['pivot']
# Pen shapes are designed in local coordinates. No map coordinates enter a drawing.
leaf_profiles=[
 [(-27,-1),(-22,-7),(-15,-10),(-9,-10),(-12,-14),(-5,-14),(0,-11),(5,-16),(11,-16),(9,-11),(15,-12),(21,-10),(17,-8),(24,-7),(28,-3),(23,-4),(26,2),(18,0),(20,6),(15,5),(15,11),(9,7),(8,15),(4,12),(0,19),(-3,14),(-7,17),(-8,10),(-13,12),(-12,5),(-21,8),(-18,2),(-26,4),(-23,-1)],
 [(-28,2),(-25,-5),(-19,-7),(-20,-10),(-12,-12),(-6,-11),(-8,-16),(-1,-17),(6,-13),(13,-16),(17,-15),(14,-11),(22,-10),(24,-7),(19,-7),(29,-2),(30,3),(21,0),(23,7),(15,4),(17,11),(9,8),(8,15),(4,12),(-2,16),(-4,10),(-10,13),(-10,6),(-18,9),(-15,3),(-24,6),(-21,1)],
 [(-23,4),(-22,-2),(-15,-8),(-10,-9),(-13,-12),(-5,-13),(2,-10),(3,-16),(10,-14),(14,-9),(22,-8),(24,-4),(18,-4),(26,2),(23,3),(27,8),(18,5),(18,11),(12,8),(10,14),(6,9),(2,18),(-1,13),(-7,16),(-7,10),(-14,13),(-13,6),(-21,10),(-17,4)]]
palettes={
 'scarlet':['#370f1b','#5f0c20','#890e24','#b81626','#d82529','#ea3826'],
 'flame':['#500f19','#801620','#b72a16','#d2410f','#f15d09','#ff7912'],
 'wine':['#32131e','#481020','#651025','#801128','#a11a2c','#b62a32'],
 'russet':['#41131c','#6e1723','#92241d','#ac3220','#cb4520','#df5426']}
def leaf(im,xy,sc,which,colors,light,tilt=0,flip=False):
    x,y=xy
    sc*=1.17
    def mv(points,dy=0):return [(x+(-u if flip else u)*sc+v*tilt,y+(v+dy)*sc) for u,v in points]
    raw=leaf_profiles[which%3]
    profile=[]
    for j,(u,v) in enumerate(raw):
        a=raw[j-1];b=raw[(j+1)%len(raw)]
        soft=.22 if j%4!=1 else .07
        profile.extend([((1-soft)*u+soft*a[0],(1-soft)*v+soft*a[1]),((1-soft)*u+soft*b[0],(1-soft)*v+soft*b[1])])
    poly(im,colors[max(0,light-1)],mv(profile,2))
    poly(im,colors[light],mv(profile))
    # Broken plane at the rear of the fan. Narrow underside is already painted.
    if light>=3:
        poly(im,colors[light-1],mv([(-19,-6),(-12,-10),(-8,-10),(-11,-13),(-5,-13),(0,-10),(5,-14),(10,-14),(7,-9),(1,-6),(-4,-5),(-9,-2),(-7,-6),(-14,-4)]))
def crown(name,material,layout,seed):
    im=image(200,154);rng=random.Random(seed);colors=palettes[material]
    for i,(x,y,scale,level,form) in enumerate(layout):
        leaf(im,(100+x,75+y),scale,form,colors,level,rng.choice([-.11,0,.12]),i%3==1)
    record(name,im,(100,84),'maple foliage',{'branch':(100,84)},'canopy breeze')
layouts=[
 [(-30,-7,.94,1,1),(23,-13,1.0,1,0),(0,0,1.44,1,1),(-43,4,.9,2,2),(30,6,1.15,2,0),(-15,12,1.18,2,0),(7,5,1.23,3,1),(-26,-9,1.02,3,2),(16,-18,1.03,4,0),(-9,-22,1.07,4,1)],
 [(-14,-29,.98,1,0),(12,-18,1.12,1,1),(-20,10,1.20,1,2),(16,15,1.05,2,0),(-15,16,1.24,2,1),(3,-2,1.32,3,0),(-23,-17,.88,3,1),(-1,-30,1.1,4,2)],
 [(-34,0,.84,1,0),(-7,-7,1.11,1,1),(22,-5,.91,1,0),(41,2,.83,2,2),(17,9,1.06,2,1),(-18,11,1.06,3,2),(-39,-4,.78,3,0),(5,-13,1.01,4,1)],
 [(-19,-8,1.08,1,2),(23,-18,1,1,0),(-29,6,.82,2,0),(11,10,1.25,2,2),(32,-5,.95,3,0),(-5,-9,1.19,4,2)],
 [(-33,9,.8,1,0),(9,1,1.18,1,1),(29,-14,.91,2,2),(-16,10,1.08,2,1),(9,-8,1.1,3,0),(22,-19,.9,4,1)]]
for i,(k,p) in enumerate([('spreading-ruby','scarlet'),('hanging-copper','flame'),('wine-shelf','wine'),('ember-fork','flame'),('leaning-crimson','scarlet')]):crown(k,p,layouts[i],12+i)
# Tapered bark paths with independent left and right edges and intermittent ridges.
bark=['#381719','#51221c','#71301f','#924127','#b44e29','#cb6532']
def ribbon(im,nodes,c1,c2,col):
    a=[];b=[]
    for i,(x,y,w) in enumerate(nodes):
        before=nodes[max(i-1,0)];after=nodes[min(i+1,len(nodes)-1)]
        dx=after[0]-before[0];dy=after[1]-before[1];l=math.hypot(dx,dy) or 1
        ax,ay=-dy/l,dx/l
        a.append((x+ax*w*c1,y+ay*w*c1));b.append((x+ax*w*c2,y+ay*w*c2))
    poly(im,col,a+b[::-1])
def wood(k,path,family,moss=False,forks=()):
    im=image(280,240)
    def paint(p):
        for lo,hi,c in [(-1,1,bark[0]),(-.91,.83,bark[1]),(-.76,.46,bark[2]),(-.71,-.08,bark[3])]:ribbon(im,p,lo,hi,c)
        if len(p)>4:
            ribbon(im,p[1:-1],-.58,-.39,bark[4]);ribbon(im,p[2:],.20,.31,bark[1])
            if moss:ribbon(im,p[1:4],-.81,-.49,'#7b641e');ribbon(im,p[1:3],-.75,-.62,'#a18431')
    for fork in forks:paint(fork)
    paint(path)
    start=path[0][:2];end=path[-1][:2]
    if family=='standing bark':
        # Interlocking toes leave the bole usable as a free-standing piece.
        x,y=start
        def foot(c,coords):poly(im,c,[(x+u,y+v) for u,v in coords])
        foot(bark[0],[(-10,-17),(4,-20),(14,-15),(19,-5),(32,2),(37,5),(25,7),(11,4),(2,1),(-5,4),(-18,8),(-31,9),(-27,5),(-15,-2)])
        foot(bark[2],[(-9,-16),(3,-18),(13,-12),(17,-5),(26,2),(30,4),(20,4),(8,-1),(1,-2),(-9,3),(-24,7),(-16,1),(-10,-7)])
        foot(bark[3],[(-8,-16),(-3,-17),(-2,-9),(-7,-2),(-18,4),(-12,-2)])
    record(k,im,start,family,{'tip':end,'fork':path[len(path)//2][:2]})
wood('maple-bole',[(98,172,26),(109,154,24),(111,131,20),(109,107,22),(99,79,26),(95,53,25),(104,27,18),(110,12,8)],'standing bark',False,
    [[(109,127,16),(137,107,15),(154,82,12),(158,57,6),(171,40,2)]])
wood('crooked-bole',[(123,161,17),(108,147,17),(100,121,13),(100,100,12),(113,78,12),(123,53,9),(119,31,5),(122,15,2)],'standing bark')
wood('leaning-bole',[(84,164,17),(91,146,17),(103,130,15),(120,116,13),(132,95,12),(132,74,10),(125,53,7),(132,34,2)],'standing bark')
wood('forked-limb',[(73,154,14),(93,141,14),(108,123,12),(115,105,10),(130,90,7),(146,83,3),(158,74,1)],'branch',False,[[(109,123,8),(104,104,6),(109,81,3),(105,66,1)]])
wood('sweeping-limb',[(71,147,10),(95,139,10),(116,122,8),(138,113,6),(159,111,4),(173,100,1)],'branch')
wood('buttress-root',[(110,80,19),(97,99,17),(86,120,15),(69,136,12),(42,145,8),(23,158,5),(7,161,1)],'root',True,[[(83,123,9),(81,142,7),(68,154,4),(65,165,1)]])
wood('claw-root',[(67,84,12),(64,102,11),(67,121,10),(58,131,8),(47,138,6),(35,141,2)],'root',False,[[(65,118,8),(74,133,6),(84,141,4),(96,141,1)]])
wood('surface-root',[(93,98,11),(80,106,10),(63,110,7),(48,121,6),(27,125,4),(11,133,1)],'root',True)
def plant(name,blades,colors,serrated=False):
    im=image(90,75);ox,oy=44,64
    for i,(dx,dy,w,bow) in enumerate(blades):
        p=[]
        for j in range(13):
            f=j/12; t=f**.81
            x=ox+dx*t;y=oy+dy*f-bow*math.sin(f*math.pi)
            width=(.4+math.sin(f**.86*math.pi)**.8*w)*(1-.15*f) if j!=12 else .1
            if serrated and j%3==1:width*=.55
            p.append((x,y,width))
        ribbon(im,p,-1,1,colors[i%2]);ribbon(im,p,-.78,.02,colors[2 if i%3 else 3])
    record(name,im,(ox,oy),'understory',{'soil':(ox,oy)},'tip breeze')
plant('bracken-fan',[(-24,-17,4,6),(-17,-28,4,8),(-4,-35,4,6),(12,-31,4,7),(24,-16,4,8),(15,-11,3,3)],['#825312','#9c6c14','#c49322','#dda32a'],True)
plant('sickle-fern',[(-15,-16,3,9),(-8,-25,4,7),(8,-34,5,7),(22,-26,4,9),(27,-11,4,7)],['#70601b','#91721c','#b08a24','#d1a037'],True)
plant('grass-tussock',[(-12,-9,1.8,5),(-7,-16,2,8),(1,-13,1.4,5),(7,-17,1.5,6),(14,-7,1.5,5)],['#765017','#96661b','#c48c21','#d7a022'])
plant('reed-tuft',[(-7,-19,1.2,4),(-1,-29,1.8,2),(5,-25,1.6,6),(13,-21,1.6,6)],['#535521','#79742d','#9d923c','#b1a84b'])
im=image(83,62)
for x,y,sc,form,c in [(24,32,.60,2,1),(50,30,.60,0,2),(37,37,.75,1,2),(25,25,.6,0,3),(50,21,.59,1,4),(37,17,.48,2,4)]:
    leaf(im,(x,y),sc,form,palettes['scarlet'],c)
record('sumac-shrub',im,(37,45),'shrub',owner='tip breeze')
im=image(44,43)
for x,y in [(10,14),(23,6),(31,23)]:
    ribbon(im,[(20,39,1),(17+(x-16)/2,25,1),(x,y,1)],-1,1,'#87803a')
    for dx,dy in [(0,-3),(3,0),(-3,0),(0,3)]:ellipse(im,'#e5bd74',(x+dx-2,y+dy-2,x+dx+1,y+dy+1))
    ellipse(im,'#9f5b20',(x-1,y-1,x+1,y+1))
record('wood-aster',im,(20,39),'flower',owner='tip breeze')
for k,layout in [('maple-litter',[(9,11,.20,0),(23,15,.14,2),(30,5,.17,1)]),('fallen-spray',[(9,13,.16,1),(15,10,.19,0),(19,7,.13,2),(26,7,.16,1)])]:
    im=image(40,24)
    for i,(x,y,sc,v) in enumerate(layout):leaf(im,(x,y),sc,v,palettes['flame' if i%2 else 'scarlet'],3)
    record(k,im,(20,15),'litter')
def stone(k,points,top,left,right,cap=None):
    im=image(90,70)
    for col,p in [('#46241f',points),('#85512b',left),('#aa6b32',right),('#c38a41',top)]:poly(im,col,p)
    a,b,c=top[:3];poly(im,'#dda154',[a,b,c,((b[0]+c[0])/2,b[1]+3),(b[0]+2,b[1]+3)])
    # Two recessed facets break the geometric face without a ring around the rock.
    mx,my=left[len(left)//2];lx,ly=left[-1]
    poly(im,'#945c31',[(mx,my),(mx+4,my-1),(mx+5,my+4),((mx+lx)//2+2,(my+ly)//2+2)])
    cx,cy=right[1]
    poly(im,'#b87b3a',[(cx,cy+2),(cx+3,cy+3),(cx+4,cy+7),(cx+1,cy+6)])
    if cap:
        poly(im,'#6b641d',cap)
        poly(im,'#969132',[cap[0],cap[1],cap[2],(cap[2][0]-2,cap[2][1]+2)])
    record(k,im,(sum(x for x,y in points)//len(points),max(y for x,y in points)-2),'rock')
stone('ochre-boulder',[(4,39),(7,26),(18,11),(32,7),(46,12),(54,27),(50,40),(35,47),(12,47)],[(7,26),(18,11),(32,7),(43,13),(30,25),(16,28)],[(5,38),(8,27),(16,29),(29,26),(34,45),(13,45)],[(31,26),(44,14),(52,28),(49,38),(35,44)],[(23,10),(33,7),(43,12),(44,17),(40,16),(38,20),(36,17),(31,20),(31,15)])
stone('split-stone',[(4,37),(10,23),(22,19),(28,9),(41,8),(49,17),(55,22),(58,34),(47,41),(18,44)],[(9,25),(21,20),(29,10),(40,9),(46,16),(38,23),(25,27)],[(5,36),(11,26),(25,28),(30,41),(18,42)],[(27,28),(39,24),(48,18),(55,25),(56,34),(46,39),(32,40)])
stone('flat-skerry',[(2,24),(12,15),(32,12),(44,16),(49,22),(41,29),(13,30)],[(4,23),(13,16),(32,13),(42,17),(28,21),(15,24)],[(3,25),(15,25),(28,22),(33,28),(13,29)],[(30,22),(43,18),(47,22),(40,27),(33,27)])
im=image(83,47)
ribbon(im,[(7,35,5),(21,28,7),(42,24,8),(65,13,7)],-1,1,bark[1])
ribbon(im,[(7,34,4),(22,27,6),(42,23,7),(65,12,6)],-.8,.5,bark[3])
ribbon(im,[(30,26,3),(31,17,2),(37,10,1)],-1,1,bark[2])
ellipse(im,'#48241d',(59,5,72,20));ellipse(im,'#bd8647',(61,6,70,17));ellipse(im,'#8b562e',(63,8,68,15));ellipse(im,'#c89955',(64,9,66,13))
record('windfall-log',im,(30,31),'fallen wood')
# Shelf, cap and feet form an offering plinth, with nothing burned into the soil.
for k,materials in [('plinth-bed',('#59291d','#9c4926','#c5692e')),('plinth-top',('#bc6230','#da8c3c','#f6af50'))]:
    im=image(74,31);lo,mid,hi=materials
    if k=='plinth-bed':
        poly(im,lo,[(3,12),(15,5),(56,5),(70,13),(68,22),(57,29),(15,28),(4,22)])
        poly(im,mid,[(5,13),(17,15),(59,15),(68,12),(65,21),(55,25),(16,24),(7,20)])
        poly(im,hi,[(7,14),(18,15),(19,22),(13,21),(8,18)])
    else:
        pts=[(3,15),(16,5),(26,3),(55,4),(69,12),(69,16),(57,24),(18,24),(4,19)]
        poly(im,lo,pts);poly(im,hi,[(4,15),(16,6),(26,4),(54,5),(67,12),(65,15),(55,20),(17,20)])
        poly(im,mid,[(11,15),(19,8),(28,6),(53,7),(62,12),(55,18),(20,18)])
    record(k,im,(36,24 if k=='plinth-top' else 28),'altar stone',{'offering':(36,12),'grass-west':(6,23)})
# Door parts mount to a threshold baseline. Each voussoir is a separate solid stone.
for i in range(9):
    im=image(110,86);cx,cy=55,65
    t1=math.pi+i*math.pi/9+.014;t2=t1+math.pi/9-.028
    def band(r,t):return cx+r*math.cos(t),cy+r*math.sin(t)
    key=i==4;R=53 if key else 50
    pts=[band(R,t1),band(R,(t1+t2)/2),band(R,t2),band(34,t2),band(34,t1)]
    poly(im,'#59301d',pts);mid=[band(R-2,t1+.015),band(R-2,(t1+t2)/2),band(R-2,t2-.016),band(36,t2-.016),band(36,t1+.015)]
    poly(im,['#be762e','#cd8436','#b56a2a'][i%3],mid)
    ribbon(im,[(*band(R-3,t),.85) for t in [t1+.05,(t1+t2)/2,t2-.035]],-1,1,'#edaa52')
    if key:leaf(im,(55,23),.15,0,palettes['flame'],3)
    record('arch-'+str(i+1),im,(55,65),'arch stone')
im=image(23,19)
poly(im,'#62331f',[(1,3),(4,1),(19,1),(21,4),(20,16),(17,18),(3,17),(1,14)])
poly(im,'#c58235',[(2,4),(5,2),(18,2),(20,4),(18,14),(4,15)])
poly(im,'#eea54b',[(3,4),(6,2),(16,2),(12,4),(4,6)])
poly(im,'#995529',[(3,13),(18,12),(19,9),(18,15),(4,16)])
record('jamb-block',im,(11,16),'arch stone')
for side in ['west','east']:
    im=image(36,85)
    pts=[(1,82),(1,34),(3,23),(9,13),(18,5),(28,2),(35,1),(35,82)]
    if side=='east':pts=[(35-x,y) for x,y in pts]
    poly(im,'#4d241c',pts)
    d=ImageDraw.Draw(im);alpha=im.getchannel('A')
    for x in range(1,35):
        d.line((x,0,x,82),fill=['#783a24','#844227','#844227','#803b24','#783722','#71341f','#71341f','#54271d'][x%8])
    im.putalpha(alpha);record('plank-'+side,im,(0 if side=='east' else 35,82),'door wood',owner='door travel')
im=image(80,90)
ImageDraw.Draw(im).ellipse((4,2,74,74),fill='#361c1b');ImageDraw.Draw(im).rectangle((4,37,74,87),fill='#361c1b')
record('door-recess',im,(39,87),'unlit passage')
im=image(18,21)
ellipse(im,'#402015',(1,4,16,20));ellipse(im,'#cd842e',(2,4,15,17));ellipse(im,'#f3b545',(3,4,14,15));ellipse(im,(0,0,0,0),(5,6,12,14));ellipse(im,'#a35d24',(6,1,11,7));ellipse(im,'#edaa3a',(7,2,9,4))
record('bronze-ring',im,(9,4),'bronze',owner='follows door')
im=image(106,14);poly(im,'#41221b',[(1,3),(5,0),(101,1),(105,4),(103,12),(2,13)]);poly(im,'#9b5226',[(3,3),(99,2),(102,4),(100,9),(3,10)]);poly(im,'#d88236',[(5,3),(95,2),(90,4),(4,5)])
record('crossbeam',im,(53,7),'carved wood')
# Periodic clay field. Variants use a common outer field and individual interior mineral flecks.
for i in range(4):
    n=62;im=image(n,n);rng=random.Random(57+i);data=[]
    for y in range(n):
        for x in range(n):
            g=1.2*math.sin(2*math.pi*(x+2*y)/n)+1.8*math.cos(2*math.pi*y/n)+.5*math.cos(2*math.pi*(3*x-y)/n)
            data.append((round(97+g),round(39+g*.54),round(22+g*.28),255))
    im.putdata(data)
    for j in range(9):
        x=rng.randrange(7,51);y=rng.randrange(5,52);w=rng.randrange(2,7)
        poly(im,rng.choice(['#632918','#602716','#642a18']),[(x,y),(x+w,y),(x+w+1,y+1),(x+1,y+1)])
    record('clay-'+str(i),im,(0,0),'repeatable clay',opaque=True)
# Terrace tiles meet at a common eight-pixel bevel. Rotate as a grid operation.
for shape in ('edge','convex','concave'):
    im=image(31,31)
    for y in range(31):
        for x in range(31):
            if shape=='edge':dist=y
            elif shape=='convex':dist=min(x,y,(x+y-7)*.7)
            else:dist=max(x,y)
            if 0<=dist<=7:im.putpixel((x,y),(100,48,29,255) if dist>5 else (140,73,38,255) if dist>2 else (170,99,48,255))
    record('clay-'+shape,im,(0,0),'terrace edging',opaque=True)
def light(k,w,h,motifs):
    im=image(w,h)
    for color,pts in motifs:poly(im,color,pts)
    record(k,im,(0,0),'light on clay')
light('sun-break',152,52,[((201,78,20,63),[(1,3),(44,1),(65,8),(84,12),(106,24),(136,32),(151,44),(113,42),(98,38),(62,32),(32,19)]),
                         ((236,86,15,199),[(9,3),(39,3),(53,7),(72,20),(52,20),(27,13)]),
                         ((228,84,12,218),[(1,20),(12,18),(29,23),(43,32),(45,35),(23,34),(9,28)])])
light('slant-glade',210,74,[((192,81,32,36),[(1,4),(29,1),(72,13),(127,26),(151,38),(189,46),(208,57),(163,55),(141,52),(158,62),(194,72),(157,69),(109,52),(79,44),(39,31),(48,30),(15,17)])])
light('clay-drift',119,32,[((182,77,32,36),[(1,25),(30,15),(51,11),(74,4),(95,2),(116,2),(103,7),(80,13),(87,13),(66,18),(44,24),(27,27),(8,30)])])
light('copper-flakes',23,9,[((199,88,34,93),[(2,5),(6,4),(9,5),(7,7),(2,7)]),((188,77,29,90),[(16,2),(20,2),(21,4),(17,4)])])
# Thin falloff belongs to cast tree occlusion, computed from that tree's foot by the assembler.
# Each transition includes its own exposed silhouette. Mineral strata and foam have separate owners.
for typ,basecol,lip,face in [('stream','#31514c','#b08b55','#725037'),('chasm','#30232c','#c38146','#663c31')]:
    im=image(31,31);im.paste(basecol,(0,0,31,31));record(typ+'-fill',im,(0,0),typ,opaque=True)
    for j,curve in enumerate([[9,10,14,16,12,9],[9,6,4,6,11,9],[9,11,9,7,8,9]]):
        im=image(35,31); ylist=[0,4,11,18,24,30]
        p=list(zip(curve,ylist))
        def ridge(q):return [(x+q,y) for x,y in p]
        def band(l,r):return ridge(l)+ridge(r)[::-1]
        poly(im,basecol,ridge(1)+[(34,30),(34,0)])
        poly(im,'#49302b',band(0,10 if typ=='chasm' else 6))
        poly(im,face,band(0,7 if typ=='chasm' else 5));poly(im,lip,band(0,2))
        if typ=='chasm':
            poly(im,'#905234',[(curve[2]+2,11),(curve[2]+4,11),(curve[3]+7,18),(curve[3]+4,17)])
        else:poly(im,'#698677',band(6,7))
        record(typ+'-'+['spur','bend','shelf'][j],im,(0,0),typ+' bank',{'next':(0,31)},opaque=True)
im=image(34,12);poly(im,'#69a797',[(1,8),(9,5),(20,5),(28,2),(32,2),(28,4),(20,7),(10,7)]);poly(im,'#93ba9e',[(9,5),(18,5),(14,6),(8,6)])
record('water-glint',im,(15,6),'flow',owner='water drift')
im=image(26,45);poly(im,'#52332b',[(2,41),(5,35),(8,32),(8,11),(5,8),(9,3),(15,1),(21,6),(20,10),(17,12),(17,32),(22,36),(23,41),(14,44)])
poly(im,'#ac6d3d',[(4,39),(10,32),(9,11),(15,10),(15,33),(20,38),(14,41)])
poly(im,'#d29654',[(6,8),(10,4),(15,2),(19,6),(15,9),(10,10)]);poly(im,'#68442d',[(10,19),(13,14),(15,17),(12,22)]);record('votive-pillar',im,(13,41),'sanctuary stone')
for k,c in [('sleeping-seal','#ac8150'),('awake-seal','#9ba659')]:
    im=image(29,17);poly(im,'#69472e',[(2,8),(8,3),(19,1),(26,5),(27,9),(21,14),(9,15),(3,12)])
    poly(im,c,[(3,8),(9,4),(19,2),(25,5),(20,10),(9,12)])
    poly(im,'#684932',[(10,7),(14,4),(18,6),(14,9)])
    record(k,im,(14,12),'pressure insert',owner='plate state')
# New art for the three pickups. The snake study is a scale stand-in for the protected live actor.
im=image(37,42)
ribbon(im,[(14,13,1),(18,6,2),(24,5,1),(27,9,1)],-1,1,'#4e381e')
poly(im,'#7c802b',[(16,11),(11,7),(5,7),(8,11),(14,14)])
for x,y,r in [(10,19,7),(20,15,7),(26,21,7),(13,26,7),(21,28,7),(17,34,5)]:
    ellipse(im,'#371b2a',(x-r-1,y-r-1,x+r,y+r+1));ellipse(im,'#5c2852',(x-r,y-r,x+r-1,y+r));ellipse(im,'#853e73',(x-r+1,y-r+1,x+2,y+2));ellipse(im,'#bd6a99',(x-r+2,y-r+2,x-r+4,y-r+4))
record('wild-berries',im,(18,39),'forage')
im=image(39,36);pts=[(3,23),(5,17),(10,15),(15,17),(19,14),(20,9),(23,6),(29,7),(33,12),(34,20),(31,27),(25,31),(14,32),(6,29)]
poly(im,'#42271b',pts);poly(im,'#cf7318',[(5,22),(7,18),(14,19),(18,17),(22,13),(23,9),(28,9),(32,14),(31,23),(25,29),(14,30),(7,27)])
poly(im,'#f4a021',[(6,21),(11,20),(15,22),(20,18),(24,11),(28,11),(30,15),(28,22),(22,26),(15,27),(9,25)]);poly(im,'#ffe18b',[(9,20),(14,21),(13,23),(9,23)])
poly(im,'#78802e',[(25,7),(27,2),(33,2),(36,5),(31,5),(27,9)]);record('golden-pear',im,(19,31),'forage')
im=image(36,37)
poly(im,'#4b211b',[(3,19),(6,14),(11,12),(17,13),(22,11),(27,13),(31,18),(30,25),(25,31),(18,34),(11,32),(5,27)])
poly(im,'#be3024',[(5,19),(8,15),(14,14),(18,16),(23,13),(28,16),(29,21),(25,28),(18,32),(11,29),(7,25)])
poly(im,'#e74b27',[(6,20),(10,16),(15,16),(18,19),(23,15),(26,17),(24,23),(17,27),(10,25)])
poly(im,'#ffe4ac',[(8,20),(11,17),(14,17),(12,21),(9,22)])
poly(im,'#48311d',[(16,15),(17,9),(21,6),(22,8),(19,11),(18,16)]);poly(im,'#838633',[(19,10),(21,4),(28,2),(32,3),(29,8),(23,10)])
record('crabapple',im,(17,33),'forage')
im=image(100,66)
trail=[(3,1,1),(4,12,5),(5,24,8),(8,36,9),(20,44,9),(33,45,9),(45,41,9),(51,34,8)]
ribbon(im,trail,-1.12,1.12,'#30271e');ribbon(im,trail,-1,.96,'#b8a66c');ribbon(im,trail,-.78,.96,'#687741');ribbon(im,trail,-.65,.3,'#849047')
for x,y in [(11,24),(27,43),(43,39)]:poly(im,'#edbc56',[(x-3,y),(x,y-4),(x+4,y),(x,y+4)])
poly(im,'#52331c',[(47,37),(58,36),(67,42),(59,57),(54,60),(43,46),(37,44)])
poly(im,'#e69e30',[(44,39),(58,39),(65,42),(57,54),(54,57),(48,47),(40,44)])
ellipse(im,'#32291d',(41,20,72,45));ellipse(im,'#85904e',(43,21,71,43));poly(im,'#e3ce93',[(43,34),(51,38),(64,38),(70,34),(68,40),(61,43),(52,43),(45,40)])
for x,y in [(52,29),(66,28)]:ellipse(im,'#3c3420',(x-3,y-2,x+3,y+3));ellipse(im,'#f1bf50',(x-2,y-1,x+2,y+2));poly(im,'#302719',[(x,y-1),(x+1,y),(x,y+2)])
record('charlie-scale-study',im,(57,34),'review actor')
im=image(132,108)
for col,pts in [
 ('#471f1d',[(12,101),(17,90),(34,81),(43,65),(47,42),(55,19),(70,6),(91,1),(111,8),(120,17),(112,33),(100,42),(91,57),(87,71),(93,84),(106,93),(121,96),(125,101),(115,104),(98,103),(84,97),(76,88),(65,83),(58,87),(46,99),(29,104)]),
 ('#79341f',[(16,98),(25,90),(37,82),(46,66),(50,42),(58,22),(71,9),(91,3),(109,10),(111,20),(99,37),(88,52),(82,67),(83,78),(76,73),(67,72),(55,80),(43,92),(30,99)]),
 ('#a34321',[(22,94),(40,79),(47,65),(52,41),(61,25),(74,13),(93,6),(85,15),(71,25),(65,39),(62,61),(56,72),(43,84),(33,91)]),
 ('#b95729',[(48,67),(53,48),(56,37),(64,23),(76,13),(83,11),(76,18),(67,29),(61,44),(58,57),(55,64)]),
 ('#642c21',[(89,18),(102,12),(109,14),(104,23),(93,33),(83,50),(77,66),(71,70),(67,68),(75,54),(80,39)]),
 ('#934125',[(80,65),(86,52),(88,50),(84,67),(85,78),(93,88),(106,95),(118,98),(122,101),(113,101),(98,97),(85,90),(77,77),(69,73)]),
 ('#776122',[(32,85),(43,73),(49,62),(51,52),(54,49),(53,61),(49,73),(44,81),(41,79),(37,85),(35,84),(29,91),(24,92)])]:
    poly(im,col,pts)
record('flared-buttress',im,(83,41),'root flare',{'toe':(17,97),'bark':(83,41)})
im=image(160,96)
for col,pts in [
 ('#48201c',[(5,87),(11,78),(33,69),(55,65),(70,55),(79,39),(84,21),(95,6),(105,2),(128,5),(140,18),(122,29),(110,44),(104,57),(106,71),(119,78),(134,79),(141,85),(126,86),(110,83),(95,78),(88,70),(76,72),(62,79),(40,83),(21,84)]),
 ('#843720',[(7,84),(19,76),(38,70),(57,67),(72,56),(81,41),(86,22),(96,8),(112,5),(127,8),(116,22),(105,36),(96,55),(88,64),(77,68),(65,72),(55,75),(37,78),(21,80)]),
 ('#ae4922',[(16,79),(37,70),(56,68),(73,57),(81,42),(88,21),(96,11),(104,8),(99,15),(93,26),(88,43),(81,56),(69,66),(50,72),(31,75)]),
 ('#693020',[(99,63),(103,53),(100,69),(108,77),(125,81),(134,81),(137,83),(125,84),(111,80),(101,76),(94,70)]),
 ('#7f6a24',[(30,71),(53,65),(67,57),(75,50),(73,56),(68,63),(60,65),(58,70),(53,68),(43,74),(42,71),(30,75),(24,75)])]:poly(im,col,pts)
record('running-root',im,(103,24),'root flare',{'toe':(9,84)})
# Soft sunlight is an independent material decal with a tapered asymmetric footprint.
im=image(208,106)
for y in range(im.height):
    for x in range(im.width):
        u=(x-104)/102;v=(y-52-u*17)/48
        r=max(0,1-u*u-v*v)
        if r>0:im.putpixel((x,y),(170,69,29,round(38*r*r)))
record('warm-clay-wash',im,(104,53),'light on clay')
# Open umbrella-shaped fronds show a few large, unequal maple blades.
for name,tone,arms in [
 ('carmine-umbrella','scarlet',[(-47,14,12),(-32,31,14),(-9,38,16),(16,27,15),(42,19,13),(45,-2,10),(18,-15,12),(-26,-15,13)]),
 ('copper-cascade','flame',[(-36,9,14),(-27,27,12),(-7,39,14),(11,33,14),(28,21,12),(39,4,12),(25,-13,10),(-17,-14,12)]),
 ('scarlet-spray','scarlet',[(-37,11,10),(-19,25,11),(3,24,11),(26,14,11),(39,-4,9),(21,-13,9),(-16,-10,10)])]:
    im=image(122,90);cx,cy=61,33;pal=palettes[tone]
    def blade(dx,dy,w):
        length=math.hypot(dx,dy);nx=-dy/length;ny=dx/length
        # Oblique maple lobes keep one rounded shoulder and an irregular stepped tip.
        outline=[(.02,.12),(.18,.61),(.38,.88),(.54,.88),(.67,.69),(.81,.51),(.95,.22),(1,0),(.86,.04),(.91,-.21),(.80,-.27),(.82,-.43),(.59,-.75),(.39,-.85),(.23,-.66),(.09,-.37)]
        return [(cx+dx*t+nx*w*v,cy+dy*t+ny*w*v) for t,v in outline]
    for i,(dx,dy,w) in enumerate(arms):
        pts=blade(dx,dy,w);poly(im,pal[2],[(a+1,b+3) for a,b in pts])
    for i,(dx,dy,w) in enumerate(arms):
        pts=blade(dx,dy,w);poly(im,[pal[4],pal[3],pal[4],pal[4],pal[3],pal[4],pal[3],pal[3]][i],pts)
    poly(im,pal[4],[(cx-16,cy-4),(cx-4,cy-10),(cx+11,cy-5),(cx+19,cy+3),(cx+11,cy+10),(cx-10,cy+9),(cx-20,cy+3)])
    record(name,im,(cx,cy+6),'maple foliage',owner='canopy breeze')
im=image(18,18)
ellipse(im,'#4a251b',(0,0,17,17));ellipse(im,'#b66925',(1,1,15,15));ellipse(im,'#f5a647',(3,2,13,12));ellipse(im,'#97501d',(5,4,12,12));ellipse(im,'#56301b',(7,6,10,10))
record('lintel-peg',im,(8,8),'bronze')
(ART.parent/'parts.json').write_text(json.dumps(parts,indent=2))
