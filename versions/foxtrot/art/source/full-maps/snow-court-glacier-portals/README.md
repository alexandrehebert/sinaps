# Snow Court glacier portals

[Populated painting](generated.png) · [Native reference](reference.png) · [ImageGen prompt](prompt.txt)

[Registered Snow Court at 1×](../live/snow-court-glacier-rest.webp) ·
[Active crossing at 1×](../live/snow-court-glacier-crossing.webp) ·
[Sealing at 1×](../live/snow-court-glacier-closing.webp) ·
[Animated crossing](../../../review/snow-court-glacier-portals/crossing.webp)

The glacier portals occupy the blue and amber floor transit cells. The
full-map painting shows the two glacier portals, the two original standing
ovals, the ice gate, Charlie, key, and forage in one composition.

The [bake](../../../../tools/art_pipeline/prepare_snow_court_glacier_portals.py)
traces each painted silhouette and its opening. It uses the same scale on
both axes and translates each painted threshold to its existing gameplay
anchor. The aperture mask lets the current move inside the ice and lets
frost close over the amber opening while the surrounding fins stay planted.

The painted contact points landed below the gameplay cells. The bake uses
the traced source contacts at (354, 503) and (906, 833), then translates
each local cel to its own ground point on the 62-pixel grid. The transit
cells are (4, 5) for blue and (14, 11) for amber. The native review checks
the fixed ice frames from in front and behind Charlie and the amber aperture
through the crossing.
