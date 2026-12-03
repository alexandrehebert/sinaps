# Charlie’s paint contrast v1

Charlie's runtime green midtones were brighter and more compressed than those in the original Twilight Forest gameplay illustration. The sampled cream belly was brighter, while the jaw was dimmer and cooler. The new grade deepens green shadows and midtones with a smooth roll toward the highlights, darkens the belly scutes, and warms and lifts the cream jaw. It works in the existing head and body materials at every pose.

## East profile measurements

Values are display brightness on a 0–255 scale. Green contrast is the difference between the 90th and 10th percentiles. The runtime before and after samples use the same pixel locations.

| Sample | Original | Before | After |
| --- | ---: | ---: | ---: |
| Head green median | 121 | 135 | 115 |
| Head green contrast | 125 | 108 | 123 |
| Body green median | 109 | 128 | 111 |
| Body green contrast | 126 | 116 | 128 |
| Cream belly median | 188 | 194 | 184 |
| Cream jaw median | 197 | 175 | 187 |

A separate, broader East sample found the same direction of change. The precise values depend on the boxes and pigment masks. [Native check results](native-paint-checks-v1.json) · [Broader East sample](east-pigment-measurements-v1.json)

## Native review

- [Original, before and after at 3×](original-before-after-3x-v1.png). The top row begins with the original illustration. The bottom row shows the same tight bend before and after.
- [Full board at 48 px per cell](native-charlie-grade-v1.png).

All 32 headings passed both bare and dressed, along with three tight turns. Native Godot Compatibility readback confirmed exact coverage and outer ink, unchanged sampled amber eye and visible bandana pixels, and unchanged board pixels outside Charlie in the comparison. All 18 required suites passed. [Engine suites](engine-suite-v1.txt)

Artistic approval and browser and phone verification are pending.
