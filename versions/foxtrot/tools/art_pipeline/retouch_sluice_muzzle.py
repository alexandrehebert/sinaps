"""Refine the nostril paint in the registered head cels."""


# Each span covers one row of the extra mark and its shadow in the cream.
# The mirrored left-to-down inbetweens inherit the right-to-down correction.
CREAM_RETOUCH = {
    "down": ((87, 48, 49), (87, 59, 60), (88, 48, 50), (88, 58, 60),
             (89, 47, 50), (89, 58, 60), (90, 48, 49), (90, 59, 60)),
    "left": ((59, 11, 11), (60, 10, 12), (61, 10, 11)),
    "right": ((56, 133, 133), (57, 132, 134), (58, 132, 134)),
    "right-down-early": ((63, 130, 131), (64, 130, 130)),
    "right-down-late": ((74, 110, 110), (75, 110, 111),
                        (73, 118, 118), (74, 117, 119)),
}

# Only the existing cores of the painted nostrils receive more contrast.
IDLE_NOSTRILS = {
    "down": ((78, 49, 50), (79, 49, 50), (78, 58, 59), (79, 58, 59)),
    "right": ((47, 132, 132),),
    "left": ((50, 13, 13),),
    "down-right": ((60, 123, 123), (61, 124, 124), (60, 131, 132)),
    "down-left": ((61, 20, 21), (62, 20, 21), (61, 28, 28), (62, 27, 28)),
    "right-down-early": ((56, 130, 130), (56, 135, 135)),
    "right-down-late": ((66, 110, 110), (67, 109, 110), (66, 118, 119)),
    "right-up-early": ((72, 129, 129), (73, 129, 129)),
    "left-up-early": ((73, 51, 51), (74, 51, 51)),
}

# The fully open front and diagonal jaws use separately painted expressions.
BITE_NOSTRILS = {
    "down": ((74, 46, 47), (75, 47, 48), (74, 62, 63), (75, 61, 62)),
    "right-down-early": ((54, 131, 132), (55, 131, 132), (54, 136, 136)),
    "left-down-early": ((54, 26, 27), (55, 26, 27), (54, 22, 22)),
    "down-right": ((56, 131, 131), (57, 130, 132), (58, 131, 132),
                   (56, 135, 136), (57, 135, 135)),
    "down-left": ((57, 18, 18), (58, 17, 19), (59, 17, 18),
                  (57, 13, 14), (58, 14, 14)),
    "right-down-late": ((61, 117, 117), (62, 116, 118), (63, 117, 118),
                        (61, 122, 123), (62, 122, 122)),
    "left-down-late": ((61, 41, 41), (62, 40, 42), (63, 40, 41),
                       (61, 35, 36), (62, 36, 36)),
    "right": ((50, 131, 132),),
    "left": ((52, 14, 15),),
}


def retouch_cream(head, facing):
    retouch_cream_spans(head, CREAM_RETOUCH.get(facing, ()))


def accent_nostrils(image, spans):
    for y, start, end in spans:
        for x in range(start, end + 1):
            red, green, blue, alpha = image.getpixel((x, y))
            image.putpixel((x, y), (max(0, red - 13), max(0, green - 13),
                                    max(0, blue - 13), alpha))


def retouch_cream_spans(image, spans):
    """Continue the neighboring cream shades across each traced mark."""
    for y, start, end in spans:
        left = image.getpixel((start - 1, y))
        right = image.getpixel((end + 1, y))
        for x in range(start, end + 1):
            weight = (x - start + 1) / (end - start + 2)
            shade = tuple(round(a + (b - a) * weight) for a, b in zip(left[:3], right[:3]))
            image.putpixel((x, y), (*shade, *image.getpixel((x, y))[3:]))
