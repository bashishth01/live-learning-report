const http = require('http');
const fs = require('fs');
const path = require('path');
const { Pool } = require('pg');

const PORT = 3000;
const MAX_ROWS = 500;
const QUERY_DIR = path.join(__dirname, 'queries');

try {
  process.loadEnvFile(path.join(__dirname, '.env.local'));
} catch {
  console.log('No .env.local found. Create it from .env.example, then restart.');
}

const url = process.env.REPORTING_DB_URL;
const pool = url
  ? new Pool({ connectionString: url, ssl: { rejectUnauthorized: false }, max: 4 })
  : null;
pool?.on('error', err => console.error(err.message));

const REPORT_DIR = path.join(QUERY_DIR, 'report');

const TABS_DIR = path.join(QUERY_DIR, 'tabs');

const read = file => fs.readFileSync(file, 'utf8').replace(/\r\n/g, '\n');
const sqlFiles = dir => fs.readdirSync(dir).filter(f => f.endsWith('.sql')).sort();
const header = (text, key) => text.match(new RegExp('^-- ' + key + ': (.*)$', 'm'))?.[1].trim();
const paramNames = text => (header(text, 'PARAMS') || '').split(',').map(p => p.trim()).filter(p => p && p !== 'none');

// runs one query file; the PARAMS header says which values become $1, $2, ...
async function runFile(file, values) {
  const text = read(file);
  const result = await pool.query(text, paramNames(text).map(p => values[p]));
  return { text, result };
}

// runs every file in queries/report and returns { fileName: rows }
async function runReport(values) {
  const results = await Promise.all(sqlFiles(REPORT_DIR).map(async file =>
    [file.replace('.sql', ''), (await runFile(path.join(REPORT_DIR, file), values)).result.rows]));
  return Object.fromEntries(results);
}

// runs every file of one tab folder, in file name order
async function runTab(tab, values) {
  const dir = path.join(TABS_DIR, tab);
  return Promise.all(sqlFiles(dir).map(async file => {
    const { text, result } = await runFile(path.join(dir, file), values);
    return {
      title: header(text, 'TITLE'),
      view: header(text, 'VIEW'),
      note: header(text, 'CAUTION'),
      columns: result.fields.map(f => f.name),
      rows: result.rows,
    };
  }));
}

// dropdown choices, one query file each
async function runFilters() {
  const dir = path.join(QUERY_DIR, 'filters');
  const lists = await Promise.all(sqlFiles(dir).map(async file =>
    [file.replace('.sql', ''), (await runFile(path.join(dir, file), {})).result.rows]));
  return Object.fromEntries(lists);
}

function send(res, status, body, type = 'application/json') {
  res.writeHead(status, { 'Content-Type': type + '; charset=utf-8' });
  res.end(type === 'application/json' ? JSON.stringify(body) : body);
}

const server = http.createServer(async (req, res) => {
  // only answer pages opened on this computer
  if (![`localhost:${PORT}`, `127.0.0.1:${PORT}`].includes(req.headers.host)) {
    return send(res, 403, { error: 'Forbidden' });
  }

  if (req.method === 'GET' && req.url === '/') {
    return send(res, 200, fs.readFileSync(path.join(__dirname, 'public', 'index.html')), 'text/html');
  }

  const { pathname, searchParams } = new URL(req.url, 'http://localhost');

  if (req.method === 'GET' && pathname === '/report') {
    return send(res, 200, fs.readFileSync(path.join(__dirname, 'public', 'report.html')), 'text/html');
  }

  if (req.method === 'GET' && ['/api/report', '/api/tab', '/api/filters'].includes(pathname)) {
    if (!pool) return send(res, 400, { error: 'Create .env.local and restart the server.' });
    const values = Object.fromEntries(['from', 'to', 'rm', 'programme', 'batch'].map(k => [k, searchParams.get(k) || '']));
    const tab = searchParams.get('tab');
    try {
      if (pathname === '/api/filters') return send(res, 200, await runFilters());
      if (![values.from, values.to].every(d => /^\d{4}-\d{2}-\d{2}$/.test(d))) return send(res, 400, { error: 'Pick both dates.' });
      if (pathname === '/api/report') return send(res, 200, await runReport(values));
      if (!fs.readdirSync(TABS_DIR).includes(tab)) return send(res, 404, { error: 'Unknown tab' });
      return send(res, 200, await runTab(tab, values));
    } catch (err) {
      return send(res, 500, { error: err.message });
    }
  }

  if (req.method === 'GET' && req.url === '/api/queries') {
    const today = new Date().toLocaleDateString('en-CA');
    const list = fs.readdirSync(QUERY_DIR, { recursive: true })
      .filter(f => f.endsWith('.sql'))
      .sort()
      .map(f => {
        // show the query with sample values in place of $1, $2, ...
        const text = read(path.join(QUERY_DIR, f));
        const sample = { from: today.slice(0, 8) + '01', to: today };
        const names = paramNames(text);
        return { name: f.replaceAll('\\', '/'), sql: text.replace(/\$(\d)/g, (m, n) => "'" + (sample[names[n - 1]] || '') + "'") };
      });
    return send(res, 200, list);
  }

  if (req.method === 'POST' && req.url === '/api/run') {
    if (!String(req.headers['content-type']).startsWith('application/json')) {
      return send(res, 415, { error: 'JSON only' });
    }
    let raw = '';
    for await (const chunk of req) {
      raw += chunk;
      if (raw.length > 100000) return send(res, 413, { error: 'Query too long' });
    }
    if (!pool) return send(res, 400, { error: 'Create .env.local and restart the server.' });
    try {
      const { sql } = JSON.parse(raw);
      const started = Date.now();
      // 'extended' allows only one statement per run
      const result = await pool.query({ text: sql, rowMode: 'array', queryMode: 'extended' });
      return send(res, 200, {
        columns: result.fields.map(f => f.name),
        rows: result.rows.slice(0, MAX_ROWS),
        total: result.rows.length,
        ms: Date.now() - started,
      });
    } catch (err) {
      return send(res, 400, { error: err.message });
    }
  }

  send(res, 404, { error: 'Not found' });
});

server.listen(PORT, '127.0.0.1', () => console.log(`Open http://localhost:${PORT}`));
