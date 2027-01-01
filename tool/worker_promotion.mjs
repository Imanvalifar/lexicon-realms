// Test-only Drift 2.36.0 v4 adapter. Never ship this private wire protocol.
// Tags follow lib/src/remote/web_protocol.dart and wasm_setup/protocol.dart.
function check(ok, message) {
  if (!ok) throw new Error(message);
}

async function open(name, expected, restart = false, supplied) {
  const worker = new Worker('drift_worker.js');
  const {port1: port, port2} = new MessageChannel();
  const init = new MessageChannel();
  const memory = name === 'full';
  const path = memory ? 'full' : 'starter.sqlite';
  const bytes = restart ? null : supplied ?? new Uint8Array(await (await fetch(path)).arrayBuffer());
  if (bytes) {
    const hash = new Uint8Array(await crypto.subtle.digest('SHA-256', bytes));
    check(Array.from(hash, n => n.toString(16).padStart(2, '0')).join('') === expected[name],
      'fixture digest');
  }
  let initialized = false;
  init.port1.onmessage = () => {
    initialized = true;
    init.port1.postMessage(bytes);
  };
  worker.postMessage({type:'ServeDriftDatabase', payload:{
    v:4, sqlite:new URL('sqlite3.wasm', location.href).href,
    storage:memory ? 'inMemory' : 'unsafeIndexedDb', database:'fixture-' + name,
    port:port2, initPort:init.port2, migrations:false, new_serialization:true
  }}, [port2, init.port2]);

  const pending = new Map();
  let id = 0;
  port.onmessage = ({data:[tag, body]}) => {
    if (tag === 0) {
      // ServerInfo notification or RunBeforeOpen on this prebuilt v1 schema.
      if (body.p[0] === 7) port.postMessage([1, {i:body.i, p:null}]);
      return;
    }
    const key = tag === 1 ? body.i : body[0];
    const request = pending.get(key);
    pending.delete(key);
    if (tag === 1) request.resolve(body.p);
    else request.reject(new Error(String(body[2] ?? body[1]).slice(0, 180)));
  };
  function send(p) {
    return new Promise((resolve, reject) => {
      const i = ++id;
      const timer = setTimeout(() => reject(new Error('Drift timeout ' + p[0])), 12000);
      pending.set(i, {resolve(value) { clearTimeout(timer); resolve(value); },
                      reject(error) { clearTimeout(timer); reject(error); }});
      port.postMessage([0, {i, p}]);
    });
  }
  await send([6, 1, null]); // EnsureOpen
  check(initialized !== restart, 'unexpected initializer call or missing persisted database');
  const sql = (statement, args=[], tx=null) => send([3, 0, statement, args, tx]);
  const rows = async (statement, tx=null) => (await send([3, 3, statement, [], tx])).r;
  await sql('PRAGMA foreign_keys=ON');
  check((await rows('PRAGMA foreign_keys'))[0][0] === 1, 'foreign keys disabled');
  return {send, sql, rows, stop() { worker.terminate(); port.close(); init.port1.close(); }};
}

// Same boundary as AppDatabase.replaceDictionaryFrom, no VFS path sharing.
// Each batch uses the transaction executor, never the parent connection.
const dictionary = ['words', 'word_senses', 'sense_translations', 'word_phonetics',
  'word_forms', 'categories', 'word_categories', 'expressions', 'expression_senses',
  'expression_translations', 'curated_words', 'dataset_meta'];
const user = ['game_sessions', 'answer_history', 'learning_progress',
  'player_vocabulary', 'translation_reports', 'sqlite_sequence'];

async function snapshot(db, tables) {
  const result = [];
  for (const name of tables) result.push(await db.rows('SELECT * FROM ' + name + ' ORDER BY rowid'));
  return JSON.stringify(result);
}

async function promote(db, source, version, fault) {
  const tx = await db.send([5, 0, null]); // beginTransaction
  const query = statement => db.rows(statement, tx);
  const run = (statement, args) => db.sql(statement, args, tx);
  try {
    const marker = await query("SELECT value FROM dataset_meta WHERE key='web_seed_state'");
    const current = await query("SELECT value FROM app_meta WHERE key='local_dataset_version'");
    if (marker[0]?.[0] !== 'incomplete' || current[0]?.[0] !== version) {
      await db.send([5, 2, tx]);
      return 'unchanged';
    }
    for (const table of [...dictionary].reverse()) await run('DELETE FROM ' + table);
    for (const table of dictionary) {
      for (let offset = 0; ; offset += 256) {
        const rows = await source.rows(
          'SELECT * FROM ' + table + ' ORDER BY rowid LIMIT 256 OFFSET ' + offset);
        if (!rows.length) break;
        const params = rows[0].map(() => '?').join(',');
        const sql = 'INSERT INTO ' + table + ' VALUES (' + params + ')';
        await db.send([4, [sql], ...rows.map(row => [0, ...row]), tx]);
      }
      if (fault === 'pause' && table === 'word_senses') {
        check((await query('SELECT count(*) FROM words'))[0][0] === 4602, 'not mid-import');
        window.midImport = true;
        await new Promise(() => {}); // Only closing this tab should interrupt the writer.
      }
      if (fault === 'kill' && table === 'word_senses') {
        check((await query('SELECT count(*) FROM words'))[0][0] === 4602, 'missing writes');
        db.stop();
        return 'terminated';
      }
    }
    await run("UPDATE app_meta SET value=(SELECT value FROM dataset_meta WHERE key='dataset_version') WHERE key='local_dataset_version'");
    await run("UPDATE app_meta SET value='seeded' WHERE key='last_sync_status'");
    check(!(await query('PRAGMA foreign_key_check')).length, 'invalid foreign keys');
    check((await query('PRAGMA integrity_check'))[0][0] === 'ok', 'integrity failed');
    if (fault === 'fail') await run("INSERT INTO app_meta VALUES ('local_dataset_version','duplicate')");
    await db.send([5, 1, tx]); // commit
    return 'promoted';
  } catch (error) {
    await db.send([5, 2, tx]); // rollback
    throw error;
  }
}

export async function test(expected) {
  const source = await open('full', expected);
  let db = await open('starter', expected);
  console.log('Drift dedicated worker, inMemory source, unsafeIndexedDb destination, SQLite',
    (await db.rows('SELECT sqlite_version()'))[0][0]);
  await addProgress(db);
  const before = await snapshot(db, [...dictionary, 'app_meta', ...user]);
  const progress = await snapshot(db, user);
  check(await promote(db,source,'wrong-version') === 'unchanged', 'wrong release');
  check(await promote(db,source,expected.version,'kill') === 'terminated', 'termination failed');
  db = await open('starter', expected, true);
  check(before === await snapshot(db, [...dictionary, 'app_meta', ...user]), 'interrupted import');
  console.log('PASS wrong version refused, kill after words + senses, worker restart kept starter + all rows');
  let failed = false;
  try {
    await promote(db,source,expected.version,'fail');
  } catch (error) {
    if (!/UNIQUE constraint failed: app_meta.key/.test(error.message)) throw error;
    failed = true;
  }
  check(failed && before === await snapshot(db, [...dictionary, 'app_meta', ...user]), 'rollback');
  console.log('PASS late constraint failure rolled back dictionary, marker, user rows and metadata');
  check(await promote(db,source,expected.version) === 'promoted', 'retry failed');
  db.stop();
  db = await open('starter', expected, true);
  check(await promote(db,source,expected.version) === 'unchanged', 'replaced complete DB');
  check(await snapshot(db, user) === progress, 'progress mismatch');
  for (const table of dictionary) {
    check(await snapshot(db,[table]) === await snapshot(source,[table]), 'changed ' + table);
  }
  const meta = Object.fromEntries(await db.rows('SELECT key,value FROM app_meta'));
  check(meta['test.user'] === 'retained' && meta.last_sync_status === 'seeded' &&
        meta.local_dataset_version === (await source.rows("SELECT value FROM dataset_meta WHERE key='dataset_version'"))[0][0], 'marker');
  check((await db.rows('PRAGMA integrity_check'))[0][0] === 'ok' &&
        !(await db.rows('PRAGMA foreign_key_check')).length, 'persisted integrity');
  console.log('PASS restart without reseed, complete DB refused replacement, 12 dictionary tables match,',
    '5 progress tables + sequences and custom metadata intact, FK + integrity OK');
  db.stop(); source.stop();
}

async function addProgress(db) {
  const [[word, sense]] = await db.rows('SELECT word_id,id FROM word_senses LIMIT 1');
  await db.sql("INSERT INTO game_sessions(id,game_type,stage_id,started_at) VALUES ('s','orchardRush','wildpaw_isle_1',1)");
  await db.sql("INSERT INTO answer_history(session_id,word_id,sense_id,is_correct,answered_at) VALUES ('s',?,?,1,2)", [word,sense]);
  await db.sql('INSERT INTO learning_progress(word_id,attempts,mastery) VALUES (?,1,0.25)', [word]);
  await db.sql('INSERT INTO player_vocabulary(word_id,saved,favorite,created_at,updated_at) VALUES (?,1,1,2,2)', [word]);
  await db.sql("INSERT INTO translation_reports(sense_id,comment,created_at) VALUES (?,'معنی',2)", [sense]);
  await db.sql("INSERT INTO app_meta VALUES ('test.user','retained')");
}

// Test callbacks stand in for Dart interop. Use only the staged bootstrap
// for assembly, and use actual worker databases on both sides of the copy.
export async function testBridge(expected) {
  const guest = {newGuest:true, hasProfile:false, hasDatabase:false, isReview:false,
    level:'A1', stageId:'wildpaw_isle_1'};
  const refused = () => { throw new Error('ineligible starter reached worker'); };
  for (const change of [{newGuest:undefined}, {newGuest:false}, {hasProfile:true},
      {hasDatabase:true}, {isReview:true}, {level:'A2'}, {stageId:'wildpaw_isle_2'}]) {
    check(!await window.openStarterQA({...guest, ...change}, refused), 'ineligible context');
  }
  localStorage.setItem('flutter.profile', 'existing');
  check(!await window.probeStarterQA(), 'stored profile passed preflight');
  check(!await window.openStarterQA(guest, refused), 'returning profile');
  localStorage.removeItem('flutter.profile');
  let corrupt = false;
  try {
    await window.openStarterQA(guest, refused);
  } catch (error) {
    if (!(error instanceof TypeError)) throw error; // SRI rejected an HTTP 200.
    corrupt = true;
  }
  check(corrupt && !localStorage.length, 'corrupt starter was accepted');
  let db;
  check(await window.openStarterQA(guest, async (bytes, id) => {
    check('starter:' + id === expected.version, 'starter identity');
    check(!await window.probeStarterQA(), 'preflight during installation');
    check(!await window.openStarterQA(guest, refused), 'second initializer');
    db = await open('starter', expected, false, bytes);
    return true;
  }), 'starter initialization failed');
  check(!await window.openStarterQA(guest, refused), 'returning guest');
  console.log('PASS isolated QA starter, invalid contexts, saved profile, bad SRI and reentry refused');
  const all = [...dictionary, 'app_meta', ...user];
  const {resumeSeed} = window.lexiconStartup;
  let before, progress;
  window.recordDuringTransfer = async () => {
    check(await resumeSeed(() => true, () => false) === 'busy', 'writer not held');
    check((await db.rows('SELECT count(*) FROM words'))[0][0] === 16, 'not on starter');
    await addProgress(db);
    before = await snapshot(db, all);
    progress = await snapshot(db, user);
    console.log('PASS synthetic worker progress saved with first full dictionary part held');
  };
  let commits = 0;
  let source;
  const matches = async id => {
    check('starter:' + id === expected.version, 'wrong script digest');
    const meta = Object.fromEntries(await db.rows('SELECT key,value FROM dataset_meta'));
    const current = await db.rows("SELECT value FROM app_meta WHERE key='local_dataset_version'");
    return meta.web_seed_state === 'incomplete' && meta.dataset_version === expected.version &&
      current[0][0] === expected.version;
  };
  const commit = async (bytes, id) => {
    commits++;
    check(await resumeSeed(matches, () => false) === 'busy', 'lock released before commit');
    source = await open('full', expected, false, bytes);
    return await promote(db, source, 'starter:' + id) === 'promoted';
  };
  let rejected = false;
  try {
    await resumeSeed(matches, commit);
  } catch (e) {
    if (!e.message.includes('object digest mismatch')) throw e;
    rejected = true;
  }
  check(rejected && !commits && before === await snapshot(db, all), 'corrupt transfer changed DB');
  console.log('PASS wrong HTTP 200 bytes blocked before import, starter and progress intact');

  let checks = 0;
  const marker = "UPDATE app_meta SET value=? WHERE key='local_dataset_version'";
  const stale = await resumeSeed(async id => {
    if (++checks === 2) await db.sql(marker, ['changed']);
    return matches(id);
  }, commit);
  check(stale === 'unchanged' && checks === 2 && !commits, 'stale state entered import');
  await db.sql(marker, [expected.version]);
  check(before === await snapshot(db, all), 'stale transfer changed DB');
  console.log('PASS changed persisted version after assembly prevented commit');

  check(await resumeSeed(matches, commit) === 'promoted', 'retry failed');
  db.stop();
  db = await open('starter', expected, true);
  check(await resumeSeed(matches, commit) === 'unchanged' && commits === 1, 'duplicate commit');
  check(await snapshot(db, user) === progress, 'changed progress');
  for (const table of dictionary) {
    check(await snapshot(db, [table]) === await snapshot(source, [table]), table);
  }
  check((await db.rows('PRAGMA integrity_check'))[0][0] === 'ok' &&
    !(await db.rows('PRAGMA foreign_key_check')).length, 'integrity');
  console.log('PASS guarded commit once, restart refused duplicate, 12 dictionary + 5 progress tables, sequences, FK and integrity');
  db.stop();
  source.stop();
}

// Same origin and database, independent tabs. Only a lock holder opens workers.
export async function lockedImport(expected, first, complete = false) {
  const {withSeedWriter} = await import('./seed_writer.mjs');
  return withSeedWriter(async () => {
    const db = await open('starter', expected, !first);
    const source = await open('full', expected);
    const all = [...dictionary, 'app_meta', ...user];
    try {
      if (first) {
        await addProgress(db);
        localStorage.before = await snapshot(db, all);
        localStorage.progress = await snapshot(db, user);
        return await promote(db, source, expected.version, 'pause');
      }
      if (!complete) {
        check(await snapshot(db, all) === localStorage.before, 'partial import after owner loss');
      }
      const readMarkers = async () => ({seed: await db.rows("SELECT value FROM dataset_meta WHERE key='web_seed_state'"), version: await db.rows("SELECT value FROM app_meta WHERE key='local_dataset_version'"), words: await db.rows('SELECT count(*) FROM words')});
      console.log('QA lockedImport before', complete, JSON.stringify(await readMarkers()));
      const result = await promote(db, source, expected.version);
      console.log('QA lockedImport after', complete, result, JSON.stringify(await readMarkers()));
      check(await snapshot(db, user) === localStorage.progress, 'progress changed');
      check((await db.rows("SELECT value FROM app_meta WHERE key='test.user'"))[0][0]
        === 'retained', 'metadata changed');
      if (complete) {
        for (const table of dictionary) {
          check(await snapshot(db, [table]) === await snapshot(source, [table]), table);
        }
        check((await db.rows('PRAGMA integrity_check'))[0][0] === 'ok' &&
          !(await db.rows('PRAGMA foreign_key_check')).length, 'integrity');
      }
      return result;
    } finally {
      db.stop();
      source.stop();
    }
  });
}
