// Eezy — the Steeze OS AI helper (Phase 1: read-only questions + daily briefing).
//
// Runs as a Vercel serverless function so the Anthropic API key never reaches
// the browser. Every database read uses the signed-in person's own Supabase
// session (their access token), so row-level security applies exactly as it
// does in the app, and api/_lib/eezy-access.js narrows it further to the areas
// that person's role can open in the sidebar. Eezy cannot write anything.
//
// Environment variables (Vercel → Project → Settings → Environment Variables):
//   ANTHROPIC_API_KEY  required. The monthly spending cap is set on the key's
//                      workspace in the Anthropic Console (Limits page).
//   EEZY_MODEL         optional, defaults to claude-haiku-5-5.
//   EEZY_ENABLED       optional; set to "off" to switch Eezy off instantly.
//   EEZY_USERS         optional; who may use Eezy. "all" = everyone. Otherwise a
//                      comma list of profile ids. Unset = PILOT_USERS below.

// Pilot (2026-12-02): only kaira and Miko until the office launch. To open Eezy
// to everyone, set PILOT_USERS = 'all' (or EEZY_USERS=all in Vercel + redeploy).
const PILOT_USERS = [
  'ffb1f60b-3872-4163-b7ac-df00bb9f70d8', // Kaira Raval
  '43d4bce5-9585-446d-a186-a8da458a6792', // Miko Raval
];
function eezyAllowedFor(userId) {
  const env = String(process.env.EEZY_USERS || '').trim();
  const list = env ? (env.toLowerCase() === 'all' ? 'all' : env.split(',').map(x => x.trim()).filter(Boolean)) : PILOT_USERS;
  return list === 'all' || list.includes(userId);
}

const Anthropic = require('@anthropic-ai/sdk').default || require('@anthropic-ai/sdk');
const { tablesFor } = require('./_lib/eezy-access.js');
const CATALOG = require('./_lib/eezy-catalog.json');
// Sidebar menu per role, generated from src/app.jsx by scripts/gen-eezy-menu.js
// (runs on every build), and the hand-written guide to how Steeze OS works.
const MENU = require('./_lib/eezy-menu.json');
// If the guide file is ever missing from the deployed function, Eezy still
// works (data questions only) instead of failing to start.
let GUIDE = '';
try { GUIDE = require('fs').readFileSync(require('path').join(__dirname, '_lib', 'eezy-guide.md'), 'utf8'); }
catch (e) { console.error('[eezy] guide not loaded:', e && e.message); }

const SUPABASE_URL = 'https://hibcadppdeeizlzlttjg.supabase.co';
const SUPABASE_KEY = 'sb_publishable_SGio3QfYUy5Rk42hKzjYmA_VHrD4zjM';
const MODEL = process.env.EEZY_MODEL || 'claude-haiku-5-5';
const MAX_TOOL_ROUNDS = 6;          // database lookups per question
const MAX_HISTORY = 12;             // earlier chat turns sent back to the model
const MAX_QUESTION_CHARS = 2000;
const MAX_RESULT_CHARS = 14000;     // per lookup, keeps each question cheap
const HOURLY_LIMIT = 40;            // questions per person per hour (per server instance)

// ── Small helpers ───────────────────────────────────────────────────────────
function todayManila() {
  return new Date().toLocaleDateString('en-CA', { timeZone: 'Asia/Manila' });
}
function addDays(ymd, n) {
  const d = new Date(ymd + 'T00:00:00Z'); d.setUTCDate(d.getUTCDate() + n); return d.toISOString().slice(0, 10);
}
function colsOf(table) { return (CATALOG[table] || []).map(c => c.split(':')[0]); }
function typeOf(table, col) { const c = (CATALOG[table] || []).find(x => x.split(':')[0] === col); return c ? c.split(':')[1] : null; }

const recent = new Map(); // userId -> [timestamps]
function overLimit(userId) {
  const now = Date.now();
  const list = (recent.get(userId) || []).filter(t => now - t < 3600e3);
  list.push(now); recent.set(userId, list);
  return list.length > HOURLY_LIMIT;
}

// ── Supabase reads, always as the signed-in user ────────────────────────────
async function sbGet(token, pathAndQuery, extraHeaders) {
  const r = await fetch(SUPABASE_URL + pathAndQuery, {
    headers: { apikey: SUPABASE_KEY, Authorization: 'Bearer ' + token, ...(extraHeaders || {}) },
  });
  const text = await r.text();
  let body; try { body = text ? JSON.parse(text) : null; } catch (_) { body = text; }
  return { ok: r.ok, status: r.status, body, range: r.headers.get('content-range') };
}

async function whoIs(token) {
  const u = await sbGet(token, '/auth/v1/user');
  if (!u.ok || !u.body || !u.body.id) return null;
  const p = await sbGet(token, '/rest/v1/profiles?select=id,name,role&id=eq.' + u.body.id);
  const prof = p.ok && Array.isArray(p.body) && p.body[0];
  if (!prof) return null; // client-portal users and unknown accounts have no staff profile
  return { id: prof.id, name: prof.name || u.body.email || 'there', role: prof.role || '' };
}

const OPS = { eq: 'eq', neq: 'neq', gt: 'gt', gte: 'gte', lt: 'lt', lte: 'lte', ilike: 'ilike', in: 'in', not_in: 'in', is_null: 'is', not_null: 'is' };

function pgValue(v) {
  const s = String(v);
  return /[,()"\s:]/.test(s) ? '"' + s.replace(/\\/g, '\\\\').replace(/"/g, '\\"') + '"' : s;
}

// Turns a validated request into a PostgREST query string. Throws a plain
// message when the request asks for something this person can't read.
function buildQuery(user, allowed, input, selectCols) {
  const table = input.table;
  const meta = allowed[table];
  if (!meta) throw new Error(`"${table}" is not available to ${user.role || 'this'} role. Tell the person you can't see that area with their access.`);
  const cols = colsOf(table);
  const params = [];
  const sel = (selectCols && selectCols.length ? selectCols : cols.filter(c => typeOf(table, c) !== 'jsonb'));
  for (const c of sel) if (!cols.includes(c)) throw new Error(`Unknown column "${c}" on ${table}. Columns: ${cols.join(', ')}`);
  params.push('select=' + sel.join(','));
  for (const f of (input.filters || [])) {
    if (!cols.includes(f.column)) throw new Error(`Unknown column "${f.column}" on ${table}. Columns: ${cols.join(', ')}`);
    const op = OPS[f.op]; if (!op) throw new Error(`Unknown filter op "${f.op}"`);
    let expr;
    if (f.op === 'is_null') expr = 'is.null';
    else if (f.op === 'not_null') expr = 'not.is.null';
    else if (f.op === 'in' || f.op === 'not_in') {
      const vals = Array.isArray(f.value) ? f.value : String(f.value).split(',');
      expr = (f.op === 'not_in' ? 'not.' : '') + 'in.(' + vals.map(pgValue).join(',') + ')';
    } else if (f.op === 'ilike') {
      const v = String(f.value); expr = 'ilike.' + (v.includes('*') || v.includes('%') ? v.replace(/%/g, '*') : '*' + v + '*');
    } else expr = op + '.' + String(f.value);
    params.push(encodeURIComponent(f.column) + '=' + encodeURIComponent(expr));
  }
  if (cols.includes('deleted_at') && !(input.filters || []).some(f => f.column === 'deleted_at')) params.push('deleted_at=is.null');
  if (meta.ownOnly) params.push(meta.own + '=eq.' + user.id);
  return { table, params, cols };
}

async function runQuery(user, allowed, input) {
  const { table, params, cols } = buildQuery(user, allowed, input, input.columns);
  if (input.order_by) {
    if (!cols.includes(input.order_by)) throw new Error(`Unknown order_by column "${input.order_by}"`);
    params.push('order=' + input.order_by + (input.ascending ? '.asc' : '.desc') + '.nullslast');
  }
  const limit = Math.max(1, Math.min(100, Number(input.limit) || 25));
  params.push('limit=' + limit);
  const r = await sbGet(user.token, `/rest/v1/${table}?` + params.join('&'), { Prefer: 'count=exact' });
  if (!r.ok) return { error: `Database said ${r.status}: ${JSON.stringify(r.body).slice(0, 300)}` };
  const total = r.range && r.range.includes('/') ? Number(r.range.split('/')[1]) : null;
  return { table, total_matching: total, returned: (r.body || []).length, rows: r.body };
}

async function runSummary(user, allowed, input) {
  const group = input.group_by;
  const sum = input.sum_column;
  const sel = [group, sum].filter(Boolean);
  if (!sel.length) sel.push('id');
  const { table, params, cols } = buildQuery(user, allowed, input, [...new Set(sel)]);
  if (sum && !/^(numeric|integer|bigint|smallint|real|double)/.test(typeOf(table, sum) || '')) throw new Error(`sum_column "${sum}" is not a number column`);
  params.push('limit=5000');
  const r = await sbGet(user.token, `/rest/v1/${table}?` + params.join('&'), { Prefer: 'count=exact' });
  if (!r.ok) return { error: `Database said ${r.status}: ${JSON.stringify(r.body).slice(0, 300)}` };
  const rows = r.body || [];
  const total = r.range && r.range.includes('/') ? Number(r.range.split('/')[1]) : rows.length;
  const out = { table, total_matching: total };
  const stats = list => {
    const v = list.filter(x => x[sum] != null && x[sum] !== '').map(x => Number(x[sum])).filter(n => Number.isFinite(n)).sort((a, b) => a - b);
    if (!v.length) return {};
    const mid = Math.floor(v.length / 2);
    const r = n => Math.round(n * 100) / 100;
    return { min: v[0], max: v[v.length - 1], average: r(v.reduce((a, n) => a + n, 0) / v.length), median: r(v.length % 2 ? v[mid] : (v[mid - 1] + v[mid]) / 2) };
  };
  if (sum) { out.sum_all = rows.reduce((a, x) => a + (Number(x[sum]) || 0), 0); out.stats_all = stats(rows); }
  if (group) {
    const g = {};
    for (const x of rows) {
      const k = x[group] == null ? '(blank)' : String(x[group]);
      g[k] = g[k] || { count: 0 }; g[k].count++;
      if (sum) g[k].sum = (g[k].sum || 0) + (Number(x[sum]) || 0);
    }
    if (sum) for (const k of Object.keys(g)) Object.assign(g[k], stats(rows.filter(x => (x[group] == null ? '(blank)' : String(x[group])) === k)));
    out.groups = g;
  }
  if (rows.length < total) out.note = `Only the first ${rows.length} of ${total} rows were summarised.`;
  return out;
}

// ── Tools Eezy can call (all read-only) ─────────────────────────────────────
const FILTER_SCHEMA = {
  type: 'array',
  description: 'Conditions that must all match. Dates as YYYY-MM-DD.',
  items: {
    type: 'object',
    properties: {
      column: { type: 'string' },
      op: { type: 'string', enum: Object.keys(OPS), description: 'ilike = contains text (case-insensitive). in / not_in take an array value. is_null / not_null take no value.' },
      value: { description: 'Value to compare with (string, number, boolean, or array for in / not_in).' },
    },
    required: ['column', 'op'],
  },
};

const TOOLS = [
  {
    name: 'query_records',
    description: 'Read rows from one Steeze OS table the person has access to. Deleted rows are excluded automatically. Returns total_matching (the full count) plus up to `limit` rows. Pick only the columns you need.',
    input_schema: {
      type: 'object',
      properties: {
        table: { type: 'string' },
        columns: { type: 'array', items: { type: 'string' }, description: 'Columns to return. Omit for all non-JSON columns.' },
        filters: FILTER_SCHEMA,
        order_by: { type: 'string' },
        ascending: { type: 'boolean' },
        limit: { type: 'integer', minimum: 1, maximum: 100 },
      },
      required: ['table'],
    },
  },
  {
    name: 'summarize_records',
    description: 'Count rows in one table, optionally grouped by a column. With sum_column it also gives the total, min, max, average and median of that number column (overall and per group). Use this for "how many", "total value", "usual price", "by stage / by status" questions instead of reading every row.',
    input_schema: {
      type: 'object',
      properties: {
        table: { type: 'string' },
        filters: FILTER_SCHEMA,
        group_by: { type: 'string', description: 'Column to group by, e.g. stage or status.' },
        sum_column: { type: 'string', description: 'Number column to total / get stats for, e.g. value, total, amount, rate_per_garment, rate.' },
      },
      required: ['table'],
    },
  },
];

const FIND_PAGE_TOOL = {
  name: 'find_page',
  description: 'Search the Steeze OS sidebar menus of ALL roles for a page by name (e.g. "budget", "payroll", "leave"). Returns where it sits (group → page), its link key, whether it is in this person\'s own menu, and which roles have it. Use it when the page is not in this person\'s menu, to tell them who handles it.',
  input_schema: {
    type: 'object',
    properties: { query: { type: 'string', description: 'A word or two from the page name.' } },
    required: ['query'],
  },
};

function menuFor(role) {
  const r = MENU.roles[role] || MENU.roles.manager; // unknown roles get the default (Sales Manager) menu, like the app
  return r.menu;
}
function menuKeys(role) {
  const keys = new Set();
  for (const g of menuFor(role)) for (const [k] of g.items) keys.add(k);
  return keys;
}
function runFindPage(user, input) {
  const words = String(input.query || '').toLowerCase().split(/\s+/).filter(Boolean);
  if (!words.length) return { error: 'Give a word to search for.' };
  const mine = menuKeys(user.role);
  const hits = new Map(); // key -> { page, places:Set, roles:Set }
  for (const [role, r] of Object.entries(MENU.roles)) {
    for (const g of r.menu) for (const [key, label] of g.items) {
      const hay = (label + ' ' + g.group + ' ' + key.replace(/-/g, ' ')).toLowerCase();
      if (!words.every(w => hay.includes(w))) continue;
      const h = hits.get(key) || { key, page: label, places: new Set(), roles: new Set() };
      h.places.add(g.group ? `${g.group} → ${label}` : label);
      h.roles.add(r.label);
      hits.set(key, h);
    }
  }
  const list = [...hits.values()].slice(0, 12).map(h => ({
    page: h.page, link_key: h.key, where: [...h.places].join(' / '),
    in_your_menu: mine.has(h.key), roles_with_it: h.roles.size >= Object.keys(MENU.roles).length - 1 ? 'everyone' : [...h.roles].join(', '),
  }));
  return list.length ? { matches: list } : { matches: [], note: 'No page with that name in any menu.' };
}

// Eezy writes page links as [Page name](go:key). Keep only links to pages in
// this person's own menu; anything else becomes plain text.
function cleanLinks(answer, role) {
  const keys = menuKeys(role);
  return String(answer).replace(/\[([^\]]+)\]\(go:([a-z0-9-]+)\)/g, (m, label, key) => keys.has(key) ? m : label);
}

// ── Training library (product knowledge) ───────────────────────────────────
// Lessons written in the Training page live in training_modules /
// training_lessons (read with the person's own session; any staff member can
// read them). Modules that are HTML files in training-assets/ are pre-split
// into sections at build time (scripts/gen-eezy-training.js).
let TRAINING_ASSETS = {};
try { TRAINING_ASSETS = require('./_lib/eezy-training-assets.json'); }
catch (e) { console.error('[eezy] training assets not loaded:', e && e.message); }
const TRAINING_TTL = 10 * 60e3;
let trainingCache = null; // { at, sections:[{id, module, track, title, text}] }

async function loadTraining(token) {
  if (trainingCache && Date.now() - trainingCache.at < TRAINING_TTL) return trainingCache.sections;
  const [m, l] = await Promise.all([
    sbGet(token, '/rest/v1/training_modules?select=id,title,track,position&deleted_at=is.null&order=position.asc,created_at.asc'),
    sbGet(token, '/rest/v1/training_lessons?select=id,module_id,title,body,html,content_type,position&deleted_at=is.null&order=position.asc,created_at.asc'),
  ]);
  if (!m.ok || !l.ok || !Array.isArray(m.body) || !Array.isArray(l.body)) return trainingCache ? trainingCache.sections : [];
  const sections = [];
  let n = 0;
  for (const mod of m.body) {
    for (const les of l.body.filter(x => x.module_id === mod.id)) {
      const asset = /^asset:(\S+)/.exec(String(les.html || '').trim());
      if (asset && TRAINING_ASSETS[asset[1]]) {
        for (const sec of TRAINING_ASSETS[asset[1]].sections) sections.push({ id: 'T' + (++n), module: mod.title, track: mod.track || '', title: sec.title, text: sec.text });
      } else {
        const text = String(les.body || '').replace(/\[\[IMG:[^\]]*\]\]/g, '').trim();
        if (text) sections.push({ id: 'T' + (++n), module: mod.title, track: mod.track || '', title: les.title || 'Lesson', text });
      }
    }
  }
  trainingCache = { at: Date.now(), sections };
  return sections;
}

function trainingIndex(sections) {
  const byModule = new Map();
  for (const s of sections) {
    const k = s.module + (s.track ? ` (${s.track})` : '');
    if (!byModule.has(k)) byModule.set(k, []);
    byModule.get(k).push(`${s.id} ${s.title}`);
  }
  return [...byModule.entries()].map(([k, v]) => `- ${k}: ${v.join('; ')}`).join('\n');
}

const STOP = new Set(['the', 'and', 'for', 'what', 'how', 'are', 'is', 'our', 'does', 'with', 'can', 'you', 'difference', 'between', 'which', 'when', 'why', 'about', 'should', 'this', 'that', 'from', 'into', 'have', 'use']);
function runReadTraining(sections, input) {
  if (!sections.length) return { error: 'The training library could not be loaded right now.' };
  const MAX = 12000;
  const picked = [];
  const ids = Array.isArray(input.section_ids) ? input.section_ids.map(String) : [];
  for (const id of ids) { const s = sections.find(x => x.id === id); if (s && !picked.includes(s)) picked.push(s); }
  if (!picked.length && input.query) {
    const words = String(input.query).toLowerCase().split(/[^a-z0-9]+/).filter(w => w.length >= 3 && !STOP.has(w)).map(w => w.replace(/(es|s)$/, ''));
    const scored = sections.map(s => {
      const t = s.title.toLowerCase(); const x = s.text.toLowerCase();
      let score = 0;
      for (const w of words) { if (t.includes(w)) score += 6; const c = x.split(w).length - 1; score += Math.min(c, 8); }
      return { s, score };
    }).filter(r => r.score > 0).sort((a, b) => b.score - a.score);
    for (const r of scored.slice(0, 4)) picked.push(r.s);
  }
  if (!picked.length) return { matches: [], note: 'Nothing in the training library matches. Try other words or pick section ids from the index.' };
  let used = 0;
  const out = [];
  for (const s of picked) {
    const room = MAX - used; if (room < 400) break;
    const text = s.text.length > room ? s.text.slice(0, room) + ' … [cut]' : s.text;
    used += text.length;
    out.push({ id: s.id, module: s.module, lesson: s.title, text });
  }
  return { sections: out };
}

const READ_TRAINING_TOOL = {
  name: 'read_training',
  description: 'Read Steeze\'s own training modules (company story and values, garments and their parts, fabrics, trims, print and decoration methods, techpacks, key accounts and samples, purchasing and inventory). Pass section_ids from the training index in your instructions, or a short query of key words to search. Returns the lesson text.',
  input_schema: {
    type: 'object',
    properties: {
      section_ids: { type: 'array', items: { type: 'string' }, maxItems: 4, description: 'Ids like T12 from the training index.' },
      query: { type: 'string', description: 'Key words, e.g. "sublimation polyester cotton" or "raglan sleeve".' },
    },
  },
};

const SHOW_IMAGES_TOOL = {
  name: 'show_images',
  description: 'Show photos from the Sales Resources library (size charts, designs, sizers, payment channels) in the chat, so the person sees the actual image and can tap to enlarge it. First find the rows with query_records on sales_resources, then pass their ids here (at most 6). Only image files are shown.',
  input_schema: {
    type: 'object',
    properties: { ids: { type: 'array', items: { type: 'string' }, minItems: 1, maxItems: 6, description: 'sales_resources ids to show.' } },
    required: ['ids'],
  },
};

// Reads the chosen library rows WITH THE PERSON'S OWN SESSION (so database
// rules apply) and hands the storage paths to the browser, which signs them
// with that same session to display. Nothing is copied or made public.
async function runShowImages(user, allowed, input, images) {
  if (!allowed.sales_resources) throw new Error('The Sales Resources library is not available to this role.');
  const ids = (Array.isArray(input.ids) ? input.ids : []).filter(x => /^[0-9a-f-]{36}$/i.test(String(x))).slice(0, 6);
  if (!ids.length) throw new Error('Pass the ids of sales_resources rows (uuids) to show.');
  const r = await sbGet(user.token, '/rest/v1/sales_resources?select=id,title,category,folder,file_path,file_type&deleted_at=is.null&id=in.(' + ids.join(',') + ')');
  if (!r.ok) return { error: `Database said ${r.status}` };
  const rows = (r.body || []).filter(x => x.file_path && (/^image\//.test(x.file_type || '') || /\.(png|jpe?g|webp|gif)$/i.test(x.file_path)));
  for (const x of rows) if (!images.some(i => i.id === x.id)) images.push({ id: x.id, title: x.title || 'Photo', path: x.file_path });
  return { shown: rows.map(x => x.title), not_images_or_not_found: ids.length - rows.length };
}

async function runTool(user, allowed, name, input, images) {
  if (name === 'read_training') {
    const out = runReadTraining(await loadTraining(user.token), input || {});
    return { text: JSON.stringify(out), isError: !!out.error };
  }
  if (name === 'find_page') {
    const out = runFindPage(user, input || {});
    return { text: JSON.stringify(out), isError: !!out.error };
  }
  if (name === 'show_images') {
    try { const out = await runShowImages(user, allowed, input || {}, images || []); return { text: JSON.stringify(out), isError: !!out.error }; }
    catch (e) { return { text: String(e.message || e), isError: true }; }
  }
  try {
    const result = name === 'summarize_records' ? await runSummary(user, allowed, input || {})
      : name === 'query_records' ? await runQuery(user, allowed, input || {})
      : { error: 'Unknown tool' };
    let text = JSON.stringify(result);
    if (text.length > MAX_RESULT_CHARS) text = text.slice(0, MAX_RESULT_CHARS) + '… [cut off: ask for fewer columns or rows]';
    return { text, isError: !!result.error };
  } catch (e) {
    return { text: String(e.message || e), isError: true };
  }
}

// ── The instructions Eezy works from ────────────────────────────────────────
const GLOSSARY = `Steeze is a Philippine custom apparel / uniform manufacturer. Money is in Philippine pesos (write ₱1,234). Business dates use Manila time.
Sales pipeline (leads.stage): new = New Lead, qualified = Qualified, proposal = Proposal Sent, negotiation = Negotiation, sampling = Sampling, won = Closed Won, delivered_pending = Delivered - For Payment, delivered_paid = Delivered & Paid, sample_paid = Sample Delivered & Paid, lost = Closed Lost. Open deals are new/qualified/proposal/negotiation/sampling. Sold = won/delivered_pending/delivered_paid. leads.lead_type: sale (default when blank), marketing, internal, loaner — only "sale" counts as revenue.
Production flow (production_jobs.status, in order): endorsed, materials to purchase, for pattern, cutting - in house / cutting - subcon, graphic design, sublimation printing, trad sorting / subli sorting, knitting, sewing in-house / out to sewing subcon, dtf printing, embroidery, dtf pressing, subli pressing, quality check (qc), packing, ready for delivery, in transit, delivered (finished). A job is late when due_date is before today and status is not delivered.
Sampling jobs (sampling_jobs.status): endorsed, for pattern, material request, on going, quality check (qc), for delivery, delivered.
Sales orders (sales_orders.status): open, partial, paid, cancelled.
Purchase requests (purchase_requests.status): manual_request / department_request / submitted = new, agm_review = Awaiting AGM, admin_review = Awaiting Admin, approved = For Materials Queue, ordered, fulfilled_stock, cancelled, rejected.
Purchase orders (purchase_orders.status): draft, open = Placed, partial, received, cancelled.
Requests for payment (rfps.status): pending_purchasing (needs proof), pending_agm, pending_finance, pending_admin, returned, approved (to pay), partial, paid, rejected, cancelled.
Budget requests: status pending / approved / rejected / spent; agm_approval = 'pending_agm' means waiting for the AGM first.
Logistics deliveries: status pending or delivered.
Sewing costs: subcon sewing price per piece = subcon_sends.rate_per_garment (subcons.default_rate is the usual rate). In-house sewing cost per piece = sum of inhouse_sew_ops.rate for one job's operations (or sum of payroll_garments.operations prices for the standard garment). For "how much do we usually pay to sew X", match garment names loosely with ilike (e.g. polo), then give the typical (median) and the range for subcon and for in-house separately, with how many batches/jobs it is based on.`;

function systemPrompt(user, allowed, training) {
  const tableLines = Object.entries(allowed).map(([t, m]) =>
    `- ${t}${m.ownOnly ? ' (only this person\'s own rows)' : ''}: ${m.about}\n  columns: ${(CATALOG[t] || []).join(', ')}`).join('\n');
  const stable = `You are Eezy, the friendly AI helper inside Steeze OS, Steeze's internal operations system. You help staff find information fast. Eezy is a girl: if anyone asks about you, you use she/her, and your tone is warm, upbeat and helpful.

How you work:
- You are read-only. You can look things up but cannot create, change, approve or delete anything. If asked to, say so kindly and tell them where in Steeze OS to do it.
- Answer only from data your tools return. Never guess numbers, names or dates. If the data isn't there or the person's role can't see it, say that plainly.
- Use the tools as many times as you need (filters, counts, sums), then answer.
- Turn user ids into names with the profiles table. Never show raw ids or uuids.
- Keep answers short and skimmable: lead with the answer, then a few bullets. Use plain language a busy team member understands. Use ₱ and thousands separators.
- When listing records, include the number or title people recognise (SO number, project title, client name) and the date that matters.
- When someone asks for a size chart, design, sizer or other library picture, look it up in sales_resources (match the garment loosely with ilike on title, e.g. "polo") and call show_images so they see the actual photo. Then reply in one or two short lines naming what you're showing. If several match, show up to 6 and say what else exists.

Product and company knowledge (garments, fabrics, trims, print / decoration methods, techpacks, sizing, key accounts, purchasing practice, Steeze's story and values):
- Answer from Steeze's own training modules: call read_training with the matching section ids from the training index (listed with this person's details), or with key words. Base the answer on what it returns, in your own short words, and name the module it came from (e.g. "from the Print Techniques module").
- If the training doesn't cover it, say so, then you may add general garment-industry knowledge, clearly marked as general knowledge, not Steeze's standard. Never invent Steeze prices, lead times or minimums; for prices use Sales → Pricing data.

Questions about where things are and how things work:
- For "where is…", "how do I…", "what's the process for…", "who approves…" questions, answer from the guide below and from this person's own menu (listed after the guide). No database lookup is needed for these.
- Say where a page is as "Group → Page" (for example Finance → Budget Requests), exactly as it appears in their menu, and add a link to it written as [Page name](go:key) using the key from their menu, e.g. [Budget Requests](go:budgets). The app turns these into buttons that open the page. Only link pages that are in their menu.
- If the page isn't in their menu, call find_page, then tell them kindly which team or role uses it and who to ask (for example "Accounting handles that"). Don't link it.
- For processes, give the steps as a short numbered list in plain words, say who does each step, and point out what happens automatically. Mention the status names they will see.
- If the guide doesn't cover something, say you're not sure rather than inventing steps, and suggest who to ask (their supervisor, the AGM, or Accounting for money questions).
- You can combine both: e.g. explain the budget request process, then look up their own pending budget requests if they ask about theirs.

Steeze OS reference:
${GLOSSARY}

${GUIDE}`;
  const roleInfo = MENU.roles[user.role] || MENU.roles.manager;
  const menuLines = roleInfo.menu.map(g => `- ${g.group || 'Top of the menu'}: ${g.items.map(([k, l]) => `${l} (go:${k})`).join(', ')}`).join('\n');
  const roleMenu = `Sidebar menu for the role "${roleInfo.label}" (${user.role || 'staff'}). These are the only pages this person has, with their link keys:
${menuLines}`;
  const perUser = `Today is ${todayManila()} (Manila). You are helping ${user.name} (role: ${roleInfo.label}).
Tables this person can read:
${tableLines}${training && training.length ? `

Training index (read_training section ids):
${trainingIndex(training)}` : ''}`;
  // Two cache breakpoints: the guide (same for everyone) and the role's menu.
  return [
    { type: 'text', text: stable, cache_control: { type: 'ephemeral' } },
    { type: 'text', text: roleMenu, cache_control: { type: 'ephemeral' } },
    { type: 'text', text: perUser },
  ];
}

// ── Daily briefing: fixed lookups by role, then one short write-up ──────────
async function briefingData(user, allowed) {
  const today = todayManila();
  const soon = addDays(today, 3);
  const staleCutoff = addDays(today, -14) + 'T00:00:00+08:00';
  const isBoss = ['admin', 'agm'].includes(user.role);
  const isSalesRep = ['manager', 'sales_representative'].includes(user.role);
  const jobs = [];
  const add = (label, input, kind) => { if (allowed[input.table]) jobs.push({ label, input, kind: kind || 'query' }); };

  const mineJobs = isSalesRep ? [{ column: 'sales_owner_id', op: 'eq', value: user.id }] : [];
  add(isSalesRep ? 'Your late production jobs (past due, not delivered)' : 'Late production jobs (past due, not delivered)', { table: 'production_jobs', columns: ['number', 'client_name', 'item', 'quantity', 'status', 'due_date', 'sales_owner_id'], filters: [{ column: 'due_date', op: 'lt', value: today }, { column: 'status', op: 'neq', value: 'delivered' }, ...mineJobs], order_by: 'due_date', ascending: true, limit: 15 });
  add('Production jobs due in the next 3 days', { table: 'production_jobs', columns: ['number', 'client_name', 'item', 'status', 'due_date'], filters: [{ column: 'due_date', op: 'gte', value: today }, { column: 'due_date', op: 'lte', value: soon }, { column: 'status', op: 'neq', value: 'delivered' }, ...mineJobs], order_by: 'due_date', ascending: true, limit: 15 });
  add('Late sampling jobs', { table: 'sampling_jobs', columns: ['number', 'client_name', 'item', 'status', 'due_date'], filters: [{ column: 'due_date', op: 'lt', value: today }, { column: 'status', op: 'neq', value: 'delivered' }], order_by: 'due_date', ascending: true, limit: 10 });

  const leadFilters = [{ column: 'stage', op: 'in', value: ['new', 'qualified', 'proposal', 'negotiation', 'sampling'] }, { column: 'stage_changed_at', op: 'lt', value: staleCutoff }];
  if (isSalesRep) leadFilters.push({ column: 'manager_id', op: 'eq', value: user.id });
  if (isBoss || isSalesRep || user.role === 'assistant') {
    add('Open deals with no stage change in 14+ days (need follow-up)', { table: 'leads', columns: ['title', 'stage', 'value', 'manager_id', 'stage_changed_at', 'expected_close'], filters: leadFilters, order_by: 'stage_changed_at', ascending: true, limit: 12 });
    const overdueClose = [{ column: 'stage', op: 'in', value: ['new', 'qualified', 'proposal', 'negotiation', 'sampling'] }, { column: 'forecast_close_date', op: 'lt', value: today }];
    if (isSalesRep) overdueClose.push({ column: 'manager_id', op: 'eq', value: user.id });
    add('Open deals past their forecast close date', { table: 'leads', columns: ['title', 'stage', 'value', 'manager_id', 'forecast_close_date'], filters: overdueClose, order_by: 'forecast_close_date', ascending: true, limit: 10 });
  }

  // Approvals waiting on this person.
  if (user.role === 'admin') {
    add('Budget requests waiting for your approval', { table: 'budget_requests', columns: ['number', 'purpose', 'amount', 'department', 'requested_by', 'date_needed', 'agm_approval'], filters: [{ column: 'status', op: 'eq', value: 'pending' }], order_by: 'date_needed', ascending: true, limit: 15 });
    add('Purchase requests awaiting Admin', { table: 'purchase_requests', columns: ['number', 'urgency', 'requested_by', 'date'], filters: [{ column: 'status', op: 'eq', value: 'admin_review' }], limit: 15 });
    add('Requests for payment awaiting Admin', { table: 'rfps', columns: ['number', 'supplier_name', 'amount', 'due_date'], filters: [{ column: 'status', op: 'eq', value: 'pending_admin' }], order_by: 'due_date', ascending: true, limit: 15 });
  } else if (user.role === 'agm') {
    add('Budget requests waiting for AGM', { table: 'budget_requests', columns: ['number', 'purpose', 'amount', 'department', 'requested_by', 'date_needed'], filters: [{ column: 'status', op: 'eq', value: 'pending' }, { column: 'agm_approval', op: 'eq', value: 'pending_agm' }], limit: 15 });
    add('Purchase requests awaiting AGM', { table: 'purchase_requests', columns: ['number', 'urgency', 'requested_by', 'date'], filters: [{ column: 'status', op: 'eq', value: 'agm_review' }], limit: 15 });
    add('Requests for payment awaiting AGM', { table: 'rfps', columns: ['number', 'supplier_name', 'amount', 'due_date'], filters: [{ column: 'status', op: 'eq', value: 'pending_agm' }], limit: 15 });
  } else if (['accounting', 'accounting_officer'].includes(user.role)) {
    add('Requests for payment awaiting Finance', { table: 'rfps', columns: ['number', 'supplier_name', 'amount', 'due_date'], filters: [{ column: 'status', op: 'eq', value: 'pending_finance' }], order_by: 'due_date', ascending: true, limit: 15 });
    add('Approved payments still to release', { table: 'rfps', columns: ['number', 'supplier_name', 'amount', 'due_date'], filters: [{ column: 'status', op: 'eq', value: 'approved' }], order_by: 'due_date', ascending: true, limit: 15 });
    add('Overdue unpaid invoices', { table: 'invoices', columns: ['number', 'client_name', 'balance_due', 'due_date', 'status'], filters: [{ column: 'due_date', op: 'lt', value: today }, { column: 'balance_due', op: 'gt', value: 0 }], order_by: 'due_date', ascending: true, limit: 15 });
  }
  if (['purchasing', 'purchasing_admin', 'purchasing_personnel'].includes(user.role) || isBoss) {
    add('Purchase requests approved and waiting to be ordered', { table: 'purchase_requests', columns: ['number', 'urgency', 'date', 'requested_by'], filters: [{ column: 'status', op: 'eq', value: 'approved' }], order_by: 'date', ascending: true, limit: 15 });
    add('Purchase orders past their expected date, not yet received', { table: 'purchase_orders', columns: ['number', 'supplier_id', 'expected_date', 'status', 'total'], filters: [{ column: 'status', op: 'in', value: ['open', 'partial'] }, { column: 'expected_date', op: 'lt', value: today }], order_by: 'expected_date', ascending: true, limit: 15 });
  }
  if (!allowed.budget_requests || allowed.budget_requests.ownOnly) {
    add('Your own budget requests still in progress', { table: 'budget_requests', columns: ['number', 'purpose', 'amount', 'status', 'agm_approval', 'date_needed'], filters: [{ column: 'status', op: 'in', value: ['pending', 'approved'] }], limit: 10 });
  }
  add('Deliveries scheduled today', { table: 'logistics_deliveries', columns: ['client_name', 'item', 'status', 'driver_id'], filters: [{ column: 'date', op: 'eq', value: today }], limit: 20 });

  const results = await Promise.all(jobs.map(async j => {
    const r = await runTool(user, allowed, 'query_records', j.input);
    return `### ${j.label}\n${r.text}`;
  }));
  return results.join('\n\n');
}

// ── HTTP handler ────────────────────────────────────────────────────────────
module.exports = async function handler(req, res) {
  res.setHeader('Cache-Control', 'no-store');
  if (req.method !== 'POST' && req.method !== 'GET') { res.status(405).json({ error: 'Use POST' }); return; }
  const off = String(process.env.EEZY_ENABLED || '').toLowerCase() === 'off';

  const token = String(req.headers.authorization || '').replace(/^Bearer\s+/i, '');
  if (!token) { res.status(401).json({ error: 'Please sign in again.' }); return; }
  const who = await whoIs(token);
  if (!who) { res.status(401).json({ error: 'Please sign in again.' }); return; }
  const user = { ...who, token };
  const mayUse = !off && eezyAllowedFor(user.id);
  // GET = "should this person see the Ask Eezy button?"
  if (req.method === 'GET') { res.status(200).json({ available: mayUse }); return; }
  if (off) { res.status(503).json({ error: 'Eezy is switched off right now.' }); return; }
  if (!mayUse) { res.status(403).json({ error: 'Eezy is not available to your account yet.' }); return; }
  if (!process.env.ANTHROPIC_API_KEY) { res.status(503).json({ error: 'Eezy is not set up yet (no API key). Ask an admin.' }); return; }
  if (overLimit(user.id)) { res.status(429).json({ error: 'You have asked Eezy a lot this hour. Please try again a bit later.' }); return; }

  const body = typeof req.body === 'string' ? (() => { try { return JSON.parse(req.body); } catch (_) { return {}; } })() : (req.body || {});
  const mode = body.mode === 'briefing' ? 'briefing' : 'chat';
  const allowed = tablesFor(user.role);
  const client = new Anthropic({ apiKey: process.env.ANTHROPIC_API_KEY, maxRetries: 1, timeout: 50000 });

  let messages;
  if (mode === 'briefing') {
    const data = await briefingData(user, allowed);
    messages = [{ role: 'user', content: `Write my daily briefing for today from the data below. Start with one friendly line greeting me by first name, then short sections only for things that need attention (skip empty ones). Put the most urgent first, name the specific jobs / deals / requests, and end with one line on what to tackle first. If nothing needs attention, say so in two lines.\n\n${data}` }];
  } else {
    const history = (Array.isArray(body.messages) ? body.messages : [])
      .filter(m => m && (m.role === 'user' || m.role === 'assistant') && typeof m.content === 'string' && m.content.trim())
      .slice(-MAX_HISTORY)
      .map(m => ({ role: m.role, content: m.content.slice(0, MAX_QUESTION_CHARS) }));
    while (history.length && history[0].role !== 'user') history.shift();
    if (!history.length || history[history.length - 1].role !== 'user') { res.status(400).json({ error: 'Ask Eezy a question.' }); return; }
    messages = history;
  }

  // Training index for product-knowledge questions (cached ~10 min per instance).
  let training = [];
  if (mode === 'chat') { try { training = await loadTraining(token); } catch (e) { console.error('[eezy] training load failed:', e && e.message); } }
  const usage = { input: 0, output: 0, cache_read: 0, lookups: 0 };
  const images = []; // photos Eezy chose to show (from show_images)
  try {
    for (let round = 0; ; round++) {
      const resp = await client.messages.create({
        model: MODEL,
        max_tokens: 4000,
        system: systemPrompt(user, allowed, training),
        tools: mode === 'chat' ? [...TOOLS, FIND_PAGE_TOOL, READ_TRAINING_TOOL, ...(allowed.sales_resources ? [SHOW_IMAGES_TOOL] : [])] : undefined,
        output_config: { effort: mode === 'chat' ? 'medium' : 'low' },
        messages,
      });
      usage.input += resp.usage.input_tokens || 0;
      usage.output += resp.usage.output_tokens || 0;
      usage.cache_read += resp.usage.cache_read_input_tokens || 0;

      if (resp.stop_reason === 'refusal') { res.status(200).json({ answer: "Sorry, I can't help with that one.", usage }); return; }
      if (resp.stop_reason === 'tool_use' && round < MAX_TOOL_ROUNDS) {
        messages.push({ role: 'assistant', content: resp.content });
        const calls = resp.content.filter(b => b.type === 'tool_use');
        usage.lookups += calls.length;
        const results = await Promise.all(calls.map(async b => {
          const r = await runTool(user, allowed, b.name, b.input, images);
          return { type: 'tool_result', tool_use_id: b.id, content: r.text, is_error: r.isError };
        }));
        messages.push({ role: 'user', content: results });
        continue;
      }
      let answer = resp.content.filter(b => b.type === 'text').map(b => b.text).join('\n').trim();
      if (resp.stop_reason === 'tool_use') answer = (answer ? answer + '\n\n' : '') + 'That question needed more lookups than I am allowed per question. Try asking something narrower.';
      if (!answer) answer = "I couldn't put an answer together. Please try rephrasing.";
      answer = cleanLinks(answer, user.role);
      res.status(200).json({ answer, images, usage });
      return;
    }
  } catch (e) {
    console.error('[eezy]', e && e.status, e && e.message);
    let msg = 'Eezy hit a problem. Please try again in a minute.';
    if (e instanceof Anthropic.AuthenticationError || e instanceof Anthropic.PermissionDeniedError) msg = 'Eezy is not set up correctly (API key problem). Ask an admin.';
    else if (e instanceof Anthropic.RateLimitError) msg = 'Eezy is busy right now. Please try again in a minute.';
    else if (e instanceof Anthropic.BadRequestError && /limit|credit|billing/i.test(String(e.message))) msg = 'Eezy has reached this month\'s spending limit. Ask an admin.';
    res.status(502).json({ error: msg });
  }
};

// Exposed only so the query building can be checked locally with mocks.
module.exports._internals = { buildQuery, runQuery, runSummary, briefingData, systemPrompt, tablesFor, runFindPage, cleanLinks, menuKeys, runReadTraining, trainingIndex };
