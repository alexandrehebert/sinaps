const scope = new URL(self.registration.scope);
const executable = 'game-__FOXTROT_RELEASE__';
const cachePrefix = `sinaps-foxtrot-mobile:${scope.pathname}:`;
const cacheName = cachePrefix + executable;
const offlinePage = `${executable}.html`;
const files = [
    offlinePage,
    `${executable}.js`,
    `${executable}.pck`,
    `${executable}.wasm`,
    `${executable}.png`,
    `${executable}.icon.png`,
    `${executable}.apple-touch-icon.png`,
    `${executable}.audio.worklet.js`,
    `${executable}.audio.position.worklet.js`,
    'manifest.webmanifest',
    'icon-192.png',
    'icon-512.png',
];
const assetUrls = new Set(files.map(file => new URL(file, scope).href));

self.addEventListener('install', event => {
    event.waitUntil((async () => {
        const cache = await caches.open(cacheName);
        await cache.addAll(files);
        await self.skipWaiting();
    })());
});

self.addEventListener('activate', event => {
    event.waitUntil((async () => {
        const keys = await caches.keys();
        await Promise.all(keys.filter(key => key.startsWith(cachePrefix) && key !== cacheName)
            .map(key => caches.delete(key)));
        await self.clients.claim();
    })());
});

self.addEventListener('fetch', event => {
    const { request } = event;
    if (request.method !== 'GET') return;
    const url = new URL(request.url);
    if (url.origin !== scope.origin) return;
    if (request.mode === 'navigate' &&
            (url.pathname === scope.pathname || url.pathname === scope.pathname + 'index.html')) {
        event.respondWith(fetch(request).catch(async () => {
            const cache = await caches.open(cacheName);
            return (await cache.match(offlinePage)) ?? Response.error();
        }));
    } else if (assetUrls.has(url.href)) {
        event.respondWith((async () => {
            const cache = await caches.open(cacheName);
            return (await cache.match(request)) ?? fetch(request);
        })());
    }
});
