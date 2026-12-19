"""Assemble First Bites in native painting coordinates. The threshold is instanced intact."""
import json,math
from pathlib import Path
from PIL import Image,ImageDraw,ImageFilter
import numpy as np
D=Path(__file__).resolve().parent
SLICE=D.parent/'forest-maple-slice-01'
P=json.loads((SLICE/'manifest.json').read_text())['parts']
def prepare(key,path,width,pivot,grade):
    im=Image.open(path).convert('RGBA')
    box=im.getchannel('A').point(lambda a:255*(a>148)).getbbox()
    im=im.crop(box);height=2*round(width/2*im.height/im.width)
    im=im.resize((width//2,height//2),Image.Resampling.LANCZOS)
    a=np.array(im);mask=a[:,:,3]>147
    rgb=np.uint8(np.clip(a[:,:,:3]*grade,0,255))
    palette=Image.fromarray(rgb[mask][None,:]).quantize(46)
    im=Image.fromarray(rgb).quantize(palette=palette,dither=Image.Dither.NONE).convert('RGBA')
    im.putalpha(Image.fromarray(np.uint8(mask)*255));im=im.resize((width,height),Image.Resampling.NEAREST)
    im.save(D/'sprites'/(key+'.png'));P[key]={'pivot':[round(pivot[0]*width),round(pivot[1]*height)],'size':[width,height]}
prepare('offering',D/'sources/altar.png',116,(.50,.45),(.98,.90,.85))
prepare('bank-trunk',D/'sources/bank.png',188,(.75,.96),(.89,.81,.80))
prepare('young-fern',SLICE/'sources/fern-refined.png',32,(.49,.96),(.88,.80,.70))
# A low-contrast soil glaze extends the light treatment into the clearing.
w,h=224,65;y,x=np.mgrid[:h,:w]
u=(x-105)/106;v=(y-33+.21*(x-105))/15
swath=np.maximum(0,1-u*u-v*v)**1.2
cloud=np.maximum(0,1-((x-100)/102)**2-((y-30+.19*(x-100))/31)**2)
alpha=np.uint8(np.clip(swath*34+cloud**2*17,0,255))
glaze=Image.new('RGBA',(w,h),(169,69,30));glaze.putalpha(Image.fromarray(alpha))
glaze.resize((w*2,h*2),Image.Resampling.NEAREST).save(D/'sprites/clay-drift.png')
P['clay-drift']={'pivot':[0,0],'size':[w*2,h*2]}
pdir=D/'prefabs';pdir.mkdir(exist_ok=True)
def write(name,refs,lines):
    headers=[f'[ext_resource type="{typ}" path="res://{path}" id="{i}"]' for path,(typ,i) in refs.items()]
    (pdir/(name+'.tscn')).write_text('\n'.join(['[gd_scene format=3]','',*headers,'',*lines,'']))
def ref(refs,path,typ):
    if path not in refs:refs[path]=(typ,len(refs)+1)
    return f'ExtResource("{refs[path][1]}")'
def vec(p):return 'Vector2(%s, %s)'%tuple(p)
for k in ['offering','bank-trunk','young-fern','clay-drift']:
    refs={};tex=ref(refs,'sprites/'+k+'.png','Texture2D')
    write(k,refs,[f'[node name="{k}" type="Node2D"]','texture_filter = 1','',
         '[node name="Art" type="Sprite2D" parent="."]','centered = false','texture = '+tex,'offset = '+vec([-i for i in P[k]['pivot']])])
groups={}
def part(group,k,x,y,z,t=1,flip=False):
    groups.setdefault(group,[]).append((k,x,y,z,t,flip))
# Rear wood, then foliage planes, with a few gaps revealing trunks and roots.
for i,(x,y,flip) in enumerate([(106,386,False),(96,661,False),(47,868,False),(1393,370,True),(1432,593,True),(1367,799,True)]):
    part('RootedBanks','bank-trunk',x,y,-36,.86 if i%2 else .96,flip)
for k,x,y,flip in [('red',15,291,True),('red',-4,391,False),('red',-21,540,True),('red',-11,674,False),('red',6,796,True),
                    ('red',1456,260,False),('red',1463,366,True),('red',1459,482,False),('copper',1463,605,True),('red',1450,739,False),('red',1411,853,True)]:
    part('BankUndersides',k,x,y,-39,.48,flip)
for x,y,k,t,flip in [
 (11,295,'red',.66,True),(14,361,'copper',.92,False),(36,427,'copper-fan',1.03,True),(111,474,'copper',.87,False),
 (-15,549,'red',.77,False),(-1,669,'red-fan',1,True),(86,725,'red',.92,True),(-8,795,'red',.73,False),
 (1117,42,'red-fan',.94,True),(1252,68,'copper',.80,True),(1327,56,'copper-fan',1,False),(1433,96,'red',.88,True),
 (1280,181,'copper-fan',1.04,True),(1420,225,'red-fan',1,False),(1441,323,'red',.78,True),
 (1384,437,'red-fan',.98,False),(1397,516,'copper',.90,True),(1294,598,'copper-fan',1,False),
 (1328,667,'red',.83,True),(1234,694,'red-fan',.75,False),(1427,736,'copper-fan',1,True),
 (1373,806,'copper',.84,False),(1336,861,'red-fan',1,False)]:
    part('MapleBanks',k,x,y,3 if k.endswith('fan') else 2,t,flip)
for x,y,k,flip in [(1009,178,'stone',True),(1104,181,'fern',False),(205,413,'stone',True),(256,442,'fern',True),
 (225,704,'stone',False),(217,833,'fern',True),(1252,396,'stone',False),(1316,374,'fern',False),
 (1260,813,'stone',True),(1150,874,'fern',True)]:
    part('BankUnderstory',k,x,y,-6,1,flip)
for i,(x,y,k,t) in enumerate([(-15,910,'copper',.9),(106,941,'red',.75),(240,883,'red',.87),(382,870,'red-fan',.93),
 (503,937,'red',.82),(613,916,'copper',.95),(697,864,'copper-fan',1),(774,916,'copper-fan',.98),
 (925,895,'red',.94),(1045,923,'red-fan',.9),(1125,939,'red',.75),(1283,917,'red',.88),(1429,888,'red-fan',1)]):
    part('NearMaples',k,x,y,8+i%3,t,i%3==1)
# Continue vegetation beyond the native landscape in expanded or fitted windows.
# Outer banks turn around individual trunks. The alternation of tall pockets of
# shade and sun-facing fans follows the portrait painting beyond the native crop.
stands=[(-20,-64,False),(219,-103,True),(477,-145,False),(712,-42,True),(946,-110,False),
        (1207,-92,True),(1458,-35,False),(128,-352,False),(434,-406,True),(657,-335,True),
        (948,-387,False),(1234,-344,True),(1479,-392,False),
        (12,1113,True),(237,1099,False),(536,1137,True),(852,1100,False),(1096,1088,True),
        (1391,1108,False),(49,1350,False),(344,1360,True),(623,1395,False),
        (874,1346,True),(1094,1386,False),(1378,1373,True)]
for i,(x,y,flip) in enumerate(stands):
    bias=-1 if flip else 1
    part('OuterCanopy','bank-trunk',x,y,-56,.66,flip)
    for j,(dx,dy) in enumerate([(-40,-141),(62,-166),(-88,-94),(39,-65)]):
        k=['red','red-fan','copper','red','copper-fan'][(i*3+j)%5]
        tone=[.51,.58,.71,.81][j]+.04*(i%3)
        part('OuterCanopy',k,x+bias*dx,y+dy+(i*13+j*9)%25,-55+j,tone,flip)
for x in [-132,1586]:
    for i in range(11):
        part('OuterCanopy','red' if i%3 else 'copper',x+(i*13)%43,-56+i*99,-58,.55,i%2==1)
for x,y in [(806,363),(677,586),(235,465),(1023,534),(493,230)]:
    part('Shafts','clay-drift',x,y,-77)
refs={}
for x,y in [(-58,13),(55,13)]:part('AltarParts','young-fern',x,y,-2,.95,x>0)
part('AltarParts','offering',0,0,0)
def group_scene(name,items):
    refs={};body=[f'[node name="{name}" type="Node2D"]','texture_filter = 1','']
    for i,(k,x,y,z,t,flip) in enumerate(items):
        dep=ref(refs,'prefabs/'+k+'.tscn','PackedScene')
        body += [f'[node name="{k}-{i}" parent="." instance={dep}]','position = '+vec((x,y)),f'z_index = {z}']
        if t!=1:body.append(f'modulate = Color({t},{t},{t},1)')
        if flip:body.append('scale = Vector2(-1,1)')
        body.append('')
    write(name,refs,body)
for name,items in groups.items():group_scene(name,items)
refs={};soil=ref(refs,'sprites/soil.png','Texture2D');shade=ref(refs,'shade.gdshader','Shader');script=ref(refs,'forest_map.gd','Script');shutter=ref(refs,'shutter.gdshader','Shader')
lines=['[sub_resource type="ShaderMaterial" id="NorthShadow"]','shader = '+shade,'shader_parameter/woodland = true','',
       '[node name="FirstBitesMap" type="Node2D"]','texture_filter = 1','script = '+script,'shutter = '+shutter,'',
       '[node name="Soil" type="Sprite2D" parent="."]','position = Vector2(-4096,-4096)','z_index = -100','texture_repeat = 2','centered = false','texture = '+soil,'region_enabled = true','region_rect = Rect2(0,0,10240,10240)','',
       '[node name="NorthShade" type="Polygon2D" parent="."]','z_index = -81','material = SubResource("NorthShadow")','polygon = PackedVector2Array(-4096,-4096,6144,-4096,6144,266,-4096,266)','']
# Preserve original root/gate slice nodes with all their local contacts and source registration.
for group in ['Floor','RearCanopy','Maple','Gate','Understory','Canopy']:
    dep=ref(refs,'prefabs/section-'+group+'.tscn','PackedScene')
    lines += [f'[node name="{group}" parent="." instance={dep}]','']
for group in groups:
    if group=='AltarParts':continue
    dep=ref(refs,'prefabs/'+group+'.tscn','PackedScene')
    lines += [f'[node name="{group}" parent="." instance={dep}]','']
dep=ref(refs,'prefabs/AltarParts.tscn','PackedScene')
for name,x,y in [('Berries',544,328),('Pear',916,328),('Crabapple',730,576)]:
    lines += [f'[node name="{name}Altar" parent="." instance={dep}]','position = '+vec((x,y)),'z_index = -8','']
write('first-bites-map',refs,lines)
