"""Register the Copper Maple character drawings on the existing motion rig."""
from pathlib import Path
import re

import numpy as np
from PIL import Image, ImageChops, ImageDraw, ImageOps

from build import HERE, NEAREST, indexed
from registered_charlie import RAMPS

POSES = {
    "down":0, "down-right":1, "right-down-late":1, "right-down-early":2, "right":3,
    "right-up-early":4, "up-right":5, "right-up-late":6, "up":7,
    "down-left":1, "left-down-late":1, "left-down-early":2, "left":3,
    "left-up-early":4, "up-left":5, "left-up-late":6,
}


def cell(sheet, col, row, nx, ny):
    w,h = sheet.size
    return sheet.crop((col*w//nx,row*h//ny,(col+1)*w//nx,(row+1)*h//ny))


def cluster(image, width, step=2, colors=18):
    image = image.convert("RGBA")
    image.putalpha(image.getchannel("A").point(lambda a: 255 if a>=170 else 0))
    image = image.crop(image.getbbox())
    logical_width = max(1,round(width/step))
    reduced = image.resize((logical_width,max(1,round(logical_width*image.height/image.width))),Image.Resampling.BOX)
    reduced.putalpha(reduced.getchannel("A").point(lambda a: 255 if a>=140 else 0))
    # The working sheet has occasional flecks from the neighboring cell. Keep the
    # connected bough or face; stray islands otherwise reveal a rectangular cut.
    alpha = reduced.getchannel("A")
    remaining = alpha.copy()
    largest = None
    largest_area = 0
    while remaining.getbbox():
        bx,by,ex,ey = remaining.getbbox()
        seed_x = next(x for x in range(bx,ex) if remaining.getpixel((x,by)))
        previous = remaining.copy()
        ImageDraw.floodfill(remaining,(seed_x,by),0)
        island = ImageChops.subtract(previous,remaining)
        area = island.histogram()[255]
        if area>largest_area:
            largest,largest_area = island,area
    reduced.putalpha(largest)
    reduced = indexed(reduced,colors)
    return reduced.resize((reduced.width*step,reduced.height*step),NEAREST)


# Measured on the eight 100 px wide head drawings. Far eyes stay narrow in profile.
IRISES = [
    [(28,51,12,12),(74,50,12,12)], [(49,48,15,13),(94,45,6,12)],
    [(63,43,14,13),(94,39,4,8)], [(59,40,14,12)],
    [(78,42,10,12)], [(95,38,5,10)], [], [],
]


def register_irises(face,index):
    ratio=face.width/100
    draw=ImageDraw.Draw(face)
    bounds=[]
    for cx,cy,w,h in IRISES[index]:
        x=round((cx-w/2)*ratio)
        y=round((cy-h/2)*ratio)
        w=max(2,round(w*ratio))
        h=max(3,round(h*ratio))
        draw.ellipse((x,y,x+w-1,y+h-1),fill="#eab04d")
        radius=max(1,w//5)
        draw.ellipse((x+w//2-radius,y+2,x+w//2+radius,y+h-3),fill="#261e18")
        bounds.append((x,y,w,h))
    return bounds


def recolor(image, profile):
    if profile=="gold":
        return image.copy()
    arr = np.array(image)
    rgb = arr[:,:,:3].astype(int)
    r,g,b = rgb.transpose(2,0,1)
    green = (g>=r-3)&(g>b+9)&(arr[:,:,3]>0)
    tone = np.interp(g,[30,53,70,90,112,150],range(6)).round().astype(int)
    ramp = np.array([tuple(bytes.fromhex(c)) for c in RAMPS[profile]])
    arr[green,:3] = ramp[tone[green]]
    return Image.fromarray(arr)


def set_eyes(script, eyes):
    source = script.read_text()
    rows = [f'\t"{pose}": ['+', '.join('Rect2i(%d, %d, %d, %d)' % b for b in boxes)+'],'
            for pose,boxes in eyes.items() if boxes]
    source = re.sub(r'const EYES := \{.*?\n\}', 'const EYES := {\n'+'\n'.join(rows)+'\n}',source,flags=re.S)
    # The special large painted socket belongs to the former face drawing.
    source = re.sub(r'\tif closed and facing == "left-down-late".*?(?=\tvar visible_eyes)', '',source,flags=re.S)
    script.write_text(source)


def bite(head,index,stage,mirror):
    opened = {"open":7,"opening":4,"close":0,"chew":3,"chew-relaxed":1}[stage]
    if not opened or index>=6:
        return head.copy()
    area = head.getbbox()
    face = head.crop(area)
    if mirror:
        face = ImageOps.mirror(face)
    w,h = face.size
    split = round(h*.77)
    # Reveal the mouth between the fixed muzzle and moving cream jaw.
    x0 = 0 if index==0 else round(w*.33)
    lower = face.crop((x0,split,w,h))
    expanded = Image.new("RGBA",(w,h+opened))
    expanded.paste(face,(0,0))
    for y in range(opened):
        seam = face.crop((x0,split,w,split+1))
        fill = Image.new("RGBA",seam.size,"#47252e" if y<opened-2 else "#a45356")
        fill.putalpha(seam.getchannel("A"))
        expanded.paste(fill,(x0,split+y))
    expanded.paste(lower,(x0,split+opened))
    if mirror:
        expanded=ImageOps.mirror(expanded)
    out = Image.new("RGBA",head.size)
    out.paste(expanded,area[:2])
    return out


def body_material(size,profile):
    w,h=size
    y,x=np.mgrid[:h,:w]
    # The mesh wraps native columns 81..129. Both ends must meet in olive paint.
    phase=(x-81)%49
    ramp=np.array([tuple(bytes.fromhex(c)) for c in RAMPS[profile]],dtype=np.uint8)
    boundary=6+2*((phase//8)%3==0)
    tone=np.select([y<3,y<boundary,y<h-7,y<h-3],[3,4,3,2],default=1)
    rgb=ramp[tone]
    diamond=abs(phase-24)+abs(y-h//2)
    rgb[diamond<=10]=[194,130,55]
    rgb[diamond<=7]=[245,181,76]
    rgb[(diamond<=5)&(y<=h//2)]=[255,214,123]
    return Image.fromarray(rgb).convert("RGBA")


def build_character(dest):
    art=dest/"game/sluice/art"
    sheet=Image.open(HERE/"masters/turns.png")
    scarf=Image.open(HERE/"charlie/bandana.png")
    eyes={}
    for pose,index in POSES.items():
        template=Image.open(art/"heads"/(pose+"-skin.png")).convert("RGBA")
        x,y,ex,ey=template.getbbox()
        drawing=cell(sheet,index%4,index//4,4,2)
        face=cluster(drawing,ex-x)
        mirror="left" in pose
        boxes=register_irises(face,index)
        if mirror:
            face=ImageOps.mirror(face)
            boxes=[(face.width-bx-bw,by,bw,bh) for bx,by,bw,bh in boxes]
        head=Image.new("RGBA",template.size)
        head.paste(face,((x+ex-face.width)//2,ey-face.height))
        eyes[pose]=sorted((bx+(x+ex-face.width)//2,by+ey-face.height,bw,bh) for bx,by,bw,bh in boxes)
        for profile in RAMPS:
            folder=art/"heads" if profile=="gold" else art/"personalities"/profile/"heads"
            skin=recolor(head,profile)
            skin.save(folder/(pose+"-skin.png"))
            bites=art/"heads/bite" if profile=="gold" else folder.parent/"bite"
            for stage in ("open","opening","close","chew","chew-relaxed"):
                bite(skin,index,stage,mirror).save(bites/(pose+"-"+stage+".png"))
            if pose in ("up","down","left","right"):
                fallen=art/"heads/defeat" if profile=="gold" else folder.parent/"defeat"
                targets=[fallen/(pose+".png")]
                if profile=="gold":
                    targets += [p for p in fallen.glob("*/"+pose+".png")]
                for target in targets:
                    old=Image.open(target).convert("RGBA")
                    fx,fy,rx,by=old.getbbox()
                    fallen_head=skin.crop(skin.getbbox())
                    fallen_head=ImageOps.contain(fallen_head,(rx-fx,by-fy),NEAREST)
                    rest=Image.new("RGBA",old.size)
                    rest.paste(fallen_head,((fx+rx-fallen_head.width)//2,by-fallen_head.height))
                    rest.save(target)
        for folder in [art/"heads/bandana",art/"heads"]:
            dye_path=folder/(pose+"-dye.png")
            dye=Image.open(dye_path).convert("RGBA")
            cx,cy,cr,cb=dye.getbbox()
            cloth=ImageOps.contain(ImageOps.mirror(scarf) if mirror else scarf,(cr-cx,cb-cy),NEAREST)
            full=Image.new("RGBA",dye.size)
            full.paste(cloth,((cx+cr-cloth.width)//2,cb-cloth.height))
            full.save(folder/(pose+"-cloth.png"))
            pix=np.array(full)
            value=(pix[:,:,0].astype(float)*128/221).round().clip(0,255).astype(np.uint8)
            pix[:,:,:3]=value[:,:,None]
            Image.fromarray(pix).save(dye_path)
    for profile in RAMPS:
        path=art/"body/source-back-paint.png" if profile=="gold" else art/"personalities"/profile/"back.png"
        body_material(Image.open(path).size,profile).save(path)
    cream=Image.new("RGBA",(368,5),"#f4dfb4")
    ImageDraw.Draw(cream).line((0,4,367,4),fill="#bfa882")
    cream.save(art/"body/source-cream-paint.png")
    set_eyes(dest/"game/sluice/presentation/sluice_blink.gd",eyes)
    return eyes


def dress_clearing(dest):
    maple=dest/"debug/sluice/autumn/maple"
    copper=maple/"sprites/copper"
    canopies=Image.open(HERE/"masters/canopies.png")
    for name,index in {"crown_crimson":0,"crown_amber":1,"crown_gold":1,"crown_garnet":2,
                       "crown_copper":3,"crown_rust":3}.items():
        sprite=cluster(cell(canopies,index%2,index//2,2,2),300,step=3,colors=12)
        sprite.save(copper/(name+".png"))
    # Reconstruct the landmark around one lintel and one pair of roots.
    # The previous recipe drew the same beam at both the roof and lintel sockets.
    gate=maple/"components/gate.tscn"
    source=gate.read_text()
    for node in ("Roof","WestPost","EastPost"):
        source=re.sub(r'(\[node name="'+node+r'"[^\n]+\]\n)',r'\1visible = false\n',source)
    gate.write_text(source)
    giant=maple/"first_bites_giant.tscn"
    source=giant.read_text().replace('[node name="Collar" type="Sprite2D" parent="."]',
        '[node name="Collar" type="Sprite2D" parent="."]\nvisible = false')
    source=source.replace("Vector2(-469, -157)","Vector2(-349, -157)").replace(
        "Vector2(125, -162)","Vector2(63, -152)")
    giant.write_text(source)
    # Author the clearings and clusters in source-image coordinates; translate uniformly to board space.
    scene=maple/"first_bites.tscn"
    header=scene.read_text().split('[node name="MapleSanctuary"',1)[0]
    nodes=['[node name="MapleSanctuary" type="Node2D"]\nscript = ExtResource("s_composition")']
    def group(name,parent=".",sort=False):
        nodes.append(f'[node name="{name}" type="Node2D" parent="{parent}"]'+('\ny_sort_enabled = true' if sort else ''))
    def position(px,py):
        return round((px-360)*62/68.4),round((py-200)*62/68.4)
    def instance(name,kind,parent,px,py,scale=1):
        x,y=(403,0) if parent=="Grounded/Shrine" else position(px,py)
        nodes.append(f'[node name="{name}" parent="{parent}" instance=ExtResource("{kind}")]\nposition = Vector2({x}, {y})\nscale = Vector2({scale}, {scale})')
    def crown(name,parent,kind,px,py,scale=1,wind=False):
        x,y=position(px,py)
        node=f'[node name="{name}" type="Sprite2D" parent="{parent}"]\ntexture = ExtResource("{kind}")\nposition = Vector2({x}, {y})\nscale = Vector2({scale}, {scale})'
        if wind:
            node+='\nscript = ExtResource("s_foliage")\nreach = 2.0'
        nodes.append(node)
    group("OuterForest")
    kinds=["crown_crimson","crown_copper","crown_garnet","crown_amber"]
    # Continue the surrounding forest beyond the approval frame for portrait/ultrawide.
    for row in range(-8,19):
        for col in range(-7,15):
            px=col*195+(row%2)*95
            py=row*87
            if -90<px<1725 and -68<py<1045:
                continue
            crown(f"Outer_{col+8}_{row+8}","OuterForest",kinds[(3*col+row)%4],px,py,1.13)
    group("GroundLeaves")
    group("Grounded",sort=True)
    for name in ("Woodland","EdgeTrees","Shrine","Ruins"):
        group(name,"Grounded",True)
    for name,kind in [("GiantMaple","c_giant"),("Exit","c_gate"),("SillRoots","sill_roots")]:
        instance(name,kind,"Grounded/Shrine",804,200)
    for i,(kind,px,py,s) in enumerate([
        ("boulder",322,172,.84),("fern",411,155,1.12),("bush",470,177,.74),
        ("fern",1194,151,1.08),("bush",1110,191,.67),("boulder",1228,192,.76),
        ("boulder",218,448,1),("fern",254,455,.72),("block",1355,424,.92),
        ("fern",1407,421,.88),("boulder",240,752,1.15),("fern",254,816,.88),
        ("tablet",1310,853,.94),("bracken",1256,865,.78),("fern",424,917,.98),
        ("bush",463,940,.8),("block",319,915,.73),("fern",1145,910,.88)]):
        instance("Prop"+str(i),"c_"+kind,"Grounded/Ruins",px,py,s)
    for name,x,y in [("WestRunner",80,658),("EastRunner",1538,598)]:
        instance(name,"c_sapling","Grounded/Woodland",x,y,1.1)
    for i,(x,y) in enumerate([(155,317),(278,466),(316,480),(381,205),(463,221),(640,207),
                                (950,206),(1083,213),(1202,205),(1306,552),(1342,566),
                                (205,610),(167,669),(310,825),(344,818),(386,837),
                                (1123,836),(1154,848),(1249,873),(220,901)]):
        instance("Leaf"+str(i),["c_scarlet","c_honey","c_tangerine"][i%3],"GroundLeaves",x,y,.85+(i%3)*.08)
    group("Offerings")
    for name,kind,x,y in [("Apple","plinth",804,645),("Pear","dais",1010,371),("Berries","terrace",599,371)]:
        instance(name,"c_altar_"+kind,"Offerings",x,y)
    # Set the exact session cells even before bind_board is called.
    for i,node in enumerate(nodes):
        for name,xy in [("Apple","403, 403"),("Berries","217, 155"),("Pear","589, 155")]:
            if node.startswith(f'[node name="{name}" '):
                nodes[i]=re.sub(r'position = Vector2\([^)]*\)',f'position = Vector2({xy})',node)
    group("NearCanopy")
    border=[
        (0,80,36,1.62),(3,200,-12,1.05),(2,496,-54,1.35),(0,1149,-65,1.45),(3,1462,18,1.65),
        (0,113,171,1.28),(2,47,257,1.27),(0,49,322,1.07),(3,19,434,1.45),
        (3,70,508,1.15),(2,-4,589,1.35),(0,20,787,1.47),(2,53,858,1.05),
        (0,122,935,1.34),(3,636,1005,1.04),(0,970,1012,1.14),(2,324,1013,1.23),
        (0,1510,126,1.26),(3,1540,224,1.23),(2,1592,319,1.37),
        (3,1621,407,1.18),(0,1589,535,1.4),(2,1582,651,1.1),(0,1432,728,1.24),
        (3,1581,769,1.2),(3,1516,880,1.27),(0,1372,960,1.38)]
    for i,(k,x,y,s) in enumerate(border):
        crown("Bough"+str(i),"NearCanopy",kinds[k],x,y,s,True)
    scene.write_text(header+'\n\n'.join(nodes)+'\n')
    # Most of the design's illumination is painted into the pigments. Keep the weather clock,
    # leaf drift and wind mechanics, with a restrained streak opacity.
    forest=maple.parent/"forest.gd"
    forest.write_text(forest.read_text().replace('0.38-0.15*strand','0.13-0.05*strand'))
