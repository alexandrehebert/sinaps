# Original arena crop and first Godot board

The reference crop shows 14 × 12 cells. The illustration has an estimated 36 px cell pitch. The comparison scales the entire crop by 48 ÷ 36 using nearest-neighbor sampling. Godot draws square cells at a native 48 px pitch. The grid guides show cell centers and logical wall occupancy.

[Original in-game crop](audit/original-arena-v1.png) · [Round 14 native comparison](audit/arena-comparison-v1.png) · [Native guides](engine/arena-grid-v1.png) · [Approved v10 comparison](../round-17-arena/reference-pose/README.md)

The [comparison assembler](audit/assemble_comparison.swift) accepts a screenshot crop and a new output filename. For the v10 capture, run from `versions/epsilon/`:

```sh
swift -module-cache-path /tmp/sinaps-swift-cache \
  art/previews/round-14-arena/audit/assemble_comparison.swift \
  art/previews/round-17-arena/reference-pose/godot-pose-v10.png \
  0 0 744 764 /tmp/sinaps-v10-comparison.png
```
