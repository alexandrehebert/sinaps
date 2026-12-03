# ADR 0007 — Fit the original Foxtrot bandana to the throat

Status: implemented for native visual review.

## Context

Alexandre selected the art visible in the original twelve-second Foxtrot replay. Its native-pixel head drawings, procedural scale colors and Moonwell plate are the comparison reference. He asked for a cloth wrap just behind the jaw, with its folded triangle and knot on opposite sides. The subsequent painted artwork remains available through its own scene.

## Decision

Use the original head drawings and scale shader in the default Moonwell scene. Use the shared Foxtrot gameplay and fruit-contact timing with muzzle landmarks for the original heads. The original travel posture raises the head by up to six native pixels.

At each pose, sample the two actual fitted skin edges at a point 12 native pixels behind the head pivot, with a bounded distance on very short bodies. Use neighboring sections to form a curved hem. Resolve two opposed anatomical roots against a single viewing direction. Paint the near flap or knot with the hem, and draw the farther one under the body. The head draws over the assembly so the front fabric edge can pass behind the jaw. Pressing B hides only the garment layers.

Draw the hem in small triangles. On a tight bend or during the bite, adjacent sections can overlap in the camera view. Drawing each facet independently keeps the remaining cloth visible where the projected hem crosses itself.

```mermaid
flowchart LR
    A["Moving head and flexible skin"] --> B["Fitted throat edges"]
    B --> C["Curved hem and opposed roots"]
    C --> D["Far fabric behind skin"]
    C --> E["Near fabric over skin"]
    D --> F["Original pixels and head silhouette"]
    E --> F
```

## Evidence

The native slow turn isolates East through North to West. The bite sequence uses an actual first fruit pickup and plays through recovery. The review renders dressed and bare versions of each frame with identical game state. Artistic fit remains for review at game size and in motion.
