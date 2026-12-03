# Dressed master and registered texture cuts

ImageGen produced the dressed East master and the hidden skin restoration. In the second pass, the face, neck and clothing changed size together in the original drawing. The packer scales the whole master once, by 26/118 against the measured trunk width, before making its registered cuts. The reduced master is 421 × 46 px. The head and clothing layers share a 95 × 46 px canvas.

[Dressed master](../../../source/round-12-coordination/charlie/master-dressed-v2.png) · [Dressed prompt](../../../source/round-12-coordination/charlie/prompt-master-v2.txt) · [Hidden skin master](../../../source/round-12-coordination/charlie/master-bare-v2.png) · [Restoration prompt](../../../source/round-12-coordination/charlie/prompt-bare-v2.txt) · [All source variants](../../../source/round-12-coordination/charlie/)

| Marker | Coordinates | Role |
| --- | --- | --- |
| `body_socket` | [4,33] | Rear cut and body joint |
| `head_anchor` | [69,19] | Logical head anchor |
| `mouth_socket` | [88,19] | Food contact |
| `neck_socket` / `collar_socket` | [53,28] | Shared attachment on skin and cloth |
| `cloth_pivot` | [39,27] | Loose end attachment beneath the knot |

The visible coat layers preserve the dressed master. Restored skin appears only underneath the cloth mask. The packer verified zero differing pixels between the assembled head and its master crop after common alpha thresholding. The trunk and tail share a 27 px cross section with center y=14. The rear body cut uses x=4 on the ribbon and x=118 on the tail. Both the tail join and neck join share eight native columns. The demonstration uses a fixed length. Growth and additional directions require separate artwork and checks.

[Exports and layers](../../../exports/coordinated-charlie-v1/) · [Metadata](../../../exports/coordinated-charlie-v1/manifest.json) · [Packer checks](../../../exports/coordinated-charlie-v1/validation.json) · [Native motion study](../README.md)

From `versions/epsilon/`:

```sh
swift -module-cache-path /tmp/sinaps-coordinated-cache tools/pack_coordinated_charlie.swift
```
