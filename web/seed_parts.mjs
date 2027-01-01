// Opt-in delivery only. Never open or mutate a player database here.
async function digest(bytes) {
  const hash = await crypto.subtle.digest('SHA-256', bytes);
  return Array.from(new Uint8Array(hash), n => n.toString(16).padStart(2, '0')).join('');
}

async function verifiedJson(cache, key, signal) {
  if (typeof key !== 'string' || !/^[a-f0-9]{64}$/.test(key)) {
    throw new Error('Invalid seed object key');
  }
  signal?.throwIfAborted();
  const path = new URL('seed-parts/' + key + '.json', import.meta.url).href;
  const cached = await cache.match(path);
  if (cached) {
    const bytes = await cached.arrayBuffer();
    if (await digest(bytes) === key) return JSON.parse(new TextDecoder().decode(bytes));
    await cache.delete(path);
  }
  const response = await fetch(path, {
    mode: 'same-origin', redirect: 'error', cache: 'no-store',
    signal: signal ?? AbortSignal.timeout(45000)
  });
  if (response.status !== 200) throw new Error('Seed HTTP ' + response.status);
  const bytes = await response.arrayBuffer();
  if (await digest(bytes) !== key) throw new Error('Seed object digest mismatch');
  const value = JSON.parse(new TextDecoder().decode(bytes));
  await cache.put(path, new Response(bytes));
  return value;
}

// Pass the manifest from this release's bootstrap. Reinvoke after interruption.
// Cache Storage persists verified pieces but is never trusted without rehashing.
export async function downloadSeed(release, signal) {
  const cache = await caches.open('lexicon-seed-parts-v1');
  const m = await verifiedJson(cache, release.partsManifestSha256, signal);
  if (m.format !== 1 || m.fullIntegrity !== release.fullIntegrity ||
      m.fullSqliteSha256 !== release.fullSqliteSha256 ||
      m.pieceBytes !== 256 * 1024 || !Number.isSafeInteger(m.gzipBytes) ||
      m.gzipBytes <= 0 || !Array.isArray(m.pieces) ||
      m.pieces.length !== Math.ceil(m.gzipBytes / m.pieceBytes)) {
    throw new Error('Seed manifest mismatch');
  }
  const compressed = new Uint8Array(m.gzipBytes);
  let offset = 0;
  for (const key of m.pieces) {
    const encoded = await verifiedJson(cache, key, signal);
    const bytes = Uint8Array.fromBase64
      ? Uint8Array.fromBase64(encoded)
      : Uint8Array.from(atob(encoded), c => c.charCodeAt(0));
    if (bytes.length !== Math.min(m.pieceBytes, m.gzipBytes - offset)) {
      throw new Error('Seed piece length mismatch');
    }
    compressed.set(bytes, offset);
    offset += bytes.length;
  }
  if (await digest(compressed) !== m.gzipSha256) throw new Error('Seed gzip mismatch');
  const stream = new Blob([compressed]).stream().pipeThrough(new DecompressionStream('gzip'));
  const raw = new Uint8Array(await new Response(stream).arrayBuffer());
  signal?.throwIfAborted();
  if (raw.length !== m.sqliteBytes || await digest(raw) !== release.fullSqliteSha256) {
    throw new Error('Seed SQLite mismatch');
  }
  return raw;
}
