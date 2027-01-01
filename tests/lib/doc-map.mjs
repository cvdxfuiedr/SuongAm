// Đọc art/BanDoLon + CongTrinh, ráp theo bố cục một seed, dựng lưới đi bộ 2 stud. Dùng chung cho tests/map-lon.mjs, su-kien.mjs
import fs from 'node:fs'; import path from 'node:path'; import { execFileSync } from 'node:child_process';
export const root = path.resolve(import.meta.dirname, '..', '..'), tmp = path.join(root, 'tmp', 'map'); fs.mkdirSync(tmp, { recursive: true });
export const plans = seeds => JSON.parse(execFileSync('D:\\tools\\luau\\luau.exe', ['tools/bo-cuc-json.luau', '-a', ...seeds.map(String)], { cwd: root, encoding: 'utf8', maxBuffer: 1 << 28 }));
function attrs(b64) { const b = Buffer.from(b64, 'base64'), o = {}; if (b.length < 4) return o; let p = 4; for (let n = b.readUInt32LE(0); n--;) { const l = b.readUInt32LE(p), k = b.toString('utf8', p + 4, p + 4 + l); p += 4 + l; const t = b[p++]; if (t === 2) { const m = b.readUInt32LE(p); o[k] = b.toString('utf8', p + 4, p + 4 + m); p += 4 + m; } else if (t === 3) o[k] = !!b[p++]; else if (t === 5) { o[k] = b.readFloatLE(p); p += 4; } else if (t === 6) { o[k] = b.readDoubleLE(p); p += 8; } else break; } return o; }
export function load(names, tag = 'doc') {
  const pj = path.join(tmp, tag + '.project.json'), xml = path.join(tmp, tag + '.rbxmx'); fs.writeFileSync(pj, JSON.stringify({ name: 'Doc', tree: { $className: 'Folder', ...Object.fromEntries(names.map(n => [n, { $path: path.join(root, 'art', n + '.rbxm') }])) } })); execFileSync('D:\\tools\\rojo\\rojo.exe', ['build', pj, '-o', xml], { stdio: 'pipe' });
  const top = { kids: [] }, st = [top], num = (s, k) => +s.match(new RegExp(`<${k}>([^<]*)<`))[1];
  for (const m of fs.readFileSync(xml, 'utf8').matchAll(/<Item class="(\w+)" referent="[^"]*">\s*<Properties>([\s\S]*?)<\/Properties>|<\/Item>/g)) { if (!m[1]) { st.pop(); continue; } const x = m[2], it = { cls: m[1], kids: [], name: x.match(/<string name="Name">([^<]*)</)?.[1] ?? '', at: {}, up: st.at(-1) }; const a = x.match(/name="AttributesSerialize">([^<]*)</); if (a) it.at = attrs(a[1]);
    const cf = x.match(/<CoordinateFrame name="CFrame">([\s\S]*?)<\/CoordinateFrame>/), s = x.match(/<Vector3 name="[sS]ize">([\s\S]*?)<\/Vector3>/); if (cf && s) { it.p = ['X', 'Y', 'Z'].map(k => num(cf[1], k)); it.R = [0, 1, 2].map(i => [0, 1, 2].map(j => num(cf[1], `R${i}${j}`))); it.s = ['X', 'Y', 'Z'].map(k => num(s[1], k)); it.col = /name="CanCollide">true/.test(x); it.tr = +(x.match(/name="Transparency">([^<]*)</)?.[1] ?? 0); it.shape = +(x.match(/<token name="shape">(\d+)/i)?.[1] ?? 1); }
    st.at(-1).kids.push(it); st.push(it); }
  return top.kids[0];
}
export const kid = (it, n) => it?.kids.find(k => k.name === n); export function all(it, f, out = []) { for (const k of it?.kids || []) { if (f(k)) out.push(k); all(k, f, out); } return out; }
export const turn = yaw => { const c = Math.round(Math.cos(yaw * Math.PI / 180) * 1e9) / 1e9, s = Math.round(Math.sin(yaw * Math.PI / 180) * 1e9) / 1e9; return [[c, 0, s], [0, 1, 0], [-s, 0, c]]; };
const mul = (a, b) => a.map(r => [0, 1, 2].map(j => r[0] * b[0][j] + r[1] * b[1][j] + r[2] * b[2][j])), ap = (m, v) => m.map(r => r[0] * v[0] + r[1] * v[1] + r[2] * v[2]);
export const place = (p, at, R) => ({ ...p, p: ap(R, p.p).map((v, i) => v + at[i]), R: mul(R, p.R) });
export const ext = p => [0, 1, 2].map(i => [0, 1, 2].reduce((s, j) => s + Math.abs(p.R[i][j]) * p.s[j] / 2, 0));
export const base = n => n.replace(/_\d+$/, '').replace(/\d+[ab]?$/, '');
// khoảng [thấp, cao] mà đường thẳng đứng tại (x, z) xuyên qua khối, r = nới ngang ra. null = không chạm
export function line(p, x, z, r = 0) {
  const dx = x - p.p[0], dz = z - p.p[2], R = p.R; let lo = -1e9, hi = 1e9; const cut = (a, b, m) => { if (Math.abs(a) < 1e-7) return Math.abs(b) <= m; const t0 = (-m - b) / a, t1 = (m - b) / a; lo = Math.max(lo, Math.min(t0, t1)); hi = Math.min(hi, Math.max(t0, t1)); return lo < hi; };
  for (let j = 0; j < 3; j++) { const a = R[1][j], b = R[0][j] * dx + R[2][j] * dz, flat = Math.hypot(R[0][j], R[2][j]); if (!cut(a, b, p.s[j] / 2 + r * flat)) return null; }
  const half = (n, d) => { const a = n[0] * R[1][0] + n[1] * R[1][1] + n[2] * R[1][2], b = n[0] * (R[0][0] * dx + R[2][0] * dz) + n[1] * (R[0][1] * dx + R[2][1] * dz) + n[2] * (R[0][2] * dx + R[2][2] * dz) - d; if (Math.abs(a) < 1e-7) return b <= 0; const t = -b / a; if (a > 0) hi = Math.min(hi, t); else lo = Math.max(lo, t); return lo < hi; }; // n.p <= d
  if (p.cls === 'WedgePart') { const [, h, d] = p.s, L = Math.hypot(h, d); if (!half([0, d / L, -h / L], r * 0.6)) return null; }
  if (p.cls === 'CornerWedgePart') { const [w, h, d] = p.s, a = Math.hypot(h, d), b = Math.hypot(h, w); if (!half([0, d / a, h / a], r * 0.6) || !half([-h / b, w / b, 0], r * 0.6)) return null; }
  return [lo + p.p[1], hi + p.p[1]];
}
// ráp cả map theo bố cục. Trả về { parts, marks } toạ độ thế giới
export function assemble(tree, plan) {
  const bd = kid(tree, 'BanDoLon'), ct = kid(tree, 'CongTrinh'), hinh = kid(bd, 'Hinh'), C = kid(kid(bd, 'Moc'), 'TamBanDo').p, own = new Set(), parts = [], marks = kid(bd, 'Moc').kids.map(m => ({ ...m, kind: base(m.name) })), n = {};
  const add = (m, o) => { const k = base(m.name); n[k] = (n[k] || 0) + 1; marks.push({ ...m, name: k + n[k], kind: k, o }); };
  for (const o of plan.o) { if (o.loai === 'LauDai') { kid(kid(hinh, 'LauDai'), 'Moc').kids.forEach(m => add(m, o)); continue; } const src = kid(ct, `${o.loai}_${o.kieu}`), R = turn(o.yaw), at = [C[0] + o.x, 0, C[2] + o.z]; if (src.at.DatRieng) own.add(o.id); const moc = kid(src, 'Moc'); for (const p of all(src, p => p.p && p.up !== moc)) parts.push({ ...place(p, at, R), o }); for (const m of moc.kids) add(place(m, at, R), o); }
  for (const p of all(hinh, p => p.p)) if (!(p.up.name === 'Moc') && !own.has(p.name)) parts.push(p); return { parts, marks, C };
}
// lưới đi bộ: mỗi ô nhiều tầng. half = nửa cạnh vùng (stud), tâm (cx, cz)
// dat(x, z): độ cao đất (map có Terrain), bỏ trống = không có đất, chỉ có khối
export function walkGrid(solid, cx, cz, half, S = 2, dat = null) {
  const N = Math.floor(half / S), W = 2 * N + 1, mk = cap => ({ head: new Int32Array(W * W).fill(-1), next: new Int32Array(cap), lo: new Float32Array(cap), hi: new Float32Array(cap), n: 0, cap }), grow = l => { l.cap *= 2; for (const k of ['next', 'lo', 'hi']) { const a = new l[k].constructor(l.cap); a.set(l[k]); l[k] = a; } };
  const thin = mk(1 << 20), fat = mk(1 << 20), put = (l, c, a, b) => { if (l.n >= l.cap) grow(l); const i = l.n++; l.next[i] = l.head[c]; l.head[c] = i; l.lo[i] = a; l.hi[i] = b; };
  for (const p of solid) { const e = ext(p), i0 = Math.max(-N, Math.ceil((p.p[0] - e[0] - 1.4 - cx) / S)), i1 = Math.min(N, Math.floor((p.p[0] + e[0] + 1.4 - cx) / S)), k0 = Math.max(-N, Math.ceil((p.p[2] - e[2] - 1.4 - cz) / S)), k1 = Math.min(N, Math.floor((p.p[2] + e[2] + 1.4 - cz) / S)); for (let i = i0; i <= i1; i++) for (let k = k0; k <= k1; k++) { const x = cx + i * S, z = cz + k * S, c = (i + N) * W + k + N, a = line(p, x, z); if (a) put(thin, c, a[0], a[1]); const f = line(p, x, z, 1.4); if (f) put(fat, c, f[0], f[1]); } }
  if (dat) for (let i = -N; i <= N; i++) for (let k = -N; k <= N; k++) { const h = dat(cx + i * S, cz + k * S); put(thin, (i + N) * W + k + N, h - 60, h); }
  const start = new Int32Array(W * W + 1), tops = []; for (let c = 0; c < W * W; c++) { start[c] = tops.length; const l = []; for (let i = thin.head[c]; i >= 0; i = thin.next[i]) { const h = thin.hi[i]; let ok = !l.some(v => Math.abs(v - h) < 0.05); for (let j = thin.head[c]; ok && j >= 0; j = thin.next[j]) if (thin.lo[j] < h + 5 && thin.hi[j] > h + 0.01) ok = false; for (let j = fat.head[c]; ok && j >= 0; j = fat.next[j]) if (fat.lo[j] < h + 5.2 && fat.hi[j] > h + 2.4) ok = false; if (ok) l.push(h); } l.sort((a, b) => a - b); tops.push(...l); } start[W * W] = tops.length;
  const cell = new Int32Array(tops.length); for (let c = 0; c < W * W; c++) for (let i = start[c]; i < start[c + 1]; i++) cell[i] = c; const H = Float32Array.from(tops);
  const pos = q => [cx + (Math.floor(cell[q] / W) - N) * S, H[q], cz + (cell[q] % W - N) * S];
  const near = (x, y, z, r = 1, dy = 1.7) => { let best = -1, bd = 1e9; const i0 = Math.round((x - cx) / S), k0 = Math.round((z - cz) / S); for (let i = i0 - r; i <= i0 + r; i++) for (let k = k0 - r; k <= k0 + r; k++) { if (Math.abs(i) > N || Math.abs(k) > N) continue; const c = (i + N) * W + k + N; for (let q = start[c]; q < start[c + 1]; q++) { const d = Math.abs(H[q] - y) * 3 + Math.hypot(cx + i * S - x, cz + k * S - z); if (Math.abs(H[q] - y) < dy && d < bd) { bd = d; best = q; } } } return best; };
  const clearAt = (c, a, b) => { for (let j = thin.head[c]; j >= 0; j = thin.next[j]) if (thin.lo[j] < b && thin.hi[j] > a) return false; return true; }; // cột c trống từ a tới b
  // loang từ các điểm. up = bước lên cao nhất, back = đi ngược. Bước lên quá 2,1 (nhảy, trèo) thì phía trên đầu phải trống
  const flood = (from, { up = 2.1, back = false, stop } = {}) => { const D = new Int32Array(H.length).fill(-1); let Q = [].concat(from).filter(q => q >= 0); for (const q of Q) D[q] = 0; for (let d = 1; Q.length; d++) { const nx = []; for (const q of Q) { const c = cell[q], i = Math.floor(c / W), k = c % W; for (let s = 0; s < 4; s++) { const a = i + (s === 0) - (s === 1), b = k + (s === 2) - (s === 3); if (a < 0 || b < 0 || a >= W || b >= W) continue; const t = a * W + b; for (let w = start[t]; w < start[t + 1]; w++) { if (D[w] >= 0) continue; const dy = back ? H[q] - H[w] : H[w] - H[q]; if (dy > up) continue; const loC = back ? t : c, loH = Math.min(H[q], H[w]), hiH = Math.max(H[q], H[w]); if (dy > 2.1 && !clearAt(loC, loH + 0.1, hiH + 5)) continue; if (dy < -2.1 && !clearAt(back ? c : t, loH + 0.1, hiH + 4)) continue; if (stop && stop(w)) continue; D[w] = d; nx.push(w); } } } Q = nx; } return D; };
  return { H, cell, pos, near, flood, start, W, N, S };
}
