const PREFIX = "la-garriga-404-pwa-";
const BUILD = "__PAGES_BUILD__";
const CACHE_NAME = PREFIX + BUILD;
const root = new URL(self.registration.scope);
const files = [
  "./", "./index.html", "./manifest.webmanifest", "./pwa/install.js",
  "./pwa/icons/icon-192.png", "./pwa/icons/icon-512.png", "./premium/",
  "./premium/index.js", "./premium/index.wasm", "./premium/index.pck"
];
const integrity = {}; // injected during export
const SHELL = files.map(file => new Request(new URL(file, root), {
  cache: integrity[file] ? "default" : "reload", integrity: integrity[file] || ""
}));

self.addEventListener("install", event => {
  event.waitUntil((async () => {
    const cache = await caches.open(CACHE_NAME);
    // Keep the previous worker active if the deployment is incomplete.
    try {
      try {
        await cache.addAll(SHELL);
      } catch {
        // A stale HTTP cache is safe to reject: retry once against the network.
        await cache.addAll(SHELL.map(request => new Request(request, {cache: "reload"})));
      }
      for (const path of ["./", "./premium/"]) {
        const html = await (await cache.match(new URL(path, root))).text();
        if (!html.includes('name="lg404-build" content="' + BUILD + '"')) {
          throw new Error("Mixed Pages releases");
        }
      }
      await self.skipWaiting();
    } catch (error) {
      await caches.delete(CACHE_NAME);
      throw error;
    }
  })());
});

self.addEventListener("activate", event => {
  event.waitUntil((async () => {
    const names = await caches.keys();
    for (const name of names) {
      if (name.startsWith(PREFIX) && name !== CACHE_NAME) await caches.delete(name);
    }
    await self.clients.claim();
    // v1's cached installer cannot listen for controllerchange. Refresh only
    // the landing page during migration, never a game or an open save.
    if (names.includes(PREFIX + "v1")) {
      const tabs = await self.clients.matchAll({type: "window"});
      for (const tab of tabs) {
        const path = new URL(tab.url).pathname;
        if (path === root.pathname || path === root.pathname + "index.html") {
          void tab.navigate(tab.url).catch(() => {});
        }
      }
    }
  })());
});

self.addEventListener("fetch", event => {
  const request = event.request;
  const url = new URL(request.url);
  if (request.method !== "GET" || request.headers.has("range") ||
      url.origin !== root.origin || !url.pathname.startsWith(root.pathname)) return;
  const path = url.pathname.slice(root.pathname.length);
  // Never serve installers, release metadata or checksums from a previous build.
  if (path === "version.json" || path === "sw.js" || path.startsWith("downloads/")) {
    event.respondWith(fetch(request, {cache: "no-store"}));
    return;
  }
  if (!path.startsWith("premium/") && !files.includes("./" + path)) return;
  const work = (async () => {
    const cache = await caches.open(CACHE_NAME);
    const key = request.mode === "navigate" && path === "premium/index.html" ? new URL("premium/", root) : request;
    const cached = await cache.match(key, {ignoreSearch: true});
    if (cached) return {response: cached};
    const response = await fetch(request, {cache: "reload"});
    const update = response.status === 200 && response.type === "basic" &&
      request.mode !== "navigate" ? cache.put(request, response.clone()).catch(() => {}) : null;
    return {response, update};
  })();
  event.respondWith(work.then(result => result.response));
  event.waitUntil(work.then(result => result.update).catch(() => {}));
});
