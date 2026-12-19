"""Cut First Bites from the approved populated painting. All placements use its pixel grid."""
import json
from pathlib import Path
import re

import numpy as np
from PIL import Image, ImageChops, ImageDraw, ImageFilter, ImageOps
from build import FRUIT, HERE, NEAREST
from copper_paint import POSES, bite, recolor
from registered_charlie import RAMPS

S = 806 / 888
OX, OY = 804 - 403 / S, 489 - 279 / S
MAP = Path("debug/sluice/autumn/maple")
TEX = "res://debug/sluice/autumn/maple/painting/"
HEAD = [(462,724),(465,711),(474,698),(486,693),(495,689),(514,689),(528,695),
        (540,704),(548,714),(551,728),(550,740),(545,747),(535,754),(516,757),
        (499,755),(481,752),(468,745),(461,736)]
SCARF = [(454,743),(461,741),(468,743),(478,747),(493,752),(510,755),(531,755),
         (530,764),(521,773),(507,789),(499,801),(495,802),(489,792),(479,775),
         (473,759),(467,759),(463,762),(454,757),(458,751)]
# Loose outer bounds. The ground connected to the clearing is flood-filled away
# before these masks partition the opaque foreground into independent drawings.
WEST = [(0,0),(320,0),(315,111),(358,188),(325,213),(330,260),(311,314),
        (252,368),(319,379),(341,497),(245,531),(222,590),(221,665),
        (306,690),(327,812),(313,843),(438,844),(560,878),(685,914),
        (705,978),(0,978)]
EAST = [(1608,0),(1302,0),(1270,135),(1263,219),(1286,294),(1297,354),
        (1352,360),(1345,437),(1363,488),(1281,497),(1282,594),(1366,614),
        (1330,665),(1252,709),(1248,775),(1214,829),(1156,842),(1067,890),
        (898,924),(873,978),(1608,978)]
NORTH = [(220,0),(1380,0),(1320,177),(1253,208),(1200,198),(1172,203),(1085,204),
         (995,197),(912,208),(869,194),(738,195),(688,208),(607,206),(529,202),
         (466,201),(411,198),(349,204),(295,186),(240,165)]
SOUTH = [(0,978),(0,899),(385,889),(532,909),(599,925),(687,891),(748,876),
         (799,906),(884,911),(912,941),(955,916),(1072,920),(1168,908),
         (1279,850),(1608,839),(1608,978)]
# Coordinates from the original screenshot. Newly exposed pixels under a HUD overlay
# are reconstructed with material samples from this same painting at 1:1.
def polygon(points):
    out=Image.new("L",(1608,978))
    ImageDraw.Draw(out).polygon(points,fill=255)
    return out


def clipped(image,mask):
    sprite=image.convert("RGBA")
    sprite.putalpha(mask)
    return sprite


def boxmask(box):
    return polygon([(box[0],box[1]),(box[2]-1,box[1]),(box[2]-1,box[3]-1),(box[0],box[3]-1)])


def patch(image,box,offset,mirror=False,feather=5):
    x,y,r,b=box
    u,v=offset
    area=image.crop((u,v,u+r-x,v+b-y))
    if mirror:
        area=ImageOps.mirror(area)
    mask=Image.new("L",area.size,255)
    if feather:
        pad=Image.new("L",(area.width+2*feather,area.height+2*feather))
        ImageDraw.Draw(pad).rectangle((2*feather,2*feather,area.width-1,area.height-1),fill=255)
        mask=pad.filter(ImageFilter.GaussianBlur(feather/2)).crop((feather,feather,feather+area.width,feather+area.height))
    image.paste(area,(x,y),mask)


def clean_reference(original):
    source=original.copy()
    for box,offset,mirror in [
        ((0,0,116,86),(181,2),True),((1484,0,1608,85),(46,2),True),
        ((1412,73,1608,218),(1,86),True),
        ((1374,587,1495,623),(1374,621),False),((0,923,377,978),(910,920),True)]:
        patch(source,box,offset,mirror,feather=4)
    # The touch ring is translucent. Keep the actual stone, leaves and soil
    # beneath it; sample radially across the thin rim and the opaque thumb.
    yy,xx=np.indices((978,1608))
    dx,dy=xx-1431,yy-490
    radius=np.hypot(dx,dy)
    rgba=np.asarray(source).astype(float).copy()
    inside=radius<94
    rgba[inside]=np.clip((rgba[inside]-np.array([55,31,28])*0.33)/0.67,0,255)
    for zone, distance in [((radius>90)&(radius<96),98), (radius<35,40)]:
        sx=np.rint(1431+dx*distance/np.maximum(1,radius)).astype(int)
        sy=np.rint(490+dy*distance/np.maximum(1,radius)).astype(int)
        rgba[zone]=rgba[sy[zone],sx[zone]]
    source=Image.fromarray(rgba.astype(np.uint8))
    # Preserve the wooden boards and arch under the Levels label; only repair its glyphs.
    arr=np.asarray(source).copy()
    zone=arr[36:56,770:838]
    text=(zone[:,:,0]>135)&(zone[:,:,1]>106)&(zone[:,:,2]>80)
    text=Image.fromarray(text.astype(np.uint8)*255).filter(ImageFilter.MaxFilter(5))
    source.paste(source.crop((770,56,838,76)),(770,36),text)
    return source


def ground_mask(image):
    arr=np.asarray(image).astype(np.int16)
    yy,xx=np.indices(arr.shape[:2])
    sample=(xx>370)&(xx<1235)&(yy>235)&(yy<785)
    for x,y,r,b in [(480,284,714,402),(900,280,1114,409),(696,552,911,679),(366,646,560,805)]:
        sample &= ~((xx>=x)&(xx<=r)&(yy>=y)&(yy<=b))
    bins=arr//5
    palette=np.zeros((53,53,53),bool)
    a,b,c=bins[sample].T
    palette[a,b,c]=True
    reachable=np.zeros(sample.shape,bool)
    for dx in (-1,0,1):
        for dy in (-1,0,1):
            for dz in (-1,0,1):
                reachable |= palette[np.clip(bins[:,:,0]+dx,0,52),np.clip(bins[:,:,1]+dy,0,52),np.clip(bins[:,:,2]+dz,0,52)]
    flood=Image.fromarray(reachable.astype(np.uint8)*255)
    for seed in [(804,482),(625,551),(980,251),(413,741),(1400,650)]:
        if flood.getpixel(seed)==255:
            ImageDraw.floodfill(flood,seed,128)
    return flood.point(lambda n:255 if n==128 else 0)


def run(dest):
    original=Image.open(HERE.parent/"concept.png").convert("RGB")
    source=clean_reference(original)
    out=dest/MAP/"painting"
    out.mkdir(exist_ok=True)
    manifest={}
    def save(name,mask,image=source):
        box=mask.getbbox()
        if not box:
            raise ValueError(name)
        clipped(image,mask).crop(box).save(out/(name+".png"))
        manifest[name]=list(box)
        return box

    floor_area=ground_mask(source)
    silhouette=ImageOps.invert(floor_area)
    # Repair guide marks on soil before deriving any scenery layers.
    floor=source.copy()
    for box,off in [((356,210,366,788),(344,210)),((1243,208,1253,790),(1232,208)),
                    ((366,794,1247,803),(366,784)),((357,196,1248,206),(357,224))]:
        patch(floor,box,off,feather=0)
    for box,off in [((495,289,702,402),(605,411)),((906,289,1109,405),(862,480)),
                    ((701,565,911,675),(763,682)),((365,644,562,808),(815,403))]:
        repaired=floor.copy()
        patch(repaired,box,off,feather=0)
        if box[0]==365:
            footprint=polygon([(366,735),(368,709),(385,654),(398,653),(416,701),(420,748),
                              (446,748),(456,721),(465,699),(486,683),(520,683),(549,703),
                              (560,739),(547,768),(515,793),(505,809),(485,808),(472,790),
                              (449,798),(394,793),(371,777)])
        else:
            x,y,r,b=box
            footprint=polygon([(x,y+0.65*(b-y)),(x+0.23*(r-x),y+0.33*(b-y)),
                               (x+0.33*(r-x),y),(x+0.69*(r-x),y),(x+0.78*(r-x),y+0.34*(b-y)),
                               (r,y+0.47*(b-y)),(r,b),(x,b)])
        floor.paste(repaired,mask=footprint.filter(ImageFilter.GaussianBlur(3)))
    # Only the soil remains under scenery. All decorations and litter are separate.
    outer=ImageChops.lighter(ImageChops.lighter(polygon(NORTH),polygon(SOUTH)),
                             ImageChops.lighter(polygon(WEST),polygon(EAST)))
    scenery=ImageChops.multiply(outer,silhouette)
    blank=Image.new("RGB",floor.size)
    tile=floor.crop((578,420,959,551))
    for y in range(0,978,tile.height):
        for x in range(0,1608,tile.width):
            blank.paste(tile,(x,y))
    floor.paste(blank,mask=scenery)
    # Partition the gate into frame, hardware-bearing leaves and recess; retain their true sizes.
    door=polygon([(736,188),(736,102),(740,80),(751,62),(765,52),(787,43),(819,43),
                  (842,49),(859,66),(870,88),(873,111),(873,188)])
    left=ImageChops.multiply(door,boxmask((0,0,805,978)))
    right=ImageChops.subtract(door,left)
    save("panel_west",left); save("panel_east",right)
    scenery=ImageChops.subtract(scenery,door)
    # Pull out whole identifiable items first. Remaining branch masses meet along their
    # painted silhouettes instead of being resized into pre-existing component canvases.
    pieces=[
        ("west_stone_fern",[(181,444),(184,401),(213,376),(263,372),(269,402),(320,409),(331,433),(308,460),(257,476),(216,463)]),
        ("west_flowers",[(180,834),(177,777),(199,756),(229,723),(272,711),(303,716),(314,783),(278,832)]),
        ("west_low_stone",[(192,752),(195,714),(219,694),(250,685),(279,704),(283,730),(248,761)]),
        ("east_stone_fern",[(1348,431),(1352,341),(1370,307),(1425,295),(1518,311),(1520,376),(1454,422),(1393,442)]),
        ("south_flowers",[(1310,863),(1325,817),(1366,789),(1395,801),(1394,855),(1375,877)]),
        ("north_fern_west",[(302,147),(299,82),(350,42),(399,22),(445,58),(423,89),(391,145),(356,170)]),
        ("north_fern_east",[(1152,57),(1182,48),(1243,67),(1300,67),(1306,105),(1257,156),(1211,164)]),
        ("north_stone_west",[(290,165),(296,136),(319,121),(351,129),(371,143),(365,177),(332,189)]),
        ("north_stone_east",[(1203,180),(1219,150),(1243,147),(1275,164),(1273,192),(1249,197)]),
        ("shrine_arch",[(585,0),(1020,0),(1020,40),(912,38),(912,200),(868,195),(731,195),(697,199),(696,41),(585,41)]),
        ("shrine_west_roots",[(342,198),(366,155),(458,91),(480,0),(699,0),(700,198),(587,215),(470,203)]),
        ("shrine_east_roots",[(906,0),(1101,0),(1115,68),(1190,108),(1214,182),(1190,207),(1023,203),(908,210)]),
    ]
    used=set()
    def take(name,mask):
        nonlocal scenery
        selected=ImageChops.multiply(scenery,mask)
        if selected.getbbox():
            save(name,selected)
            used.add(name)
            scenery=ImageChops.subtract(scenery,selected)
    for name,points in pieces:
        take(name,polygon(points))
    take("north_grove",polygon(NORTH))
    for side,shape in [("west",WEST),("east",EAST)]:
        for label,lo,hi in [("upper",0,375),("middle",375,575),("root",575,685),("lower",685,858),("foreground",858,978)]:
            take(side+"_"+label,ImageChops.multiply(polygon(shape),boxmask((0,lo,1608,hi))))
    take("south_foreground",polygon(SOUTH))
    # Dynamic dashes and actors must be absent from the floor even where repaired patches meet.
    for x,y,r,b in [(355,305,366,795),(1242,217,1253,796),(364,793,1247,804)]:
        if r-x<b-y:
            floor.paste(floor.crop((x-14,y,r-14,b)),(x,y))
        else:
            floor.paste(floor.crop((x,y-14,r,b-14)),(x,y))
    for i,(x,y,r,b) in enumerate([(232,306,257,336),(267,298,299,327),(296,337,323,362),
             (267,461,296,494),(301,453,332,482),(154,615,183,638),(177,592,205,616),
             (195,606,234,637),(253,659,296,692),(288,810,325,840),(321,801,365,835),
             (356,813,413,852),(1092,820,1142,853),(1129,830,1174,867),(1246,799,1287,841),
             (1283,567,1319,596),(1303,527,1339,555),(1310,288,1361,330),
             (446,199,488,229),(491,204,522,235),(627,192,669,222),(941,191,990,226),
             (1080,194,1123,226),(1127,191,1169,222)]):
        mask=ImageChops.multiply(boxmask((x,y,r,b)),silhouette)
        if mask.getbbox():
            save(f"litter_{i:02d}",mask);used.add(f"litter_{i:02d}")
            floor.paste(blank,mask=mask)
    # Wind uses isolated leaf pixels. The litter clusters remain at their painted locations.
    for label,point,box in [("wind_red",(283,312),(267,298,299,327)),("wind_gold",(308,350),(296,337,323,362))]:
        tile=original.crop(box)
        rgb=np.array(tile,dtype=float)
        rr,gg,bb=rgb.transpose(2,0,1)
        alpha=(rr>100)&(rr>1.65*gg)&(rr>2.7*bb)&((rr-gg)>55)
        tile.putalpha(Image.fromarray(alpha.astype(np.uint8)*255))
        tile.save(out/(label+".png"))
    floor.resize((round(1608*S),round(978*S)),NEAREST).save(out/"ground.png")
    for name,((sx,sy),points) in FRUIT.items():
        mask=polygon([(sx+round(x/2),sy+round(y/2)) for x,y in points])
        save(name,mask,original)
        item_box={"berries":(497,333,698,399),"pear":(908,332,1110,400),"crabapple":(700,608,908,672)}[name]
        tread_mask=ImageChops.multiply(boxmask(item_box),silhouette)
        # Underpaint the hidden tabletop with unobscured sandstone from this same altar.
        cleaned=source.copy()
        x,y,r,b=item_box
        samples={"berries":(550,354),"pear":(955,355),"crabapple":(752,631)}
        tx,ty=samples[name]
        cap=source.crop((tx,ty,tx+10,ty+7))
        for cy in range(y,b,7):
            for cx in range(x,r,10):
                cleaned.paste(cap,(cx,cy))
        art=source.copy()
        art.paste(cleaned,mask=mask.filter(ImageFilter.MaxFilter(3)))
        # Tread and leaf dressing follow the visible stone footprint, never the fruit silhouette.
        centers={"berries":(600,350),"pear":(1009,350),"crabapple":(804,626)}
        cx,cy=centers[name]
        tread_mask=ImageChops.subtract(tread_mask,mask)
        capmask=polygon([(cx-33,cy-12),(cx+34,cy-12),(cx+50,cy+4),(cx+33,cy+17),(cx-34,cy+17),(cx-50,cy+4)])
        tread_mask=ImageChops.lighter(tread_mask,capmask)
        save("altar_"+name,tread_mask,art)
    save("charlie_head",polygon(HEAD),original);save("charlie_scarf",polygon(SCARF),original)
    (out/"source_rects.json").write_text(json.dumps({"scale":S,"board_origin":[OX,OY],"pieces":manifest},indent=2))
    compose(dest,out,manifest,used)
    register_actors(dest,out,manifest)



def compose(dest,out,rects,used):
    root=dest/MAP
    ext=[]
    nodes=[]
    for name in sorted(used|{"panel_east","panel_west"}|{"altar_"+n for n in FRUIT}):
        ext.append(f'[ext_resource type="Texture2D" path="{TEX}{name}.png" id="{name}"]')
    def group(name,parent):
        nodes.append(f'[node name="{name}" type="Node2D" parent="{parent}"]')
    def sprite(name,asset,parent,origin=(OX,OY)):
        x,y,_,_=rects[asset]
        nodes.append(f'[node name="{name}" type="Sprite2D" parent="{parent}"]\ncentered = false\n'
                     f'texture = ExtResource("{asset}")\nposition = Vector2({(x-origin[0])*S:.5f}, {(y-origin[1])*S:.5f})\nscale = Vector2({S:.9f}, {S:.9f})')
    nodes.append('[node name="CopperMapleFirstBites" type="Node2D"]\nscript = ExtResource("composition")')
    group("GroundLeaves",".")
    group("Grounded",".")
    group("Exit","Grounded")
    nodes[-1]+='\nscript = ExtResource("gate")\nposition = Vector2(403, 0)'
    # Opening/Left and Opening/Right keep the real door interaction interface.
    origin=(804,OY)
    lx,ly,lr,lb=rects["panel_west"]
    rx,ry,rr,rb=rects["panel_east"]
    nodes.append(f'[node name="Opening" type="Control" parent="Grounded/Exit"]\nclip_contents = true\n'
                 f'offset_left = {(lx-804)*S}\noffset_top = {(min(ly,ry)-OY)*S}\noffset_right = {(rr-804)*S}\noffset_bottom = {(max(lb,rb)-OY)*S}\nmouse_filter = 2')
    nodes.append('[node name="Recess" type="ColorRect" parent="Grounded/Exit/Opening"]\nanchors_preset = 15\nanchor_right = 1.0\nanchor_bottom = 1.0\ncolor = Color(0.12,0.065,0.065,1)\nmouse_filter = 2')
    for name,asset in [("Left","panel_west"),("Right","panel_east")]:
        sprite(name,asset,"Grounded/Exit/Opening",(lx,min(ly,ry)))
    for name in sorted(used):
        if name in ("shrine_arch","shrine_west_roots","shrine_east_roots"):
            continue
        parent="GroundLeaves" if name.startswith("litter_") else "Grounded"
        sprite(name,name,parent)
    for name in ("shrine_west_roots","shrine_east_roots","shrine_arch"):
        sprite(name,name,"Grounded/Exit",origin)
    group("Offerings",".")
    for item,name,xy in [("berries","Berries",(217,155)),("pear","Pear",(589,155)),("crabapple","Apple",(403,403))]:
        group(name,"Offerings")
        nodes[-1]+=f'\nposition = Vector2({xy[0]}, {xy[1]})'
        sprite("Tread","altar_"+item,"Offerings/"+name,(OX+xy[0]/S,OY+xy[1]/S))

    ext+=['[ext_resource type="Script" path="'+TEX+'composition.gd" id="composition"]',
          '[ext_resource type="Script" path="'+TEX+'gate.gd" id="gate"]']
    (root/"first_bites.tscn").write_text('[gd_scene format=3]\n\n'+'\n'.join(ext)+'\n\n'+'\n\n'.join(nodes)+'\n')
    (out/"gate.gd").write_text('''extends Node2D
@onready var left: Sprite2D = $Opening/Left
@onready var right: Sprite2D = $Opening/Right
@onready var left_rest := left.position
@onready var right_rest := right.position

func set_opening(amount: float) -> void:
    left.position.x = left_rest.x - roundf(left.texture.get_width() * left.scale.x * amount)
    right.position.x = right_rest.x + roundf(right.texture.get_width() * right.scale.x * amount)
''')
    (out/"composition.gd").write_text('''extends Node2D
const Session := preload("res://game/sluice/play/sluice_session.gd")
const SOIL := preload("res://debug/sluice/autumn/maple/painting/ground.png")
const ORIGIN := Vector2(%f,%f)
const VIEW := Vector2i(%d,%d)
@onready var gate := $Grounded/Exit

func bind_board(session: Session) -> void:
    gate.position = Vector2(Session.cell_center(session.door_cell).x,0)
    var stones := {Session.Forage.Item.CRABAPPLE:$Offerings/Apple, Session.Forage.Item.BERRIES:$Offerings/Berries, Session.Forage.Item.PEAR:$Offerings/Pear}
    for cell: Vector2i in session.forage_altars:
        stones[session.forage_altars[cell]].position = Session.cell_center(cell)

func advance(_seconds: float, opening: float) -> void:
    gate.set_opening(opening)
'''%(OX*S,OY*S,round(1608*S),round(978*S)))
    weather=root.parent/"forest.gd"
    s=weather.read_text().replace('composition.gate.left.texture.get_width() * composition.gate.scale.x',
        'composition.gate.left.texture.get_width() * composition.gate.left.scale.x * composition.gate.scale.x')
    # Use the reference's existing light on First Bites. Extra clock-based lighting changes its colors.
    s=s.replace('_elapsed if clouds_enabled and not _reduced else -1.0','_elapsed if clouds_enabled and not _reduced and _keyed else -1.0')
    for old,new in [("sprites/copper/scarlet.png","painting/wind_red.png"),("sprites/copper/honey.png","painting/wind_gold.png")]:
        s=s.replace(old,new)
    s=s.replace('if "--full-map" in OS.get_cmdline_user_args() and game.get_viewport() == game.get_window():\n\t\tgame.get_window().content_scale_size = composition.VIEW\n\t\tgame._layout_view()\n\t_origin', 'if (not _keyed or "--full-map" in OS.get_cmdline_user_args()) and game.get_viewport() == game.get_window():\n\t\tgame.get_window().content_scale_size = composition.VIEW\n\t\tgame._layout_view()\n\t_origin')
    weather.write_text(s)


def register_actors(dest,out,rects):
    art=dest/"game/sluice/art"
    folder=art/"forage"
    idle=Image.open(folder/"sluice-forage-idle.png").convert("RGBA")
    shadow=Image.open(folder/"sluice-forage-shadows.png").convert("RGBA")
    for i,(name,ground) in enumerate([("crabapple",(403,403)),("berries",(217,155)),("pear",(589,155))]):
        box=rects[name]
        source=Image.open(out/(name+".png"))
        im=source.resize((round(source.width*S),round(source.height*S)),NEAREST)
        px=round(48+(box[0]-OX)*S-ground[0]); py=round(48+(box[1]-OY)*S-ground[1]+8)
        assert 0<=px<=96-im.width and 0<=py<=96-im.height,(name,px,py,im.size)
        cel=Image.new("RGBA",(96,96));cel.paste(im,(px,py))
        idle.paste(cel,(i*96,0))
        silhouette=Image.new("RGBA",cel.size,"white");silhouette.putalpha(cel.getchannel("A"))
        shadow.paste(silhouette,(i*96,0))
    idle.save(folder/"sluice-forage-idle.png");shadow.save(folder/"sluice-forage-shadows.png")
    head=Image.open(out/"charlie_head.png")
    head=head.resize((round(head.width*S),round(head.height*S)),NEAREST)
    scarf=Image.open(out/"charlie_scarf.png")
    scarf=scarf.resize((round(scarf.width*S),round(scarf.height*S)),NEAREST)
    blink=dest/"game/sluice/presentation/sluice_blink.gd"
    text=blink.read_text()
    for pose,index in [("right",3),("left",3)]:
        original=Image.open(art/"heads"/(pose+"-skin.png"))
        x,y,r,b=original.getbbox()
        draw=ImageOps.mirror(head) if pose=="left" else head
        offset=((x+r-draw.width)//2,b-draw.height)
        face=Image.new("RGBA",original.size)
        face.paste(draw,offset)
        for profile in RAMPS:
            base=art/"heads" if profile=="gold" else art/"personalities"/profile/"heads"
            skin=recolor(face,profile)
            skin.save(base/(pose+"-skin.png"))
            bites=art/"heads/bite" if profile=="gold" else base.parent/"bite"
            for state in ("open","opening","close","chew","chew-relaxed"):
                bite(skin,index,state,pose=="left").save(bites/(pose+"-"+state+".png"))
        boxes=[]
        for sx,sy,w,h in [(498,720,14,12),(538,720,7,9)]:
            ex=round((sx-rects["charlie_head"][0])*S)
            ey=round((sy-rects["charlie_head"][1])*S)
            width=round(w*S)
            if pose=="left":
                ex=draw.width-ex-width
            boxes.append((ex+offset[0],ey+offset[1],width,round(h*S)))
        text=re.sub(r'("'+pose+r'": )\[[^\]]*\]',lambda m:m[1]+'['+', '.join('Rect2i(%d, %d, %d, %d)'%rect for rect in sorted(boxes))+']',text)
        for base in [art/"heads",art/"heads/bandana"]:
            target=base/(pose+"-dye.png")
            dye=Image.open(target).convert("RGBA")
            x,y,r,b=dye.getbbox()
            layer=Image.new("RGBA",dye.size)
            layer.paste(ImageOps.mirror(scarf) if pose=="left" else scarf,((x+r-scarf.width)//2,b-scarf.height))
            layer.save(base/(pose+"-cloth.png"))
            arr=np.array(layer)
            arr[:,:,:3]=np.rint(arr[:,:,0,None].astype(float)*128/221).clip(0,255).astype(np.uint8)
            Image.fromarray(arr).save(target)
    blink.write_text(text)
