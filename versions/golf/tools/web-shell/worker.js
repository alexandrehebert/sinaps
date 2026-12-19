// Generated with the exact files of one release, scoped to this Pages project.
const prefix = 'sinaps:' + self.registration.scope + ':';
const version = prefix + RELEASE_ID;
const assets = new Map(Object.entries(ASSET_INTEGRITY).map(([name, integrity]) =>
  [new URL(name, self.registration.scope).href, integrity]));

self.addEventListener('install', event => {
  // addAll commits atomically. Reuse already downloaded immutable game files.
  // Leave the current worker in control until all tabs using it have closed.
  event.waitUntil((async () => {
    const cache = await caches.open(version);
    const requests = Array.from(assets, ([url, integrity]) => new Request(url, {
      integrity, cache: /\.[0-9a-f]{20}\./.test(url) ? 'force-cache' : 'no-store'
    }));
    try {
      await cache.addAll(requests);
    } catch (error) {
      await caches.delete(version);
      throw error;
    }
  })());
});

self.addEventListener('activate', event => {
  event.waitUntil((async () => {
    for (const key of await caches.keys()) {
      if (key.startsWith(prefix) && key !== version) await caches.delete(key);
    }
    await self.clients.claim();
  })());
});

self.addEventListener('fetch', event => {
  const request = event.request;
  if (request.method !== 'GET' || request.headers.has('range')) return;
  const url = new URL(request.url);
  url.search = '';
  if (url.href === self.registration.scope) url.pathname += 'index.html';
  if (!assets.has(url.href)) return;
  // The loader's timestamped release check must match the cached HTML.
  event.respondWith(caches.match(url.href, {cacheName: version})
    .then(response => response || fetch(request)));
});
