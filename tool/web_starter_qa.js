// Injected by Playwright only. An explicit synthetic guest on a disposable
// origin is the sole supported identity. Never infer one from missing data.
const qaOrigin = () => location.origin === 'http://127.0.0.1:' + location.port &&
  location.href === location.origin + '/' && window === top;

async function emptyOrigin() {
  return !localStorage.length && await emptyDatabaseStorage();
}

async function emptyDatabaseStorage() {
  if (sessionStorage.length || (await indexedDB.databases()).length) {
    return false;
  }
  const root = await navigator.storage.getDirectory();
  return (await root.keys().next()).done === true;
}

// Capture origin state before preference writes or Drift initialization. This
// read-only check cannot attest to a future guest choice or reserve a writer.
function guestStatus(code) {
  try {
    performance.mark('lexicon-guest-status-' + code);
  } catch (_) {
    // Diagnostics are best effort.
  }
}

function refusePreview(code) {
  guestStatus(code);
  return false;
}

let previewWriter;
window.probeStarterQA = async () => {
  previewWriter = undefined;
  try {
    if (!qaOrigin() ||
        typeof window.Worker !== 'function' ||
        typeof window.SharedWorker !== 'function' ||
        typeof window.DecompressionStream !== 'function' ||
        typeof window.AbortSignal?.timeout !== 'function' ||
        typeof window.crypto?.subtle?.digest !== 'function' ||
        typeof window.caches?.open !== 'function') return false;
    const writer = window.lexiconStartup.url('seed_writer.mjs');
    if (!writer.startsWith('seed_writer.mjs?v=')) return false;
    const {withSeedWriter} = await import(new URL(writer, document.baseURI));
    const result = await withSeedWriter(async () =>
      await emptyOrigin() && (await caches.keys()).length === 0);
    if (result.status !== 'finished' || result.result !== true) return false;
    previewWriter = withSeedWriter;
    return true;
  } catch (_) {
    return false;
  }
};

// Read-only, once per clean preflight. hasProfile describes the origin
// before onboarding. The new hero must still match Flutter's cached save.
window.previewGuestStarterQA = async (profile, stage, deadline) => {
  const withSeedWriter = previewWriter;
  previewWriter = undefined;
  if (!withSeedWriter) return refusePreview('preflight-token-missing');
  if (!qaOrigin()) return refusePreview('origin-mismatch');
  const expired = () => !Number.isFinite(deadline) || Date.now() >= deadline;
  guestStatus('selector-entered');
  if (expired()) return refusePreview('selector-deadline-at-entry');
  try {
    const boot = window.lexiconStartup;
    const result = await withSeedWriter(async () => {
      guestStatus('selector-lock-entered');
      // All checks describe the same origin under the same writer lock.
      // Start the independent storage queries together on the consent path.
      const [databases, root, cacheKeys] = await Promise.all([
        indexedDB.databases(), navigator.storage.getDirectory(), caches.keys()
      ]);
      guestStatus('selector-storage-queries-ready');
      const emptyRoot = (await root.keys().next()).done === true;
      guestStatus('selector-storage-ready');
      if (expired()) return refusePreview('selector-deadline');
      if (sessionStorage.length || databases.length || !emptyRoot) {
        return refusePreview('database-storage-present');
      }
      if (cacheKeys.length) return refusePreview('cache-storage-present');
      const saved = JSON.parse(localStorage.getItem('flutter.player_profile_v1'));
      if (typeof saved !== 'string' || saved !== profile) return refusePreview('stored-profile-mismatch');
      const hero = JSON.parse(saved);
      if (hero.level !== 1 || hero.totalXp !== 0 ||
          JSON.stringify(hero.stageRecords) !== '{}') return refusePreview('stored-profile-shape');
      const manifest = boot.starterFor({
        newGuest: true, hasProfile: false, hasDatabase: false,
        isReview: stage.isReview, level: stage.level, stageId: stage.stageId
      });
      if (manifest?.level !== 'A1' || manifest.stageId !== 'wildpaw_isle_1' ||
          manifest.wordCount !== 16) return refusePreview('manifest-refused');
      if (expired()) return refusePreview('selector-deadline');
      guestStatus('manifest-accepted');
      return true;
    });
    if (result.status !== 'finished') return refusePreview('writer-unavailable');
    return result.result === true;
  } catch (_) {
    return refusePreview('selector-exception');
  }
};

window.openStarterQA = async (context, initialize) => {
  if (!qaOrigin()) return false;
  const boot = window.lexiconStartup;
  const manifest = boot.starterFor(context);
  if (!manifest || manifest.stageId !== 'wildpaw_isle_1' || manifest.level !== 'A1' ||
      manifest.wordCount !== 16 || !/^starter\/[a-f0-9]{64}\.js$/.test(manifest.path)) return false;

  const {withSeedWriter} = await import(new URL(boot.url('seed_writer.mjs'), document.baseURI));
  const result = await withSeedWriter(async () => {
    // Missing, throwing or denied storage APIs must stop before Drift opens.
    if (!await emptyOrigin() || (await caches.keys()).length) return false;
    const response = await fetch(manifest.path, {
      mode: 'same-origin', redirect: 'error', cache: 'no-store',
      integrity: manifest.scriptIntegrity, signal: AbortSignal.timeout(15000)
    });
    if (response.status !== 200) throw new Error('Starter HTTP ' + response.status);
    // Parse the staged wrapper as data. Never execute it or share seed globals.
    const match = /^window\.__lexiconStarterB64="([A-Za-z0-9+/]+=*)";\n$/.exec(await response.text());
    if (!match) throw new Error('Invalid starter wrapper');
    const compressed = Uint8Array.from(atob(match[1]), c => c.charCodeAt(0));
    const stream = new Blob([compressed]).stream().pipeThrough(new DecompressionStream('gzip'));
    const bytes = new Uint8Array(await new Response(stream).arrayBuffer());
    const hex = data => Array.from(data, b => b.toString(16).padStart(2, '0')).join('');
    if (hex(new Uint8Array(await crypto.subtle.digest('SHA-256', bytes))) !== manifest.sqliteSha256) {
      throw new Error('Starter SQLite digest mismatch');
    }
    const id = hex(Uint8Array.from(atob(manifest.fullIntegrity.slice(7)), c => c.charCodeAt(0)));
    await caches.open('lexicon-starter-qa');
    if (!await emptyOrigin()) return false;
    localStorage.setItem('lexicon.starter.qa', id);
    return await initialize(bytes, id);
  });
  return result.status === 'finished' && result.result === true;
};
