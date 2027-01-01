/**
 * sw.js — ExamReady Offline-First Service Worker
 * Pre-caches every local HTML, CSS, JS ES module, seed dataset, manifest, and icon.
 * Zero network requests required after initial install.
 */
const CACHE_NAME = "examready-cache-v2";

const PRECACHE_ASSETS = [
  "./",
  "./index.html",
  "./manifest.json",
  "./icons/icon-192.png",
  "./icons/icon-512.png",
  "./css/tokens.css",
  "./css/base.css",
  "./css/components.css",
  "./js/config.js",
  "./js/strings.js",
  "./js/icons.js",
  "./js/storage.js",
  "./js/srs.js",
  "./js/quiz-engine.js",
  "./js/analytics.js",
  "./js/importexport.js",
  "./js/state.js",
  "./js/app.js",
  "./js/ui/utils.js",
  "./js/ui/course-tree.js",
  "./js/ui/dashboard.js",
  "./js/ui/quiz-view.js",
  "./js/ui/progress-view.js",
  "./js/ui/profile-editor.js",
  "./data/seed-data.js"
];

self.addEventListener("install", (event) => {
  event.waitUntil(
    caches.open(CACHE_NAME).then((cache) => cache.addAll(PRECACHE_ASSETS))
  );
});

self.addEventListener("activate", (event) => {
  event.waitUntil(
    caches
      .keys()
      .then((keys) =>
        Promise.all(
          keys.filter((k) => k !== CACHE_NAME).map((k) => caches.delete(k))
        )
      )
      .then(() => self.clients.claim())
  );
});

self.addEventListener("message", (event) => {
  if (event.data && event.data.type === "SKIP_WAITING") {
    self.skipWaiting();
  }
});

self.addEventListener("fetch", (event) => {
  if (event.request.method !== "GET") return;
  const reqUrl = new URL(event.request.url);
  if (reqUrl.origin !== self.location.origin) return;

  event.respondWith(
    caches.match(event.request).then((cached) => {
      if (cached) return cached;
      return fetch(event.request)
        .then((res) => {
          if (res && res.status === 200 && res.type === "basic") {
            const copy = res.clone();
            caches.open(CACHE_NAME).then((cache) => cache.put(event.request, copy));
          }
          return res;
        })
        .catch(() => {
          if (event.request.mode === "navigate") {
            return caches.match("./index.html");
          }
          return new Response("Offline", { status: 503, statusText: "Offline" });
        });
    })
  );
});
