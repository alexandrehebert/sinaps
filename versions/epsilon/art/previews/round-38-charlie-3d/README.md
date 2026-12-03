# Continuous 3D Charlie prototype v1

**Current runtime:** [artwork mapping v3, without a bandana](../round-39-charlie-artwork/README.md) replaces procedural paint and face geometry with samples from the retained artwork. The v1 captures below and [appearance v2](appearance-v2.md) remain historical studies with immutable snapshots.

An independent experiment requested by Alexandre after rejecting the directional snake's moving appearance. The existing renderer, original paintings and project main scene remain available. This prototype tests coherent volume, continuous turns and attached features before committing to a production 3D pipeline.

![Final native workshop](workshop-final-v1.png)

[Final 30-second native replay](turns-final-v1.mp4) · [Paired dressed/bare turns](turns-final-v1.png) · [Short snakes and plain surfaces](shorts-final-v1.png) · [Growth surface proof](growth-surface-final-v1.png)

## Run and inspect

Open [Launch-charlie-3d.command](../../../tools/launchers/Launch-charlie-3d.command), or run from the repository root:

```sh
versions/epsilon/tools/godot.sh --path versions/epsilon --resolution 1200x940 presentation/charlie3d/charlie_3d.tscn
```

On macOS, use the repository launcher outside the restricted sandbox. The UI provides three routes, initial lengths one/two/three/six cells, a timeline, Bandana, Plain surface, Feeding, Pause and Restart. Space pauses, R restarts, 1–3 select routes, B toggles the bandana and M toggles the plain surface. The enlarged anatomy panel renders the same model and pose with a closer fixed camera. Timeline seeking reconstructs the pose directly.

The recorded replay contains three ten-second segments at real-time 24 fps: clockwise turns, counterclockwise turns, and tight alternating S bends. Each segment starts with six cells and scripted meals. There is no player steering or collision loop in this study.

## Character construction

- One closed indexed surface runs from tail to neck to snout. Procedural rings provide a continuous 3D deformation rig, with a separate head-local jaw hinge and attached eyes/nostrils.
- The neck follows the existing rounded ground route. A C2 quintic elevation curve raises it into the head; it does not fit a new ground-plane bend beneath the skull.
- A shared section frame fits the collar and roots its two tips. Bandana removal leaves the anatomy unchanged. Secondary cloth motion and embroidery remain unfinished.
- The olive scale shader, cream ventral scutes, outline and stepped lighting are an initial illustrated treatment. Body material distance stays tail-relative; skull paint and topology stay head-relative through growth. The short transition is under the collar and remains visible in the bare view.
- The original forest floor tile is loaded as an imported texture. No source artwork, prompts or old asset bytes were modified; no new generated bitmap art was used.

The camera is tilted approximately 59.3 degrees above the floor. In the native 744 × 640 board capture, horizontal cell spacing is 48 px and vertical spacing is about 41.3 px. The character's nominal body diameter is 30 world px before projection. This view is an explicit camera experiment; it is not the approved arena camera. The workshop displays the board at its native size and provides a separate enlarged detail view.

[Architecture decision](../../../../../docs/decisions/0003-charlie-3d-prototype.md) · [Rig source](../../../presentation/charlie3d/charlie_rig_3d.gd) · [Material source](../../../presentation/charlie3d/charlie_skin.gdshader)

## Verification and limits

| Check | Actual result |
| --- | --- |
| Existing Epsilon runner | All 18 existing suites passed; retained reports are in [engine-checks](engine-checks/). |
| Independent 3D geometry regression | 3,360 poses and 10,712,832 triangle examinations, zero reversed or degenerate faces. All eight turn orders, lengths one/two/three/six, feeding/growth during turns and tight zigzags. |
| Surface and timing invariants | Closed connected topology, finite unit normals, continuous neck/head positions/tangents/widths, held-tail UV phase, garment-independent anatomy, pause, deterministic seek and restart passed. |
| Native review | 24 dressed/bare turn states and 16 short/plain states; identical paused pixels. Final capture also checks unchanged runtime-source hashes. |
| Native skull material during growth | 30 green skull samples at 0.10 and 0.40 seconds after contact have zero RGB difference, with an actually held tail. Cosmetic bite/lift are disabled only for this isolated material comparison. |
| Movie | 720 native PNG frames, 744 × 640 H.264, 24 fps, 30 seconds; encoder checks dimensions, duration and a decoded proof. Native frames remain in their ZIP archive. |

See [geometry report](geometry-final-v1.txt), [native capture log](native-final-v1.txt), [native state/hash report](native-checks-final-v1.json), [growth readback](growth-surface-final-v1.json), and [movie readback](turns-final-v1.json).

These are implementation and native macOS checks, not artistic approval. The head silhouette, facial expression, bandana shape/finish and body material are draft art. Arbitrary steering, collisions and wall clearance, very long snakes, portal transit, packaged Web rendering, phone performance and the final production modeling workflow remain unverified. The code rebuilds meshes on the CPU and has no measured production frame-rate claim.

## Retained iterations

Blockout v1 exposed reversed triangle winding; v2 corrects it. Styled v1 was too bright and regular; v2/v3 refine the palette and scales. The independent geometry review also rejected the short fitted Hermite neck and required closed endpoint caps. Its replacement preserves the ground rail and passes the final sweep.

Styled v3 is the first shared 30-second motion preview on a neutral stage. Styled v4 adds the forest floor and local head material coordinates, but its enlarged viewport was empty and its growth-test fixture raised a typed-array error. Its printed PASS is invalid and must not be treated as passing evidence. Its native frames and full log are retained as an unsuccessful trial; it was not encoded as an accepted movie.

The v5-check fixture and anatomy viewport run correctly but expose a 6/255 RGB change during growth: fixed texture coordinates alone did not prevent skull re-tessellation. V6-check fixes head-local topology and reaches zero sample difference. Final v1 records that result with explicit green-surface samples, source hashes and the final replay. Earlier images and reports retain their own names.

## Reproduce

```sh
SINAPS_CHECK_REPORT_DIR=versions/epsilon/art/previews/round-38-charlie-3d/engine-checks versions/epsilon/tools/check_godot.sh
versions/epsilon/tools/godot.sh --headless --path versions/epsilon --script res://tests/test_charlie3d.gd
versions/epsilon/tools/godot.sh --path versions/epsilon --script res://tests/capture_charlie3d.gd --audio-driver Dummy -- --review --record --revision=NEW-REVISION
SWIFT_MODULECACHE_PATH=/tmp/sinaps-charlie3d-swift-cache swift -module-cache-path /tmp/sinaps-charlie3d-swift-cache versions/epsilon/tools/encode_coordination_video.swift /tmp/sinaps-charlie3d-NEW-REVISION versions/epsilon/art/previews/round-38-charlie-3d/turns-NEW-REVISION.mp4 24
```

Use a new revision suffix for later captures and preserve the matching runtime state. The macOS encoder requires unused movie/report/proof filenames. Do not replace the files in this entry.
