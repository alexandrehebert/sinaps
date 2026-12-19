"""Author native editable Godot scenes. Source positions use painting-space native pixels."""
from pathlib import Path
import json
D=Path(__file__).resolve().parent
data=json.loads((D/'manifest.json').read_text())
out=D/'prefabs';out.mkdir(exist_ok=True)
parts=data['parts'];layers=data['placements']
def write(k,refs,body):
    with (out/(k+'.tscn')).open('w') as f:
        f.write('[gd_scene format=3]\n\n')
        for path,(typ,i) in refs.items():f.write(f'[ext_resource type="{typ}" path="res://{path}" id="{i}"]\n')
        f.write('\n'+'\n'.join(body)+'\n')
def add(refs,key,typ):
    if key not in refs:refs[key]=(typ,len(refs)+1)
    return 'ExtResource("'+str(refs[key][1])+'")'
def vec(xy):return 'Vector2('+', '.join(map(str,xy))+')'
contacts={'fern':(17,4),'stone':(42,6),'fork':(54,7),'buttress':(115,13),'rear-bough':(125,19),'arch':(83,9),'red-sprig':(30,5)}
def quad(name,parent,rect,mat,z=0):
    x,y,w,h=rect
    return [f'[node name="{name}" type="Polygon2D" parent="{parent}"]',f'z_index = {z}',f'material = SubResource("{mat}")',f'polygon = PackedVector2Array({x},{y},{x+w},{y},{x+w},{y+h},{x},{y+h})','uv = PackedVector2Array(0,0,1,0,1,1,0,1)','']
for k,p in parts.items():
    refs={};tex=add(refs,'sprites/'+k+'.png','Texture2D');body=[]
    if k in contacts:
        sh=add(refs,'shade.gdshader','Shader')
        body.extend(['[sub_resource type="ShaderMaterial" id="Contact"]','shader = '+sh,'shader_parameter/radii = '+vec(contacts[k]),''])
    body.extend([f'[node name="{k}" type="Node2D"]','texture_filter = 1',''])
    if k in contacts:
        rx,ry=contacts[k];body+=quad('Contact','.',(-rx,-ry,2*rx,2*ry),'Contact',-1)
    body+=['[node name="Art" type="Sprite2D" parent="."]','centered = false','offset = '+vec([-v for v in p['pivot']]),'texture = '+tex,'','[node name="Mount" type="Marker2D" parent="."]','']
    write(k,refs,body)
groups={}
for i,p in enumerate(layers):groups.setdefault(p['group'],[]).append((i,p))
for group,items in groups.items():
    refs={};body=[f'[node name="{group}" type="Node2D"]','texture_filter = 1','']
    for i,p in items:
        k=p['key'];name='Fern' if k=='fern' else 'FrontFork' if k=='fork' else k+'-'+str(i)
        res=add(refs,'prefabs/'+k+'.tscn','PackedScene')
        body += [f'[node name="{name}" parent="." instance={res}]','position = '+vec(p['at']),f'z_index = {p["z"]}']
        if p['flip']:body.append('scale = Vector2(-1,1)')
        if p['tint']!=1:
            t=p['tint'];body.append(f'modulate = Color({t},{t},{t},1)')
        body.append('')
    write('section-'+group,refs,body)
refs={};soil=add(refs,'sprites/soil.png','Texture2D');sh=add(refs,'shade.gdshader','Shader');script=add(refs,'study.gd','Script')
body=['[sub_resource type="ShaderMaterial" id="Woodland"]','shader = '+sh,'shader_parameter/woodland = true','',
      '[node name="FirstBitesSlice" type="Node2D"]','texture_filter = 1','script = '+script,'',
      '[node name="SceneOrigin" type="Node2D" parent="."]','position = Vector2(-54,0)','',
      '[node name="Clay" type="Sprite2D" parent="SceneOrigin"]','z_index = -100','texture = '+soil,'texture_repeat = 2',
      'centered = false','region_enabled = true','region_rect = Rect2(0,0,896,384)','']
body+=quad('RearTreeShade','SceneOrigin',(0,0,900,266),'Woodland',-81)
for g in groups:
    res=add(refs,'prefabs/section-'+g+'.tscn','PackedScene');body += [f'[node name="{g}" parent="SceneOrigin" instance={res}]','']
write('first-bites-slice',refs,body)
