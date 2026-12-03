import assert from 'node:assert/strict';
import { readFile } from 'node:fs/promises';
import { test } from 'node:test';
import { parseCharlieRegistration, parseReuseManifest } from '../src/assets/contracts.ts';
import { registeredPoint } from '../src/domain/registration.ts';
import { ReviewClock } from '../src/domain/review-clock.ts';

async function readJson(path: string): Promise<unknown> {
  return JSON.parse(await readFile(new URL(path, import.meta.url), 'utf8')) as unknown;
}

test('browser contract accepts the real 9-biome snapshot and fitted master', async () => {
  const manifest = parseReuseManifest(await readJson('../public/assets/reuse-manifest.json'));
  assert.equal(manifest.foodBiomes.length, 9);
  assert.equal(manifest.foodBiomes.flatMap((biome) => biome.frames).length, 72);
  assert.equal(manifest.textures.length, 25);
  const head = parseCharlieRegistration(await readJson(`../public/${manifest.charlie.manifestUrl}`));
  assert.deepEqual(head.canvasSize, [95, 46]);
  assert.deepEqual(head.neckSocket, head.collarSocket);
  for (const angle of [0, Math.PI / 2, Math.PI, -Math.PI / 2, 0.12]) {
    const pivot = { x: head.bodySocket[0], y: head.bodySocket[1] };
    const world = { x: 445, y: 304 };
    const skin = registeredPoint({ x: head.neckSocket[0], y: head.neckSocket[1] }, pivot, world, angle);
    const fabric = registeredPoint({ x: head.collarSocket[0], y: head.collarSocket[1] }, pivot, world, angle);
    assert.deepEqual(skin, fabric);
    assert.deepEqual(registeredPoint(pivot, pivot, world, angle), world);
  }
  assert.deepEqual(registeredPoint({ x: 3, y: 2 }, { x: 1, y: 2 }, { x: 10, y: 20 }, Math.PI / 2), { x: 10, y: 22 });
});

test('browser boundary rejects corrupt metadata and accidental readiness promotion', async () => {
  const raw = await readJson('../public/assets/reuse-manifest.json');
  const malformed = structuredClone(raw) as { runtimeReady: boolean; textures: { url: string }[]; foodBiomes: { frames: { rect: number[] }[] }[] };
  malformed.runtimeReady = true;
  assert.throws(() => parseReuseManifest(malformed), /statut de revue/);
  malformed.runtimeReady = false;
  const texture = malformed.textures[0];
  assert.ok(texture);
  const previousUrl = texture.url;
  texture.url = 'assets/../epsilon/source.png';
  assert.throws(() => parseReuseManifest(malformed), /snapshot local/);
  texture.url = previousUrl;
  const frame = malformed.foodBiomes[0]?.frames[0];
  assert.ok(frame);
  frame.rect = [9999, 0, 48, 48];
  assert.throws(() => parseReuseManifest(malformed), /hors atlas/);
  assert.throws(() => parseCharlieRegistration({}), /statut de revue/);
});

test('review clock freezes while paused and requires explicit resume after suspension', () => {
  const clock = new ReviewClock();
  clock.advance(20);
  assert.equal(clock.elapsed, 0.02);
  clock.suspend();
  clock.advance(60_000);
  clock.advance(16);
  assert.equal(clock.elapsed, 0.02);
  assert.equal(clock.paused, true);
  clock.toggle();
  clock.advance(60_000);
  assert.equal(clock.elapsed, 0.07);
  clock.advance(Number.NaN);
  clock.advance(-1);
  assert.equal(clock.elapsed, 0.07);
});
