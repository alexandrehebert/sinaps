# ADR 0002 — Author Charlie's head and garment in shared poses

Date: 2026-11-29

Status: implemented for directional review; artistic approval pending.

## Context

Alexandre rejected the v13 collar: attachment measurements passed while the visible cloth crossed the skull and failed to wrap the neck. Separately authored head and accessory views left perspective and occlusion to runtime offsets, width fitting and a second directional blend. The bare throat and belly also exposed a lighting discontinuity.

## Decision

Author head, short neck and bandana together for every directional pose. Preserve the assembled source and exact prompt, then export a customizable cloth layer registered on the corresponding head canvas. Keep the approved head pixels. Source registration is an export step checked visually with those original heads; generated green neck paint is a fit reference rather than a new head-locked runtime strip.

Use the same 160 × 160 canvas, pivot, pose ID, jaw state and head transform for the split assets. Display one authored directional frame at a time, while retaining the interpolated socket/muzzle geometry and residual rotation. A trial crossfade made intermediate painted heads muddy even after their layers were registered; alpha crossfading is disabled in the final review. Direction changes therefore have discrete sprite-frame transitions.

Compose skin and cloth inside the selected pose, with neck shading applied before fabric. The shader retains optional neighboring-pose blending, covered by a native GPU test. If it is used again, compose each pose first, then blend the assembled results once: alpha composition and interpolation do not commute, and independently blending layers introduces extra ghosts.

Remove independent collar rotation, fit, width deformation and sway from this review. Keep the continuous body ribbon as the exposed neck, with lengthwise material coordinates anchored during growth. Calibrate throat shading locally at that join.

## Consequences

- Customization can replace cloth pixels without rebuilding head geometry.
- Every additional pose or garment requires a correctly registered authored layer; a transform does not substitute for a matching drawing.
- Restoring the original head after generation requires checking the calibrated assembly again. Pixel recomposition alone cannot establish that the generated fit looks right.
- Export recomposition, GPU composition, body phase and native bare/dressed turns are separate checks. Neither numerical attachment accuracy nor successful generation establishes artistic approval.
- Secondary cloth animation can return after the static garment fit is accepted, using matching authored frames or deliberately rooted parts.
