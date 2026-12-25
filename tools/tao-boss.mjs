// Sinh bản THÔ hai boss mới + hiệu ứng của chúng: art/CoThuTro.rbxm, art/NuHoangGuong.rbxm, art/HieuUngMoi.rbxm.
// File nào đã có thì BỎ QUA, không bao giờ ghi đè đồ người khác sửa. Chạy: node tools/tao-boss.mjs
// Tên bộ phận khai ở src/shared/ArtNames.luau (A.BOSS). Mỗi bộ phận có khối tàng hình "Khop" = điểm xoay. Chân ở y = 0, mặt nhìn -Z.
import fs from 'node:fs'; import path from 'node:path'; import { execFileSync } from 'node:child_process';
const root = path.resolve(import.meta.dirname, '..'), tmp = path.join(root, 'tmp', 'boss'); fs.mkdirSync(tmp, { recursive: true });
const D = Math.PI / 180, rgb = c => c.map(v => v / 255);
function rot(x = 0, y = 0, z = 0) { // CFrame.Angles(x,y,z) = Rx*Ry*Rz
  const [a, b, c] = [x * D, y * D, z * D], [ca, sa, cb, sb, cc, sc] = [Math.cos(a), Math.sin(a), Math.cos(b), Math.sin(b), Math.cos(c), Math.sin(c)];
  return [[cb * cc, -cb * sc, sb], [ca * sc + sa * sb * cc, ca * cc - sa * sb * sc, -sa * cb], [sa * sc - ca * sb * cc, sa * cc + ca * sb * sc, ca * cb]];
}
const part = (size, pos, color, material, o = {}) => ({ $className: o.wedge ? 'WedgePart' : 'Part', $properties: {
  Size: size, CFrame: { CFrame: { position: pos, orientation: o.m || rot(...(o.rot || [])) } }, Color: rgb(color), Material: material, Anchored: true, CanCollide: false,
  Transparency: o.tr ?? 0, Reflectance: o.ref ?? 0, CastShadow: o.shadow ?? true, TopSurface: 'Smooth', BottomSurface: 'Smooth', ...(o.shape ? { Shape: o.shape } : {}) }, ...(o.kids || {}) });
const mark = (pos, size = [0.4, 0.4, 0.4]) => part(size, pos, [255, 0, 255], 'SmoothPlastic', { tr: 1, shadow: false });
const sub = (a, b) => a.map((v, i) => v - b[i]), len = v => Math.hypot(...v), nor = v => v.map(x => x / len(v)), cross = (a, b) => [a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0]];
// khối dài từ điểm a tới b (trục Y chạy dọc). w = [rộng, dày], ra = hướng mặt trước của khối
const seg = (a, b, w, color, material, o = {}) => { const y = nor(sub(b, a)); let z = o.ra || [0, 0, 1]; if (Math.abs(y[0] * z[0] + y[1] * z[1] + y[2] * z[2]) > 0.95) z = [1, 0, 0];
  const x = nor(cross(y, z)); z = cross(x, y); return part([w[0], len(sub(b, a)) + (o.thua ?? 0.3), w[1]], a.map((v, i) => (v + b[i]) / 2), color, material, { ...o, m: [0, 1, 2].map(i => [x[i], y[i], z[i]]) }); };
const bag = khop => { const g = { $className: 'Model', Khop: mark(khop) }; let i = 0; return [g, (n, p) => { g[n + ++i] = p; }]; };
const count = t => Object.entries(t).reduce((n, [k, v]) => n + (k[0] === '$' || typeof v !== 'object' ? 0 : (/Part$/.test(v.$className) && k !== 'Khop' ? 1 : 0) + count(v)), 0);
const build = (name, tree) => {
  const out = path.join(root, 'art', name + '.rbxm'); console.log(name, count(tree), 'khối');
  if (fs.existsSync(out)) return console.log('BỎ QUA (đã có):', name);
  const pj = path.join(tmp, name + '.project.json'); fs.writeFileSync(pj, JSON.stringify({ name, tree }));
  execFileSync('D:/tools/rojo/rojo.exe', ['build', pj, '-o', out], { stdio: 'inherit' });
};
let s = 11; const rnd = () => (s = (s * 1103515245 + 12345) % 2147483648) / 2147483648;

// ===== Cổ Thụ Tro: thân cháy rỗng ruột, sừng cành, hai tay cành dài =====
{ const CHAY = [36, 30, 29], VO = [62, 48, 41], VO2 = [80, 62, 51], TRO = [134, 129, 123], THAN = [255, 112, 38], THAN_TOI = [206, 62, 22], nl = { shadow: false };
  const [goc, G] = bag([0, 0, 0]);
  G('Gốc', part([8.6, 3.4, 8.6], [0, 1.5, 0], CHAY, 'Wood')); G('Gốc', part([8.4, 3, 8.4], [0, 1.3, 0], VO, 'Wood', { rot: [0, 45, 0] }));
  for (let i = 0; i < 8; i++) { const a = (i * 45 + 12 + rnd() * 14) * D, l = 7.6 + rnd() * 2.4, k = 1.5 + rnd() * 0.7, p = (r, y, t = 0) => [Math.sin(a + t) * r, y, Math.cos(a + t) * r], b = rnd() * 0.36 - 0.18;
    G('Re', seg(p(2.8, 3), p(6, 0.9, b / 2), [k * 1.25, k], i % 2 ? VO : CHAY, 'Wood')); G('Re', seg(p(5.8, 0.95, b / 2), p(l, 0.1, b), [k * 0.8, k * 0.7], i % 3 ? CHAY : VO, 'Wood')); }
  for (const a of [28, 118, 205, 292]) G('KheThan', part([0.9, 0.5, 3.4], [Math.sin(a * D) * 5, 0.5, Math.cos(a * D) * 5], THAN_TOI, 'Neon', { rot: [0, a, 0], ...nl }));

  const [than, T] = bag([0, 3, 0]);
  T('Thân', part([6.8, 5.4, 6.2], [0, 5.2, 0], CHAY, 'Wood', { rot: [0, 8, 0] })); T('Thân', part([6.2, 5.2, 5.8], [0, 5.4, 0.1], VO, 'Wood', { rot: [0, 50, 2] }));
  T('Thân', part([6, 5, 5], [0.2, 9.8, 0.5], CHAY, 'Wood', { rot: [2, -4, 1] })); T('Thân', part([5.4, 5.2, 5.2], [0.1, 10, 0.6], VO, 'Wood', { rot: [0, 44, -2] }));
  T('Vai', part([8, 3.6, 4.8], [0, 13.9, 0.4], CHAY, 'Wood', { rot: [0, 0, 3] })); T('Vai', part([6.2, 4.2, 5.4], [0, 14.4, 0.5], VO, 'Wood', { rot: [0, 38, 0] }));
  // mặt: hốc miệng há rực than, hai mắt xếch, gờ mày nặng
  T('HocMieng', part([3.4, 4.6, 1], [0.1, 7.2, -2.95], [16, 11, 11], 'Slate')); T('RuotThan', part([2.6, 3.7, 0.5], [0.1, 6.9, -3.35], THAN_TOI, 'Neon', { ...nl, kids: { Den: { $className: 'PointLight', $properties: { Color: rgb([255, 120, 50]), Range: 26, Brightness: 1.8, Shadows: false } } } })); T('RuotThan', part([1.5, 2.3, 0.4], [0.1, 6.4, -3.6], THAN, 'Neon', nl));
  for (const [x, y, h, z] of [[-1.15, 8.6, 1.9, 10], [-0.2, 8.9, 1.5, -4], [0.8, 8.7, 2.1, -8], [1.5, 8.2, 1.4, -14]]) T('Rang', part([0.55, h, 0.7], [x, y, -3.75], VO2, 'Wood', { rot: [0, 0, z] }));
  for (const [x, y, h, z] of [[-1, 5.3, 1.7, -8], [0.1, 5, 1.3, 3], [1.1, 5.4, 1.8, 10]]) T('Rang', part([0.6, h, 0.7], [x, y, -3.8], CHAY, 'Wood', { rot: [0, 0, z] }));
  for (const k of [-1, 1]) { T('Mat', part([1.7, 0.62, 0.5], [k * 1.55, 11.2, -2.75], THAN, 'Neon', { rot: [0, k * -10, k * 24], ...nl })); T('GoMay', seg([k * 0.3, 11.2, -3.2], [k * 2.9, 12.8, -2.4], [0.9, 1.2], CHAY, 'Wood')); T('GoMa', seg([k * 2.5, 10.4, -2.7], [k * 2, 4.2, -3.1], [1, 1.1], VO2, 'Wood')); }
  T('SongMui', seg([0.1, 12.2, -2.6], [0.1, 9.5, -3.3], [0.9, 0.8], VO2, 'Wood'));
  for (const [a, y, h, w] of [[60, 7, 8, 1.3], [110, 8, 10, 1.4], [175, 8.4, 10, 1.6], [290, 8.2, 9.6, 1.2]]) T('VoCay', part([w, h, 0.9], [Math.sin((a + 90) * D) * 3.35, y, Math.cos((a + 90) * D) * 3.2 + 0.2], a % 4 ? VO2 : VO, 'Wood', { rot: [0, a + 90, rnd() * 8 - 4] }));
  for (const [x, y, z, h, r] of [[-3.1, 8.6, -2.1, 3.6, 12], [3, 7, -2.2, 3, -10], [2.2, 9.5, 3.4, 5, 8], [-2, 7.4, 3.3, 4.4, -12]]) T('VetNut', part([0.34, h, 0.4], [x, y, z], THAN, 'Neon', { rot: [0, 0, r], ...nl }));
  for (const [x, z, w] of [[-3.1, 0.2, 2.6], [2.6, 1.4, 2.8]]) T('TroPhu', part([w, 0.5, w], [x, 15.9, z], TRO, 'Sand', { rot: [0, rnd() * 60, 0] }));

  // tán: hai sừng cành cháy trụi, chẽ nhọn, đầu còn than
  const [tan, N] = bag([0, 15.5, 0.4]);
  N('Ngon', seg([0, 14.8, 0.6], [0.6, 19.4, 1.2], [2.6, 2.4], CHAY, 'Wood')); N('Ngon', seg([0.5, 19, 1.1], [-0.2, 22.4, 1.8], [1.3, 1.2], VO, 'Wood')); N('NgonNhon', seg([-0.2, 22.2, 1.8], [0.5, 24.8, 2], [0.6, 0.6], CHAY, 'Wood'));
  for (const k of [-1, 1]) { const m = k < 0 ? 1 : 0.88, P = (x, y, z) => [k * x * m, 15 + (y - 15) * m, z], th = (a, b, w, c = CHAY) => N('Sung', seg(P(...a), P(...b), [w, w * 0.9], c, 'Wood'));
    th([1.6, 15, 0.5], [4.4, 18.6, 0.2], 2, VO); th([4.2, 18.3, 0.2], [7.6, 20.6, -0.6], 1.45); th([7.4, 20.4, -0.6], [8.8, 24.6, -0.4], 0.95, VO); th([8.7, 24.3, -0.4], [7.6, 27.4, 0.2], 0.5);
    th([4.6, 18.7, 0.2], [4.3, 23, 0.8], 0.9); th([4.3, 22.8, 0.8], [5.6, 25.8, 1.2], 0.48, VO); th([7.3, 20.5, -0.5], [10.8, 21.8, -1.2], 0.75); th([10.6, 21.7, -1.2], [12.2, 24, -1.4], 0.42, VO); th([6, 19.6, 0], [6.4, 22.6, -1.8], 0.55);
    for (const q of [[7.6, 27.5, 0.2], [5.6, 25.9, 1.2], [12.2, 24.1, -1.4], [6.4, 22.7, -1.8]]) N('DomThan', part([0.55, 0.9, 0.55], P(...q), THAN, 'Neon', { rot: [20, 30, 10], ...nl })); }

  // tay: buông thẳng xuống, bắp trên ngắn, cẳng to dần thành bàn tay rễ
  const arm = (k, big) => { const x = k * 4.6, e = k * 5.6, [tay, A] = bag([x, 14.2, 0.2]), [cang, C] = bag([e, 8.2, 0]);
    A('BuouVai', part([3, 2.8, 3], [x, 14.2, 0.2], VO, 'Wood', { rot: [20, 30, k * 20] })); A('BapTay', seg([x, 14, 0.2], [e, 8.2, 0], [1.9 * big, 1.9 * big], CHAY, 'Wood')); A('VoTay', seg([x + k * 0.8, 13.4, -0.3], [e + k * 0.7, 8.8, -0.4], [0.7, 1.3], VO2, 'Wood')); A('TroVai', part([2.2, 0.4, 2.2], [x, 15.7, 0.3], TRO, 'Sand', { rot: [0, 20, k * 16] }));
    const c = [e + k * 0.2, 1.4, -0.2]; C('Khuyu', part([2.1 * big, 2.1 * big, 2.1 * big], [e, 8.2, 0], VO, 'Wood', { rot: [35, 20, 0] })); C('Cang', seg([e, 8, 0], c, [2 * big, 2 * big], CHAY, 'Wood')); C('VoCang', seg([e + k * 0.9, 7.2, -0.5], [e + k * 1, 2.2, -0.7], [0.8, 1.5], VO2, 'Wood')); C('NutCang', seg([e - k * 0.4, 6.6, -1.05 * big], [e + k * 0.2, 2.6, -1.1 * big], [0.36, 0.3], THAN, 'Neon', nl)); C('BanTay', part([2.7 * big, 1.9, 2.5 * big], [c[0], 1.2, c[2]], VO, 'Wood', { rot: [0, 30, 0] }));
    for (const [dx, dz, l] of [[-1.1, -0.9, 3.4], [0, -1.3, 3.9], [1.1, -0.9, 3.5], [0.9, 1, 2.8]]) { const f0 = [c[0] + dx * big, 0.7, c[2] + dz * big], f1 = [c[0] + dx * 1.7 * big, 0.7 - l * 0.45, c[2] + dz * 1.5 * big], f2 = [c[0] + dx * 1.4 * big, 0.7 - l, c[2] + dz * 1.2 * big]; C('NgonTay', seg(f0, f1, [0.75, 0.75], CHAY, 'Wood')); C('Vuot', seg(f1, f2, [0.45, 0.45], VO2, 'Wood')); }
    return [tay, cang]; };
  const [t1, c1] = arm(-1, 0.92), [t2, c2] = arm(1, 1.12);
  build('CoThuTro', { $className: 'Model', Goc: goc, Than: than, Tan: tan, TayTrai: t1, CangTrai: c1, TayPhai: t2, CangPhai: c2 }); }

// mảnh gương nhọn đầu: nêm tam giác, chân ở a, mũi ở b, bề rộng trải theo hướng ngang
const manh = (a, b, rong, ngang, color, material, o = {}) => seg(a, b, [0.14, rong], color, material, { ...o, wedge: true, ra: ngang });
// ===== Nữ Hoàng Gương: váy chuông gương vỡ, mặt là tấm gương trơn, vòng gương lớn sau lưng, gươm gương dài =====
{ const VAI = [35, 36, 54], VAI2 = [52, 54, 80], BAC = [186, 194, 208], KINH = [150, 186, 216], SANG = [204, 228, 255], DONG = [150, 128, 84], DA = [208, 208, 218], nl = { shadow: false }, kinh = { ref: 0.35, shadow: false };
  const [vay, V] = bag([0, 5.4, 0]), at = (a, r, y) => [Math.sin(a * D) * r, y, Math.cos(a * D) * r];
  V('Hong', part([1.9, 1, 1.5], [0, 5.1, 0], VAI, 'Fabric'));
  for (let i = 0; i < 10; i++) { const a = i * 36, ra = at(a, 1, 0); V('TaVay', seg(at(a, 0.75, 5.2), at(a, 1.75, 2.7), [1.15, 0.35], i % 2 ? VAI : VAI2, 'Fabric', { ra })); V('TaVay', seg(at(a, 1.7, 2.9), at(a, 3, 0.35 + (i % 2) * 0.3), [1.95, 0.32], i % 2 ? VAI2 : VAI, 'Fabric', { ra })); }
  for (let i = 0; i < 10; i++) { const a = i * 36 + 18; V('ManhVay', manh(at(a, 3.3, 0.15), at(a, 2, 3 + (i % 3) * 0.6), 1, at(a + (i % 2 ? 90 : -90), 1, 0), KINH, 'Glass', kinh)); }
  for (const x of [-1, 0, 1]) V('DuoiVay', seg([x * 1, 2.2, 2.2], [x * 1.9, 0.2, 5.6 - Math.abs(x) * 0.7], [1.5, 0.2], x ? VAI : VAI2, 'Fabric', { ra: [0, 1, 0] }));

  const [than, T] = bag([0, 5.4, 0]);
  T('Eo', part([1.3, 1.5, 1], [0, 6, 0], VAI, 'Fabric')); T('DaiEo', part([1.6, 0.3, 1.25], [0, 5.5, 0], DONG, 'Metal')); T('Nguc', part([2, 1.9, 1.3], [0, 7.6, 0], VAI2, 'Fabric')); T('GiapNguc', part([0.95, 1.7, 0.3], [-0.45, 7.6, -0.68], BAC, 'Metal', { rot: [0, 16, 8] })); T('GiapNguc', part([0.95, 1.7, 0.3], [0.45, 7.6, -0.68], BAC, 'Metal', { rot: [0, -16, -8] })); T('NgocNguc', part([0.4, 0.6, 0.3], [0, 7.9, -0.88], SANG, 'Neon', { rot: [0, 0, 45], ...nl }));
  T('Co', part([0.5, 1, 0.5], [0, 8.9, 0], DA, 'SmoothPlastic'));
  for (const k of [-1, 1]) { T('CauVai', part([1, 0.7, 1.2], [k * 1.3, 8.5, 0], BAC, 'Metal', { rot: [0, 0, k * -20] })); T('GaiVai', manh([k * 1.3, 8.6, 0.1], [k * 2.8, 10.6, 0.4], 0.8, [k, -0.6, 0], KINH, 'Glass', kinh)); T('GaiVai', manh([k * 1.4, 8.4, 0], [k * 3.2, 9.2, 0.2], 0.6, [0, -1, 0], KINH, 'Glass', kinh)); }
  for (const a of [-44, -22, 0, 22, 44]) T('CoAo', seg([Math.sin(a * D) * 0.6, 8.4, 0.55], [Math.sin(a * D) * 1.9, 9 + Math.cos(a * D) * 1.7, 1], [0.6, 0.14], a % 44 ? VAI2 : BAC, a % 44 ? 'Fabric' : 'Metal'));

  const [dau, H] = bag([0, 9.2, 0]);
  H('Dau', part([1.15, 1.7, 1.2], [0, 10.1, 0.05], VAI, 'SmoothPlastic')); for (const [ten, w, z, mau, vl, o] of [['VienGuong', 1.36, -0.62, DONG, 'Metal', {}], ['MatGuong', 1.06, -0.7, SANG, 'Neon', nl]]) { H(ten, part([w, 1.25, 0.2], [0, 10.1, z], mau, vl, o)); for (const y of [10.72, 9.48]) H(ten, part([w * 0.707, w * 0.707, 0.2], [0, y, z], mau, vl, { rot: [0, 0, 45], ...o })); } // mặt = tấm gương hình thoi dài
  for (const [x, y, h, z] of [[0.24, 10.75, 0.8, -26], [0.12, 10.12, 0.7, 34], [-0.08, 9.5, 0.75, -14]]) H('VetNut', part([0.08, h, 0.1], [x, y, -0.82], VAI, 'SmoothPlastic', { rot: [0, 0, z], ...nl }));
  H('MangToc', part([1.6, 3.4, 0.35], [0, 9.2, 0.8], VAI, 'Fabric', { rot: [-9, 0, 0] })); for (const k of [-1, 1]) H('MangToc', part([0.35, 2.6, 0.9], [k * 0.75, 9.6, 0.35], VAI2, 'Fabric', { rot: [0, 0, k * 7] }));
  H('ChanMien', part([1.5, 0.3, 1.5], [0, 10.95, 0], DONG, 'Metal')); for (const [a, h] of [[-64, 1.3], [-38, 1.9], [0, 3], [38, 1.9], [64, 1.3]]) H('GaiMien', manh([Math.sin(a * D) * 0.6, 11, -Math.cos(a * D) * 0.4], [Math.sin(a * D) * 1.5, 11 + h, -Math.cos(a * D) * 0.35], 0.6, [a < 0 ? 1 : -1, 0, 0], a % 38 ? BAC : KINH, a % 38 ? 'Metal' : 'Glass', kinh));

  const [vong, O] = bag([0, 8.4, 1.5]), q = (a, r) => [Math.sin(a * D) * r, 8.4 + Math.cos(a * D) * r, 1.5];
  for (let i = 0; i < 12; i++) { const a = i * 30; O('Vanh', seg(q(a - 15, 3.1), q(a + 15, 3.1), [0.28, 0.24], DONG, 'Metal', { thua: 0.1, ...nl })); O('ManhVong', manh(q(a, 3.1), q(a + (i % 2 ? 4 : -4), i % 3 ? 4.7 : 6), i % 3 ? 1.3 : 1.2, [Math.cos(a * D) * (i % 2 ? 1 : -1), -Math.sin(a * D) * (i % 2 ? 1 : -1), 0], i % 3 ? KINH : SANG, i % 3 ? 'Glass' : 'Neon', i % 3 ? kinh : nl)); }

  const arm = k => { const [g, A] = bag([k * 1.4, 8.4, 0]); A('TayAo', seg([k * 1.4, 8.4, 0], [k * 1.7, 6.8, 0], [0.62, 0.62], VAI2, 'Fabric')); A('GangTay', seg([k * 1.7, 6.8, 0], [k * 1.8, 5.1, 0], [0.5, 0.5], BAC, 'Metal')); A('BanTay', part([0.42, 0.7, 0.5], [k * 1.8, 4.8, 0], DA, 'SmoothPlastic')); A('OngTay', seg([k * 1.7, 6.9, 0.3], [k * 2, 4, 1.1], [0.8, 0.14], VAI, 'Fabric')); return g; };
  const [guom, S] = bag([1.8, 4.8, 0]);
  S('Chuoi', part([0.24, 1.5, 0.24], [1.8, 5, 0], VAI, 'Fabric')); S('Chuoi', part([0.45, 0.45, 0.45], [1.8, 5.85, 0], DONG, 'Metal', { rot: [45, 0, 45] })); S('ChanGuom', part([0.3, 0.26, 2], [1.8, 4.3, 0], DONG, 'Metal')); S('Luoi', part([0.16, 4.4, 0.95], [1.8, 2.1, 0], KINH, 'Glass', kinh)); S('SongGuom', part([0.2, 4.6, 0.22], [1.8, 2, 0], SANG, 'Neon', nl)); S('MuiGuom', part([0.15, 0.68, 0.68], [1.8, -0.1, 0], KINH, 'Glass', { rot: [45, 0, 0], ...kinh }));
  build('NuHoangGuong', { $className: 'Model', Vay: vay, Than: than, Dau: dau, Vong: vong, TayTrai: arm(-1), TayPhai: arm(1), Guom: guom }); }

// ===== dấu báo đòn dưới đất (code đổi cỡ, màu theo boss) + hạt, tiếng. SoHat = số hạt phun 1 lần, Rate dùng cho lửa cháy lâu =====
{ const ns = (...k) => ({ NumberSequence: { keypoints: k.map(([time, value]) => ({ time, value, envelope: 0 })) } }), cs = c => ({ ColorSequence: { keypoints: [0, 1].map(time => ({ time, color: rgb(c) })) } });
  const em = (n, c, o = {}) => ({ $className: 'ParticleEmitter', $attributes: { SoHat: n }, $properties: { Enabled: false, Rate: o.rate ?? 0, Texture: `rbxasset://textures/particles/${o.khoi ? 'smoke' : 'sparkles'}_main.dds`, Color: cs(c), Size: ns([0, o.s ?? 0.6], [1, o.e ?? 0]), Transparency: ns([0, o.khoi ? 0.4 : 0], [1, 1]), Lifetime: { NumberRange: [o.l ?? 0.25, (o.l ?? 0.25) * 1.8] }, Speed: { NumberRange: [(o.v ?? 14) * 0.5, o.v ?? 14] }, SpreadAngle: o.len ? [16, 16] : [180, o.flat ? 8 : 180], Acceleration: [0, o.g ?? -20, 0], LightEmission: o.khoi ? 0 : 0.8, Rotation: { NumberRange: [0, 360] } } });
  const snd = (f, sp, v) => ({ $className: 'Sound', $properties: { SoundId: `rbxasset://sounds/${f}`, PlaybackSpeed: sp, Volume: v, RollOffMaxDistance: 120 } }), NO = 'impact_explosion_03.mp3', DAP = 'action_jump_land.mp3';
  const fx = k => ({ ...mark([0, 0, 0], [1, 1, 1]), ...k }), nl = { shadow: false }, nam = { shadow: false, shape: 'Cylinder', rot: [0, 0, 90] }, CAM = [255, 110, 40], LAM = [160, 205, 255], TRO = [86, 80, 78];
  const lua = { Lua: em(0, [255, 130, 50], { rate: 26, s: 1.5, v: 6, g: 5, l: 0.45, len: 1 }), Khoi: em(0, [64, 56, 54], { khoi: 1, rate: 4, s: 1.2, e: 3, v: 5, g: 3, l: 0.8, len: 1 }) };
  build('HieuUngMoi', { $className: 'Folder',
    VachBao: part([4, 0.1, 30], [0, 0, 0], CAM, 'Neon', { ...nl, tr: 0.72 }), VachDay: part([4, 0.12, 30], [0, 0, 0], CAM, 'Neon', { ...nl, tr: 0.35 }),
    VongBao: part([0.1, 10, 10], [0, 0, 0], CAM, 'Neon', { ...nam, tr: 0.72 }), VongDay: part([0.12, 10, 10], [0, 0, 0], CAM, 'Neon', { ...nam, tr: 0.35 }), VienBao: part([4, 0.22, 0.45], [0, 0, 0], CAM, 'Neon', { ...nl, tr: 0.05 }),
    LuaVach: part([4, 0.14, 30], [0, 0, 0], [214, 70, 24], 'Neon', { ...nl, tr: 0.35, kids: lua }), LuaVong: part([0.14, 10, 10], [0, 0, 0], [214, 70, 24], 'Neon', { ...nam, tr: 0.35, kids: lua }),
    ReNhon: part([1.3, 5, 1.6], [0, 0, 0], [58, 44, 38], 'Wood', { ...nl, wedge: true }), SongRe: part([3, 2, 1.6], [0, 0, 0], [84, 62, 48], 'Wood', { ...nl, wedge: true }), ManhBay: part([1.3, 0.3, 3.6], [0, 0, 0], [196, 226, 255], 'Neon', { ...nl, tr: 0.1 }),
    BongDen: part([0.08, 6.6, 6.6], [0, 0, 0], [3, 3, 7], 'SmoothPlastic', { ...nam, tr: 0.05 }), VienBong: part([0.06, 7.3, 7.3], [0, 0, 0], [206, 214, 232], 'Neon', { ...nam, tr: 0.45 }),
    LuaRoi: fx({ Lua: em(20, [255, 140, 60], { s: 1.4, v: 18, l: 0.4 }), Khoi: em(6, TRO, { khoi: 1, s: 2, e: 5, v: 8, g: 2, l: 0.5 }), Tieng: snd(NO, 1.5, 0.6) }), ReNo: fx({ Dat: em(24, [92, 74, 62], { khoi: 1, s: 1.6, e: 4, v: 18, g: -6, l: 0.5 }), Than: em(12, [255, 130, 60], { v: 22 }), Tieng: snd(NO, 0.85, 0.8) }),
    GuongVo: fx({ Manh: em(34, [206, 230, 255], { s: 0.9, v: 26, l: 0.4 }), Tieng: snd(NO, 2.9, 0.7), Tieng2: snd('volume_slider.ogg', 1.9, 0.8) }), TanBien: fx({ Bui: em(26, LAM, { s: 0.7, v: 9, g: 6, l: 0.5 }), Tieng: snd('volume_slider.ogg', 1.3, 0.7) }), HienRa: fx({ Bui: em(26, [230, 240, 255], { s: 1, v: 16, g: 0, l: 0.3 }), Tieng: snd(DAP, 1.8, 0.8) }) }); }
