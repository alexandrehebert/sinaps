# Sea of Stars · In-game art study

[Open the offline gallery](index.html) · [Browse the original PNGs](screenshots/) · [File measurements and SHA-256 hashes](manifest.csv)

Start with **T05**. Follow the bridge from its root at lower left to the party at the bend. The path is obvious even though the wood is dark, the shoreline is irregular and the forest is dense. Three decisions do most of the work. The only continuous warm shape is the route. The busiest leaf clusters sit on its edges. The smallest, sharpest light and dark marks belong to the people.

![T05 · The warm bridge crosses a cool field of water and foliage](screenshots/Traversal-5-presskit.png)

## Resolution and scale

Sabotage's [Steam FAQ](https://steamcommunity.com/app/1244090/discussions/0/5913784177847747164/) gives **640 × 360 at 16:9** as the internal resolution. Each PNG here is **1920 × 1080**, a 3× enlargement on each axis. At 1280 × 720 one art pixel occupies 2 × 2 display pixels, at 2560 × 1440 it occupies 4 × 4.

- **37 frames** have identical RGB values throughout every aligned 3 × 3 block. Use these to count pixels. The gallery's **Exact grid** filter selects them.
- **C01, C02, C08, T10, T12, W03 and W06** have some variation inside those blocks. W06 differs at only 0.006% of pixels. The others differ at roughly 37–48%. The files alone don't explain the difference.
- **Scale depends on the view.** In T05 the blue-haired figure spans roughly 38–39 art pixels from crown to feet, about 11% of frame height. In [W02](screenshots/World-2-presskit.png) the overworld travelers measure about 20–23 pixels each. At that scale, hair, headband and body color still distinguish the party. An entire port reads through a handful of roofs and piers. These are estimates of visible figures, not sprite-sheet or tile dimensions.

Use **1×** to judge readability, **3×** for original file dimensions and **6×** to count steps. Fit mode and Markdown previews can smooth edges. Zoom is expressed in browser CSS pixels at default browser zoom. Click a swatch to center its location. Coordinates below start at the upper left of the 640 × 360 grid, counting from zero.

## Contours, clusters and materials

**Figures get the strongest separation.** At T05 (307,165), a single near-black blue pixel `#00040B` separates the arm from water. At x=308 the color changes to `#876D6E`, then back to dark at 309. Where the limbs overlap the torso, the dark marks join into wider shapes. The crown has a pale cyan plane at (315,147) against a dark rim. Keep thin silhouette accents, then allow thicker dark wedges at overlaps. A uniform stroke would lose that distinction.

**Leaves share shadows.** In T05, inspect the tuft left of the party around (250,122). Several blades disappear into one blue-green mass at the base. A few have a one-pixel dark seam and a light face. The outer silhouette steps in and out by whole leaf tips. Inside, short angled clusters suggest more blades than are individually outlined. Compare the much larger, splayed palms in [T11](screenshots/Traversal-11-presskit.png).

**Change the direction and spacing of marks by material.**

| Look at | What carries the texture | What stays quiet |
| --- | --- | --- |
| T05 wood | Long broken curves follow the bend, then curl around cut ends. Moss interrupts the upper edge. | Broad strips of warm midtone under the party |
| [T04 cliff](screenshots/Traversal-4-presskit.png) | Stacked vertical columns, dark fissures and short light lips. The climbable edges line up across several columns. | The open water, with sparse horizontal glints |
| T11 water | Short horizontal streaks upstream, a ragged diagonal band of foam, then thin vertical threads | Large uninterrupted blue shapes below the lip |
| [T09 masonry](screenshots/Traversal-9-presskit.png) | Small offset cobble shapes appear most clearly inside light pools. Roof shingles repeat in straighter rows. | Most seams disappear in the lower corners |

## Color and value

These are **samples of rendered pixels**, ordered by visual role. They are useful for judging intervals and hue changes. T05 alone has 30,728 distinct RGB values at 640 × 360. Counting the frame's colors cannot recover the artist's base palette.

| Detail | Sampled progression | Where to inspect |
| --- | --- | --- |
| T05 leaf | `#09191D` → `#294A2A` → `#3E6F36` | y=122, x=253, 252, 265 |
| T05 wood underfoot | `#502D27` → `#935435` → `#AB643D` | x=317, y=183, 187, 191 |
| T11 upstream → froth → drop | `#243A63` → `#244E7A` → `#BFEAE7` → `#26477B` | x=372, y=183, 195, 199, 227 |
| T09 window | `#9B481B` → `#CC7626` → `#F1BF44` → `#FFFFFA` | y=115, x=215, 224, 230, 233 |

Notice how the leaf shadow moves toward blue and the light moves toward yellow-green. The wood shadow stays reddish. The foam is tinted by the water, while the brightest window nearly loses its hue. Using a single gray shadow and white highlight for every surface would flatten these differences.

### How much of a scene is bright?

The middle column gives the dark, median and bright points of each frame's value distribution. The last column measures the area at or above 200 on a 0–255 scale.

| Frame | 5th / 50th / 95th percentile | Bright area |
| --- | ---: | ---: |
| T05 bridge | 19 / 45 / 96 | 0.05% |
| T09 street | 5 / 16 / 73 | 0.77% |
| C05 fireball | 15 / 28 / 155 | 1.40% |
| T11 waterfall | 28 / 66 / 150 | 1.67% |
| W03 ridge | 22 / 103 / 201 | 5.08% |
| S03 willow | 20 / 37 / 211 | 6.45% |
| C01 snow | 5 / 41 / 236 | 27.44% |

T09 has a darker midpoint than T05 but about fifteen times as much bright area. The windows feel luminous because the street around them is allowed to fall so dark. [C01](screenshots/Combat-1-presskit.png) reverses the arrangement. The snow becomes a broad light stage, so dark figures and tree trunks carry the contrast. Treat bright area as a scene decision.

## Shadows and lighting

![T09 · Window patterns project onto the street while roofs fall into cool darkness](screenshots/Traversal-9-presskit.png)

[Creative director Thierry Boulanger describes a custom dynamic lighting pipeline](https://blog.playstation.com/2022/07/07/a-closer-look-at-the-turn-based-combat-in-sea-of-stars/). The following observations describe the visible result. A still cannot establish which marks were painted, which were computed or how a shader works.

1. **Anchor the feet.** In T05 the compact dark patch touches the boots and ends abruptly on warm wood around y=184. It is much smaller than the shadow of the bridge across the water. Those two scales separate a person touching a surface from a structure suspended above it.
2. **Give cast shadows a direction.** In [C05](screenshots/Combat-5-presskitpng.png) the brightest orb is above and right of the caster. A long broken shadow extends down and left, away from it. A much tighter dark shape remains under the other fighter. Compare their lengths and edges before choosing a generic oval.
3. **Carry the light onto nearby surfaces.** In T09 the window has an almost white center, gold panes, orange framing and red-brown spill. Dark diagonal bars break the spill on the cobbles. At y=185 the pavement changes from `#6F1E14` at x=233 to `#441514` at 237 and back to `#742014` at 241. That interruption connects the pool of light to the window lattice.
4. **Mix broad changes with crisp marks.** In C05 the ground brightens gradually across dozens of pixels. The orb has hard-edged curved bands. Warm light catches the underside of the creature above it, while its turquoise plates stay distinct. Try hiding the orb with a fingertip. The floor, shadow and creature still locate the source.
5. **Give different lights different shapes.** [S03](screenshots/Story-3-presskit.png) repeats tiny icy highlights in hanging strands and branching veins. [W01](screenshots/World-1-presskit.png) uses straight cyan beams and bright junctions to explain a puzzle. [S04](screenshots/Story-4-presskit.png) uses many little candle pools, with the largest warm patch at the hearth.

## Space, composition and interface

![W03 · Near cliff, playable shelf and a distant valley separated by atmospheric color](screenshots/World-3-coop-presskit.png)

- **Elevation.** W03 shows the top and front of the same ledge. Near rocks have dark red seams. Across the gap those seams narrow in contrast and turn lavender. Mist hides the pillars' bases while their crowns stay legible. T11 uses a blue veil over the distant forest for the same purpose.
- **Route.** Trace T04 from the pale path to the torch, then along the thin ledge under the party. The surface narrows dramatically, yet the lit lip continues the path. Nearby stone has similar texture but fewer continuous bright edges.
- **Framing.** Compare [T02](screenshots/Traversal-2-presskit.png) with T05. Glowing trees press in from the sides of a relatively quiet violet clearing. The bridge instead cuts through the middle with a warm curve. A route can read as either an opening or a solid form.
- **Interface.** Compare [S01](screenshots/Story-1-presskit.png), [W06](screenshots/World-6-playstation-presskit.png) and [C07](screenshots/Combat-7-presskit.png). Portraits break out of dialogue boxes. Inventory rows stay inside regular dark panels with a cyan selection accent. Combat groups status information at the perimeter and places small symbols near their targets. The panel backing gives tiny light text a consistent value behind it.

## A practical review pass

At 640 × 360, cover the figures and trace the route. Squint until the texture disappears and check whether the foreground, ground and distance still separate. Restore the figures and check whether each head and pair of feet survives against both light and dark terrain. At 6×, inspect a silhouette, a contact point and a material transition. Return to 1× before deciding whether any more detail is needed.

## Collection and measurement notes

The [official press kit](https://sabotagestudio.com/presskits/sea-of-stars/) supplied the [downloadable archive](https://presskits-sabotage.nyc3.digitaloceanspaces.com/sea-of-stars-asset-kit.zip). The collection preserves 44 original PNGs from its screenshots folder, with 12 traversal, 13 world and interface, 8 story and 11 combat-category frames. For W04 and W06–08, the PlayStation variant represents each scene. Eight alternate platform captures, key art, logos and posters were omitted. Scene labels are descriptive. Some frames reveal locations and bosses. Artwork belongs to its respective rights holders and is kept here for visual reference.

For each source pixel the manifest compares RGB with the upper-left pixel of its aligned 3 × 3 block. The reported fraction is over all 2,073,600 pixels, rounded to five decimals. For analysis, sample the center of each block at (3x+1, 3y+1). Compute the brightness proxy as 0.2126R + 0.7152G + 0.0722B on encoded 8-bit channels across the whole frame, including UI. Values are rounded after computing percentiles. This is a visual comparison, not a physical light measurement.

Gallery swatches for T05, T09, T11 and W03 are hand-selected pixel locations. For the other frames, group RGB channels into bins 32 levels wide, take the middle pixel in scan order from each of the six most populated bins, then include the brightest pixel. Every swatch links to its sampled location.
