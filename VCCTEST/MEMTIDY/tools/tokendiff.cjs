// Proves Group A equivalence: usage  node tokendiff.cjs OLD.BAZ NEW.BAZ   (needs toolshed decb on PATH or COLORFOG_DECB)
// For every line except the build-marker comment (line 2) the tokenized NEW line must equal the tokenized OLD line after
// (a) &H hex constants are rewritten as decimal, (b) unquoted spaces are ignored, (c) redundant colons are collapsed.
// Quoted strings must be byte-identical, and the mandatory "ERLIN::" marker of line 1008 must survive in NEW (a doubled colon in the tokenized line).
const fs = require('fs'), os = require('os'), path = require('path'), cp = require('child_process');
const decb = process.env.COLORFOG_DECB || 'decb';
const tmp = fs.mkdtempSync(path.join(os.tmpdir(), 'tokdiff-'));
function tok(file) {
  const t = path.join(tmp, 'x.tok');
  cp.execFileSync(decb, ['copy', '-t', '-r', file, t]);
  const b = fs.readFileSync(t), lines = new Map(); let p = 0;
  while (p < b.length - 1 && !(b[p] === 0 && b[p + 1] === 0)) {
    const ln = b[p + 2] * 256 + b[p + 3]; let q = p + 4; const body = [];
    while (b[q] !== 0) body.push(b[q++]);
    lines.set(ln, body); p = q + 1;
  }
  return { lines, size: b.length };
}
function norm(body) {
  const out = []; let inq = false;
  for (let i = 0; i < body.length; i++) {
    const c = body[i];
    if (c === 0x22) { inq = !inq; out.push(c); continue; }
    if (inq) { out.push(c); continue; }
    if (c === 0x20) continue;
    if (c === 0x26 && body[i + 1] === 0x48) { let j = i + 2, h = ''; while (/[0-9A-Fa-f]/.test(String.fromCharCode(body[j]))) h += String.fromCharCode(body[j++]);
      for (const d of String(parseInt(h, 16))) out.push(d.charCodeAt(0)); i = j - 1; continue; }
    if (c === 0x3a && out[out.length - 1] === 0x3a) continue;
    out.push(c);
  }
  while (out.length && out[out.length - 1] === 0x3a) out.pop();
  return out.join(',');
}
function quoted(body) { const s = []; let inq = false, cur = []; for (const c of body) { if (c === 0x22) { if (inq) s.push(cur.join(',')); cur = []; inq = !inq; } else if (inq) cur.push(c); } return s.join('|'); }
const A = tok(process.argv[2]), B = tok(process.argv[3]); let bad = 0;
const keys = new Set([...A.lines.keys(), ...B.lines.keys()]);
for (const k of keys) {
  if (k === 2) continue;
  const a = A.lines.get(k), b = B.lines.get(k);
  if (!a || !b) { console.log('line missing', k); bad++; continue; }
  if (norm(a) !== norm(b)) { console.log('TOKEN MISMATCH line', k); bad++; }
  if (quoted(a) !== quoted(b)) { console.log('QUOTED STRING CHANGED line', k); bad++; }
}
const l8 = B.lines.get(1008); let dbl = false; if (l8) for (let i = 1; i < l8.length; i++) if (l8[i] === 0x3a && l8[i - 1] === 0x3a) dbl = true;
if (!dbl) { console.log('double-colon marker missing at 1008'); bad++; }
console.log('lines compared', keys.size - 1, 'old bytes', A.size, 'new bytes', B.size, 'saved', A.size - B.size, bad ? 'FAIL ' + bad : 'PASS');
process.exit(bad ? 1 : 0);
