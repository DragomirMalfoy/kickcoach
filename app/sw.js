// KickCoach Service Worker – offline-fähig, Updates erst nach Bestätigung in der App
const CACHE = 'kickcoach-v1.7.0';
const CORE = ['./', './index.html', './manifest.webmanifest', './icon-192.png', './icon-512.png'];
const OPT = ['./config.js', './datenschutz.html', './impressum.html',
  './fonts/inter-latin-wght-normal.woff2', './fonts/inter-latin-ext-wght-normal.woff2',
  './fonts/archivo-black-latin-400-normal.woff2', './fonts/archivo-black-latin-ext-400-normal.woff2'];
const fresh = u => new Request(u, { cache: 'reload' });
self.addEventListener('install', e => {
  // kein skipWaiting: die neue Version wartet, bis die App „Aktualisieren“ meldet
  e.waitUntil(caches.open(CACHE).then(c => c.addAll(CORE.map(fresh)).then(() => Promise.all(OPT.map(u => c.add(fresh(u)).catch(() => {}))))));
});
self.addEventListener('activate', e => { e.waitUntil(caches.keys().then(ks => Promise.all(ks.filter(k => k.startsWith('kickcoach-') && k !== CACHE).map(k => caches.delete(k)))).then(() => self.clients.claim())); });
self.addEventListener('message', e => {
  const d = e.data || {};
  if (d.type === 'SKIP_WAITING') self.skipWaiting();
  else if (d.type === 'VERSION' && e.ports && e.ports[0]) e.ports[0].postMessage(CACHE);
});
// Netz zuerst (max. ~3 s), sonst Cache – für Seiten und die Konfiguration
function netFirst(e, key) {
  const fallback = () => caches.match(key).then(hit => hit || caches.match('./index.html'));
  const net = fetch(e.request.url, { cache: 'no-cache', credentials: 'same-origin' }).then(r => {
    if (r && r.ok) { const c = r.clone(); caches.open(CACHE).then(x => x.put(key, c)); }
    return r;
  });
  e.waitUntil(net.catch(() => {}));
  return new Promise(resolve => {
    let done = false;
    const finish = r => { if (!done && r) { done = true; resolve(r); } };
    const timer = setTimeout(() => fallback().then(finish), 3000);
    net.then(r => r.ok ? (clearTimeout(timer), finish(r)) : fallback().then(hit => { clearTimeout(timer); finish(hit || r); }))
      .catch(() => fallback().then(hit => { clearTimeout(timer); finish(hit || Response.error()); }));
  });
}
self.addEventListener('fetch', e => {
  const req = e.request, u = new URL(req.url);
  if (req.method !== 'GET' || u.origin !== self.location.origin) return; // fremde Hosts (z. B. Supabase) nie anfassen
  if (req.mode === 'navigate') { const key = u.pathname.endsWith('/') ? new URL('index.html', u).href : u.origin + u.pathname; e.respondWith(netFirst(e, key)); return; }
  if (u.pathname.endsWith('/config.js')) { e.respondWith(netFirst(e, u.origin + u.pathname)); return; }
  e.respondWith(caches.match(req, { ignoreSearch: true }).then(hit => hit || fetch(req).then(r => {
    if (r.ok && r.type === 'basic') { const c = r.clone(); caches.open(CACHE).then(x => x.put(req, c)); }
    return r;
  })));
});
