// A reload can bypass a fresh HTTP cache entry. If the network fails, try
// only the browser's copy of this exact static URL, including its version.
// No precache, duplicate stores, cloud data or interception of release checks.
self.addEventListener('activate', event => event.waitUntil(self.clients.claim()));
self.addEventListener('fetch', event => {
  const request = event.request;
  if (request.method !== 'GET' || !request.url.startsWith(self.registration.scope) ||
      request.headers.has('Range') || request.headers.has('Authorization')) return;
  const path = request.url.slice(self.registration.scope.length).split('?')[0];
  const entry = path === '' || path === 'index.html';
  const runtime = /^(main\.dart|flutter_bootstrap|drift_worker|vocab_seed|sfx_bundle)\.js$/;
  if (!entry && !runtime.test(path) && path !== 'sqlite3.wasm' &&
      !/^(assets|canvaskit|icons|fonts)\//.test(path)) return;
  event.respondWith(fetch(request).catch(() =>
    fetch(request.url, {mode: 'same-origin', cache: 'only-if-cached'})
  ));
});
