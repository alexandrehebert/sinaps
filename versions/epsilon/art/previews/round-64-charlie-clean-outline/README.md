# Charlie’s clean outline v4

Charlie’s head retained pale pixels over the plum ink in 31 of 32 headings in the earlier native audit. The fruit’s outer ink stays clear because its paint ends at a hard alpha edge. The fruit also carries a dark painted rim just inside that edge, while Charlie’s body and tail often went from the outer ink straight into bright green or cream.

The new finish uses the food renderer’s one-pixel outer stroke on Charlie’s combined head, body and optional bandana. Its shared 0.55 alpha cutoff clears the pale outer fringe. One pixel inside the edge becomes opaque and has its brightness capped, keeping the hue and any darker authored ink. Paint farther inside retains its original RGBA. The assembled silhouette follows the existing rig through turns, including the rounded tail cap.

## Native comparisons

- [Before and after at 2×](outline-before-after-2x-v1.png). V3 is on the left and v4 is on the right. The top row shows bare Charlie facing East beside the rosehip. The bottom row shows a dressed tight bend.
- [Full board at 48 px per cell](native-food-and-charlie-v1.png).
- [Original Twilight Forest illustration](../round-01/a-twilight-v1.png).

## Verification

On Apple M1 Pro with Godot 4.6.3 Compatibility, all 32 headings passed with and without the bandana, along with three tight turns. The shader matched the actual food outline on 20,782 outer pixels and retained 214,494 deeper paint pixels byte for byte. It replaced or cleared 4,967 low-opacity fringe pixels. The rosehip crop was byte-for-byte identical between versions. [Native pixel results](native-checks-v1.json)

All 18 required Godot suites passed, as did the map integration regression across 495 poses and 204,435 triangles. [Engine suites](engine-suite-v4.txt) · [Map regression](review-checks-outline-v4.json)

Artistic approval and Web/phone verification are pending.
