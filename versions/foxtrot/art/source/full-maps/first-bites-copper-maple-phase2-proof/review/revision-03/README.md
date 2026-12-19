# First Bites · revision 03

[Approved painting](../../../first-bites-copper-maple-phase1-v2/first-bites-clean.png) · [Side-by-side comparison](captures/comparison.png) · [Play the isolated build](http://127.0.0.1:59690/)

![Approved painting at left and captured game at right](captures/comparison.png)

Both halves are 1460 × 888 pixels at the same registration. The side-by-side adds only labels and a gutter. Open the PNG at its original size to inspect pixel details.

## Visual review

- [Full landscape frame](captures/landscape.png). The gate’s lintel, trunk, roots and overhead maple are taken from their original positions in the approved picture. The red and copper foliage masses continue to the frame edges. The floor retains the broad diagonal light at the upper left. The southwest rock remains beside the painted roots, west of the boundary and Charlie’s starting cell.
- [Full portrait frame, downscaled 0.434×](captures/portrait-fitted.png). The 480 × 800 capture fits a logical 1106 × 1843 view. The middle uses the same registered landscape layers. The woodland above and below comes from the Phase 1 portrait master. The portrait image is framing evidence.
- [Empty berry altar after collection](captures/cleared-altar.png) · [Gate after opening](captures/gate-open.png). Each altar retains its own slab, grasses, loose leaves and painted base contact. The door panels travel underneath the fixed arch and roots. Charlie, the forage and their cast shadows render in the live game.

### Differences from the painting

1. Charlie is the playable Gold Charlie. Its pose, face, scarf, body and shadow follow the game. The illustrative Charlie and its painted shadow were lifted from the terrain, and that small patch of hidden soil was reconstructed.
2. The berry uses the painted cluster aligned to the gameplay pickup. **Pear and crabapple are existing runtime placeholders.** Their silhouettes, lighting and ink differ from the painted fruit. The three slab surfaces immediately beneath the fruit were reconstructed from exposed stone. Their outer shapes and plant contacts come from the painting.
3. The painting shows closed doors. The opened passage is a newly exposed dark recess. The maple, roots and large banks are static scenery groups in this feasibility pass. They retain their painted contacts and shading. Individual branches do not animate, and the upper crown follows the painting’s intentional frame edge.
4. The HUD, joystick, minimap and dashed boundary are live overlays. In landscape the Levels control sits over part of the painted crest. Soil hidden under the large scenery groups is extrapolated. Portrait joins two woodland extensions to the landscape band.

## Technical registration

[Registered game frame](captures/registered.png) · [Measured coordinates](captures/registration-checks.json) · [Godot landscape geometry](captures/landscape.json) · [Pickup and exit trace](captures/route.json)

Pale blue lines mark the 13 × 9 board at its native 62 px pitch, starting at (327,165). Gold follows the dashed paths read from the running boundary. White crosses identify session cell centers. Cyan rings identify the lifted food sprite origins. The short cyan line marks the threshold below the exit cell.

| Feature | Session cell | Native cell center | Sprite origin for forage |
|---|---|---|---|
| Berries | (3,2) | (544,320) | (544,312) |
| Pear · placeholder | (9,2) | (916,320) | (916,312) |
| Crabapple · placeholder | (6,6) | (730,568) | (730,560) |
| Charlie at start | (2,8) | (482,692) | |
| North exit | (6,−1) | (730,134) | Threshold at (730,165) |

The capture and preparation scripts retain the game and source coordinates. Registration checks answer whether the layers are positioned correctly. Visual acceptance is pending.

## Performance

**Unresolved.** The reported 13 FPS capture and the previous failed frame-time check remain open. Revision 02 averaged 60.00 FPS on M1 Pro Metal but recorded 90 of 1,920 intervals over Foxtrot’s 18 ms limit. Revision 03 was rendered for composition review. No sustained frame-time run or supported-device sign-off was performed for this revision. [Previous timings and test environment](../revision-02/performance.md)

## Reproduction

The [extraction script](derive.py) reads the approved landscape and portrait sources. [placements.json](placements.json) stores registered source-space origins. [Scene assembly](scene.gd) and the [isolated stager](stage.py) install the layers only into a new disposable First Bites project. The existing game supplies the board, movement, pickup state, shadows, HUD and boundary. Review-mode stepping is available only with the inspection query. Without that query, normal input and physics run.

From the repository root, use a fresh directory for a repeat.

```sh
R=versions/foxtrot/art/source/full-maps/first-bites-copper-maple-phase2-proof/review/revision-03
PY=versions/foxtrot/.venv/bin/python
W=$(mktemp -d /private/tmp/first-bites-review.XXXXXX)
mkdir "$W/web"
"$PY" "$R/stage.py" "$W/project"
export GODOT_BIN="$PWD/versions/epsilon/.tools/Godot.app/Contents/MacOS/Godot"
"$W/project/tools/Launch-foxtrot.command" --headless --editor --import --quit
"$W/project/tools/Launch-foxtrot.command" --headless --export-release 'Foxtrot Web' "$W/web/index.html"
python3 -u "$R/../revision-02/serve.py" "$W/web"
```

The saved frames were captured using the [Playwright runner](capture.cjs), Chromium on ANGLE Metal, device scale factor 1, and the Godot 4.6.3 Web Compatibility renderer. The [review script](review.py) adds the labels and grid after capture.
