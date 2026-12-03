# ADR 0003 — Evaluate a continuous 3D Charlie in an isolated review

Date: 2026-11-29

Status: prototype implemented; artistic acceptance and production adoption pending.

## Context

Alexandre rejected the directional snake's appearance and requested a new prototype after discussing a coherent 3D character as an alternative. The existing pipeline joins directional paintings to a procedural ribbon. Head direction alone does not describe the incoming neck shape, and numerical attachment checks have repeatedly passed without establishing an acceptable moving silhouette.

## Decision

Keep the current 2D review and approved Twilight Forest v10 reference intact. Add a separate fixed-camera 3D review, using the existing ordered movement/event fixture and a single indexed anatomical surface from capped tail to capped muzzle. The prototype is authored parametrically in GDScript; it is not a delivered Blender model or a production skeletal asset.

The ring rig preserves the rounded route in the ground plane. Its neck changes only elevation, using a quintic lift with zero first and second derivatives at the ends. The rigid face uses the actual endpoint tangent. An initial short Hermite neck folded even with continuous endpoints; replacing the ground-plane route was therefore rejected. The existing 20 px corner radius and 15 px body half-width provide the neutral curvature margin; feeding and bulges require their own geometry checks.

Skull rings have fixed head-local topology while growth adds body rings. Skin uses tail-relative material distance on the body and head-relative distance on the skull, with a short blend under the bandana. This preserves held body scales and prevents skull scales from scrolling or re-tessellating during growth. Both surfaces remain part of one mesh. The bare shoulder blend is visible and still requires artistic review.

The jaw pivots on a head-local hinge. Eyes and nostrils are head-local geometry. A fitted bandana samples the same anatomical sections, with rooted geometric tips. There is no cloth simulation. The custom scale shader and simple outline establish a first visual direction rather than reproduce the approved painting pixel for pixel.

## Consequences

- No head sprite selection, independent collar perspective fitting or painted seam-repair shader is required in this prototype.
- The existing simulation fixture provides scripted meals, growth, fixed digestion bulges, pause and seek. It does not supply playable steering or collisions.
- The new camera is tilted approximately 59.3 degrees above the floor. The native board renders 48 px per horizontal cell and approximately 41.3 px per vertical cell. This is a camera experiment, not a matched reproduction of the approved square-cell 2D view.
- The existing floor texture is reused without changing its bytes. Arena walls, canopy and other art are not migrated.
- Meshes are rebuilt on the CPU for clarity. Web export, real-device performance, clipping/clearance, portals, customization, final anatomy and the production authoring workflow remain future decisions.
- This ADR does not supersede ADR 0002 for the existing renderer. Production replacement requires visual acceptance and platform evidence.

[Prototype, captures and commands](../../versions/epsilon/art/previews/round-38-charlie-3d/README.md)
