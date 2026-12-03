# Interface concepts and Godot previews

The phone and desktop concepts show the home, bandana selection, play, pause and results screens. The portrait studies propose coral/leaf, gold/star, cyan/wave and ivory/flower. Use a shared portrait master with a separate cloth layer for bandana variations. The touch joystick appears dynamically when playing.

| Concept | Preview | Source |
| --- | --- | --- |
| Phone | [Five screens](mobile/ecrans-mobile-v1.png) | [Master and prompt](../../source/round-10-interface/mobile/) |
| Desktop | [Five screens](desktop/ecrans-desktop-v1.png) | [Master and prompt](../../source/round-10-interface/desktop/) |
| Portrait | [Four bandanas](portrait/charlie-bandanas-v1.png) | [Master and prompt](../../source/round-10-interface/portrait/) |

Godot also renders the actual exported textures in its sprite and food viewers. The food viewer can load all 72 current drawings and their original variants. The UI boards remain flattened mockups. Interactive game screens, phone and browser exports have their own scope. [Charlie on a grid](engine/charlie-ice-review-v1.png) · [Marsh food comparison](engine/marsh-food-review-v1.png) · [Executed checks](../../exports/engine-validation/)

From the repository root:

```sh
versions/epsilon/tools/godot.sh --path versions/epsilon presentation/food_lab.tscn
versions/epsilon/tools/godot.sh --path versions/epsilon --script res://tests/capture_review.gd --audio-driver Dummy
```
