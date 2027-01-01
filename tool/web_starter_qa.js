// Only the isolated worker and Flutter fixtures require a synthetic context.
// This file is never an input to the release builder or normal guest entry.
window.probeStarterQA = probe;
window.openStarterQA = async (context, initialize) => {
  if (!allowed()) return false;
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
