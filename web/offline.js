// A reload can bypass a fresh HTTP cache entry. If the network fails, try
// only the browser's copy of this exact static URL, including its version.
// No precache, cloud data or interception of release checks.
/* startup delivery */
self.addEventListener('activate', event => event.waitUntil(self.clients.claim()));
self.addEventListener('fetch', event => {
  const request = event.request;
  if (request.method !== 'GET' || !request.url.startsWith(self.registration.scope) ||
      request.headers.has('Range') || request.headers.has('Authorization')) return;
  const relative = request.url.slice(self.registration.scope.length);
  if (typeof startupAssets !== 'undefined' && Object.hasOwn(startupAssets, relative) &&
      self.AbortSignal?.timeout && self.DecompressionStream && self.crypto?.subtle &&
      'integrity' in request && !request.integrity) {
    event.respondWith(deliverStartup(request, startupAssets[relative]));
    return;
  }
  const path = relative.split('?')[0];
  const entry = path === '' || path === 'index.html';
  const runtime = /^(main\.dart|flutter_bootstrap|drift_worker|vocab_seed|sfx_bundle)\.js$/;
  const recovery = path === 'seed_writer.mjs' || path === 'seed_parts.mjs';
  if (!entry && !runtime.test(path) && !recovery && path !== 'sqlite3.wasm' &&
      !/^(assets|canvaskit|icons|fonts)\//.test(path)) return;
  event.respondWith(fetch(request).catch(() =>
    fetch(request.url, {mode: 'same-origin', cache: 'only-if-cached'})
  ));
});
