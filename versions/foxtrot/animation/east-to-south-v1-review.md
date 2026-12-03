# Foxtrot east → south v1 visual review

The independent review covered all 12 authored keys per corner, the sprite-only before-and-after sequence, the native artwork pairs, and selected clean 60 Hz frames through both bends and the south-facing handoff. Frame numbers below start at zero. Times are at normal speed. Automated results are in the [validation report](../art/review/animation-factory-east-to-south-v1/validation.json). Artistic approval is pending.

## East → south

| Pose or frame | Expected and observed | Stage and evidence |
| --- | --- | --- |
| Key 01, frame 0, 0.000 s | Playback should open on the exact east drawing. The prior opening already forecast 0.296° and selected cel 1. The pilot now opens on cel 0 at 0.000° and eases into the anticipatory gaze. | Godot timing. [Prior pose index](../art/review/sluice-b-pose-check-v1/pose-index.json), [pilot native index](../art/review/animation-factory-east-to-south-v1/native-index.json) |
| Keys 09–12, frames 57–77, 0.950–1.283 s | The face should continue toward south. The previous 10→11 pair points briefly back east. The reordered artwork approaches front continuously across the corresponding keys. | Authored order. [Before-and-after flipbook](../art/review/animation-factory-east-to-south-v1/corner-01-before-after.mp4), [native face crops](../art/review/animation-factory-east-to-south-v1/qa-east.png) |
| Keys 08–09, frames 55–58, 0.917–0.967 s | The projected muzzle should move at a readable pace. In the pilot it tucks toward frontal faster than over the preceding keys. The crown and socket stay seated while the snout narrows. | Artwork. [Landmarks](../art/review/animation-factory-east-to-south-v1/corner-01-landmarks.png), [native face crops](../art/review/animation-factory-east-to-south-v1/qa-east.png) |
| Key 09–10 interval, frame 60, 1.000 s | The lower jaw should retain a single crisp contour. A few light flecks and a softened seam appear during reprojection. The silhouette and painted eyes remain readable as one head. | Runtime in-between. [Native face crops](../art/review/animation-factory-east-to-south-v1/qa-east.png), [runtime in-betweens](../art/review/animation-factory-east-to-south-v1/corner-01-in-betweens.png) |
| Keys 11–12, frames 67–74, 1.117–1.233 s | The exact south endpoint should arrive without a paint or cloth pop. The brow and cheek gain detail and the knot lobes get larger and more angular. The change is visible in the authored frames and briefly softened during reprojection. The knot remains on the same side. | Artwork, carried through runtime. [Authored comparison](../art/review/animation-factory-east-to-south-v1/corner-01-before-after.png), [native face crops](../art/review/animation-factory-east-to-south-v1/qa-east.png) |
| Key 12 and follow-up key 01, frames 76–77, 1.267–1.283 s | Both strips should use the same south endpoint. The renderer switches from east cel 165 to west cel 0. The artwork stays visually identical around the advancing socket. Socket-relative comparison found equal alpha and RGB for every visible pixel. | Godot handoff. [Handoff strip](../art/review/animation-factory-east-to-south-v1/qa-handoff.png), [native index](../art/review/animation-factory-east-to-south-v1/native-index.json) |

## Existing south → west follow-up

| Pose or frame | Expected and observed | Stage and evidence |
| --- | --- | --- |
| Keys 01–03, frames 165–175, 2.750–2.917 s | The knot should be occluded on its original side while the triangle stays attached under the jaw. The live knot recedes on screen-left and disappears behind the head by frames 173–175. Key 02's standalone authored face card omits the knot layer that the renderer still reveals in the right card. | Runtime cloth layering. [Godot pose pairs](../art/review/animation-factory-east-to-south-v1/corner-02-godot-pairs.png), [native handoff strip](../art/review/animation-factory-east-to-south-v1/qa-handoff.png) |
| Keys 11–12, frames 199–211, 3.317–3.517 s | The snout should continue toward the west profile with a stable jaw. Its small relative extension reverses at the last key, and the gray chin seam gets visually soft in the intermediate frames. The final chin and cuff return to a crisp profile. | Authored gaze and runtime reprojection. [West sprite-only flipbook](../art/review/animation-factory-east-to-south-v1/corner-02-flipbook.mp4), [west native face crops](../art/review/animation-factory-east-to-south-v1/qa-west.png) |
| West exit, frames 211–227, 3.517–3.783 s | Scale spacing should stay continuous as the corner moves down the body. The gold motif nearest the inside bend skews slightly while the larger spacing reads continuously. | Godot body texture. [West native face crops](../art/review/animation-factory-east-to-south-v1/qa-west.png), [west body-only keys](../art/review/animation-factory-east-to-south-v1/qa-body-2.png) |

At the sampled joins the neck rises into the cuff and the outline stays joined through both corners. The white belly narrows along the contour as the body rolls away, then reopens on the profile. The contact shadow remains continuous at the neck and at both bends. The body-only keys expose the spine and texture independently of the face. [East body-only keys](../art/review/animation-factory-east-to-south-v1/qa-body-1.png), [west body-only keys](../art/review/animation-factory-east-to-south-v1/qa-body-2.png), [clean quarter-speed playback](../art/review/animation-factory-east-to-south-v1/native-clean-quarter-speed.mp4)

## Review examples for the next turn

| Check | What to look for | Evidence |
| --- | --- | --- |
| Doubled features and folded morphs | Follow each iris and the dark jaw edge through a key interval. A duplicate would produce a second eye or jaw edge that moves independently. The sampled east jaw softens at frame 60 while staying a single edge. Triangle folding is checked separately. | [East native crop and atlas](../art/review/animation-factory-east-to-south-v1/qa-east.png), [east in-betweens](../art/review/animation-factory-east-to-south-v1/corner-01-in-betweens.png) |
| Detached or pinched neck | Check for an exposed floor gap under the cuff or a narrow shoulder that loses the arc into the jaw. Compare body-only and dressed pixels at the same socket. | [Earlier west shoulder comparison](../art/review/sluice-b-west-width-v1/west-width-comparison.png), [west pose pairs](../art/review/animation-factory-east-to-south-v1/corner-02-godot-pairs.png) |
| Corner texture and belly | Track successive gold marks on the inner and outer arcs. Follow the painted cream stripe as its visible width compresses against the ink edge. A cream stripe that changes tint across its full width is a separate defect. | [Neck and belly close-ups](../art/review/sluice-b-two-turns-v3/neck-and-belly-closeups.png), [west body-only keys](../art/review/animation-factory-east-to-south-v1/qa-body-2.png) |
| Cloth sides and stray paint | Track where the wrap meets the jaw. The knot should pass behind on its own flank. The opposing drape should stay seated, with one head and one body silhouette adjoining the cloth. | [South handoff into west occlusion](../art/review/animation-factory-east-to-south-v1/qa-handoff.png), [east landmarks](../art/review/animation-factory-east-to-south-v1/corner-01-landmarks.png) |

## Pose 11 redraw trial

The versioned ImageGen drawing for pose 11 appears at 2.500 s in
the registration flipbook alongside the pilot. Its chin and knot treatment approach the approved endpoint, while
the eyes and snout read nearly frontal one key early. The measured
nose-to-crown movement advances 4.34 px into the candidate and 1.49 px into
pose 12. The pilot advances 3.11 px and 2.72 px over the same two steps.
The candidate remained at sprite review because the pilot has the more
even progression. The change in paint into the shared endpoint remains
open. [Redraw comparison](../art/review/animation-factory-east-to-south-pose-11-v1/corner-01-before-after.mp4),
[registered details](../art/review/animation-factory-east-to-south-pose-11-v1/late-poses-detail.png),
[original output](../art/source/sluice-b-east-factory-pose-11-redraw-v1.png),
[exact prompt](../art/source/sluice-b-east-factory-pose-11-redraw-v1-prompt.txt).
