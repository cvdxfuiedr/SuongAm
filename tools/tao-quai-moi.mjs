// Sinh bản THÔ của art/QuaiMoi.rbxm: 3 đội quân lâu đài, 4 boss ngoài map, 2 boss hầm, 2 boss nóc, bọ đeo bùa. File đã có thì BỎ QUA, không ghi đè.
// Chạy:             node tools/tao-quai-moi.mjs [--ra <file khác>]
// Làm lại:          node tools/tao-quai-moi.mjs --lam-lai     (MẤT mọi sửa tay trong file đó)
// Xem dáng:         node tools/xem-quai.mjs KhongLoDa         Góc xoay từng đòn: src/shared/MobPoses.luau
// Luật hình: chân ở y = 0, mặt nhìn -Z, mỗi bộ phận 1 Model có khối "Khop" (điểm xoay), vũ khí vẽ đứng thẳng, Khop của VuKhi là chỗ tay nắm.
import fs from 'node:fs'; import path from 'node:path'; import { execFileSync } from 'node:child_process';
const root = path.resolve(import.meta.dirname, '..'), tmp = path.join(root, 'tmp', 'quai-moi'), arg = process.argv.slice(2);
const out = arg.includes('--ra') ? path.resolve(arg[arg.indexOf('--ra') + 1]) : path.join(root, 'art', 'QuaiMoi.rbxm');
if (fs.existsSync(out) && !arg.includes('--lam-lai')) { console.log('BỎ QUA (đã có):', out); process.exit(0); }

// ===== đồ nghề (rút gọn từ tools/tao-ban-do-tho.mjs) =====
const D = Math.PI / 180, r4 = v => Math.round(v * 1e4) / 1e4, shade = (c, k) => c.map(v => Math.max(0, Math.min(255, Math.round(v * k))));
function rot(x = 0, y = 0, z = 0) { // CFrame.Angles(x,y,z), độ
  const [a, b, c] = [x * D, y * D, z * D], [ca, sa, cb, sb, cc, sc] = [Math.cos(a), Math.sin(a), Math.cos(b), Math.sin(b), Math.cos(c), Math.sin(c)];
  return [[cb * cc, -cb * sc, sb], [ca * sc + sa * sb * cc, ca * cc - sa * sb * sc, -sa * cb], [sa * sc - ca * sb * cc, sa * cc + ca * sb * sc, ca * cb]].map(r => r.map(r4));
}
// p(cỡ, chỗ, màu, chất liệu, { rot, cls, shape, tr, shadow, kids })
const p = (size, pos, color, material = 'Fabric', o = {}) => ({ $className: o.cls || 'Part', $properties: { Size: size.map(r4), CFrame: { CFrame: { position: pos.map(r4), orientation: rot(...(o.rot || [])) } }, Color: color.map(v => v / 255), Material: material, Anchored: true,
  CanCollide: false, CanQuery: false, CanTouch: false, CastShadow: o.shadow ?? true, Transparency: o.tr ?? 0, TopSurface: 'Smooth', BottomSurface: 'Smooth', ...(o.shape ? { Shape: o.shape } : {}) }, ...(o.kids || {}) });
const w = (size, pos, c, m, r = [], o = {}) => p(size, pos, c, m, { cls: 'WedgePart', rot: r, ...o }); // nêm: cao dần về +Z
const cy = (d, h, pos, c, m, o = {}) => p([h, d, d], pos, c, m, { shape: 'Cylinder', rot: [0, 0, 90], ...o }), ball = (d, pos, c, m, o = {}) => p([d, d, d], pos, c, m, { shape: 'Ball', ...o });
const glow = (size, pos, c, o = {}) => p(size, pos, c, 'Neon', { shadow: false, ...o });
const limb = (khop, parts) => ({ $className: 'Model', Khop: p([0.3, 0.3, 0.3], khop, [255, 0, 255], 'SmoothPlastic', { tr: 1, shadow: false }), ...parts });
const lamp = (c, range, b) => ({ Den: { $className: 'PointLight', $properties: { Color: c.map(v => v / 255), Range: range, Brightness: b, Shadows: false } } });
const GO_DAM = [52, 42, 38], GO = [74, 61, 52], DA = [96, 98, 106], DA_TOI = [68, 70, 79], REU = [62, 72, 60], SAT = [92, 97, 108], SAT_TOI = [50, 53, 62], DONG = [138, 112, 66], VAI = [70, 28, 34], VAI_XAM = [78, 76, 78], THAN_HONG = [255, 128, 52], TOI = [18, 18, 23], XUONG = [150, 142, 124], MA = [126, 196, 168]; // MA: lục nhợt như khe sáng ở cửa hầm mộ
const F = 'Fabric', S = 'Slate', M = 'Metal', G = 'CorrodedMetal', B = 'Cobblestone', V = 'Wood';

// phóng cả con theo tỉ lệ k (vẽ ở cỡ người cao 7,7 rồi phóng)
const big = (k, o) => { for (const [n, v] of Object.entries(o)) { if (n === '$properties') { if (v.Size) { v.Size = v.Size.map(x => r4(x * k)); v.CFrame.CFrame.position = v.CFrame.CFrame.position.map(x => r4(x * k)); } } else if (v && typeof v === 'object' && !Array.isArray(v)) big(k, v); } return o; };
// thân người dựng sẵn: b bề ngang, s nửa vai, than/tay/chan màu + chất liệu, giap = có miếng vai, ống chân sắt
function nguoi({ b = 1, s = 1.35, than, tay, chan, giap = null, da = TOI, m = F, mt = F, mc = F, day = GO_DAM }) {
  const T = {}, tayTen = ['TayTrai', 'TayPhai'], chanTen = ['ChanTrai', 'ChanPhai'];
  T.Than = limb([0, 3.3, 0], { Hong: p([1.8 * b, 1.1, 1.25 * b], [0, 3.6, 0], shade(than, 0.8), m), DaiLung: p([1.95 * b, 0.35, 1.4 * b], [0, 4.2, 0], day, F), Bung: p([1.65 * b, 0.9, 1.15 * b], [0, 4.7, 0], shade(than, 0.85), m), Nguc: p([2.4 * b, 1.6, 1.5 * b], [0, 5.6, 0], than, m) });
  T.Dau = limb([0, 6.4, 0], {});
  [-1, 1].forEach((d, i) => { const x = d * (s + 0.25);
    T[tayTen[i]] = limb([d * s, 6, 0], { Bap: p([0.72 * b, 1.5, 0.82 * b], [x, 5.3, 0], shade(tay, 0.85), mt), Cang: p([0.76 * b, 1.4, 0.86 * b], [x, 3.95, 0], tay, mt), Ban: p([0.65 * b, 0.65, 0.7 * b], [x, 2.95, 0], da, F), ...(giap ? { Vai: ball(1.35 * b, [d * (s + 0.12), 6.1, 0], giap, G) } : {}) });
    T[chanTen[i]] = limb([d * 0.6 * b, 3.3, 0], { Dui: p([0.86 * b, 1.6, 0.96 * b], [d * 0.6 * b, 2.5, 0], shade(chan, 0.85), mc), Ong: p([0.82 * b, 1.4, 0.92 * b], [d * 0.6 * b, 1, 0], chan, mc), Ung: p([0.86 * b, 0.42, 1.5 * b], [d * 0.6 * b, 0.21, -0.25], TOI, M), ...(giap ? { Goi: ball(0.95 * b, [d * 0.6 * b, 1.75, -0.08], giap, G) } : {}) });
  });
  T.VuKhi = limb([s + 0.25, 2.95, -0.1], {}); T.tay = s + 0.25;
  return T;
}
const mix = (T, o) => { const { tay, ...r } = T; for (const [k, v] of Object.entries(o)) Object.assign(r[k], v); return { $className: 'Model', ...r }; };
const LUA = [255, 120, 44], LANH = [140, 190, 230], VANG = [214, 176, 92], MAU = [84, 24, 26], TIM = [150, 110, 220], TRO = [122, 116, 112];

// ===== 3 đội quân lâu đài =====
// Hiệp sĩ sắt: giáp kín, khiên tháp bên trái, chùy ngắn
let T = nguoi({ b: 1.15, s: 1.5, than: SAT_TOI, tay: SAT_TOI, chan: SAT_TOI, giap: SAT, m: G, mt: M, mc: M }), x = T.tay;
const HiepSiSat = big(0.88, mix(T, {
  Than: { SongNguc: w([2, 0.5, 1.3], [0, 5.6, -1.05], SAT, G, [-90, 0, 0]), Co: cy(1.3, 0.5, [0, 6.4, 0], SAT, M), VatTruoc: p([1.1, 2.4, 0.14], [0, 2.6, -0.8], MAU, F), Choang: p([2.7, 4.6, 0.2], [0, 4, 0.98], MAU, F, { rot: [-7, 0, 0] }) },
  Dau: { Mu: cy(1.25, 1.35, [0, 7.05, 0], SAT, G), Khe: glow([0.9, 0.12, 0.12], [0, 7.2, -0.64], LUA), Song: p([0.14, 1.2, 0.2], [0, 6.95, -0.66], SAT_TOI, M), Chop: w([0.3, 0.9, 1.5], [0, 8, 0.05], MAU, F) },
  TayTrai: { Khien: p([0.35, 4.2, 2.5], [-x - 0.65, 3.7, -0.3], SAT_TOI, G), VienKhien: p([0.4, 0.35, 2.7], [-x - 0.68, 5.7, -0.3], DONG, G), VienDuoi: p([0.4, 0.35, 2.7], [-x - 0.68, 1.7, -0.3], DONG, G), Num: ball(0.9, [-x - 0.9, 3.8, -0.3], DONG, G) },
  VuKhi: { Can: p([0.32, 3.6, 0.32], [x, 4.1, -0.1], GO_DAM, V), Dau: p([1, 1.2, 1], [x, 6.1, -0.1], SAT, G), Gai1: p([1.5, 0.35, 0.35], [x, 6.1, -0.1], SAT_TOI, M), Gai2: p([0.35, 0.35, 1.5], [x, 6.1, -0.1], SAT_TOI, M), Mui: w([0.4, 0.7, 0.4], [x, 7, -0.1], SAT_TOI, M) } }));

// Kẻ ném vạc: to bè, mặt nạ sắt, lưng cõng thùng than đỏ, tay xách vạc
T = nguoi({ b: 1.4, s: 1.75, than: [70, 58, 52], tay: [92, 76, 68], chan: GO_DAM, da: [84, 68, 60] }); x = T.tay;
const KeNemVac = big(1.02, mix(T, {
  Than: { TapDe: p([2.3, 3.2, 0.2], [0, 3.6, -1.1], [58, 42, 36], F), Bung2: ball(3, [0, 4.6, -0.3], [78, 64, 58], F), ThungLung: cy(2.4, 2.6, [0, 5.4, 1.8], SAT_TOI, G), Than_: glow([1.9, 0.2, 1.9], [0, 6.75, 1.8], LUA, { shape: 'Block', kids: lamp([255, 130, 60], 14, 1.2) }), Day1: p([0.35, 2.6, 2.6], [-1, 5.6, 0.4], GO_DAM, F, { rot: [0, 0, 14] }), Day2: p([0.35, 2.6, 2.6], [1, 5.6, 0.4], GO_DAM, F, { rot: [0, 0, -14] }) },
  Dau: { So: ball(1.3, [0, 6.9, -0.2], [92, 76, 68], F), MatNa: p([1.1, 1.1, 0.3], [0, 6.85, -0.8], SAT_TOI, G), Mat1: glow([0.2, 0.14, 0.1], [-0.25, 7, -0.98], LUA), Mat2: glow([0.2, 0.14, 0.1], [0.25, 7, -0.98], LUA) },
  TayPhai: { Bao: p([1.2, 0.5, 1.3], [x, 4.2, 0], SAT_TOI, G) }, TayTrai: { Bao: p([1.2, 0.5, 1.3], [-x, 4.2, 0], SAT_TOI, G) },
  VuKhi: { Quai: p([0.16, 1.2, 1.5], [x, 3.4, -0.1], SAT, M), Vac: cy(2.3, 1.7, [x, 4.7, -0.1], SAT_TOI, G), Mieng: cy(2.6, 0.3, [x, 5.6, -0.1], SAT, G), Lua: glow([1.7, 0.3, 1.7], [x, 5.75, -0.1], LUA, { kids: lamp([255, 130, 60], 12, 1.2) }) } }));

// Vệ binh lễ: áo lễ trắng ngà dài, mũ nhọn che mặt, giáo dài có cờ
T = nguoi({ b: 0.95, s: 1.25, than: [150, 142, 126], tay: [128, 120, 106], chan: TOI, giap: DONG }); x = T.tay;
const VeBinhLe = big(0.82, mix(T, {
  Than: { Vay1: p([2.1, 1.5, 1.7], [0, 2.5, 0], [138, 130, 114], F), Vay2: p([2.4, 1.3, 2], [0, 1.4, 0], [116, 108, 96], F), Dai: p([0.6, 3.8, 0.16], [0, 3.6, -0.96], MAU, F), KhanVai: p([2.7, 0.6, 1.7], [0, 6.2, 0], MAU, F), Dia: cy(0.8, 0.14, [0, 5.6, -0.84], VANG, M, { rot: [0, 90, 0] }) },
  Dau: { MatNa: p([1, 1.2, 0.9], [0, 6.95, 0], VANG, M), Khe: p([0.12, 0.9, 0.1], [0, 6.9, -0.5], TOI, M), Mu1: p([1.15, 1, 1.05], [0, 7.8, 0.05], [138, 130, 114], F), Mu2: w([1.1, 1.4, 0.55], [0, 8.8, -0.2], [138, 130, 114], F), Mu3: w([1.1, 1.4, 0.55], [0, 8.8, 0.35], [138, 130, 114], F, [0, 180, 0]) },
  VuKhi: { Can: p([0.24, 9, 0.24], [x, 4.6, -0.1], GO_DAM, V), Luoi: p([0.16, 1.7, 0.7], [x, 9.7, -0.1], SAT, M), Mui: w([0.16, 0.9, 0.7], [x, 11, -0.1], SAT, M), Chac: p([0.24, 0.24, 1.7], [x, 8.8, -0.1], DONG, G), Co: p([0.08, 1.6, 1.1], [x, 7.7, 0.6], MAU, F) } }));

// ===== boss ngoài map =====
// Khổng lồ phủ rêu: tảng đá chồng lên nhau, tay quá gối, lưng mọc cả cây chết
const khoi = (size, at, c = DA_TOI, r = [], o = {}) => p(size, at, c, S, { rot: r, ...o });
const KhongLoDa = { $className: 'Model',
  Than: limb([0, 5, 0], { Hong: khoi([4, 2.2, 3.2], [0, 5.4, 0], shade(DA_TOI, 0.9), [0, 8, 0]), Bung: khoi([4.6, 2, 3.4], [0, 7.2, 0], DA_TOI, [0, -6, 4]), Nguc: khoi([7.2, 3.2, 4.4], [0, 9.2, 0.2], DA, [4, 5, 0]), Vai1: khoi([2.8, 2.4, 3], [-3.4, 10.2, 0], DA_TOI, [0, 14, 12]), Vai2: khoi([3, 2.6, 3], [3.4, 10.2, 0], DA_TOI, [0, -10, -10]), Gu: khoi([4.6, 1.8, 2.6], [0, 11, 1.2], shade(DA_TOI, 0.85), [-14, 0, 0]),
    Reu1: p([5, 0.5, 3.2], [-0.6, 11.7, 1], REU, 'Grass', { rot: [-10, 0, 3] }), Reu2: p([2.4, 0.4, 2.4], [3.4, 11.4, 0], REU, 'Grass', { rot: [0, 0, -10] }), Reu3: p([3, 1.6, 0.3], [-1.2, 8.9, -2.1], REU, 'Grass', { rot: [4, 0, 6] }), Cay1: p([0.5, 3.2, 0.5], [-1.2, 13, 1.6], GO_DAM, V, { rot: [-14, 0, 14] }), Cay2: p([0.3, 1.8, 0.3], [-2, 14.2, 1.9], GO_DAM, V, { rot: [0, 0, 46] }), Cay3: p([0.3, 1.6, 0.3], [-1.1, 14.6, 2.1], GO_DAM, V, { rot: [0, 0, -22] }), Khe: glow([0.35, 1.7, 0.3], [0.5, 9.2, -2.15], LANH, { rot: [0, 0, 18] }), Khe2: glow([0.3, 1.2, 0.3], [1.1, 8.4, -2.1], LANH, { rot: [0, 0, -30] }) }),
  Dau: limb([0, 10.4, -1.6], { So: khoi([2.2, 2, 2.2], [0, 10.9, -2.2], DA, [0, 6, 0]), Ham: khoi([1.8, 0.8, 1.8], [0, 9.8, -2.5], DA_TOI), Mat1: glow([0.4, 0.26, 0.2], [-0.5, 11, -3.36], LANH), Mat2: glow([0.4, 0.26, 0.2], [0.5, 11, -3.36], LANH), Reu: p([2, 0.4, 1.8], [0, 12, -2.1], REU, 'Grass') }),
  ...Object.fromEntries([[-1, 'TayTrai'], [1, 'TayPhai']].map(([d, n]) => [n, limb([d * 4, 10, 0], { Bap: khoi([2, 3.4, 2.2], [d * 4.6, 8.2, 0], DA_TOI, [0, 0, d * 6]), Khuyu: khoi([1.6, 1.2, 1.7], [d * 4.8, 6.3, 0], shade(DA_TOI, 0.8), [0, 30, 0]), Cang: khoi([2.5, 3, 2.6], [d * 4.9, 4.5, 0], DA, [0, d * 12, 0]), Nam: khoi([2.9, 2, 2.9], [d * 4.9, 2.3, -0.2], DA_TOI, [0, 20, 0]), Reu: p([2.2, 0.3, 2], [d * 4.7, 10, 0], REU, 'Grass') })])),
  ...Object.fromEntries([[-1, 'ChanTrai'], [1, 'ChanPhai']].map(([d, n]) => [n, limb([d * 1.4, 5, 0], { Dui: khoi([2, 2.6, 2.3], [d * 1.5, 3.8, 0], shade(DA_TOI, 0.85), [0, d * 10, 0]), Ong: khoi([2.3, 2.4, 2.6], [d * 1.6, 1.7, 0], DA_TOI), Ban: khoi([2.5, 0.8, 3.4], [d * 1.6, 0.4, -0.4], DA) })])) };

// Sói đầu đàn: lưng gù lông dựng, ba vệt sẹo đỏ, một tai cụt
const LONG = [58, 56, 64], LONG2 = [40, 38, 46], LONG3 = [84, 82, 90], G2 = 'Fabric';
const chanSoi = (n, d, z, sau) => limb([d * 1.15, 3.6, z], { Dui: p([1, sau ? 2.2 : 1.9, sau ? 1.7 : 1.3], [d * 1.25, 3, z], LONG, G2, { rot: [sau ? 14 : -4, 0, 0] }), Ong: p([0.7, 1.8, 0.8], [d * 1.25, 1.3, z + (sau ? 0.35 : 0)], LONG2, G2, { rot: [sau ? -12 : 4, 0, 0] }), Ban: p([0.95, 0.5, 1.4], [d * 1.25, 0.25, z - 0.2], LONG2, G2), Vuot: p([0.8, 0.2, 0.4], [d * 1.25, 0.12, z - 1], XUONG, S) });
const SoiXam = { $className: 'Model',
  Than: limb([0, 4, 0], { Nguc: p([2.9, 2.8, 3.2], [0, 4.3, -1.3], LONG, G2, { rot: [6, 0, 0] }), Lung: p([2.5, 2.2, 3.4], [0, 4.1, 1.5], LONG, G2, { rot: [-4, 0, 0] }), Mong: p([2.3, 2, 1.6], [0, 4, 3.2], LONG2, G2), Bung: p([2, 0.6, 4.4], [0, 2.95, 0.6], LONG3, G2), Bom1: w([2.6, 1.4, 1.8], [0, 6, -1.6], LONG2, G2, [0, 180, 0]), Bom2: w([2, 1.1, 1.7], [0, 5.8, -0.2], LONG2, G2, [0, 180, 0]), Bom3: w([1.4, 0.8, 1.6], [0, 5.4, 1.4], LONG2, G2, [0, 180, 0]),
    Seo1: glow([0.12, 0.2, 2.2], [1.49, 4.9, -1.2], [190, 48, 40], { rot: [24, 0, 0] }), Seo2: glow([0.12, 0.2, 2.2], [1.49, 4.4, -1.2], [190, 48, 40], { rot: [24, 0, 0] }), Seo3: glow([0.12, 0.2, 2], [1.49, 3.9, -1.2], [190, 48, 40], { rot: [24, 0, 0] }), Lao: p([0.2, 3, 0.2], [-1, 6.4, 0.9], GO, V, { rot: [30, 0, 24] }) }),
  Dau: limb([0, 4.9, -2.7], { Co: p([1.9, 1.9, 1.6], [0, 5, -3], LONG2, G2, { rot: [-14, 0, 0] }), So: p([1.7, 1.5, 1.7], [0, 5.3, -4], LONG, G2), Mom: p([0.95, 0.8, 1.6], [0, 5, -5.4], LONG3, G2), Mui: p([0.5, 0.35, 0.3], [0, 5.3, -6.25], TOI, M), Ham: p([0.8, 0.3, 1.4], [0, 4.45, -5.2], LONG2, G2, { rot: [10, 0, 0] }), Rang: p([0.8, 0.25, 1.2], [0, 4.62, -5.4], XUONG, S), Mat1: glow([0.12, 0.22, 0.34], [-0.86, 5.5, -4.5], [240, 190, 80]), Mat2: glow([0.12, 0.22, 0.34], [0.86, 5.5, -4.5], [240, 190, 80]), Tai1: w([0.5, 1.1, 0.6], [-0.6, 6.5, -3.7], LONG2, G2), Tai2: w([0.5, 0.45, 0.6], [0.6, 6.2, -3.7], LONG2, G2) }),
  ChanTT: chanSoi('TT', -1, -1.9), ChanTP: chanSoi('TP', 1, -1.9), ChanST: chanSoi('ST', -1, 2.7, 1), ChanSP: chanSoi('SP', 1, 2.7, 1),
  Duoi: limb([0, 4.6, 3.8], { D1: p([0.9, 0.9, 1.8], [0, 4.4, 4.6], LONG2, G2, { rot: [16, 0, 0] }), D2: p([1.1, 1.1, 1.8], [0, 3.8, 6], LONG, G2, { rot: [28, 0, 0] }) }) };

// Mụ phù thủy tro: váy rách phủ tro, mũ sừng, gậy có chậu than
const dai = (c, m, r = 1) => ({ Vay1: p([2.4 * r, 1.6, 1.9 * r], [0, 2.4, 0], c, m), Vay2: p([2.9 * r, 1.5, 2.4 * r], [0, 1.1, 0.05], shade(c, 0.82), m) });
T = nguoi({ b: 0.92, s: 1.2, than: [52, 46, 52], tay: [58, 52, 58], chan: TOI, da: XUONG }); x = T.tay;
const PhuThuyTro = big(0.94, mix(T, {
  Than: { ...dai([46, 40, 46], F), Khan: p([2.6, 0.7, 1.7], [0, 6.2, 0.1], TRO, F), Rach1: p([0.7, 4.6, 0.18], [-0.8, 3.6, 1], TRO, F, { rot: [-9, 0, -6] }), Rach2: p([0.8, 5, 0.18], [0.5, 3.4, 1.05], shade(TRO, 0.7), F, { rot: [-11, 0, 5] }), ChuoiXuong: p([1.3, 0.24, 0.24], [0, 5.5, -0.82], XUONG, S), Tan: glow([0.4, 0.4, 0.2], [0, 5, -0.76], LUA) },
  Dau: { Mat: p([0.95, 1.1, 0.95], [0, 6.95, 0], shade(XUONG, 0.8), S), Toc: p([1.2, 2, 0.5], [0, 6.6, 0.55], TRO, F), Mat1: glow([0.2, 0.12, 0.1], [-0.22, 7, -0.5], LUA), Mat2: glow([0.2, 0.12, 0.1], [0.22, 7, -0.5], LUA), Vanh: cy(2.2, 0.16, [0, 7.55, 0], TOI, F), Sung1: p([0.3, 1.5, 0.3], [-0.8, 8.2, 0], XUONG, S, { rot: [0, 0, 28] }), Sung2: p([0.3, 1.5, 0.3], [0.8, 8.2, 0], XUONG, S, { rot: [0, 0, -28] }) },
  VuKhi: { Gay: p([0.3, 7.4, 0.3], [x, 4.4, -0.1], GO_DAM, V), Chau: cy(1.4, 0.7, [x, 8.3, -0.1], SAT_TOI, G), Lua: glow([1, 1, 1], [x, 9, -0.1], LUA, { rot: [30, 0, 45], kids: lamp([255, 140, 70], 22, 1.8) }), Xuong: p([1.2, 0.2, 0.2], [x, 7.4, -0.1], XUONG, S, { rot: [0, 0, 20] }) } }));

// Kỵ sĩ mất ngựa: giáp xanh rỉ, mào lông dài, khiên vai, thương dài hai tay, yên ngựa đeo lưng
T = nguoi({ b: 1.12, s: 1.45, than: [62, 74, 82], tay: [56, 66, 74], chan: SAT_TOI, giap: [96, 112, 120], m: G, mt: M, mc: M }); x = T.tay;
const KySiGiao = big(1.02, mix(T, {
  Than: { SongNguc: w([2, 0.6, 1.4], [0, 5.6, -1.1], [96, 112, 120], G, [-90, 0, 0]), Co: cy(1.2, 0.5, [0, 6.4, 0], SAT, M), Yen: p([2, 1.2, 1], [0, 5.4, 1.3], GO_DAM, F, { rot: [-10, 0, 0] }), YenDai: p([0.3, 2.6, 1.8], [0.9, 5, 0.6], GO_DAM, F, { rot: [0, 0, -20] }), Vat1: p([0.2, 2.4, 1.3], [-1.2, 2.8, 0], [44, 62, 84], F, { rot: [0, 0, -6] }), Vat2: p([0.2, 2.4, 1.3], [1.2, 2.8, 0], [44, 62, 84], F, { rot: [0, 0, 6] }), VatTruoc: p([0.9, 2.2, 0.14], [0, 2.7, -0.8], [44, 62, 84], F) },
  Dau: { Mu: cy(1.2, 1.3, [0, 7, 0], [96, 112, 120], G), Mom: w([0.9, 0.9, 0.7], [0, 6.85, -0.8], SAT, G, [0, 180, 0]), Khe: glow([0.9, 0.12, 0.12], [0, 7.25, -0.62], LANH), Mao1: p([0.2, 1, 1.6], [0, 8.1, 0.2], [44, 62, 84], F, { rot: [-14, 0, 0] }), Mao2: p([0.2, 0.8, 2], [0, 7.8, 1.3], [44, 62, 84], F, { rot: [30, 0, 0] }) },
  TayTrai: { KhienVai: p([0.4, 2, 2.2], [-x - 0.6, 5.4, 0], [62, 74, 82], G, { rot: [0, 0, -10] }) },
  VuKhi: { Can: p([0.4, 6, 0.4], [x, 3.4, -0.1], GO_DAM, V), Chan: cy(1.5, 0.5, [x, 4.6, -0.1], SAT, G), Non1: p([0.7, 2.6, 0.7], [x, 7.6, -0.1], [96, 112, 120], G), Non2: p([0.46, 2.6, 0.46], [x, 10, -0.1], SAT, G), Mui: w([0.4, 1.2, 0.4], [x, 11.8, -0.1], SAT, M), Khac: glow([0.76, 0.2, 0.76], [x, 8.8, -0.1], LANH) } }));

// ===== boss hầm =====
// Đồ tể hầm rượu: bụng phệ, tạp dề máu, bao tải trùm đầu, dao phay to bằng người
T = nguoi({ b: 1.5, s: 1.95, than: [112, 88, 78], tay: [118, 94, 84], chan: [62, 52, 48], da: [96, 76, 68] }); x = T.tay;
const DoTe = big(1.1, mix(T, {
  Than: { Bung2: ball(3.6, [0, 4.7, -0.4], [118, 94, 84], F), TapDe: p([2.6, 3.8, 0.22], [0, 3.8, -2.15], [122, 108, 92], F, { rot: [5, 0, 0] }), Mau1: p([1.5, 1.6, 0.1], [0.3, 4, -2.3], MAU, F, { rot: [5, 0, 14] }), Moc1: p([0.2, 1.4, 0.2], [-1.5, 3.1, -1.1], SAT, M, { rot: [0, 0, 12] }), Moc2: p([0.2, 1.2, 0.2], [-1.9, 3.2, -0.8], SAT, M), Lung: p([0.4, 3, 0.3], [0.9, 5.6, 1.2], GO_DAM, F, { rot: [0, 0, 34] }) },
  Dau: { Bao: p([1.5, 1.6, 1.5], [0, 6.9, -0.2], [128, 112, 88], F, { rot: [0, 0, 4] }), Dinh: w([1.3, 0.7, 1.2], [0, 8, -0.1], [112, 96, 76], F), DayCo: p([1.6, 0.22, 1.6], [0, 6.2, -0.2], GO_DAM, F), Mat1: glow([0.26, 0.2, 0.1], [-0.32, 7.05, -0.98], [230, 90, 50]), Mat2: p([0.4, 0.4, 0.08], [0.34, 7.05, -0.97], TOI, F) },
  TayPhai: { Quan: p([1.2, 0.5, 1.4], [x, 4.4, 0], XUONG, F) },
  VuKhi: { Can: p([0.4, 2.2, 0.4], [x, 3.2, -0.1], GO_DAM, V), Luoi: p([0.24, 4, 2.2], [x, 6.2, -0.6], SAT, G), Song: p([0.34, 4.1, 0.4], [x, 6.2, 0.5], SAT_TOI, M), Me: p([0.28, 0.7, 0.8], [x, 7.6, -1.5], TOI, M), Vet: p([0.27, 1.8, 0.9], [x, 5.6, -1.3], MAU, F) } }));

// Cai ngục kéo xích: áo da dài, mũ lồng sắt, xích quấn người, gậy xích quả tạ
T = nguoi({ b: 1.15, s: 1.5, than: [48, 44, 50], tay: [44, 40, 46], chan: TOI, giap: SAT_TOI }); x = T.tay;
const CaiNgucXich = big(1.02, mix(T, {
  Than: { ...dai([42, 38, 44], F, 0.95), Xich1: p([0.34, 3.4, 0.3], [0, 5.3, -1], SAT, M, { rot: [0, 0, 44] }), Xich2: p([0.34, 3.4, 0.3], [0, 5.3, -1], SAT, M, { rot: [0, 0, -44] }), ChumChia: cy(0.9, 0.12, [-1.1, 3.7, -0.9], DONG, G, { rot: [0, 90, 0] }), Chia: p([0.12, 0.8, 0.12], [-1.1, 3.1, -0.95], DONG, G), XichLung: p([2, 0.34, 0.4], [0, 6, 1], SAT, M) },
  Dau: { Mat: p([0.9, 1, 0.9], [0, 6.95, 0], TOI, F), Day: cy(1.6, 0.2, [0, 6.4, 0], SAT, G), Nap: cy(1.6, 0.25, [0, 7.8, 0], SAT, G), N1: p([0.12, 1.4, 0.12], [-0.6, 7.1, -0.5], SAT, M), N2: p([0.12, 1.4, 0.12], [0, 7.1, -0.78], SAT, M), N3: p([0.12, 1.4, 0.12], [0.6, 7.1, -0.5], SAT, M), Mat1: glow([0.2, 0.14, 0.1], [-0.25, 7.1, -0.48], TIM), Mat2: glow([0.2, 0.14, 0.1], [0.25, 7.1, -0.48], TIM), Moc: p([0.2, 0.7, 0.2], [0, 8.2, 0], SAT, M) },
  TayTrai: { Cum: cy(1.1, 0.5, [-x, 3.4, 0], SAT, G), Xich: p([0.26, 1.8, 0.26], [-x, 2, 0], SAT, M) },
  VuKhi: { Can: p([0.34, 4, 0.34], [x, 4, -0.1], GO_DAM, V), Dau: p([0.5, 0.5, 0.5], [x, 6.1, -0.1], SAT, G), X1: p([0.3, 0.7, 0.16], [x, 6.7, -0.1], SAT, M), X2: p([0.16, 0.7, 0.3], [x, 7.3, -0.1], SAT, M), X3: p([0.3, 0.7, 0.16], [x, 7.9, -0.1], SAT, M), Ta: ball(1.7, [x, 8.9, -0.1], SAT_TOI, G), G1: p([2.2, 0.3, 0.3], [x, 8.9, -0.1], SAT, M), G2: p([0.3, 0.3, 2.2], [x, 8.9, -0.1], SAT, M), Lua: glow([1.2, 0.18, 1.2], [x, 8.9, -0.1], TIM, { rot: [0, 45, 0] }) } }));

// ===== boss nóc =====
// Vị vua rỗng: bộ giáp không người bên trong, vương miện gãy, áo choàng rách, đại kiếm
T = nguoi({ b: 1.15, s: 1.55, than: [44, 42, 48], tay: [48, 46, 52], chan: [44, 42, 48], giap: VANG, m: M, mt: M, mc: M, day: VANG }); x = T.tay;
const VuaGiaSat = big(1.16, mix(T, {
  Than: { SongNguc: w([2, 0.5, 1.4], [0, 5.6, -1.1], VANG, G, [-90, 0, 0]), Rong: glow([0.5, 0.9, 0.12], [0, 4.7, -0.7], LANH), Choang1: p([1.3, 5.6, 0.2], [-0.9, 3.6, 1.1], MAU, F, { rot: [-9, 0, -5] }), Choang2: p([1.4, 6, 0.2], [0.5, 3.4, 1.15], shade(MAU, 0.8), F, { rot: [-11, 0, 4] }), Long: p([3.3, 0.8, 1.9], [0, 6.35, 0.15], [120, 112, 104], 'Grass'), VatTruoc: p([1, 2.6, 0.14], [0, 2.5, -0.8], MAU, F) },
  Dau: { Mu: cy(1.25, 1.2, [0, 7.05, 0], [44, 42, 48], M), Rong: glow([0.8, 0.5, 0.2], [0, 7, -0.56], LANH, { kids: lamp(LANH, 12, 1) }), Vien: cy(1.45, 0.3, [0, 7.7, 0], VANG, M), V1: w([0.3, 1, 0.3], [-0.55, 8.3, -0.3], VANG, M), V2: w([0.3, 1.3, 0.3], [0, 8.45, -0.6], VANG, M), V3: w([0.3, 0.5, 0.3], [0.55, 8.05, -0.3], VANG, M), V4: w([0.3, 0.9, 0.3], [0, 8.25, 0.6], VANG, M) },
  VuKhi: { Chuoi: p([0.34, 2, 0.34], [x, 2.9, -0.1], GO_DAM, F), Num: ball(0.7, [x, 1.8, -0.1], VANG, M), Chan: p([0.4, 0.4, 2.8], [x, 4, -0.1], VANG, G), Luoi: p([0.24, 5.4, 1.1], [x, 6.9, -0.1], SAT, G), Ranh: glow([0.28, 4, 0.16], [x, 6.4, -0.1], LANH), Mui1: w([0.24, 1.2, 0.55], [x, 10.2, -0.375], SAT, G), Mui2: w([0.24, 1.2, 0.55], [x, 10.2, 0.175], SAT, G, [0, 180, 0]) } }));

// Đại tư tế tàn lửa: áo lễ đỏ thẫm, vòng hào quang vỡ sau đầu, trượng ngọn lửa
T = nguoi({ b: 1.05, s: 1.35, than: MAU, tay: shade(MAU, 1.2), chan: TOI, da: XUONG, day: VANG }); x = T.tay;
const DaiTuTe = big(1.08, mix(T, {
  Than: { ...dai(MAU, F, 1.05), KhanVai: p([3, 0.7, 1.9], [0, 6.2, 0], VANG, F), DaiTruoc: p([0.8, 4.6, 0.16], [0, 3.6, -1.14], VANG, F), Dau1: glow([0.5, 0.5, 0.1], [0, 4.7, -1.26], LUA, { rot: [0, 0, 45] }), Duoi: p([2.2, 5.4, 0.2], [0, 3.4, 1.3], shade(MAU, 0.7), F, { rot: [-9, 0, 0] }) },
  Dau: { Mat: p([1, 1.2, 1], [0, 7, 0], VANG, M), Khe1: glow([0.24, 0.12, 0.1], [-0.24, 7.1, -0.52], LUA), Khe2: glow([0.24, 0.12, 0.1], [0.24, 7.1, -0.52], LUA), Mu: p([1.2, 1, 1.1], [0, 8, 0.05], MAU, F), Mu2: w([1.1, 1.3, 0.6], [0, 9.1, -0.22], MAU, F), Mu3: w([1.1, 1.3, 0.6], [0, 9.1, 0.38], MAU, F, [0, 180, 0]), H1: p([0.24, 1.6, 0.2], [-1.4, 7.9, 0.8], VANG, M, { rot: [0, 0, 20] }), H2: p([0.24, 1.6, 0.2], [-0.8, 9.2, 0.8], VANG, M, { rot: [0, 0, -36] }), H3: p([0.24, 1.6, 0.2], [0.8, 9.2, 0.8], VANG, M, { rot: [0, 0, 36] }), H4: p([0.24, 0.8, 0.2], [1.4, 8.2, 0.8], VANG, M, { rot: [0, 0, -20] }) },
  VuKhi: { Gay: p([0.32, 8.4, 0.32], [x, 4.6, -0.1], GO_DAM, V), Vong: p([0.5, 0.4, 0.5], [x, 8.6, -0.1], VANG, M), C1: p([0.24, 1.6, 0.24], [x, 9.4, -0.75], VANG, M, { rot: [24, 0, 0] }), C2: p([0.24, 1.6, 0.24], [x, 9.4, 0.55], VANG, M, { rot: [-24, 0, 0] }), Lua: glow([0.8, 1.3, 0.8], [x, 9.7, -0.1], LUA, { rot: [0, 45, 0], kids: lamp([255, 130, 60], 26, 2) }) } }));

// ===== bọ đeo bùa: mai tròn phát sáng, cõng một chùm bùa =====
const chanBo = (d, z) => limb([d * 0.8, 1.2, z], { Dui: p([0.9, 0.22, 0.22], [d * 1.2, 1.2, z], TOI, M, { rot: [0, 0, d * 18] }), Ong: p([0.18, 1.2, 0.2], [d * 1.6, 0.65, z], TOI, M, { rot: [0, 0, d * 10] }) });
const BoDeoBua = { $className: 'Model',
  Than: limb([0, 1.3, 0], { Bung: ball(2.1, [0, 1.35, 0.3], TOI, M), Mai1: w([1.1, 1, 2.4], [-0.5, 1.9, 0.4], [54, 74, 96], M, [0, 180, 8]), Mai2: w([1.1, 1, 2.4], [0.5, 1.9, 0.4], [54, 74, 96], M, [0, 180, -8]), Song: glow([0.12, 0.3, 2.2], [0, 2.3, 0.3], VANG, { rot: [12, 0, 0] }), Coc: p([0.18, 1.2, 0.18], [0, 2.8, 0.4], GO_DAM, V), Ngang: p([1.5, 0.14, 0.14], [0, 3.3, 0.4], GO_DAM, V), Bua1: glow([0.36, 0.55, 0.08], [-0.6, 2.9, 0.4], VANG, { kids: lamp([255, 214, 130], 16, 1.4) }), Bua2: glow([0.36, 0.55, 0.08], [0, 2.9, 0.2], LANH), Bua3: glow([0.36, 0.55, 0.08], [0.6, 2.9, 0.4], [230, 120, 90]) }),
  Dau: limb([0, 1.4, -0.9], { So: p([0.9, 0.7, 0.7], [0, 1.4, -1.2], TOI, M), Sung: p([0.2, 1, 0.2], [0, 2, -1.6], SAT, G, { rot: [40, 0, 0] }), Mat1: glow([0.2, 0.2, 0.1], [-0.28, 1.5, -1.56], VANG), Mat2: glow([0.2, 0.2, 0.1], [0.28, 1.5, -1.56], VANG) }),
  ChanTT: chanBo(-1, -0.5), ChanTP: chanBo(1, -0.5), ChanST: chanBo(-1, 0.9), ChanSP: chanBo(1, 0.9), Duoi: limb([0, 1.4, 1.2], { D: p([0.5, 0.3, 0.6], [0, 1.3, 1.5], TOI, M) }) };

const tree = { $className: 'Folder', HiepSiSat, KeNemVac, VeBinhLe, KhongLoDa, SoiXam, PhuThuyTro, KySiGiao, DoTe, CaiNgucXich, VuaGiaSat, DaiTuTe, BoDeoBua };
const dem = o => Object.entries(o).reduce((n, [k, v]) => k[0] === '$' || k === 'Khop' || !v?.$className ? n : n + (/Part$/.test(v.$className) ? 1 : 0) + dem(v), 0);
for (const [k, v] of Object.entries(tree)) if (k[0] !== '$') console.log(k.padEnd(12), dem(v), 'khối');
fs.mkdirSync(tmp, { recursive: true }); const pj = path.join(tmp, 'QuaiMoi.project.json'); fs.writeFileSync(pj, JSON.stringify({ name: 'QuaiMoi', tree }));
execFileSync('D:\\tools\\rojo\\rojo.exe', ['build', pj, '-o', out], { stdio: 'inherit' }); console.log('TẠO:', out);
