"""Verify native screenshots and gameplay trace from the staged First Bites review."""
import json
from pathlib import Path

import numpy as np
from PIL import Image

root = Path(__file__).resolve().parent
review = root / "review"
def rgb(path):
    return np.array(Image.open(path).convert("RGB"), dtype=int)

ground = rgb(root/"kit/soil.png")
hidden = rgb(review/"soil-only.png")
assert ground.shape == hidden.shape == (888, 1460, 3)
regions = {"tree": (0,264,325,542), "altar": (443,233,643,371), "gate below HUD": (516,75,940,210)}
for x,y,r,b in regions.values():
    assert np.array_equal(ground[y:b,x:r], hidden[y:b,x:r])

stone, bare, body, registered = [rgb(review/f"depth-{name}.png") for name in ("rock","bare","unmasked","registered")]
opaque = np.array(Image.open(root/"kit/rock.png").convert("RGBA"))[:,:,3] >= 250
def delta(a,b):
    return np.max(np.abs(a-b),axis=2)
eligible = opaque & (delta(stone,bare)>10) & (delta(body,stone)>30)
counts = {}
for side,center,expected in [("far",217,stone),("near",279,body)]:
    stripe = np.abs(np.arange(90)[:,None]+205-center)<=13
    sample = eligible & stripe
    counts[side] = int(sample.sum())
    assert counts[side]>40 and np.all(delta(registered,expected)[sample]<=6)

trace = json.loads((review/"trace.json").read_text())
assert trace["errors"] == []
ticks = [s for s in trace["states"] if s["action"]=="tick"]
assert any(s["score"]==1 and not s["berries"] for s in ticks)
assert any(0.4<=s["opening"]<0.8 and s["left"]<0 and s["right"]>73 for s in ticks)
assert any(s["score"]==3 and s["cell"]==[6,-1] and s["phase"]=="WON" and
           [s["left"],s["right"]]==[-74,147] for s in ticks)
assert any(s["action"]=="depth" and s["length"]==25 for s in trace["states"])
print("Clean ground verified in three native crops. Depth comparison pixels:", counts)
print("Berry pickup, partial and full gate travel, and three-pickup exit verified.")
