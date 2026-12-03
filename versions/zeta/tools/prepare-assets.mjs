import { createHash, randomUUID } from 'node:crypto';
import { mkdir, readFile, realpath, rename, rm, stat, writeFile } from 'node:fs/promises';
import { dirname, isAbsolute, join, relative, resolve, sep } from 'node:path';
import { fileURLToPath, pathToFileURL } from 'node:url';
import { isDeepStrictEqual } from 'node:util';

const VERSION_ROOT = resolve(dirname(fileURLToPath(import.meta.url)), '..');
const FOOD_STATUSES = new Set(['static_export_art_review_pending', 'static_retouch_export_art_review_pending']);
const PNG_SIGNATURE = Buffer.from([137, 80, 78, 71, 13, 10, 26, 10]);
const CHARLIE_MANIFEST = 'art/exports/coordinated-charlie-v1/manifest.json';
const TERRAIN_MANIFEST = 'art/exports/reference-terrain-v1/terrain.json';
const CATALOGUE = 'data/design/food-catalogue.json';

function ensure(condition, message) {
  if (!condition) throw new Error(message);
}

function object(value, label) {
  ensure(value !== null && typeof value === 'object' && !Array.isArray(value), `${label}: expected an object`);
  return value;
}

function resourcePath(value, label) {
  ensure(typeof value === 'string' && value.length > 0, `${label}: missing resource path`);
  ensure(!isAbsolute(value) && !value.includes('\\') && !value.includes(':') && !value.includes('\0'), `${label}: unsafe resource path ${value}`);
  ensure(value.split('/').every((part) => part !== '' && part !== '.' && part !== '..'), `${label}: unsafe resource path ${value}`);
  return value;
}

function identifier(value, label) {
  ensure(typeof value === 'string' && /^[a-z][a-z0-9_]*$/.test(value), `${label}: invalid identifier`);
  return value;
}

function pair(value, label, expected) {
  ensure(Array.isArray(value) && value.length === 2 && value.every(Number.isFinite), `${label}: expected two finite coordinates`);
  if (expected) ensure(value.every((item, i) => item === expected[i]), `${label}: expected [${expected}]`);
  return [...value];
}

function assertWithin(root, candidate, label) {
  const difference = relative(root, candidate);
  ensure(difference !== '..' && !difference.startsWith(`..${sep}`) && !isAbsolute(difference), `${label}: path escapes its root`);
}

async function canonicalDestination(path) {
  let ancestor = path;
  const suffix = [];
  while (true) {
    try {
      return join(await realpath(ancestor), ...suffix);
    } catch (error) {
      if (error.code !== 'ENOENT') throw error;
      const parent = dirname(ancestor);
      ensure(parent !== ancestor, 'Could not resolve output parent');
      suffix.unshift(relative(parent, ancestor));
      ancestor = parent;
    }
  }
}

function pngSize(bytes, label) {
  ensure(bytes.length >= 33 && bytes.subarray(0, 8).equals(PNG_SIGNATURE), `${label}: invalid PNG signature/header`);
  ensure(bytes.readUInt32BE(8) === 13 && bytes.toString('ascii', 12, 16) === 'IHDR', `${label}: PNG must start with IHDR`);
  const width = bytes.readUInt32BE(16);
  const height = bytes.readUInt32BE(20);
  ensure(width > 0 && height > 0 && width <= 16384 && height <= 16384, `${label}: invalid or oversized PNG dimensions`);
  return { width, height };
}

const sha256 = (bytes) => createHash('sha256').update(bytes).digest('hex');
const manifestBytes = (manifest) => Buffer.from(`${JSON.stringify(manifest, null, 2)}\n`);

async function collectSnapshot(sourceRoot) {
  const source = await realpath(resolve(sourceRoot));
  const resources = new Map();
  const textures = new Map();

  async function readResource(path) {
    resourcePath(path, 'source');
    const cached = resources.get(path);
    if (cached) return cached.bytes;
    const actualPath = await realpath(join(source, path));
    assertWithin(source, actualPath, path);
    ensure((await stat(actualPath)).isFile(), `${path}: expected a regular file`);
    const bytes = await readFile(actualPath);
    resources.set(path, { bytes, record: { path, source: `versions/epsilon/${path}`, sha256: sha256(bytes), bytes: bytes.length } });
    return bytes;
  }

  async function readJson(path) {
    try {
      return object(JSON.parse((await readResource(path)).toString('utf8')), path);
    } catch (error) {
      throw new Error(`${path}: ${error.message}`, { cause: error });
    }
  }

  async function addTexture(path, key, kind, sourceStatus, expectedSize) {
    ensure(!textures.has(key), `Duplicate texture key: ${key}`);
    ensure(path.endsWith('.png'), `${path}: expected a PNG resource`);
    const bytes = await readResource(path);
    const dimensions = pngSize(bytes, path);
    if (expectedSize) pair([dimensions.width, dimensions.height], `${path} dimensions`, expectedSize);
    const record = resources.get(path).record;
    const texture = { key, url: `assets/${path}`, kind, source: record.source, sha256: record.sha256, bytes: record.bytes, ...dimensions, status: sourceStatus, runtimeReady: false };
    textures.set(key, texture);
    return texture;
  }

  function relativeImage(manifestPath, image) {
    resourcePath(image, `${manifestPath} image`);
    return `${dirname(manifestPath).split(sep).join('/')}/${image}`;
  }

  const catalogue = await readJson(CATALOGUE);
  ensure(catalogue.schema_version === 1, `${CATALOGUE}: unsupported schema_version`);
  ensure(catalogue.status === 'review_loaded_not_gameplay_integrated', `${CATALOGUE}: unreviewed catalogue status`);
  ensure(catalogue.target_unique_foods_per_produced_biome === 8, `${CATALOGUE}: expected eight foods per produced biome`);
  ensure(catalogue.effects?.standard_growth?.score_delta === 1 && catalogue.effects?.standard_growth?.length_delta === 1, `${CATALOGUE}: ordinary food must keep +1 score/+1 length`);
  ensure(Array.isArray(catalogue.biomes) && catalogue.biomes.length > 0, `${CATALOGUE}: no food biomes`);
  const biomeIds = new Set();
  const allFoodIds = new Set();
  const foodBiomes = [];
  for (const biome of catalogue.biomes) {
    const id = identifier(biome.id, 'biome');
    ensure(!biomeIds.has(id), `Duplicate biome id: ${id}`);
    biomeIds.add(id);
    ensure(typeof biome.name_fr === 'string' && biome.name_fr.length > 0, `${id}: missing French name`);
    ensure(Array.isArray(biome.foods) && biome.foods.length === 8, `${id}: expected eight foods`);
    const atlasPaths = new Set(biome.foods.map((food) => resourcePath(food.static_export?.manifest, `${id} atlas manifest`)));
    ensure(atlasPaths.size === 1, `${id}: pilot snapshot expects one atlas per biome`);
    const atlasPath = [...atlasPaths][0];
    const atlas = await readJson(atlasPath);
    ensure(atlas.schema_version === 1 && atlas.biome_id === id, `${atlasPath}: incompatible atlas schema or biome`);
    ensure(atlas.cell_size === 48, `${atlasPath}: expected 48 px food cells`);
    ensure(atlas.status === 'static_export_art_review_pending' && atlas.runtime_ready === false, `${atlasPath}: unexpected review/readiness status`);
    const atlasFrames = object(atlas.frames, `${atlasPath} frames`);
    ensure(Object.keys(atlasFrames).length === 8, `${atlasPath}: expected eight atlas frames`);
    const textureKey = `food:${id}`;
    const texture = await addTexture(relativeImage(atlasPath, atlas.image), textureKey, 'food-atlas', atlas.status);
    const occupiedFrames = new Set();
    const rects = [];
    const frames = [];
    for (const food of biome.foods) {
      const foodId = identifier(food.id, `${id} food`);
      ensure(!allFoodIds.has(foodId), `Duplicate food id: ${foodId}`);
      allFoodIds.add(foodId);
      ensure(typeof food.name_fr === 'string' && food.name_fr.length > 0, `${foodId}: missing French name`);
      ensure(FOOD_STATUSES.has(food.asset_status), `${foodId}: unexpected asset status ${food.asset_status}`);
      ensure(food.animation_status === 'brief_only_not_delivered', `${foodId}: unexpected animation status`);
      ensure(food.effect_id === 'standard_growth', `${foodId}: unsupported gameplay effect`);
      const frameId = identifier(food.static_export.frame, `${foodId} frame`);
      ensure(!occupiedFrames.has(frameId), `${id}: duplicate atlas frame ${frameId}`);
      occupiedFrames.add(frameId);
      const frame = object(atlasFrames[frameId], `${foodId} atlas frame`);
      ensure(frame.effect_id === 'standard_growth' && frame.animation === 'static_only', `${foodId}: unsupported frame effect or animation`);
      const rect = frame.rect;
      ensure(Array.isArray(rect) && rect.length === 4 && rect.every(Number.isInteger), `${foodId}: invalid atlas rect`);
      const [x, y, width, height] = rect;
      ensure(x >= 0 && y >= 0 && width === 48 && height === 48 && x + width <= texture.width && y + height <= texture.height, `${foodId}: frame outside atlas bounds or not 48 px`);
      ensure(rects.every(([rx, ry, rw, rh]) => x + width <= rx || rx + rw <= x || y + height <= ry || ry + rh <= y), `${foodId}: overlapping atlas frames`);
      rects.push(rect);
      frames.push({ id: foodId, name: food.name_fr, rect: [...rect], anchor: pair(frame.anchor, `${foodId} anchor`, [24, 24]), status: food.asset_status, animationStatus: food.animation_status });
    }
    foodBiomes.push({ id, name: biome.name_fr, textureKey, manifestUrl: `assets/${atlasPath}`, frames });
  }

  const charlieSource = await readJson(CHARLIE_MANIFEST);
  ensure(charlieSource.schema_version === 1 && charlieSource.status === 'fitted_master_extraction_art_review_pending' && charlieSource.runtime_ready === false, `${CHARLIE_MANIFEST}: unexpected schema/review/readiness status`);
  const canvas = pair(charlieSource.canvas_size, 'Charlie canvas');
  const charlieKeys = {};
  for (const [layer, data] of Object.entries(object(charlieSource.layers, 'Charlie layers'))) {
    identifier(layer, 'Charlie layer');
    charlieKeys[layer] = `charlie:${layer}`;
    await addTexture(relativeImage(CHARLIE_MANIFEST, data.image), charlieKeys[layer], 'charlie-layer', charlieSource.status, canvas);
  }
  for (const layer of ['head_neck', 'collar_front', 'cloth_ends']) ensure(charlieKeys[layer], `Charlie layer missing: ${layer}`);
  const bodyTail = object(charlieSource.body_tail, 'Charlie body_tail');
  for (const part of ['body', 'tail']) {
    charlieKeys[part] = `charlie:${part}`;
    await addTexture(relativeImage(CHARLIE_MANIFEST, bodyTail[`${part}_image`]), charlieKeys[part], 'charlie-body', charlieSource.status, pair(bodyTail[`${part}_size`], `Charlie ${part} size`));
  }
  for (const [key, image, expected] of [
    ['head_master', charlieSource.head_master, canvas],
    ['master', charlieSource.master_image, pair(charlieSource.master_size, 'Charlie master size')],
    ['head_recomposed', 'head-recomposed.png', canvas],
  ]) {
    charlieKeys[key] = `charlie:${key}`;
    await addTexture(relativeImage(CHARLIE_MANIFEST, image), charlieKeys[key], 'charlie-reference', charlieSource.status, expected);
  }
  for (const point of ['body_socket', 'head_anchor', 'mouth_socket', 'neck_socket', 'collar_socket', 'cloth_pivot']) {
    const [x, y] = pair(charlieSource[point], `Charlie ${point}`);
    ensure(x >= 0 && y >= 0 && x < canvas[0] && y < canvas[1], `Charlie ${point}: attachment outside shared canvas`);
  }
  pair(charlieSource.collar_socket, 'Charlie collar socket', charlieSource.neck_socket);

  const terrainSource = await readJson(TERRAIN_MANIFEST);
  ensure(terrainSource.schema_version === 1 && terrainSource.status === 'static_art_review_pending' && terrainSource.runtime_ready === false, `${TERRAIN_MANIFEST}: unexpected schema/review/readiness status`);
  ensure(terrainSource.cell_size === 48, `${TERRAIN_MANIFEST}: expected 48 px cells`);
  const terrainKeys = {};
  const terrainFrames = object(terrainSource.frames, 'Terrain frames');
  const terrainIds = ['floor_0', 'floor_1', 'floor_2', 'floor_3', 'foliage', 'lantern', 'rock_flowers', 'wall'];
  ensure(Object.keys(terrainFrames).length === terrainIds.length, 'Terrain snapshot expects the eight reference exports');
  for (const key of terrainIds) {
    const frame = object(terrainFrames[key], `Terrain ${key}`);
    terrainKeys[key] = `terrain:${key}`;
    const size = pair(frame.size, `Terrain ${key} size`);
    const anchor = pair(frame.anchor, `Terrain ${key} anchor`);
    ensure(anchor[0] >= 0 && anchor[1] >= 0 && anchor[0] <= size[0] && anchor[1] <= size[1], `${key}: terrain anchor out of bounds`);
    await addTexture(relativeImage(TERRAIN_MANIFEST, frame.image), terrainKeys[key], 'terrain', terrainSource.status, size);
  }

  const manifest = {
    schemaVersion: 1,
    sourceVersion: 'epsilon',
    status: 'reused_for_technical_review',
    runtimeReady: false,
    policy: 'Byte-preserving snapshot. Reuse does not approve art, deliver missing animation, or validate browser/mobile gameplay.',
    textures: [...textures.values()].sort((a, b) => a.key.localeCompare(b.key, 'en')),
    files: [...resources.values()].map(({ record }) => record).sort((a, b) => a.path.localeCompare(b.path, 'en')),
    foodBiomes,
    charlie: { manifestUrl: `assets/${CHARLIE_MANIFEST}`, sourceManifest: `versions/epsilon/${CHARLIE_MANIFEST}`, status: charlieSource.status, runtimeReady: false, textureKeys: charlieKeys },
    terrain: { manifestUrl: `assets/${TERRAIN_MANIFEST}`, sourceManifest: `versions/epsilon/${TERRAIN_MANIFEST}`, status: terrainSource.status, runtimeReady: false, textureKeys: terrainKeys },
  };
  return { manifest, resources };
}

/**
 * Create a byte-preserving Epsilon snapshot, or compare it against Epsilon.
 * Does not resize, redraw, promote review status, remove unrelated files, or
 * rewrite Epsilon. Returns the same deterministic manifest written to disk.
 */
export async function prepareAssets({ sourceRoot = resolve(VERSION_ROOT, '../epsilon'), outputRoot = resolve(VERSION_ROOT, 'public/assets'), check = false } = {}) {
  const source = await realpath(resolve(sourceRoot));
  const output = await canonicalDestination(resolve(outputRoot));
  ensure(output !== source && !output.startsWith(`${source}${sep}`), 'Output must not be inside the source version');
  const { manifest, resources } = await collectSnapshot(source);

  // Validate the complete source set before performing any output mutations.
  // Reject symlinked output ancestors too, so a local link cannot redirect writes.
  async function safeDestination(path) {
    resourcePath(path, 'output');
    const destination = join(output, path);
    let ancestor = destination;
    while (true) {
      try {
        const actual = await realpath(ancestor);
        const lexical = resolve(ancestor);
        ensure(actual === lexical, `${path}: output symlinks are not supported`);
        break;
      } catch (error) {
        if (error.code !== 'ENOENT') throw error;
        const parent = dirname(ancestor);
        ensure(parent !== ancestor, `${path}: could not resolve output parent`);
        ancestor = parent;
      }
    }
    return destination;
  }

  const outputs = [...resources.entries()].map(([path, item]) => [path, item.bytes]);
  outputs.push(['reuse-manifest.json', manifestBytes(manifest)]);
  const destinations = await Promise.all(outputs.map(async ([path, bytes]) => ({ path, bytes, destination: await safeDestination(path) })));
  for (const { path, bytes, destination } of destinations) {
    let existing;
    try {
      existing = await readFile(destination);
    } catch (error) {
      if (error.code !== 'ENOENT') throw error;
    }
    if (existing?.equals(bytes)) continue;
    ensure(!check, `${path}: snapshot is ${existing ? 'stale or modified' : 'missing'}; run npm run assets:prepare`);
    await mkdir(dirname(destination), { recursive: true });
    const temporary = `${destination}.${randomUUID()}.tmp`;
    try {
      await writeFile(temporary, bytes, { flag: 'wx' });
      await rename(temporary, destination);
    } finally {
      await rm(temporary, { force: true });
    }
  }
  return manifest;
}

/**
 * Verify the self-contained public snapshot without reading Epsilon.
 * Rebuilds its expected metadata from the copied JSON/PNGs, validates the
 * copied asset contracts, and checks the recorded hashes and texture sizes.
 * Read-only: no output files or source-version files are written.
 */
export async function verifySnapshot({ outputRoot = resolve(VERSION_ROOT, 'public/assets') } = {}) {
  const output = await realpath(resolve(outputRoot));
  const manifestPath = await realpath(join(output, 'reuse-manifest.json'));
  assertWithin(output, manifestPath, 'reuse-manifest.json');
  const recorded = object(JSON.parse(await readFile(manifestPath, 'utf8')), 'reuse-manifest.json');
  ensure(recorded.schemaVersion === 1 && recorded.sourceVersion === 'epsilon', 'Snapshot manifest: unsupported schema or source version');
  ensure(recorded.status === 'reused_for_technical_review' && recorded.runtimeReady === false, 'Snapshot manifest: unexpected review/readiness status');
  ensure(Array.isArray(recorded.files) && recorded.files.length > 0, 'Snapshot manifest: missing file records');
  ensure(Array.isArray(recorded.textures) && recorded.textures.length > 0, 'Snapshot manifest: missing texture records');
  const filePaths = new Set();
  for (const entry of recorded.files) {
    const file = object(entry, 'Snapshot file');
    const path = resourcePath(file.path, 'Snapshot file');
    ensure(!filePaths.has(path), `Snapshot manifest: duplicate file ${path}`);
    filePaths.add(path);
    ensure(file.source === `versions/epsilon/${path}`, `${path}: inconsistent source provenance`);
    ensure(typeof file.sha256 === 'string' && /^[a-f0-9]{64}$/.test(file.sha256), `${path}: invalid recorded hash`);
    ensure(Number.isSafeInteger(file.bytes) && file.bytes > 0, `${path}: invalid recorded byte size`);
  }
  // Reading the snapshot as the asset source validates all copied metadata,
  // preserves its exact review statuses, and checks PNGs without Epsilon.
  const { manifest: expected } = await collectSnapshot(output);
  const expectedFiles = new Map(expected.files.map((file) => [file.path, file]));
  for (const file of recorded.files) {
    const actual = expectedFiles.get(file.path);
    ensure(actual, `${file.path}: file is not part of the curated snapshot`);
    ensure(file.sha256 === actual.sha256 && file.bytes === actual.bytes, `${file.path}: snapshot hash or byte size mismatch`);
  }
  const expectedTextures = new Map(expected.textures.map((texture) => [texture.key, texture]));
  for (const entry of recorded.textures) {
    const texture = object(entry, 'Snapshot texture');
    ensure(texture.runtimeReady === false, `${texture.key}: unexpected runtime readiness`);
    const actual = expectedTextures.get(texture.key);
    ensure(actual, `${texture.key}: unknown snapshot texture`);
    ensure(texture.status === actual.status, `${texture.key}: unexpected texture review status`);
    ensure(texture.width === actual.width && texture.height === actual.height, `${texture.key}: recorded PNG dimensions mismatch`);
  }
  ensure(isDeepStrictEqual(recorded, expected), 'Snapshot manifest is inconsistent with its copied files, URLs, hashes, or metadata');
  return recorded;
}

if (process.argv[1] && import.meta.url === pathToFileURL(resolve(process.argv[1])).href) {
  const args = process.argv.slice(2);
  if (args.length > 1 || args.some((argument) => !['--check', '--verify'].includes(argument))) {
    console.error('Usage: node tools/prepare-assets.mjs [--check | --verify]');
    process.exitCode = 1;
  } else {
    try {
      const manifest = args.includes('--verify') ? await verifySnapshot() : await prepareAssets({ check: args.includes('--check') });
      const totalBytes = manifest.files.reduce((sum, file) => sum + file.bytes, 0);
      const action = args.includes('--verify') ? 'Verified self-contained' : args.includes('--check') ? 'Compared with Epsilon' : 'Prepared';
      console.log(`${action} snapshot: ${manifest.files.length} files, ${manifest.textures.length} textures, ${manifest.foodBiomes.length} biomes / ${manifest.foodBiomes.reduce((sum, biome) => sum + biome.frames.length, 0)} food frames, ${totalBytes} bytes. Art review remains pending.`);
    } catch (error) {
      console.error(`Asset preparation failed: ${error.message}`);
      process.exitCode = 1;
    }
  }
}
