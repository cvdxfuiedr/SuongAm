// Kiểm chỗ đặt hầm mộ, lò rèn (src/shared/DiaDiemLogic.luau) và hình của chúng (art/DiaDiem.rbxm) trên map thật (art/BanDo.rbxm). Không cần mở Studio.
// Chạy: node tests/dia-diem.mjs          Phần đọc file và hình học chép từ tests/ban-do.mjs
import fs from 'node:fs'; import path from 'node:path'; import { execFileSync } from 'node:child_process';
const root = path.resolve(import.meta.dirname, '..'), tmp = path.join(root, 'tmp', 'dia-diem'); fs.mkdirSync(tmp, { recursive: true });
let bad = 0; const ok = (c, name, more = '') => { if (!c) bad++; console.log(`${c ? 'ĐẠT ' : 'HỎNG'}  ${name}${more ? '  ' + more : ''}`); };
const list = l => l.slice(0, 8).join('; ') + (l.length > 8 ? ` ... (+${l.length - 8})` : '');

// ===== đọc file =====
const pj = path.join(tmp, 'kiem.project.json'), xmlFile = path.join(tmp, 'kiem.rbxmx');
fs.writeFileSync(pj, JSON.stringify({ name: 'Kiem', tree: { $className: 'Folder', ...Object.fromEntries(['BanDo', 'DiaDiem'].map(n => [n, { $path: path.join(root, 'art', n + '.rbxm') }])) } }));
execFileSync('D:\\tools\\rojo\\rojo.exe', ['build', pj, '-o', xmlFile], { stdio: 'pipe' });
function attrs(b64) { const b = Buffer.from(b64, 'base64'), o = {}; if (b.length < 4) return o; let p = 4; for (let n = b.readUInt32LE(0); n--;) { const l = b.readUInt32LE(p), k = b.toString('utf8', p + 4, p + 4 + l); p += 4 + l; const t = b[p++]; if (t === 2) { const m = b.readUInt32LE(p); o[k] = b.toString('utf8', p + 4, p + 4 + m); p += 4 + m; } else if (t === 3) o[k] = !!b[p++]; else if (t === 5) { o[k] = b.readFloatLE(p); p += 4; } else if (t === 6) { o[k] = b.readDoubleLE(p); p += 8; } else break; } return o; }
function parse(xml) { const top = { kids: [] }, st = [top]; for (const m of xml.matchAll(/<Item class="(\w+)" referent="([^"]*)">\s*<Properties>([\s\S]*?)<\/Properties>|<\/Item>/g)) { if (!m[1]) { st.pop(); continue; }
  const P = m[3], g = (n, d) => P.match(new RegExp(`<\\w+ name="${n}">([\\s\\S]*?)</`))?.[1] ?? d, num = (s, k) => +s.match(new RegExp(`<${k}>([^<]*)<`))[1], blk = n => P.match(new RegExp(`<(\\w+) name="${n}">([\\s\\S]*?)</\\1>`))?.[2];
  const it = { cls: m[1], ref: m[2], name: g('Name', ''), kids: [], up: st.at(-1), attr: attrs((blk('AttributesSerialize') || '').replace(/<!\[CDATA\[|\]\]>|\s/g, '')), primary: g('PrimaryPart') }; const cf = blk('CFrame');
  if (cf && /Part$/.test(it.cls)) { it.p = ['X', 'Y', 'Z'].map(k => num(cf, k)); it.R = [0, 1, 2].map(i => [0, 1, 2].map(j => num(cf, `R${i}${j}`))); const s = blk('size') || blk('Size'); it.s = ['X', 'Y', 'Z'].map(k => num(s, k)); it.shape = it.cls === 'Part' ? +g('shape', 1) : 1; it.tr = +g('Transparency', 0); it.col = g('CanCollide', 'true') === 'true'; it.color = g('Color3uint8'); it.shadow = g('CastShadow', 'true') === 'true'; it.query = g('CanQuery', 'true') === 'true'; }
  it.up.kids.push(it); st.push(it); } return top.kids[0]; }
const tree = parse(fs.readFileSync(xmlFile, 'utf8')), kid = (n, k) => n?.kids.find(x => x.name === k), all = (n, f, o = []) => { for (const k of n?.kids || []) { if (f(k)) o.push(k); all(k, f, o); } return o; };
const BD = kid(tree, 'BanDo'), Moc = kid(BD, 'Moc'), Hinh = kid(BD, 'Hinh'), DD = kid(tree, 'DiaDiem'), full_name = p => (p.up?.up?.up ? p.up.name + '/' : '') + p.name + `(${p.p.map(Math.round)})`;
const parts = all(Hinh, p => p.p), every = all(BD, p => p.p);

// ===== hình học: mỗi khối là khối lồi {pháp tuyến, khoảng cách} trong toạ độ riêng =====
const dot = (a, b) => a[0] * b[0] + a[1] * b[1] + a[2] * b[2], sub = (a, b) => [a[0] - b[0], a[1] - b[1], a[2] - b[2]], colm = (R, j) => [R[0][j], R[1][j], R[2][j]], unit = v => { const l = Math.hypot(...v); return v.map(x => x / l); };
function shape(p) { const [x, y, z] = p.s.map(v => v / 2), ax = [0, 1, 2].map(j => colm(p.R, j)); let pl = [[[1, 0, 0], x], [[-1, 0, 0], x], [[0, 1, 0], y], [[0, -1, 0], y], [[0, 0, 1], z], [[0, 0, -1], z]];
  if (p.cls === 'WedgePart') { const n = unit([0, z, -y]); pl = [pl[0], pl[1], pl[3], pl[4], [n, 0]]; } if (p.cls === 'CornerWedgePart') pl = [pl[0], pl[3], pl[5], [unit([-y, x, 0]), 0], [unit([0, z, y]), 0]];
  if (p.shape === 2) { const r = Math.min(y, z); pl = [pl[0], pl[1]]; for (let k = 0; k < 16; k++) { const a = k * Math.PI / 8; pl.push([[0, Math.cos(a), Math.sin(a)], r]); } }
  p.pl = pl.map(([n, d]) => { const w = [0, 1, 2].map(i => ax[0][i] * n[0] + ax[1][i] * n[1] + ax[2][i] * n[2]); return [w, d + dot(w, p.p)]; }); p.ax = ax; p.h = p.shape === 2 ? [x, Math.min(y, z), Math.min(y, z)] : [x, y, z];
  p.ext = [0, 1, 2].map(i => Math.abs(ax[0][i]) * p.h[0] + Math.abs(ax[1][i]) * p.h[1] + Math.abs(ax[2][i]) * p.h[2]); return p; }
every.forEach(shape);
const line = (p, x, z, r = 0) => { let lo = -1e9, hi = 1e9; for (const [n, d] of p.pl) { const c = d - n[0] * x - n[2] * z + r * Math.hypot(n[0], n[2]); if (Math.abs(n[1]) < 1e-6) { if (c < 0) return null; } else if (n[1] > 0) hi = Math.min(hi, c / n[1]); else lo = Math.max(lo, c / n[1]); } return lo < hi ? [lo, hi] : null; };
const hash = (l, S) => { const m = new Map(); for (const p of l) for (let i = Math.floor((p.p[0] - p.ext[0] - 2) / S); i <= Math.floor((p.p[0] + p.ext[0] + 2) / S); i++) for (let k = Math.floor((p.p[2] - p.ext[2] - 2) / S); k <= Math.floor((p.p[2] + p.ext[2] + 2) / S); k++) { const h = i * 10007 + k; (m.get(h) || m.set(h, []).get(h)).push(p); } return (x, z) => m.get(Math.floor(x / S) * 10007 + Math.floor(z / S)) || []; };
const touch = (a, b, e) => { const t = sub(b.p, a.p); for (let i = 0; i < 3; i++) if (Math.abs(t[i]) > a.ext[i] + b.ext[i] + e) return false; const C = [...a.ax, ...b.ax]; for (const u of a.ax) for (const v of b.ax) { const c = [u[1] * v[2] - u[2] * v[1], u[2] * v[0] - u[0] * v[2], u[0] * v[1] - u[1] * v[0]]; if (Math.hypot(...c) > 1e-3) C.push(unit(c)); }
  const w = (p, n) => Math.abs(dot(p.ax[0], n)) * p.h[0] + Math.abs(dot(p.ax[1], n)) * p.h[1] + Math.abs(dot(p.ax[2], n)) * p.h[2]; return C.every(n => Math.abs(dot(t, n)) <= w(a, n) + w(b, n) + e); };

const S = 2, N0 = 150, solid = parts.filter(p => p.col); let cells; const cx = 0, cz = 700;
function grid(solid) { cells = new Map(); const near = hash(solid, 16); for (let i = -N0; i <= N0; i++) for (let k = -N0; k <= N0; k++) { const x = cx + i * S, z = cz + k * S, l = near(x, z), a = [], fat = []; for (const p of l) { const c = line(p, x, z); if (c) a.push(c); const f = line(p, x, z, 1.4); if (f) fat.push(f); } if (!a.length) continue;
  const tops = [...new Set(a.map(c => c[1]))].filter(h => !a.some(c => c[0] < h + 5 && c[1] > h + 0.01) && !fat.some(c => c[0] < h + 5.2 && c[1] > h + 2.4)).sort((p, q) => p - q).slice(0, 4); if (tops.length) cells.set((i + N0) * 400 + k + N0, tops); } }
const around = (key, h, up, out) => { const i = Math.floor(key / 400), k = key % 400; for (let a = -1; a <= 1; a++) for (let b = -1; b <= 1; b++) if (a || b) { const t = cells.get((i + a) * 400 + k + b); if (!t) continue; if (a && b && !(cells.get((i + a) * 400 + k) && cells.get(i * 400 + k + b))) continue; const c = Math.hypot(a, b) * S; t.forEach((g, l) => { if (up(g - h, c)) out(((i + a) * 400 + k + b) * 4 + l, c); }); } };
const keyOf = p => { let best = null; const i0 = Math.round((p.p[0] - cx) / S), k0 = Math.round((p.p[2] - cz) / S); for (let i = i0 - 1; i <= i0 + 1; i++) for (let k = k0 - 1; k <= k0 + 1; k++) (cells.get((i + N0) * 400 + k + N0) || []).forEach((h, l) => { const d = Math.abs(h - p.p[1]) * 3 + Math.hypot(i - (p.p[0] - cx) / S, k - (p.p[2] - cz) / S); if (Math.abs(h - p.p[1]) < 1.6 && (!best || d < best[0])) best = [d, ((i + N0) * 400 + k + N0) * 4 + l]; }); return best?.[1]; };
function flood(start, back) { const D = new Map([[start, 0]]), Q = [[start]]; for (let d = 0; d < Q.length; d++) for (const n of Q[d] || []) { if (D.get(n) < d * 0.5 - 0.5) continue; const key = n >> 2, h = cells.get(key)[n & 3], c0 = D.get(n); around(key, h, (dy, c) => (back ? -dy : dy) <= 2.1 * c / S * (c > S ? 0.8 : 1), (q, c) => { const nd = c0 + c; if (nd < (D.get(q) ?? 1e9) - 1e-6) { D.set(q, nd); const b = Math.round(nd * 2); (Q[b] ||= []).push(q); } }); } return D; }

// ===== chỗ đặt, đọc từ DiaDiemLogic =====
const src = fs.readFileSync(path.join(root, 'src/shared/DiaDiemLogic.luau'), 'utf8'), num = n => +src.match(new RegExp(`\\nD\\.${n} = ([\\d.]+)`))[1];
const table = n => [...src.match(new RegExp(`\\nD\\.${n} = \\{([\\s\\S]*?)\\n\\}`))[1].matchAll(/x = (-?\d+), z = (-?\d+), yaw = (\d+)/g)].map((m, i) => ({ n: n + (i + 1), x: +m[1], z: +m[2] + cz, yaw: +m[3] * Math.PI / 180 }));
const HAM = table('HAM'), LO = table('LO'), SAN = num('SAN'), SAN_R = num('SAN_R'), D2 = (a, b) => Math.hypot(a.x - b.x, a.z - b.z);
const mk = Moc.kids.map(k => ({ n: k.name, x: k.p[0], z: k.p[2], p: k.p })), G = re => mk.filter(k => re.test(k.n)), gan = (a, l) => l.reduce((m, b) => { const d = D2(a, b); return b !== a && d < m[0] ? [d, b.n] : m; }, [1e9]), show = m => `${m[0].toFixed(0)} (${m[1]})`;
const trai = G(/^Trai\d/), san = G(/^SanBoss/), xp = G(/^XuatPhat/), tru = G(/^TruChuong/), ruong = G(/^Ruong/), nha = G(/^NhaNguyen/);
for (const h of HAM) h.yard = { n: 'sân ' + h.n, x: h.x - Math.sin(h.yaw) * SAN, z: h.z - Math.cos(h.yaw) * SAN };
ok(HAM.length === 3 && LO.length >= 4, 'đủ 3 hầm và ít nhất 4 chỗ đặt lò', `${LO.length} chỗ`);

// ===== 1. hình =====
const NAMES = [...fs.readFileSync(path.join(root, 'src/shared/ArtNames.luau'), 'utf8').match(/A\.DIA_DIEM = \{([^}]*)\}/)[1].matchAll(/"(\w+)"/g)].map(m => m[1]);
const khoi = m => all(m, p => p.p && p.name !== 'Goc');
for (const n of NAMES) { const m = kid(DD, n), g = kid(m, 'Goc'), l = khoi(m).map(shape), top = Math.max(...l.map(p => p.p[1] + p.ext[1])), low = Math.min(...l.map(p => p.p[1] - p.ext[1])), lamps = all(m, k => /Light$/.test(k.cls)); ok(g && m.primary === g.ref && Math.abs(g.p[1]) < 0.01 && l.length <= 60 && low > -0.6 && lamps.length <= 1, `DiaDiem.${n}: có Goc làm PrimaryPart, tối đa 60 khối, 1 đèn`, `${l.length} khối, cao ${top.toFixed(1)}, đáy ${low.toFixed(1)}`); }
ok(['CanhTrai', 'CanhPhai', 'Xich'].every(n => khoi(kid(kid(DD, 'HamMo'), n)).length), 'cửa hầm có 2 cánh và xích để game mở');

// ===== 2. đặt vào map =====
const place = (name, at) => { const c = Math.cos(at.yaw), s = Math.sin(at.yaw), r = v => [c * v[0] + s * v[2], v[1], c * v[2] - s * v[0]]; return khoi(kid(DD, name)).map(p => { const o = r(p.p), C = [0, 1, 2].map(j => r(colm(p.R, j))); return shape({ ...p, name: at.n + '.' + p.name, p: [at.x + o[0], o[1], at.z + o[2]], R: [0, 1, 2].map(i => C.map(a => a[i])) }); }); };
const nhaMo = HAM.map(h => place('HamMo', h)), loRen = LO.map(l => place('LoRen', l)), dat = [...nhaMo, ...loRen];
const canh = parts.filter(p => p.tr < 1 && p.p[1] + p.ext[1] > 0.32), hit = []; // lớp mỏng dưới 0,3 là đất, đường mòn
for (const l of dat) for (const a of l) for (const b of canh) if (touch(a, b, -0.02)) hit.push(`${a.name} ~ ${full_name(b)}`);
ok(!hit.length, 'không đè lên cảnh nào của map', list(hit));
const nen = hash(solid, 16), gap = []; dat.forEach((l, i) => { const at = [...HAM, ...LO][i]; for (let u = -8; u <= 8; u += 2) for (let v = -8; v <= 8; v += 2) { const h = Math.max(-9, ...nen(at.x + u, at.z + v).map(p => line(p, at.x + u, at.z + v)?.[1] ?? -9)); if (Math.abs(h) > 0.3) gap.push(`${at.n} (${u}, ${v}) cao ${h.toFixed(1)}`); } }); ok(!gap.length, 'nền dưới chân phẳng, ở y = 0', list(gap));
const tron = (at, r, l, hi = 14) => l.filter(p => p.p[1] + p.ext[1] > 0.45 && [0, 30, 60, 90, 120, 150].some(a => { const c = Math.cos(a * Math.PI / 180), s = Math.sin(a * Math.PI / 180), h = [r * 0.966, hi / 2, r * 0.259]; return touch({ p: [at.x, 0.45 + hi / 2, at.z], ax: [[c, 0, s], [0, 1, 0], [-s, 0, c]], h, ext: [r, hi / 2, r] }, p, -0.05); })).map(p => at.n + ': ' + (p.up ? full_name(p) : p.name));
const chat = HAM.flatMap((h, i) => [...tron(h.yard, SAN_R, solid), ...tron(h.yard, SAN_R - 2, nhaMo[i].filter(p => p.col), 8)]); ok(!chat.length, `sân trước cửa hầm trống bán kính ${SAN_R}`, list(chat));
const duoi = LO.flatMap(l => tron({ n: 'trước ' + l.n, x: l.x - Math.sin(l.yaw) * 10.5, z: l.z - Math.cos(l.yaw) * 10.5 }, 5, solid)); ok(!duoi.length, 'trước lò rèn trống', list(duoi));

// ===== 3. khoảng cách =====
const mobs = fs.readFileSync(path.join(root, 'src/shared/MobConfig.luau'), 'utf8'), sight = Math.max(...[...mobs.matchAll(/\n\t\tsight = (\d+)/g)].map(m => +m[1])), wander = +mobs.match(/M\.WANDER = (\d+)/)[1];
for (const h of HAM) { const t = gan(h.yard, trai); ok(t[0] >= 85 && t[0] - SAN_R >= 62, `${h.n}: trại gần nhất đủ xa để không lôi cả trại`, `tâm sân tới trại ${show(t)}, mép sân ${(t[0] - SAN_R).toFixed(0)}, quái nhìn xa nhất ${sight}, đi dạo ${wander}`); }
for (const l of LO) { const t = gan(l, trai); ok(t[0] >= 47, `${l.n} không nằm trong trại`, show(t)); }
const lan = []; for (const [n, at, r] of [...HAM.flatMap(h => [[h.n, h, 10], [h.yard.n, h.yard, SAN_R]]), ...LO.map(l => [l.n, l, 8])]) { for (const s of san) if (Math.abs(at.x - s.x) < 80 + r && Math.abs(at.z - s.z + 10) < 75 + r) lan.push(`${n} ~ ${s.n}`); for (const [l, d] of [[tru, 8], [ruong, 5], [nha, 18], [xp, 20]]) { const g = gan(at, l); if (g[0] < d + r) lan.push(`${n} ~ ${show(g)}`); } }
ok(!lan.length, 'không lấn sân boss, trụ, rương, nhà nguyện, chỗ xuất phát', list(lan));
const hh = Math.min(...HAM.map(a => gan(a, HAM)[0])), hl = Math.min(...HAM.map(a => gan(a.yard, LO)[0])); ok(hh > 150 && hl > 45, 'hầm cách nhau, không sát lò', `hầm - hầm ${hh.toFixed(0)}, sân hầm - lò ${hl.toFixed(0)}`);

// ===== 4. đi lại: đặt đủ 3 hầm + 6 lò cùng lúc (nhiều hơn mọi ngày thật) =====
const goal = () => Object.fromEntries(mk.map(k => [k.n, keyOf(k)])), run = () => { const g = goal(); return xp.map(s => { const f = flood(g[s.n]); return Object.fromEntries(mk.map(k => [k.n, f.get(g[k.n])])); }); };
grid(solid); const truoc = run(); grid([...solid, ...dat.flat().filter(p => p.col)]); const sau = run(), dai = [], mat = []; let worst = [1]; truoc.forEach((t, i) => { for (const n in t) { if (sau[i][n] == null) mat.push(`${xp[i].n} -> ${n}`); else if (t[n] > 30) { const k = sau[i][n] / t[n]; if (k > worst[0]) worst = [k, xp[i].n, n]; if (k > 1.06) dai.push(`${xp[i].n} -> ${n} dài thêm ${((k - 1) * 100).toFixed(0)}%`); } } });
ok(!mat.length, 'đặt vào rồi vẫn tới được mọi mốc', list(mat)); ok(!dai.length, 'không chắn lối: đường nào cũng không dài thêm quá 6%', worst[1] ? `tệ nhất +${((worst[0] - 1) * 100).toFixed(1)}% (${worst[1]} -> ${worst[2]})` : '');
const toi = [], f1 = xp.map(s => flood(keyOf(s))), chan = (n, x, z) => { const k = keyOf({ p: [x, 0, z] }); f1.forEach((f, i) => { const d = k == null ? null : f.get(k), t = Math.hypot(x - xp[i].x, z - xp[i].z); if (d == null) toi.push(`${xp[i].n} không tới được ${n}`); else if (d / t > 1.45) toi.push(`${xp[i].n} -> ${n} vòng ${(d / t).toFixed(2)} lần`); }); };
for (const h of HAM) chan(h.yard.n, h.yard.x, h.yard.z), chan('cửa ' + h.n, h.x - Math.sin(h.yaw) * 10, h.z - Math.cos(h.yaw) * 10); for (const l of LO) chan(l.n, l.x - Math.sin(l.yaw) * 7, l.z - Math.cos(l.yaw) * 7); ok(!toi.length, 'từ mọi chỗ xuất phát đi thẳng tới được sân hầm, cửa hầm, trước lò', list(toi));
const kep = [], ve = flood(keyOf(san[0]), true); for (const [n] of f1[0]) if (!ve.has(n)) kep.push(n); ok(!kep.length, 'không tạo chỗ kẹt mới', `${f1[0].size} ô`);

// spec tính sương bằng toạ độ sân boss chép tay: phải khớp map
const spec = fs.readFileSync(path.join(root, 'tests/dia-diem.spec.luau'), 'utf8'), chep = [...spec.match(/local SITES = \{(.*)\}/)[1].matchAll(/x = (-?\d+), z = (-?\d+)/g)].map(m => [+m[1], +m[2]]); ok(san.every((s, i) => Math.abs(s.x - chep[i]?.[0]) < 0.6 && Math.abs(s.z - cz - chep[i]?.[1]) < 0.6), 'toạ độ sân boss trong tests/dia-diem.spec.luau khớp map');
console.log(bad ? `\n${bad} mục HỎNG` : '\nTẤT CẢ ĐẠT'); process.exit(bad ? 1 : 0);
