"""Register the repainted crowns to the existing Forest component pivots."""
from pathlib import Path
from PIL import Image

source = Path(__file__).resolve().parent
project = next(parent for parent in source.parents if (parent / 'project.godot').exists())
out = project / 'debug/sluice/autumn/maple/sprites/foliage'
out.mkdir(exist_ok=True)
sheet = Image.open(source / 'foliage.png').convert('RGBA')
# Canvas, bottom-center anchor, and uniform native scale per component.
pieces = [
    ('pine_crown', (0, 0, 553, 449), (300,260), (149,240), .554),
    ('tall_pine_crown', (0, 0, 553, 449), (360,312), (179,288), .665),
    ('fir_crown', (575,0,960,449), (165,255), (83,232), .51),
    ('pine_spray', (1030,0,1536,449), (303,255), (155,222), .60),
    ('birch', (0,459,510,1000), (324,321), (164,307), .595),
    ('bent_pine', (513,459,1115,1000), (327,278), (165,258), .55),
]
for name, box, canvas, anchor, scale in pieces:
    part = sheet.crop(box)
    alpha = part.getchannel('A')
    # The artist's transparent padding includes a faint export fringe.
    part.putalpha(alpha.point(lambda a: 0 if a < 36 else a))
    part = part.crop(part.getbbox())
    size = tuple(round(n * scale) for n in part.size)
    part = part.resize(size, Image.Resampling.LANCZOS)
    sprite = Image.new('RGBA',canvas)
    sprite.alpha_composite(part,(anchor[0]-size[0]//2,anchor[1]-size[1]))
    sprite.save(out / (name+'.png'),optimize=True)
