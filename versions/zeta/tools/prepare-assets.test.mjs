import assert from 'node:assert/strict';
import { mkdtemp, readFile, readdir, rm, symlink, writeFile, mkdir } from 'node:fs/promises';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { test } from 'node:test';
import { prepareAssets, verifySnapshot } from './prepare-assets.mjs';

const CHARLIE = 'art/exports/coordinated-charlie-v1/';
const TERRAIN = 'art/exports/reference-terrain-v1/';
const FOOD = 'art/exports/fixture-food-v1/';
const CATALOGUE = 'data/design/food-catalogue.json';

// A minimal IHDR fixture is sufficient here: the importer checks dimensions,
// not PNG pixel decoding. Real source PNGs remain byte-for-byte untouched.
function pngHeader(width, height) {
  const result = Buffer.alloc(33);
  Buffer.from([137, 80, 78, 71, 13, 10, 26, 10]).copy(result);
  result.writeUInt32BE(13, 8);
  result.write('IHDR', 12);
  result.writeUInt32BE(width, 16);
  result.writeUInt32BE(height, 20);
  return result;
}

async function fixture(t) {
  const root = await mkdtemp(join(tmpdir(), 'sinaps-reuse-'));
  t.after(() => rm(root, { recursive: true, force: true }));
  const sourceRoot = join(root, 'epsilon');
  const outputRoot = join(root, 'public/assets');
  const write = async (path, content) => {
    const destination = join(sourceRoot, path);
    await mkdir(join(destination, '..'), { recursive: true });
    await writeFile(destination, Buffer.isBuffer(content) ? content : JSON.stringify(content));
  };
  const foods = Array.from({ length: 8 }, (_, i) => ({
    id: `food_${i}`, name_fr: `Aliment ${i}`, effect_id: 'standard_growth', asset_status: 'static_export_art_review_pending', animation_status: 'brief_only_not_delivered', static_export: { manifest: `${FOOD}food-atlas.json`, frame: `food_${i}` },
  }));
  const catalogue = {
    schema_version: 1, status: 'review_loaded_not_gameplay_integrated', target_unique_foods_per_produced_biome: 8,
    effects: { standard_growth: { score_delta: 1, length_delta: 1 } },
    biomes: [{ id: 'fixture', name_fr: 'Biome de contrôle', foods }],
  };
  const atlas = {
    schema_version: 1, biome_id: 'fixture', cell_size: 48, status: 'static_export_art_review_pending', runtime_ready: false, image: 'food-atlas.png',
    frames: Object.fromEntries(foods.map((food, i) => [food.id, { effect_id: 'standard_growth', animation: 'static_only', anchor: [24, 24], rect: [(i % 4) * 48, Math.floor(i / 4) * 48, 48, 48] }])),
  };
  const charlie = {
    schema_version: 1, status: 'fitted_master_extraction_art_review_pending', runtime_ready: false,
    canvas_size: [95, 46], master_size: [421, 46], head_master: 'head-master.png', master_image: 'master.png',
    body_socket: [4, 33], head_anchor: [69, 19], mouth_socket: [88, 19], neck_socket: [53, 28], collar_socket: [53, 28], cloth_pivot: [39, 27],
    layers: { head_neck: { image: 'head-neck.png' }, collar_front: { image: 'collar-front.png' }, cloth_ends: { image: 'cloth-ends.png' } },
    body_tail: { body_image: 'body-ribbon.png', body_size: [220, 27], tail_image: 'tail.png', tail_size: [122, 27] },
  };
  const terrain = {
    schema_version: 1, status: 'static_art_review_pending', runtime_ready: false, cell_size: 48,
    frames: Object.fromEntries(['floor_0', 'floor_1', 'floor_2', 'floor_3', 'foliage', 'lantern', 'rock_flowers', 'wall'].map((id) => [id, { image: `${id}.png`, size: [48, 48], anchor: [24, 24] }])),
  };
  await write(CATALOGUE, catalogue);
  await write(`${FOOD}food-atlas.json`, atlas);
  await write(`${FOOD}food-atlas.png`, pngHeader(192, 96));
  await write(`${CHARLIE}manifest.json`, charlie);
  for (const image of ['head-neck.png', 'collar-front.png', 'cloth-ends.png', 'head-master.png', 'head-recomposed.png']) await write(`${CHARLIE}${image}`, pngHeader(95, 46));
  await write(`${CHARLIE}master.png`, pngHeader(421, 46));
  await write(`${CHARLIE}body-ribbon.png`, pngHeader(220, 27));
  await write(`${CHARLIE}tail.png`, pngHeader(122, 27));
  await write(`${TERRAIN}terrain.json`, terrain);
  for (const frame of Object.values(terrain.frames)) await write(`${TERRAIN}${frame.image}`, pngHeader(...frame.size));
  return { root, sourceRoot, outputRoot, write, catalogue, atlas, charlie, terrain };
}

test('snapshot preserves source bytes and statuses, is deterministic, and leaves unrelated files alone', async (t) => {
  const f = await fixture(t);
  const before = await readFile(join(f.sourceRoot, `${CHARLIE}head-neck.png`));
  const manifest = await prepareAssets(f);
  assert.equal(manifest.files.length, 21);
  assert.equal(manifest.textures.length, 17);
  assert.equal(manifest.foodBiomes[0].frames.length, 8);
  assert.equal(manifest.runtimeReady, false);
  assert.equal(manifest.charlie.textureKeys.head_neck, 'charlie:head_neck');
  assert.equal(manifest.charlie.status, f.charlie.status);
  assert.equal(manifest.foodBiomes[0].frames[0].status, 'static_export_art_review_pending');
  assert.equal(manifest.textures.find((item) => item.key === 'charlie:head_neck').width, 95);
  assert.ok(manifest.textures.every((item) => !item.url.startsWith('/')));
  assert.deepEqual(await readFile(join(f.outputRoot, `${CHARLIE}head-neck.png`)), before);
  assert.deepEqual(await readFile(join(f.sourceRoot, `${CHARLIE}head-neck.png`)), before);
  await writeFile(join(f.outputRoot, 'unrelated.txt'), 'keep');
  const firstManifest = await readFile(join(f.outputRoot, 'reuse-manifest.json'));
  assert.deepEqual(await prepareAssets({ ...f, check: true }), manifest);
  assert.deepEqual(await prepareAssets(f), manifest);
  assert.deepEqual(await readFile(join(f.outputRoot, 'reuse-manifest.json')), firstManifest);
  assert.equal(await readFile(join(f.outputRoot, 'unrelated.txt'), 'utf8'), 'keep');
});

test('--check fails on a missing snapshot without writing anything', async (t) => {
  const f = await fixture(t);
  await assert.rejects(prepareAssets({ ...f, check: true }), /snapshot is missing/);
  await assert.rejects(readdir(f.outputRoot), { code: 'ENOENT' });
});

test('--check detects changed source content and modified output', async (t) => {
  const f = await fixture(t);
  await prepareAssets(f);
  await writeFile(join(f.outputRoot, `${CHARLIE}head-neck.png`), Buffer.from('modified'));
  await assert.rejects(prepareAssets({ ...f, check: true }), /stale or modified/);
  await prepareAssets(f);
  const png = pngHeader(95, 46);
  png[32] = 5;
  await f.write(`${CHARLIE}head-neck.png`, png);
  await assert.rejects(prepareAssets({ ...f, check: true }), /stale or modified/);
});

test('rejects resource path traversal before creating the output', async (t) => {
  const f = await fixture(t);
  f.catalogue.biomes[0].foods[0].static_export.manifest = '../outside.json';
  await f.write(CATALOGUE, f.catalogue);
  await assert.rejects(prepareAssets(f), /unsafe resource path/);
  await assert.rejects(readdir(f.outputRoot), { code: 'ENOENT' });
});

test('rejects source symlinks that escape Epsilon', async (t) => {
  const f = await fixture(t);
  await writeFile(join(f.root, 'outside.png'), pngHeader(192, 96));
  await rm(join(f.sourceRoot, `${FOOD}food-atlas.png`));
  await symlink(join(f.root, 'outside.png'), join(f.sourceRoot, `${FOOD}food-atlas.png`));
  await assert.rejects(prepareAssets(f), /path escapes its root/);
});

test('rejects output symlinks that redirect writes', async (t) => {
  const f = await fixture(t);
  const outside = join(f.root, 'other-task');
  await mkdir(outside);
  await mkdir(f.outputRoot, { recursive: true });
  await symlink(outside, join(f.outputRoot, 'art'));
  await assert.rejects(prepareAssets(f), /output symlinks are not supported/);
  assert.deepEqual(await readdir(outside), []);
});

test('rejects food frames outside their atlas and overlapping frames', async (t) => {
  const f = await fixture(t);
  f.atlas.frames.food_0.rect = [190, 0, 48, 48];
  await f.write(`${FOOD}food-atlas.json`, f.atlas);
  await assert.rejects(prepareAssets(f), /outside atlas bounds/);
  f.atlas.frames.food_0.rect = [...f.atlas.frames.food_1.rect];
  await f.write(`${FOOD}food-atlas.json`, f.atlas);
  await assert.rejects(prepareAssets(f), /overlapping atlas frames/);
});

test('rejects anchor drift, unexpected approval status, and gameplay-effect changes', async (t) => {
  const f = await fixture(t);
  f.atlas.frames.food_0.anchor = [23, 24];
  await f.write(`${FOOD}food-atlas.json`, f.atlas);
  await assert.rejects(prepareAssets(f), /expected \[24,24\]/);
  f.atlas.frames.food_0.anchor = [24, 24];
  await f.write(`${FOOD}food-atlas.json`, f.atlas);
  f.catalogue.biomes[0].foods[0].asset_status = 'approved';
  await f.write(CATALOGUE, f.catalogue);
  await assert.rejects(prepareAssets(f), /unexpected asset status/);
  f.catalogue.biomes[0].foods[0].asset_status = 'static_export_art_review_pending';
  f.catalogue.effects.standard_growth.score_delta = 5;
  await f.write(CATALOGUE, f.catalogue);
  await assert.rejects(prepareAssets(f), /must keep \+1 score\/\+1 length/);
});

test('self-contained verification succeeds after Epsilon is removed and is read-only', async (t) => {
  const f = await fixture(t);
  const expected = await prepareAssets(f);
  const before = await readFile(join(f.outputRoot, 'reuse-manifest.json'));
  await rm(f.sourceRoot, { recursive: true });
  assert.deepEqual(await verifySnapshot({ outputRoot: f.outputRoot }), expected);
  assert.deepEqual(await readFile(join(f.outputRoot, 'reuse-manifest.json')), before);
  await assert.rejects(prepareAssets({ ...f, check: true }), { code: 'ENOENT' });
});

test('self-contained verification detects output corruption and forged hash or dimension metadata', async (t) => {
  const f = await fixture(t);
  const manifest = await prepareAssets(f);
  const imagePath = join(f.outputRoot, `${CHARLIE}head-neck.png`);
  const bytes = await readFile(imagePath);
  const changed = Buffer.from(bytes);
  changed[32] = 6;
  await writeFile(imagePath, changed);
  await assert.rejects(verifySnapshot({ outputRoot: f.outputRoot }), /hash or byte size mismatch/);
  await writeFile(imagePath, bytes);
  manifest.files[0].sha256 = '0'.repeat(64);
  await writeFile(join(f.outputRoot, 'reuse-manifest.json'), JSON.stringify(manifest));
  await assert.rejects(verifySnapshot({ outputRoot: f.outputRoot }), /hash or byte size mismatch/);
  const restored = await prepareAssets(f);
  restored.textures[0].width += 1;
  await writeFile(join(f.outputRoot, 'reuse-manifest.json'), JSON.stringify(restored));
  await assert.rejects(verifySnapshot({ outputRoot: f.outputRoot }), /PNG dimensions mismatch/);
});

test('self-contained verification rejects malicious manifest paths and promoted review/readiness statuses', async (t) => {
  const f = await fixture(t);
  const manifest = await prepareAssets(f);
  const manifestPath = join(f.outputRoot, 'reuse-manifest.json');
  const unsafe = structuredClone(manifest);
  unsafe.files[0].path = '../outside.png';
  await writeFile(manifestPath, JSON.stringify(unsafe));
  await assert.rejects(verifySnapshot({ outputRoot: f.outputRoot }), /unsafe resource path/);
  const promoted = structuredClone(manifest);
  promoted.status = 'approved';
  await writeFile(manifestPath, JSON.stringify(promoted));
  await assert.rejects(verifySnapshot({ outputRoot: f.outputRoot }), /review\/readiness status/);
  promoted.status = manifest.status;
  promoted.runtimeReady = true;
  await writeFile(manifestPath, JSON.stringify(promoted));
  await assert.rejects(verifySnapshot({ outputRoot: f.outputRoot }), /review\/readiness status/);
  promoted.runtimeReady = false;
  promoted.textures[0].status = 'approved';
  await writeFile(manifestPath, JSON.stringify(promoted));
  await assert.rejects(verifySnapshot({ outputRoot: f.outputRoot }), /texture review status/);
});

test('self-contained verification checks copied metadata and rejects missing inventory entries', async (t) => {
  const f = await fixture(t);
  const manifest = await prepareAssets(f);
  f.charlie.runtime_ready = true;
  await writeFile(join(f.outputRoot, `${CHARLIE}manifest.json`), JSON.stringify(f.charlie));
  await assert.rejects(verifySnapshot({ outputRoot: f.outputRoot }), /schema\/review\/readiness status/);
  await prepareAssets(f);
  manifest.files.pop();
  await writeFile(join(f.outputRoot, 'reuse-manifest.json'), JSON.stringify(manifest));
  await assert.rejects(verifySnapshot({ outputRoot: f.outputRoot }), /manifest is inconsistent/);
});
