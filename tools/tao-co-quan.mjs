// Sinh hình cho cơ quan (đợt A):
//   art/CoQuan.rbxm: LinhCanh (lính canh báo động cầm tù và, ráp như quái trong QuaiMoi) và SuongCua (tấm sương che cổng sân boss). Chưa nối vào game.
//   art/DoVat9.rbxm: THÊM ba món Du_sanh, Du_keo, Du_dau, mọi thứ đang có trong file giữ nguyên.
// Chạy: node tools/tao-co-quan.mjs            phần nào có rồi thì bỏ qua
//       node tools/tao-co-quan.mjs --json <f> chỉ xuất cây ra json để xem thử, không đụng art/
// Kiểu bộ map D: khối vát cạnh, không bo tròn.
import fs from 'node:fs'; import path from 'node:path'; import { execFileSync } from 'node:child_process';
const root = path.resolve(import.meta.dirname, '..'), tmp = path.join(root, 'tmp', 'co-quan'), arg = process.argv.slice(2), ROJO = 'D:/tools/rojo/rojo.exe';
const D = Math.PI / 180, r4 = v => Math.round(v * 1e4) / 1e4, shade = (c, k) => c.map(v => Math.max(0, Math.min(255, Math.round(v * k))));
function rot(x = 0, y = 0, z = 0) { // CFrame.Angles(x,y,z), độ
  const [a, b, c] = [x * D, y * D, z * D], [ca, sa, cb, sb, cc, sc] = [Math.cos(a), Math.sin(a), Math.cos(b), Math.sin(b), Math.cos(c), Math.sin(c)];
  return [[cb * cc, -cb * sc, sb], [ca * sc + sa * sb * cc, ca * cc - sa * sb * sc, -sa * cb], [sa * sc - ca * sb * cc, sa * cc + ca * sb * sc, ca * cb]].map(r => r.map(r4));
}
const p = (size, pos, color, material = 'Fabric', r = [], o = {}) => ({ $className: o.cls || 'Part', $properties: { Size: size.map(r4), CFrame: { CFrame: { position: pos.map(r4), orientation: rot(...r) } }, Color: color.map(v => v / 255), Material: material, Anchored: true,
  CanCollide: false, CanQuery: false, CanTouch: false, CastShadow: o.shadow ?? true, Transparency: o.tr ?? 0, TopSurface: 'Smooth', BottomSurface: 'Smooth' }, ...(o.kids || {}) });
const w = (size, pos, c, m, r = [], o = {}) => p(size, pos, c, m, r, { cls: 'WedgePart', ...o }); // nêm: cao dần về +Z
const glow = (size, pos, c, r = [], o = {}) => p(size, pos, c, 'Neon', r, { shadow: false, ...o });
const limb = (khop, parts) => ({ $className: 'Model', Khop: p([0.3, 0.3, 0.3], khop, [255, 0, 255], 'SmoothPlastic', [], { tr: 1, shadow: false }), ...parts });
const den = (c, range, b) => ({ Den: { $className: 'PointLight', $properties: { Color: c.map(v => v / 255), Range: range, Brightness: b, Shadows: false } } });
const F = 'Fabric', S = 'Slate', M = 'Metal', G = 'CorrodedMetal', V = 'Wood', L = 'Leather', B = 'Concrete';
const SAT = [98, 96, 94], SAT_TOI = [58, 57, 58], DONG = [140, 112, 66], DO_ = [112, 34, 32], AO = [78, 74, 70], AO2 = [58, 55, 54], DA = [72, 58, 48], TOI = [18, 17, 18], SUNG = [176, 156, 120], XUONG = [188, 176, 148], LUA = [255, 150, 70];
const hai = f => Object.assign({}, ...[-1, 1].map(s => f(s, s < 0 ? 'T' : 'P')));

// ===== lính canh: gầy, trùm mũ nhọn, áo choàng rách, cờ đuôi nheo đỏ sau lưng để nhận ra từ xa, tay phải cầm tù và to =====
const tay = 1.55, H0 = [tay, 2.95, -0.1], tuva = {}; // tù và: chỗ ngậm ở dưới tay, miệng loe ở trên, uốn về +Z (lúc giơ ngang thì miệng hếch lên)
{ let y = H0[1] - 0.75, z = H0[2] - 0.05; const len = [0.55, 0.6, 0.62, 0.64, 0.64, 0.6], day = [0.2, 0.3, 0.42, 0.56, 0.74, 0.98], goc = [-6, 2, 14, 28, 44, 60];
  len.forEach((l, i) => { const a = goc[i], uy = Math.cos(a * D), uz = Math.sin(a * D); tuva['Khuc' + i] = p([day[i], l + 0.14, day[i]], [H0[0], y + uy * l / 2, z + uz * l / 2], shade(SUNG, 0.72 + i * 0.07), B, [a, 0, 0]);
    y += uy * l; z += uz * l; if (i === 2 || i === 5) tuva['Dai' + i] = p([day[i] * 1.22, 0.16, day[i] * 1.22], [H0[0], y, z], i === 5 ? DONG : SAT, M, [a, 0, 0]); });
  const a = 60; tuva.Long = p([0.86, 0.06, 0.86], [H0[0], y + Math.cos(a * D) * 0.09, z + Math.sin(a * D) * 0.09], TOI, S, [a, 0, 0]);  }
const LinhCanh = { $className: 'Model',
  Than: limb([0, 3.3, 0], { Bung: p([1.25, 1.7, 0.86], [0, 4.4, 0], AO2, F), Nguc: p([1.62, 1.3, 1.02], [0, 5.7, 0], AO, F), DaiLung: p([1.42, 0.26, 1.02], [0, 4.2, 0], DA, F), Khoa: p([0.36, 0.36, 0.1], [0, 4.2, -0.53], DONG, M, [0, 0, 45]),
    ...hai((s, k) => ({ ['Vay' + k]: w([1, 2.1, 0.62], [s * 0.72, 3.05, 0.02], AO2, F, [0, -s * 90, 0]), ['Choang' + k]: p([0.98, 4, 0.12], [s * 0.48, 4, 0.72], s < 0 ? AO : AO2, F, [-8, 0, s * 5]), ['Rach' + k]: w([0.12, 1.5, 1], [s * 0.68, 1.3, 1.06], AO2, F, [180, s * 90, 0]), ['Vai' + k]: w([1.2, 0.8, 1.05], [s * 0.82, 6.2, 0.06], AO, F, [0, -s * 90, 0]) })),
    VatTruoc: p([0.72, 2, 0.1], [0, 3.05, -0.56], DO_, F, [5, 0, 0]), VatMui: w([0.1, 0.8, 0.72], [0, 1.67, -0.68], shade(DO_, 0.8), F, [180, 90, 0]),
    CanCo: p([0.14, 5.6, 0.14], [-0.5, 7.4, 0.95], DA, V, [-4, 0, 0]), Co: p([1.5, 1.05, 0.06], [0.3, 9.45, 1.1], DO_, F, [0, 0, -3]), Duoi1: w([0.06, 0.5, 1.5], [1.78, 9.64, 1.1], DO_, F, [0, -90, 0]), Duoi2: w([0.06, 0.5, 1.5], [1.78, 9.1, 1.1], shade(DO_, 0.82), F, [180, 90, 0]) }),
  Dau: limb([0, 6.4, 0], { Mat: p([0.66, 0.95, 0.6], [0, 6.92, -0.02], TOI, F), KhanCo: p([1.02, 0.36, 0.96], [0, 6.44, 0], DO_, F, [0, 0, 4]), Gay: p([0.92, 1.2, 0.36], [0, 6.95, 0.42], AO2, F),
    ...hai((s, k) => ({ ['Ma' + k]: p([0.2, 1.25, 0.92], [s * 0.44, 6.95, -0.06], AO, F, [0, 0, s * 9]), ['MatSang' + k]: glow([0.13, 0.07, 0.06], [s * 0.15, 7.04, -0.33], LUA), ['Mai' + k]: w([1.25, 0.72, 0.52], [s * 0.26, 7.86, -0.02], s < 0 ? AO : shade(AO, 0.86), F, [0, -s * 90, 0]) })),
    Duoi: w([0.5, 0.95, 0.72], [0, 7.62, 0.92], shade(AO, 0.8), F, [0, 180, 0]) }),
  ...Object.assign({}, ...[[-1, 'TayTrai', 'ChanTrai'], [1, 'TayPhai', 'ChanPhai']].map(([s, t, c]) => { const x = s * tay; return {
    [t]: limb([s * 1.3, 6, 0], { Bap: p([0.5, 1.6, 0.58], [s * 1.44, 5.3, 0], AO2, F, [0, 0, s * 6]), Cang: w([0.56, 1.5, 0.74], [x, 3.95, 0.04], AO, F, [180, 180, 0]), Ban: p([0.42, 0.5, 0.48], [x, 2.95, 0], TOI, F) }),
    [c]: limb([s * 0.42, 3.3, 0], { Dui: p([0.56, 1.7, 0.64], [s * 0.42, 2.5, 0], AO2, F), Ong: p([0.5, 1.5, 0.58], [s * 0.42, 1, 0], DA, F), Ung: w([0.58, 0.46, 1.2], [s * 0.42, 0.23, -0.2], TOI, F) }) }; })),
  VuKhi: limb(H0, tuva) };

// ===== sương cửa: một khối "Man" 20 x 24 x 1,2, mặt trước -Z. Đổi Size cho vừa cổng, khói tự trải theo cỡ khối. MatDo = số hạt mỗi stud vuông (Rate = MatDo * rộng * cao) =====
const nk = (t, v) => ({ time: t, value: v, envelope: 0 }), KHOI = 'rbxasset://textures/particles/smoke_main.dds';
const hat = (matdo, c, o) => ({ $className: 'ParticleEmitter', $attributes: { MatDo: matdo }, $properties: { Rate: matdo * 480, Texture: o.anh || KHOI, Color: { ColorSequence: { keypoints: [{ time: 0, color: c[0].map(v => v / 255) }, { time: 1, color: c[1].map(v => v / 255) }] } }, Lifetime: { NumberRange: o.doi }, Speed: { NumberRange: o.toc }, Size: { NumberSequence: { keypoints: o.co } },
  Transparency: { NumberSequence: { keypoints: o.mo } }, Rotation: { NumberRange: o.xoay || [0, 360] }, RotSpeed: { NumberRange: o.quay || [-14, 14] }, Shape: 'Box', ShapeInOut: 'InAndOut', ShapeStyle: 'Volume', EmissionDirection: 'Top', SpreadAngle: { Vector2: o.toe || [12, 12] }, LightEmission: o.sang ?? 0.1, LightInfluence: o.anhhuong ?? 0.6, ZOffset: o.z || 0, ...(o.them || {}) } });
const SuongCua = { $className: 'Model', $attributes: { Rojo_Target_PrimaryPart: 'man' }, Man: { ...p([20, 24, 1.2], [0, 12, 0], [150, 158, 168], 'SmoothPlastic', [], { tr: 0.45, shadow: false, kids: {
  Khoi: hat(0.05, [[206, 212, 220], [150, 158, 172]], { doi: [3, 4.6], toc: [0.6, 1.8], co: [nk(0, 4), nk(0.5, 6.5), nk(1, 8)], mo: [nk(0, 1), nk(0.25, 0.6), nk(0.7, 0.68), nk(1, 1)] }),
  Chan: hat(0.02, [[188, 194, 202], [120, 126, 138]], { doi: [2.4, 3.6], toc: [1.5, 3.4], co: [nk(0, 3), nk(1, 7)], mo: [nk(0, 1), nk(0.2, 0.5), nk(1, 1)], z: 0.5, toe: [60, 60] }),
  Soi: hat(0.022, [[255, 226, 168], [226, 160, 90]], { anh: 'rbxasset://textures/particles/sparkles_main.dds', doi: [1.6, 2.8], toc: [2.5, 5], co: [nk(0, 0.1), nk(0.3, 0.32), nk(1, 0)], mo: [nk(0, 1), nk(0.2, 0.25), nk(1, 1)], sang: 0.8, anhhuong: 0, z: 0.8 }) } }), $id: 'man' } };

// ===== ba món đồ dùng, tâm ở gốc, cao chừng 1,5 =====
const model = (id, parts) => ({ $className: 'Model', $attributes: { Rojo_Target_PrimaryPart: 'goc' + id }, Goc: { ...p([0.4, 0.4, 0.4], [0, 0, 0], [255, 0, 255], 'SmoothPlastic', [], { tr: 1, shadow: false }), $id: 'goc' + id }, ...parts });
const GOM = [138, 98, 76], MEN = [84, 116, 120];
const Du_sanh = model('Sanh', { // mảnh vò vỡ: ba miếng nhọn xòe, men xanh ở mặt ngoài, một vạch vàng
  A: w([0.2, 1.5, 0.95], [-0.12, 0.05, 0], GOM, S, [0, 90, 12]), A2: w([0.08, 1.4, 0.86], [-0.12, 0.05, -0.13], MEN, S, [0, 90, 12]), Vach: p([0.62, 0.12, 0.06], [0.02, -0.28, -0.19], [206, 168, 88], M, [0, 0, 12]),
  B1: w([0.2, 1.05, 0.7], [0.52, -0.16, 0.12], shade(GOM, 0.84), S, [0, -78, -24]), B2: w([0.08, 0.96, 0.62], [0.55, -0.16, 0], shade(MEN, 0.85), S, [0, -78, -24]), C: w([0.18, 0.7, 0.6], [-0.62, -0.36, 0.1], shade(GOM, 0.72), S, [0, 100, 40]), Vun: p([0.3, 0.16, 0.24], [0.1, -0.72, -0.2], GOM, S, [0, 30, 14]) });
const Du_keo = model('Keo', { // viên kẹo đá lạnh gói giấy dầu, hai đầu xoắn, buộc chỉ đỏ
  Vien: p([0.8, 0.8, 0.8], [0, 0, 0], [126, 148, 176], 'Glass', [0, 0, 45]), Vien2: p([0.8, 0.8, 0.8], [0, 0, 0], [98, 120, 150], S, [45, 0, 0]), Loi: glow([0.34, 0.34, 1], [0, 0, 0], [170, 206, 240], [0, 0, 45]),
  ...hai((s, k) => ({ ['Co' + k]: p([0.3, 0.3, 0.3], [s * 0.62, 0, 0], [150, 134, 104], F, [45, 0, 0]), ['Canh' + k]: w([0.1, 0.62, 0.9], [s * 0.98, 0.22, 0.03], [172, 154, 118], F, [s < 0 ? 180 : 0, s * 90, 0]), ['Duoi' + k]: w([0.1, 0.62, 0.9], [s * 0.98, -0.22, -0.03], [150, 132, 100], F, [s < 0 ? 0 : 180, s * 90, 0]) })),
  Chi1: p([0.09, 1.18, 1.18], [0, 0, 0], DO_, F, [45, 0, 0]), Chi2: p([0.5, 0.09, 0.09], [0, 0.72, -0.1], DO_, F, [0, 0, 32]) });
const Du_dau = model('Dau', { // đầu lâu thắp nến
  So: p([1, 0.74, 1.05], [0, 0.18, 0.08], XUONG, B), Tran: w([0.86, 0.22, 0.4], [0, 0.66, -0.24], XUONG, B), Dinh: p([0.86, 0.22, 0.5], [0, 0.66, 0.2], shade(XUONG, 1.06), B), May: p([1.04, 0.16, 0.24], [0, 0.22, -0.52], shade(XUONG, 0.9), B),
  Ham: p([0.7, 0.34, 0.5], [0, -0.3, -0.3], shade(XUONG, 0.94), B), HamDuoi: p([0.62, 0.2, 0.56], [0, -0.62, -0.26], shade(XUONG, 0.82), B, [8, 0, 0]), Mui: w([0.18, 0.24, 0.1], [0, -0.08, -0.56], TOI, S, [0, 180, 0]), Rang: p([0.56, 0.14, 0.44], [0, -0.48, -0.28], TOI, S),
  ...hai((s, k) => ({ ['Mat' + k]: p([0.3, 0.26, 0.12], [s * 0.24, 0.02, -0.5], TOI, S, [0, 0, s * 12]), ['Than' + k]: glow([0.1, 0.1, 0.06], [s * 0.24, 0.02, -0.57], LUA), ['Rang' + k]: p([0.1, 0.2, 0.06], [s * 0.16, -0.48, -0.53], shade(XUONG, 1.1), B), ['Ma' + k]: p([0.14, 0.2, 0.5], [s * 0.42, -0.14, -0.24], shade(XUONG, 0.88), B, [0, 0, s * -14]) })),
  Nen: p([0.26, 0.42, 0.26], [0.16, 0.86, 0.12], [214, 200, 166], B, [0, 20, 0]), Chay: p([0.16, 0.4, 0.1], [0.2, 0.62, -0.1], [198, 184, 150], B, [0, 20, 0]), Lua: glow([0.12, 0.26, 0.12], [0.16, 1.18, 0.12], LUA, [0, 45, 0], { kids: den(LUA, 7, 0.8) }) });

const CoQuan = { $className: 'Folder', LinhCanh, SuongCua }, DU = { Du_sanh, Du_keo, Du_dau };
if (arg.includes('--json')) { fs.writeFileSync(path.resolve(arg[arg.indexOf('--json') + 1]), JSON.stringify({ ...DU, LinhCanh, SuongCua })); process.exit(0); }
fs.mkdirSync(tmp, { recursive: true });
const build = (ten, tree, out) => { const pj = path.join(tmp, ten + '.project.json'); fs.writeFileSync(pj, JSON.stringify({ name: ten, tree })); execFileSync(ROJO, ['build', pj, '-o', out], { stdio: ['ignore', 'ignore', 'inherit'] }); fs.rmSync(pj); };
const cq = path.join(root, 'art', 'CoQuan.rbxm'); if (fs.existsSync(cq)) console.log('BỎ QUA (đã có):', cq); else { build('CoQuan', CoQuan, cq); console.log('xong', cq); }
const d9 = path.join(root, 'art', 'DoVat9.rbxm'), xml = path.join(tmp, 'DoVat9.rbxmx'), moi = path.join(tmp, 'DoVat9.rbxm'); build('DoVat9', { $path: d9 }, xml); const co = fs.readFileSync(xml, 'utf8'); fs.rmSync(xml);
const thieu = Object.fromEntries(Object.entries(DU).filter(([k]) => !co.includes(`>${k}<`))); if (!Object.keys(thieu).length) console.log('BỎ QUA: DoVat9 đã có đủ ba món'); else { build('DoVat9', { $path: d9, ...thieu }, moi); fs.copyFileSync(moi, d9); fs.rmSync(moi); console.log('đã thêm vào DoVat9:', Object.keys(thieu).join(', ')); }
