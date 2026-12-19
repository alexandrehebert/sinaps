"""Repaint the registered Charlie materials while retaining every original alpha sample."""
from io import BytesIO
import re
from zipfile import ZipFile
import numpy as np
from PIL import Image
from build import ART, HERE, NEAREST, PROJECT

# The neutral/olive ink, cream and gold come from the approved character.
# Additional ramps keep each selectable personality identifiable.
RAMPS = {
    'gold': ['1d201e','333729','465038','646c46','89905b','adb17a'],
    'coral': ['291e2b','4a293b','70384b','a85560','cb7674','e9a38b'],
    'cyan': ['18252e','263a47','375568','507b85','78a4a0','a6ccbb'],
    'ivory': ['302633','514353','776778','9e8a99','c6b2ae','edddc7'],
}
COMMON = ['15151a','38272a','634536','95734d','bd9e73','dcc79c','faeac3',
          '855026','bb702a','e99a38','ffc762','ffe39a','773442','c15358','f28a72']


# Keep the runtime gaze and blink footprints at native resolution.
blink = (PROJECT/'game/sluice/presentation/sluice_blink.gd').read_text()
EYES = {
    pose: [tuple(map(int, match.split(','))) for match in re.findall(r'Rect2i\(([^)]+)\)', rects)]
    for pose, rects in re.findall(r'"([a-z-]+)": \[([^\]]+)\]', blink)
}


def texture(path, personality):
    im = Image.open(path).convert('RGBA')
    # BOX samples premultiplied paint; original alpha owns registration and UV seams.
    small = im.resize(((im.width+1)//2,(im.height+1)//2),Image.Resampling.BOX)
    rgb = np.asarray(small.convert('RGB'),dtype=np.int32)
    colors = np.array([tuple(bytes.fromhex(c)) for c in RAMPS[personality]+COMMON],dtype=np.int32)
    weights = np.array([2,3,1])
    distance = ((rgb[:,:,None,:]-colors)**2 * weights).sum(axis=3)
    painted = Image.fromarray(colors[distance.argmin(axis=2)].astype('uint8')).resize(
        (small.width*2,small.height*2),NEAREST).crop((0,0,*im.size)).convert('RGBA')
    if 'skin' in path.stem:
        for x,y,w,h in EYES.get(path.stem.removesuffix('-skin'), []):
            box = (x-1,y-1,x+w+1,y+h+1)
            painted.paste(im.crop(box),box)
    painted.putalpha(im.getchannel('A'))
    return painted


def build():
    root = HERE/'charlie-registered.zip'
    count = 0
    with ZipFile(root,'w') as archive:
        for family in ('body','heads','personalities'):
            for path in sorted((ART/family).rglob('*.png')):
                # Dye files are shader input masks. Portraits retain the selector composition.
                if path.stem.endswith('-dye') or path.stem.startswith('portrait'):
                    continue
                relative = path.relative_to(ART)
                personality = relative.parts[1] if family=='personalities' else 'gold'
                out = texture(path,personality)
                stream = BytesIO()
                out.save(stream,'PNG')
                archive.writestr(relative.as_posix(),stream.getvalue())
                count += 1
    return count


if __name__=='__main__':
    print(build(), 'registered replacement paint textures')
