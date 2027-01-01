// Injected by Playwright only, on a disposable origin. The normal app also
// requires a completed guest flow and a separate explicit first-stage tap.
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
let installOffer;
let originChanged = false;
window.addEventListener('storage', () => { originChanged = true; });
window.probeStarterQA = async () => {
  installOffer = undefined;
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
  installOffer = undefined;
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
      const context = {
        newGuest: true, hasProfile: false, hasDatabase: false,
        isReview: stage.isReview, level: stage.level, stageId: stage.stageId
      };
      const manifest = boot.starterFor(context);
      if (manifest?.level !== 'A1' || manifest.stageId !== 'wildpaw_isle_1' ||
          manifest.wordCount !== 16) return refusePreview('manifest-refused');
      if (expired()) return refusePreview('selector-deadline');
      if (window.lexiconGuestPlayQA === true) {
        installOffer = {withSeedWriter, context, profile, manifest};
      }
      guestStatus('manifest-accepted');
      return true;
    });
    if (result.status !== 'finished') return refusePreview('writer-unavailable');
    return result.result === true;
  } catch (_) {
    return refusePreview('selector-exception');
  }
};

async function verifiedStarter(manifest) {
  if (!/^starter\/[a-f0-9]{64}\.js$/.test(manifest.path) ||
      !/^sha256-[A-Za-z0-9+/]{43}=$/.test(manifest.scriptIntegrity)) {
    throw new Error('Invalid starter transport');
  }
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
  return {bytes, id};
}

// A successful preview is only an offer. Recheck it under a fresh lock after
// the tap, after transport, and synchronously when Drift requests new bytes.
window.installGuestStarterQA = async initialize => {
  const offer = installOffer;
  installOffer = undefined;
  if (!offer || !qaOrigin() || window.lexiconGuestPlayQA !== true) return false;
  const {withSeedWriter, context, profile, manifest} = offer;
  const current = () => {
    try {
      if (window.lexiconGuestPlayQA !== true || originChanged || !qaOrigin() ||
          !navigator.onLine || sessionStorage.length ||
          typeof window.SharedWorker !== 'function' || typeof window.Worker !== 'function' ||
          localStorage.length !== 2) return false;
      const saved = JSON.parse(localStorage.getItem('flutter.player_profile_v1'));
      const settings = JSON.parse(JSON.parse(localStorage.getItem('flutter.app_settings_v1')));
      const release = window.lexiconStartup.starterFor(context);
      return saved === profile && settings?.hasCompletedPlacement === true &&
        settings.hasCompletedOnboarding === true && settings.userCefrLevel === context.level &&
        release?.fullIntegrity === manifest.fullIntegrity && release.path === manifest.path;
    } catch (_) {
      return false;
    }
  };
  const clean = async () => await emptyDatabaseStorage() &&
    (await caches.keys()).length === 0 && current();
  const result = await withSeedWriter(async () => {
    if (!await clean()) return false;
    const {bytes, id} = await verifiedStarter(manifest);
    if (!await clean()) return false;
    // Exercise writable Cache Storage before committing any partial database.
    await caches.open('lexicon-seed-parts-v1');
    if (!await emptyDatabaseStorage() || !current()) return false;
    return await initialize(bytes, id, current);
  });
  return result.status === 'finished' && result.result === true;
};

// Coordinate full opens with a concurrent installation. The caller releases
// the lock after the first SQL read, before attempting any recovery import.
window.openFullGuestQA = async open => {
  const boot = window.lexiconStartup;
  const {withSeedWriter} = await import(new URL(boot.url('seed_writer.mjs'), document.baseURI));
  const result = await withSeedWriter(open);
  return result.status;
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
    const {bytes, id} = await verifiedStarter(manifest);
    await caches.open('lexicon-starter-qa');
    if (!await emptyOrigin()) return false;
    localStorage.setItem('lexicon.starter.qa', id);
    return await initialize(bytes, id);
  });
  return result.status === 'finished' && result.result === true;
};
