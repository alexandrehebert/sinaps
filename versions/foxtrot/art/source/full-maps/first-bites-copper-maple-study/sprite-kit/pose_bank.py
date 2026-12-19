"""Package native-resolution expression layers and continuous-cloth reference samples."""
import argparse
from io import BytesIO
import json
from pathlib import Path
import re
from zipfile import ZipFile, ZIP_DEFLATED

import numpy as np
from PIL import Image, ImageDraw
from build import ART, HERE, PROJECT


MOTION = {"rest": (0,0), "left-rise": (-6,-6), "right-rise": (6,-6),
          "left-settle": (-4,1), "right-settle": (4,1)}
ART_SCRIPT = (PROJECT/"game/sluice/presentation/sluice_art.gd").read_text()


def coords(field):
    section = ART_SCRIPT.split("const "+field+" := {",1)[1].split("}",1)[0]
    return {pose:[int(x),int(y)] for pose,x,y in re.findall(
        r'"([^"]+)": Vector2\((\d+), (\d+)\)',section)}


def smooth(t):
    t = np.clip(t,0,1)
    return t*t*(3-2*t)


def cloth_frames(pose, color, tip, art):
    dye = np.array(Image.open(art/"heads/bandana"/(pose+"-dye.png")).convert("RGBA"))
    h,w = dye.shape[:2]
    y,x = np.mgrid[:h,:w]
    # Sample at pixel centers with the flex mask and nearest filtering of sluice_head_palette.
    flex = smooth((y+.5-tip[1]+28)/26)*(1-smooth((np.abs(x+.5-tip[0])-10)/14))
    ink = np.array(tuple(bytes.fromhex(color)))
    for name,(dx,dy) in MOTION.items():
        sx = np.floor(x+.5-dx*flex).astype(int).clip(0,w-1)
        sy = np.floor(y+.5-dy*flex).astype(int).clip(0,h-1)
        sampled = dye[sy,sx]
        pixels = np.zeros_like(sampled)
        pixels[:,:,:3] = np.rint(sampled[:,:,0,None]/128*ink).clip(0,255)
        pixels[:,:,3] = (sampled[:,:,3]>=128)*255
        yield name,Image.fromarray(pixels)


def write_page(archive, path, frames, columns):
    w,h = frames[0][1].size
    page = Image.new("RGBA",(columns*w,((len(frames)+columns-1)//columns)*h))
    for i,(_,image) in enumerate(frames):
        assert image.size == (w,h)
        page.paste(image,((i%columns)*w,(i//columns)*h))
    data = BytesIO()
    page.save(data,"PNG")
    archive.writestr(path,data.getvalue())
    return {"file":path,"cell":[w,h],"columns":columns,"frames":[name for name,_ in frames]}


def build(folder, project):
    art=project/"game/sluice/art"
    blink=(project/"game/sluice/presentation/sluice_blink.gd").read_text()
    eyes_by_pose = {pose: [tuple(map(int, match.split(','))) for match in re.findall(r'Rect2i\(([^)]+)\)', rects)]
                    for pose,rects in re.findall(r'"([a-z-]+)": \[([^\]]+)\]',blink)}

    sockets,tips = coords("SOCKETS"),coords("BANDANA_TIPS")
    selector = (PROJECT/"game/startup/bandana/bandana_choice.gd").read_text()
    colors = re.findall(r'Color\("([a-f0-9]+)"\)', selector.split("const COLORS :=",1)[1].splitlines()[0])
    profiles = ["gold","coral","cyan","ivory"]
    order = list(sockets)
    summary = Image.new("RGB",(4*205,4*154+20),"#27222a")
    detail = Image.new("RGB",(6*130,5*112+16),"#27222a")
    draw = ImageDraw.Draw(summary)
    detail_draw = ImageDraw.Draw(detail)
    bank = {}
    with ZipFile(HERE/"charlie-poses.zip","w",ZIP_DEFLATED) as archive:
        for pose in sockets:
            path = art/"heads/bandana"/(pose+"-dye.png")
            archive.write(path,"dye/"+path.name)
        for profile,color in zip(profiles,colors):
            bank[profile]={}
            for i,pose in enumerate(order):
                root = folder/profile/pose
                names = ["open"]
                if pose in eyes_by_pose:
                    names += ["half","closed"]+[f"look_{x}_{y}" for y in range(-2,3)
                                                for x in range(-3,4) if x or y]
                eyes = [(name,Image.open(root/(name+".png")).convert("RGBA")) for name in names]
                fabric = list(cloth_frames(pose,color,tips[pose],art))
                record = {"socket":sockets[pose],"cloth_tip":tips[pose],"visible_eyes":eyes_by_pose.get(pose,[]),
                          "eyes":write_page(archive,f"{profile}/{pose}/eyes.png",eyes,min(7,len(eyes))),
                          "bandana":write_page(archive,f"{profile}/{pose}/bandana.png",fabric,len(fabric))}
                bank[profile][pose]=record
                if profile=="gold":
                    face = fabric[0][1].copy()
                    face.alpha_composite(eyes[0][1])
                    box = face.getbbox()
                    face = face.crop(box)
                    x,y = i%4*205,i//4*154
                    summary.paste(face,(x+(205-face.width)//2,y+8),face)
                    draw.text((x+102,y+131),pose,anchor="mt",fill="#ffe0a8")
                if pose=="down" and profile=="gold":
                    samples = ["open","half","closed","look_-3_0","look_3_0","look_0_-2"]
                    for j,name in enumerate(samples):
                        im = dict(eyes)[name]
                        im=im.crop(im.getbbox())
                        detail.paste(im,(j*130+(130-im.width)//2,8),im)
                        detail_draw.text((j*130+65,90),name,anchor="mt",fill="#ffe0a8")
                if pose=="right":
                    row=profiles.index(profile)+1
                    detail_draw.text((8,row*112+43),profile,fill="#ffe0a8")
                    for j,(name,im) in enumerate(fabric,1):
                        # Same exact window for every flutter sample.
                        im=im.crop((25,55,125,140))
                        detail.paste(im,(j*130+14,row*112+3),im)
                        detail_draw.text((j*130+65,row*112+90),name,anchor="mt",fill="#ffe0a8")
        archive.writestr("registration.json",json.dumps({"flutter_samples":MOTION,"profiles":bank},indent=2))
    summary.save(HERE/"pose-gallery.png")
    detail.save(HERE/"eye-and-bandana-gallery.png")
    print(sum(len(r["eyes"]["frames"]) for group in bank.values() for r in group.values()),"eye frames;",
          len(profiles)*len(order)*len(MOTION),"bandana frames")


if __name__=="__main__":
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument("expression_export",type=Path)
    p.add_argument("generated_project",type=Path)
    args=p.parse_args()
    build(args.expression_export,args.generated_project)
