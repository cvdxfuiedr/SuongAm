// Dựng Map 1 "Thành Chuông Câm": art/Map1_BanDo.rbxm (bản khối thô để chốt bố cục). Kế hoạch: docs/ke-hoach-6-map.md
// Chạy: node tools/tao-map1.mjs      File đã có thì BỎ QUA. Thêm --lam-lai thì GHI ĐÈ, mất hết đồ sửa tay trong Studio.
// Xem ảnh không cần Studio, Blender: node tools/xem-map1.mjs
import fs from 'node:fs'; import path from 'node:path'; import { execFileSync } from 'node:child_process'; import { fileURLToPath } from 'node:url';
const root = path.resolve(import.meta.dirname, '..'), tmp = path.join(root, 'tmp', 'map1'), out = path.join(root, 'art', 'Map1_BanDo.rbxm');

// ===== công cụ =====
let seed = 20261226; export const rnd = () => { seed = (seed + 0x6D2B79F5) | 0; let t = Math.imul(seed ^ (seed >>> 15), 1 | seed); t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t; return ((t ^ (t >>> 14)) >>> 0) / 4294967296; };
const r = (a, b) => a + rnd() * (b - a), pick = l => l[Math.floor(rnd() * l.length)], D = Math.PI / 180;
const mul = (a, b) => a.map(q => [0, 1, 2].map(j => q[0] * b[0][j] + q[1] * b[1][j] + q[2] * b[2][j])), ap = (m, v) => m.map(q => q[0] * v[0] + q[1] * v[1] + q[2] * v[2]);
const rot = (x = 0, y = 0, z = 0) => { const [a, b, c] = [x * D, y * D, z * D], [ca, sa, cb, sb, cc, sc] = [Math.cos(a), Math.sin(a), Math.cos(b), Math.sin(b), Math.cos(c), Math.sin(c)]; return [[cb * cc, -cb * sc, sb], [ca * sc + sa * sb * cc, ca * cc - sa * sb * sc, -sa * cb], [sa * sc - ca * sb * cc, sa * cc + ca * sb * sc, ca * cb]]; };
const NANG = { Ground: 1.42, Grass: 1.38, Wood: 1.35, WoodPlanks: 1.3, Cobblestone: 1.12 }; // màu thật trong Studio tối hơn ảnh nháp, nâng theo vật liệu
export const parts = [], marks = [], lights = [];
let nhom = 'Dat', K = 1; // K: phóng to cả khu (toạ độ lẫn cỡ khối)
const phong = v => v.map(q => q * K);
// F: khung toạ độ đặt ở (x, y, z) xoay yaw. Mọi món đều dựng trong khung rồi đặt ra map
function F(x, y, z, yaw = 0, R0) {
  const R = R0 || rot(0, yaw, 0), at = v => ap(R, v).map((q, i) => q + [x, y, z][i]);
  const put = (cls, s, p, c, m, rr, o = {}) => { const j = o.deu ? 1 : r(0.93, 1.07); parts.push({ nhom, cls, shape: o.shape, s: phong(s), p: phong(at(p)), R: mul(R, rot(...(rr || []))), c: c.map(v => Math.max(0, Math.min(255, Math.round(v * j * (NANG[m] || 1))))), m, tr: o.tr || 0, va: o.va ?? true, bong: o.bong ?? Math.max(...s) > 2.5, sang: o.sang }); };
  return {
    at, R, b: (s, p, c, m, rr, o) => put('Part', s, p, c, m, rr, o), w: (s, p, c, m, rr, o) => put('WedgePart', s, p, c, m, rr, o),
    cy: (d, h, p, c, m, o) => put('Part', [h, d, d], p, c, m, [0, 0, 90], { ...o, shape: 'Cylinder' }), ball: (d, p, c, m, o) => put('Part', [d, d, d], p, c, m, [], { ...o, shape: 'Ball' }),
    // chóp nhọn 4 mặt: đáy w x d, cao h, p = giữa đáy
    chop: (w, h, d, p, c, m, o) => { for (let i = 0; i < 4; i++) { const [a, b] = i % 2 ? [d / 2, w / 2] : [w / 2, d / 2], q = ap(rot(0, i * 90, 0), [-a / 2, h / 2, b / 2]); put('CornerWedgePart', [a, h, b], [p[0] + q[0], p[1] + q[1], p[2] + q[2]], c, m, [0, i * 90, 0], o); } },
    // mái dốc hai bên, sống mái chạy dọc z. p = giữa đáy mái
    mai: (w, h, d, p, c, m, o) => { for (const k of [-1, 1]) put('WedgePart', [d, h, w / 2], [p[0] + k * w / 4, p[1] + h / 2, p[2]], c, m, [0, -90 * k, 0], o); },
    // ô cửa nhọn kiểu gothic ở mặt -z: khối tối + góc vuông xoay 45 độ
    cua: (w, h, p, c, o) => { put('Part', [w, h, 0.6], [p[0], p[1] + h / 2, p[2]], c, 'SmoothPlastic', [], { va: false, bong: false, deu: true, ...o }); put('Part', [w * 0.707, w * 0.707, 0.6], [p[0], p[1] + h, p[2]], c, 'SmoothPlastic', [0, 0, 45], { va: false, bong: false, deu: true, ...o }); },
    lua: (p, k = 1) => { put('Part', [1.6 * k, 2.4 * k, 1.6 * k], [p[0], p[1] + 1.2 * k, p[2]], LUA, 'Neon', [0, 45, 0], { va: false, bong: false, deu: true, sang: 1 }); lights.push({ p: phong(at([p[0], p[1] + 2.5 * k, p[2]])), k: 16 * k * K, c: [1, 0.55, 0.25] }); },
    moc: (ten, p, a = {}) => marks.push({ ten, p: phong(at(p)), R, a }),
  };
}
const DA = [[112, 114, 122], [102, 105, 114], [122, 122, 126]], DA_TOI = [76, 79, 90], NGOI = [56, 61, 76], NGOI_NAU = [92, 62, 54], GO = [78, 60, 47], GO_TOI = [50, 40, 34], VUA = [138, 130, 116], TRO = [82, 77, 73], CO = [98, 97, 72], DUONG = [106, 98, 88], CO_DO = [138, 32, 38], DONG = [158, 122, 66], DEN = [18, 18, 24], AM = [255, 176, 92], LUA = [255, 92, 20], THAN = [38, 34, 34];
const da = () => pick(DA);
const G = F(0, 0, 0), KT = 1.5; // map 2.400 x 2.400, thành và khu giữa vẽ theo số nhỏ rồi phóng KT

// ===== 1. ĐẤT, ĐƯỜNG =====
for (const x of [-1, 1]) for (const z of [-1, 1]) G.b([1400, 8, 1400], [x * 700, -4, z * 700], TRO, 'Ground', [], { deu: true });
let lop = 0; const tam = (w, d, x, z, yaw, c, m) => { lop = (lop + 1) % 6; G.b([w, 0.3, d], [x, 0.02 + lop * 0.03, z], c, m, [0, yaw, 0], { bong: false }); };
{ const cum = []; for (let i = 0; i < 900 && cum.length < 95; i++) { const x = r(-1150, 1150), z = r(-1150, 1150), q = r(45, 105); if (cum.some(e => Math.hypot(e[0] - x, e[1] - z) < (e[2] + q) * 1.25)) continue; cum.push([x, z, q]); const [c, m] = pick([[CO, 'Grass'], [[80, 84, 62], 'Grass'], [[92, 86, 78], 'Ground'], [[70, 67, 66], 'Ground']]); for (let k = 0; k < 4; k++) G.cy(q * r(0.9, 1.5), 0.3, [x + r(-0.5, 0.5) * q, 0.04, z + r(-0.5, 0.5) * q], c, m, { deu: true, bong: false }); } }
G.cy(975, 0.5, [0, 0.1, 0], [94, 93, 95], 'Cobblestone', { bong: false, deu: true });
const doanDuong = []; const duong = (pts, w = 16, c = DUONG, m = 'Ground') => { for (let i = 0; i + 1 < pts.length; i++) doanDuong.push([pts[i], pts[i + 1], w]); for (let i = 0; i + 1 < pts.length; i++) { const [a, b] = [pts[i], pts[i + 1]], L = Math.hypot(b[0] - a[0], b[1] - a[1]); lop = (lop + 1) % 6; G.b([w, 0.3, L + w * 0.6], [(a[0] + b[0]) / 2, 0.26 + lop * 0.03, (a[1] + b[1]) / 2], c, m, [0, Math.atan2(b[0] - a[0], b[1] - a[1]) / D, 0], { bong: false }); } };
duong([[0, 490], [16, 700], [-60, 960], [-120, 1110]], 24); duong([[16, 700], [420, 900], [800, 840]], 16); duong([[16, 700], [-440, 830], [-840, 760], [-1000, 400]], 16);
duong([[490, -14], [700, 0], [980, -340], [840, -720]], 20); duong([[700, 0], [1010, 400], [800, 840]], 16); duong([[-370, -330], [-620, -560], [-840, -800]], 16); duong([[-620, -560], [-960, -280], [-1000, 400]], 16); duong([[840, -720], [360, -930], [-240, -960], [-840, -800]], 16);

// ===== 2. TƯỜNG THÀNH =====
nhom = 'TuongThanh'; K = KT;
export const P = [[-70, 318], [70, 318], [230, 250], [318, 90], [310, -110], [190, -270], [20, -320], [-170, -285], [-310, -140], [-325, 70], [-215, 255]];
const TC = 34, TD = 13; // cao, dày
export const thangTuong = []; function tuong(a, b, ho = [], cao = TC, day = TD, thang) { // thang: chỗ đặt dốc lên mặt tường, phía trong // ho: các quãng bỏ trống [t0, t1] tính theo stud từ a
  const L = Math.hypot(b[0] - a[0], b[1] - a[1]), yaw = Math.atan2(-(b[1] - a[1]), b[0] - a[0]) / D, f = F(a[0], 0, a[1], yaw); let x = 0;
  for (const [x0, x1] of [...ho, [L, L]]) {
    const n = Math.max(1, Math.round((x0 - x) / 34));
    for (let i = 0; i < n && x0 - x > 1; i++) { const w = (x0 - x) / n, cx = x + w * (i + 0.5);
      f.b([w + 0.4, cao, day], [cx, cao / 2, 0], da(), 'Slate'); f.b([w + 0.6, 6, day + 3], [cx, 3, 0], DA_TOI, 'Slate'); f.b([w + 0.5, 1.6, day + 2.4], [cx, cao, 0], DA_TOI, 'Slate');
      for (const k of [-1, 1]) { f.b([5, cao - 7, 4], [x + w * i + 2.5, (cao - 7) / 2, k * (day / 2 + 1.6)], da(), 'Slate'); f.w([5, 6, 4], [x + w * i + 2.5, cao - 4, k * (day / 2 + 1.6)], DA_TOI, 'Slate', [0, k > 0 ? 180 : 0, 0]); }
    }
    for (let q = x + 3; q < x0 - 2; q += 8) for (const k of [-1, 1]) if ((k > 0 || rnd() < 0.35) && !(thang && k === thang.k && Math.abs(q - thang.x) < 9)) if (rnd() > 0.1) f.b([4.4, r(4.4, 5.6), 2.2], [q, cao + 3.2, k * (day / 2)], da(), 'Slate');
    x = x1;
  }
  if (thang) { const z = thang.k * (day / 2 + 8.6), L = 62; f.w([9, cao + 0.8, L], [thang.x - 7 - L / 2, (cao + 0.8) / 2, z], da(), 'Slate', [0, 90, 0]); f.b([15, cao + 0.8, 9], [thang.x, (cao + 0.8) / 2, z], da(), 'Slate'); f.b([14, 1, 6], [thang.x, cao + 0.3, thang.k * (day / 2 + 1.5)], DA_TOI, 'Slate'); for (const u of [0, -20, -40, -60]) thangTuong.push(phong(f.at([thang.x + u, 0, z]))); }
  return f;
}
function thapCanh(x, z, k = {}) { const c = k.cao || 52, d = k.d || 30, f = F(x, 0, z, k.yaw || 0);
  f.cy(d + 5, 9, [0, 4.5, 0], DA_TOI, 'Slate'); f.cy(d, c, [0, c / 2, 0], da(), 'Slate'); f.cy(d + 6, 5, [0, c + 1, 0], DA_TOI, 'Slate');
  for (let i = 0; i < 10; i++) { const a = i * 36 * D; if (!k.vo || i < 5) f.b([5, 5, 2.6], [Math.cos(a) * (d / 2 + 1.8), c + 6, Math.sin(a) * (d / 2 + 1.8)], da(), 'Slate', [0, -i * 36 + 90, 0]); }
  for (let i = 0; i < 4; i++) { const g = F(x, 0, z, i * 90 + 45); g.cua(2.2, 7, [0, c * 0.62, -d / 2 - 0.1], DEN); }
  if (k.mai) { f.cy(d - 6, 10, [0, c + 8, 0], da(), 'Slate'); f.chop(d + 3, 34, d + 3, [0, c + 13, 0], NGOI, 'Slate'); f.b([0.7, 12, 0.7], [0, c + 51, 0], THAN, 'Metal'); }
  if (k.vo) for (let i = 0; i < 7; i++) f.b([r(5, 11), r(4, 9), r(5, 10)], [r(-9, 9), c + r(2, 7), r(-9, 9)], da(), 'Slate', [r(-30, 30), r(0, 90), r(-30, 30)]);
}
const dai = (a, b) => Math.hypot(b[0] - a[0], b[1] - a[1]);
P.forEach((a, i) => { const b = P[(i + 1) % P.length], L = dai(a, b), ho = i === 0 ? [[48, 92]] : i === 3 ? [[70, 128]] : i === 7 ? [[92, 112]] : [], g = F(a[0], 0, a[1], Math.atan2(-(b[1] - a[1]), b[0] - a[0]) / D), t = g.at([L / 2, 0, 10]), n = g.at([L / 2, 0, -10]); tuong(a, b, ho, TC, TD, [2, 5, 10].includes(i) ? { x: L * 0.72, k: Math.hypot(t[0], t[2]) < Math.hypot(n[0], n[2]) ? 1 : -1 } : null); });
P.forEach(([x, z], i) => { if (i > 1) thapCanh(x, z, { cao: [0, 0, 52, 58, 46, 54, 62, 50, 52, 58, 48][i], mai: [3, 6, 9].includes(i), vo: [4, 8].includes(i) }); });
// cờ đỏ rách treo tường
const co = (f, p, w, h) => { f.b([w, h, 0.4], [p[0], p[1] - h / 2, p[2]], CO_DO, 'Fabric', [], { va: false }); f.w([0.4, w * 0.6, w / 2], [p[0] - w / 4, p[1] - h - w * 0.3, p[2]], CO_DO, 'Fabric', [180, 90, 0], { va: false }); f.b([w + 2, 0.7, 0.8], [p[0], p[1] + 0.3, p[2]], GO_TOI, 'Wood', [], { va: false }); };
// cổng chính: hai tháp vuông, vòm nhọn, lưới sắt kéo dở
{ const f = F(0, 0, 318); for (const k of [-1, 1]) { f.b([28, 62, 34], [k * 36, 31, 0], da(), 'Slate'); f.b([32, 10, 38], [k * 36, 5, 0], DA_TOI, 'Slate'); f.b([32, 4, 38], [k * 36, 63, 0], DA_TOI, 'Slate'); f.chop(30, 40, 36, [k * 36, 65, 0], NGOI, 'Slate'); for (const q of [-1, 1]) { f.b([4, 56, 4], [k * 36 + q * 13, 28, 18], DA_TOI, 'Slate'); f.chop(5, 10, 5, [k * 36 + q * 13, 56, 18], DA_TOI, 'Slate'); }
    f.b([10, 1, 1], [k * 36, 48, 18], GO, 'Wood', [], { va: false }); co(f, [k * 36, 48, 19.6], 11, 26); F(0, 0, 318, 180).cua(3, 8, [k * 36, 50, -17.2], AM, { sang: 0.7 }); }
  f.b([46, 22, 26], [0, 45, 0], da(), 'Slate'); f.b([48, 3, 30], [0, 57, 0], DA_TOI, 'Slate'); for (let i = -2; i <= 2; i++) f.b([5, 5, 3], [i * 9, 61, 13], da(), 'Slate');
  for (const k of [-1, 1]) f.w([26, 16, 22], [k * 11, 26, 0], da(), 'Slate', [180, k * 90, 0]); // hai má vòm nhọn
  for (let i = -4; i <= 4; i++) f.b([0.9, 12, 0.9], [i * 4.2, 27 + Math.abs(i) * 1.2, 4], THAN, 'Metal', [], { va: false }); for (const y of [24, 29]) f.b([36, 0.9, 0.9], [0, y, 4], THAN, 'Metal', [], { va: false });
  for (const k of [-1, 1]) { f.b([3, 5, 3], [k * 19, 2.5, 26], DA_TOI, 'Slate'); f.cy(4.4, 1.6, [k * 19, 5.8, 26], THAN, 'Metal'); f.lua([k * 19, 6.4, 26], 1.3); } }
// đoạn tường vỡ phía đông, cổng phụ tây bắc
{ const [a, b] = [P[3], P[4]], f = F((a[0] + b[0]) / 2, 0, (a[1] + b[1]) / 2, Math.atan2(-(b[1] - a[1]), b[0] - a[0]) / D);
  for (let i = 0; i < 46; i++) { const u = r(-34, 34), q = r(-34, 34), e = Math.abs(u) / 34, s = r(3, 10); if (Math.abs(u) < 11 && s > 4) continue; f.b([s * r(0.8, 1.6), s * 0.7, s], [u, s * 0.25 + e * e * 5, q * (0.5 + e * 0.5)], da(), 'Slate', [r(-25, 25), r(0, 180), r(-25, 25)]); }
  for (const k of [-1, 1]) for (let i = 0; i < 4; i++) f.b([7, 28 - i * 7, 12], [k * (32 - i * 6), 14 - i * 3.5, 0], da(), 'Slate', [0, r(-6, 6), k * r(0, 4)]);
  const c = P[7], d = P[8], L = dai(c, d), g = F(c[0] + (d[0] - c[0]) * 102 / L, 0, c[1] + (d[1] - c[1]) * 102 / L, Math.atan2(-(d[1] - c[1]), d[0] - c[0]) / D);
  g.b([22, 16, 15], [0, 27, 0], da(), 'Slate'); for (const k of [-1, 1]) g.w([15, 8, 10], [k * 5, 15, 0], da(), 'Slate', [180, k * 90, 0]); g.lua([14, 10, -9], 0.8); g.lua([-14, 10, -9], 0.8); }
// ba cỗ nỏ lớn trên tường
for (const [x, z, y] of [[-140, 284, 205], [268, 176, 118], [105, -296, 14]]) { const f = F(x, TC + 1, z, y); f.b([5, 1.4, 6], [0, 0.7, 0], GO_TOI, 'Wood'); f.b([1.6, 1.6, 13], [0, 3.6, -1], GO, 'Wood', [8, 0, 0]); for (const k of [-1, 1]) f.b([8, 1, 1.2], [k * 3.8, 4.4, -6], GO, 'Wood', [0, k * 22, 0]); f.b([0.6, 0.6, 14], [0, 4.7, -3], THAN, 'Metal', [8, 0, 0]); f.moc('NoLon', [4.5, 0, 4]); }

// ===== 3. KHU GIỮA: nền cao, tháp chuông gãy, nhà thờ =====
nhom = 'ThapChuong'; const Y = 26;
G.cy(236, Y, [0, Y / 2, 0], DA_TOI, 'Slate', { deu: true }); G.cy(242, 5, [0, 2.5, 0], [66, 68, 78], 'Slate', { deu: true }); G.cy(240, 2, [0, Y - 0.6, 0], DA[0], 'Slate', { deu: true }); G.cy(226, 0.4, [0, Y + 0.5, 0], [98, 99, 106], 'Cobblestone', { deu: true, bong: false });
for (let i = 0; i < 28; i++) { const a = i * 360 / 28, x = Math.cos(a * D), z = Math.sin(a * D); if (Math.abs(x) < 0.17 && z > 0 || a > 168 && a < 194) continue; const f = F(x * 117, 0, z * 117, 90 - a); f.b([5, Y - 3, 6], [0, (Y - 3) / 2, 2], da(), 'Slate'); f.w([5, 6, 6], [0, Y - 1, 2], DA_TOI, 'Slate', [0, 180, 0]); f.b([24, 4.5, 2.4], [0, Y + 2.6, -1], da(), 'Slate'); f.b([4, 7, 4], [0, Y + 3.6, -1], DA_TOI, 'Slate'); f.chop(4, 5, 4, [0, Y + 7, -1], DA_TOI, 'Slate'); }
{ const f = F(0, 0, 0); // bậc thang lớn phía nam
  f.w([34, Y, 58], [0, Y / 2, 143], [92, 94, 103], 'Slate', [0, 180, 0]); for (let i = 0; i < 13; i++) f.b([34, 2, 4.4], [0, Y - 1 - i * 2 + 0.25, 116.2 + i * 4.46], da(), 'Slate', [], { va: false });
  for (const k of [-1, 1]) { f.b([6, 14, 8], [k * 21, 7, 170], da(), 'Slate'); f.chop(8, 7, 10, [k * 21, 14, 170], DA_TOI, 'Slate'); f.w([5, Y + 4, 60], [k * 20, (Y + 4) / 2, 142], DA_TOI, 'Slate', [0, 180, 0]); f.lua([k * 21, 21, 170], 1.1); } }
{ const T = F(0, Y, -18), W = 46, C = 104; // tháp: 46 x 46, thân nguyên cao 104, phía trên gãy
  T.b([W + 8, 12, W + 8], [0, 6, 0], DA_TOI, 'Slate'); for (const [y0, y1, w] of [[0, 52, W], [52, C, W - 3]]) for (let i = 0; i < 2; i++) { const h = (y1 - y0) / 2; T.b([w, h, w], [0, y0 + h * (i + 0.5), 0], da(), 'Slate'); }
  for (const y of [52, C]) T.b([W + 4, 3.4, W + 4], [0, y, 0], DA_TOI, 'Slate');
  for (const kx of [-1, 1]) for (const kz of [-1, 1]) { const cao = kx > 0 ? (kz < 0 ? 62 : 40) : (kz < 0 ? 30 : 12); // trụ góc bầu chuông, bên tây gãy thấp
    T.b([9, C, 9], [kx * W / 2, C / 2, kz * W / 2], DA_TOI, 'Slate'); T.b([9, cao, 9], [kx * 19, C + cao / 2, kz * 19], da(), 'Slate'); if (kx > 0) T.chop(12, kz < 0 ? 30 : 20, 12, [kx * 19, C + cao, kz * 19], NGOI, 'Slate'); else T.w([9, 8, 9], [kx * 19, C + cao + 4, kz * 19], da(), 'Slate', [0, 60, 0]);
    T.b([5, 40, 5], [kx * 29, 20, kz * 29], da(), 'Slate'); T.chop(6, 16, 6, [kx * 29, 40, kz * 29], DA_TOI, 'Slate'); T.b([3, 20, 4], [kx * 26, 38, kz * 26], DA_TOI, 'Slate', [0, kx * kz * 45, kx * 30]); }
  T.b([6, 50, 32], [21, C + 25, 0], da(), 'Slate'); T.w([6, 16, 16], [21, C + 58, -8], da(), 'Slate', [0, 180, 0]); T.b([30, 34, 6], [4, C + 17, -21], da(), 'Slate'); T.w([6, 18, 18], [9, C + 43, -21], da(), 'Slate', [0, 90, 0]); // hai mảng tường còn đứng
  F(24.3, Y, -18, -90).cua(9, 26, [0, C + 12, -0.2], [150, 160, 180], { sang: 0.35 });
  T.b([5, 5, 42], [2, C + 38, 0], GO_TOI, 'Wood', [0, 0, 4]); T.b([40, 4.5, 5], [3, C + 35, 0], GO, 'Wood', [0, 0, 5]); T.b([4, 34, 4], [-14, C + 16, 8], GO, 'Wood', [0, 0, -14]); // dầm treo
  const B = (d, h, y) => T.cy(d, h, [0, C + y, 1], DONG, 'CorrodedMetal'); B(7, 4, 32); B(15, 5, 28.5); B(19, 9, 22); B(22, 7, 15); B(26, 3.4, 10.4); T.b([1.2, 15, 1], [3.5, C + 16, 12], DEN, 'SmoothPlastic', [0, 0, 14], { va: false, deu: true }); T.ball(5, [0, C + 7.4, 1], THAN, 'Metal'); T.moc('ChuongLon', [0, C + 2, 14]); T.moc('BossNho', [6, C + 2, -4], { Khu: 'noc', Co: 'lon' });
  for (let i = 0; i < 4; i++) { const g = F(0, Y, -18, i * 90); if (i !== 2) g.cua(6, 22, [0, 66, -W / 2 + 1.2], i === 1 ? DEN : AM, { sang: i === 1 ? 0 : 0.6 }); g.cua(3, 13, [-12, 24, -W / 2 - 0.2], DEN); g.cua(3, 13, [12, 24, -W / 2 - 0.2], DEN); }
  const S = F(0, Y, -18, 180); S.cua(15, 20, [0, 0, -W / 2 - 4.2], DEN); S.cua(6, 22, [0, 66, -W / 2 + 1.2], AM, { sang: 0.6 }); S.b([22, 3, 5], [0, 33, -W / 2 - 3], DA_TOI, 'Slate'); S.cy(1, 1, [0, 40, -W / 2], DONG, 'Metal'); for (const k of [-1, 1]) { co(S, [k * 15.5, 46, -W / 2 - 1.2], 8, 24); S.lua([k * 13, 0, -W / 2 - 14], 1.5); S.b([3, 3, 3], [k * 13, 0.5, -W / 2 - 14], THAN, 'Metal'); }
  { const PL = 'WoodPlanks', Lz = 52, cao = C + 1.4, mot = cao / 4, doc = Math.atan2(mot, Lz) / D; for (let i = 0; i < 4; i++) { const x = i % 2 ? -46 : -37, h = i % 2 ? -1 : 1; T.b([8, 1, Math.hypot(Lz, mot) + 1], [x, mot * (i + 0.5) - 0.5, 0], GO, PL, [h * doc, 0, 0]); T.b([18, 1, 9], [-41.5, mot * (i + 1) - 0.5, h * -(Lz / 2 + 4)], GO, PL); T.b([0.8, 0.8, Math.hypot(Lz, mot)], [x + (i % 2 ? -4 : 4), mot * (i + 0.5) + 3.4, 0], GO_TOI, 'Wood', [h * doc, 0, 0], { va: false }); }
    T.b([8, 1, 34], [-37, cao - 0.5, 12], GO, PL); T.b([17, 1, 10], [-29, cao - 0.5, 0], GO, PL); for (const z of [-30, -10, 10, 30]) for (const x of [-50.6, -41.5]) T.b([1.4, cao, 1.4], [x, cao / 2, z], GO_TOI, 'Wood', [], { va: Math.abs(z) > 20 && x < -45 }); for (const y of [20, 46, 72, 98]) for (const x of [-50.6]) T.b([0.9, 0.9, 62], [x, y, 0], GO_TOI, 'Wood', [], { va: false }); }
  // nhà thờ nối phía sau
  const N = F(0, Y, -72); N.b([36, 34, 62], [0, 17, 0], da(), 'Slate'); N.mai(42, 32, 62, [0, 34, 0], NGOI, 'Slate'); N.b([40, 5, 66], [0, 2.5, 0], DA_TOI, 'Slate'); for (let i = -2; i <= 2; i++) for (const k of [-1, 1]) { N.b([5, 30, 4], [k * 21, 15, i * 13], da(), 'Slate'); N.chop(5, 9, 5, [k * 21, 30, i * 13], DA_TOI, 'Slate'); if (i < 2) F(k * 18.2, Y, -72 + i * 13 + 6.5, k > 0 ? -90 : 90).cua(4, 14, [0, 10, -0.1], i % 2 ? AM : DEN, { sang: i % 2 ? 0.5 : 0 }); } }
// nửa trên tháp đổ sang tây: nằm vắt từ nền cao qua phố, trèo lên được
nhom = 'ThapDo';
{ const f = F(-150, 9, 4, 0, mul(rot(0, -4, 0), rot(0, 0, 8))); f.b([92, 32, 34], [0, 0, 0], da(), 'Slate', [6, 0, 0]); for (const u of [-46, -16, 16]) f.b([4, 36, 38], [u, 0, 0], DA_TOI, 'Slate', [6, 0, 0]); for (let i = 0; i < 3; i++) f.b([5, 9, 2], [-30 + i * 28, 2, 17.8], DEN, 'SmoothPlastic', [6, 0, 0], { va: false, deu: true });
  for (let i = 0; i < 26; i++) { const s = r(3, 11); G.b([s * r(1, 1.7), s * 0.8, s], [r(-222, -112), s * 0.3, 4 + r(-34, 34)], da(), 'Slate', [r(-30, 30), r(0, 180), r(-30, 30)]); }
  G.w([15, 20, 46], [-181, 10, 44], da(), 'Slate', [0, 180, 0]); G.w([26, 8, 22], [-93, Y + 3.6, 2], da(), 'Slate', [0, -90, 0]); for (let i = 0; i < 9; i++) { const s = r(3, 7); G.b([s, s, s * 1.3], [-181 + pick([-1, 1]) * r(8, 13), s * 0.3, 24 + i * 4.4], da(), 'Slate', [r(-25, 25), r(0, 90), r(-25, 25)]); }
  const g = F(-216, 9, 8, 0, mul(rot(0, -10, 0), rot(0, 0, 80))); g.chop(30, 44, 30, [0, 0, 0], NGOI, 'Slate'); f.moc('LoiTat', [0, 17, 0]); }

// ===== 4. PHỐ DƯỚI =====
nhom = 'PhoDuoi'; K = 1; const PW = P.map(p => p.map(v => v * KT)); const da_dat = []; const trong = (x, z, q) => da_dat.every(e => Math.hypot(e[0] - x, e[1] - z) > e[2] + q);
const xaTuong = (x, z) => Math.min(...PW.map((a, i) => { const b = PW[(i + 1) % P.length], L2 = (b[0] - a[0]) ** 2 + (b[1] - a[1]) ** 2, t = Math.max(0, Math.min(1, ((x - a[0]) * (b[0] - a[0]) + (z - a[1]) * (b[1] - a[1])) / L2)); return Math.hypot(a[0] + (b[0] - a[0]) * t - x, a[1] + (b[1] - a[1]) * t - z); }));
export const trongThanh = (x, z) => { let k = false; for (let i = 0, j = P.length - 1; i < P.length; j = i++) if (PW[i][1] > z !== PW[j][1] > z && x < (PW[j][0] - PW[i][0]) * (z - PW[i][1]) / (PW[j][1] - PW[i][1]) + PW[i][0]) k = !k; return k; };
const PHO = [[[0, 292], [0, 178]], [[-52, 262], [-150, 212], [-262, 100]], [[52, 262], [150, 212], [258, 110]], [[0, 226], [-105, 190]], [[0, 226], [105, 190]], [[172, 40], [300, -8]], [[-190, 90], [-292, 50]], [[-160, -90], [-262, -160]], [[60, -168], [40, -290]], [[-60, -168], [-130, -255]],
  [[-105, 190], [-120, 268]], [[105, 190], [118, 268]], [[-150, 212], [-215, 175]], [[-190, 90], [-235, 130]], [[190, 90], [258, 110]], [[-245, 48], [-250, -40]], [[-262, -160], [-215, -80]], [[0, -165], [-30, -285]], [[235, 20], [262, 78]]].map(p => p.map(q => q.map(v => v * KT)));
{ const vong = []; for (let a = 0; a <= 360; a += 24) vong.push([Math.cos(a * D) * 236, Math.sin(a * D) * 236]); for (const p of PHO) duong(p, 15, [112, 106, 100], 'Cobblestone'); duong(vong, 17, [112, 106, 100], 'Cobblestone'); PHO.push(vong); }
function nha(x, z, yaw, kieu) { const w = r(17, 22), d = r(18, 26), h1 = 11, h2 = r(9, 12), f = F(x, 0, z, yaw), mau = pick([NGOI, NGOI, NGOI_NAU]), tuongMau = pick([VUA, [126, 120, 112], [146, 136, 118]]); // mặt nhà nhìn -z (ra phố)
  if (kieu === 'xac') { // chỉ còn vách
    for (const k of [-1, 1]) { f.b([2, r(8, 20), d * 0.55], [k * w / 2, 6, -d * 0.2], da(), 'Slate'); f.b([2, r(4, 10), d * 0.4], [k * w / 2, 3, d * 0.28], da(), 'Slate'); } f.b([w * 0.36, r(10, 17), 2], [-w * 0.32, 6, -d / 2], da(), 'Slate'); f.b([w, r(12, 22), 2], [0, 7, d / 2], da(), 'Slate');
    for (let i = 0; i < 4; i++) f.b([1, 1, r(12, 20)], [r(-w / 3, w / 3), r(2, 8), r(-4, 4)], THAN, 'Wood', [r(-35, 35), r(0, 180), 0]); for (let i = 0; i < 5; i++) { const s = r(2, 5); f.b([s, s * 0.7, s], [r(-w / 2, w / 2), s * 0.3, r(-d / 2, d / 2)], da(), 'Slate', [r(-20, 20), r(0, 90), 0]); } if (rnd() < 0.25) f.lua([0, 0, 2], 1.4); return; }
  f.b([w, h1, d], [0, h1 / 2, 0], da(), 'Slate'); f.b([w + 1, 2, d + 1], [0, 1, 0], DA_TOI, 'Slate'); f.b([w + 3, h2, d + 3], [0, h1 + h2 / 2, 0], tuongMau, 'Plaster'); // tầng trên nhô ra
  for (const kx of [-1, 0, 1]) for (const kz of [-1, 1]) f.b([1, h2, 1], [kx * (w / 2 + 1.2), h1 + h2 / 2, kz * (d / 2 + 1.4)], GO_TOI, 'Wood', [], { va: false }); for (const kz of [-1, 1]) for (const y of [h1 + 0.4, h1 + h2 - 0.4]) f.b([w + 3.6, 1, 1], [0, y, kz * (d / 2 + 1.4)], GO_TOI, 'Wood', [], { va: false });
  const hm = w * r(0.75, 0.95);
  if (kieu === 'chay') { f.w([d + 6, hm, (w + 6) / 2], [-(w + 6) / 4, h1 + h2 + hm / 2, 0], mau, 'Slate', [0, 90, 0]); for (let i = 0; i < 5; i++) f.b([1, 1, Math.hypot(hm, w / 2 + 3)], [(w + 6) / 4, h1 + h2 + hm / 2, -d / 2 + i * d / 4], THAN, 'Wood', [0, 90, 0].map((v, q) => q === 0 ? 0 : v), { va: false }); }
  else { f.mai(w + 6, hm, d + 6, [0, h1 + h2, 0], mau, 'Slate'); for (const kz of [-1, 1]) f.mai(w + 1, hm * 0.85, 0.8, [0, h1 + h2, kz * (d / 2 + 2.8)], tuongMau, 'Plaster', { va: false }); f.b([3, 12, 3], [w * 0.28, h1 + h2 + hm * 0.75, d * 0.2], da(), 'Slate'); }
  f.b([4, 7.5, 0.6], [r(-4, 4), 3.75, -d / 2 - 0.3], GO_TOI, 'Wood', [], { va: false }); for (const k of [-1, 1]) f.b([2.6, 4, 0.6], [k * w * 0.27, h1 + h2 / 2, -d / 2 - 1.6], rnd() < 0.3 ? AM : DEN, 'SmoothPlastic', [], { va: false, deu: true, sang: 0 });
  if (kieu === 'hang') { f.b([w * 0.8, 0.5, 7], [0, 9.4, -d / 2 - 4], CO_DO, 'Fabric', [-14, 0, 0]); for (const k of [-1, 1]) f.b([0.8, 8.4, 0.8], [k * w * 0.36, 4.2, -d / 2 - 7], GO, 'Wood'); f.b([w * 0.6, 3, 2.4], [0, 1.5, -d / 2 - 5], GO, 'WoodPlanks'); f.lua([w * 0.36, 8.4, -d / 2 - 7], 0.6); f.moc('LaiBuon', [0, 0, -d / 2 - 9]); } }
const TRU = [[34, 400], [412, -84], [-330, 190], [-620, -640], [-700, 860], [860, 360], [560, -640], [230, 880], [-960, 300], [980, -620], [-60, -760]]; const YARD = [226, -180]; da_dat.push([282, -225, 108], [-245, 6, 76], [-322, 15, 52], [-264, -252, 62], [0, 477, 86], [0, 215, 50], [165, -348, 34], [-272, 78, 48], ...thangTuong.map(p => [p[0], p[2], 16]), ...TRU.map(([x, z]) => [x, z, 6]), [90, -375, 6], [-333, 90, 6]);
let soNha = 0; for (const p of PHO) for (let i = 0; i + 1 < p.length; i++) { const [a, b] = [p[i], p[i + 1]], L = dai(a, b), ux = (b[0] - a[0]) / L, uz = (b[1] - a[1]) / L; for (let t = 12; t < L - 4; t += 27) for (const k of [-1, 1]) { const o = 23, x = a[0] + ux * t - uz * k * o, z = a[1] + uz * t + ux * k * o; // mặt nhà quay về phố
  if (!trongThanh(x, z) || xaTuong(x, z) < 34 || Math.hypot(x, z) < 200 || !trong(x, z, 14.5)) continue; if (PHO.some(q => q.some((c, j) => j && (() => { const e = q[j - 1], M = dai(e, c), s = Math.max(0, Math.min(1, ((x - e[0]) * (c[0] - e[0]) + (z - e[1]) * (c[1] - e[1])) / (M * M))); return Math.hypot(e[0] + (c[0] - e[0]) * s - x, e[1] + (c[1] - e[1]) * s - z) < 20; })()))) continue;
  da_dat.push([x, z, 14.5]); soNha++; const v = rnd(); nha(x, z, Math.atan2(-uz * k, ux * k) / D, [4, 22, 47].includes(soNha) ? 'hang' : v < 0.2 ? 'xac' : v < 0.38 ? 'chay' : 'lanh'); } }
for (let i = 0; i < 60; i++) { const p = pick(PHO), j = Math.floor(rnd() * (p.length - 1)), t = rnd(), x = p[j][0] + (p[j + 1][0] - p[j][0]) * t + r(-7, 7), z = p[j][1] + (p[j + 1][1] - p[j][1]) * t + r(-7, 7); if (Math.abs(x) < 6 && z > 250 || Math.hypot(x, z) < 200) continue; const f = F(x, 0, z, r(0, 360)); pick([() => { f.cy(3, 4, [0, 2, 0], GO, 'Wood'); f.cy(3, 4, [3.4, 2, 0.6], GO, 'Wood'); }, () => { f.b([4, 3.4, 4], [0, 1.7, 0], GO, 'WoodPlanks'); f.b([3, 2.6, 3], [0.4, 4.7, 0], GO, 'WoodPlanks', [0, 20, 0]); }, () => { f.b([6, 1, 10], [0, 3, 0], GO, 'WoodPlanks', [10, 0, 4]); for (const k of [-1, 1]) f.b([0.6, 5, 5], [k * 3.4, 2.2, 1], GO_TOI, 'Wood', [45, 0, 0]); }, () => { f.b([0.8, 11, 0.8], [0, 5.5, 0], GO_TOI, 'Wood'); f.b([3, 0.6, 0.6], [1.2, 10.6, 0], GO_TOI, 'Wood'); f.lua([2.4, 8, 0], 0.6); }])(); }

// ===== 5. SÂN DUYỆT BINH =====
nhom = 'SanDuyetBinh'; K = 1.25;
{ const f = F(YARD[0], 0, YARD[1], 38); f.b([128, 0.6, 92], [0, 0.4, 0], [120, 118, 118], 'Pavement', [], { deu: true, bong: false }); f.b([96, 0.3, 3], [0, 0.75, 0], [90, 88, 92], 'Slate', [], { bong: false }); f.b([3, 0.3, 66], [0, 0.78, 0], [90, 88, 92], 'Slate', [], { bong: false });
  const trai = (x, z, y, L) => { const g = F(...f.at([x, 0, z]), 38 + y); g.b([20, 13, L], [0, 6.5, 0], da(), 'Slate'); g.mai(25, 15, L + 4, [0, 13, 0], NGOI_NAU, 'Slate'); for (let i = -2; i <= 2; i++) g.b([0.6, 5, 2.4], [-10.2, 6.5, i * L / 5.4], i % 2 ? AM : DEN, 'SmoothPlastic', [], { va: false, deu: true, sang: i % 2 ? 0.5 : 0 }); }; trai(8, -56, 90, 74);
  for (const kx of [-1, 1]) for (const kz of [-1, 1]) { f.b([1.4, 30, 1.4], [kx * 58, 15, kz * 40], GO_TOI, 'Wood'); f.b([8, 16, 0.4], [kx * 58 - 4.6, 21, kz * 40], CO_DO, 'Fabric', [], { va: false }); f.lua([kx * 50, 0.4, kz * 40], 1.4); f.b([3.4, 1.6, 3.4], [kx * 50, 1, kz * 40], THAN, 'Metal'); }
  for (let i = 0; i < 5; i++) { const g = F(...f.at([-44 + i * 13, 0, 32]), 38 + r(-12, 12)); g.mai(10, 8, 12, [0, 0, 0], [122, 112, 98], 'Fabric'); g.b([0.6, 9, 0.6], [0, 4.5, -6], GO, 'Wood'); }
  for (let i = 0; i < 6; i++) { const g = F(...f.at([-40 + i * 9, 0, -30])); g.b([0.8, 7, 0.8], [0, 3.5, 0], GO, 'Wood'); g.b([5, 0.8, 0.8], [0, 5, 0], GO, 'Wood', [0, 38, 0]); g.b([2.2, 3, 1.8], [0, 4.6, 0], [150, 128, 84], 'Fabric', [0, 38, 0]); }
  for (const x of [34, 48]) { const g = F(...f.at([x, 0, 20]), 38); g.b([10, 1, 1.4], [0, 4, 0], GO, 'Wood'); for (const k of [-1, 1]) g.b([1, 5, 2.4], [k * 4.6, 2.5, 0], GO_TOI, 'Wood'); for (let i = 0; i < 4; i++) g.b([0.5, 8, 0.5], [-3 + i * 2, 4, 0.9], [150, 156, 166], 'Metal', [14, 0, 0], { va: false }); }
  f.moc('BossNho', [0, 0.7, 0], { Khu: 'san' }); f.moc('Trai', [-36, 0.7, 12], { Bac: 2 }); f.moc('Trai', [38, 0.7, -10], { Bac: 2 }); f.moc('GiaVuKhi', [41, 0.7, 25]);
  const g = F(132, 0, -278, 20); g.b([18, 12, 16], [0, 6, 4], da(), 'Slate'); g.mai(23, 11, 20, [0, 12, 4], NGOI, 'Slate'); g.b([5, 30, 5], [6, 15, 9], DA_TOI, 'Slate'); g.b([6, 6, 0.6], [0, 3.5, -4.2], LUA, 'Neon', [], { va: false, deu: true, sang: 1 }); lights.push({ p: phong(g.at([0, 5, -9])), k: 38, c: [1, 0.55, 0.25] }); g.b([4, 2.6, 2], [-6, 2.6, -11], THAN, 'Metal'); g.b([2, 2, 2], [-6, 1, -11], GO, 'Wood'); g.moc('LoRen', [-3, 0, -14]); }

// ===== 6. NGHĨA ĐỊA, NHÀ NGUYỆN (tây bắc) =====
nhom = 'NghiaDia'; K = 1;
function nhaNguyen(x, z, yaw) { const f = F(x, 0, z, yaw); f.b([18, 14, 28], [0, 7, 0], da(), 'Slate'); f.b([21, 3, 31], [0, 1.5, 0], DA_TOI, 'Slate'); f.mai(23, 18, 30, [0, 14, 0], NGOI, 'Slate'); f.b([8, 28, 8], [0, 14, -16], da(), 'Slate'); f.chop(10, 22, 10, [0, 28, -16], NGOI, 'Slate'); f.cua(4.4, 7, [0, 0, -20.2], AM, { sang: 0.8 }); f.cua(2, 6, [0, 17, -20.2], AM, { sang: 0.6 }); lights.push({ p: f.at([0, 5, -24]), k: 20, c: [1, 0.65, 0.35] }); f.moc('NhaNguyen', [0, 0, -25]); }
nhaNguyen(-280, -280, 140); for (let i = 0; i < 70; i++) { const x = -258 + r(-62, 62), z = -246 + r(-58, 58); if (Math.hypot(x + 280, z + 280) < 28 || xaTuong(x, z) < 14) continue; const f = F(x, 0, z, 140 + r(-12, 12)); f.b([2.8, r(3, 5.4), 0.9], [0, 2, 0], da(), 'Slate', [r(-10, 10), 0, r(-9, 9)]); if (rnd() < 0.4) f.b([3, 0.7, 6], [0, 0.4, -3.4], DA_TOI, 'Slate', [], { bong: false }); }

// ===== 7. ĐỒI TRO: trại, sân boss, cây khô, đồi, vách đá =====
nhom = 'DoiTro';
const SB = [[-860, -860], [880, -860], [860, 900], [-900, 60], [60, -1010], [470, 640]], XP = [[-120, 1140], [1130, 150], [90, -1150], [-1140, 180], [1130, -560], [-1130, 860]], TRAI = [[-500, 900, 1], [420, 1040, 1], [960, 440, 1], [1040, -400, 2], [480, -800, 2], [-260, -860, 1], [-980, -400, 2], [-880, 640, 1], [340, 770, 1], [-640, 560, 1], [700, -480, 3], [-600, -420, 3], [700, 250, 2], [-240, 700, 1], [1060, 900, 1]];
SB.forEach(([x, z], i) => { const f = F(x, 0, z); f.cy(176, 0.8, [0, 0.3, 0], [90, 90, 98], 'Slate', { deu: true, bong: false }); f.cy(120, 0.8, [0, 0.42, 0], [102, 102, 110], 'Slate', { deu: true, bong: false }); f.cy(30, 0.8, [0, 0.54, 0], [78, 79, 90], 'Slate', { deu: true, bong: false }); for (let k = 0; k < 10; k++) { const a = k * 36 + 10, h = r(8, 30), g = F(x + Math.cos(a * D) * 84, 0, z + Math.sin(a * D) * 84, -a); g.b([7, 3, 7], [0, 1.5, 0], DA_TOI, 'Slate'); g.cy(5, h, [0, h / 2 + 2, 0], da(), 'Slate'); if (h > 22) g.b([8, 2.4, 8], [0, h + 3, 0], DA_TOI, 'Slate'); } f.moc('SanBoss', [0, 0.8, 0]); });
XP.forEach(([x, z]) => { const f = F(x, 0, z, Math.atan2(x, z) / D); f.cy(18, 1, [0, 0.4, 0], DA_TOI, 'Slate', { bong: false }); for (const k of [-1, 1]) { f.b([3, 16, 3], [k * 8, 8, 0], da(), 'Slate'); f.chop(4, 6, 4, [k * 8, 16, 0], DA_TOI, 'Slate'); } f.moc('XuatPhat', [0, 1, 0]); });
TRAI.forEach(([x, z, b]) => { const f = F(x, 0, z, r(0, 360)); for (let i = 0; i < 4; i++) { const a = i * 75 - 20, g = F(x + Math.cos(a * D) * 21, 0, z + Math.sin(a * D) * 21, -a - 90); g.mai(11, 9, 14, [0, 0, 0], pick([[122, 112, 98], [104, 94, 84]]), 'Fabric'); g.b([0.7, 10, 0.7], [0, 5, -7], GO, 'Wood'); } f.lua([0, 0.4, 0], 1.7); for (let i = 0; i < 5; i++) f.b([1.2, 1.2, 5], [0, 0.7, 0], THAN, 'Wood', [0, i * 36, 0], { va: false }); for (let i = 0; i < 12; i++) { const a = 230 + i * 9; f.b([1.3, r(7, 10), 1.3], [Math.cos(a * D) * 31, 4, Math.sin(a * D) * 31], GO_TOI, 'Wood', [r(-8, 8), 0, r(-8, 8)]); } f.b([1, 18, 1], [9, 9, 9], GO_TOI, 'Wood'); f.b([5, 9, 0.4], [6, 13, 9], CO_DO, 'Fabric', [], { va: false }); f.moc('Trai', [0, 0, 5], { Bac: b }); G.moc('Ruong', [x + 23 * Math.cos(17.5 * D), 0, z + 23 * Math.sin(17.5 * D)], { Bac: b, Kieu: 'go' }); });
nhaNguyen(640, 1040, -20); nhaNguyen(-560, -1040, 160); nhaNguyen(1060, -130, 70);
// địa điểm ngoài thành: làng cháy, cối xay, đồn canh
const dongRieng = [[-660, 1010, 90], [690, -1040, 80], [-1060, -640, 70], [966, 664, 60], [-720, -40, 0]];
nhom = 'LangChay'; { const [x0, z0] = dongRieng[0]; for (let i = 0; i < 11; i++) { const a = i * 360 / 11, q = i % 2 ? 62 : 44, x = x0 + Math.cos(a * D) * q, z = z0 + Math.sin(a * D) * q; nha(x, z, Math.atan2(x - x0, z - z0) / D, i % 3 === 0 ? 'xac' : i % 3 === 1 ? 'chay' : 'lanh'); } const f = F(x0, 0, z0); f.cy(9, 3, [0, 1.5, 0], DA_TOI, 'Slate'); for (const k of [-1, 1]) f.b([0.9, 9, 0.9], [k * 3.6, 4.5, 0], GO, 'Wood'); f.mai(10, 4, 8, [0, 9, 0], NGOI_NAU, 'Slate'); f.moc('Trai', [0, 0, 10], { Bac: 2 }); f.moc('Ruong', [8, 0, 0], { Bac: 2, Kieu: 'go' }); }
function coiXay(x, z, y) { nhom = 'CoiXay'; const f = F(x, 0, z, y); f.cy(30, 14, [0, 7, 0], DA_TOI, 'Slate'); f.cy(25, 44, [0, 22, 0], da(), 'Slate'); f.cy(29, 2.4, [0, 45, 0], GO_TOI, 'Wood'); f.chop(28, 20, 28, [0, 46, 0], NGOI_NAU, 'Slate'); f.b([3, 3, 9], [0, 42, -15], GO_TOI, 'Wood'); for (let i = 0; i < 4; i++) { const a = i * 90 + 24, L = i === 2 ? 20 : 38; f.b([1.6, L, 1.2], [-Math.sin(a * D) * L / 2, 42 + Math.cos(a * D) * L / 2, -19], GO_TOI, 'Wood', [0, 0, a], { va: false }); if (i !== 2) f.b([7, L * 0.68, 0.5], [-Math.sin(a * D) * L * 0.62 + Math.cos(a * D) * 3, 42 + Math.cos(a * D) * L * 0.62 + Math.sin(a * D) * 3, -19.4], [124, 114, 100], 'Fabric', [0, 0, a], { va: false }); } f.cua(4, 8, [0, 0, -15.1], AM, { sang: 0.5 }); f.lua([10, 0, -20], 1); f.moc('Ruong', [0, 0, -22], { Bac: 2, Kieu: 'quy' }); f.moc('LaiBuon', [12, 0, -26]); }
coiXay(966, 664, 40); coiXay(-1060, -640, -120);
nhom = 'DonCanh'; K = 0.8; { const [x, z] = [690 / 0.8, -1040 / 0.8], c = [[-62, -52], [62, -52], [62, 52], [-62, 52]].map(q => [q[0] + x, q[1] + z]); c.forEach((a, i) => tuong(a, c[(i + 1) % 4], i === 2 ? [[50, 74]] : [])); c.forEach((a, i) => thapCanh(a[0], a[1], { cao: [50, 62, 46, 46][i], mai: i === 1, vo: i === 3, d: 26 })); const f = F(x, 0, z); f.b([34, 40, 34], [-14, 20, -14], da(), 'Slate'); f.b([38, 4, 38], [-14, 41, -14], DA_TOI, 'Slate'); f.chop(34, 34, 34, [-14, 43, -14], NGOI, 'Slate'); f.lua([20, 0, 16], 1.8); f.moc('BossNho', [18, 0, 10]); f.moc('Ruong', [36, 0, -30], { Bac: 3, Kieu: 'quy' }); } K = 1; nhom = 'DoiTro';
const xaDuong = (x, z) => Math.min(...doanDuong.map(([a, b, w]) => { const u = b[0] - a[0], v = b[1] - a[1], t = Math.max(0, Math.min(1, ((x - a[0]) * u + (z - a[1]) * v) / (u * u + v * v))); return Math.hypot(a[0] + u * t - x, a[1] + v * t - z) - w / 2; })); const caiCam = [...SB.map(([x, z]) => [x, z, 98]), ...XP.map(([x, z]) => [x, z, 26]), ...TRAI.map(([x, z]) => [x, z, 42]), [640, 1040, 34], [-560, -1040, 34], [1060, -130, 34], ...dongRieng, ...TRU.map(([x, z]) => [x, z, 14])]; const ngoai = (x, z, q) => !trongThanh(x, z) && xaTuong(x, z) > q + 16 && caiCam.every(e => Math.hypot(e[0] - x, e[1] - z) > e[2] + q) && xaDuong(x, z) > q * 1.1 + 2;
const doi = []; for (let i = 0; i < 1500 && doi.length < 46; i++) { const x = r(-1130, 1130), z = r(-1130, 1130), q = r(55, 125); if (!ngoai(x, z, q) || doi.some(e => Math.hypot(e[0] - x, e[1] - z) < 150)) continue; doi.push([x, z, q]); const f = F(x, -0.4, z, r(0, 90)); f.chop(q * 2, q * 0.27, q * 1.8, [0, 0, 0], pick([CO, TRO, [90, 88, 72]]), 'Grass', { deu: true }); }
const cay = (x, z, k) => { const f = F(x, 0, z, r(0, 360)), h = 15 * k; f.b([1.8 * k, h, 1.8 * k], [0, h / 2 - 0.5, 0], [54, 46, 42], 'Wood', [r(-5, 5), 0, r(-5, 5)]); for (let i = 0; i < 5; i++) { const a = i * 72 + r(-20, 20), L = r(6, 11) * k, e = r(30, 55), y = h * r(0.55, 0.95), u = Math.cos(e * D) * L / 2; f.b([0.8 * k, 0.8 * k, L], [Math.sin(a * D) * u, y + Math.sin(e * D) * L / 2, Math.cos(a * D) * u], [48, 41, 38], 'Wood', [0, a, 0].map((v, q) => v), { va: false }); const pt = parts.at(-1); pt.R = mul(f.R, mul(rot(0, a, 0), rot(-e, 0, 0))); } };
for (let i = 0, n = 0; i < 3000 && n < 330; i++) { const x = r(-1160, 1160), z = r(-1160, 1160); if (!ngoai(x, z, 4)) continue; n++; cay(x, z, r(0.9, 2)); }
for (let i = 0, n = 0; i < 2000 && n < 220; i++) { const x = r(-1170, 1170), z = r(-1170, 1170), s = r(5, 20); if (!ngoai(x, z, s)) continue; n++; F(x, 0, z).b([s * r(1, 1.6), s, s], [0, s * 0.25, 0], pick([[84, 85, 92], [74, 74, 82]]), 'Basalt', [r(-30, 30), r(0, 180), r(-30, 30)]); }
nhom = 'VachDa'; for (let i = 0; i < 132; i++) { const a = i * 360 / 132, k = 1 / Math.max(Math.abs(Math.cos(a * D)), Math.abs(Math.sin(a * D))), q = Math.min(k, 1.22) * 1262, w = r(100, 160), h = r(90, 230), f = F(Math.cos(a * D) * q, -4, Math.sin(a * D) * q, r(0, 90)); f.chop(w, h, w * r(0.7, 1.1), [0, 0, 0], pick([[70, 72, 82], [62, 64, 75], [78, 78, 86]]), 'Basalt'); if (i % 2) f.b([w * 0.5, h * 0.45, w * 0.5], [r(-16, 16), h * 0.2, r(-16, 16)], [64, 66, 76], 'Basalt', [r(-12, 12), r(0, 90), r(-12, 12)]); }
// dấu tích cuộc vây thành: tháp công thành sập cạnh đoạn tường vỡ, máy ném đá
nhom = 'VayThanh'; K = KT;
{ const f = F(372, 0, 24, 80); for (const kx of [-1, 1]) for (const kz of [-1, 1]) f.b([2.4, 44, 2.4], [kx * 8, 22, kz * 8], GO_TOI, 'Wood', [0, 0, 4]); for (const y of [8, 20, 32, 43]) f.b([19, 1.4, 19], [y * -0.05, y, 0], GO, 'WoodPlanks', [0, 0, 4]); f.b([19, 26, 1.2], [-1, 26, 8.8], GO, 'WoodPlanks', [0, 0, 4]); for (const kx of [-1, 1]) for (const kz of [-1, 1]) { f.b([1.6, 6, 6], [kx * 10, 3, kz * 7], GO_TOI, 'Wood', [45, 0, 0]); }
  for (const [x, z, y] of [[130, 420, 10], [-110, 430, -15], [420, 110, 70]]) { const g = F(x, 0, z, y); for (const k of [-1, 1]) { g.b([1.6, 1.6, 18], [k * 5, 2, 0], GO, 'Wood'); g.b([1.4, 12, 1.4], [k * 5, 8, -2], GO, 'Wood', [12, 0, 0]); for (const q of [-1, 1]) g.b([1, 4.4, 4.4], [k * 6.6, 2.2, q * 7], GO_TOI, 'Wood', [45, 0, 0]); } g.b([12, 1.6, 1.6], [0, 13, -3], GO_TOI, 'Wood'); g.b([1.4, 1.4, 24], [0, 14, 1], GO, 'Wood', [32, 0, 0]); g.b([5, 4, 4], [0, 8.6, 9], DA_TOI, 'Slate', [32, 0, 0]); } }

// ===== 8. MỐC còn lại =====
const tru = (x, y, z) => { nhom = 'TruChuong'; const f = F(x, y, z); f.b([6, 1.6, 6], [0, 0.8, 0], DA_TOI, 'Slate'); for (const k of [-1, 1]) f.b([1.4, 13, 1.4], [k * 2.6, 7, 0], da(), 'Slate'); f.b([8, 1.6, 2.4], [0, 13.8, 0], DA_TOI, 'Slate'); f.chop(9, 5, 4, [0, 14.6, 0], NGOI, 'Slate'); f.cy(3, 3, [0, 11, 0], DONG, 'Metal'); f.cy(3.8, 0.8, [0, 9.4, 0], DONG, 'Metal'); lights.push({ p: f.at([0, 9, 4]), k: 12, c: [1, 0.8, 0.45] }); f.moc('TruChuong', [0, 0, 6]); };
K = KT; tru(-46, Y + 0.7, 78); K = 1; for (const [x, z] of TRU) tru(x, 0, z); K = KT; nhom = 'Khac';
for (const [x, y, z, b, k] of [[40, Y + 0.7, 70, 3, 'laudai'], [-14, Y + 104 + 1.7, -30, 3, 'laudai'], [60, Y + 0.7, -70, 2, 'laudai'], [-250, 0, 24, 2, 'quy'], [150, 0, -226, 2, 'quy'], [-140, 0, -190, 2, 'go'], [246, 0, 60, 1, 'go'], [-262, 0, 134, 1, 'go'], [60, 0, -250, 1, 'go'], [374, 0, 50, 2, 'go'], [-120, 0, 250, 1, 'go']]) G.moc('Ruong', [x, y, z], { Bac: b, Kieu: k });
for (const [x, y, z, b] of [[0, 0, 240, 1], [-140, 0, 196, 1], [150, 0, 180, 1], [-222, 0, 60, 2], [-60, Y + 0.7, 40, 3], [64, Y + 0.7, 20, 3]]) G.moc('Trai', [x, y, z], { Bac: b });
G.moc('TamBanDo', [0, 0, 0]);

// ===== ghi file =====
export const soNhaDung = soNha;
if (process.argv[1] && path.resolve(process.argv[1]) === fileURLToPath(import.meta.url)) {
  const dem = {}; for (const p of parts) dem[p.nhom] = (dem[p.nhom] || 0) + 1; console.log(parts.length, 'khối,', soNha, 'nhà,', lights.length, 'đèn,', marks.length, 'mốc', JSON.stringify(dem));
  if (parts.length > 14000) throw new Error('quá 14.000 khối');
  if (fs.existsSync(out) && !process.argv.includes('--lam-lai')) { console.log('BỎ QUA (đã có):', out); process.exit(0); }
  const V = v => v.map(q => Math.round(q * 1000) / 1000), hinh = { $className: 'Folder' }, moc = { $className: 'Folder' };
  const base = (p, R, s) => ({ Size: V(s), CFrame: { CFrame: { position: V(p), orientation: R.map(q => q.map(v => Math.round(v * 1e6) / 1e6)) } }, Anchored: true, TopSurface: 'Smooth', BottomSurface: 'Smooth' });
  parts.forEach((p, i) => { (hinh[p.nhom] ??= { $className: 'Model' })['K' + i] = { $className: p.cls, $properties: { ...base(p.p, p.R, p.s), Color: p.c.map(v => v / 255), Material: p.m, Transparency: p.tr, CanCollide: p.va, CanTouch: false, CanQuery: p.va, CastShadow: p.bong, ...(p.shape ? { Shape: p.shape } : {}) } }; });
  lights.forEach((l, i) => { (hinh.Den ??= { $className: 'Folder' })['Den' + i] = { $className: 'Part', $properties: { ...base(l.p, rot(), [0.5, 0.5, 0.5]), Transparency: 1, CanCollide: false, CanTouch: false, CanQuery: false, CastShadow: false }, Sang: { $className: 'PointLight', $properties: { Color: l.c, Range: Math.min(60, l.k * 1.8), Brightness: 1.4, Shadows: false } } }; });
  const so = {}; for (const m of marks) { const n = m.ten === 'TamBanDo' || m.ten === 'ChuongLon' ? m.ten : m.ten + (so[m.ten] = (so[m.ten] || 0) + 1); moc[n] = { $className: 'Part', $properties: { ...base(m.p, m.R, [2, 1, 2]), Transparency: 1, CanCollide: false, CanTouch: false, CanQuery: false, CastShadow: false }, ...(Object.keys(m.a).length ? { $attributes: Object.fromEntries(Object.entries(m.a).map(([k, v]) => [k, v])) } : {}) }; } console.log(JSON.stringify(so));
  fs.mkdirSync(tmp, { recursive: true }); const pj = path.join(tmp, 'Map1.project.json'); fs.writeFileSync(pj, JSON.stringify({ name: 'Map1_BanDo', tree: { $className: 'Model', Moc: moc, Hinh: hinh } }));
  execFileSync('D:/tools/rojo/rojo.exe', ['build', pj, '-o', out], { stdio: 'inherit' });
}
