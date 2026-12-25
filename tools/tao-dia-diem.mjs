// Sinh bản THÔ của địa điểm trên map: art/DiaDiem.rbxm (cửa hầm mộ, lò rèn, chìa khóa, đá mài, 4 tiếng). File đã có thì BỎ QUA, không ghi đè.
// Chạy:             node tools/tao-dia-diem.mjs [--ra <file khác>]
// Làm lại:          node tools/tao-dia-diem.mjs --lam-lai     (MẤT mọi sửa tay trong file đó)
// Kiểm:             node tests/dia-diem.mjs                   Chỗ đặt: src/shared/DiaDiemLogic.luau
import fs from 'node:fs'; import path from 'node:path'; import { execFileSync } from 'node:child_process';
const root = path.resolve(import.meta.dirname, '..'), tmp = path.join(root, 'tmp', 'dia-diem'), arg = process.argv.slice(2);
const out = arg.includes('--ra') ? path.resolve(arg[arg.indexOf('--ra') + 1]) : path.join(root, 'art', 'DiaDiem.rbxm');
if (fs.existsSync(out) && !arg.includes('--lam-lai')) { console.log('BỎ QUA (đã có):', out); process.exit(0); }

// ===== đồ nghề (như tools/tao-sanh.mjs) =====
const D = Math.PI / 180, rgb = (r, g, b) => [r / 255, g / 255, b / 255];
const mul = (a, b) => a.map(r => [0, 1, 2].map(j => r[0] * b[0][j] + r[1] * b[1][j] + r[2] * b[2][j]));
const ap = (m, v) => m.map(r => r[0] * v[0] + r[1] * v[1] + r[2] * v[2]);
function rot(x = 0, y = 0, z = 0) { // CFrame.Angles(x,y,z), độ
  const [a, b, c] = [x * D, y * D, z * D], [ca, sa, cb, sb, cc, sc] = [Math.cos(a), Math.sin(a), Math.cos(b), Math.sin(b), Math.cos(c), Math.sin(c)];
  return [[cb * cc, -cb * sc, sb], [ca * sc + sa * sb * cc, ca * cc - sa * sb * sc, -sa * cb], [sa * sc - ca * sb * cc, sa * cc + ca * sb * sc, ca * cb]];
}
// khung toạ độ con: at(x, z, quay, y) rồi .to(x, y, z, quay)
const frame = (p, R) => ({ p, R, to: (x, y, z, yaw = 0) => frame(ap(R, [x, y, z]).map((v, i) => v + p[i]), mul(R, rot(0, yaw, 0))) });
const O = frame([0, 0, 0], rot());
const r4 = v => Math.round(v * 1e4) / 1e4;
// nhỏ = trang trí: tắt va chạm, tia dò, bóng
function part(f, size, pos, color, material = 'Slate', o = {}) {
  const p = ap(f.R, pos).map((v, i) => r4(v + f.p[i])), R = mul(f.R, rot(...(o.rot || []))).map(r => r.map(r4)), small = o.nho;
  return { $className: o.cls || 'Part', $properties: { Size: size.map(r4), CFrame: { CFrame: { position: p, orientation: R } }, Color: rgb(...color), Material: material, Anchored: true,
    CanCollide: o.collide ?? !small, CanQuery: o.query ?? !small, CanTouch: false, CastShadow: o.shadow ?? !small, Transparency: o.tr ?? 0, TopSurface: 'Smooth', BottomSurface: 'Smooth', ...(o.shape ? { Shape: o.shape } : {}) }, ...(o.kids || {}) };
}
const group = (cls = 'Model') => { const g = { $className: cls }; let n = 0; Object.defineProperty(g, 'add', { value: (name, x) => (g[`${name}_${++n}`] = x) }); Object.defineProperty(g, 'sub', { value: (name, c) => g.add(name, group(c)) }); return g; };
const mark = (p, size = [1, 1, 1], attrs, yaw = 0) => ({ ...part(O, size, p, [255, 0, 255], 'SmoothPlastic', { nho: 1, tr: 1, rot: [0, yaw, 0] }), ...(attrs ? { $attributes: attrs } : {}) });
const N1 = { nho: 1, shadow: true }, W = { cls: 'WedgePart' }, CW = { cls: 'CornerWedgePart' }, CY = { shape: 'Cylinder' }, NHO = { nho: 1 };
const cyl = (f, d, h, pos, c, m, o = {}) => part(f, [h, d, d], pos, c, m, { ...CY, ...o, rot: o.rot || [0, 0, 90] });
const GO_DAM = [52, 42, 38], GO = [74, 61, 52], GO_BAC = [92, 84, 76], DA = [96, 98, 106], DA_TOI = [68, 70, 79], DA_SANG = [120, 122, 128], REU = [62, 72, 60], SAT = [92, 97, 108], SAT_TOI = [50, 53, 62], DONG = [138, 112, 66], VAI = [70, 28, 34], VAI_XAM = [78, 76, 78], THAN_HONG = [255, 128, 52], TOI = [18, 18, 23], XUONG = [150, 142, 124];
const light = (range, b = 1.6) => ({ $className: 'PointLight', $properties: { Color: rgb(255, 150, 80), Range: range, Brightness: b, Shadows: false } });
const fire = (size, heat = 7) => ({ $className: 'Fire', $properties: { Size: size, Heat: heat, Color: rgb(255, 140, 60), SecondaryColor: rgb(120, 40, 30) } });
const ember = (f, size, pos, o = {}) => part(f, size, pos, THAN_HONG, 'Neon', { nho: 1, ...o, kids: { ...(o.den ? { Den: light(o.den, o.sang) } : {}), ...(o.lua ? { Lua: fire(o.lua) } : {}) } });
let seed = 1; const srand = s => (seed = s), rnd = () => (seed = seed * 16807 % 2147483647) / 2147483647, ri = (a, b) => a + rnd() * (b - a), pick = l => l[Math.floor(rnd() * l.length)];
const shade = (c, k) => c.map(v => Math.max(0, Math.min(255, Math.round(v * k))));
const model = (id, parts) => ({ $className: 'Model', $attributes: { Rojo_Target_PrimaryPart: 'goc' + id }, Goc: { ...mark([0, 0, 0]), $id: 'goc' + id }, ...parts });
const lamp = (color, range, b) => ({ $className: 'PointLight', $properties: { Color: rgb(...color), Range: range, Brightness: b, Shadows: false } });
const MA = [126, 196, 168]; // ánh lục nhợt của hầm mộ, khác hẳn lửa than của lò rèn
const mat = { neon: 'Neon', da: 'Slate', gach: 'Cobblestone', sat: 'Metal', gi: 'CorrodedMetal' };

// ===== CỬA HẦM MỘ: rộng 18, sâu 14, cao 21. Mặt trước -Z, cửa ở z = -6 =====
function hamMo() {
  srand(17); const p = {}, S = (n, size, pos, c, m, o) => (p[n] = part(O, size, pos, c, m, o));
  S('Be', [16, 0.8, 14], [0, 0.4, 0], DA_TOI, mat.gach); S('Bac', [8, 0.4, 2.4], [0, 0.2, -8], DA, mat.da);
  for (const s of [-1, 1]) { const T = s < 0 ? 'Trai' : 'Phai';
    S('Tuong' + T, [2.2, 8.7, 11], [s * 5.9, 5.15, 0.4], DA_TOI, mat.gach); S('MaCua' + T, [2.6, 8.6, 2.4], [s * 4.5, 5.1, -5.4], DA, mat.da);
    S('Mai' + T, [13, 6.4, 7.6], [s * 3.8, 12.4, 0.2], shade(SAT_TOI, 0.95), mat.da, { ...W, rot: [0, s * -90, 0] }); // dốc ra hai bên
    S('HoiTruoc' + T, [1.2, 7.2, 7.4], [s * 3.7, 12.4, -6.6], DA_TOI, mat.gach, { ...W, rot: [0, s * -90, 0] });
    S('TruGoc' + T, [2.6, 12, 2.6], [s * 7.8, 6, -6], DA, mat.gach); S('MuTru' + T, [3.2, 0.8, 3.2], [s * 7.8, 12.3, -6], DA_SANG, mat.da, NHO); S('NhonTru' + T, [1.5, 4.6, 1.5], [s * 7.8, 14.8, -6], SAT_TOI, mat.da, { ...N1, rot: [0, 45, 0] });
    p['ChauLua' + T] = cyl(O, 1.7, 0.7, [s * 7.8, 5.2, -8], SAT_TOI, mat.gi, NHO); S('GiaLua' + T, [0.5, 0.4, 1.4], [s * 7.8, 4.7, -7.6], SAT_TOI, mat.sat, NHO);
    S('MaTroi' + T, [0.8, 1.3, 0.8], [s * 7.8, 6.1, -8], MA, mat.neon, { ...NHO, rot: [0, 45, 0], ...(s > 0 ? { kids: { Den: lamp(MA, 34, 1.6) } } : {}) });
    // bia nghiêng hai bên, nằm ngoài sân đánh
    S('Bia' + T, [2.4, 3.6, 0.7], [s * 7.9, 1.5, 1.5], DA, mat.da, { nho: 1, shadow: true, rot: [s * 6, s * 70, -s * 9] }); S('BiaNho' + T, [1.8, 2.6, 0.6], [s * 8, 1, 5], DA_TOI, mat.da, { nho: 1, shadow: true, rot: [-8, s * 80, s * 12] });
  }
  S('TuongSau', [9.6, 8.7, 2], [0, 5.15, 5.3], DA_TOI, mat.gach); S('DaDau', [7.2, 2, 2.6], [0, 8.6, -5.4], DA, mat.da); S('LongToi', [6.4, 7, 0.4], [0, 4.3, -3.6], TOI, mat.da, NHO);
  // quả chuông nứt phát sáng trên đầu hồi (dấu ấn của game)
  const C = (n, size, pos, o) => S(n, size, [pos[0], pos[1], -7.32], MA, mat.neon, { ...NHO, ...o });
  C('ChuongQuai', [0.6, 0.45, 0.4], [0, 14.35]); C('ChuongVai', [1.3, 0.4, 0.4], [0, 13.95]); C('ChuongThan', [2, 2.2, 0.4], [0, 12.7]); C('ChuongVanh', [3.2, 0.4, 0.4], [0, 11.4]); C('ChuongLuoi', [0.7, 0.5, 0.4], [0, 10.7]);
  for (const s of [-1, 1]) C(s < 0 ? 'ChuongLoeTrai' : 'ChuongLoePhai', [0.4, 1, 0.45], [s * 1.22, 12.1], { ...W, rot: [0, s * -90, 0] });
  S('ChuongNut1', [0.3, 1.2, 0.2], [0.46, 11.75, -7.5], TOI, mat.da, { ...NHO, rot: [0, 0, 24] }); S('ChuongNut2', [0.26, 1.1, 0.2], [0.42, 12.75, -7.5], TOI, mat.da, { ...NHO, rot: [0, 0, -28] });
  S('SongMai', [1.2, 1, 13.6], [0, 15.8, 0.2], DA_TOI, mat.da, N1);
  S('ThapNho', [3, 3.4, 3], [0, 16.6, 1.6], DA, mat.gach, N1); S('ChopThap', [1.9, 5, 1.9], [0, 20.4, 1.6], SAT_TOI, mat.da, { ...N1, rot: [0, 45, 0] }); S('NgonThap', [0.5, 2.6, 0.5], [0, 23.8, 1.6], SAT, mat.sat, NHO);
  S('SoTren', [1.5, 1.5, 0.9], [0, 9, -6.9], XUONG, 'SmoothPlastic', NHO); S('HamSo', [0.9, 0.6, 0.7], [0, 8.1, -6.9], XUONG, 'SmoothPlastic', NHO); for (const s of [-1, 1]) S(s < 0 ? 'MatSoTrai' : 'MatSoPhai', [0.36, 0.4, 0.2], [s * 0.36, 9.05, -7.32], TOI, 'SmoothPlastic', NHO);
  // 2 cánh cửa đá: mở thì game cho lún xuống đất. Xích: mở thì biến mất
  for (const s of [-1, 1]) { const f = O, x = s * 1.6; p[s < 0 ? 'CanhTrai' : 'CanhPhai'] = { $className: 'Model', Da: part(f, [3.15, 6.8, 0.9], [x, 4.2, -4.9], shade(DA, 0.85), mat.da), Dai1: part(f, [3.2, 0.5, 0.3], [x, 6.4, -5.4], SAT_TOI, mat.gi, NHO), Dai2: part(f, [3.2, 0.5, 0.3], [x, 2.3, -5.4], SAT_TOI, mat.gi, NHO), Vong: cyl(f, 0.9, 0.25, [s * 0.9, 4.2, -5.5], DONG, mat.gi, { nho: 1, rot: [0, 90, 0] }) }; }
  p.Xich = { $className: 'Model', A: part(O, [8.6, 0.4, 0.3], [0, 4.6, -6], SAT, mat.gi, { nho: 1, rot: [0, 0, 36] }), B: part(O, [8.6, 0.4, 0.3], [0, 4.6, -6.1], SAT, mat.gi, { nho: 1, rot: [0, 0, -36] }), O: part(O, [1.5, 1.7, 0.7], [0, 4.5, -6.3], DONG, mat.gi, NHO), LoKhoa: part(O, [0.3, 0.6, 0.1], [0, 4.4, -6.7], TOI, 'SmoothPlastic', NHO) };
  return model('Ham', p);
}

// ===== LÒ RÈN: rộng 12, sâu 10, ống khói cao 17. Mặt trước -Z, đe ở z = -3 =====
function loRen() {
  srand(29); const p = {}, S = (n, size, pos, c, m, o) => (p[n] = part(O, size, pos, c, m, o));
  S('Nen', [12, 0.5, 10], [0, 0.25, 0], DA_TOI, mat.gach);
  // lò và ống khói ở góc sau
  S('ThanLo', [5.4, 4.4, 4], [-2.6, 2.7, 2.8], shade(DA, 0.9), mat.gach); S('Mieng', [3, 1.8, 0.4], [-2.6, 3, 0.75], TOI, mat.da, NHO); p.Than = ember(O, [2.6, 0.9, 0.5], [-2.6, 2.6, 0.6], { den: 40, sang: 2.4, lua: 4 });
  S('VomLo', [6, 0.8, 4.6], [-2.6, 5.2, 2.8], DA_SANG, mat.da); S('VaiKhoi', [4, 2.4, 3.4], [-2.6, 6.6, 3], DA_TOI, mat.gach); S('OngKhoi', [2.8, 9, 2.8], [-2.6, 12, 3.1], shade(DA_TOI, 0.95), mat.gach); S('MuKhoi', [3.6, 0.9, 3.6], [-2.6, 16.4, 3.1], DA, mat.da, N1);
  p.LuaOng = ember(O, [1.9, 0.6, 1.9], [-2.6, 16.8, 3.1], { kids: undefined }); p.LuaOng.Khoi = { $className: 'Smoke', $properties: { Color: rgb(70, 66, 66), Opacity: 0.16, RiseVelocity: 7, Size: 2.4 } };
  // mái che một dốc
  for (const [n, x, z, h] of [['CotA', 5.2, -4.2, 7.4], ['CotB', 5.2, 4.2, 9], ['CotC', -5.2, -4.2, 7.4]]) S(n, [0.8, h, 0.8], [x, h / 2 + 0.3, z], GO_DAM, 'Wood');
  S('XaTruoc', [11.4, 0.6, 0.6], [0, 7.6, -4.2], GO_DAM, 'Wood', N1); S('Mai', [6.6, 0.5, 10.6], [2.7, 8.9, 0], GO, 'WoodPlanks', { ...N1, rot: [-10.5, 0, 0] }); S('MaiGay', [4.6, 0.45, 4], [-3, 8, -3.2], GO_BAC, 'WoodPlanks', { ...N1, rot: [-10.5, 0, 4] });
  // đe trên gốc cây
  p.GocCay = cyl(O, 2.6, 1.9, [1.4, 1.4, -2.8], GO_DAM, 'Wood'); S('DeChan', [1.4, 0.7, 1], [1.4, 2.7, -2.8], SAT_TOI, mat.sat); S('DeMat', [2.8, 0.8, 1.3], [1.4, 3.4, -2.8], SAT, mat.sat); S('DeSung', [1.1, 0.8, 1.4], [3.4, 3.4, -2.8], SAT, mat.sat, { ...W, nho: 1, rot: [0, -90, 0] });
  S('BuaCan', [0.25, 0.25, 2], [1.2, 3.95, -3], GO_BAC, 'Wood', { nho: 1, rot: [0, 34, 0] }); S('BuaDau', [1.1, 0.6, 0.6], [0.72, 4.1, -3.7], SAT_TOI, mat.sat, { nho: 1, rot: [0, 34, 0] }); S('SatNung', [0.3, 0.16, 2.2], [1.9, 3.88, -2.6], THAN_HONG, mat.neon, { nho: 1, rot: [0, -62, 0] });
  // máng nước, bễ, giá vũ khí
  S('Mang', [1.8, 1.5, 3.4], [4.6, 1.2, 0.6], GO, 'WoodPlanks'); S('Nuoc', [1.3, 0.1, 2.9], [4.6, 1.97, 0.6], [44, 58, 70], 'Glass', NHO);
  S('BeThoi', [1.8, 1.4, 2.4], [1.4, 2, 2.6], VAI, 'Fabric', { rot: [0, 0, 8] }); S('CanBe', [0.3, 0.3, 3], [1.5, 3, 1.8], GO_DAM, 'Wood', { nho: 1, rot: [20, 0, 0] });
  S('Gia', [4, 0.4, 0.4], [3, 4.4, 4.3], GO_DAM, 'Wood', NHO); for (const [i, x, h] of [[1, 1.8, 3.6], [2, 3, 4.2], [3, 4.1, 3.2]]) { S('Luoi' + i, [0.35, h, 0.12], [x, 0.9 + h / 2, 4], SAT, mat.sat, { nho: 1, rot: [6, 0, 0] }); S('Chan' + i, [1, 0.2, 0.25], [x, 1.2 + h * 0.72, 3.95], DONG, mat.sat, { nho: 1, rot: [6, 0, 0] }); }
  return model('Lo', p);
}

// ===== đồ nhỏ: chìa khóa đồng (đứng, cao 2,6), đá mài =====
function chiaKhoa() {
  const p = {}, S = (n, size, pos, o = {}) => (p[n] = part(O, size, pos, [196, 160, 86], mat.sat, { nho: 1, ...o }));
  S('Than', [0.24, 1.7, 0.24], [0, 1, 0]); S('Rang1', [0.6, 0.22, 0.2], [0.35, 0.34, 0]); S('Rang2', [0.44, 0.22, 0.2], [0.28, 0.7, 0]); S('Co', [0.44, 0.18, 0.36], [0, 1.72, 0]);
  for (const a of [0, 60, 120, 180, 240, 300]) S('Vong' + a, [0.46, 0.2, 0.22], [Math.sin(a * D) * 0.42, 2.28 + Math.cos(a * D) * 0.42, 0], { rot: [0, 0, -a] });
  p.Sang = part(O, [0.3, 0.3, 0.16], [0, 2.28, 0], MA, mat.neon, NHO); return model('Chia', p);
}
const daMai = () => model('Da', { Vien: part(O, [1.9, 0.55, 0.8], [0, 0.5, 0], [112, 124, 140], mat.da, { nho: 1, rot: [0, 0, 6] }), Canh: part(O, [1.7, 0.16, 0.5], [0, 0.84, 0], [168, 184, 202], mat.sat, { nho: 1, rot: [0, 0, 6] }), Day1: part(O, [0.22, 0.66, 0.9], [-0.5, 0.45, 0], VAI, 'Fabric', { nho: 1, rot: [0, 0, 6] }), Day2: part(O, [0.22, 0.66, 0.9], [0.5, 0.55, 0], VAI, 'Fabric', { nho: 1, rot: [0, 0, 6] }) });

// ===== tiếng: đối tác Pro Sound Effects của Roblox, như art/AmThanh.rbxm. Bảng nguồn: docs/am-thanh.md =====
// tên: [ [id...], độ to muốn nghe, tốc độ, tầm nghe ]. DO_TO: độ to gốc đo trong Studio (autotest chayMo in ra)
const DO_TO = { 9125881604: 169, 9113447116: 165, 9113445644: 106, 9113447191: 191, 9116176803: 31, 9125901862: 60 };
const TIENG = { MoHam: [[9125881604], 200, 0.8, 160], LoRen: [[9113447116, 9113445644, 9113447191], 170, 0.9, 120], NhatChia: [[9116176803], 90, 0.9, 70], NhatDa: [[9125901862], 80, 0.8, 60] };
const mot = (n, v, sp, far) => ({ $className: 'Sound', $properties: { SoundId: `rbxassetid://${n}`, Volume: Math.min(3.5, Math.max(0.05, Math.round(v / (DO_TO[n] ?? 150) * 100) / 100)), PlaybackSpeed: sp, RollOffMode: 'InverseTapered', RollOffMinDistance: 12, RollOffMaxDistance: far } });
const tieng = Object.fromEntries(Object.entries(TIENG).map(([k, [ids, ...o]]) => [k, ids.length > 1 ? { $className: 'Folder', ...Object.fromEntries(ids.map((n, i) => [i + 1, mot(n, ...o)])) } : mot(ids[0], ...o)]));

fs.mkdirSync(tmp, { recursive: true }); fs.mkdirSync(path.dirname(out), { recursive: true });
const clean = o => JSON.parse(JSON.stringify(o)), tree = clean({ $className: 'Folder', HamMo: hamMo(), LoRen: loRen(), ChiaKhoa: chiaKhoa(), DaMai: daMai(), Tieng: { $className: 'Folder', ...tieng } });
const pj = path.join(tmp, 'DiaDiem.project.json'); fs.writeFileSync(pj, JSON.stringify({ name: 'DiaDiem', tree }));
execFileSync('D:/tools/rojo/rojo.exe', ['build', pj, '-o', out], { stdio: 'inherit' });
const dem = o => Object.entries(o).reduce((n, [k, v]) => n + (k[0] !== '$' && v?.$className ? (/Part$/.test(v.$className) ? 1 : 0) + dem(v) : 0), 0);
console.log('TẠO:', out, ['HamMo', 'LoRen', 'ChiaKhoa', 'DaMai'].map(n => `${n} ${dem(tree[n])} khối`).join(', '));
