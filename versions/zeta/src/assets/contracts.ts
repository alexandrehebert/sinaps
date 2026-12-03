export type Pair = readonly [number, number];
export type Rect = readonly [number, number, number, number];
export interface TextureAsset {
  readonly key: string;
  readonly url: string;
  readonly width: number;
  readonly height: number;
}
export interface FoodFrame {
  readonly id: string;
  readonly name: string;
  readonly rect: Rect;
  readonly anchor: Pair;
  readonly status: string;
}
export interface FoodBiome {
  readonly id: string;
  readonly name: string;
  readonly textureKey: string;
  readonly frames: readonly FoodFrame[];
}
export interface ReuseManifest {
  readonly schemaVersion: 1;
  readonly textures: readonly TextureAsset[];
  readonly foodBiomes: readonly FoodBiome[];
  readonly charlie: { readonly manifestUrl: string; readonly textureKeys: Readonly<Record<string, string>> };
  readonly terrain: { readonly textureKeys: Readonly<Record<string, string>> };
}
export interface CharlieRegistration {
  readonly canvasSize: Pair;
  readonly bodySocket: Pair;
  readonly headAnchor: Pair;
  readonly neckSocket: Pair;
  readonly collarSocket: Pair;
  readonly clothPivot: Pair;
}

function object(value: unknown): Record<string, unknown> {
  if (typeof value !== 'object' || value === null || Array.isArray(value)) throw new Error('Objet JSON attendu.');
  return value as Record<string, unknown>;
}
function text(value: unknown): string {
  if (typeof value !== 'string' || value.length === 0) throw new Error('Chaîne JSON manquante.');
  return value;
}
function array(value: unknown): unknown[] {
  if (!Array.isArray(value)) throw new Error('Tableau JSON attendu.');
  return value;
}
function number(value: unknown): number {
  if (typeof value !== 'number' || !Number.isFinite(value)) throw new Error('Nombre JSON invalide.');
  return value;
}
function pair(value: unknown): Pair {
  const items = array(value);
  if (items.length !== 2) throw new Error('Coordonnée à deux composantes attendue.');
  return [number(items[0]), number(items[1])];
}
function rectangle(value: unknown): Rect {
  const items = array(value);
  if (items.length !== 4) throw new Error('Région d’atlas invalide.');
  return [number(items[0]), number(items[1]), number(items[2]), number(items[3])];
}
function localUrl(value: unknown): string {
  const url = text(value);
  if (!/^assets\/[a-zA-Z0-9_./-]+$/.test(url) || url.split('/').includes('..')) {
    throw new Error('Une ressource doit rester dans le snapshot local assets/.');
  }
  return url;
}
function keys(value: unknown): Readonly<Record<string, string>> {
  return Object.fromEntries(Object.entries(object(value)).map(([key, entry]) => [key, text(entry)]));
}

/** Validate unknown network data before exposing it to the renderer. */
export function parseReuseManifest(value: unknown): ReuseManifest {
  const root = object(value);
  if (root['schemaVersion'] !== 1 || root['runtimeReady'] !== false) {
    throw new Error('Snapshot non reconnu ou statut de revue incorrect.');
  }
  const textures = array(root['textures']).map((value): TextureAsset => {
    const item = object(value);
    const width = number(item['width']);
    const height = number(item['height']);
    if (!Number.isInteger(width) || !Number.isInteger(height) || width <= 0 || height <= 0) throw new Error('Taille de texture invalide.');
    return { key: text(item['key']), url: localUrl(item['url']), width, height };
  });
  const byKey = new Map(textures.map((item) => [item.key, item]));
  if (byKey.size !== textures.length) throw new Error('Clés de textures dupliquées.');
  const foodBiomes = array(root['foodBiomes']).map((value): FoodBiome => {
    const item = object(value);
    const textureKey = text(item['textureKey']);
    const texture = byKey.get(textureKey);
    if (!texture) throw new Error('Texture alimentaire absente.');
    const frames = array(item['frames']).map((value): FoodFrame => {
      const frame = object(value);
      const rect = rectangle(frame['rect']);
      const anchor = pair(frame['anchor']);
      if (rect.some((value) => !Number.isInteger(value)) || rect[0] < 0 || rect[1] < 0 || rect[2] !== 48 || rect[3] !== 48 || rect[0] + 48 > texture.width || rect[1] + 48 > texture.height || anchor[0] !== 24 || anchor[1] !== 24) {
        throw new Error('Région alimentaire hors atlas ou contrat 48 px / ancre 24 non respecté.');
      }
      return { id: text(frame['id']), name: text(frame['name']), rect, anchor, status: text(frame['status']) };
    });
    if (frames.length !== 8 || new Set(frames.map((frame) => frame.id)).size !== 8) throw new Error('Huit aliments distincts attendus.');
    return { id: text(item['id']), name: text(item['name']), textureKey, frames };
  });
  if (foodBiomes.length === 0 || new Set(foodBiomes.map((biome) => biome.id)).size !== foodBiomes.length) throw new Error('Liste de biomes invalide.');
  const charlie = object(root['charlie']);
  const terrain = object(root['terrain']);
  const charlieKeys = keys(charlie['textureKeys']);
  const terrainKeys = keys(terrain['textureKeys']);
  for (const name of ['head_neck', 'collar_front', 'cloth_ends', 'body', 'tail']) {
    if (!byKey.has(charlieKeys[name] ?? '')) throw new Error(`Couche Charlie absente : ${name}`);
  }
  for (const name of ['floor_0', 'floor_1', 'floor_2', 'floor_3', 'foliage', 'lantern', 'rock_flowers', 'wall']) {
    if (!byKey.has(terrainKeys[name] ?? '')) throw new Error(`Terrain absent : ${name}`);
  }
  return {
    schemaVersion: 1, textures, foodBiomes,
    charlie: { manifestUrl: localUrl(charlie['manifestUrl']), textureKeys: charlieKeys },
    terrain: { textureKeys: terrainKeys },
  };
}

export function parseCharlieRegistration(value: unknown): CharlieRegistration {
  const root = object(value);
  if (root['runtime_ready'] !== false) throw new Error('La pose maître doit conserver son statut de revue.');
  const canvasSize = pair(root['canvas_size']);
  if (canvasSize.some((value) => value <= 0)) throw new Error('Canevas Charlie invalide.');
  const result = {
    canvasSize, bodySocket: pair(root['body_socket']), headAnchor: pair(root['head_anchor']),
    neckSocket: pair(root['neck_socket']), collarSocket: pair(root['collar_socket']), clothPivot: pair(root['cloth_pivot']),
  };
  for (const point of [result.bodySocket, result.headAnchor, result.neckSocket, result.collarSocket, result.clothPivot]) {
    if (point[0] < 0 || point[0] > canvasSize[0] || point[1] < 0 || point[1] > canvasSize[1]) throw new Error('Attache Charlie hors canevas.');
  }
  if (result.neckSocket[0] !== result.collarSocket[0] || result.neckSocket[1] !== result.collarSocket[1]) throw new Error('Les attaches peau/col doivent désigner le même point.');
  return result;
}
