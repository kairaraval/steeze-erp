// Builds api/_lib/eezy-training-assets.json: the readable text of the training
// modules that are HTML files in training-assets/, split into sections, so Eezy
// can answer product questions (garments, trims, print methods, purchasing)
// from them. Lessons written in the Training page itself are read live from the
// database by Eezy, so only these HTML files need this step.
//
// Run: node scripts/gen-eezy-training.js   (also runs on every `npm run build`)
const fs = require('fs');
const path = require('path');

const root = path.join(__dirname, '..');
const dir = path.join(root, 'training-assets');

const ENT = { amp: '&', lt: '<', gt: '>', quot: '"', apos: "'", nbsp: ' ', mdash: '—', ndash: '–', rarr: '→', larr: '←', times: '×', middot: '·', hellip: '…', rsquo: '’', lsquo: '‘', rdquo: '”', ldquo: '“', deg: '°', frac12: '½', frac14: '¼', bull: '•', check: '✓', le: '≤', ge: '≥', plusmn: '±' };
function decode(s) {
  return s.replace(/&(#x[0-9a-f]+|#\d+|[a-z0-9]+);/gi, (m, e) => {
    if (e[0] === '#') return String.fromCodePoint(e[1] === 'x' || e[1] === 'X' ? parseInt(e.slice(2), 16) : parseInt(e.slice(1), 10));
    return ENT[e.toLowerCase()] !== undefined ? ENT[e.toLowerCase()] : m;
  });
}
// HTML → plain text that keeps headings, list items and table rows readable.
function toText(html) {
  let s = html
    .replace(/<(script|style|svg|noscript)[\s\S]*?<\/\1>/gi, ' ')
    .replace(/<!--[\s\S]*?-->/g, ' ')
    .replace(/<h[1-4][^>]*>/gi, '\n\n## ').replace(/<\/h[1-4]>/gi, '\n')
    .replace(/<li[^>]*>/gi, '\n- ')
    .replace(/<\/(td|th)>/gi, ' | ')
    .replace(/<tr[^>]*>/gi, '\n')
    .replace(/<br\s*\/?>/gi, '\n')
    .replace(/<\/(p|div|section|table|ul|ol|blockquote|figure|figcaption|dt|dd|header|footer|aside)>/gi, '\n')
    .replace(/<[^>]+>/g, ' ');
  s = decode(s);
  return s.split('\n').map(l => l.replace(/[ \t]+/g, ' ').trim()).filter((l, i, a) => l || (a[i - 1] || '')).join('\n').replace(/\n{3,}/g, '\n\n').trim();
}

const out = {};
for (const f of fs.readdirSync(dir).filter(x => x.endsWith('.html')).sort()) {
  const html = fs.readFileSync(path.join(dir, f), 'utf8');
  const title = toText((html.match(/<h1[^>]*>([\s\S]*?)<\/h1>/i) || [, f])[1]);
  const body = html.replace(/^[\s\S]*?<body[^>]*>/i, '');
  // One section per <section> block; the text before the first is the intro.
  const parts = body.split(/<section\b[^>]*>/i);
  const sections = [];
  parts.forEach((p, i) => {
    const text = toText(p.replace(/<\/section>[\s\S]*$/i, ''));
    if (text.length < 40) return;
    const h = (text.match(/^## (.+)$/m) || [, i === 0 ? 'Introduction' : 'Section'])[1];
    // Skip quiz / knowledge-check sections: answers aren't product knowledge.
    if (/knowledge check|quiz/i.test(h)) return;
    sections.push({ title: h.trim(), text });
  });
  out['/training-assets/' + f] = { title: title.replace(/^## /, ''), sections };
}
const file = path.join(root, 'api/_lib/eezy-training-assets.json');
fs.writeFileSync(file, JSON.stringify(out) + '\n');
const n = Object.values(out).reduce((a, m) => a + m.sections.length, 0);
console.log(`gen-eezy-training: ${Object.keys(out).length} modules, ${n} sections → api/_lib/eezy-training-assets.json`);
