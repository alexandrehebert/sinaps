# Painted Forest campaign

The [Forest kit compositions](../forest-kit-v1/README.md) are the current
scene designs. These paintings document the original woodland and supply
the registered river, precipice, and gate artwork used by the kit.

Each map was generated as a complete location with ImageGen using First Bites
as the style reference and the prior live map at the same scale as a layout guide.
The [campaign reference board](campaign-reference-board.webp) shows the five
maps before the repaint. The earlier Forest artwork remains indexed in the
[previous composition folder](../forest-campaign/README.md).

| Map | Populated painting | Exact prompt |
| --- | --- | --- |
| The Key | [Rooted oak hollow](the-key-populated.png) | [Prompt](the-key.prompt.txt) |
| Portal Crossing | [Simplified woodland banks and river](portal-crossing-simple-forest-populated.png) | [Woodland repaint prompt](portal-crossing-simple-forest.prompt.txt) · [River repaint prompt](portal-crossing-river-simplified.prompt.txt) · [Original prompt](portal-crossing.prompt.txt) |
| Vortex Riff | [Forest precipice with inset keyhole](vortex-riff-keyhole-populated.png) | [Original generation](vortex-riff-populated.png) · [Prompt](vortex-riff.prompt.txt) |
| Threefold Gate | [Terraced sanctuary](threefold-gate-populated.png) | [Prompt](threefold-gate.prompt.txt) |

Run [the painted campaign bake](../../../../tools/art_pipeline/prepare_painted_forest_campaign.py)
with Python, Pillow, and NumPy. The bake registers a single scale and
translation per artwork at the 62 px grid pitch. It extracts the panel inside
each painted arch, clears the terrain beneath movable subjects, and obtains
the Threefold Gate plate states from the three painted controls.

Portal Crossing uses the broad shapes of the earlier volcanic current and
the restrained color of First Bites. The [comparison board](portal-crossing-river-style-board.png)
shows those references alongside the previous Forest artwork. The
[full ImageGen repaint](portal-crossing-river-simplified-generated.png)
was registered into the stream corridor of the
[original populated map](portal-crossing-populated.png), preserving the
door, portal, and pickup anchors. The current uses muted blue-green bands
with small wakes at existing rocks.

The [woodland repaint](portal-crossing-simple-forest-generated.png) brings
the banks, boulders, gate surround, and forest floor in line with First
Bites. The working painting takes the water and wake pixels from the
[approved river composition](portal-crossing-river-simplified-populated.png)
at their original coordinates. The map retains its original scale, door
threshold, and gameplay anchors.
The bake fills only the spaces under moving sprites from the
[clean terrain plate](portal-crossing-simple-forest-terrain.png).
[Clean plate prompt](portal-crossing-simple-forest-terrain.prompt.txt)

| Map | Uniform scale and board origin | Native scale landmarks |
| --- | --- | --- |
| The Key | 0.76× at (−262, −193) | 85 px painted arch opening and 44 px key sprite bounds |
| Portal Crossing | 0.735× at (−39, −205) | 67 px painted arch opening and a 124 px river collision gap |
| Vortex Riff | 1.34× at (−265, −255) | 88 px painted arch opening and a 248 px precipice collision gap |
| Threefold Gate | 0.84× at (−77, −146) | 78 px painted arch opening and 100 × 76 px pressure-plate cells |

Charlie’s head spans 85 native pixels. The painted shutters lift from the
same thresholds used by the game. The blue and amber vortex centers
remain 310 px apart across the river and 558 px apart across the precipice.
The artwork stays opaque and a darker repeat of the Forest floor continues
beyond its canvas in wider and taller views. The existing scene boundaries still
define the playable area.

For Vortex Riff, the working painting places the brass-lined keyhole at source
pixel (1748, 254), on the same anchor used by the inserted key. The boulders
left of the gate occupy columns 29–32 in row 1. The rocks and roots behind the
arch occupy columns 28–35 in row 0. The collision grid and route guide follow
those cells, while the southern approach at column 33 stays clear.
