// Keep this name stable across releases sharing the same player database.
const writer = 'lexicon_realms:dictionary-promotion';

// The callback must recheck the persisted marker under the lock and return
// a promise covering the whole transaction, including commit or rollback.
// Busy callers should re-read persisted state. Never promote without a lock.
export async function withSeedWriter(promote) {
  let entered = false;
  try {
    const locks = navigator.locks;
    if (!locks?.request) return {status: 'unavailable'};
    return await locks.request(writer, {mode: 'exclusive', ifAvailable: true}, async lock => {
      if (!lock) return {status: 'busy'};
      entered = true;
      return {status: 'finished', result: await promote()};
    });
  } catch (error) {
    // Permission denial before entry permits only the existing safe path.
    // An import error must reach the caller, even if it is a SecurityError.
    if (!entered && error?.name === 'SecurityError') return {status: 'unavailable'};
    throw error;
  }
}
