// Builds api/_lib/eezy-menu.json: the left sidebar menu each role sees, taken
// straight from the menu code in src/app.jsx, so Eezy can tell people where a
// page is ("Finance → Budget Requests") and link to it.
//
// Run: node scripts/gen-eezy-menu.js   (also runs on every `npm run build`)
//
// How: the block in App() that builds `NAV` (from `const isAssistant=` up to
// `function NavBtn(`, around the comment "Build the sidebar nav per role.") is plain JavaScript with no JSX. We cut it out and run it
// once per role with a fake profile. Admins always see Training; everyone else
// only when enrolled, so Training is listed for admin only. "My Evaluations"
// appears only when HR assigns someone an evaluation, so it is left out.
const fs = require('fs');
const path = require('path');

const root = path.join(__dirname, '..');
const src = fs.readFileSync(path.join(root, 'src/app.jsx'), 'utf8');

function cut(startMarker, endMarker) {
  const a = src.indexOf(startMarker);
  if (a < 0) throw new Error('gen-eezy-menu: cannot find ' + JSON.stringify(startMarker));
  const b = src.indexOf(endMarker, a);
  if (b < 0) throw new Error('gen-eezy-menu: cannot find ' + JSON.stringify(endMarker));
  return src.slice(a, b);
}
// A top-level `const NAME = [ ... ];` or `function name(...){ ... }` (one statement).
function topLevel(startMarker) {
  const a = src.indexOf(startMarker);
  if (a < 0) throw new Error('gen-eezy-menu: cannot find ' + JSON.stringify(startMarker));
  const b = src.indexOf('\n', src.indexOf(startMarker.startsWith('function') ? '}' : '];', a));
  return src.slice(a, b);
}

const helpers = [
  topLevel('const PROCESS_BOARDS = ['),
  topLevel('const CHECKIN_DEPTS = ['),
  topLevel('function checkinDeptForRole('),
  topLevel('function isManagerRole('),
  topLevel('function isAssistantRole('),
].join('\n');
// The role flags start at the last `const isAssistant=` before the menu comment.
const navAnchor = src.indexOf('// Build the sidebar nav per role.');
if (navAnchor < 0) throw new Error('gen-eezy-menu: cannot find the sidebar nav comment');
const navStart = src.lastIndexOf('const isAssistant=isAssistantRole(profile.role);', navAnchor);
const navEnd = src.indexOf('function NavBtn(', navAnchor);
if (navStart < 0 || navEnd < 0) throw new Error('gen-eezy-menu: cannot find the NAV block');
const navBlock = src.slice(navStart, navEnd);

// eslint-disable-next-line no-new-func
const buildNav = new Function('profile', 'trainingParticipants', 'evalReviews',
  helpers + '\n' + navBlock + '\nreturn NAV;');

// Every role Steeze OS uses (same order as Settings → Users).
const roleOrderSrc = src.match(/const roleOrder = (\[[^\]]+\]);/);
if (!roleOrderSrc) throw new Error('gen-eezy-menu: cannot find roleOrder');
const ROLES = JSON.parse(roleOrderSrc[1].replace(/'/g, '"'));

// Readable role names, from roleLabel() in app.jsx.
const labelSrc = cut('function roleLabel(r){', 'function RoleBadge(');
const ROLE_LABELS = {};
for (const m of labelSrc.matchAll(/r==='([a-z_]+)'\s*\?\s*'([^']+)'/g)) ROLE_LABELS[m[1]] = m[2];
ROLE_LABELS.manager = ROLE_LABELS.manager || 'Sales Manager';

const roles = {};
const pages = {};
for (const role of ROLES) {
  const nav = buildNav({ id: 'x', role }, [], []);
  roles[role] = {
    label: ROLE_LABELS[role] || role,
    menu: nav.map(g => ({ group: g.group || '', items: (g.items || []).map(([key, label]) => [key, label]) })),
  };
  for (const g of nav) for (const [key, label] of g.items || []) if (!pages[key]) pages[key] = label;
}

const out = { generated_from: 'src/app.jsx NAV (scripts/gen-eezy-menu.js)', roles, pages };
const file = path.join(root, 'api/_lib/eezy-menu.json');
fs.writeFileSync(file, JSON.stringify(out, null, 1) + '\n');
console.log(`gen-eezy-menu: ${ROLES.length} roles, ${Object.keys(pages).length} pages → api/_lib/eezy-menu.json`);
