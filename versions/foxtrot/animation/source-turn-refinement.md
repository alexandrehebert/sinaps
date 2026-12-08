# Foxtrot source-art turn refinement

The six-panel painting Alexandre supplied defines the snake. Sea of Stars was
the aesthetic inspiration: textured pixel clusters, warm painted highlights,
readable silhouette and a grounded contact shadow. The attachment defines the
actual scales, gold diamonds, eyes, face, bandana, tail and proportions to use.
The painting is 1536 × 1024. Each review board is cropped to 495 × 495 at native
1×. The folds, highlights and apparent pixel size are part of the character.

## What the Down → Left review caught

| Issue observed | Requirement carried forward |
| --- | --- |
| Early deliveries read as a different snake. Reinterpreted colors, scale texture, facial features and proportions drifted from the attachment. Artwork from other runs also crept in. | Begin with the supplied painting and provenance-tracked derivatives. Cut usable original pixels. Use the original face, scale clusters, bandana, gold diamonds and tail as the comparison baseline. Keep the source untouched. |
| Front and diagonal faces had strange eyes, changes to the muzzle and a middle face that read as a flat side profile. | Keep the source eye spacing, silhouette and gaze. A profile shows the visible eye naturally. A missing three-quarter drawing should show a believable 45° view of this character; inspect a full-snake drawing before cutting its head. Leave out a mouth if the line breaks up at native resolution. |
| The head widened and appeared to jump up when the last cel switched. Only two directions were visible at one point, and the middle cel arrived late. | Uniform scale during preparation, fixed scale in Godot. Register each cel on the same travel socket and check the eye line frame by frame for vertical pops; review Down, 45° and side as three distinct drawings. The reference milestone enters the middle cel during the first third of the arc. |
| The attachment's snake was off-grid. The guide sometimes disagreed with the actual motion. Earlier eye centering instructions were too broad. | Shift the complete source snake by whole pixels for each comparison. Center the live body on the cell axes. For vertical facings center the head silhouette horizontally on the vertical body axis, using the head alone and excluding the bandana knot. Measure the eyes as a continuity check and preserve their painted positions. |
| The turn sped up or slowed down, and the exit arc was angular. Tightening or replacing only the round part left a pinched section or a kink immediately after it. | Advance in traveled pixels every physics tick. Use a 90° tangent quarter-turn with a 45° midpoint. Size the outer curve for the full outgoing body width, then check the transition into both straight runs. Follow the entire tail through the bend. |
| The neck detached or changed topology. There was a drop and bump behind the bandana, and the cream stripe didn't join the neck like the original. | Body goes continuously under the cloth. Match both silhouette edges and the upward neck join. The straight flank and cream stripe remain level until the actual neck rise. Trace the rise from the matching cardinal artwork, and carry the mesh and the intact stripe behind the cloth so its end cap stays hidden. Apply the rising neck before the head changes to the outgoing drawing and check coverage through the handoff to the straight collar. Review early exit and late exit as well as the still. |
| Live body was narrower in places and the tail too wide. Stretched diamonds and a displaced vertical pattern exposed the cream-removal patch. | Use complete direction-specific source cross-sections with fixed texture registration along the body. Keep the diamonds on the centerline. Use the original cream-free vertical texture and a crisp authored cutoff through the bend. Check the tapered tip separately for a single continuous cream stripe. |
| The cream flank was too thin, wavered along the horizontal body and widened under the bandana. The live tail tip showed two cream traces. | Preserve consecutive painted stripe rows across each straight section. Picking cream pixels independently column by column creates holes and uneven edges in live playback. Sample the complete source cross-section at the taper so the stripe narrows as one trace. Check native thickness at the body, corner, bandana join and tail. |
| Crown and scarf-over-body edges sometimes lacked ink. Later attempts left a straight line across the cloth, a dark clump at the knot, and a thinner diagonal edge. | Apply consistent ink in native pixels. Follow the curved cloth contour through the overlap and keep both the top crown and knot readable. Inspect the inside overlap and outsides of the bend at the same scale. Compare the first painted row as well as the opaque rim, because its contrast affects how thick the outline reads. |
| The diagonal scarf changed color. A blue test colored pixels outside the actual cloth. | Use one runtime palette for all facings. Tint only the cloth mask, preserving folds, original scale paint, eyes, jaw and ink. Check an alternate color in the native window. |
| The live contact shadow substantially differed from the source and the horizontal body was out of its row. | Keep the shadow separate and compute it continuously from the snake. Match the artwork's footprint, color, offset and overlap for each heading. The Right plate casts its wider shadow under the muzzle. Preserve the light direction in board coordinates when reflecting the moving body. Register the reference and live poses to identical board coordinates before interpreting the diff. |
| Static captures looked better than the video or live preview. Older windows stayed open and the scene often opened in static view. | Capture the real Play renderer and its frame slider from the same build. Also capture static Godot reconstruction as its own panel. Launch the explicit milestone straight into guided Play, confirm scene and process when showing it live, and close automated verification windows. |
| The missing intermediate body pose had no original panel to compare with. | Give the full-snake intermediate its own reference and label provenance. Show original or derived full artwork, static Godot, live Godot, and the raw artwork-to-live pixel diff. Overlay the same guides on all four **after** calculating the diff. |
| Earlier attempts tried to deliver every direction before solving one. | Verify one directed turn at a time. Share intermediate visual evidence. Keep the sprite set and the remaining turns as separate follow-up scope. |

## What the first milestone established

The [standalone scene](../game/sluice/routes/down_to_left.tscn) starts in guided Play
with a frame slider, steering, reset and a bandana color picker. Its native
capture checks matched reference positions, static reconstruction, frame
scrubbing, speed and the whole tail clearing the arc. Down → Left ran at
119 px/s, 60 ticks per second, with 6/9/9 bend ticks by head cel and 7 px of
tail clearance. The middle full-snake reference is a new drawing and has
some remaining visual differences from the source character. Dynamic outlines,
the contact shadow and the body mesh also leave real differences in the
artwork-to-live diff; a static layer match alone proves registration only.

The [Down → Right brief](down-to-right-implementation-brief.md) carried this
review into the companion turn. The production renderer in this milestone and the original input
take precedence over earlier experimental sprites and sprite-generation drafts.

## Applying the brief to Down → Right

The companion scene reuses the same physical step, cadence, grid registration
and guides. Its endpoint head and belly use the top-left panel of the original.
The middle comparison uses a horizontal reflection of the full Down → Left
diagonal study, on the same unreflected floor as the live run. That middle
drawing remains a derivative. It carries the differences already present in
the generated left-facing study. The runtime bend, body outline and contact
shadow are drawn by Godot. Review the four-pane diff before accepting the pose.

The source file used by the extractor is the byte-identical copy of the
attachment at
[full-turn.png](../art/review/sluice-b-bandana-turn-concepts-v17/full-turn.png).
Use the [Foxtrot review commands](../archive/MILESTONES.md#original-art-steering-milestones)
to reproduce the capture, compare it with the retained left turn, and check
the final frame.

The initial delivery request called for a straight sprite in each cardinal
direction, three in-turn drawings per corner, and clean cutouts. The later
Foxtrot milestone deliberately reduced the playable turn to three held head
cels total while the full body animates continuously. The earlier sandbox-only
request was for an independent attempt. The later instruction brought this
work back into the actual Foxtrot runtime and kept the original attachment as
the art authority.

[Down → Left tail cream refinement](../art/review/sluice-source-down-right-v1/down-left-tail-refinement.png)
shows the split stripe, the repaired taper and the remaining differences at
the tip. [Down → Right native evidence](../art/review/sluice-source-down-right-v1/README.md)
records the first use of the next-turn brief.

## What Down → Right added

The companion turn exposed differences between shared code, registered stills
and live playback. The linked reviews preserve matching screenshots and
pixel diffs.

| What showed up in review | Fix and check to carry forward |
| --- | --- |
| The strip after the bend rose and dipped before the bandana. Its first fix made the join too abrupt. | Keep both horizontal outline edges and cream level until the collar. The fitted Right profile rises only in its last 24 px, with about 5 px of lower-edge rise and 6 px of mesh behind the cloth. These are Right-profile measurements. [Straight exit](../art/review/sluice-source-down-right-v2/README.md) · [Collar join](../art/review/sluice-source-down-right-v4/README.md) |
| The Right head shadow pooled behind the bandana, and the registered Right body shadow stopped short of the grout. | Check head and body shadow independently. Fit the Right head shadow under the muzzle, blend it with facing and carry it with any head-anchor adjustment. Both gameplay body shadows reached rail +30 px in sampled straight sections. The narrower Right preview mesh originally reached +28 px and was calibrated to +30 px. [Head shadow](../art/review/sluice-source-down-right-v3/README.md) · [Grout reach](../art/review/sluice-source-down-right-v6/README.md) |
| The Right horizontal body looked thin in the pixel diff, even though both registered silhouettes measured 37 px. The live silhouette sat one pixel high and the top ink covered an extra painted row. | Measure both outer edges before tuning geometry. Calibrate ink and source paint separately. The aligned Right still now has ink on rows 204–240 and continuous cream on rows 231–235. Motion kept the existing width. [Outline and paint alignment](../art/review/sluice-source-down-right-v5/README.md) |
| The live horizontal cream had gaps and dark flecks. The tail still looked dirty after the gaps were filled. | Carry contiguous five-row source strips in play. Let the taper mesh narrow the line, start the cream where pixels connect, and clean stray pale texels from the olive below the gold marking. Use an even source-derived palette in the narrow taper. [Straight cream](../art/review/sluice-source-play-belly-v7/README.md) · [Clean taper](../art/review/sluice-source-play-tail-v9/README.md) |
| Divisions in the cream were too irregular and then too faint at game scale. | The live target is a divider every 22 texture pixels. Use contrast sampled from the original seams, with stronger shading on neighboring pixels. Keep the bottom cream edge continuous. Check at 1×, then zoom to inspect the marks. [Divider contrast](../art/review/sluice-source-belly-seams-v11/README.md) |
| The neck cap became visible as the Right-facing sprite appeared. The Right eye also sat farther from the guide than the Left eye. | Start the rising neck before the cel changes and blend into the short Right collar after the bend. Check 11 points across the neck cap against opaque head or bandana pixels each frame through the handoff. Register both live profile eyes 15 px ahead of the guide, to the nearest pixel. Keep the source still registrations. [Neck overlap and eye placement](../art/review/sluice-source-neck-overlap-v12/README.md) |
| The middle outline looked thinner again with the same outer stroke. | Keep the 3 px stroke and the one shaded pixel band immediately inside it. The cardinal paint already has a darker transition. The diagonal fix changes the inner band while keeping the silhouette. Retest the bandana tint mask. [Middle-pose ink](../art/review/sluice-source-diagonal-ink-v13/README.md) |
| The two profile noses looked flat, the mouth marks read poorly, and the front gold motif disappeared in other views. | Reuse the retouched sprites. The profile noses are rounded, the mouth marks are painted out, and the gold detail appears as one mark in profile with a smaller far-side mark at 45°. The Down sprite and authored source plates were preserved. [Latest faces and both verified replays](../art/review/sluice-source-face-refinement-v14/README.md) |

The final Down → Left and Down → Right native replays each contain 214
frames at 60 Hz, with 6/9/9 bend ticks, 119 px/s travel, and 7 px of tail
clearance. The Right capture checks cap coverage through the bend and
collar handoff. When reporting a width, shadow or alignment measurement,
identify the registered still or the moving frame it came from.

The [archived Down → Right brief](down-to-right-implementation-brief.md)
preserves the original scope. The [archived Right → Down brief](right-to-down-implementation-brief.md)
specified the next route.

## What Right → Down added

- Use a board-space Right-to-Down rail. The same 45° gaze needs a different
  trailing-body plate when entering horizontally. The rightward profile
  collar releases into the bend. The cap seats inside the scarf before the
  diagonal cel appears and eases back onto the vertical rail as Down settles.
- Register head cels by eye row and facing-specific socket. Cyan shows the
  live tangent and gold shows the current gaze. The 45° scrub frame measured
  45.8° of travel, with a 45° drawing.
- Keep the five cream rows through the straight approach and sample the
  centered olive and gold texture once the moving body is vertical. Hold
  the world-space shadow offset independently of the body direction.
- The derived plate's opaque pixels match the static composition exactly.
  Pillow and the GPU differ by one color value on some translucent shadow
  pixels. The two original cardinal static comparisons match byte for byte.
  Keep the live differences visible in the separate diff pane.

[Right → Down native review and replay](../art/review/sluice-source-right-down-v1/README.md)

In the first Right → Down replay, the body and cream lined up on the
straight approach, but the shadow stopped two pixels short of the grout.
The live shadow now accounts for the painted flank's two outer ink pixels
at full width and eases back as the body turns vertical. The native
capture checks that the shadow reaches row 126 and leaves row 127 clear.
[Shadow refinement and new pixel diff](../art/review/sluice-source-right-down-shadow-v2/README.md)

## Cream coverage in live play

The source extractor writes the olive and gold base and the five painted
cream rows as two textures. The cream alpha is the coverage mask and
includes the darker scute seams. Both layers use the same body mesh and
rail distance so the paint moves together. The cream uses its own mask
coordinates and drops whole texels as each local body section turns
vertical. The base can transition to the vertical olive texture
independently. The original reference plates still use their registered
paint. [All three native replays and comparisons](../art/review/sluice-source-cream-v1/README.md)

## What Left → Down added

The [Left → Down implementation brief](left-to-down-implementation-brief.md) set the
left-side rail at x=91 and the approach at y=94. The left-facing collar
needed a shorter mesh reach than the right-facing collar to keep the
cap underneath the cloth before the first cel swap. The body shadow
keeps its board-space light offset and reaches row 126 along the
horizontal body, with row 127 clear. The Left head shadow is fitted
separately and blends into Down.

The [native Left → Down review](../art/review/sluice-source-left-down-v1/README.md)
records both original facing plates and a full-snake diagonal plate.
Press **0** for Left → Down from any source milestone.

The [shared Down outline refinement](../art/review/sluice-source-front-edge-v1/README.md)
rounded the right cheek and removed a protruding ink pixel group along
the bandana. The contour adjustment leaves the palette mask, head
registration and 3 px runtime outline intact.

The [Left → Up brief](source-turn-prompt.md) carries these checks forward.
The original painting supplies the Left profile. The Up and rear
three-quarter views require new authored full-snake plates. The lower
approach lane also needs its own grout measurement for the body shadow.

## What Left → Up added

The [approved artwork](../art/review/sluice-source-left-up-art-v1/README.md)
provides the rear cels for the new live turn. Each rear cel has its own
marked socket, so the lane and crown stay registered without eye
landmarks or scaling. Turn the direction of vertical texture sampling
with the new Up-facing body, and keep the lower horizontal cream on the
same edge. The rear head shadow blends through a separate diagonal
footprint. The lower lane body shadow reaches row 442 and leaves
row 443 clear. [Native Left → Up review](../art/review/sluice-source-left-up-live-v1/README.md)

## Shared olive and gold body paint

The preferred straight-Up artwork supplies one native body texture for
all five live turns. The extraction takes only the painted interior.
The body samples it by distance along the mesh through the straight
sections, bends, and taper. Cream remains independently masked so
it can turn out of sight while the olive and gold keep their positions.
The runtime still draws its own outline and shadow. Earlier reference
paintings stay available for the pixel comparisons.
[Five native replays and comparisons](../art/review/sluice-source-back-paint-v1/README.md)

The horizontal artwork supplies the cream itself, including its shade
rows and dividers. On straight horizontal sections, shift the green
texture across the flank so the gold diamonds sit midway from the
upper ink to the cream. Keep the diamonds’ shape and the texture’s
longitudinal phase as the shift eases out through a bend.
[Horizontal paint refinement](../art/review/sluice-source-horizontal-paint-v1/README.md)

## Eight-direction head turnaround

The live turns now draw from one set of eight registered heads. The
existing faces keep their silhouettes and sockets. The olive, cream,
and eye-gold ramps are shared, and the rear crown accent keeps one
paint value at its three recorded positions. All bandanas use the
same shade ramp and Godot tint method. Up-right completes the artwork
for the remaining routes. [Native head turnaround](../art/review/sluice-head-turnaround-v1/README.md)

The [second turnaround pass](../art/review/sluice-head-turnaround-v2/README.md)
fits the widest and tallest crowns around their existing sockets.
It places one eye template at pose-specific landmarks, with a narrower
far eye on the front diagonals. The rear angles hide the facial features.
The front keeps two small nostrils and the views remain mouthless.
The bandana knots use one round pixel shape. Sprite fills carry no
outer ink. Godot draws a uniform 3 px rim on all eight cels.

The [third pass](../art/review/sluice-head-turnaround-v3/README.md)
cleans the silhouette stair steps and gives the Down and Up crowns one
centered 80 × 62 shape. Side and front diagonal pairs share mirrored
paint. The rear diagonal pair mirrors the crown while keeping the
scarf tie on its original side. Each knot uses a small circular mask
with its own 2 px ink edge. The head and cloth use the existing 3 px
silhouette rim. The mirrored Right profile needed a shorter overlap
between the mesh cap and the cloth.
