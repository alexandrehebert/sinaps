"""Assemble only locally authored assets, with contact-space coordinates on a two-pixel grid."""
from pathlib import Path
import json, math, random
from PIL import Image,ImageDraw
D=Path(__file__).resolve().parent
P=json.loads((D/'parts.json').read_text())
G={}
def art(k,x=0,y=0,z=0,flip=False,turn=0):return dict(sprite=k,at=[x,y],z=z,flip=flip,turn=turn)
def prefab(k,x=0,y=0,z=0,flip=False):return dict(prefab=k,at=[x,y],z=z,flip=flip)
def joint(name,x,y,child):return dict(socket=name,at=[x,y],z=0,children=child)
def marker(k,x,y):return joint(k,x,y,[])
def cast(x,y,rx,ry,z=-2,alpha=85):return dict(contact=[rx,ry],at=[x,y],z=z,alpha=alpha)
def canopy_shade(x,y,rx,ry):
    return [cast(x+i,y+i,rx-i*6,ry-i*3,-71,8+i) for i in range(6)]
def component(k,nodes):G[k]=nodes
for k,wood,crown,secondary,canopy,side in [
 ('red-fork-maple','crooked-bole','spreading-ruby','wine-shelf',(-1,-112),(-37,-81)),
 ('copper-column','maple-bole','hanging-copper','ember-fork',(4,-139),(43,-109)),
 ('leaning-ember','leaning-bole','ember-fork','leaning-crimson',(46,-124),(67,-81))]:
    G[k]=canopy_shade(4,-28,75,53)+[cast(0,0,35,8),art('surface-root',-1,-32,-1),art(wood,0,-8,2),
          art('claw-root',0,-55,0,True),art('forked-limb',-2 if k!='leaning-ember' else 41,-76,1,side[0]<0),
          joint('CrownSeat',*canopy,[art(crown,z=5)]),
          joint('SideBough',*side,[art(secondary,z=4)]),marker('Soil',0,0)]
G['rooted-hero-maple']=canopy_shade(0,-29,147,62)+[cast(0,-4,121,11),art('buttress-root',-44,-78,4),art('buttress-root',47,-76,4,True),
    art('maple-bole',-47,-34,8),art('maple-bole',47,-34,8,True),art('sweeping-limb',-69,-68,3,True),
    art('forked-limb',59,-59,3),art('running-root',-66,-68,5),art('running-root',76,-71,5,True),art('flared-buttress',-45,-52,6),art('flared-buttress',48,-54,6,True),
    art('claw-root',-40,-57,6),art('claw-root',39,-55,6,True),
    joint('WesternBough',-91,-115,[art('wine-shelf',-13,8,7),art('spreading-ruby',-41,4,10)]),
    joint('EasternBough',97,-117,[art('leaning-crimson',11,1,8),art('ember-fork',58,-2,10)]),
    joint('CrownFork',0,-170,[art('hanging-copper',-44,0,8),art('spreading-ruby',27,10,8)]),
    marker('DoorSeat',0,0),marker('Soil',0,0)]
G['maple-door']=[art('door-recess',0,1),joint('WestHinge',0,0,[art('plank-west',z=1),art('bronze-ring',-9,-34,2)]),
                joint('EastHinge',0,0,[art('plank-east',z=1),art('bronze-ring',9,-34,2)]),
                art('crossbeam',-40,-77,2),art('crossbeam',40,-77,2)]
G['maple-door']+=[art('lintel-peg',-57,-76,4),art('lintel-peg',57,-76,4)]
for side in [-1,1]:
    for i in range(3):G['maple-door'].append(art('jamb-block',side*43,-2-15*i,3))
for i in range(9):G['maple-door'].append(art('arch-'+str(i+1),0,-32,4))
G['first-bites-gate']=[prefab('rooted-hero-maple'),joint('DoorSeat',0,0,[prefab('maple-door',z=12)])]
for name,left,right in [('broad-offering',-34,34),('low-offering',-31,32)]:
    G[name]=[cast(1,2,36,5),art('grass-tussock',left,1),art('grass-tussock',right,-1,0,True),
             art('plinth-bed',0,0,1),art('plinth-top',0,-3,2),marker('ForageSeat',0,-9)]
    if name=='low-offering':G[name].append(art('maple-litter',31,2,3))
G['river-spur']=[art('stream-spur'),art('stream-bend',0,31),art('stream-fill',35,0,-1),art('stream-fill',35,31,-1),
                  art('water-glint',38,34,2),art('reed-tuft',2,28,1),art('flat-skerry',2,58,1),marker('Extend',0,62)]
G['ravine-ledge']=[art('chasm-shelf'),art('chasm-spur',0,31),art('chasm-fill',35,0,-1),art('chasm-fill',35,31,-1),
                   art('split-stone',-7,17,1),art('grass-tussock',-4,57,1),marker('Extend',0,62)]
G['sanctuary-seat']=[art('votive-pillar',-41,0),art('votive-pillar',41,0),prefab('broad-offering',0,7,1),
                    joint('Trigger',0,-6,[art('sleeping-seal',z=5)]),marker('Light',0,-6)]
G['brook-grove']=[prefab('red-fork-maple',0,-5),art('windfall-log',27,4,8),art('wood-aster',-19,2,9),art('sickle-fern',41,2,9)]
G['upland-grove']=[prefab('leaning-ember'),art('ochre-boulder',-20,6,8),art('bracken-fan',16,6,9),art('fallen-spray',34,8,9)]
floor=[]
for j in range(8):
    for i in range(12):floor.append(art('clay-'+str((i*11+j*7+i*j)%4),62*i,62*j,-100))
G['woodland-floor']=floor
G['first-bites']=[prefab('woodland-floor'),art('sun-break',114,94,-75),art('slant-glade',96,129,-76),
                 art('slant-glade',-41,179,-76),art('clay-drift',370,219,-74),art('clay-drift',433,303,-74),
                 art('clay-drift',260,273,-74),art('copper-flakes',366,138,-70),art('copper-flakes',556,209,-70),
                 prefab('first-bites-gate',365,86,25)]
# A second small pool of direct light clears the tree roots.
G['first-bites'].append(art('sun-break',119,108,-74))
for x,y in [(181,137),(280,183),(384,224),(474,279),(303,309),(169,247)]:
    G['first-bites'].append(art('warm-clay-wash',x,y,-83))
# Connect the high canopy across the threshold, with the trunks and the masonry in front.
for k,x,y,z in [('wine-shelf',68,42,1),('leaning-crimson',133,20,2),('wine-shelf',206,26,2),('wine-shelf',259,-2,2),
                ('wine-shelf',462,-8,1),('wine-shelf',527,24,1),('leaning-crimson',554,6,2),('wine-shelf',620,31,2),
                ('wine-shelf',35,152,1),('wine-shelf',716,152,1),('wine-shelf',30,244,1),('wine-shelf',700,247,1),
                ('wine-shelf',13,322,1),('wine-shelf',698,339,1)]:
    G['first-bites'].append(art(k,x,y,z))
bank=[
 ('red-fork-maple',3,164,False),('copper-column',80,115,True),('leaning-ember',-20,246,True),
 ('red-fork-maple',25,324,True),('copper-column',-19,357,False),('red-fork-maple',5,428,False),
 ('copper-column',705,113,False),('red-fork-maple',747,212,True),('leaning-ember',728,279,False),
 ('red-fork-maple',739,368,True),('copper-column',717,428,True)]
for i,(k,x,y,flip) in enumerate(bank):G['first-bites'].append(prefab(k,x,y,4+i,flip))
for k,x,y,f in [
 ('spreading-ruby',15,66,False),('leaning-crimson',54,102,True),('hanging-copper',8,212,True),
 ('wine-shelf',12,263,False),('spreading-ruby',4,354,False),('wine-shelf',14,399,True),
 ('spreading-ruby',215,-7,False),('hanging-copper',90,-1,False),('wine-shelf',14,18,True),
 ('spreading-ruby',558,-3,True),('hanging-copper',659,5,False),('ember-fork',667,83,True),
 ('leaning-crimson',715,120,False),('spreading-ruby',714,219,False),('hanging-copper',699,278,True),
 ('ember-fork',655,313,False),('wine-shelf',658,352,False),('hanging-copper',723,368,True),
 ('spreading-ruby',698,418,False)]:
    G['first-bites'].append(art(k,x,y,22,f))
for k,x,y in [('copper-cascade',85,4),('carmine-umbrella',211,-4),('scarlet-spray',8,68),('carmine-umbrella',71,100),
              ('copper-cascade',26,204),('scarlet-spray',40,353),('carmine-umbrella',560,2),('copper-cascade',672,7),
              ('copper-cascade',639,76),('carmine-umbrella',697,117),('carmine-umbrella',692,218),('copper-cascade',661,294),
              ('scarlet-spray',711,397),('copper-cascade',320,442),('scarlet-spray',195,441)]:
    G['first-bites'].append(art(k,x,y,52 if y>430 else 24))
for k,x,y in [('ochre-boulder',142,89),('split-stone',502,90),('bracken-fan',167,81),
 ('sickle-fern',545,90),('sumac-shrub',224,86),('flat-skerry',91,196),('sickle-fern',121,219),
 ('ochre-boulder',101,349),('bracken-fan',104,415),('flat-skerry',626,191),('sickle-fern',652,186),
 ('ochre-boulder',629,398),('bracken-fan',576,432)]:
    G['first-bites'].append(art(k,x,y,32))
for i,(x,y,k) in enumerate([(13,463,'ember-fork'),(83,476,'wine-shelf'),(122,459,'spreading-ruby'),(205,452,'leaning-crimson'),
                    (281,468,'ember-fork'),(320,447,'hanging-copper'),(385,466,'spreading-ruby'),(461,454,'leaning-crimson'),
                    (518,470,'wine-shelf'),(618,452,'spreading-ruby'),(681,461,'wine-shelf')]):
    G['first-bites'].append(art(k,x,y,40+i%3,i%2==0))
# Board origin is odd in native pixels. Float halves here mean exact integer native placement.
for key,(x,y),form in [('wild-berries',(272,160),'broad-offering'),('golden-pear',(458,160),'low-offering'),('crabapple',(365,284),'broad-offering')]:
    G['first-bites'].append(joint(key+'Stand',x,y,[prefab(form,0,14,36),art(key,0,5,42),marker('CellCenter',0,0)]))
G['first-bites'].append(art('charlie-scale-study',241,346,50))
(D/'composition.json').write_text(json.dumps(G,indent=2))
