# ADR 0006 — Drive Charlie’s painted turnaround with the flexible neck

Status: implemented for Foxtrot visual review.

## Context

Alexandre selected the original Foxtrot turnaround for the expressive eyes, raised profile, cream throat, irregular scales, and coral folds. The first playable draft drew a simpler head and generated the scales in a shader. Its appearance differed from the image used to establish the character.

## Decision

Use the original Foxtrot turnaround as the runtime source. Extract eight registered head and bandana pairs, including the original painted folds. Record each pose’s neck join and muzzle. Build the body material from a painted run of scales and belly scutes in the Foxtrot concept. Map it by distance behind the head so the existing pattern retains its phase when the tail grows.

At rest the painted head sits on an elevated neck. As Charlie approaches food, a gameplay-controlled plunge moves the mouth toward the current fruit. The display lowers and bends the head and near neck together, briefly holds at the fruit, and rises again. The logical position, collision, and time at which fruit counts stay on the grid. A dressed and bare pose share the same transform.

```mermaid
flowchart LR
    A["Original turnaround"] --> B["Eight head and cloth pairs + landmarks"]
    C["Original painted scales and scutes"] --> D["Textured flexible body"]
    E["Grid approach and food contact"] --> F["Raised neck or targeted plunge"]
    B --> F
    F --> D
    F --> G["Registered head and cloth"]
    D --> H["One assembled silhouette"]
    G --> H
```

## Consequences

The art's eye, jaw, scales, and cloth remain visible on the moving character. Individual pose registration and the handoff between the painted neck and the flexible body need review at game scale. If a pose jumps noticeably, the next pass should check its landmarks and silhouette at the actual turn speed. The short food plunge uses the retained directional paintings and their muzzle landmarks. New open-mouth artwork can be evaluated in a later pass.
