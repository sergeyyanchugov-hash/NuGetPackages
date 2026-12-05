const cacheName = "nuget-packages-web-v1";
const scope = new URL(self.registration.scope);
const core = [
  "index.html",
  "flutter_bootstrap.js",
  "main.dart.js",
  "canvaskit/canvaskit.js",
  "canvaskit/canvaskit.wasm",
  "assets/AssetManifest.bin.json",
  "assets/FontManifest.json",
  "assets/fonts/MaterialIcons-Regular.otf",
];

self.addEventListener("install", (event) => {
  event.waitUntil((async () => {
    const cache = await caches.open(cacheName);
    await cache.addAll(core.map((file) => new URL(file, scope).href));
    await self.skipWaiting();
  })());
});

self.addEventListener("activate", (event) => {
  event.waitUntil((async () => {
    for (const key of await caches.keys()) {
      if (key.startsWith("nuget-packages-web-") && key !== cacheName) {
        await caches.delete(key);
      }
    }
    await self.clients.claim();
  })());
});

self.addEventListener("fetch", (event) => {
  const request = event.request;
  if (request.method !== "GET" || !request.url.startsWith(scope.href)) return;

  const path = new URL(request.url).pathname.slice(scope.pathname.length);
  const navigates = request.mode === "navigate";
  if (!navigates && !core.includes(path) && !path.startsWith("assets/")) return;

  const key = new URL(navigates ? "index.html" : path, scope).href;
  event.respondWith((async () => {
    const cache = await caches.open(cacheName);
    try {
      const response = await fetch(request);
      if (response.ok) await cache.put(key, response.clone());
      return response;
    } catch (error) {
      const cached = await cache.match(key);
      if (cached) return cached;
      throw error;
    }
  })());
});
