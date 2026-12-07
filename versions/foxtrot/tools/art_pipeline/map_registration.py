"""Place static map paintings using one pixel scale and a translation."""

from math import isfinite

from PIL import Image, ImageChops, ImageDraw


def place_painting(painting, size, scale, offset, *, fill=None):
    """Map source pixels to board pixels as `source * scale + offset`."""
    if not isfinite(scale) or scale <= 0 or not all(map(isfinite, offset)):
        raise ValueError("Map registration requires a positive scale and a finite offset.")
    x, y = offset
    inverse_scale = 1 / scale
    return painting.transform(size, Image.Transform.AFFINE,
                              (inverse_scale, 0, -x * inverse_scale,
                               0, inverse_scale, -y * inverse_scale),
                              Image.Resampling.BICUBIC, fillcolor=fill)


def cover_painting(painting, size):
    scale = max(width / span for width, span in zip(size, painting.size))
    offset = tuple((width - span * scale) / 2 for width, span in zip(size, painting.size))
    return place_painting(painting, size, scale, offset)


def shutter_frames(closed_ground, socket, pixel_pitch=1):
    # The painting supplies the panel. The aperture keeps it under the stone arch
    # as it slides upwards and exposes the unbroken open ground beneath it.
    left, top, right, bottom = socket["crop"]
    panel = closed_ground.crop((left, top, right, bottom))
    mask = Image.new("L", (panel.width // pixel_pitch, panel.height // pixel_pitch))
    ImageDraw.Draw(mask).polygon([((x - left) // pixel_pitch, (y - top) // pixel_pitch)
                                 for x, y in socket["aperture"]], fill=255)
    mask = mask.resize(panel.size, Image.Resampling.NEAREST)
    panel.putalpha(mask)
    lift = bottom - top
    frames = []
    for index in range(12):
        frame = Image.new("RGBA", panel.size)
        frame.paste(panel, (0, -pixel_pitch * round(lift * index / (11 * pixel_pitch))))
        frame.putalpha(ImageChops.multiply(frame.getchannel("A"), mask))
        frames.append(frame)
    return frames
