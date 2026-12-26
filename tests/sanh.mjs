// Kiểm sảnh, xe lái buôn (art/Sanh, DoVatMoi) và chỗ đặt trại nghỉ trước 3 sân boss. Không cần mở Studio.
// Chạy: node tests/sanh.mjs
import fs from 'node:fs'; import path from 'node:path'; import { execFileSync } from 'node:child_process';
const root = path.resolve(import.meta.dirname, '..'), tmp = path.join(root, 'tmp', 'sanh'); fs.mkdirSync(tmp, { recursive: true });
let bad = 0; const ok = (c, name, more = '') => { if (!c) bad++; console.log(`${c ? 'ĐẠT ' : 'HỎNG'}  ${name}${more ? '  ' + more : ''}`); };
const list = l => l.slice(0, 8).join('; ') + (l.length > 8 ? ` ... (+${l.length - 8})` : '');

// ===== đọc file (cùng cách với ban-do.mjs) =====
const names = ['Sanh', 'DoVatMoi', 'DoVat', 'BanDo', 'SanDau'], pj = path.join(tmp, 'kiem.project.json'), xmlFile = path.join(tmp, 'kiem.rbxmx');
fs.writeFileSync(pj, JSON.stringify({ name: 'Kiem', tree: { $className: 'Folder', ...Object.fromEntries(names.map(n => [n, { $path: path.join(root, 'art', (n === 'BanDo' ? 'BanDoLon' : n) + '.rbxm') }])) } }));
execFileSync('D:\\tools\\rojo\\rojo.exe', ['build', pj, '-o', xmlFile], { stdio: 'pipe' });
function attrs(b64) { const b = Buffer.from(b64, 'base64'), o = {}; if (b.length < 4) return o; let p = 4; for (let n = b.readUInt32LE(0); n--;) { const l = b.readUInt32LE(p), k = b.toString('utf8', p + 4, p + 4 + l); p += 4 + l; const t = b[p++]; if (t === 2) { const m = b.readUInt32LE(p); o[k] = b.toString('utf8', p + 4, p + 4 + m); p += 4 + m; } else if (t === 3) o[k] = !!b[p++]; else if (t === 5) { o[k] = b.readFloatLE(p); p += 4; } else if (t === 6) { o[k] = b.readDoubleLE(p); p += 8; } else break; } return o; }
function parse(xml) { const top = { kids: [] }, st = [top]; for (const m of xml.matchAll(/<Item class="(\w+)" referent="([^"]*)">\s*<Properties>([\s\S]*?)<\/Properties>|<\/Item>/g)) { if (!m[1]) { st.pop(); continue; }
  const P = m[3], g = (n, d) => P.match(new RegExp(`<\\w+ name="${n}">([\\s\\S]*?)</`))?.[1] ?? d, num = (s, k) => +s.match(new RegExp(`<${k}>([^<]*)<`))[1], blk = n => P.match(new RegExp(`<(\\w+) name="${n}">([\\s\\S]*?)</\\1>`))?.[2];
  const it = { cls: m[1], ref: m[2], name: g('Name', ''), kids: [], up: st.at(-1), attr: attrs((blk('AttributesSerialize') || '').replace(/<!\[CDATA\[|\]\]>|\s/g, '')), primary: g('PrimaryPart') }; const cf = blk('CFrame');
  if (cf && /Part$/.test(it.cls)) { it.p = ['X', 'Y', 'Z'].map(k => num(cf, k)); it.R = [0, 1, 2].map(i => [0, 1, 2].map(j => num(cf, `R${i}${j}`))); const s = blk('size') || blk('Size'); it.s = ['X', 'Y', 'Z'].map(k => num(s, k)); it.shape = it.cls === 'Part' ? +g('shape', 1) : 1; it.tr = +g('Transparency', 0); it.col = g('CanCollide', 'true') === 'true'; it.color = g('Color3uint8'); it.shadow = g('CastShadow', 'true') === 'true'; it.query = g('CanQuery', 'true') === 'true'; }
  it.up.kids.push(it); st.push(it); } return top.kids[0]; }
const tree = parse(fs.readFileSync(xmlFile, 'utf8')), kid = (n, k) => n?.kids.find(x => x.name === k), all = (n, f, o = []) => { for (const k of n?.kids || []) { if (f(k)) o.push(k); all(k, f, o); } return o; };
const ten = p => p.up.name + '/' + p.name + `(${p.p.map(Math.round)})`;
const dot = (a, b) => a[0] * b[0] + a[1] * b[1] + a[2] * b[2], sub = (a, b) => [a[0] - b[0], a[1] - b[1], a[2] - b[2]], colm = (R, j) => [R[0][j], R[1][j], R[2][j]], unit = v => { const l = Math.hypot(...v); return v.map(x => x / l); };
function shape(p) { const [x, y, z] = p.s.map(v => v / 2), ax = [0, 1, 2].map(j => colm(p.R, j)); let pl = [[[1, 0, 0], x], [[-1, 0, 0], x], [[0, 1, 0], y], [[0, -1, 0], y], [[0, 0, 1], z], [[0, 0, -1], z]];
  if (p.cls === 'WedgePart') { const n = unit([0, z, -y]); pl = [pl[0], pl[1], pl[3], pl[4], [n, 0]]; } if (p.cls === 'CornerWedgePart') pl = [pl[0], pl[3], pl[5], [unit([-y, x, 0]), 0], [unit([0, z, y]), 0]];
  if (p.shape === 2) { const r = Math.min(y, z); pl = [pl[0], pl[1]]; for (let k = 0; k < 16; k++) { const a = k * Math.PI / 8; pl.push([[0, Math.cos(a), Math.sin(a)], r]); } }
  p.pl = pl.map(([n, d]) => { const w = [0, 1, 2].map(i => ax[0][i] * n[0] + ax[1][i] * n[1] + ax[2][i] * n[2]); return [w, d + dot(w, p.p)]; }); p.ax = ax; p.h = p.shape === 2 ? [x, Math.min(y, z), Math.min(y, z)] : [x, y, z];
  p.ext = [0, 1, 2].map(i => Math.abs(ax[0][i]) * p.h[0] + Math.abs(ax[1][i]) * p.h[1] + Math.abs(ax[2][i]) * p.h[2]); return p; }
const line = (p, x, z, r = 0) => { let lo = -1e9, hi = 1e9; for (const [n, d] of p.pl) { const c = d - n[0] * x - n[2] * z + r * Math.hypot(n[0], n[2]); if (Math.abs(n[1]) < 1e-6) { if (c < 0) return null; } else if (n[1] > 0) hi = Math.min(hi, c / n[1]); else lo = Math.max(lo, c / n[1]); } return lo < hi ? [lo, hi] : null; };
const touch = (a, b, e) => { const t = sub(b.p, a.p); for (let i = 0; i < 3; i++) if (Math.abs(t[i]) > a.ext[i] + b.ext[i] + e) return false; const C = [...a.ax, ...b.ax]; for (const u of a.ax) for (const v of b.ax) { const c = [u[1] * v[2] - u[2] * v[1], u[2] * v[0] - u[0] * v[2], u[0] * v[1] - u[1] * v[0]]; if (Math.hypot(...c) > 1e-3) C.push(unit(c)); }
  const w = (p, n) => Math.abs(dot(p.ax[0], n)) * p.h[0] + Math.abs(dot(p.ax[1], n)) * p.h[1] + Math.abs(dot(p.ax[2], n)) * p.h[2]; return C.every(n => Math.abs(dot(t, n)) <= w(a, n) + w(b, n) + e); };
// hộp đứng, quay theo trục đứng: tâm đáy (x, y, z)
const hop = (x, y, z, w, h, d, yaw = 0) => { const c = Math.cos(yaw), s = Math.sin(yaw); return { p: [x, y + h / 2, z], ax: [[c, 0, -s], [0, 1, 0], [s, 0, c]], h: [w / 2, h / 2, d / 2], ext: [Math.abs(c) * w / 2 + Math.abs(s) * d / 2, h / 2, Math.abs(s) * w / 2 + Math.abs(c) * d / 2] }; };

// ===== 1. sảnh =====
const art = fs.readFileSync(path.join(root, 'src/shared/ArtNames.luau'), 'utf8'), need = [...art.match(/A\.SANH = \{([^}]*)\}/)[1].matchAll(/"(\w+)"/g)].map(m => m[1]);
const S = kid(tree, 'Sanh'), moc = kid(S, 'Moc'), hinh = kid(S, 'Hinh'), mk = Object.fromEntries((moc?.kids || []).map(k => [k.name, k])), parts = all(hinh, p => p.p).map(shape), lights = all(hinh, k => /Light$/.test(k.cls));
ok(moc && hinh && need.every(n => mk[n]), 'Sanh có Moc + Hinh, đủ mốc', need.filter(n => !mk[n]).join(' '));
ok(mk.TamSanh.p[0] === 0 && mk.TamSanh.p[2] === -900 && Object.values(mk).every(k => k.p[1] === 0 && k.tr >= 1 && !k.col), 'tâm ở (0, 0, -900), mốc nằm trên mặt sân, tàng hình');
ok(parts.length < 450, 'dưới 450 khối', `${parts.length} khối, va chạm ${parts.filter(p => p.col).length}, có bóng ${parts.filter(p => p.shadow && p.tr < 1).length}`); ok(lights.length <= 25, 'đèn <= 25', String(lights.length));
const solid = parts.filter(p => p.col), top = (x, z, l = solid) => { let h = -1e9; for (const p of l) { const c = line(p, x, z); if (c && c[1] < 3 && c[1] > h) h = c[1]; } return h; };
const free = (l, b) => l.filter(p => p.p[1] + p.ext[1] > b.p[1] - b.h[1] + 0.35 && touch(b, p, -0.05)).map(ten);
let hit = []; for (const [x, z] of [[-5, 26], [0, 26], [5, 26], [-5, 31], [0, 31], [5, 31]]) hit.push(...free(solid, hop(x, 0, z - 900, 4, 8, 4))); ok(!hit.length, 'chỗ vào sảnh trống (6 người)', list(hit));
hit = free(solid, hop(0, 0, -927, 13, 10, 13)); ok(!hit.length, 'trong vòng cổng trống', list(hit)); hit = free(solid, hop(0, 0, -900, 7, 10, 50)); ok(!hit.length, 'đường từ chỗ vào tới cổng thẳng, không vướng', list(hit));
hit = [...free(solid, hop(-16.5, 0, -904, 4, 8, 6)), ...free(solid, hop(16.5, 0, -898, 4, 8, 6)), ...free(solid, hop(9, 0, -887.6, 3.4, 8, 3.4))]; ok(!hit.length, 'đứng được trước lò kính, người rơm, bia đá', list(hit));
ok([[0, 0], [-19, -4], [20, 8], [13, 12], [0, -27]].every(([x, z]) => Math.abs(top(x, z - 900) - 0) < 0.6), 'mặt sân y = 0');
ok(kid(kid(hinh, Object.keys(Object.fromEntries(hinh.kids.map(k => [k.name, 1]))).find(n => /^Bia/.test(n))), 'MatBia'), 'có MatBia để vẽ kỷ lục');
{ const w = 47, esc = []; for (let i = -44; i <= 44; i += 2) for (const [x, z] of [[-w + 1.8, i], [w - 1.8, i], [i, 51.2], [i, -43.4]]) if (!solid.some(p => { const c = line(p, x, z - 900); return c && c[0] <= 2 && c[1] >= 20; })) esc.push([x, z].join(',')); ok(!esc.length, 'tường kín 4 phía', list(esc)); }
const nen = parts.find(p => p.s[0] >= 100), vis = parts.filter(p => p.tr < 1 && !/^NhaTho/.test(p.up.name)), joined = new Set([nen]), q = [nen]; while (q.length) { const a = q.pop(); for (const b of vis) if (!joined.has(b) && touch(a, b, 0.15)) { joined.add(b); q.push(b); } } const fly = vis.filter(p => !joined.has(p)); ok(!fly.length, 'không khối nào lơ lửng', list(fly.map(ten)));

// ===== 2. xe lái buôn =====
const xe = kid(kid(tree, 'DoVatMoi'), 'XeHang'), goc = kid(xe, 'Goc'), xp = all(xe, p => p.p && p.tr < 1).map(shape), ex = i => [Math.min(...xp.map(p => p.p[i] - p.ext[i])), Math.max(...xp.map(p => p.p[i] + p.ext[i]))];
ok(goc && xe.primary === goc.ref && Math.abs(ex(1)[0]) < 0.12, 'XeHang có Goc làm PrimaryPart, chân ở y = 0', `${xp.length} khối, rộng ${ex(0).map(v => v.toFixed(1))}, cao ${ex(1)[1].toFixed(1)}, sâu ${ex(2).map(v => v.toFixed(1))}`); ok(!xp.some(p => p.col && p.p[2] < -3.4), 'phía trước quầy trống');

// ===== 3. trại nghỉ trước cổng từng sân =====
const cfg = fs.readFileSync(path.join(root, 'src/shared/RunConfig.luau'), 'utf8'), so = (n, k) => +cfg.match(new RegExp(`\\b${n} = \\{[^}]*\\b${k} = (-?[\\d.]+)`))[1], TRU = [so('TRU', 'x'), so('TRU', 'z'), so('TRU', 'yaw')], XE = [so('XE', 'x'), so('XE', 'z'), so('XE', 'yaw')], NG = [so('NGUOI', 'x'), so('NGUOI', 'z')];
const BD = kid(tree, 'BanDo'), Moc = kid(BD, 'Moc'), map = all(kid(BD, 'Hinh'), p => p.p).map(shape), sd = kid(tree, 'SanDau'), tam = kid(sd, 'TamSan'), giua = kid(Moc, 'TamBanDo').p;
for (let i = 1; i <= 6; i++) {
  const s = kid(Moc, 'SanBoss' + i), yaw = Math.round(Math.atan2(giua[0] - s.p[0], giua[2] - s.p[2]) / (Math.PI / 2)) * Math.PI / 2, c = Math.cos(yaw), n = Math.sin(yaw), r = v => [c * v[0] + n * v[2], v[1], c * v[2] - n * v[0]];
  const san = all(sd, p => p.p).map(p => { const o = r(sub(p.p, tam.p)), C = [0, 1, 2].map(j => r(colm(p.R, j))); return shape({ ...p, p: s.p.map((v, k) => v + o[k]), R: [0, 1, 2].map(k => C.map(v => v[k])) }); });
  const w = (x, z) => { const v = r([x, 0, z]); return [s.p[0] + v[0], s.p[2] + v[2]]; }, moi = [...map, ...san].filter(p => p.tr < 1 || p.col), cao = (x, z) => { const [a, b] = w(x, z); let h = -1e9; for (const p of moi) { const l = p.col && line(p, a, b); if (l && l[1] < 6 && l[1] > h) h = l[1]; } return h; };
  const pts = []; const o = (t, x0, x1, z0, z1) => { const a = t[2] * Math.PI / 180; for (const x of [x0, 0, x1]) for (const z of [z0, 0, z1]) pts.push([t[0] + Math.cos(a) * x + Math.sin(a) * z, t[1] - Math.sin(a) * x + Math.cos(a) * z]); };
  o(XE, -7, 7, -6, 4); o(TRU, -5, 5, -5, 5); for (let k = 0; k < 6; k++) pts.push([NG[0] + (k % 3 - 1) * 4, NG[1] + Math.floor(k / 3) * 4]);
  const hs = pts.map(p => cao(...p)), lo = Math.min(...hs), hi = Math.max(...hs); ok(hi - lo < 0.45, `SanBoss${i}: đất trại phẳng`, `cao ${lo.toFixed(2)}..${hi.toFixed(2)}`);
  const at = (t, w0, h, d, dx = 0, dz = 0) => { const a = t[2] * Math.PI / 180, [x, z] = w(t[0] + Math.cos(a) * dx + Math.sin(a) * dz, t[1] - Math.sin(a) * dx + Math.cos(a) * dz); return hop(x, hi + 0.1, z, w0, h, d, yaw + a); };
  const vuong = [...free(moi, at(XE, 17, 11, 9, 0.5, 0.3)).map(v => 'xe: ' + v), ...free(moi, at(TRU, 10, 15, 10)).map(v => 'trụ: ' + v), ...free(moi, at([NG[0], NG[1], 0], 14, 9, 9, 0, 2)).map(v => 'người: ' + v)]; ok(!vuong.length, `SanBoss${i}: xe, trụ, chỗ đứng không vướng cảnh và sân`, list(vuong));
}
console.log(bad ? `\n${bad} mục HỎNG` : '\nTẤT CẢ ĐẠT'); process.exit(bad ? 1 : 0);
