// Sinh bản đồ họa THÔ lần đầu cho art/*.rbxm. File nào đã có thì BỎ QUA, không bao giờ ghi đè đồ người khác sửa.
// Chạy: node tools/tao-do-hoa-tho.mjs
import fs from 'node:fs'; import path from 'node:path'; import { execFileSync } from 'node:child_process';
const root = path.resolve(import.meta.dirname, '..'), tmp = path.join(root, 'tmp'); fs.mkdirSync(tmp, { recursive: true });
const rgb = (r, g, b) => [r / 255, g / 255, b / 255], D = Math.PI / 180;
function rot(x = 0, y = 0, z = 0) { // CFrame.Angles(x,y,z) = Rx*Ry*Rz
  const [a, b, c] = [x * D, y * D, z * D], [ca, sa, cb, sb, cc, sc] = [Math.cos(a), Math.sin(a), Math.cos(b), Math.sin(b), Math.cos(c), Math.sin(c)];
  return [[cb * cc, -cb * sc, sb], [ca * sc + sa * sb * cc, ca * cc - sa * sb * sc, -sa * cb], [sa * sc - ca * sb * cc, sa * cc + ca * sb * sc, ca * cb]];
}
const part = (size, pos, color, material = 'Wood', o = {}) => ({ $className: o.wedge ? 'WedgePart' : 'Part', $properties: {
  Size: size, CFrame: { CFrame: { position: pos, orientation: rot(...(o.rot || [])) } }, Color: rgb(...color), Material: material, Anchored: true,
  CanCollide: o.collide ?? true, Transparency: o.tr ?? 0, CastShadow: o.shadow ?? true, TopSurface: 'Smooth', BottomSurface: 'Smooth', ...(o.shape ? { Shape: o.shape } : {}) }, ...(o.kids || {}) });
const mark = (pos, size = [1, 1, 1]) => part(size, pos, [255, 0, 255], 'SmoothPlastic', { collide: false, tr: 1, shadow: false });
const GO_DAM = [52, 42, 38], DA = [96, 98, 106], DA_TOI = [68, 70, 79], DA_SANG = [120, 122, 128], REU = [62, 72, 60], SAT = [92, 97, 108], SAT_TOI = [50, 53, 62], DONG = [138, 112, 66], VAI = [70, 28, 34], THAN_HONG = [255, 128, 52], KINH = [104, 146, 214];
const build = (name, tree) => {
  const out = path.join(root, 'art', name + '.rbxm');
  if (fs.existsSync(out)) return console.log('BỎ QUA (đã có):', name);
  const pj = path.join(tmp, name + '.project.json'); fs.writeFileSync(pj, JSON.stringify({ name, tree }));
  execFileSync('D:\\tools\\rojo\\rojo.exe', ['build', pj, '-o', out], { stdio: 'inherit' }); console.log('TẠO:', name);
};

// ===== sân trước nhà thờ đổ =====
{ const g = {}; let n = 0; const add = (k, p) => (g[`${k}_${++n}`] = p); let seed = 7; const rnd = () => (seed = (seed * 16807) % 2147483647) / 2147483647;
  const tron = (d, h, pos, c, m, o = {}) => part([h, d, d], pos, c, m, { shape: 'Cylinder', rot: [0, 0, 90], ...o }), kc = { collide: false, shadow: false };
  g.TamSan = mark([0, 0, 0]); g.DiemBoss = mark([0, 0, -18]); g.DiemNguoi = mark([0, 0, 26]);
  add('NenDat', part([210, 4, 210], [0, -3, 0], [50, 52, 50], 'Ground'));
  add('NenDa', part([100, 1, 100], [0, -0.5, 0], DA, 'Slate'));
  for (let i = 0; i < 5; i++) for (let k = 0; k < 5; k++) if ((i + k) % 2) add('GachLat', part([19.6, 0.1, 19.6], [-40 + i * 20, 0.02, -40 + k * 20], DA_TOI, 'Slate', kc));
  add('VongNgoai', tron(26, 0.12, [0, 0.05, 0], SAT_TOI, 'Metal', kc)); add('VongTrong', tron(24, 0.12, [0, 0.09, 0], DA_TOI, 'Slate', kc)); add('VongGiua', tron(6, 0.12, [0, 0.13, 0], DONG, 'CorrodedMetal', kc));
  // tường thấp, răng cưa sứt mẻ
  for (const s of [-1, 1]) { add('Tuong', part([2, 5, 100], [s * 50, 2.5, 0], DA_TOI, 'Cobblestone')); add('Tuong', part([38, 5, 2], [s * 31, 2.5, 50], DA_TOI, 'Cobblestone'));
    for (let z = -46; z <= 46; z += 7) if (rnd() > 0.25) { const h = 1 + rnd() * 2.4; add('RangCua', part([2.4, h, 3.6], [s * 50, 5 + h / 2, z], rnd() > 0.6 ? REU : DA_TOI, 'Cobblestone', { rot: [0, rnd() * 8 - 4, 0] })); }
    for (const z of [-44, 0, 44]) { add('ChanLo', part([0.8, 5, 0.8], [s * 45, 2.5, z], SAT_TOI, 'Metal')); add('LoLua', tron(3.4, 1.1, [s * 45, 5.4, z], SAT_TOI, 'CorrodedMetal'));
      add('Than', tron(2.7, 0.5, [s * 45, 5.9, z], THAN_HONG, 'Neon', { ...kc, kids: { Den: { $className: 'PointLight', $properties: { Color: rgb(255, 150, 80), Range: 36, Brightness: 1.8, Shadows: false } }, Lua: { $className: 'Fire', $properties: { Size: 5, Heat: 7, Color: rgb(255, 140, 60), SecondaryColor: rgb(120, 40, 30) } } } })); }
    for (let i = 0; i < 4; i++) { const h = 1 + rnd() * 1.6; add('GachVo', part([1.4 + rnd() * 2, h, 1.4 + rnd() * 2], [s * (40 + rnd() * 7), h / 2, -42 - rnd() * 5], DA, 'Slate', { rot: [0, rnd() * 90, 0] })); }
    add('CotCong', part([4, 16, 4], [s * 11, 8, 50], DA_TOI, 'Cobblestone')); add('MuCot', part([5, 1.2, 5], [s * 11, 16.6, 50], DA, 'Slate')); }
  add('Tuong', part([100, 5, 2], [0, 2.5, -50], DA_TOI, 'Cobblestone')); add('DamCong', part([20, 2.4, 3], [0, 14.4, 50], DA, 'Slate'));
  for (let x = -8; x <= 8; x += 2) add('SongSat', part([0.4, 13, 0.4], [x, 6.6, 50], SAT_TOI, 'CorrodedMetal')); for (const y of [3, 7, 11]) add('SongSat', part([18, 0.4, 0.5], [0, y, 50], SAT_TOI, 'CorrodedMetal'));
  // rào vô hình để không nhảy ra ngoài
  for (const [sz, p] of [[[104, 40, 2], [0, 20, 51]], [[104, 40, 2], [0, 20, -51]], [[2, 40, 104], [51, 20, 0]], [[2, 40, 104], [-51, 20, 0]]]) add('RaoVoHinh', part(sz, p, [255, 255, 255], 'SmoothPlastic', { tr: 1, shadow: false }));
  // mặt tiền nhà thờ sau lưng boss: cửa vòm, cửa kính tròn, đầu hồi sứt một bên
  add('MatTien', part([48, 32, 5], [0, 16, -62], DA_TOI, 'Cobblestone'));
  add('DauHoi', part([5, 18, 24], [-12, 41, -62], DA_TOI, 'Cobblestone', { wedge: true, rot: [0, 90, 0] })); add('DauHoi', part([5, 9, 13], [6.5, 36.5, -62], DA_TOI, 'Cobblestone', { wedge: true, rot: [0, -90, 0] }));
  add('KhungCua', part([17, 14, 1], [0, 7, -59.4], DA_SANG, 'Slate')); add('KhungCua', part([12, 12, 1], [0, 14, -59.4], DA_SANG, 'Slate', { rot: [0, 0, 45] }));
  add('CuaToi', part([12.6, 14, 1.2], [0, 7, -59.1], [16, 16, 22], 'Slate')); add('CuaToi', part([8.9, 8.9, 1.2], [0, 14, -59.1], [16, 16, 22], 'Slate', { rot: [0, 0, 45] }));
  add('VienKinh', part([1.2, 13, 13], [0, 27.5, -59.4], DA_SANG, 'Slate', { shape: 'Cylinder', rot: [0, 90, 0] }));
  add('KinhTron', part([1.4, 11, 11], [0, 27.5, -59.2], KINH, 'Neon', { shape: 'Cylinder', rot: [0, 90, 0], ...kc, tr: 0.15, kids: { Den: { $className: 'PointLight', $properties: { Color: rgb(120, 160, 230), Range: 45, Brightness: 1, Shadows: false } } } }));
  for (const r of [0, 45, 90, 135]) add('NanKinh', part([0.6, 11, 0.5], [0, 27.5, -58.4], SAT_TOI, 'Metal', { rot: [0, 0, r], collide: false })); add('TamKinh', part([1, 3, 3], [0, 27.5, -58.4], SAT_TOI, 'Metal', { shape: 'Cylinder', rot: [0, 90, 0], collide: false }));
  for (const x of [-22, -12, 12, 22]) { add('TruOp', part([3, 26, 3], [x, 13, -59], DA, 'Slate')); add('TruOp', part([3, 5, 3], [x, 28.5, -59], DA, 'Slate', { wedge: true, rot: [0, 180, 0] })); }
  // tháp trái còn chuông, tháp phải gãy
  add('Thap', part([14, 38, 14], [-34, 19, -64], DA_TOI, 'Cobblestone')); for (const [x, z] of [[-1, -1], [1, -1], [-1, 1], [1, 1]]) add('CotThap', part([3, 12, 3], [-34 + x * 5.5, 44, -64 + z * 5.5], DA_TOI, 'Cobblestone'));
  add('ChuongThap', tron(5, 4.4, [-34, 44, -64], DONG, 'CorrodedMetal')); add('VanhChuong', tron(6.6, 1, [-34, 41.6, -64], DONG, 'CorrodedMetal'));
  for (const [w, y, h] of [[15, 51, 2], [12, 54, 4], [8.5, 58.5, 5], [5, 64, 6], [2, 70, 6]]) add('ChopThap', part([w, h, w], [-34, y, -64], SAT_TOI, 'Slate'));
  add('Thap', part([14, 22, 14], [34, 11, -64], DA_TOI, 'Cobblestone')); for (const [x, z, h] of [[-4.5, -4.5, 9], [4.5, -4.5, 4], [-4.5, 4.5, 6], [4, 4, 2]]) add('ThapGay', part([5, h, 5], [34 + x, 22 + h / 2, -64 + z], DA_TOI, 'Cobblestone', { rot: [0, rnd() * 10, 0] }));
  // cây khô ngoài tường
  for (const s of [-1, 1]) for (const z of [-34, 8, 58]) { const x = s * (64 + rnd() * 8); add('CayKho', part([2.4, 24, 2.4], [x, 12, z], GO_DAM, 'Wood', { rot: [0, 30, s * 4] }));
    for (const [y, l, r] of [[15, 11, 48], [19, 9, -52], [23, 9, 26], [24, 8, -24]]) add('CanhKho', part([1, l, 1], [x - Math.sin(r * D) * l * 0.45 - s * 0.4, y + Math.cos(r * D) * l * 0.45, z], GO_DAM, 'Wood', { rot: [0, 0, r], collide: false })); }
  build('SanDau', { $className: 'Model', ...g }); }

// ===== Kẻ Gác Chuông: chân ở y = 0, nhìn về -Z =====
{ const M = (khop, parts) => ({ $className: 'Model', Khop: mark(khop, [0.4, 0.4, 0.4]), ...parts }), nc = { collide: false }, r = (...a) => ({ collide: false, rot: a }), tru = (...a) => ({ collide: false, shape: 'Cylinder', rot: a });
  const arm = s => M([s * 3, 8.2, 0], { VaiGiap: part([2.7, 1.5, 3], [s * 3.3, 8.9, 0], SAT, 'Metal', r(0, 0, s * -16)), VaiDuoi: part([2.2, 0.8, 2.6], [s * 3.6, 7.9, 0], SAT_TOI, 'Metal', r(0, 0, s * -16)), GaiVai: part([0.5, 1.6, 0.5], [s * 3.6, 10, 0], SAT_TOI, 'Metal', r(0, 45, s * -16)),
    CanhTay: part([1.4, 2.4, 1.4], [s * 3.3, 7, 0], SAT_TOI, 'Metal', nc), BaoTay: part([1.9, 1.5, 1.9], [s * 3.3, 5.9, 0], SAT, 'Metal', nc), VienTay: part([2.1, 0.3, 2.1], [s * 3.3, 6.6, 0], DONG, 'Metal', nc), BanTay: part([1.5, 1.4, 1.5], [s * 3.3, 4.7, 0], SAT_TOI, 'Metal', nc) });
  const leg = s => M([s * 1.3, 4, 0], { Dui: part([1.9, 2.2, 2], [s * 1.35, 3.1, 0], SAT_TOI, 'Metal', nc), Goi: part([1.5, 1, 0.8], [s * 1.35, 2.5, -1], SAT, 'Metal', r(45, 0, 0)), Cang: part([1.7, 1.6, 1.8], [s * 1.35, 1.5, 0], SAT, 'Metal', nc), BanChan: part([1.9, 0.8, 3], [s * 1.35, 0.4, -0.4], SAT_TOI, 'Metal', nc) });
  build('KeGacChuong', { $className: 'Model',
    Than: M([0, 4, 0], { Hong: part([4.2, 1.4, 2.6], [0, 4.4, 0], SAT_TOI, 'Metal', nc), ThatLung: part([4.5, 0.5, 3], [0, 5.3, 0], DONG, 'Metal', nc), Nguc: part([4.8, 3.5, 3], [0, 7.2, 0], SAT_TOI, 'Metal', nc),
      GiapTrai: part([2.2, 2.9, 0.6], [-1.1, 7.4, -1.6], SAT, 'Metal', r(0, 14, 0)), GiapPhai: part([2.2, 2.9, 0.6], [1.1, 7.4, -1.6], SAT, 'Metal', r(0, -14, 0)), KheSang: part([0.22, 2.3, 0.3], [0, 7.4, -1.85], THAN_HONG, 'Neon', { ...nc, shadow: false }),
      CoAo: part([3.4, 0.7, 2.6], [0, 9, 0], SAT, 'Metal', nc), VatAo: part([2.2, 3.5, 0.3], [0, 3.2, -1.5], VAI, 'Fabric', nc), AoChoang: part([4.8, 7, 0.35], [0, 5.4, 2], VAI, 'Fabric', r(-7, 0, 0)) }),
    Dau: M([0, 9, 0], { MuSat: part([2.5, 2.6, 2.6], [0, 10.3, 0], SAT, 'Metal', tru(0, 0, 90)), VanhMu: part([0.5, 2.9, 2.9], [0, 9.3, 0], SAT_TOI, 'Metal', tru(0, 0, 90)), DinhMu: part([0.5, 2.8, 2.8], [0, 11.5, 0], SAT_TOI, 'Metal', tru(0, 0, 90)),
      KheMat: part([1.9, 0.28, 0.5], [0, 10.6, -1.12], THAN_HONG, 'Neon', { ...nc, shadow: false }), SongMui: part([0.35, 2.3, 0.5], [0, 10.2, -1.25], DONG, 'Metal', nc),
      GaiTrai: part([0.4, 1.7, 0.4], [-0.95, 12.3, 0], SAT_TOI, 'Metal', r(0, 45, 12)), GaiGiua: part([0.45, 2.3, 0.45], [0, 12.6, 0], DONG, 'Metal', r(0, 45, 0)), GaiPhai: part([0.4, 1.7, 0.4], [0.95, 12.3, 0], SAT_TOI, 'Metal', r(0, 45, -12)) }),
    TayTrai: arm(-1), TayPhai: arm(1), ChanTrai: leg(-1), ChanPhai: leg(1),
    // búa = quả chuông nứt nằm ngang trên cán
    Chuy: M([3.3, 4.8, -0.2], { Can: part([0.6, 8.4, 0.6], [3.3, 7, -0.2], GO_DAM, 'Wood', nc), DaiCan: part([0.8, 0.6, 0.8], [3.3, 9.7, -0.2], SAT_TOI, 'Metal', nc), NumChuong: part([0.7, 1.3, 1.3], [1.4, 11.6, -0.2], SAT_TOI, 'Metal', tru(0, 0, 0)), VaiChuong: part([0.8, 2.2, 2.2], [2.1, 11.6, -0.2], DONG, 'CorrodedMetal', tru(0, 0, 0)),
      ThanChuong: part([1.9, 2.8, 2.8], [3.3, 11.6, -0.2], DONG, 'CorrodedMetal', tru(0, 0, 0)), LoeChuong: part([0.8, 3.3, 3.3], [4.5, 11.6, -0.2], DONG, 'CorrodedMetal', tru(0, 0, 0)), MiengChuong: part([0.4, 3.8, 3.8], [5, 11.6, -0.2], DONG, 'Metal', tru(0, 0, 0)), LongChuong: part([0.1, 3, 3], [5.2, 11.6, -0.2], [20, 18, 18], 'Slate', tru(0, 0, 0)),
      VetNut: part([1.8, 0.16, 0.2], [3.9, 11.9, -1.72], THAN_HONG, 'Neon', { ...nc, shadow: false, rot: [0, 0, 24] }) }) }); }

// ===== vũ khí: "Cam" là chỗ tay nắm =====
{ const nc = { collide: false }; build('VuKhi', { $className: 'Folder', ChuyDai: { $className: 'Model', Cam: mark([0, 0, 0], [0.3, 0.3, 0.3]), Than: part([0.36, 4.6, 0.36], [0, 1.3, 0], GO_DAM, 'Wood', nc), QuanTay: part([0.46, 1.2, 0.46], [0, 0.1, 0], VAI, 'Fabric', nc), ChuoiSat: part([0.6, 0.5, 0.6], [0, -1.1, 0], SAT_TOI, 'Metal', nc),
  DauChuy: part([0.7, 1.4, 0.7], [0, 4, 0], SAT_TOI, 'Metal', nc), CanhNgang: part([1.5, 1, 0.2], [0, 4, 0], SAT, 'Metal', nc), CanhDoc: part([0.2, 1, 1.5], [0, 4, 0], SAT, 'Metal', nc), MuiNhon: part([0.35, 0.7, 0.35], [0, 4.9, 0], SAT, 'Metal', { ...nc, rot: [0, 45, 0] }) } }); }

// ===== hiệu ứng: mỗi cái 1 khối tàng hình chứa ParticleEmitter + Sound. SoHat = số hạt phun 1 lần =====
{ const ns = (...k) => ({ NumberSequence: { keypoints: k.map(([time, value]) => ({ time, value, envelope: 0 })) } }), cs = c => ({ ColorSequence: { keypoints: [0, 1].map(time => ({ time, color: rgb(...c) })) } });
  const em = (n, c, o = {}) => ({ $className: 'ParticleEmitter', $attributes: { SoHat: n }, $properties: { Enabled: false, Rate: 0, Texture: `rbxasset://textures/particles/${o.khoi ? 'smoke' : 'sparkles'}_main.dds`, Color: cs(c), Size: ns([0, o.s ?? 0.6], [1, o.e ?? 0]), Transparency: ns([0, o.khoi ? 0.4 : 0], [1, 1]), Lifetime: { NumberRange: [o.l ?? 0.25, (o.l ?? 0.25) * 1.8] }, Speed: { NumberRange: [(o.v ?? 14) * 0.5, o.v ?? 14] }, SpreadAngle: [180, o.flat ? 8 : 180], Acceleration: [0, o.g ?? -20, 0], LightEmission: o.khoi ? 0 : 0.8, Rotation: { NumberRange: [0, 360] } } });
  const snd = (f, sp, v) => ({ $className: 'Sound', $properties: { SoundId: `rbxasset://sounds/${f}`, PlaybackSpeed: sp, Volume: v, RollOffMaxDistance: 120 } });
  const fx = k => ({ ...mark([0, 0, 0]), ...k }); const NO = 'impact_explosion_03.mp3', DAP = 'action_jump_land.mp3';
  const t = { TrungDon: fx({ Dam: em(10, [255, 196, 120]), Tieng: snd(DAP, 1.5, 0.8) }), DoThuong: fx({ Tia: em(8, [220, 220, 210]), Tieng: snd(DAP, 0.8, 0.9) }),
    DoChuan: fx({ Tia: em(26, [255, 214, 110], { s: 0.9, v: 26 }), Tieng: snd(NO, 2.6, 0.7) }), BaoDon: fx({ Loe: em(6, [255, 120, 50], { s: 2.2, v: 4, g: 0, l: 0.2 }), Tieng: snd('volume_slider.ogg', 0.7, 0.8) }),
    SongDat: fx({ Bui: em(26, [112, 112, 116], { khoi: 1, s: 2, e: 5, v: 22, flat: 1, l: 0.5, g: 2 }), Tieng: snd(NO, 1.1, 0.8) }), NeBui: fx({ Bui: em(6, [124, 124, 128], { khoi: 1, s: 1, e: 2.4, v: 6, g: 1, l: 0.3 }) }),
    HoiMau: fx({ Dom: em(18, [255, 206, 120], { v: 6, g: 8, l: 0.6 }), Tieng: snd('action_get_up.mp3', 1.4, 0.6) }), Choang: fx({ Sao: em(22, [255, 214, 90], { v: 12, g: 0, l: 0.6 }), Tieng: snd(NO, 1.8, 0.8) }),
    KetLieu: fx({ Dam: em(40, [255, 176, 80], { s: 1.2, v: 34, l: 0.4 }), Tieng: snd(NO, 1.5, 1) }), BossChet: fx({ Tan: em(70, [255, 150, 70], { s: 0.8, v: 16, g: 6, l: 1.4 }), Khoi: em(30, [70, 62, 60], { khoi: 1, s: 3, e: 8, v: 12, g: 4, l: 1.2 }), Tieng: snd(NO, 0.6, 1) }),
    VongSong: part([2, 0.6, 1.2], [0, 0, 0], [214, 150, 84], 'Neon', { collide: false, shadow: false, tr: 0.25 }), VachLao: part([8, 0.1, 28], [0, 0, 0], [255, 96, 50], 'Neon', { collide: false, shadow: false, tr: 0.7 }) };
  build('HieuUng', { $className: 'Folder', ...t }); }

// ===== ánh sáng: đêm lạnh, sương xanh xám =====
build('AnhSang', { $className: 'Folder', $attributes: { GioTrongNgay: 0.4, DoSang: 1.5, MauMoiTruong: { Color3: rgb(84, 90, 108) } },
  KhongKhi: { $className: 'Atmosphere', $properties: { Density: 0.38, Offset: 0.1, Color: rgb(128, 136, 156), Decay: rgb(56, 60, 76), Glare: 0, Haze: 2 } },
  ChinhMau: { $className: 'ColorCorrectionEffect', $properties: { Contrast: 0.14, Saturation: -0.12, TintColor: rgb(236, 242, 255) } },
  Loe: { $className: 'BloomEffect', $properties: { Intensity: 0.5, Size: 24, Threshold: 1.4 } } });
