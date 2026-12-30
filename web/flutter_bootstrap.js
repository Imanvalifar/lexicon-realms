{{flutter_js}}
{{flutter_build_config}}

(() => {
  // The release builder inserts hashes here. Plain flutter run/build still
  // works with the original relative paths.
  const hashes = /* release hashes */ {};
  const url = path => hashes[path] ? path + '?v=' + encodeURIComponent(hashes[path]) : path;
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

  window.lexiconStartup = {
    url,
    database: lexiconBoot.database,
    retry: lexiconBoot.retry,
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
