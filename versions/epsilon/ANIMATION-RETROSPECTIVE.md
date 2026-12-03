# Charlie animation: recent work and remaining problems

The latest [map integration](art/previews/round-52-charlie-map/README.md) promotes the existing head-led 2D presentation into the default Epsilon forest review, preserving the standalone workshop and older studies. This is the user-selected integration stage: test the same rig with map food, canopy, ground shadows and reusable debug controls before adding actual gameplay steering/feeding.

**Deferred art fix — continuous cream surface.** The white jaw and cream belly are one anatomical element. Their boundary must stay aligned through turns. The current posterior fade can dissolve the jaw onto green while the body cream begins elsewhere; this is still a defect, not merely a shading difference. A future pass should fit the flexible neck cross section and/or stretch/compress its surface mapping to the actual jaw boundary, preserving continuous cream coverage without a rigid head-attached neck. Review both turn senses, vertical transitions and short bodies before closing this item.

Updated November 29, 2026. This guide consolidates the recent attempts to fix Charlie's 2D movement, including the intervening 3D experiments. It describes retained implementation and evidence; it does not grant artistic approval. [Current plan](PLAN.md) · [Production evidence](PRODUCTION.md) · [Complete change history](../../CHANGELOG.md)

## Where we are now

The current moving review is the [fixed-camera 2D direction prototype](art/previews/round-42-charlie-2d-perspective/README.md). It uses 24 complete painted head/short-neck views and a continuous body/tail on one shared rail. It corrects the perspective error in which a side-facing head lifted its chin while travelling North. Open [Launch-charlie-2d.command](tools/launchers/Launch-charlie-2d.command) for both turn senses, consecutive corners, tight S/U bends, short/long bodies, scripted growth and pause. No bandana is drawn.

The newest work is a presentation prototype. The head projects ahead of its posterior rail port; real steering, collision clearance and continuous scale flow across the painted front/body cut are unresolved. Final likeness, the thin cream/pattern step at that cut and moving artistic approval remain open. The [approved Twilight Forest v10 arena](art/previews/round-17-arena/reference-pose/README.md) is still the fixed appearance reference. Its approval does not extend to these moving studies.

The default arena and its Web proof still show the earlier arena/East-motion renderer. The new 2D workshop, directional snake review and 3D workshop are separate scenes. Completing one study does not install it into every other preview or packaged build.

## What Alexandre asked us to preserve and correct

- Match the original head, painted scale shapes/colors and continuous cream-white belly. A source-palette match alone does not establish the right silhouette or expression.
- Keep the body thick beneath the jaw. The head covers the front of the body; a thin throat bridge or pinched neck does not meet the target.
- Keep Charlie assertive and cute: a flatter crown, wedge-shaped muzzle and natural brow, with the generous warm amber eye, rounded snout tip and restrained smile.
- Turn the head on the board under the fixed camera. Toward North, show more crown/back while progressively hiding the side eye, pale jaw and underside. Draw that occlusion into the views. Rotating a profile, lifting the chin or fading white pixels does not supply the missing perspective.
- Leave bandana production for later. Keep the bare neck visible while reviewing anatomy, turns and skin continuity.
- Judge the assembled movement at actual game size as well as enlarged, paused and slowed down. Passing attachment and geometry tests has repeatedly left visible problems unresolved.

## What we tried

Revision numbers below belong to their own study series. Directional snake v10 and the approved arena v10 are different iterations.

| Attempt | Work and result | What remained wrong or unproven |
| --- | --- | --- |
| [East motion v1–v7](art/previews/round-18-motion/README.md) | Carried the approved East painting into a grid-centered route, continuous body/tail, one accepted contact, one-cell growth and digestion. V7 anchored the swallowed bulge at the original food cell and retained skin phase through held-tail growth and stopping. | An East-only baseline cannot establish other head views or convincing turns. |
| [Directional v1](art/previews/round-21-snake/README.md) | Added eight head views, seven visible jaw pairs, an occluded North feeding pose, cloth tips, short bodies, queued growth and concurrent fixed bulges. | Independently painted directions and fitted layers still needed assembled visual review; live steering was not implemented. |
| [v2](art/previews/round-21-snake-v2/README.md) and [v3](art/previews/round-21-snake-v3/README.md) | Made the exposed skin ribbon independent of head views and garment visibility; restored the exact neutral East head at 64 × 43 px with 2,018 protected RGBA pixels. | Exact pixels in one profile and small numeric root errors did not establish other views, feeding inserts or the moving composition. |
| [v4 turn fit](art/previews/round-22-snake-turn-fit/README.md), [v5 continuity](art/previews/round-24-snake-continuity/README.md), [v6 head interpolation](art/previews/round-25-snake-head-turn/README.md) | Re-aligned head/neck axes, adjusted taper and tail attachment, and explored continuous head-pose interpolation. | Runtime fitting and image interpolation could distort the face or produce muddy intermediate heads. |
| [v7 head-only turnaround](art/previews/round-26-snake-heads/README.md) | Replaced baked neck/cloth views with 32 registered skull/jaw poses while retaining the approved East reference. | The separate body/neck/garment still had to form convincing anatomy between authored headings. |
| [v8 collar](art/previews/round-27-snake-collar/README.md), [v9 cloth](art/previews/round-28-bandana/README.md), [v10 rear join](art/previews/round-29-rear-join/README.md), [v11 skull contour](art/previews/round-30-skull-collar/README.md) | Iterated neck width, 16-direction cloth, rear-skull blending and contour-fitted collars, with dressed/bare turn replays. | Improvements to individual joins did not resolve the overall appearance. |
| [v12 black-stripe fix](art/previews/round-31-front-seam/README.md) | Reproduced a southbound feeding stripe: flipped profile interpolation could sample outside opaque scale paint. Overhead sampling now uses the body's transverse UV directly. | A specific shader defect was fixed; this was not a general animation solution. |
| [v13 head-attached bandana](art/previews/round-32-head-locked-bandana/README.md) | Attached collar position, heading and width to the interpolated skull. | Alexandre rejected the garment crossing the skull and poor wrapping. Passing attachment/overlap checks missed the visible failure. |
| [v14 shared masters](art/previews/round-33-bandana-master/README.md) | Authored head/neck/bandana together, then extracted 32 cloth layers with shared canvases/pivots. Selected complete authored head/cloth frames; removed separate collar fitting and sway. | A face-crossfade trial was muddy and retained as rejected evidence. Bare throat and right/up shoulder shape still needed work. |
| [v15 shoulder](art/previews/round-34-neck-shoulder/README.md) | Moved covered attachment sections beneath the skull, derived width frames from the neck curve, preserved the outer bend and removed cloth extraction contamination. | No-leak samples at the later socket did not catch a visible pinch earlier under the jaw. |
| [v16 full-width study](art/previews/round-35-right-neck-study/README.md) and [v17 belly/jaw study](art/previews/round-36-belly-jaw-study/README.md) | Paint studies clarified the target: extend the thick body beneath the head, then connect the cream ventral band directly into the jaw. V16 A was rejected for thinning the neck; B supplied the thicker-body target. | These images did not themselves modify the game. |
| [v18 runtime correction](art/previews/round-37-belly-jaw/README.md) | Applied the full-width body and cream underside target to the right/up poses, including steeper jaw-root overlap, and recorded bare/dressed native replays. | Local connectivity and native checks passed, but the broader moving appearance still led Alexandre to request a fresh approach. |
| [Continuous 3D v1 and appearance v2](art/previews/round-38-charlie-3d/README.md) | Tested one closed tail/neck/head surface with attached face/jaw, turns, short lengths, growth and feeding. V2 refined snout, eyes, scales and cloth. | Coherent geometry did not reproduce Charlie's painted identity. These remain isolated experiments, without gameplay or platform acceptance. |
| [3D artwork mapping v3](art/previews/round-39-charlie-artwork/README.md) | Sampled the original head/body paintings, restored the cream belly and removed the bandana. | Inferred volume/projection still altered the head; exact all-angle likeness and source-faithful mouth animation were not established. This branch was superseded by the return to drawn 2D. |
| [Assembled 2D turn master](art/previews/round-40-charlie-2d-master/README.md) | After reviewing Octopath gameplay references, returned to complete drawn anatomy. Eight East-to-North head/neck/bend assemblies share a shortening straight rear drawing and play as whole frames. V3 removed the incorrect cream stripe from the upward-facing body. | The first movement sheet failed spatial/length consistency. Later sheets still had round heads, abrupt eye occlusion, pitch-biased perspective, changing patterns and unmeasured rail conformity. |
| [Head attitude A/B/C](art/previews/round-41-charlie-head-attitude/README.md) | Compared an original-like wedge, mischievous brow and firmer muzzle in four requested views each. C was preferred by the reviewers for silhouette, B for friendliness. | These were recommendations, not Alexandre's approval. Rising angles still pitched upward; only the horizontal expression informed the later yaw master. The concepts were not installed as turn frames. |
| [Fixed-camera 2D perspective prototype](art/previews/round-42-charlie-2d-perspective/README.md) | Authored 24 complete head/short-bare-neck yaw views at 15° intervals, attached their measured posterior ports to a shared body/tail rail and expanded to 12 fixtures × five lengths. North hides the eye and cream underside. | Source-pattern mismatch, posterior cream transition, visual pose changes and production collision integration remain review items. This is the current experiment, not an approved finished animation system. |

## What the newest investigation actually fixed

The round 42 guide retains each source sheet, prompt, packer/manifests, intermediate report and native capture under separate names. The important failures are part of the record:

- **Perspective and posterior paint:** three successive whole-front source sheets corrected fixed-camera yaw, the missing side-facing cream connection and a dark collar-like rear cap. The final painted port still has a thin cream/pattern transition.
- **Attachment coverage:** a v3 calibration narrowed a port too far and aborted. V4/v5 producer checks used an inset that missed real edge samples; a float guard alone did not solve this. V6 calibrates actual source-alpha coverage across the ±7.5° frame-selection interval, using the independent absolute 1 px inset contract.
- **Body texture repetition:** a native probe found flat/clamped paint after the first 249 px repeat. Explicit fractional UV wrapping corrected the macOS Compatibility result. The final native proof matches 417 source RGB samples, including samples beyond the first repeat.
- **Scale ordering:** mirrored dorsal sampling created an unwanted fern/chevron pattern. Preserving the unmirrored source-row order corrected that defect. This does not make the body and front paintings share one continuous material phase.
- **Capture validity:** an early headless blank capture is rejected evidence. Final review uses native macOS Godot rendering, with original PNG frames retained separately from lossy H.264 movies.

## Evidence and its limits

The numbers here summarize existing reports; this documentation update does not rerun engine or native capture checks. Reproduction commands, exact media versions and failed intermediate checks are in each linked study guide.

| Evidence | What it establishes | What it leaves open |
| --- | --- | --- |
| Directional v18: 18 suites, 40 focused poses and 187 native combined states | Tested regression, connectivity and rendered bare/dressed states for that renderer. | Artistic acceptance of its moving appearance. |
| 3D: 3,360 geometry poses and native growth/pause checks | Tested topology, attachment and material stability in that experiment. | Exact illustrated identity, playable integration, camera acceptance or device performance. |
| First assembled 2D: 18 existing suites, 64 prototype checks and native playback | Complete-frame playback, its tested controls and source handling. | Every painted centerline following the simulation rail or a general reusable body system. |
| New perspective study: 18 existing suites, 5,820 route/length poses, 720 half-degree headings and 1,705,870 triangle examinations | Tested rail/port agreement, terminal source coverage and non-reversed/non-degenerate geometry. | All possible configurations, collision-valid steering or aesthetic continuity. |
| New native study: 32 headings, 180 route/length states, 417 exact body RGB samples, pause/growth checks, two movies and 1,152 archived PNG frames | The recorded macOS workshop, tested texture repeats, paused pixels, held-tail growth and media integrity. | Full front/body scale flow, feeding in this renderer, arena lighting, packaged Web or phones. |

The workshop includes both ordered corner senses, double turns, tight S, compact U, serpentine, cardinal/boundary approaches and scripted growth, at lengths 1/2/3/6/10. These are deterministic fixtures. The head's posterior port is a presentation anchor, not an established logical head/collision center.

## What should happen next

1. **Review the current whole movement visually.** Compare the original reference beside normal-speed and slow native turns. Decide head silhouette/expression, progressive eye/jaw occlusion, pose changes and posterior cream/scale continuity. C's muzzle remains a proposal. If a visible defect remains, revise the assembled art or measured port before calling the animation approved.
2. **Validate the reusable local pieces.** Use a bounded library of views, straights, corners and tail shapes derived from convincing assembled motion; drawing every possible whole-snake configuration is unnecessary. Measure the actual painted centerlines, widths, overlaps and material phase. Reassemble and compare at native scale. The current hybrid rail prototype is evidence toward this, not a settled production architecture.
3. **Connect real movement after the visual contract holds.** Reconcile the head overhang with logical cell centers and swept collision clearance. Exercise buffered turns, reversal rejection, stopping mid-turn, vacating-tail cells, boundaries, self-clearance and growth in actual play. Preserve deterministic pause/reset and held skin coordinates.
4. **Complete presentation and feeding.** Apply the approved arena lighting and shadows to the accepted renderer. Add anticipation, opening jaw, accepted contact and recovery, including disappearing prey without consumption/growth. Older feeding studies supply behavior evidence, not completed feeding art for the new 2D front. Keep bandana work deferred.
5. **Package and test the accepted renderer.** Export the actual new scene and review desktop browsers, iPhone Safari and Android Chrome. The existing Web proof covers the older Arena/East-motion scenes. Measure performance, readability and input in the new build before claiming platform acceptance.

## Review entry points

| Scene or guide | Purpose |
| --- | --- |
| [Current 2D launcher](tools/launchers/Launch-charlie-2d.command) · [round 42 evidence](art/previews/round-42-charlie-2d-perspective/README.md) | Current yaw/body-rail workshop, case matrices and normal/slow/all-case movies. |
| [Retained master launcher](tools/launchers/Launch-charlie-2d-master-v1.command) · [round 40 evidence](art/previews/round-40-charlie-2d-master/README.md) | Earlier bounded eight-frame assembled turn. |
| [Directional launcher](tools/launchers/Launch-snake-review.command) · [v18 evidence](art/previews/round-37-belly-jaw/README.md) | Earlier directional rig, bare/dressed join and feeding comparison. |
| [3D launcher](tools/launchers/Launch-charlie-3d.command) · [artwork v3 evidence](art/previews/round-39-charlie-artwork/README.md) | Retained artwork-mapped 3D runtime; historical v1/v2 media remain in their own records. |
| [Arena launcher](Launch-arena.command) · [Web proof](art/previews/round-19-web-proof/README.md) | Fixed-reference arena and earlier East-only motion, separate from the new workshop. |

For graphical launches on macOS, use the repository launcher outside the restricted sandbox and inspect its process/log before opening another instance. [Launch and verification rules](AGENTS.md#verification)
