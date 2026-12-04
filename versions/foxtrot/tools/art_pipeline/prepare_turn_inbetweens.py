#!/usr/bin/env python3
"""Register the six new shared Sluice inbetweens in native pixels."""

from PIL import Image, ImageOps

from prepare_right_down_head_poses import (
    CANVAS, HEADS, ROOT, fit_cloth_sprite, fit_collar, trace_wrap_edge, widen_wrap,
)
from retouch_sluice_muzzle import IDLE_NOSTRILS, accent_nostrils


SOURCE = ROOT / "art/source/sluice-up-turn-head-poses-v1"
UP_POSES = {
    # Panel column/row, width, head left/top, and registered scarf donor.
    "right-up-early": ((0, 0), 80, (54, 27), "up-right", (36, 59)),
    "right-up-late": ((1, 0), 77, (52, 37), "up", (44, 51)),
    "left-up-early": ((0, 1), 80, (47, 27), "up-left", (52, 58)),
    "left-up-late": ((1, 1), 77, (51, 37), "up", (44, 51)),
}


# Native collar crests traced on each registered head. They leave the end
# beside the knot in the donor pose so the tie remains connected to the wrap.
WRAP_EDGES = {
    "left-up-early": [(55, 84), (61, 87), (69, 91), (78, 94), (88, 95),
                      (97, 94), (106, 91), (112, 87), (116, 82), (118, 70), (119, 64)],
    "right-up-early": [(57, 77), (63, 81), (71, 88), (79, 90), (89, 92),
                       (100, 92), (109, 89), (115, 86)],
    "left-up-late": [(59, 89), (65, 94), (73, 98), (83, 101), (91, 101),
                     (101, 100), (109, 97), (118, 89)],
    "right-up-late": [(59, 89), (65, 93), (73, 98), (83, 100), (93, 100),
                      (102, 98), (110, 96), (118, 89)],
    "left-down-early": [(44, 76), (50, 74), (59, 74), (68, 72), (77, 70),
                        (84, 65), (90, 61), (92, 59)],
    "left-down-late": [(33, 73), (37, 77), (42, 79), (46, 81), (62, 82), (70, 81),
                       (80, 78), (88, 74), (97, 68), (102, 67)],
}


def read_layer(facing, layer):
    return Image.open(HEADS / f"{facing}-{layer}.png").convert("RGBA")


def place(image, position):
    layer = Image.new("RGBA", CANVAS)
    layer.paste(image, position)
    return layer


def register_cloth(pose, donor, donor_socket, socket, collar):
    if pose == "left-down-late":
        # Foreshorten the frontal drape toward the neighboring diagonal.
        layers = fit_cloth_sprite(donor, (20, 67, 102, 124))
        # Raise the outer ends of the tie toward the diagonal position,
        # keeping the root at the upper edge of the wrap.
        for layer in layers.values():
            tie = layer.crop((20, 60, 34, 87))
            layer.paste((0, 0, 0, 0), (20, 60, 34, 87))
            for x in range(tie.width):
                lift = round(5 * (1.0 - x / (tie.width - 1)))
                layer.paste(tie.crop((x, 0, x + 1, tie.height)), (20 + x, 60 - lift))
    else:
        offset = tuple(target - start for target, start in zip(socket, donor_socket))
        layers = {name: place(read_layer(donor, name), offset) for name in ("cloth", "dye")}
        fit_collar(layers, collar)
    if pose == "left-up-early":
        widen_wrap(layers, [(55, 55), (80, 81), (107, 112), (115, 120), (131, 134)])
    trace_wrap_edge(layers, WRAP_EDGES[pose])
    for name, layer in layers.items():
        layer.save(HEADS / f"{pose}-{name}.png")


def main():
    sheet = Image.open(SOURCE / "heads.png").convert("RGBA")
    panel_width, panel_height = sheet.width // 2, sheet.height // 2
    for pose, (panel, width, position, donor, donor_socket) in UP_POSES.items():
        x, y = panel
        head = sheet.crop((x * panel_width, y * panel_height,
                           (x + 1) * panel_width, (y + 1) * panel_height))
        head.putalpha(head.getchannel("A").point(lambda alpha: 255 if alpha >= 128 else 0))
        head = head.crop(head.getbbox())
        head = head.resize((width, round(head.height * width / head.width)), Image.Resampling.NEAREST)
        layer = place(head, position)
        accent_nostrils(layer, IDLE_NOSTRILS.get(pose, ()))
        layer.save(HEADS / f"{pose}-skin.png")
        register_cloth(pose, donor, donor_socket, (90, 90), [])

    # Reverse the yaw of the two front-side drawings. The cloth still sits on
    # the same side of the snake as the neighboring left and down drawings.
    for suffix in ("early", "late"):
        skin = ImageOps.mirror(read_layer(f"right-down-{suffix}", "skin"))
        skin.save(HEADS / f"left-down-{suffix}-skin.png")
    register_cloth("left-down-early", "left", (54, 83), (67, 86),
                   [(45, 0), (52, -7), (63, -6), (78, -4), (93, 0)])
    register_cloth("left-down-late", "down", (54, 100), (69, 90), [])


if __name__ == "__main__":
    main()
