// Sinh hình cho cơ quan (đợt A):
//   art/CoQuan.rbxm: LinhCanh (hình dựng trong Studio bằng tools/map1/linh.luau, tách ra tmp/tach/LinhCanh.rbxm trước) và SuongCua (sương che cổng sân boss).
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
const F = 'Plaster', S = 'Slate', M = 'Metal', G = 'CorrodedMetal', V = 'Wood', L = 'Leather', B = 'Concrete';
const SAT = [98, 96, 94], SAT_TOI = [58, 57, 58], DONG = [140, 112, 66], DO_ = [84, 30, 34], AO = [78, 74, 70], AO2 = [58, 55, 54], DA = [72, 58, 48], TOI = [18, 17, 18], SUNG = [176, 156, 120], XUONG = [188, 176, 148], LUA = [255, 150, 70];
const hai = f => Object.assign({}, ...[-1, 1].map(s => f(s, s < 0 ? 'T' : 'P')));

// ===== sương cửa: khối "Man" tàng hình nhờ SpecialMesh thu nhỏ (game có đổi Transparency cũng không lộ tấm phẳng), chỉ thấy khói nên mép tự mờ.
// Đổi Size cho vừa cổng, khói tự trải theo cỡ khối. MatDo = số hạt mỗi stud vuông (Rate = MatDo * rộng * cao)
const nk = (t, v) => ({ time: t, value: v, envelope: 0 }), KHOI = 'rbxasset://textures/particles/smoke_main.dds';
const hat = (matdo, c, o) => ({ $className: 'ParticleEmitter', $attributes: { MatDo: matdo }, $properties: { Rate: matdo * 480, Texture: o.anh || KHOI, Color: { ColorSequence: { keypoints: [{ time: 0, color: c[0].map(v => v / 255) }, { time: 1, color: c[1].map(v => v / 255) }] } }, Lifetime: { NumberRange: o.doi }, Speed: { NumberRange: o.toc }, Size: { NumberSequence: { keypoints: o.co } },
  Transparency: { NumberSequence: { keypoints: o.mo } }, Rotation: { NumberRange: [0, 360] }, RotSpeed: { NumberRange: [-16, 16] }, Shape: 'Box', ShapeInOut: 'InAndOut', ShapeStyle: 'Volume', EmissionDirection: 'Top', SpreadAngle: { Vector2: [30, 30] }, LightEmission: o.sang ?? 0.08, LightInfluence: o.anhhuong ?? 0.6, ZOffset: o.z || 0 } });
const SuongCua = { $className: 'Model', $attributes: { Rojo_Target_PrimaryPart: 'man' }, Man: { ...p([20, 24, 1.2], [0, 12, 0], [150, 158, 168], 'SmoothPlastic', [], { tr: 0.45, shadow: false, kids: {
  An: { $className: 'SpecialMesh', $properties: { MeshType: 'Brick', Scale: [0.001, 0.001, 0.001] } },
  Khoi: hat(0.12, [[204, 210, 218], [148, 156, 170]], { doi: [2.6, 3.8], toc: [0.05, 0.4], co: [nk(0, 2.4), nk(0.5, 3.8), nk(1, 4.4)], mo: [nk(0, 1), nk(0.22, 0.42), nk(0.7, 0.5), nk(1, 1)] }),
  Soi: hat(0.02, [[255, 226, 168], [226, 160, 90]], { anh: 'rbxasset://textures/particles/sparkles_main.dds', doi: [1.2, 2], toc: [0.8, 1.8], co: [nk(0, 0.08), nk(0.3, 0.26), nk(1, 0)], mo: [nk(0, 1), nk(0.2, 0.25), nk(1, 1)], sang: 0.8, anhhuong: 0, z: 0.8 }) } }), $id: 'man' } };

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

const LINH = path.join(root, 'tmp', 'tach', 'LinhCanh.rbxm'), CoQuan = { $className: 'Folder', LinhCanh: { $path: LINH }, SuongCua }, DU = { Du_sanh, Du_keo, Du_dau };
if (arg.includes('--json')) { fs.writeFileSync(path.resolve(arg[arg.indexOf('--json') + 1]), JSON.stringify({ ...DU, SuongCua })); process.exit(0); }
fs.mkdirSync(tmp, { recursive: true });
const build = (ten, tree, out) => { const pj = path.join(tmp, ten + '.project.json'); fs.writeFileSync(pj, JSON.stringify({ name: ten, tree })); execFileSync(ROJO, ['build', pj, '-o', out], { stdio: ['ignore', 'ignore', 'inherit'] }); fs.rmSync(pj); };
const cq = path.join(root, 'art', 'CoQuan.rbxm'); if (fs.existsSync(cq)) console.log('BỎ QUA (đã có):', cq); else if (!fs.existsSync(LINH)) throw new Error('thiếu ' + LINH + ': chạy tools/tach-quai.mjs trước'); else { build('CoQuan', CoQuan, cq); console.log('xong', cq); }
const d9 = path.join(root, 'art', 'DoVat9.rbxm'), xml = path.join(tmp, 'DoVat9.rbxmx'), moi = path.join(tmp, 'DoVat9.rbxm'); build('DoVat9', { $path: d9 }, xml); const co = fs.readFileSync(xml, 'utf8'); fs.rmSync(xml);
const thieu = Object.fromEntries(Object.entries(DU).filter(([k]) => !co.includes(`>${k}<`))); if (!Object.keys(thieu).length) console.log('BỎ QUA: DoVat9 đã có đủ ba món'); else { build('DoVat9', { $path: d9, ...thieu }, moi); fs.copyFileSync(moi, d9); fs.rmSync(moi); console.log('đã thêm vào DoVat9:', Object.keys(thieu).join(', ')); }
