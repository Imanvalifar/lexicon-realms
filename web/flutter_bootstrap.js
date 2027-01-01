{{flutter_js}}
{{flutter_build_config}}

(() => {
  // The release builder inserts hashes here. Plain flutter run/build still
  // works with the original relative paths.
  const hashes = /* release hashes */ {};
  const url = path => hashes[path] ? path + '?v=' + encodeURIComponent(hashes[path]) : path;
  const starter = /* starter manifest */ null;
  const fullHash = hashes['vocab_seed.js'];
  const boundStarter = starter?.format === 1 && starter.state === 'incomplete' &&
    /^[A-Za-z0-9+/]{43}=$/.test(fullHash) && starter.fullIntegrity === 'sha256-' + fullHash;
  function canPromote() {
    try {
      return boundStarter && typeof navigator.locks?.request === 'function' &&
        typeof window.caches?.open === 'function' &&
        typeof window.crypto?.subtle?.digest === 'function' &&
        typeof window.DecompressionStream === 'function' &&
        typeof window.AbortSignal?.timeout === 'function';
    } catch (error) {
      // Browser storage policy can deny access to the API itself.
      if (error?.name === 'SecurityError') return false;
      throw error;
    }
  }
  const requests = new Map();
  const failed = new Set();

  // Install only on staged, versioned builds. Never wait for registration.
  if (hashes['main.dart.js'] && 'serviceWorker' in navigator) {
    window.addEventListener('flutter-first-frame', () => {
      navigator.serviceWorker.register('offline.js').catch(error =>
        console.warn('Offline reload unavailable', error));
    }, {once: true});
  }

  // Keep the script transport. Some download managers intercept raw gzip
  // and WAV requests. SRI also rejects a stale or truncated HTTP 200.
  function load(path) {
    if (requests.has(path)) return requests.get(path);
    const script = document.createElement('script');
    const src = new URL(url(path), document.baseURI);
    if (failed.has(path)) src.searchParams.set('retry', Date.now());
    script.src = src.href;
    if (hashes[path]) script.integrity = 'sha256-' + hashes[path];
    const request = new Promise((resolve, reject) => {
      script.onload = () => {
        failed.delete(path);
        resolve();
      };
      script.onerror = () => {
        failed.add(path);
        reject(new Error('Failed to load ' + path));
      };
      document.head.append(script);
    }).finally(() => {
      requests.delete(path);
      script.remove();
    });
    requests.set(path, request);
    return request;
  }

  let pendingSeed;
  async function decodeSeed() {
    await load('vocab_seed.js');
    const encoded = window.__lexiconVocabSeedB64;
    delete window.__lexiconVocabSeedB64;
    if (!encoded) throw new Error('Empty vocabulary seed');
    const bytes = Uint8Array.fromBase64
      ? Uint8Array.fromBase64(encoded)
      : Uint8Array.from(atob(encoded), c => c.charCodeAt(0));
    if (!window.DecompressionStream) return bytes;
    const stream = new Blob([bytes]).stream().pipeThrough(new DecompressionStream('gzip'));
    return new Uint8Array(await new Response(stream).arrayBuffer());
  }

  // This recovery fence must outlive the optional installer. It guards a
  // missing storage backend, never substitutes for the actual SQLite marker.
  let cancelGuest;
  const pendingGuest = 'lexicon.pending-guest-seed.v1';
  const maySeed = () => localStorage.getItem(pendingGuest) === null;

  window.lexiconStartup = {
    url,
    database: lexiconBoot.database,
    retry: lexiconBoot.retry,
    // Full opens use the installer's lock through the first SQLite read.
    // Even a rollback build must discover and recover the same database.
    async openFull(open) {
      cancelGuest?.();
      const run = async () => {
        if (!maySeed()) {
          if (typeof window.Worker !== 'function' ||
              typeof window.SharedWorker !== 'function') return false;
          const [databases, root] = await Promise.all([
            indexedDB.databases(), navigator.storage.getDirectory()
          ]);
          // The page may have closed between reserving and creating a file.
          // Only proof that BOTH stores are empty permits a new full seed.
          if (!databases.length && (await root.keys().next()).done === true) {
            localStorage.removeItem(pendingGuest);
          }
        }
        return await open();
      };
      const {withSeedWriter} = await import(new URL(url('seed_writer.mjs'), location.origin + '/'));
      const result = await withSeedWriter(run);
      if (result.status === 'unavailable' && maySeed()) {
        // Unsupported browsers never install a starter. Still inspect SQLite
        // before releasing a pre-existing database to the application.
        return await open() ? 'finished' : 'unavailable';
      }
      if (result.status === 'finished' && !result.result) return 'unavailable';
      return result.status;
    },
    maySeed,
    fullReady() { if (!maySeed()) localStorage.removeItem(pendingGuest); },
    // Selection alone never supplies Drift with installation bytes.
    // Missing or ambiguous profile, placement or storage state fails closed.
    starterFor(context) {
      if (!canPromote() ||
          context?.newGuest !== true || context.hasProfile !== false ||
          context.hasDatabase !== false || context.isReview !== false ||
          context.level !== starter.level || context.stageId !== starter.stageId) {
        return null;
      }
      return {...starter};
    },
    // Explicit resume only. Neither the manifest nor the source bytes come
    // from the caller. Keep the lock until Dart has committed or rolled back.
    async resumeSeed(matches, commit) {
      if (!canPromote() || new URL(document.baseURI).origin !== location.origin) return 'unavailable';
      const scriptId = Array.from(atob(fullHash),
        c => c.charCodeAt(0).toString(16).padStart(2, '0')).join('');
      const {withSeedWriter} = await import(new URL(url('seed_writer.mjs'), document.baseURI));
      const result = await withSeedWriter(async () => {
        if (await matches(scriptId) !== true) return 'unchanged';
        const {downloadSeed} = await import(new URL(url('seed_parts.mjs'), document.baseURI));
        const bytes = await downloadSeed(starter);
        if (await matches(scriptId) !== true) return 'unchanged';
        return await commit(bytes, scriptId) === true ? 'promoted' : 'unchanged';
      });
      return result.status === 'finished' ? result.result : result.status;
    },
    seed() {
      if (!pendingSeed) {
        lexiconBoot.database('seed');
        pendingSeed = decodeSeed().finally(() => { pendingSeed = null; });
      }
      return pendingSeed;
    },
    async sound(name) {
      if (!window.__getLexiconSfxB64) await load('sfx_bundle.js');
      return window.__getLexiconSfxB64(name);
    }
  };

  /* guest capability */

  // Let Flutter select the smaller local Chromium runtime when supported,
  // with the universal local runtime for all other browsers.
  for (const build of _flutter.buildConfig.builds) {
    if (build.mainJsPath) build.mainJsPath = url(build.mainJsPath);
  }
  const config = {
    canvasKitBaseUrl: 'canvaskit/',
    fontFallbackBaseUrl: new URL('fonts/', document.baseURI).href
  };
  _flutter.loader.load({
    config,
    onEntrypointLoaded: async engine => {
      try {
        lexiconBoot.graphics();
        const runner = await engine.initializeEngine(config);
        await runner.runApp();
      } catch (error) {
        lexiconBoot.failed();
        console.error(error);
      }
    }
  }).catch(lexiconBoot.failed);
  window.flutterCanvasKitLoaded?.catch(lexiconBoot.failed);
})();
