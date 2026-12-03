# ADR 0005 — Build Foxtrot around one moving snake silhouette

Status: accepted for the first Foxtrot prototype. Artistic and device approval are pending.

## Context

The original SINAPS artwork has a cream underside that runs into the jaw, visible scale clusters and a folded coral bandana. Previous prototypes established that a numerical attachment check can pass while the moving character still looks assembled. Foxtrot is a separate project so the rendering and art direction can be tried on a small playable board.

## Decision

Use Godot 4 in Compatibility mode and render at 480 × 300 native pixels. Gameplay advances on a 12 × 9 grid of 24 px cells. The renderer receives one ordered ground path and one heading. It uses the path for the continuous body and neck, and the heading for the perspective of the head. Paint and shading follow the assembled silhouette. Keep logical occupancy attached to the ground path even when the head rises.

```mermaid
flowchart LR
    A["Direction, food, and grid occupancy"] --> B["Sampled tail-to-head path and heading"]
    B --> C["Continuous shaded body and head"]
    C --> D["Fit wrap and fold around the neck"]
    B --> E["Ground shadow"]
    D --> F["480 × 300 world raster"]
    E --> F
    G["Registered Moonwell plate"] --> F
```

The Moonwell illustration and plate are original generations. The runtime plate is registered to the logical board. The character uses original runtime drawing rather than flat crops from the concept. The concept provides the scale shapes, value separation, garment silhouette and ambient-versus-lantern color targets. Sabotage's account of reusing directional sprite information for shadows supports deriving effects from the same pose that draws the character. [Sea of Stars lighting interview](https://www.mclibre.org/descargar/docs/revistas/wireframe/wireframe-43-en-202010.pdf#page=9)

## Consequences

The replay and keyboard modes share an input-to-pose contract. Individual views, thin cream bands, folds and projected shadows still need visual review at native scale. The raster reference is intentionally smaller than Epsilon's. Foxtrot can adopt painted overrides where the runtime head cannot preserve expression or silhouette through a turn. Consider a different engine if a measured renderer or target-device constraint justifies the cost.
