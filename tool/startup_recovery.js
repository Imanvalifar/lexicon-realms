// Inlined only in the opt-in staged worker, with its release's exact URLs.
// Browser fetch integrity buffers the whole response before resolving, so
// it can't distinguish a stalled body from a slow one. Read into a bounded
// buffer and verify before handing any executable bytes to the page.
const startupIdleMs = 15000;
const startupLimitMs = 180000;

async function verifyStartup(raw, asset) {
  if (raw.byteLength !== asset.size) throw new Error('Incorrect startup size');
  const hash = new Uint8Array(await crypto.subtle.digest('SHA-256', raw));
  if ('sha256-' + btoa(String.fromCharCode(...hash)) !== asset.integrity) {
    throw new Error('Incorrect startup asset');
  }
}

async function directStartup(request, asset) {
  const controller = new AbortController();
  const cancel = () => controller.abort();
  if (request.signal.aborted) throw new Error('Startup cancelled');
  request.signal.addEventListener('abort', cancel, {once: true});
  const limit = setTimeout(cancel, startupLimitMs);
  let idle = setTimeout(cancel, startupIdleMs);
  try {
    const response = await fetch(request, {
      mode: 'same-origin', redirect: 'error', signal: controller.signal
    });
    if (response.status !== 200 || !response.body) throw new Error('Startup unavailable');
    const reader = response.body.getReader();
    const raw = new Uint8Array(asset.size);
    let offset = 0;
    while (true) {
      const {done, value} = await reader.read();
      if (done) break;
      if (!value.byteLength) continue;
      raw.set(value, offset);
      offset += value.byteLength;
      clearTimeout(idle);
      idle = setTimeout(cancel, startupIdleMs);
    }
    if (offset !== raw.length) throw new Error('Incomplete startup body');
    await verifyStartup(raw, asset);
    const headers = new Headers(response.headers);
    // The Fetch stream is already decoded.
    for (const name of ['Content-Encoding', 'Content-Length', 'Transfer-Encoding']) {
      headers.delete(name);
    }
    return new Response(raw, {headers});
  } catch (error) {
    cancel();
    throw error;
  } finally {
    clearTimeout(idle);
    clearTimeout(limit);
    request.signal.removeEventListener('abort', cancel);
  }
}

async function pieceHash(bytes) {
  const hash = await crypto.subtle.digest('SHA-256', bytes);
  return Array.from(new Uint8Array(hash), n => n.toString(16).padStart(2, '0')).join('');
}

async function readPiece(cache, key, deadline) {
  const path = new URL('startup-parts/' + key + '.bin', self.registration.scope);
  const hit = await cache?.match(path).catch(() => undefined);
  if (hit) {
    const bytes = await hit.arrayBuffer().catch(() => null);
    if (bytes && await pieceHash(bytes) === key) return bytes;
  }
  const remaining = Math.min(25000, deadline - Date.now());
  if (remaining <= 0) throw new Error('Startup recovery expired');
  const response = await fetch(path, {
    cache: 'no-store', mode: 'same-origin', redirect: 'error',
    signal: AbortSignal.timeout(remaining)
  });
  if (response.status !== 200) throw new Error('Startup piece unavailable');
  const bytes = await response.arrayBuffer();
  if (await pieceHash(bytes) !== key) throw new Error('Incorrect startup piece');
  // Cache writes are optional. A valid fetch also repairs a corrupt entry.
  await cache?.put(path, new Response(bytes)).catch(() => {});
  return bytes;
}

async function recoverStartup(asset, type, signal) {
  const deadline = Date.now() + 110000;
  let cache;
  try { cache = await caches.open('lexicon-startup-parts-v1'); } catch (_) {}
  const gzip = new Uint8Array(asset.compressed);
  let offset = 0;
  for (const key of asset.pieces) {
    if (signal.aborted) return Response.error();
    const bytes = await readPiece(cache, key, deadline);
    gzip.set(new Uint8Array(bytes), offset);
    offset += bytes.byteLength;
  }
  if (offset !== gzip.length || await pieceHash(gzip) !== asset.gzipHash) {
    throw new Error('Incorrect startup archive');
  }
  const stream = new Response(gzip).body.pipeThrough(new DecompressionStream('gzip'));
  const raw = await new Response(stream).arrayBuffer();
  await verifyStartup(raw, asset);
  return new Response(raw, {headers: {'Content-Type': type, 'X-Content-Type-Options': 'nosniff'}});
}

async function cachedStartup(request, asset) {
  try {
    const local = await fetch(request.url, {
      mode: 'same-origin', redirect: 'error', integrity: asset.integrity, cache: 'only-if-cached'
    });
    if (local.status === 200) return local;
  } catch (_) {}
  return null;
}

async function deliverStartup(request, asset) {
  if (asset.cacheFirst) {
    // Only exact content-addressed font URLs use this path. A stale or
    // corrupt HTTP entry must never be reused by the repair request.
    if (request.cache === 'no-store') return directStartup(request, asset);
    const local = await cachedStartup(request, asset);
    if (local) return local;
    if (request.cache === 'only-if-cached') return Response.error();
    return directStartup(new Request(request, {cache: 'reload'}), asset);
  }
  try {
    return await directStartup(request, asset);
  } catch (_) {
    if (request.signal.aborted) return Response.error();
    // A reload can bypass a usable HTTP cache entry. Never retry on the wire.
    const local = await cachedStartup(request, asset);
    if (local) return local;
  }
  if (request.signal.aborted) return Response.error();
  const type = request.url.endsWith('.wasm') ? 'application/wasm' : 'text/javascript';
  return recoverStartup(asset, type, request.signal);
}
