// Kiểm mốc của Map 1 (khoảng cách, bậc, trải đều) và hình quái, vũ khí, đồ vật trong art/. Không cần mở Studio.
// Đi lại, chỗ trống, số khối của Map 1 kiểm ở map-lon.mjs.
// Chạy: node tests/ban-do.mjs          Thêm --chi-tiet để in hết danh sách
import fs from 'node:fs'; import path from 'node:path'; import { execFileSync } from 'node:child_process';
const root = path.resolve(import.meta.dirname, '..'), tmp = path.join(root, 'tmp', 'map'), full = process.argv.includes('--chi-tiet'); fs.mkdirSync(tmp, { recursive: true });
let bad = 0; const ok = (c, name, more = '') => { if (!c) bad++; console.log(`${c ? 'ĐẠT ' : 'HỎNG'}  ${name}${more ? '  ' + more : ''}`); };
const list = l => l.length ? (full ? l : l.slice(0, 8)).join('; ') + (l.length > 8 && !full ? ` ... (+${l.length - 8})` : '') : '';

// ===== đọc file =====
const names = ['Quai', 'VuKhiMoi', 'DoVat'], pj = path.join(tmp, 'kiem.project.json'), xmlFile = path.join(tmp, 'kiem.rbxmx');
fs.writeFileSync(pj, JSON.stringify({ name: 'Kiem', tree: { $className: 'Folder', ...Object.fromEntries(names.map(n => [n, { $path: path.join(root, 'art', n + '.rbxm') }])) } }));
execFileSync('D:\\tools\\rojo\\rojo.exe', ['build', pj, '-o', xmlFile], { stdio: 'pipe' });
function attrs(b64) { const b = Buffer.from(b64, 'base64'), o = {}; if (b.length < 4) return o; let p = 4; for (let n = b.readUInt32LE(0); n--;) { const l = b.readUInt32LE(p), k = b.toString('utf8', p + 4, p + 4 + l); p += 4 + l; const t = b[p++]; if (t === 2) { const m = b.readUInt32LE(p); o[k] = b.toString('utf8', p + 4, p + 4 + m); p += 4 + m; } else if (t === 3) o[k] = !!b[p++]; else if (t === 5) { o[k] = b.readFloatLE(p); p += 4; } else if (t === 6) { o[k] = b.readDoubleLE(p); p += 8; } else break; } return o; }
function parse(xml) { const top = { kids: [] }, st = [top]; for (const m of xml.matchAll(/<Item class="(\w+)" referent="([^"]*)">\s*<Properties>([\s\S]*?)<\/Properties>|<\/Item>/g)) { if (!m[1]) { st.pop(); continue; }
  const P = m[3], g = (n, d) => P.match(new RegExp(`<\\w+ name="${n}">([\\s\\S]*?)</`))?.[1] ?? d, num = (s, k) => +s.match(new RegExp(`<${k}>([^<]*)<`))[1], blk = n => P.match(new RegExp(`<(\\w+) name="${n}">([\\s\\S]*?)</\\1>`))?.[2];
  const it = { cls: m[1], ref: m[2], name: g('Name', ''), kids: [], up: st.at(-1), attr: attrs((blk('AttributesSerialize') || '').replace(/<!\[CDATA\[|\]\]>|\s/g, '')), primary: g('PrimaryPart') }; const cf = blk('CFrame');
  if (cf && /Part$/.test(it.cls)) { it.p = ['X', 'Y', 'Z'].map(k => num(cf, k)); it.R = [0, 1, 2].map(i => [0, 1, 2].map(j => num(cf, `R${i}${j}`))); const s = blk('size') || blk('Size'); it.s = ['X', 'Y', 'Z'].map(k => num(s, k)); it.shape = it.cls === 'Part' ? +g('shape', 1) : 1; it.tr = +g('Transparency', 0); it.col = g('CanCollide', 'true') === 'true'; it.color = g('Color3uint8'); it.shadow = g('CastShadow', 'true') === 'true'; it.query = g('CanQuery', 'true') === 'true'; }
  it.up.kids.push(it); st.push(it); } return top.kids[0]; }
const tree = parse(fs.readFileSync(xmlFile, 'utf8')), kid = (n, k) => n?.kids.find(x => x.name === k), all = (n, f, o = []) => { for (const k of n?.kids || []) { if (f(k)) o.push(k); all(k, f, o); } return o; };

const dot = (a, b) => a[0] * b[0] + a[1] * b[1] + a[2] * b[2], colm = (R, j) => [R[0][j], R[1][j], R[2][j]];

// ===== 1. mốc =====
const { D } = JSON.parse(execFileSync('D:\\tools\\luau\\luau.exe', ['tools/bo-cuc-json.luau', '-a', '1'], { cwd: root, encoding: 'utf8', maxBuffer: 1 << 28 }));
const SO = { TamBanDo: 0, SanBoss: 6, XuatPhat: 6, Trai: 37, BossNho: 6, Ruong: 64, TruChuong: 20, LaiBuon: 8, NhaNguyen: 7, LoRen: 1 }, kinds = Object.keys(SO).filter(k => SO[k]);
ok(kinds.every(k => D[k]?.length === SO[k] && D[k].every((d, i) => d.i === i + 1)), 'đủ số mốc từng loại, đánh số liền', kinds.map(k => k + ' ' + (D[k]?.length ?? 0)).join(', '));
const dxz = (a, b) => Math.hypot(a.x - b.x, a.z - b.z), show = m => m[0].toFixed(0) + ' (' + m[1] + ' - ' + m[2] + ')', pairMin = (A, B) => { let m = [1e9]; for (const a of A) for (const b of B) if (a !== b && dxz(a, b) < m[0]) m = [dxz(a, b), a.ten, b.ten]; return m; };
ok(kinds.every(k => D[k].every(d => Math.max(Math.abs(d.x), Math.abs(d.z)) < 1700 && d.cao > -30 && d.cao < 200)), 'mốc nằm trong map, không cái nào ở đồi viền');
ok(D.Trai.every(d => [1, 2, 3].includes(d.Bac)) && D.Ruong.every(d => [1, 2, 3].includes(d.Bac) && d.Kieu), 'trại, rương đủ bậc và kiểu');
let m = pairMin(D.SanBoss, D.SanBoss); ok(m[0] >= 180, 'sân boss cách nhau >= 180', show(m)); m = pairMin(D.SanBoss, D.XuatPhat); ok(m[0] >= 200, "sân boss cách chỗ xuất phát >= 200", show(m)); m = pairMin(D.Trai, D.XuatPhat); ok(m[0] >= 45, 'trại cách chỗ xuất phát >= 45', show(m)); m = pairMin(D.Trai, D.Trai); ok(m[0] >= 50, 'trại không chồng nhau', show(m));
{ const avg = b => { const l = D.Trai.filter(d => d.Bac === b); return l.reduce((s, d) => s + Math.hypot(d.x, d.z), 0) / l.length; }; ok(avg(1) > avg(2) && avg(2) > avg(3), 'bậc trại tăng dần vào giữa', [1, 2, 3].map(b => avg(b).toFixed(0)).join(' > ')); }
{ const far = [0]; for (let x = -1500; x <= 1500; x += 50) for (let z = -1500; z <= 1500; z += 50) { const d = Math.min(...D.TruChuong.map(t => dxz(t, { x, z }))); if (d > far[0]) { far[0] = d; far[1] = '(' + x + ', ' + z + ')'; } } ok(far[0] <= 900, "mỗi chỗ tới trụ chuông gần nhất <= 900", 'xa nhất ' + far[0].toFixed(0) + ' ở ' + far[1]); }

// ===== 7. quái, vũ khí, đồ vật =====
const span = m => { const l = all(m, p => p.p && p.tr < 1).map(p => { const ax = [0, 1, 2].map(j => colm(p.R, j)); return [p, [0, 1, 2].map(i => ax.reduce((s, a, j) => s + Math.abs(a[i]) * p.s[j] / 2, 0))]; }); return [0, 1, 2].map(i => [Math.min(...l.map(([p, e]) => p.p[i] - e[i])), Math.max(...l.map(([p, e]) => p.p[i] + e[i]))]); }, f1 = v => v.toFixed(1);
const NG = ['Than', 'Dau', 'TayTrai', 'TayPhai', 'ChanTrai', 'ChanPhai', 'VuKhi'], CHO = ['Than', 'Dau', 'ChanTT', 'ChanTP', 'ChanST', 'ChanSP', 'Duoi'];
for (const [n, bp] of [['LinhDaoNgu', NG], ['XaThu', NG], ['ChoTro', CHO]]) { const q = kid(kid(tree, 'Quai'), n), s = span(q), c = all(q, p => p.p).length; ok(q && bp.every(b => kid(kid(q, b), 'Khop')) && c <= 28 + bp.length && Math.abs(s[1][0]) < 0.12, `Quai.${n}: đủ bộ phận, chân ở y = 0`, `${c - bp.length} khối + ${bp.length} Khop, cao ${f1(s[1][1])}, dài ${f1(s[2][1] - s[2][0])}`); }
for (const n of ['GuomDai', 'RiuLon', 'GiaoDai']) { const q = kid(kid(tree, 'VuKhiMoi'), n), s = q && span(q); ok(q && kid(q, 'Cam'), `VuKhiMoi.${n} có Cam`, s && `dài ${f1(s[1][1] - s[1][0])}, đầu ở ${f1(s[1][1])}`); }
for (const n of ['TruChuong', 'Ruong', 'TuiSang', 'DoRoi', 'NhaNguyen']) { const q = kid(kid(tree, 'DoVat'), n), g = kid(q, 'Goc'), s = q && span(q); ok(g && Math.abs(g.p[1]) < 0.01 && q.primary === g.ref && (n !== 'Ruong' || kid(kid(q, 'Nap'), 'Khop')), `DoVat.${n} có Goc làm PrimaryPart`, s && `${all(q, p => p.p).length} khối, ${all(q, p => /Light$/.test(p.cls)).length} đèn, cao ${f1(s[1][1])}, rộng ${f1(s[0][1] - s[0][0])} x ${f1(s[2][1] - s[2][0])}`); }
console.log(bad ? `\n${bad} mục HỎNG` : '\nTẤT CẢ ĐẠT'); process.exit(bad ? 1 : 0);
