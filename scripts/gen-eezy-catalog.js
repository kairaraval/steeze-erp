// Builds api/_lib/eezy-catalog.json: the tables and columns Eezy (the AI
// helper) may read, taken from the database snapshot in database/schema.sql.
// Run after the snapshot is refreshed:  node scripts/gen-eezy-catalog.js
// Which ROLES may read which tables lives in api/_lib/eezy-access.js.
const fs = require('fs');
const path = require('path');
const { TABLES } = require('../api/_lib/eezy-access.js');

// Columns Eezy never reads: money-movement details, files, signatures and
// housekeeping fields that only add noise.
const DROP = /^(bank_|transfer_bank_|.*_bank_id$|attachment|attachments$|request_attachments$|liquidation_receipts$|image$|signature|.*_url$|.*_path$|deleted_by$|clickup_id$|cl_|run_since$|work_ms$|position$|"position"$|return_thread$|techpack$|reactions$|read_by$|archived_by$|mentions$)/;

const sql = fs.readFileSync(path.join(__dirname, '..', 'database', 'schema.sql'), 'utf8');
const out = {};
for (const t of Object.keys(TABLES)) {
  const m = sql.match(new RegExp('create table public\\.' + t + ' \\(([\\s\\S]*?)\\n\\);'));
  if (!m) { console.error('Missing table in schema.sql: ' + t); process.exit(1); }
  const cols = m[1].split('\n').map(l => l.trim()).filter(Boolean)
    .map(l => { const p = l.replace(/,$/, '').split(/\s+/); return { name: p[0].replace(/"/g, ''), type: p[1] }; })
    .filter(c => c.name && !/^(constraint|primary|unique|check|foreign)$/i.test(c.name))
    .filter(c => !DROP.test(c.name))
    .filter(c => !TABLES[t].cols || TABLES[t].cols.includes(c.name));
  out[t] = cols.map(c => c.name + ':' + c.type.replace(/^timestamp$/, 'timestamptz'));
}
fs.writeFileSync(path.join(__dirname, '..', 'api', '_lib', 'eezy-catalog.json'), JSON.stringify(out, null, 1) + '\n');
console.log('Wrote ' + Object.keys(out).length + ' tables');
