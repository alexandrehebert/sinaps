"""Package the exact new paintings from a generated Copper Maple project."""
import argparse
from pathlib import Path
from zipfile import ZipFile, ZIP_DEFLATED
from build import HERE
from copper_paint import POSES, RAMPS


def package(project):
    base=project/"game/sluice/art"
    files=list((base/"body").glob("*.png"))
    for profile in RAMPS:
        heads=base/"heads" if profile=="gold" else base/"personalities"/profile/"heads"
        bites=base/"heads/bite" if profile=="gold" else heads.parent/"bite"
        files.extend(heads/(pose+"-skin.png") for pose in POSES)
        files.extend(bites.glob("*.png"))
        if profile!="gold":
            files.append(heads.parent/"back.png")
            files.extend((heads.parent/"defeat").glob("*.png"))
    files.extend((base/"heads/bandana").glob("*.png"))
    files.extend((base/"heads/defeat/shadowed-eyes").glob("*.png"))
    files.append(base/"heads/defeat/pixel-bandana/up.png")
    with ZipFile(HERE/"charlie-copper-runtime.zip","w",ZIP_DEFLATED) as archive:
        for path in sorted(set(files)):
            archive.write(path,path.relative_to(base))
    print(len(set(files)),"registered textures")


if __name__=="__main__":
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument("project",type=Path)
    package(parser.parse_args().project)
