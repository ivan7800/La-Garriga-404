const CACHE_NAME = "la-garriga-404-pwa-v1";
const SHELL = [
  "./",
  "./index.html",
  "./manifest.webmanifest",
  "./pwa/install.js",
  "./pwa/icons/icon-192.png",
  "./pwa/icons/icon-512.png",
  "./premium/"
];

self.addEventListener("install", event => {
  event.waitUntil(
    caches.open(CACHE_NAME)
      .then(cache => cache.addAll(SHELL))
      .then(() => self.skipWaiting())
  );
});

self.addEventListener("activate", event => {
  event.waitUntil((async () => {
    for (const name of await caches.keys()) {
      if (name.startsWith("la-garriga-404-pwa-") && name !== CACHE_NAME) {
        await caches.delete(name);
      }
    }
    await self.clients.claim();
  })());
});

self.addEventListener("fetch", event => {
  const request = event.request;
  if (request.method !== "GET") return;

  const url = new URL(request.url);
  const base = new URL(self.registration.scope);
  if (url.origin !== base.origin || !url.pathname.startsWith(base.pathname)) return;

  const work = (async () => {
    const cache = await caches.open(CACHE_NAME);
    const cached = await cache.match(request, {ignoreSearch: true});
    if (cached) return {response: cached, update: Promise.resolve()};

    try {
      const response = await fetch(request);
      const update = response.ok && response.type === "basic"
        ? cache.put(request, response.clone()).catch(() => {})
        : Promise.resolve();
      return {response, update};
    } catch (error) {
      return {
        response: request.mode === "navigate"
          ? (await cache.match("./premium/") || await cache.match("./index.html") || Response.error())
          : Response.error(),
        update: Promise.resolve()
      };
    }
  })();
  event.respondWith(work.then(result => result.response));
  event.waitUntil(work.then(result => result.update).catch(() => {}));
});
