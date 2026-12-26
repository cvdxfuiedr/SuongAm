// Đồ nghề dựng hình cho tools/tao-map-lon.mjs: khung toạ độ, khối, tường có cửa, nền có lỗ, bậc thang, cây đá, đồ vặt.
// Khối nhỏ (nho) là trang trí: tắt va chạm, tia dò, bóng.
const D = Math.PI / 180, rgb = c => c.map(v => v / 255), r4 = v => Math.round(v * 1e4) / 1e4;
const mul = (a, b) => a.map(r => [0, 1, 2].map(j => r[0] * b[0][j] + r[1] * b[1][j] + r[2] * b[2][j]));
const ap = (m, v) => m.map(r => r[0] * v[0] + r[1] * v[1] + r[2] * v[2]);
export function rot(x = 0, y = 0, z = 0) { // CFrame.Angles(x, y, z), độ
  const [a, b, c] = [x * D, y * D, z * D], [ca, sa, cb, sb, cc, sc] = [Math.cos(a), Math.sin(a), Math.cos(b), Math.sin(b), Math.cos(c), Math.sin(c)];
  return [[cb * cc, -cb * sc, sb], [ca * sc + sa * sb * cc, ca * cc - sa * sb * sc, -sa * cb], [sa * sc - ca * sb * cc, sa * cc + ca * sb * sc, ca * cb]];
}
export const frame = (p, R) => ({ p, R, to: (x, y, z, yaw = 0, pitch = 0, roll = 0) => frame(ap(R, [x, y, z]).map((v, i) => v + p[i]), mul(R, rot(pitch, yaw, roll))) });
export const O = frame([0, 0, 0], rot());

export const GO = [74, 61, 52], GO_DAM = [52, 42, 38], GO_BAC = [92, 84, 76], DA = [96, 98, 106], DA_TOI = [68, 70, 79], DA_SANG = [120, 122, 128], REU = [62, 72, 60], SAT = [92, 97, 108], SAT_TOI = [50, 53, 62],
  DONG = [138, 112, 66], VAI = [70, 28, 34], VAI_XAM = [78, 76, 78], VAI_XANH = [40, 50, 66], LUA = [255, 128, 52], TOI = [18, 18, 23], XUONG = [150, 142, 124], NGOI = [46, 46, 56], TRO = [58, 54, 56], LANH = [120, 170, 210];

let seed = 1;
export const srand = s => { seed = s; }, rnd = () => (seed = seed * 16807 % 2147483647) / 2147483647, ri = (a, b) => a + rnd() * (b - a), pick = l => l[Math.floor(rnd() * l.length)];
export const shade = (c, k) => c.map(v => Math.max(0, Math.min(255, Math.round(v * k)))), vary = (c, k = 0.08) => shade(c, 1 + ri(-k, k));

export function part(f, size, pos, color, material = 'Slate', o = {}) { // pos = tâm khối
  const p = ap(f.R, pos).map((v, i) => r4(v + f.p[i])), R = mul(f.R, rot(...(o.rot || []))).map(r => r.map(r4)), small = o.nho;
  return { $className: o.cls || 'Part', $properties: { Size: size.map(r4), CFrame: { CFrame: { position: p, orientation: R } }, Color: rgb(color), Material: material, Anchored: true, CanCollide: o.collide ?? !small, CanQuery: o.query ?? !small,
    CanTouch: false, CastShadow: o.shadow ?? !small, Transparency: o.tr ?? 0, TopSurface: 'Smooth', BottomSurface: 'Smooth', ...(o.shape ? { Shape: o.shape } : {}) }, ...(o.kids || {}) };
}
export function group(cls = 'Model', props, attrs) { const g = { $className: cls, ...(props ? { $properties: props } : {}), ...(attrs ? { $attributes: attrs } : {}) }; let n = 0;
  Object.defineProperty(g, 'add', { value: (name, x) => (g[`${name}_${++n}`] = x) }); Object.defineProperty(g, 'sub', { value: (name, c, p, a) => g.add(name, group(c, p, a)) }); return g; }
// mốc: khối tàng hình, chân ở pos
export const mark = (f, pos, attrs, yaw = 0, size = [1, 1, 1]) => ({ ...part(f, size, pos, [255, 0, 255], 'SmoothPlastic', { nho: 1, tr: 1, rot: [0, yaw, 0] }), ...(attrs ? { $attributes: attrs } : {}) });

// khối theo chân: x, z = tâm, y = mặt dưới
export const box = (g, f, n, w, h, d, x, y, z, c, m = 'Slate', o = {}) => g.add(n, part(f, [w, h, d], [x, y + h / 2, z], c, m, o));
export const cyl = (g, f, n, d, h, x, y, z, c, m = 'Slate', o = {}) => g.add(n, part(f, [h, d, d], [x, y + h / 2, z], c, m, { shape: 'Cylinder', ...o, rot: [0, 0, 90] }));
export const wedge = (g, f, n, w, h, d, x, y, z, yaw, c, m = 'Slate', o = {}) => g.add(n, part(f.to(x, y + h / 2, z, yaw), [w, h, d], [0, 0, 0], c, m, { cls: 'WedgePart', ...o })); // thấp ở -Z, cao ở +Z (sau khi quay yaw)
// dốc đi lên: đầu thấp ở (x, z), đi theo hướng yaw (0 = về +Z), rộng w, dài run, cao rise. Có vạch bậc cho dễ nhìn
export function stairs(g, f, w, run, rise, x, y, z, yaw, c = DA, m = 'Cobblestone') {
  const a = yaw * D, k = f.to(x, y, z, yaw); g.add('Doc', part(k, [w, rise, run], [0, rise / 2, run / 2], c, m, { cls: 'WedgePart' }));
  const n = Math.max(3, Math.round(run / 6)), th = Math.atan2(rise, run) / D; for (let i = 1; i < n; i++) g.add('Bac', part(k, [w - 0.4, 0.3, 0.9], [0, rise * i / n + 0.05, run * i / n], shade(c, 1.22), m, { nho: 1, rot: [-th, 0, 0] })); return a;
}
// chia chữ nhật [x0, z0, x1, z1] trừ các lỗ
export function cut(rect, holes) { let out = [rect]; for (const h of holes) out = out.flatMap(r => { const a = Math.max(r[0], h[0]), b = Math.max(r[1], h[1]), c = Math.min(r[2], h[2]), d = Math.min(r[3], h[3]); if (a >= c || b >= d) return [r]; const l = [];
  if (r[1] < b) l.push([r[0], r[1], r[2], b]); if (d < r[3]) l.push([r[0], d, r[2], r[3]]); if (r[0] < a) l.push([r[0], b, a, d]); if (c < r[2]) l.push([c, b, r[2], d]); return l; }); return out; }
export const slab = (g, f, n, rect, top, thick, holes, c, m, o = {}) => cut(rect, holes).forEach(r => box(g, f, n, r[2] - r[0], thick, r[3] - r[1], (r[0] + r[2]) / 2, top - thick, (r[1] + r[3]) / 2, o.vary ? vary(c, o.vary) : c, m, o));
// tường thẳng từ (x0, z0) tới (x1, z1) song song trục, cua: [vị trí giữa cửa tính từ đầu, rộng, cao, chân cửa]
export function wall(g, f, n, x0, z0, x1, z1, y, h, t, c, m = 'Brick', cua = []) {
  const L = Math.hypot(x1 - x0, z1 - z0), k = f.to(x0, y, z0, Math.atan2(-(z1 - z0), x1 - x0) / D); let at = 0;
  for (const [mid, w, dh, sill = 0] of [...cua].sort((a, b) => a[0] - b[0])) { const a = mid - w / 2; if (a > at) box(g, k, n, a - at, h, t, (at + a) / 2, 0, 0, c, m); if (dh + sill < h) box(g, k, n, w, h - dh - sill, t, mid, sill + dh, 0, c, m); if (sill > 0) box(g, k, n, w, sill, t, mid, 0, 0, c, m); at = mid + w / 2; }
  if (at < L) box(g, k, n, L - at, h, t, (at + L) / 2, 0, 0, c, m);
}
// phòng ngầm: lòng phòng rect, sàn ở y, cao h, cua: [cạnh 'n'|'s'|'w'|'e', toạ độ giữa cửa, rộng, cao]
export function room(g, f, rect, y, h, cua = [], c = DA_TOI, t = 4) { const [x0, z0, x1, z1] = rect, q = k => cua.filter(d => d[0] === k); slab(g, f, 'San', [x0 - t, z0 - t, x1 + t, z1 + t], y, 2, [], shade(c, 0.9), 'Cobblestone');
  wall(g, f, 'Vach', x0 - t, z0 - t / 2, x1 + t, z0 - t / 2, y, h, t, c, 'Brick', q('n').map(d => [d[1] - x0 + t, d[2], d[3]])); wall(g, f, 'Vach', x0 - t, z1 + t / 2, x1 + t, z1 + t / 2, y, h, t, c, 'Brick', q('s').map(d => [d[1] - x0 + t, d[2], d[3]]));
  wall(g, f, 'Vach', x0 - t / 2, z0, x0 - t / 2, z1, y, h, t, c, 'Brick', q('w').map(d => [d[1] - z0, d[2], d[3]])); wall(g, f, 'Vach', x1 + t / 2, z0, x1 + t / 2, z1, y, h, t, c, 'Brick', q('e').map(d => [d[1] - z0, d[2], d[3]])); }
export const light = (range, b = 1.6, c = [255, 150, 80]) => ({ $className: 'PointLight', $properties: { Color: rgb(c), Range: range, Brightness: b, Shadows: false } });
export const fireFx = size => ({ $className: 'Fire', $properties: { Size: size, Heat: 7, Color: rgb([255, 140, 60]), SecondaryColor: rgb([120, 40, 30]) } });
export function torch(g, f, x, y, z, range = 26, cold) { box(g, f, 'Duoc', 0.4, 2.4, 0.4, x, y, z, GO_DAM, 'Wood', { nho: 1 }); g.add('Lua', part(f, [0.7, 0.9, 0.7], [x, y + 2.7, z], cold ? LANH : LUA, 'Neon', { nho: 1, kids: { Den: light(range, 1.7, cold ? [140, 190, 230] : undefined), ...(cold ? {} : { Lua: fireFx(2) }) } })); }
export function campfire(g, f, x, z, s = 1) { for (let i = 0; i < 6; i++) { const a = i * 60 * D; g.add('Da', part(f, [1.5 * s, 1 * s, 1.2 * s], [x + Math.cos(a) * 2.2 * s, 0.4 * s, z + Math.sin(a) * 2.2 * s], vary(DA_TOI), 'Slate', { nho: 1, rot: [0, -i * 60 + 10, 0] })); }
  g.add('Cui', part(f, [4 * s, 0.7 * s, 0.7 * s], [x, 0.5 * s, z], GO_DAM, 'Wood', { nho: 1, rot: [0, 30, 0] })); g.add('Cui', part(f, [4 * s, 0.7 * s, 0.7 * s], [x, 0.7 * s, z], GO_DAM, 'Wood', { nho: 1, rot: [0, 110, 0] })); g.add('Than', part(f, [2 * s, 0.7 * s, 2 * s], [x, 0.8 * s, z], LUA, 'Neon', { nho: 1, kids: { Den: light(36 * s, 2), Lua: fireFx(6 * s) } })); }
// mái dốc hai bên, đòn nóc chạy dọc Z
export function gable(g, f, w, d, h, x, y, z, c = NGOI, m = 'Slate') { for (const s of [1, -1]) wedge(g, f, 'Mai', d, h, w / 2, x + s * w / 4, y, z, s > 0 ? -90 : 90, c, m); }
// chóp nhọn 4 mặt
export function spire(g, f, w, h, x, y, z, c = NGOI, m = 'Slate') { for (let i = 0; i < 4; i++) g.add('Chop', part(f.to(x, y + h / 2, z, i * 90), [w / 2, h, w / 2], [-w / 4, 0, w / 4], c, m, { cls: 'CornerWedgePart' })); }
// răng cưa trên đầu tường, từ (x0,z0) tới (x1,z1)
export function crenel(g, f, x0, z0, x1, z1, y, c = DA, gap = 6, s = [3, 2.6, 1.6]) { const L = Math.hypot(x1 - x0, z1 - z0), k = f.to(x0, y, z0, Math.atan2(-(z1 - z0), x1 - x0) / D), n = Math.floor(L / gap); for (let i = 0; i < n; i++) box(g, k, 'Rang', s[0], s[1], s[2], (i + 0.5) * L / n, 0, 0, vary(c, 0.05), 'Brick', { nho: 1, shadow: true }); }
export function tree(g, f, x, z, s = 1, kind = 'kho') { const k = f.to(x, 0, z, ri(0, 360)), h = 15 * s * ri(0.85, 1.25), c = vary(kind === 'tro' ? [38, 34, 36] : GO_DAM, 0.15);
  if (kind === 'thong') { cyl(g, k, 'Than', 1.5 * s, h * 0.5, 0, -0.3, 0, c, 'Wood'); [[9, 10, 0.25], [6, 9, 0.62]].forEach(([w, hh, at], i) => { const m = vary([34, 46, 40], 0.12); for (const e of [0, 180]) g.add('Tan', part(k.to(0, h * at + hh * s / 2, 0, i * 90 + e), [w * s, hh * s, w * s / 2], [0, 0, -w * s / 4], shade(m, e ? 0.9 : 1), 'Grass', { cls: 'WedgePart', nho: 1, shadow: true })); }); return; }
  g.add('Than', part(k, [1.7 * s, h, 1.6 * s], [0, h / 2 - 0.4, 0], c, 'Wood', { rot: [ri(-5, 5), 0, ri(-5, 5)] })); const n = kind === 'tro' ? 2 : 3; for (let i = 0; i < n; i++) { const L = ri(6, 9) * s, a = i * 360 / n + ri(-25, 25), t = ri(35, 60), y = h * ri(0.55, 0.92); g.add('Canh', part(k.to(0, y, 0, a, t), [0.7 * s, L, 0.7 * s], [0, L / 2 - 0.3, 0], c, 'Wood', { nho: 1, shadow: true })); }
  if (kind === 'reu') for (const e of [0, 1]) g.add('Reu', part(k.to(e * 2.6 * s - 1, h * (0.86 + e * 0.1), e * 2 * s - 1, e * 110), [6.4 * s, 3.4 * s, 5 * s], [0, 0, 0], vary([48, 56, 44], 0.12), 'Grass', { cls: 'WedgePart', nho: 1, shadow: true, rot: [ri(-14, 6), 0, ri(-10, 10)] })); }
export function rock(g, f, x, z, s = 1, c = DA_TOI, o = {}) { const w = ri(4, 7) * s, h = ri(3, 6) * s, d = ri(3.5, 6) * s; g.add('Da', part(f, [w, h, d], [x, h * 0.28, z], vary(c, 0.12), 'Slate', { rot: [ri(-16, 16), ri(0, 360), ri(-16, 16)], ...o })); }
export const crate = (g, f, x, z, s = 3, yaw = 0, y = 0) => { const k = f.to(x, y, z, yaw); box(g, k, 'Thung', s, s, s, 0, 0, 0, vary(GO, 0.1), 'WoodPlanks'); };
export const barrel = (g, f, x, z, y = 0) => cyl(g, f, 'ThungTron', 2.4, 3.2, x, y, z, vary(GO_DAM, 0.12), 'WoodPlanks');
export function tent(g, f, x, z, yaw, w = 11, d = 13, h = 9, c = VAI_XAM) { const k = f.to(x, 0, z, yaw), a = Math.atan2(h, w / 2) / D, L = Math.hypot(h, w / 2) + 0.6; for (const s of [1, -1]) g.add('Bat', part(k, [0.5, L, d], [s * w / 4, h / 2, 0], vary(c, 0.08), 'Fabric', { rot: [0, 0, s * (90 - a)] })); for (const e of [1, -1]) box(g, k, 'Coc', 0.5, h + 1.4, 0.5, 0, 0, e * (d / 2 + 0.2), GO_DAM, 'Wood', { nho: 1 }); box(g, k, 'Hau', w * 0.55, h * 0.6, 0.4, 0, 0, d / 2 - 1, shade(c, 0.6), 'Fabric', { nho: 1 }); }
export function grave(g, f, x, z, yaw = 0) { const k = f.to(x, 0, z, yaw, ri(-7, 7), ri(-7, 7)); if (rnd() < 0.35) { box(g, k, 'Bia', 0.7, 4.4, 0.6, 0, -0.4, 0, vary(DA), 'Slate', { nho: 1 }); box(g, k, 'Bia', 2.6, 0.7, 0.6, 0, 2.6, 0, vary(DA), 'Slate', { nho: 1 }); } else box(g, k, 'Bia', 2.2, ri(2.4, 3.6), 0.7, 0, -0.4, 0, vary(DA), 'Slate', { nho: 1 }); }
export function banner(g, f, x, z, yaw = 0, h = 12, c = VAI, y = 0) { const k = f.to(x, y, z, yaw); box(g, k, 'Can', 0.45, h, 0.45, 0, 0, 0, GO_DAM, 'Wood', { nho: 1 }); box(g, k, 'Xa', 3.4, 0.35, 0.35, 0, h - 0.8, 0, GO_DAM, 'Wood', { nho: 1 }); box(g, k, 'Co', 2.8, h * 0.5, 0.2, 0, h * 0.5 - 1, 0, vary(c, 0.1), 'Fabric', { nho: 1 }); }
export function fence(g, f, x0, z0, x1, z1, h = 3.4) { const L = Math.hypot(x1 - x0, z1 - z0), k = f.to(x0, 0, z0, Math.atan2(-(z1 - z0), x1 - x0) / D), n = Math.max(1, Math.round(L / 6)); for (let i = 0; i <= n; i++) box(g, k, 'Coc', 0.6, h * ri(0.85, 1.15), 0.6, i * L / n, -0.2, 0, vary(GO), 'Wood', { nho: 1 }); box(g, k, 'Ngang', L, 0.45, 0.3, L / 2, h * 0.6, 0, GO, 'Wood', { nho: 1 }); }
export function palisade(g, f, x0, z0, x1, z1, h = 9) { const L = Math.hypot(x1 - x0, z1 - z0), k = f.to(x0, 0, z0, Math.atan2(-(z1 - z0), x1 - x0) / D); box(g, k, 'Rao', L, h - 1, 1.2, L / 2, 0, 0, vary(GO_DAM, 0.1), 'WoodPlanks'); const n = Math.round(L / 3.4); for (let i = 0; i < n; i++) box(g, k, 'Coc', 1.2, h + ri(0, 1.6), 1.6, (i + 0.5) * L / n, 0, 0, vary(GO, 0.12), 'Wood', { nho: 1, shadow: true }); }
export function cart(g, f, x, z, yaw) { const k = f.to(x, 0, z, yaw, 0, 9); box(g, k, 'Xe', 6, 0.7, 10, 0, 2, 0, GO, 'WoodPlanks'); for (const s of [1, -1]) box(g, k, 'Xe', 0.4, 1.8, 10, s * 2.9, 2.6, 0, GO_DAM, 'WoodPlanks', { nho: 1 }); for (const s of [1, -1]) g.add('Banh', part(k, [0.6, 4, 4], [s * 3.4, 1.7, 2.4], GO_DAM, 'Wood', { nho: 1, shape: 'Cylinder' })); }
// nhà gỗ khung đá: cửa ở -Z, đi vào được
export function house(g, f, x, z, yaw, w, d, h, lit, ruin) { const k = f.to(x, 0, z, yaw), c = vary([84, 78, 74], 0.1); box(g, k, 'Nen', w + 1, 0.6, d + 1, 0, 0, 0, DA_TOI, 'Cobblestone'); wall(g, k, 'Tuong', -w / 2, -d / 2, w / 2, -d / 2, 0.6, h, 1, c, 'Brick', [[w / 2, 5, 8]]); wall(g, k, 'Tuong', -w / 2, d / 2, w / 2, d / 2, 0.6, ruin ? h * 0.55 : h, 1, c, 'Brick');
  wall(g, k, 'Tuong', -w / 2 + 0.5, -d / 2 + 0.5, -w / 2 + 0.5, d / 2 - 0.5, 0.6, h, 1, c, 'Brick'); wall(g, k, 'Tuong', w / 2 - 0.5, -d / 2 + 0.5, w / 2 - 0.5, d / 2 - 0.5, 0.6, ruin ? h * 0.35 : h, 1, c, 'Brick'); for (const [a, b] of [[-1, -1], [1, -1], [-1, 1]]) box(g, k, 'Cot', 1.4, h + 0.4, 1.4, a * w / 2, 0.6, b * d / 2, GO_DAM, 'Wood', { nho: 1 });
  if (!ruin) gable(g, k, w + 3, d + 2.4, h * 0.75, 0, h + 0.6, 0); else { g.add('Xa', part(k, [0.8, 0.8, d], [-w / 5, h + 0.4, 0], GO_DAM, 'Wood', { nho: 1, rot: [8, 6, 0] })); rock(g, k, w / 3, d / 4, 0.7, DA); }
  if (lit) torch(g, k, w / 2 - 1.6, 4.2, d / 2 - 1.6, 24); for (const s of [1, -1]) box(g, k, 'CuaSo', 0.2, 2.6, 2.2, s * (w / 2 + 0.05), 4, 0, lit ? [230, 150, 80] : TOI, lit ? 'Neon' : 'SmoothPlastic', { nho: 1 }); }
export function column(g, f, x, z, h, d = 3.2, c = DA, broken) { box(g, f, 'De', d + 1.2, 1, d + 1.2, x, 0, z, c, 'Slate'); cyl(g, f, 'Cot', d, h, x, 0.8, z, vary(c), 'Slate'); if (broken) g.add('Vo', part(f, [d * 0.8, d * 0.9, d * 0.8], [x + d, d * 0.3, z + d * 0.7], vary(c), 'Slate', { nho: 1, rot: [20, 30, 15] })); else box(g, f, 'Dau', d + 1.2, 1, d + 1.2, x, h + 0.7, z, c, 'Slate', { nho: 1, shadow: true }); }
