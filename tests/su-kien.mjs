// Kiểm đường xe tang (S.DUONG trong src/shared/SuKienLogic.luau) và hình art/SuKien.rbxm trên Map 1. Không cần mở Studio.
// Chạy: node tests/su-kien.mjs [seed...]          Phần đọc file và hình học chép từ tests/dia-diem.mjs
import fs from 'node:fs'; import path from 'node:path'; import { execFileSync } from 'node:child_process';
const root = path.resolve(import.meta.dirname, '..'), tmp = path.join(root, 'tmp', 'su-kien'); fs.mkdirSync(tmp, { recursive: true });
let bad = 0; const ok = (c, name, more = '') => { if (!c) bad++; console.log(`${c ? 'ĐẠT ' : 'HỎNG'}  ${name}${more ? '  ' + more : ''}`); };
const list = l => l.slice(0, 8).join('; ') + (l.length > 8 ? ` ... (+${l.length - 8})` : '');

// ===== đọc file =====
const pj = path.join(tmp, 'kiem.project.json'), xmlFile = path.join(tmp, 'kiem.rbxmx');
fs.writeFileSync(pj, JSON.stringify({ name: 'Kiem', tree: { $className: 'Folder', ...Object.fromEntries(['SuKien'].map(n => [n, { $path: path.join(root, 'art', n + '.rbxm') }])) } }));
execFileSync('D:\\tools\\rojo\\rojo.exe', ['build', pj, '-o', xmlFile], { stdio: 'pipe' });
function attrs(b64) { const b = Buffer.from(b64, 'base64'), o = {}; if (b.length < 4) return o; let p = 4; for (let n = b.readUInt32LE(0); n--;) { const l = b.readUInt32LE(p), k = b.toString('utf8', p + 4, p + 4 + l); p += 4 + l; const t = b[p++]; if (t === 2) { const m = b.readUInt32LE(p); o[k] = b.toString('utf8', p + 4, p + 4 + m); p += 4 + m; } else if (t === 3) o[k] = !!b[p++]; else if (t === 5) { o[k] = b.readFloatLE(p); p += 4; } else if (t === 6) { o[k] = b.readDoubleLE(p); p += 8; } else break; } return o; }
function parse(xml) { const top = { kids: [] }, st = [top]; for (const m of xml.matchAll(/<Item class="(\w+)" referent="([^"]*)">\s*<Properties>([\s\S]*?)<\/Properties>|<\/Item>/g)) { if (!m[1]) { st.pop(); continue; }
  const P = m[3], g = (n, d) => P.match(new RegExp(`<\\w+ name="${n}">([\\s\\S]*?)</`))?.[1] ?? d, num = (s, k) => +s.match(new RegExp(`<${k}>([^<]*)<`))[1], blk = n => P.match(new RegExp(`<(\\w+) name="${n}">([\\s\\S]*?)</\\1>`))?.[2];
  const it = { cls: m[1], ref: m[2], name: g('Name', ''), kids: [], up: st.at(-1), attr: attrs((blk('AttributesSerialize') || '').replace(/<!\[CDATA\[|\]\]>|\s/g, '')), primary: g('PrimaryPart') }; const cf = blk('CFrame');
  if (cf && /Part$/.test(it.cls)) { it.p = ['X', 'Y', 'Z'].map(k => num(cf, k)); it.R = [0, 1, 2].map(i => [0, 1, 2].map(j => num(cf, `R${i}${j}`))); const s = blk('size') || blk('Size'); it.s = ['X', 'Y', 'Z'].map(k => num(s, k)); it.shape = it.cls === 'Part' ? +g('shape', 1) : 1; it.tr = +g('Transparency', 0); it.col = g('CanCollide', 'true') === 'true'; it.color = g('Color3uint8'); it.shadow = g('CastShadow', 'true') === 'true'; it.query = g('CanQuery', 'true') === 'true'; }
  it.up.kids.push(it); st.push(it); } return top.kids[0]; }
const tree = parse(fs.readFileSync(xmlFile, 'utf8')), kid = (n, k) => n?.kids.find(x => x.name === k), all = (n, f, o = []) => { for (const k of n?.kids || []) { if (f(k)) o.push(k); all(k, f, o); } return o; };

// ===== hình học: mỗi khối là khối lồi {pháp tuyến, khoảng cách} trong toạ độ riêng =====
const dot = (a, b) => a[0] * b[0] + a[1] * b[1] + a[2] * b[2], sub = (a, b) => [a[0] - b[0], a[1] - b[1], a[2] - b[2]], colm = (R, j) => [R[0][j], R[1][j], R[2][j]], unit = v => { const l = Math.hypot(...v); return v.map(x => x / l); };
function shape(p) { const [x, y, z] = p.s.map(v => v / 2), ax = [0, 1, 2].map(j => colm(p.R, j)); let pl = [[[1, 0, 0], x], [[-1, 0, 0], x], [[0, 1, 0], y], [[0, -1, 0], y], [[0, 0, 1], z], [[0, 0, -1], z]];
  if (p.cls === 'WedgePart') { const n = unit([0, z, -y]); pl = [pl[0], pl[1], pl[3], pl[4], [n, 0]]; } if (p.cls === 'CornerWedgePart') pl = [pl[0], pl[3], pl[5], [unit([-y, x, 0]), 0], [unit([0, z, y]), 0]];
  if (p.shape === 2) { const r = Math.min(y, z); pl = [pl[0], pl[1]]; for (let k = 0; k < 16; k++) { const a = k * Math.PI / 8; pl.push([[0, Math.cos(a), Math.sin(a)], r]); } }
  p.pl = pl.map(([n, d]) => { const w = [0, 1, 2].map(i => ax[0][i] * n[0] + ax[1][i] * n[1] + ax[2][i] * n[2]); return [w, d + dot(w, p.p)]; }); p.ax = ax; p.h = p.shape === 2 ? [x, Math.min(y, z), Math.min(y, z)] : [x, y, z];
  p.ext = [0, 1, 2].map(i => Math.abs(ax[0][i]) * p.h[0] + Math.abs(ax[1][i]) * p.h[1] + Math.abs(ax[2][i]) * p.h[2]); return p; }
// ===== hình =====
const SK = kid(tree, 'SuKien'), BO = ['Than', 'Dau', 'TayTrai', 'TayPhai', 'ChanTrai', 'ChanPhai', 'VuKhi'], khoi = m => all(m, p => p.p && p.name !== 'Khop').map(shape);
for (const n of ['CanhMoBua', 'CanhMoKiem', 'CanhMoDen', 'KeSan']) { const m = kid(SK, n), l = khoi(m), low = Math.min(...l.map(p => p.p[1] - p.ext[1])), thieu = BO.filter(b => !kid(kid(m, b), 'Khop')); ok(!thieu.length && l.length <= 60 && Math.abs(low) < 0.15, `${n}: đủ bộ phận và khối Khop, chân chạm đất, không quá 60 khối`, `${l.length} khối ${list(thieu)}`); }
{ const m = kid(SK, 'XeTang'), l = khoi(m), banh = m.kids.filter(k => /^Banh/.test(k.name)); ok(banh.length === 4 && banh.every(k => kid(k, 'Khop')) && l.length <= 60, 'XeTang: 4 bánh có Khop, không quá 60 khối', l.length + ' khối'); }

// ===== đường xe tang trên Map 1: xe rộng 7, cao 7 (B.CAO), lính hai bên cách 5,5. Đất theo lưới đo sẵn, tường và cầu theo khối va chạm =====
{ const { canh, tuong, dat, moc, tra, plans, ext: tam, line: cot } = await import('./lib/doc-map1.mjs'); const seeds = process.argv.slice(2).map(Number); if (!seeds.length) seeds.push(1, 7, 42);
  const src = fs.readFileSync(path.join(root, 'src/shared/SuKienLogic.luau'), 'utf8'), DUONG = [...src.match(/\nS\.DUONG = \{([\s\S]*?)\n\}/)[1].matchAll(/^\t\{(.*)\},/gm)].map(m => [...m[1].matchAll(/\{ (-?\d+), (-?\d+) \}/g)].map(q => [+q[1], +q[2]]));
  ok(DUONG.length >= 5 && DUONG.every(d => d.length >= 4), 'đọc được các đường', DUONG.length + ' đường');
  const all_ = canh(), nen = tra(tuong(all_)), { D, plans: P } = plans(seeds), gan = new Set(), ten = p => p.name + '(' + p.p.map(Math.round) + ')';
  DUONG.forEach((d, i) => { const xe = new Set(), linh = new Set(), doc = []; let last = null, dai = 0;
    for (let k = 1; k < d.length; k++) { const [x0, z0] = d[k - 1], [x1, z1] = d[k], len = Math.hypot(x1 - x0, z1 - z0), ux = (x1 - x0) / len, uz = (z1 - z0) / len; dai += len;
      for (let g = 0; g <= len; g += 1) { const x = x0 + ux * g, z = z0 + uz * g, h = Math.max(dat(x, z), ...nen(x, z).map(p => cot(p, x, z)).filter(c => c && c[1] < (last ?? dat(x, z)) + 2.2).map(c => c[1])); if (last !== null && Math.abs(h - last) > 1.2) doc.push(`(${x.toFixed(0)}, ${z.toFixed(0)}) ${(h - last).toFixed(1)}`); last = h;
        for (const [s, r, set] of [[-3.4, 0, xe], [0, 0, xe], [3.4, 0, xe], [-5.5, 1.2, linh], [5.5, 1.2, linh]]) { const a = x - uz * s, b = z + ux * s; for (const p of nen(a, b)) { const c = cot(p, a, b, r); if (c && c[1] > h + 2.4 && c[0] < h + (r ? 5 : 7)) set.add(ten(p)); } }
        if (g % 8 === 0) for (const plan of P) for (const q of plan.o) if (['BossMap', 'BossNho'].includes(q.loai) && Math.hypot(q.x - x, q.z - z) < 40) gan.add(`đường ${i + 1} ~ ${q.ten}`); } }
    ok(!xe.size, `đường ${i + 1}: xe không đi xuyên vật cản`, list([...xe])); ok(linh.size < 6, `đường ${i + 1}: lính hai bên hầu như không vướng`, list([...linh])); ok(!doc.length, `đường ${i + 1}: mặt đất không có bậc cao`, list(doc)); ok(dai > 1200 && dai < 2600, `đường ${i + 1}: dài vừa phải`, dai.toFixed(0) + ' stud'); });
  console.log('GHI   đường xe đi gần boss dưới 40 stud: ' + (list([...gan]) || 'không')); }
console.log(bad ? `\n${bad} MỤC HỎNG` : '\nTẤT CẢ ĐẠT'); process.exit(bad ? 1 : 0);
