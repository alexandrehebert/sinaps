/** Recolor neutral skin in a master atlas; keep eyes, outline, mouth and tongue. */
export const PLAYER_PALETTES = Object.freeze({
  emerald: ['#105540', '#008A63', '#24AD79', '#73D9A6'],
  violet: ['#503568', '#9460AD', '#B766C9', '#D7A4EC'],
  tangerine: ['#803F3B', '#B45649', '#D4685B', '#F5AF78'],
  azure: ['#233F6A', '#285BA0', '#2C6ACE', '#75BAF3'],
});

/** In-place RGBA transform. Use only for snake master/pose sheets, never world art. */
export function recolorPixels(data, palette, { alphaCutoff = 128 } = {}) {
  if (data.length % 4) throw new Error('Expected RGBA pixels');
  if (!Array.isArray(palette) || palette.length !== 4 ||
      palette.some(color => !/^#[0-9a-f]{6}$/i.test(color))) {
    throw new Error('Expected four #RRGGBB skin shades, darkest to lightest');
  }
  const shades = palette.map(hex => [1, 3, 5].map(i => parseInt(hex.slice(i, i + 2), 16)));
  const stops = [64, 128, 176, 220];
  for (let i = 0; i < data.length; i += 4) {
    if (data[i + 3] < alphaCutoff) { data[i + 3] = 0; continue; }
    const r = data[i], g = data[i + 1], b = data[i + 2];
    const low = Math.min(r, g, b), high = Math.max(r, g, b);
    // Ivory eyes and colored details have chroma; blue-black outlines are dark.
    if (high - low > 12 || low < 40 || high > 238) continue;
    const value = (r + g + b) / 3;
    let index = 0;
    while (index < stops.length - 2 && value > stops[index + 1]) index++;
    const t = Math.max(0, Math.min(1,
      (value - stops[index]) / (stops[index + 1] - stops[index])));
    for (let channel = 0; channel < 3; channel++) {
      data[i + channel] = Math.round(shades[index][channel] * (1 - t) + shades[index + 1][channel] * t);
    }
  }
  return data;
}

/** Cache once per player palette during loading; never recolor on every frame. */
export function createRecoloredAtlas(image, palette, options) {
  const canvas = document.createElement('canvas');
  canvas.width = image.naturalWidth || image.width;
  canvas.height = image.naturalHeight || image.height;
  const context = canvas.getContext('2d', { willReadFrequently: true });
  if (!context) throw new Error('Canvas 2D unavailable');
  context.drawImage(image, 0, 0);
  const pixels = context.getImageData(0, 0, canvas.width, canvas.height);
  recolorPixels(pixels.data, palette, options);
  context.putImageData(pixels, 0, 0);
  return canvas;
}
