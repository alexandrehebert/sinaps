# Mechanism preparation v1

[Latest contact sheet with full-silhouette clearance](mechanisms-v4.png) · [Retreat correction](mechanisms-v2.png) · [Intermediate body-width calibration](mechanisms-v3.png) · [First contact sheet](mechanisms-v1.png) · [Manifest](../../../exports/mechanisms-v1/manifest.json) · [Design contract](../../../../data/design/mechanism-art-v1.json)

Twenty transparent static poses prepare the first campaign mechanisms independently of Charlie's moving rig: four spike states, two permanent switch states, two door states, two pressure-plate states, retracted and deployed bridges, a rolling boulder, an open groove crossing, inactive and active blue and orange portals, and locked and open campaign exits. This is review artwork; gameplay, smooth animation, collision and platform verification remain pending.

The sprites use clustered plum stone, warm ochre edges, sparse moss and crisp contours against the approved forest palette. No cast shadow is baked into an export. Floor switches, plates, spikes and the boulder use 56 × 56 px canvases around a logical 48 px tile. Portals, doors and exits use 144 × 128 px canvases, calibrated uniformly from the source so the threshold clears the full approved 49 px Charlie silhouette plus a margin. The bridge spans one by two cells on 56 × 104 px, and the groove spans two by two cells on 104 × 104 px. The boulder's 40 px silhouette separates its physical volume from the larger scenery frames. The latest sheet shows small exports at 2× and arches at 1×. Its 96 px grid pitch measures the 2× small exports; use the native contact review for the shared 48 px world scale. The large arches retain a one-cell logical trigger, while their painted extent requires level placement clearance. Walkability, blocking geometry and reserved map cells remain undefined by this art pack. The first sheet is retained as the initial iteration, including its earlier grid calibration.

Warning spikes carry amber corner tabs and small protruding tips. Active spikes extend high; the retreat v2 pose removes the amber warning tabs while tips remain visible. A withdrawing pose does not define a safe collision interval: simulation data must specify when exposure ends. The switch and door share a diamond glyph. Blue portals use circles and orange portals use triangles; the exit uses a double chevron. These identity cues remain different without relying on color alone.

## Portal and exit preparation

Each portal, door and exit has rear and foreground PNGs split at y = 110 in its 144 × 128 px canvas. Their exact recomposition equals the full sprite. The local keep mask retains y ≥ 110, and the broad 144 px mask retains the south approach below its [72,72] anchor. White means keep. Apply the same threshold to the complete silhouette, cloth, digestive bulge and shadow before drawing the foreground lip. Manifest anchors, trigger footprint, draw offset and aperture measurements are explicit. At that plane the portal gaps are 59–60 px, the exit is 59 px, and the open door is 63 px. The packer enforces a minimum 56 px aperture; the smaller first calibration failed this preparation check and remains as a comparison.

The authored opening faces south. North, east and west metadata defines geometric transforms for later threshold work, not independently painted, world-lit directional art. Full-body entry and exit, the first turn, long bodies, the maximum bandana/bulge envelope, and blocked destinations require future native transit checks. The aperture measurement is a static alpha measurement against the approved maximum painted width; it does not prove that a moving Charlie, its projected shadow or a larger bulge fits at every turn. The larger arch proportions and pixel finish still need artistic review at the actual world scale.

## Reproduce and limits

From `versions/epsilon/`:

```sh
swift -module-cache-path /tmp/sinaps-mechanisms art/source/round-19-preproduction/mechanisms/pack.swift
```

The packer checks source transparency, nonempty and binary exported alpha, three-pixel transparent margins, a clear aperture center for open arches, and byte-exact rear/front recomposition. It writes the atlas, individual PNGs, masks, measurements, validation and latest contact sheet. [Recorded pack output](../../../exports/mechanisms-v1/pack-report.txt)

The exact built-in image-generation prompts and original sheets are preserved in [the source directory](../../../source/round-19-preproduction/mechanisms/). The retreat correction is a separate v2 master; the packer selects only its corrected top-right sprite while preserving the other original states. It excludes the loose marks above that source cell. The previous retreat PNG remains available. Independently painted states have small masonry contour differences; they are key poses rather than a registered frame-by-frame animation. Patrol, fragile ground and jets remain later work.
