# Forest pilot ImageGen prompts

## first-bites

Inputs: original populated kit proof, then `current-four-map-board.webp`.

```text
Edit the populated SINAPS Foxtrot map in image 1 into a finished, original full-map pixel painting for a top-down continuous snake game. Image 1 is the registration target. Image 2 is the four-map campaign context. Keep camera and all gameplay geometry fixed in the frame. Preserve Charlie, fruit, key, vortexes and exit opening at their exact positions, dimensions, silhouettes and colors in image 1. Paint the scenery around them. No UI, text, grid or additional props. Match a 62-native-pixel tile pitch and hard, deliberate pixel clusters. The reference from classic pixel RPG craft is directional warm light over cool silhouettes, selective edge highlights and quiet traversal space. Create an original woodland with olive/sage moss at the breaks in warm ochre soil, warm top-left light, violet-brown contact shadows, charcoal-green canopy shade, and only sparse pale gold leaf litter. Use irregular groups of broad, lobed oaks, forked woodland trunks, layered fern fans and low sedges. Trees have exposed tapering roots visibly sunk into soil. Keep strong edge detail in the perimeter, minimal low-contrast texture through the route. No repeating blotches, floating plants, outlines around entire map, borders, checkerboard pavers, gradients, isometric angle or raised objects inside the route. Preserve full original extents, proportions, overhead perspective and anchor positions.
First Bites is a single roughly rectangular open teaching clearing. Reference extent 1360 by 1078; board starts at (277,260) and ends at (1083,818), 13 by 9 cells. At the north center preserve the door's south-facing approach and sill at (680,260). Keep the three existing fruit-on-altar groups exactly where shown, at (742,415), (556,539), (928,601) in the map grid, and the snake at its existing lower-left start near (432,787). Sunlight forms a broad, readable clearing. Let low moss and worn earth link the altars without drawing narrow compulsory paths. At the perimeter, use asymmetric woodland pockets and a few roots that visually block the edges; keep every playable cell passable. Make the existing root door read as part of a continuous wooded bank.
```

## portal-crossing

Inputs: original populated kit proof, then `current-four-map-board.webp`.

```text
Edit the populated SINAPS Foxtrot map in image 1 into a finished, original full-map pixel painting for a top-down continuous snake game. Image 1 is the registration target. Image 2 is the four-map campaign context. Keep camera and all gameplay geometry fixed in the frame. Preserve Charlie, fruit, key, vortexes and exit opening at their exact positions, dimensions, silhouettes and colors in image 1. Paint the scenery around them. No UI, text, grid or additional props. Match a 62-native-pixel tile pitch and hard, deliberate pixel clusters. The reference from classic pixel RPG craft is directional warm light over cool silhouettes, selective edge highlights and quiet traversal space. Create an original woodland with olive/sage moss at the breaks in warm ochre soil, warm top-left light, violet-brown contact shadows, charcoal-green canopy shade, and only sparse pale gold leaf litter. Use irregular groups of broad, lobed oaks, forked woodland trunks, layered fern fans and low sedges. Trees have exposed tapering roots visibly sunk into soil. Keep strong edge detail in the perimeter, minimal low-contrast texture through the route. No repeating blotches, floating plants, outlines around entire map, borders, checkerboard pavers, gradients, isometric angle or raised objects inside the route. Preserve full original extents, proportions, overhead perspective and anchor positions.
Portal Crossing is a river cut through the same forest. Reference extent 1440 by 954; board starts at (255,260) and ends at (1185,694), 15 by 7 cells. The two bank courts must remain disconnected, without bridges or stepping stones. The gap runs top to bottom between x=565 and x=813; keep inner playable rails clear on both sides. Charlie's entry is near (410,477), blue vortex center (534,477), sealed amber center (844,477), floor key center (968,477), and the door's south-facing approach/sill (968,260). Preserve the two vortexes, key and door opening; no extra portals or objects. Water reads as dark teal in midstream with short horizontal mint reflections; join roots, slate ledges, wet stones, sediment, and sedges across the shoreline in stepped material transitions. Water extends out of the frame at both ends. The left clearing quietly guides the eye to blue and the right connects amber, key and gate with worn earth. Keep the immediate vortex neighborhoods quiet and smooth enough for the original effect.
```

## first-bites cleanup

Input: `first-bites-generated.png`.

```text
Make a faithful cleanup of this First Bites full-map pixel painting for exact sprite registration. Preserve the entire image framing, the leaf clusters, the olive moss, the color, illumination, and the root doorway at the north center. Remove only the snake, its shadow, all three fruits and all three round stones beneath the fruits. All removed details should reveal closely matching, continuous warm quiet ochre soil with just subtle pixel texture. Also remove the tall grass tuft just left of and above the bottom-left snake, where it grows in the walkable soil. Keep the rest of the layout pixel-close to the input. The low moss and subtle texture in the large central clearing are fine. No replacement foreground props, no text, no new paths and no reframing.
```

## portal-crossing cleanup

Input: `portal-crossing-generated.png`.

```text
Make a faithful cleanup of this Portal Crossing full-map pixel painting for exact sprite registration. Preserve the entire framing, foliage, olive moss, color, illumination and root doorway at upper right. Remove the snake, its body and shadow, the blue and amber vortex effects, and the floor key; there should be quiet warm ochre walkable ground directly underneath all four. IMPORTANT geometry correction: keep the whole river, including its high cliff face, between 43.55% and 52.15% of the image width (x=671 through x=803 in this 1541-wide image). The center remains at 47.85% width. Preserve the design of the water and bank stone, but set the hard ledge lips along that envelope inside the central playable band (y=27% through 73% of the picture). Repaint the rock outside that envelope as dry, flush soil on both lips to keep continuous unobstructed walkable lanes on both sides. Low flush moss, leaves and sediment can extend out from the banks. Any tall tufts remain inside the bank or outside the playable y band. If necessary remove tall foreground plants and large roots from the start platform near the far left at mid-height. No bridge, no text, no stones that suggest a crossing, no reframing.
```

The initial prompts use the older registration proof for visual context. That proof shows a placeholder fruit layout and the initial Portal Crossing prompt overstates the gap. The native review sources use a live First Bites layout and the two-column gameplay gap from `sluice_session.gd`.
