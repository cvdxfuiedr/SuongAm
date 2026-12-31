// Ba món riêng của Map 3 ra art/Map3_Do.rbxm: BuaXich (vũ khí), Du_giaidoc (Lọ Giải Độc, đồ dùng), Bua_vooc (bùa Vỏ Ốc Chìm).
// node tools/tao-do-map3.mjs [--lam-lai]    luôn vẽ ảnh thử ra tmp/do-map3.png; tệp art có rồi thì chỉ ghi đè khi --lam-lai
// Luật như VuKhi10 và DoVat9: vũ khí có khối "Cam" ở chỗ tay nắm, thân hướng +Y, -Z là phía dưới khi buông tay nên xích võng về -Z. Đồ dùng, bùa: "Goc" ở tâm, cao khoảng 1,6 stud
import fs from 'node:fs'; import path from 'node:path'; import { execFileSync } from 'node:child_process'; import { ve, ghiPng } from './ve-thu.mjs';
const root = path.resolve(import.meta.dirname, '..'), tmp = path.join(root, 'tmp'); fs.mkdirSync(tmp, { recursive: true });
const D = Math.PI / 180, r4 = v => Math.round(v * 1e4) / 1e4, cheo = (a, b) => [a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0]], tru = (a, b) => a.map((v, i) => v - b[i]), dai = v => Math.hypot(...v), nor = v => v.map(x => x / dai(v)), cong = (a, b, k = 1) => a.map((v, i) => v + b[i] * k);
const xoay = (x = 0, y = 0, z = 0) => { const [a, b, c] = [x * D, y * D, z * D], [ca, sa, cb, sb, cc, sc] = [Math.cos(a), Math.sin(a), Math.cos(b), Math.sin(b), Math.cos(c), Math.sin(c)]; return [[cb * cc, -cb * sc, sb], [ca * sc + sa * sb * cc, ca * cc - sa * sb * sc, -sa * cb], [sa * sc - ca * sb * cc, sa * cc + ca * sb * sc, ca * cb]]; };
const p = (s, c, mau, m, o = {}) => ({ $className: o.cls || 'Part', $properties: { Size: s.map(r4), CFrame: { CFrame: { position: c.map(r4), orientation: (o.R || xoay(...(o.rot || []))).map(h => h.map(r4)) } }, Color: mau.map(v => v / 255), Material: m, Anchored: true, CanCollide: false, CanQuery: false, CanTouch: false, CastShadow: false, Transparency: o.tr ?? 0, TopSurface: 'Smooth', BottomSurface: 'Smooth' }, ...(o.kids || {}) });
// khung có trục Y theo hướng d; doan: thanh từ a tới b
const khung = (d, ra = [0, 0, 1]) => { const y = nor(d); if (Math.abs(y[0] * ra[0] + y[1] * ra[1] + y[2] * ra[2]) > 0.95) ra = [1, 0, 0]; const x = nor(cheo(y, ra)), z = cheo(x, y); return [0, 1, 2].map(i => [x[i], y[i], z[i]]); };
const doan = (a, b, w, mau, m, o = {}) => p([w[0], dai(tru(b, a)) + (o.thua ?? 0.06), w[1]], a.map((v, i) => (v + b[i]) / 2), mau, m, { ...o, R: khung(tru(b, a), o.ra) });
const gom = () => { const g = { $className: 'Model' }; let i = 0; return [g, (n, x) => { g[n + ++i] = x; }]; }, tang = (n, s) => p(s, [0, 0, 0], [255, 0, 255], 'SmoothPlastic', { tr: 1 });
const SAT = [92, 94, 98], TOI = [54, 54, 60], GI = [112, 74, 52], DONG = [120, 104, 70], XANH = [86, 124, 108], GO = [78, 66, 54], VAI = [92, 86, 72], REU = [58, 78, 52], XUONG = [196, 184, 158];

// ===== Búa Xích: cán gỗ trôi dạt quấn vải, xích gỉ võng, đầu là quả lắc chuông vỡ mọc gai =====
const [BuaXich, B] = gom(); BuaXich.Cam = tang('Cam', [0.3, 0.3, 0.3]);
B('Can', p([0.4, 2.6, 0.4], [0, 0.5, 0], GO, 'Wood')); B('Can', p([0.36, 2.5, 0.36], [0, 0.5, 0], GO, 'Wood', { rot: [0, 45, 0] }));
for (const [y, g] of [[-0.45, 8], [-0.1, -7], [0.25, 9], [0.6, -8]]) B('Quan', p([0.54, 0.26, 0.54], [0, y, 0], VAI, 'Fabric', { rot: [g, 0, g / 2] }));
B('Chuoi', p([0.62, 0.42, 0.62], [0, -0.92, 0], TOI, 'Metal', { rot: [0, 45, 0] })); B('Chuoi', p([0.34, 0.3, 0.34], [0, -1.2, 0], GI, 'CorrodedMetal'));
B('Dai', p([0.56, 0.24, 0.56], [0, 1.05, 0], GI, 'CorrodedMetal')); B('Dai', p([0.62, 0.5, 0.62], [0, 1.7, 0], TOI, 'Metal')); B('Dai', p([0.7, 0.14, 0.7], [0, 1.55, 0], GI, 'CorrodedMetal', { rot: [0, 45, 0] }));
for (const k of [-1, 1]) B('Moc', p([0.12, 0.5, 0.26], [k * 0.17, 2.12, 0], SAT, 'Metal')); B('Moc', p([0.46, 0.14, 0.26], [0, 2.36, 0], SAT, 'Metal'));
const DAU = [0, 4.75, -0.78], DUONG = [[0, 2.22, 0], [0, 2.62, -0.13], [0, 3, -0.3], [0, 3.38, -0.47], [0, 3.76, -0.6], [0, 4.12, -0.69]]; // hơi võng: buông tay xuôi thì đầu búa vẫn trên mặt đất
for (let i = 0; i + 1 < DUONG.length; i++) { const a = DUONG[i], b = DUONG[i + 1], u = nor(tru(b, a)), R = khung(u, [1, 0, 0]), ngang = [0, 1, 2].map(j => R[j][i % 2 ? 0 : 2]), l = dai(tru(b, a)) + 0.16, g = a.map((v, j) => (v + b[j]) / 2), mau = i % 3 === 1 ? GI : SAT, m = i % 3 === 1 ? 'CorrodedMetal' : 'Metal';
  for (const k of [-1, 1]) { B('Mat', p([0.13, l, 0.13], cong(g, ngang, k * 0.15), mau, m, { R })); B('Mat', p(i % 2 ? [0.36, 0.13, 0.13] : [0.13, 0.13, 0.36], cong(g, u, k * (l / 2 - 0.06)), mau, m, { R })); } }
const Q = 0.74, c = (v, mau, m, rot) => p(v.map(e => e * Q), DAU, mau, m, { rot }); B('Khuyen', p([0.36, 0.42, 0.36], cong(DAU, [0, -0.62, 0.05]), GI, 'CorrodedMetal'));
B('Dau', c([1.36, 1.36, 1.36], TOI, 'Metal', [0, 45, 0])); B('Dau', c([1.3, 1.3, 1.3], [70, 70, 76], 'Metal', [45, 0, 0])); B('Dau', c([1.3, 1.3, 1.3], TOI, 'Metal', [0, 0, 45]));
B('Vanh', c([1.98, 0.26, 1.98], DONG, 'CorrodedMetal', [0, 22.5, 0])); B('Vanh', c([1.98, 0.24, 1.98], XANH, 'CorrodedMetal', [0, 67.5, 0]));
for (const d of [[0, 1, 0], [1, 0.45, 0], [-1, 0.45, 0], [0, 0.45, 1], [0, 0.45, -1], [0.75, -0.5, 0.75], [-0.75, -0.5, 0.75], [0.75, -0.5, -0.75], [-0.75, -0.5, -0.75]]) { const u = nor(d), a = cong(DAU, u, 0.56), b = cong(DAU, u, 0.9), e = cong(DAU, u, 1.2); B('Gai', doan(a, b, [0.32, 0.32], SAT, 'Metal')); B('Gai', doan(b, e, [0.16, 0.16], XUONG, 'Metal')); }
B('Reu', p([0.3, 0.08, 0.6], cong(DAU, [0.3, -0.3, -0.8]), REU, 'Fabric', { rot: [0, 20, 8] })); B('Reu', p([0.2, 0.08, 0.45], cong(DAU, [-0.2, -0.36, -0.75]), REU, 'Fabric', { rot: [0, -20, -6] }));

// ===== Lọ Giải Độc: lọ vuông vai xuôi, nước ngà, một con đỉa khô bên trong, thẻ vải vẽ dấu =====
const [Du_giaidoc, L] = gom(); Du_giaidoc.Goc = tang('Goc', [1, 1, 1]);
const KINH = [198, 214, 190], NUOC = [226, 206, 132];
L('Than', p([0.94, 0.86, 0.94], [0, -0.3, 0], KINH, 'Glass', { tr: 0.55 })); L('Nuoc', p([0.74, 0.62, 0.74], [0, -0.38, 0], NUOC, 'SmoothPlastic')); L('Day', p([1.02, 0.14, 1.02], [0, -0.76, 0], TOI, 'Metal'));
for (const [r, y] of [[0, 0.2], [90, 0.2], [180, 0.2], [270, 0.2]]) { const s = Math.sin(r * D), c = Math.cos(r * D); L('Vai', p([0.94, 0.22, 0.3], [s * 0.32, y, c * 0.32], KINH, 'Glass', { cls: 'WedgePart', tr: 0.45, rot: [0, r + 180, 0] })); }
L('Co', p([0.4, 0.44, 0.4], [0, 0.42, 0], KINH, 'Glass', { tr: 0.4 })); L('Nut', p([0.46, 0.3, 0.46], [0, 0.72, 0], [92, 40, 36], 'Slate', { rot: [0, 12, 0] })); L('Nut', p([0.3, 0.16, 0.3], [0, 0.92, 0], [112, 50, 42], 'Slate', { rot: [0, 40, 0] })); L('Day', p([0.52, 0.12, 0.52], [0, 0.4, 0], VAI, 'Fabric', { rot: [6, 20, 0] }));
for (const [a, b] of [[[-0.32, -0.62, -0.36], [-0.1, -0.5, -0.37]], [[-0.1, -0.5, -0.37], [-0.24, -0.32, -0.37]], [[-0.24, -0.32, -0.37], [-0.12, -0.12, -0.36]]]) L('Dia', doan(a, b, [0.15, 0.14], [58, 26, 30], 'Slate'));
L('The', p([0.44, 0.5, 0.05], [0.24, -0.24, -0.53], XUONG, 'Fabric', { rot: [0, 0, -9] })); L('The', p([0.08, 0.3, 0.05], [0.24, -0.24, -0.56], [60, 108, 82], 'Fabric', { rot: [0, 0, -9] })); L('The', p([0.28, 0.08, 0.05], [0.24, -0.22, -0.56], [60, 108, 82], 'Fabric', { rot: [0, 0, -9] })); L('Day', doan([0.12, 0.38, -0.24], [0.22, 0, -0.52], [0.06, 0.06], VAI, 'Fabric'));

// ===== Vỏ Ốc Chìm: ốc xoắn ghép từ khối to dần, miệng ốc sáng xanh nhạt, dây da đeo cổ, hàu bám =====
const [Bua_vooc, O] = gom(); Bua_vooc.Goc = tang('Goc', [1, 1, 1]);
const VO = [[176, 160, 134], [150, 132, 112], [196, 180, 152]], N = 13; let cuoi;
for (let i = 0; i < N; i++) { const g = (-90 + (N - 1 - i) * 52) * D, k = 0.87 ** (N - 1 - i), r = 0.34 * k, s = 0.74 * k + 0.04, y = 0.86 - 1.2 * k; O('Vo', p([s, s * 0.86, s * 1.02], [Math.cos(g) * r, y, Math.sin(g) * r], VO[i % 3], i % 3 === 1 ? 'Slate' : 'Limestone', { rot: [8, -(N - 1 - i) * 52, 10] })); cuoi = [Math.cos(g), Math.sin(g), y]; }
O('Dinh', p([0.12, 0.34, 0.12], [0.01, 0.72, 0], VO[2], 'Limestone', { rot: [0, 45, 0] }));
O('Mieng', p([0.7, 0.8, 0.2], [0.04, -0.4, -0.72], VO[2], 'Limestone', { rot: [-12, -8, -16] })); O('Long', p([0.4, 0.52, 0.12], [0.03, -0.39, -0.79], [126, 214, 204], 'Neon', { rot: [-12, -8, -16], tr: 0.1 })); O('Mieng', p([0.24, 0.4, 0.24], [0.2, -0.82, -0.6], VO[0], 'Limestone', { rot: [-20, 0, 22] }));
for (const [x, y, z, r] of [[-0.4, -0.05, -0.34, 20], [-0.44, -0.42, -0.42, 50], [0.44, -0.1, -0.2, 10]]) O('Hau', p([0.18, 0.18, 0.18], [x, y, z], [124, 128, 120], 'Slate', { rot: [r, r, 30] })); O('Reu', p([0.16, 0.5, 0.05], [-0.34, -0.86, -0.34], REU, 'Fabric', { rot: [10, 0, 8] }));
const DAY = [[0.12, 0.62, 0], [0.42, 0.95, 0.04], [0.34, 1.32, 0.04], [0, 1.48, 0.04], [-0.34, 1.32, 0.04], [-0.42, 0.95, 0.04], [-0.12, 0.62, 0]]; DAY.slice(1).forEach((b, i) => O('Day', doan(DAY[i], b, [0.08, 0.08], [66, 48, 38], 'Fabric'))); O('Hat', p([0.2, 0.2, 0.2], [0.42, 0.95, 0.04], DONG, 'CorrodedMetal', { rot: [45, 0, 35] })); O('Hat', p([0.2, 0.2, 0.2], [-0.42, 0.95, 0.04], XANH, 'CorrodedMetal', { rot: [45, 0, 35] }));

const MON = { BuaXich, Du_giaidoc, Bua_vooc }, khoi = m => Object.values(m).filter(e => e?.$properties && e.$properties.Transparency < 1).map(e => ({ cls: e.$className, s: e.$properties.Size, p: e.$properties.CFrame.CFrame.position, R: e.$properties.CFrame.CFrame.orientation, c: e.$properties.Color.map(v => v * 255), m: e.$properties.Material }));
const W = 460, anh = Buffer.alloc(W * 3 * W * 2 * 3); Object.entries(MON).forEach(([ten, m], i) => { const k = khoi(m); console.log(ten, k.length, 'khối'); if (k.length > 60) throw Error(ten + ' quá 60 khối');
  for (const [h, ngang] of [[0, 35], [1, 80]]) { const { rgb } = ve(ten === 'Du_giaidoc' ? k.filter(e => e.m !== 'Glass') : k, W, W, { ngang, ngang2: 15, nen: [92, 98, 96] }); for (let y = 0; y < W; y++) rgb.copy(anh, ((h * W + y) * 3 * W + i * W) * 3, y * W * 3, (y + 1) * W * 3); } });
ghiPng(path.join(tmp, 'do-map3.png'), W * 3, W * 2, anh);
const ra = path.join(root, 'art', 'Map3_Do.rbxm'); if (fs.existsSync(ra) && !process.argv.includes('--lam-lai')) console.log('tệp art có rồi, không ghi:', ra);
else { const pj = path.join(tmp, 'Map3_Do.project.json'); fs.writeFileSync(pj, JSON.stringify({ name: 'Map3_Do', tree: { $className: 'Folder', ...MON } })); execFileSync('D:/tools/rojo/rojo.exe', ['build', pj, '-o', ra], { stdio: 'inherit' }); }
