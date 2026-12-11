# Forest visual pilot

First Bites and Portal Crossing are ready for a paired visual review. Both are
proposed working compositions awaiting approval before runtime integration.

Start with the [registered review](review-v2/README.md). It pairs fresh game
captures with the same poses rendered on the proposed scenery and shows the
engine-drawn playable boundary. The earlier proof images below are preserved
as illustration and registration history.

## Review at native scale

| View | Artwork |
| --- | --- |
| Full compositions | [Side by side at 1×](full-maps-at-1x.webp) · [First Bites](first-bites-populated.webp) · [Portal Crossing](portal-crossing-populated.webp) |
| Campaign framing | [Side by side at 1106 × 876 per map with walkable edges](campaign-framing-at-1x.webp) |
| Mechanism states | [Open First Bites exit, active amber vortex and open Portal Crossing exit](mechanism-states-at-1x.webp) |
| Current Web player | [First Bites at 1×](reference/first-bites-web-1x.webp) · [Portal Crossing at 1×](reference/portal-crossing-web-1x.webp) |

Open the files at actual size for the 62 px cell pitch. The campaign frames are
center crops in the same framing as the current captures. The dashed overlays
mark walkable edges for review. The mechanism states are stills. The open Portal
Crossing detail uses the existing Forest open-panel interior as a stand-in for
the passage after the integrated shutter lifts.

## Shared Forest design

- Use worn ochre soil for continuous traversable space. Keep moss patches flat,
  low-contrast and irregular, with gold leaf clusters as occasional accents.
  In First Bites, leave room to turn around every sampled forage position.
- Place broad oaks around the edge in uneven groups. Ground their tapering roots
  in soil and carry bark and shadow colors into the ferns and moss at their feet.
  Use low fern fans and sedges between the larger silhouettes.
- Use warm light from the upper left and cool green canopy shadow. Concentrate
  the strongest foliage highlights and the deepest contact shadows away from
  the middle of the boards so Charlie, forage and the key read at rest.
- Bring Portal Crossing's soil to moss and sedges, then to layered wet slate and
  dark teal water. Use short horizontal reflections and isolated low rocks in
  the current. Keep the banks visibly disconnected. The west shelf leads toward
  blue. The east shelf leads from amber through the key to the root gate.

The lighting and pixel-cluster craft reference is Sabotage Studio’s
[Sea of Stars press kit](https://sabotagestudio.com/presskits/sea-of-stars/).

## Source and registration

The original ImageGen passes are complete populated paintings. The cleanup
passes remove painted copies of the moving pieces so review can use the current
game artwork at its native size. The exact inputs and prompts are preserved.

| Map | Source paintings | Native canvas and cleanup registration |
| --- | --- | --- |
| First Bites | [Populated original](first-bites-generated.png) · [Cleanup pass](first-bites-cleanup.png) | 1360 × 1078. Uniform 0.971× scale and translation (−2, −5) px. |
| Portal Crossing | [Populated original](portal-crossing-generated.png) · [Cleanup pass](portal-crossing-cleanup.png) | 1440 × 954. Uniform 0.94× scale and translation (−5, −2) px. |

[Exact prompts](prompts.md) · [Four-map reference board](reference/current-four-map-board.webp) · [Original Forest kit layouts and populated references](../forest-kit-v1/README.md)

The cleanup art is sampled once with nearest filtering, with one scale on both
axes. The native proof then uses the current atlas cels and an extracted 1×
spawn silhouette of Charlie from each current Web capture. The proof shows an
idle blue vortex, a sealed amber vortex and the current floor key. The vortex
cels use the campaign's radial alpha falloff in the stills. The game supplies
the remaining shader motion, actor shadows, lock effects and animation.
These stills are not complete runtime-fidelity evidence: extracted or generated
actors and props can omit or change the full tail, outlines and shadows. The
review also needs a registered cell-grid view and a comparison of the dashed
guide with the live boundary. Until those checks and the matching rendered
actor comparisons are performed, their fidelity and alignment remain
unverified; retain the originals and prompts. Follow the
[full-map art skill](../../../../.agents/skills/foxtrot-full-map-art/SKILL.md)
for the additional review artifacts and approval gates.

| Map | Board origin and pitch | Gameplay cells in the proposal |
| --- | --- | --- |
| First Bites | (277, 260), 13 × 9 at 62 px | Spawn (2, 8). North exit (6, −1), approached from (6, 0). One recorded run uses berries (3, 6), crabapple (6, 2), and pear (9, 5). |
| Portal Crossing | (255, 260), 15 × 7 at 62 px | Spawn (2, 3). Blue (4, 3). Amber (9, 3). Key (11, 3). North exit (11, −1), approached from (11, 0). Columns 6 and 7 form the gap from x = 627 through 750 in the composition. |

The Portal Crossing mouths stay 310 px apart. Their atlas cels remain 232 px
square including transparent margins. The First Bites crabapple altar is
160 px wide at its visible bounds, and the keyless shutter spans 77 px.
Portal Crossing's shutter is 68 px wide, and the key's painted body spans about
36 px. These dimensions are for the native review compositions. See the
[map scale review](../map-scale-review.md) for the registration follow-up.

## Evidence and approval

The existing First Bites and Portal Crossing scenes were opened through the
bandana and level selectors in a fresh headless Foxtrot Web export, rendered in
windowless Chrome at 1106 × 876 and device scale factor 1. The current native
pixel check passed for the game's existing assets. The proposed stills were
checked side by side for sprite placement, square cell pitch and unscaled
viewport cropping. Native desktop rendering and performance were outside this
baseline check.

Visual approval is pending for both maps. In the current proposals, some
perimeter roots and canopy tips project across the walkable guide, and the
irregular slate lips approach the shore-side lanes. The canopy, roots and
short plants need depth and clearance tests during integration. The stills
show the complete layouts, but tail clearance, contact shadows, narrow
portrait framing and in-motion legibility remain open.

After approval, keep both maps reversible behind an opt-in pilot path. Author
clean ground under the moving pieces, separate the foliage that can pass in
front of Charlie, and preserve the exit sill, native pivots and current moving
assets. Track the full dependent set before a shared bake. Verify long-body
scenery overlap and both portal mouths from entry through tail clearance, then
review both pilot maps in-game at 1× and in wide and tall frames.
