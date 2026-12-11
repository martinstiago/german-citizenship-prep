// Offline support for visited pages. Bump VERSION whenever this file's strategy changes; old caches are deleted
// on activate. Only same-origin GET requests are handled, and anything stateful (answers, the mock test) always
// goes to the network so feedback and results are never stale.
const VERSION = "v1"
const PAGES = `pages-${VERSION}`     // full documents (navigations and Turbo Drive visits)
const FRAMES = `frames-${VERSION}`   // Turbo Frame responses: same URLs, different layout, so cached separately
const ASSETS = `assets-${VERSION}`   // fingerprinted CSS/JS/images and the icons
const CURRENT = [PAGES, FRAMES, ASSETS]

const OFFLINE_PAGE = `<!DOCTYPE html>
<html lang="de"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Offline</title>
<style>body{font-family:system-ui,sans-serif;max-width:32rem;margin:20vh auto;padding:0 1rem;line-height:1.5;color:#1c1917}
a{color:#b91c1c}</style></head>
<body><h1>Keine Verbindung</h1>
<p>Diese Seite wurde noch nicht geladen und ist offline nicht verfügbar. Bereits besuchte Fragen funktionieren auch ohne Internet.</p>
<p><a href="/">Zur Startseite</a></p></body></html>`

self.addEventListener("install", (event) => {
  event.waitUntil(
    caches.open(PAGES).then((cache) => cache.add("/")).catch(() => {}).then(() => self.skipWaiting())
  )
})

self.addEventListener("activate", (event) => {
  event.waitUntil(
    caches.keys()
      .then((names) => Promise.all(names.filter((name) => !CURRENT.includes(name)).map((name) => caches.delete(name))))
      .then(() => self.clients.claim())
  )
})

self.addEventListener("fetch", (event) => {
  const { request } = event
  if (request.method !== "GET") return

  const url = new URL(request.url)
  if (url.origin !== self.location.origin) return

  // Never intercept the PWA files themselves, the health check, answers or the (session based) mock test.
  if (["/service-worker", "/manifest", "/up"].includes(url.pathname)) return
  if (url.pathname.startsWith("/mock_test") || url.searchParams.has("answer")) return

  if (url.pathname.startsWith("/assets/") || url.pathname.startsWith("/icon")) {
    event.respondWith(cacheFirst(request))
  } else if (request.mode === "navigate" || (request.headers.get("accept") || "").includes("text/html")) {
    const frame = request.headers.has("Turbo-Frame")
    event.respondWith(networkFirst(request, frame ? FRAMES : PAGES, !frame))
  }
})

async function networkFirst(request, cacheName, offlineFallback) {
  const cache = await caches.open(cacheName)
  try {
    const response = await fetch(request)
    // Redirected responses can't be replayed for navigations, so only keep plain 200s.
    if (response.ok && response.type === "basic" && !response.redirected) cache.put(request, response.clone())
    return response
  } catch (error) {
    const cached = await cache.match(request)
    if (cached) return cached
    if (offlineFallback) return new Response(OFFLINE_PAGE, { headers: { "Content-Type": "text/html; charset=utf-8" } })
    throw error
  }
}

async function cacheFirst(request) {
  const cache = await caches.open(ASSETS)
  const cached = await cache.match(request)
  if (cached) return cached

  const response = await fetch(request)
  if (response.ok && response.type === "basic") cache.put(request, response.clone())
  return response
}
