"""Build the Copper Maple source sprites with the Foxtrot project interpreter."""
import csv
import json
import re
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFont

HERE = Path(__file__).resolve().parent
PROJECT = HERE.parents[4]
ART = PROJECT / "game/sluice/art"
NEAREST = Image.Resampling.NEAREST
SETS = {
    "charlie": [
        ("head-right", 78), ("head-front", 78), ("head-back", 78), ("head-blink", 78),
        ("body-marking", 58), ("tail", 60), ("bandana", 50), ("iris", 15),
        ("lid", 15), ("tongue", 26), ("head-bite", 78), ("head-rest", 78)],
    "forest": [
        ("crown-crimson", 314), ("crown-copper", 314), ("trunk", 250), ("root", 108),
        ("fern", 90), ("bush", 98), ("grass", 55), ("flowers", 54),
        ("boulder", 81), ("moss-block", 60), ("leaf-scarlet", 31), ("leaf-amber", 30)],
    "woodland": [
        ("wine-crown", 314), ("honey-crown", 314), ("rust-bough", 240), ("sapling", 81),
        ("fork-trunk", 250), ("lean-trunk", 220), ("root-runner", 108), ("moss-log", 126),
        ("broken-column", 45), ("stone-tablet", 79), ("bracken", 121), ("sedge", 55)],
    "gate": [
        ("arch", 186), ("beam", 320), ("crest", 28), ("panel-left", 62),
        ("panel-right", 62), ("ring", 20), ("buttress-west", 190), ("buttress-east", 190),
        ("offering-stone", 114), (None, 0), ("fern-accent", 54), ("moss", 62)]
}
manifest = []


def save(image, family, name, source, pivot, box=None):
    path = Path(family) / (name + ".png")
    (HERE / family).mkdir(exist_ok=True)
    image.save(HERE / path)
    manifest.append(dict(file=path.as_posix(), size=list(image.size), pivot=pivot,
                         source=source, source_bounds=box))


def indexed(image, colors):
    """Quantize visible paint separately from the transparent padding."""
    alpha = image.getchannel("A")
    visible = np.asarray(image.convert("RGB"))[np.asarray(alpha) > 0]
    palette = Image.fromarray(visible.reshape(1, -1, 3)).quantize(colors=colors)
    paint = image.convert("RGB").quantize(palette=palette, dither=Image.Dither.NONE).convert("RGBA")
    paint.putalpha(alpha)
    return paint


def cut_sheets():
    for family, items in SETS.items():
        master = Image.open(HERE / "masters" / (family + ".png")).convert("RGBA")
        w, h = master.size
        for i, (name, target_w) in enumerate(items):
            if name is None:
                continue
            x, y = i % 4, i // 4
            left, top = x * w // 4, y * h // 3
            cell = master.crop((left, top, (x + 1) * w // 4, (y + 1) * h // 3))
            alpha = cell.getchannel("A").point(lambda a: 255 if a >= 128 else 0)
            cell.putalpha(alpha)
            box = cell.getbbox()
            cell = cell.crop(box)
            if name.startswith("panel-"):
                # Restore the vertical grain behind the ring before splitting the hardware.
                cx = 0.71 if name.endswith("left") else 0.30
                x0, x1 = [round(cell.width * v) for v in (cx - .22, cx + .22)]
                y0, y1 = [round(cell.height * v) for v in (.45, .69)]
                cell.paste(cell.crop((x0, y0 - (y1-y0), x1, y0)), (x0, y0))
            size = target_w, max(1, round(cell.height * target_w / cell.width))
            step = 2 if target_w >= 50 else 1
            reduced = cell.resize(tuple(max(1, round(v / step)) for v in size), Image.Resampling.BOX)
            reduced.putalpha(reduced.getchannel("A").point(lambda a: 255 if a >= 128 else 0))
            sprite = indexed(reduced, 24).resize(size, NEAREST)
            pivot = [size[0]//2, size[1]-1] if family != "charlie" else [size[0]//2, size[1]//2]
            save(sprite, family, name, "masters/" + family + ".png", pivot,
                 [box[0]+left,box[1]+top,box[2]+left,box[3]+top])


# Contours traced in 2x detail views of the approved concept. Exclude stone and contact shadow.
FRUIT = {
    "berries": ((557,289), [(14,91),(14,75),(23,63),(37,56),(43,44),(58,38),(71,38),(81,43),(86,37),(84,27),(88,18),(101,12),(107,16),(116,31),(117,47),(135,47),(146,53),(155,65),(159,77),(154,92),(153,96),(162,107),(162,128),(154,139),(144,146),(123,147),(114,156),(103,162),(87,162),(75,157),(65,146),(63,139),(53,146),(39,148),(25,139),(19,128),(19,111),(24,104),(19,99)]),
    "pear": ((968,290), [(13,97),(16,87),(25,80),(36,80),(45,88),(57,88),(67,81),(74,67),(70,58),(63,57),(62,47),(68,40),(64,36),(57,36),(56,23),(64,15),(77,11),(85,16),(90,25),(102,20),(117,20),(132,27),(142,36),(149,51),(149,75),(137,80),(133,78),(138,91),(138,108),(129,125),(118,139),(102,149),(84,155),(60,156),(44,149),(28,138),(19,124),(14,111)]),
    "crabapple": ((767,566), [(13,89),(19,75),(29,61),(48,53),(60,53),(60,49),(50,46),(49,33),(60,28),(69,32),(75,21),(86,14),(99,10),(119,10),(124,18),(140,21),(149,18),(155,24),(151,38),(139,52),(126,60),(116,63),(126,79),(134,91),(134,110),(127,126),(116,139),(101,150),(82,152),(75,148),(65,151),(51,149),(34,140),(22,127),(16,114)])
}


def forage():
    gd = (PROJECT / "game/sluice/play/sluice_forage_catalog.gd").read_text()
    names = re.search(r"enum Item \{(.*?)COUNT,", gd, re.S)[1].lower().replace("_","-").split(",")
    atlas = Image.open(ART / "forage/sluice-forage-idle.png").convert("RGBA")
    concept = Image.open(HERE.parent / "concept.png").convert("RGBA")
    for i, name in enumerate(n.strip() for n in names if n.strip()):
        pos = i if i < 12 else (12 + (i-12)*4 if i < 15 else i+9)
        x, y = (pos % 4)*96, (pos//4)*96
        box = [x, y, x+96, y+96]
        cel = atlas.crop(box)
        ref = "res://game/sluice/art/forage/sluice-forage-idle.png"
        if name in FRUIT:
            (sx, sy), polygon = FRUIT[name]
            mask = Image.new("L", (90,86))
            ImageDraw.Draw(mask).polygon([(round(a/2),round(b/2)) for a,b in polygon], fill=255)
            box = [sx,sy,sx+90,sy+86]
            crop = concept.crop(box)
            crop.putalpha(mask)
            crop = crop.crop(mask.getbbox())
            ref = "../concept.png"
        else:
            group, slot = divmod(i-3, 12)
            cols, rows = (3, 1) if group == 3 else (4, 3)
            ref = f"masters/forage-{group}.png"
            sheet = Image.open(HERE/ref).convert("RGBA")
            col, row = slot % cols, slot // cols
            box = [col*sheet.width//cols, row*sheet.height//rows,
                   (col+1)*sheet.width//cols, (row+1)*sheet.height//rows]
            crop = sheet.crop(box)
            crop.putalpha(crop.getchannel("A").point(lambda a: 255 if a>=180 else 0))
            crop = crop.crop(crop.getbbox())
        old = cel.getbbox()
        ratio = min((old[2]-old[0])/crop.width, (old[3]-old[1])/crop.height)
        crop = crop.resize(tuple(max(1,round(v*ratio)) for v in crop.size), Image.Resampling.BOX)
        cel = Image.new("RGBA",(96,96))
        cel.alpha_composite(crop, ((old[0]+old[2]-crop.width)//2,old[3]-crop.height))
        reduced = cel.resize((48,48),Image.Resampling.BOX)
        reduced.putalpha(reduced.getchannel("A").point(lambda a: 255 if a>=128 else 0))
        save(indexed(reduced,20).resize((96,96),NEAREST),"forage",name,ref,[48,48],box)


def terrain():
    image = Image.open(HERE / "masters/soil.png").convert("RGB").resize((264,264),Image.Resampling.BOX)
    data = np.asarray(image,dtype=float).copy()
    # Overlap edges in a 16-logical-pixel strip so successive repeats meet continuously.
    for axis in (0,1):
        arr = np.swapaxes(data,0,axis)
        t = np.linspace(0,1,16)[:,None,None]
        arr[:16] = arr[248:264]*(1-t)+arr[:16]*t
    image = Image.fromarray(data[:248,:248].astype("uint8")).quantize(16,dither=Image.Dither.NONE)
    save(image.convert("RGB").resize((496,496),NEAREST),"terrain","umber-soil","masters/soil.png",[0,0])


def inventory():
    with (HERE/"runtime-inventory.csv").open("w") as f:
        writer = csv.writer(f)
        writer.writerow(["Foxtrot resource","width","height","family"])
        for root in ("game","debug"):
            for p in sorted((PROJECT/root).rglob("*.png")):
                with Image.open(p) as im:
                    writer.writerow([p.relative_to(PROJECT),*im.size,p.parent.relative_to(PROJECT)])


def gallery():
    font = ImageFont.truetype("/System/Library/Fonts/Supplemental/Arial.ttf", 13)
    title = ImageFont.truetype("/System/Library/Fonts/Supplemental/Arial Bold.ttf", 21)
    groups = [("Charlie","charlie"),("Maple grove","forest"),("Woodland additions","woodland"),("Perimeter boughs","canopy"),("Gate and offerings","gate"),
              ("Ground","terrain"),("Forage","forage")]
    rows = sum((sum(Path(m["file"]).parts[0]==key for m in manifest)+6)//7 for _, key in groups)
    sheet = Image.new("RGB",(7*148+32,rows*104+len(groups)*43+20),"#211e25")
    draw = ImageDraw.Draw(sheet)
    y = 10
    for heading,group in groups:
        draw.text((16,y),heading,font=title,fill="#ffdc9c")
        y += 40
        items = [m for m in manifest if m["file"].startswith(group+"/")]
        for i,entry in enumerate(items):
            x = 16+(i%7)*148
            top = y+(i//7)*104
            sprite = Image.open(HERE/entry["file"]).convert("RGBA")
            sprite = sprite.crop(sprite.getbbox())
            sprite.thumbnail((130,73),NEAREST)
            sheet.paste(sprite,(x+(140-sprite.width)//2,top+(75-sprite.height)//2),sprite)
            draw.text((x+70,top+77),Path(entry["file"]).stem,font=font,fill="#e1d4c6",anchor="mt")
        y += ((len(items)+6)//7)*104+3
    sheet.save(HERE/"gallery.png")


if __name__ == "__main__":
    cut_sheets()
    from copper_paint import cell, cluster
    master=Image.open(HERE/"masters/canopies.png")
    for i,name in enumerate(("crimson","amber","wine","copper")):
        col,row=i%2,i//2
        sprite=cluster(cell(master,col,row,2,2),300,step=3,colors=12)
        save(sprite,"canopy",name,"masters/canopies.png",[sprite.width//2,sprite.height//2],
             [col*master.width//2,row*master.height//2,(col+1)*master.width//2,(row+1)*master.height//2])
    forage()
    terrain()
    inventory()
    gallery()
    (HERE/"manifest.json").write_text(json.dumps(manifest,indent=2)+"\n")
