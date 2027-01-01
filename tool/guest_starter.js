// Inlined into the versioned bootstrap only for a protected candidate.
// Origin, play and diagnostics are build inputs, never page parameters.
(() => {
  const {origin, play, diagnostics} = /* guest policy */ {};
  const allowed = () => origin && location.origin === origin &&
    location.href === origin + '/' && document.baseURI === origin + '/' && window === top;
  if (!allowed()) return;
  const boot = window.lexiconStartup;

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
    if (!diagnostics) return;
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
  cancelGuest = () => {
    originChanged = true;
    previewWriter = undefined;
    installOffer = undefined;
  };
  window.addEventListener('storage', () => { originChanged = true; });
  async function probe() {
    installOffer = undefined;
    previewWriter = undefined;
    try {
      if (originChanged || !allowed() ||
          typeof window.Worker !== 'function' ||
          typeof window.SharedWorker !== 'function' ||
          typeof window.DecompressionStream !== 'function' ||
          typeof window.AbortSignal?.timeout !== 'function' ||
          typeof window.crypto?.subtle?.digest !== 'function' ||
          typeof window.caches?.open !== 'function') return false;
      const writer = boot.url('seed_writer.mjs');
      if (!writer.startsWith('seed_writer.mjs?v=')) return false;
      const {withSeedWriter} = await import(new URL(writer, document.baseURI));
      const result = await withSeedWriter(async () =>
        await emptyOrigin() && (await caches.keys()).length === 0);
      if (originChanged || result.status !== 'finished' || result.result !== true) return false;
      previewWriter = withSeedWriter;
      return true;
    } catch (_) {
      return false;
    }
  }

  // Read-only, once per clean preflight. hasProfile describes the origin
  // before onboarding. The new hero must still match Flutter's cached save.
  async function preview(profileHash, stage, deadline) {
    installOffer = undefined;
    const withSeedWriter = previewWriter;
    previewWriter = undefined;
    if (!withSeedWriter) return refusePreview('preflight-token-missing');
    if (!allowed()) return refusePreview('origin-mismatch');
    const expired = () => !Number.isFinite(deadline) || Date.now() >= deadline;
    guestStatus('selector-entered');
    if (expired()) return refusePreview('selector-deadline-at-entry');
    try {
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
        if (typeof saved !== 'string' ||
            await sha256(new TextEncoder().encode(saved)) !== profileHash) {
          return refusePreview('stored-profile-mismatch');
        }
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
        if (originChanged || !allowed()) return refusePreview('origin-mismatch');
        if (play) installOffer = {withSeedWriter, context, profile: saved, manifest};
        guestStatus('manifest-accepted');
        return true;
      });
      if (result.status !== 'finished') return refusePreview('writer-unavailable');
      return result.result === true;
    } catch (_) {
      return refusePreview('selector-exception');
    }
  }

  const hex = data => Array.from(data, b => b.toString(16).padStart(2, '0')).join('');
  async function sha256(bytes) {
    return hex(new Uint8Array(await crypto.subtle.digest('SHA-256', bytes)));
  }

  async function verifiedStarter(manifest) {
    if (!/^starter\/[a-f0-9]{64}\.js$/.test(manifest.path) ||
        !/^sha256-[A-Za-z0-9+/]{43}=$/.test(manifest.scriptIntegrity)) {
      throw new Error('Invalid starter transport');
    }
    const response = await fetch(new URL(manifest.path, origin + '/'), {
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
    if (await sha256(bytes) !== manifest.sqliteSha256) {
      throw new Error('Starter SQLite digest mismatch');
    }
    const id = hex(Uint8Array.from(atob(manifest.fullIntegrity.slice(7)), c => c.charCodeAt(0)));
    return {bytes, id};
  }

  // A successful preview is only an offer. Recheck it under a fresh lock after
  // the tap, after transport, and synchronously when Drift requests new bytes.
  async function install(initialize) {
    const offer = installOffer;
    installOffer = undefined;
    if (!offer || !allowed()) return false;
    const {withSeedWriter, context, profile, manifest} = offer;
    let reserved = false;
    const current = () => {
      try {
        if (originChanged || !allowed() ||
            !navigator.onLine || sessionStorage.length ||
            typeof window.SharedWorker !== 'function' || typeof window.Worker !== 'function' ||
            localStorage.length !== (reserved ? 3 : 2) ||
            localStorage.getItem(pendingGuest) !== (reserved ? manifest.fullIntegrity : null)) return false;
        const saved = JSON.parse(localStorage.getItem('flutter.player_profile_v1'));
        const settings = JSON.parse(JSON.parse(localStorage.getItem('flutter.app_settings_v1')));
        const release = boot.starterFor(context);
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
      // Set the recovery fence only in Drift's new-file callback. It is not
      // consent or proof of completion. Only validated SQLite can clear it.
      const reserve = () => {
        if (reserved || !current()) return false;
        localStorage.setItem(pendingGuest, manifest.fullIntegrity);
        reserved = true;
        return true;
      };
      return await initialize(bytes, id, current, reserve);
    });
    return result.status === 'finished' && result.result === true;
  }

  Object.defineProperty(boot, 'guest', {
    value: Object.freeze({probe, preview, install, play})
  });
  /* isolated entry */
})();
