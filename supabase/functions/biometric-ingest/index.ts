// biometric-ingest — receives live punches from the office biometric.
//
// Two ways in:
//  1. ZKTeco "Cloud Server" / ADMS push (the device itself, over WiFi):
//       GET  /iclock/cdata?SN=…          handshake (device asks for its options)
//       GET  /iclock/getrequest?SN=…     heartbeat (we have no commands → "OK")
//       POST /iclock/cdata?SN=…&table=ATTLOG   new punches, one per line:
//            PIN \t YYYY-MM-DD HH:MM:SS \t status \t verify …
//     The device reaches us through https://steeze-erp.vercel.app/iclock/…
//     (vercel.json rewrites /iclock/* to this function), because the device can
//     only be given a server address + port, not a full URL path.
//     Only a device whose serial (SN) is registered in Attendance → Biometric
//     devices is accepted; anything else is ignored.
//  2. JSON bridge (e.g. a small sync program on an office PC):
//       POST { device_key, punches:[{ enroll_id, ts, direction }] }
//
// Punch times from the device are Manila local time (+08:00).
// Duplicates are ignored (unique index on device_id, enroll_id, punch_ts, source).
// verify_jwt must stay OFF for this function (the device can't send a JWT).
import { createClient } from 'jsr:@supabase/supabase-js@2';

const SUPABASE_URL = Deno.env.get('SUPABASE_URL')!;
const SERVICE_ROLE = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!;
const admin = createClient(SUPABASE_URL, SERVICE_ROLE, { auth: { persistSession: false } });

function text(body: string, status = 200) {
  return new Response(body, { status, headers: { 'Content-Type': 'text/plain' } });
}
function json(obj: unknown, status = 200) {
  return new Response(JSON.stringify(obj), { status, headers: { 'Content-Type': 'application/json' } });
}

async function deviceBySN(sn: string | null) {
  if (!sn) return null;
  const { data } = await admin.from('biometric_devices').select('*').eq('serial', sn.trim()).is('deleted_at', null).eq('active', true).limit(1);
  return data && data[0] ? data[0] : null;
}
async function deviceByKey(key: string | null) {
  if (!key) return null;
  const { data } = await admin.from('biometric_devices').select('*').eq('device_key', key).is('deleted_at', null).eq('active', true).limit(1);
  return data && data[0] ? data[0] : null;
}
async function touch(id: string, punched = false) {
  const patch: Record<string, string> = { last_seen_at: new Date().toISOString() };
  if (punched) patch.last_punch_at = new Date().toISOString();
  await admin.from('biometric_devices').update(patch).eq('id', id);
}
// Resolve enroll ids -> employee ids via employees.biometric_enroll_id
async function mapEmployees(pins: string[]) {
  const uniq = Array.from(new Set(pins.filter(Boolean)));
  const map: Record<string, string> = {};
  if (!uniq.length) return map;
  const { data } = await admin.from('employees').select('id,biometric_enroll_id').in('biometric_enroll_id', uniq).is('deleted_at', null);
  (data || []).forEach((e: any) => { if (e.biometric_enroll_id) map[String(e.biometric_enroll_id)] = e.id; });
  return map;
}
async function insertPunches(rows: any[]) {
  if (!rows.length) return null;
  const pins = rows.map(r => String(r.enroll_id || ''));
  const emap = await mapEmployees(pins);
  rows.forEach(r => { r.employee_id = emap[String(r.enroll_id || '')] || null; });
  const { error } = await admin.from('attendance_punches').upsert(rows, { onConflict: 'device_id,enroll_id,punch_ts,source', ignoreDuplicates: true });
  return error;
}

Deno.serve(async (req: Request) => {
  const url = new URL(req.url);
  const path = url.pathname.toLowerCase();
  const SN = url.searchParams.get('SN') || url.searchParams.get('sn');
  const table = (url.searchParams.get('table') || '').toUpperCase();

  // ── ZKTeco ADMS: GET handshake / heartbeat ──
  if (req.method === 'GET') {
    const dev = await deviceBySN(SN);
    if (dev) await touch(dev.id);
    if (path.includes('getrequest')) return text('OK');
    // Handshake: Stamp=0 asks the device for every punch it still holds
    // (duplicates are ignored), Realtime=1 sends each new punch right away.
    return text(`GET OPTION FROM: ${SN || ''}\nStamp=0\nOpStamp=0\nErrorDelay=30\nDelay=10\nTransTimes=00:00;14:05\nTransInterval=1\nTransFlag=TransData AttLog\nTimeZone=8\nRealtime=1\nEncrypt=0\n`);
  }

  if (req.method === 'POST') {
    const ctype = req.headers.get('content-type') || '';
    const bodyText = await req.text();

    // ── JSON bridge: { device_key, punches:[{enroll_id, ts, direction}] } ──
    if (ctype.includes('application/json')) {
      let j: any; try { j = JSON.parse(bodyText); } catch { return json({ error: 'bad json' }, 400); }
      const dev = await deviceByKey(j.device_key);
      if (!dev) return json({ error: 'unknown device_key' }, 401);
      const rows = (j.punches || []).map((p: any) => {
        const d = new Date(p.ts);
        return isNaN(+d) || !p.enroll_id ? null : { enroll_id: String(p.enroll_id), punch_ts: d.toISOString(), direction: p.direction || 'unknown', source: 'device', device_id: dev.id, raw: p };
      }).filter(Boolean);
      const err = await insertPunches(rows);
      if (err) return json({ error: err.message }, 500);
      await touch(dev.id, rows.length > 0);
      return json({ ok: true, received: rows.length });
    }

    // ── ZKTeco ADMS push ──
    const dev = await deviceBySN(SN);
    // Unknown serial: answer OK so the device stops retrying, but save nothing.
    if (!dev) return text('OK');
    if (path.includes('cdata')) {
      // Only attendance logs carry punches. OPERLOG (user edits), ATTPHOTO etc. are acknowledged and ignored.
      if (table && table !== 'ATTLOG') { await touch(dev.id); return text('OK'); }
      const lines = bodyText.split('\n').map(l => l.trim()).filter(Boolean);
      const rows: any[] = [];
      for (const ln of lines) {
        const c = ln.split('\t');
        if (c.length < 2) continue;
        const pin = (c[0] || '').trim();
        const time = (c[1] || '').trim();
        const st = (c[2] || '').trim();
        if (!/^\d{4}-\d{2}-\d{2} \d{2}:\d{2}(:\d{2})?$/.test(time)) continue;
        const d = new Date(time.replace(' ', 'T') + '+08:00');
        if (!pin || isNaN(+d)) continue;
        const dir = (st === '1' || st === '5') ? 'out' : (st === '0' || st === '4') ? 'in' : 'unknown';
        rows.push({ enroll_id: pin, punch_ts: d.toISOString(), direction: dir, source: 'device', device_id: dev.id, raw: { adms: ln } });
      }
      const err = await insertPunches(rows);
      if (err) return text('ERROR', 500); // device keeps the punches and retries later
      await touch(dev.id, rows.length > 0);
      return text(`OK: ${rows.length}`);
    }
    await touch(dev.id);
    return text('OK');
  }

  return text('OK');
});
