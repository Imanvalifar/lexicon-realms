#!/usr/bin/env node
/**
 * Build-time asset downloader for LIDA Stories (and other Global ASP pages that
 * sit behind the same JavaScript browser-verification challenge).
 *
 * Executes the site's own challenge script inside a minimal mocked browser DOM
 * (matching PluginArray/MimeTypeArray prototypes so the clean form path is taken),
 * persists session cookies, follows redirects manually, and downloads pages or
 * binary MP3 assets. Used ONLY by build-time content preparation scripts — never
 * bundled into the Flutter application.
 *
 * Usage:
 *   node tool/fetch_lida_assets.mjs jobs.json results.json
 * jobs.json: [{ "url": "https://...", "out": "path/to/file", "binary": true, "referer": "..." }]
 */
import fs from 'node:fs';
import path from 'node:path';
import vm from 'node:vm';

const UA =
  'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36';

const cookieJar = {};
const cookieHeader = () =>
  Object.entries(cookieJar)
    .map(([k, v]) => `${k}=${v}`)
    .join('; ');

function storeCookies(headers) {
  const raw = headers.getSetCookie ? headers.getSetCookie() : [];
  for (const c of raw) {
    const [pair] = c.split(';');
    const i = pair.indexOf('=');
    if (i > 0) cookieJar[pair.slice(0, i).trim()] = pair.slice(i + 1).trim();
  }
}

async function rawGet(url, referer) {
  const r = await fetch(url, {
    headers: {
      'User-Agent': UA,
      Accept: 'text/html,application/xhtml+xml,audio/*,*/*',
      ...(referer ? { Referer: referer } : {}),
      Cookie: cookieHeader(),
    },
    redirect: 'manual',
  });
  storeCookies(r.headers);
  return r;
}

async function fetchResponse(url, referer) {
  let current = url;
  for (let hop = 0; hop < 8; hop++) {
    const r = await rawGet(current, referer ?? url);
    if (r.status >= 300 && r.status < 400 && r.headers.get('location')) {
      current = new URL(r.headers.get('location'), current).href;
      continue;
    }
    return r;
  }
  throw new Error(`Too many redirects for ${url}`);
}

async function solveChallenge(html, pageUrl) {
  const scripts = [...html.matchAll(/<script[^>]*>([\s\S]*?)<\/script>/g)]
    .map((m) => m[1])
    .filter((s) => s.includes('wsidchk'));
  if (!scripts.length) return false;
  const code = scripts[scripts.length - 1];

  const timers = [];
  let submitted = null;
  function PA() {}
  function P() {}
  const plugins = Object.create(PA.prototype);
  plugins.length = 0;
  function MA() {}
  function M() {}
  const mimeTypes = Object.create(MA.prototype);
  mimeTypes.length = 0;

  const document = {
    getElementById() {
      return { appendChild() {} };
    },
    createElement(tag) {
      if (tag !== 'form') return { style: {}, name: '', value: '', type: '', id: '' };
      return {
        style: {},
        children: [],
        method: 'GET',
        action: '',
        appendChild(el) {
          this.children.push(el);
        },
        submit() {
          const f = {};
          for (const c of this.children) if (c.name) f[c.name] = String(c.value);
          submitted = { action: this.action, fields: f };
        },
      };
    },
    addEventListener(ev, cb) {
      timers.push(cb);
    },
    attachEvent(ev, cb) {
      timers.push(cb);
    },
  };
  const sandbox = {
    console,
    URLSearchParams,
    document,
    navigator: {
      userAgent: UA,
      appVersion: UA,
      language: 'en-US',
      languages: ['en-US'],
      plugins,
      mimeTypes,
    },
    XMLHttpRequest: class {
      open() {}
      send() {}
    },
    PluginArray: PA,
    Plugin: P,
    MimeTypeArray: MA,
    MimeType: M,
    setTimeout: (fn) => {
      timers.push(fn);
      return 0;
    },
    addEventListener: (ev, cb) => {
      timers.push(cb);
    },
    attachEvent: (ev, cb) => {
      timers.push(cb);
    },
    outerWidth: 1920,
    outerHeight: 1080,
  };
  sandbox.window = sandbox;
  vm.createContext(sandbox);
  vm.runInContext(code, sandbox, { timeout: 5000 });
  for (let i = 0; i < timers.length && !submitted && i < 20; i++) {
    try {
      timers[i]();
    } catch (_) {}
  }
  if (!submitted) return false;
  const qs = new URLSearchParams(submitted.fields).toString();
  const chUrl = new URL(submitted.action, pageUrl).href + '?' + qs;
  await fetchResponse(chUrl, pageUrl);
  return true;
}

async function ensurePageBuffer(url, binary) {
  for (let attempt = 0; attempt < 3; attempt++) {
    const r = await fetchResponse(url, url);
    const buf = Buffer.from(await r.arrayBuffer());
    const ctype = (r.headers.get('content-type') || '').toLowerCase();
    const head = buf.subarray(0, 600).toString('utf8');
    const isChallenge =
      ctype.includes('text/html') &&
      (head.includes('wsidchk') || head.includes('One moment'));
    if (isChallenge) {
      await solveChallenge(buf.toString('utf8'), url);
      continue;
    }
    if (r.status !== 200) {
      throw new Error(`HTTP ${r.status} for ${url}`);
    }
    if (binary && ctype.includes('text/html')) {
      // Challenge or HTML error page instead of MP3.
      throw new Error(`Expected audio but got text/html for ${url}`);
    }
    return { buf, ctype };
  }
  throw new Error(`Challenge not cleared after retries for ${url}`);
}

const jobsFile = process.argv[2];
const outFile = process.argv[3];
const jobs = JSON.parse(fs.readFileSync(jobsFile, 'utf8'));
const results = [];

for (const job of jobs) {
  await new Promise((r) => setTimeout(r, 120));
  fs.mkdirSync(path.dirname(job.out), { recursive: true });
  try {
    const { buf, ctype } = await ensurePageBuffer(job.url, !!job.binary);
    fs.writeFileSync(job.out, buf);
    results.push({ url: job.url, out: job.out, ok: true, bytes: buf.length, contentType: ctype });
  } catch (err) {
    results.push({ url: job.url, out: job.out, ok: false, error: String(err.message || err) });
  }
}
if (outFile) fs.writeFileSync(outFile, JSON.stringify(results, null, 2));
console.log(JSON.stringify({ ok: results.filter((r) => r.ok).length, total: results.length }));
