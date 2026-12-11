"""Bake independent transparent Golden Ridge pieces at native gameplay pitch."""
from pathlib import Path
from PIL import Image, ImageOps, ImageDraw

source = Path(__file__).resolve().parent
project = next(p for p in source.parents if (p/'project.godot').exists())
out = project/'debug/sluice/autumn/maple/ridge'
atlas = Image.open(source/'parts/trees-gate.png').convert('RGBA')
# Each rectangle contains one complete authored object. Transparent edge padding
# is discarded before resampling. Pivots are in the original atlas coordinates.
parts = [
    ('birch',(0,0,612,605), (303,567), .53),
    ('bent_pine',(613,0,1254,545), (745,491), .51),
    ('red_maple',(0,635,607,1238), (305,1188), .52),
    ('housing',(607,610,1254,1245), (905,1172), .625),
]
kit = 'res://debug/sluice/autumn/maple/'
for name,rect,pivot,scale in parts:
    piece = atlas.crop(rect)
    if name == 'housing':
        # In the solid black entrance, grade the lower recess into the live
        # soil. The keyed panels, arch, moss and projecting roots stay intact.
        for y in range(1090,1173):
            t = min(1,(y-1090)/75)
            for x in range(832,977):
                xy = x-rect[0], y-rect[1]
                r,g,b,a = piece.getpixel(xy)
                if max(r,g,b) < 20:
                    piece.putpixel(xy,(r,g,b,round(a*(1-t*t*(3-2*t)))))
    width,height = (round(n*scale) for n in piece.size)
    piece.resize((width,height), Image.Resampling.LANCZOS).save(out/(name+'.png'))
cliff = Image.open(source/'parts/ravine.png').crop((159,0,556,2172))
# Outer earth fringe overlaps the four blocked columns by ~10 px on either side.
cliff.resize((274,round(cliff.height*274/cliff.width)),Image.Resampling.LANCZOS).save(out/'ravine.png')
# Reuse the previous maps' prop-free earth at its native texel pitch.
soil = Image.open(project/'debug/sluice/autumn/maple/sprites/soil.png')
ground = Image.new('RGB',(2730,876))
ground.paste(soil,(0,0)); ground.paste(ImageOps.mirror(soil),(soil.width,0))
ground.save(out/'earth.webp',lossless=True)

# Trace each lit carving once. Direction-specific art keeps the same lighting.
painting = Image.open(source/'vortex-riff.png').convert('RGBA')
for direction,box,outline in [
    ('east',(499,330,552,374),[(10,14),(31,13),(31,6),(33,6),(50,17),(50,21),(33,32),(30,33),(30,24),(10,25),(9,22)]),
    ('north',(1838,327,1886,370),[(8,19),(23,7),(25,7),(40,19),(40,23),(32,24),(32,35),(30,37),(19,37),(18,34),(18,24),(8,24)]),
    ('south',(1519,327,1569,370),[(18,6),(30,6),(31,19),(40,19),(41,22),(25,37),(22,36),(8,23),(8,20),(18,20)])]:
    art = painting.crop(box)
    silhouette = Image.new('L',art.size)
    ImageDraw.Draw(silhouette).polygon(outline,fill=255)
    art.putalpha(silhouette)
    art.save(out/('arrow_'+direction+'.png'))
