# Player journey and loading concepts

Proposals generated on November 28, 2026 with the built-in image-generation tool. Visual review is pending. These are flattened design explorations, not working screens or native Godot evidence. [Journey and state rules](../../../USER-JOURNEY.md) · [Roadmap](../../../PLAN.md)

| Deliverable | Current image | Exact prompt |
| --- | --- | --- |
| Standalone first-launch loading | [Loading v1](loading-screen-v1.png) | [Prompt v1](../../source/round-22-player-journey/loading-screen/prompt-v1.txt) |
| Eight-screen solo board | [Journey v2](journey-board-v2.png) | [Correction prompt v2](../../source/round-22-player-journey/journey-board/prompt-v2.txt) |
| Settings, controls and arena-load failure | [Settings and recovery v1](settings-recovery-v1.png) | [Prompt v1](../../source/round-22-player-journey/settings-recovery/prompt-v1.txt) |
| Retained first solo board | [Journey v1](journey-board-v1.png) | [Original prompt v1](../../source/round-22-player-journey/journey-board/prompt-v1.txt) |

## Current concepts

![Loading screen v1](loading-screen-v1.png)

![Solo journey v2](journey-board-v2.png)

![Settings and recovery v1](settings-recovery-v1.png)

## Inputs and review

The loading screen uses the [approved fixed arena](../round-17-arena/reference-pose/godot-pose-v10.png) for its palette and the [earlier portrait board](../round-10-interface/portrait/charlie-bandanas-v1.png) for Charlie's illustrated identity. The first journey board uses that arena and the [earlier mobile interface board](../round-10-interface/mobile/ecrans-mobile-v1.png). Journey v2 edits journey v1 to remove the extra blueberry and slug from its four arena panels. The settings board uses journey v1 as its UI style reference. Original outputs remain byte-for-byte in these versioned images; exact prompts are paired above.

Visual inspection found legible titles and primary actions, a coherent plum/teal/cream/coral palette, and a single rosehip remaining in each arena panel of v2. The settings board includes language, two audio levels, reduced motion, controls help and retry/Home recovery. The small Ready card omits the full edge-rule and input instructions, and bandana selection omits the small in-game preview; both remain required by the journey specification. The board is a layout direction, not a complete UI asset set. Some illustration proportions, lettering and pixel scale vary between generated screens and require production fitting.

The loader's 68%, scores, slider values and selected states are examples. Its raster text, progress track and illustration are not production exports: separate lightweight background art from translated live controls, measured progress and accessible input/focus behavior. A native scene capture is not appropriate for these flattened concepts; engine and real-phone review remain pending.

## Retained iteration

![Journey v1 before food-count correction](journey-board-v1.png)
