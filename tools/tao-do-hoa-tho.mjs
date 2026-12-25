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
const GO = [104, 68, 42], GO_DAM = [66, 42, 28], SON = [142, 40, 30], VANG = [206, 160, 74], DA = [98, 96, 94], DA_TOI = [70, 70, 72], REU = [70, 86, 60], DEN = [255, 176, 92];
const build = (name, tree) => {
  const out = path.join(root, 'art', name + '.rbxm');
  if (fs.existsSync(out)) return console.log('BỎ QUA (đã có):', name);
  const pj = path.join(tmp, name + '.project.json'); fs.writeFileSync(pj, JSON.stringify({ name, tree }));
  execFileSync('D:\\tools\\rojo\\rojo.exe', ['build', pj, '-o', out], { stdio: 'inherit' }); console.log('TẠO:', name);
};

// ===== sân đình =====
{ const g = {}; let n = 0; const add = (k, p) => (g[`${k}_${++n}`] = p);
  g.TamSan = mark([0, 0, 0]); g.DiemBoss = mark([0, 0, -18]); g.DiemNguoi = mark([0, 0, 26]);
  add('NenDat', part([190, 4, 190], [0, -3, 0], [58, 62, 50], 'Grass'));
  add('NenDa', part([100, 1, 100], [0, -0.5, 0], DA, 'Slate'));
  for (let i = 0; i < 5; i++) for (let k = 0; k < 5; k++) if ((i + k) % 2) add('GachLat', part([19.6, 0.1, 19.6], [-40 + i * 20, 0.02, -40 + k * 20], DA_TOI, 'Slate', { shadow: false, collide: false }));
  add('VongGiua', part([0.12, 20, 20], [0, 0.05, 0], [120, 100, 76], 'Slate', { shape: 'Cylinder', rot: [0, 0, 90], shadow: false, collide: false }));
  for (const s of [-1, 1]) {
    add('TuongThap', part([2, 5, 100], [s * 50, 2.5, 0], DA_TOI, 'Cobblestone')); add('GoTuong', part([3, 0.8, 101], [s * 50, 5.3, 0], REU, 'Slate'));
    add('TuongThap', part([38, 5, 2], [s * 31, 2.5, 50], DA_TOI, 'Cobblestone')); add('TuongSau', part([100, 5, 2], [0, 2.5, -50 * 1], DA_TOI, 'Cobblestone'));
    for (const z of [-44, 0, 44]) { add('CotDen', part([1, 11, 1], [s * 46, 5.5, z], GO_DAM));
      add('XaDen', part([4, 0.6, 0.6], [s * 44.5, 10.6, z], GO_DAM));
      add('LongDen', part([2, 2.6, 2], [s * 43, 8.6, z], DEN, 'Neon', { collide: false, shadow: false, kids: { Den: { $className: 'PointLight', $properties: { Color: rgb(255, 170, 95), Range: 34, Brightness: 1.6, Shadows: false } } } }));
      add('ChopDen', part([2.6, 0.4, 2.6], [s * 43, 10.1, z], SON, 'Wood', { collide: false })); }
    add('CotCong', part([2.6, 15, 2.6], [s * 11, 7.5, 50], SON)); }
  // rào vô hình chặn cổng + tường để không nhảy ra ngoài
  for (const [sz, p] of [[[104, 40, 2], [0, 20, 51]], [[104, 40, 2], [0, 20, -51]], [[2, 40, 104], [51, 20, 0]], [[2, 40, 104], [-51, 20, 0]]]) add('RaoVoHinh', part(sz, p, [255, 255, 255], 'SmoothPlastic', { tr: 1, shadow: false }));
  add('XaCong', part([28, 1.6, 2], [0, 13.6, 50], GO)); add('BienCong', part([10, 3, 0.6], [0, 11, 49.6], SON)); add('MaiCong', part([32, 1, 7], [0, 15.6, 50], [96, 52, 40], 'Slate'));
  // mái đình phía sau, ngoài sân
  add('DinhThan', part([54, 12, 10], [0, 6, -62], GO_DAM)); for (const x of [-24, -12, 0, 12, 24]) add('DinhCot', part([2, 13, 2], [x, 6.5, -55.5], SON));
  add('DinhMai', part([66, 9, 12], [0, 17, -56], [104, 56, 42], 'Slate', { wedge: true })); add('DinhMai', part([66, 9, 12], [0, 17, -68], [104, 56, 42], 'Slate', { wedge: true, rot: [0, 180, 0] }));
  for (const s of [-1, 1]) for (const z of [-70, 70, 20]) { add('GocCay', part([3, 26, 3], [s * 68, 13, z], [62, 50, 40])); add('TanCay', part([22, 14, 22], [s * 68, 28, z], [44, 62, 44], 'Grass', { shape: 'Ball', collide: false })); }
  build('SanDau', { $className: 'Model', ...g }); }

// ===== Hộ Pháp Gỗ: chân ở y = 0, nhìn về -Z =====
{ const M = (khop, parts) => ({ $className: 'Model', Khop: mark(khop, [0.4, 0.4, 0.4]), ...parts }), nc = { collide: false }, r = (...a) => ({ collide: false, rot: a });
  const arm = s => M([s * 3, 8.2, 0], { VaiGiap: part([2.4, 1.6, 2.6], [s * 3.2, 8.6, 0], SON, 'Wood', r(0, 0, s * -14)), CanhTay: part([1.5, 2.6, 1.5], [s * 3.3, 7, 0], GO, 'Wood', nc), VongTay: part([1.8, 0.5, 1.8], [s * 3.3, 5.8, 0], VANG, 'Metal', nc), BanTay: part([1.7, 1.7, 1.7], [s * 3.3, 4.8, 0], GO_DAM, 'Wood', nc) });
  const leg = s => M([s * 1.3, 4, 0], { Dui: part([1.9, 2.4, 2.1], [s * 1.35, 3, 0], GO, 'Wood', nc), Cang: part([1.7, 1.4, 1.8], [s * 1.35, 1.4, 0], GO_DAM, 'Wood', nc), BanChan: part([2.1, 0.8, 3], [s * 1.35, 0.4, -0.4], SON, 'Wood', nc) });
  build('HoPhapGo', { $className: 'Model',
    Than: M([0, 4, 0], { Hong: part([4.4, 1.4, 2.8], [0, 4.4, 0], SON, 'Wood', nc), ThatLung: part([4.7, 0.5, 3.1], [0, 5.2, 0], VANG, 'Metal', nc), Nguc: part([5, 3.6, 3.2], [0, 7.1, 0], GO, 'Wood', nc), GiapNguc: part([3.2, 2.4, 0.5], [0, 7.4, -1.7], SON, 'Wood', nc), NgocNguc: part([1, 1, 0.4], [0, 7.4, -2], [255, 140, 50], 'Neon', { ...nc, rot: [0, 0, 45] }), VatAo: part([2, 3, 0.3], [0, 3, -1.5], SON, 'Fabric', nc) }),
    Dau: M([0, 9, 0], { DauGo: part([2.6, 2.4, 2.5], [0, 10.2, 0], GO, 'Wood', nc), Tran: part([2.9, 0.6, 2.8], [0, 11.3, 0], SON, 'Wood', nc), BupSen: part([1.1, 1.8, 1.1], [0, 12.4, 0], VANG, 'Metal', r(0, 45, 0)), MatTrai: part([0.6, 0.28, 0.2], [-0.6, 10.5, -1.3], [255, 150, 60], 'Neon', r(0, 0, -16)), MatPhai: part([0.6, 0.28, 0.2], [0.6, 10.5, -1.3], [255, 150, 60], 'Neon', r(0, 0, 16)), Rau: part([1.6, 1.4, 0.6], [0, 9, -1.2], GO_DAM, 'Wood', nc) }),
    TayTrai: arm(-1), TayPhai: arm(1), ChanTrai: leg(-1), ChanPhai: leg(1),
    Chuy: M([3.3, 4.8, -0.2], { Can: part([0.6, 8, 0.6], [3.3, 7, -0.2], GO_DAM, 'Wood', nc), DauChuy: part([4, 2.6, 2.6], [3.3, 11.6, -0.2], GO, 'Wood', nc), DaiTren: part([4.2, 0.4, 2.8], [3.3, 12.3, -0.2], VANG, 'Metal', nc), DaiDuoi: part([4.2, 0.4, 2.8], [3.3, 10.9, -0.2], VANG, 'Metal', nc) }) }); }

// ===== vũ khí: "Cam" là chỗ tay nắm =====
build('VuKhi', { $className: 'Folder', ConGo: { $className: 'Model', Cam: mark([0, 0, 0], [0.3, 0.3, 0.3]), Than: part([0.45, 5.4, 0.45], [0, 1.7, 0], GO, 'Wood', { collide: false }), BitTren: part([0.6, 0.9, 0.6], [0, 4, 0], VANG, 'Metal', { collide: false }), BitDuoi: part([0.55, 0.4, 0.55], [0, -0.9, 0], VANG, 'Metal', { collide: false }), DayDo: part([0.55, 0.5, 0.55], [0, 0.7, 0], SON, 'Fabric', { collide: false }) } });

// ===== hiệu ứng: mỗi cái 1 khối tàng hình chứa ParticleEmitter + Sound. SoHat = số hạt phun 1 lần =====
{ const ns = (...k) => ({ NumberSequence: { keypoints: k.map(([time, value]) => ({ time, value, envelope: 0 })) } }), cs = c => ({ ColorSequence: { keypoints: [0, 1].map(time => ({ time, color: rgb(...c) })) } });
  const em = (n, c, o = {}) => ({ $className: 'ParticleEmitter', $attributes: { SoHat: n }, $properties: { Enabled: false, Rate: 0, Texture: `rbxasset://textures/particles/${o.khoi ? 'smoke' : 'sparkles'}_main.dds`, Color: cs(c), Size: ns([0, o.s ?? 0.6], [1, o.e ?? 0]), Transparency: ns([0, o.khoi ? 0.4 : 0], [1, 1]), Lifetime: { NumberRange: [o.l ?? 0.25, (o.l ?? 0.25) * 1.8] }, Speed: { NumberRange: [(o.v ?? 14) * 0.5, o.v ?? 14] }, SpreadAngle: [180, o.flat ? 8 : 180], Acceleration: [0, o.g ?? -20, 0], LightEmission: o.khoi ? 0 : 0.8, Rotation: { NumberRange: [0, 360] } } });
  const snd = (f, sp, v) => ({ $className: 'Sound', $properties: { SoundId: `rbxasset://sounds/${f}`, PlaybackSpeed: sp, Volume: v, RollOffMaxDistance: 120 } });
  const fx = k => ({ ...mark([0, 0, 0]), ...k }); const NO = 'impact_explosion_03.mp3', DAP = 'action_jump_land.mp3';
  const t = { TrungDon: fx({ Dam: em(10, [196, 140, 84]), Tieng: snd(DAP, 1.5, 0.8) }), DoThuong: fx({ Tia: em(8, [220, 220, 210]), Tieng: snd(DAP, 0.8, 0.9) }),
    DoChuan: fx({ Tia: em(26, [255, 214, 110], { s: 0.9, v: 26 }), Tieng: snd(NO, 2.6, 0.7) }), BaoDon: fx({ Loe: em(6, [255, 120, 50], { s: 2.2, v: 4, g: 0, l: 0.2 }), Tieng: snd('volume_slider.ogg', 0.7, 0.8) }),
    SongDat: fx({ Bui: em(26, [128, 112, 92], { khoi: 1, s: 2, e: 5, v: 22, flat: 1, l: 0.5, g: 2 }), Tieng: snd(NO, 1.1, 0.8) }), NeBui: fx({ Bui: em(6, [140, 128, 112], { khoi: 1, s: 1, e: 2.4, v: 6, g: 1, l: 0.3 }) }),
    HoiMau: fx({ Dom: em(18, [150, 235, 140], { v: 6, g: 8, l: 0.6 }), Tieng: snd('action_get_up.mp3', 1.4, 0.6) }), Choang: fx({ Sao: em(22, [255, 214, 90], { v: 12, g: 0, l: 0.6 }), Tieng: snd(NO, 1.8, 0.8) }),
    KetLieu: fx({ Dam: em(40, [255, 176, 80], { s: 1.2, v: 34, l: 0.4 }), Tieng: snd(NO, 1.5, 1) }), BossChet: fx({ Tan: em(70, [255, 150, 70], { s: 0.8, v: 16, g: 6, l: 1.4 }), Khoi: em(30, [70, 62, 60], { khoi: 1, s: 3, e: 8, v: 12, g: 4, l: 1.2 }), Tieng: snd(NO, 0.6, 1) }),
    VongSong: part([2, 0.6, 1.2], [0, 0, 0], [214, 150, 84], 'Neon', { collide: false, shadow: false, tr: 0.25 }), VachLao: part([8, 0.1, 28], [0, 0, 0], [255, 96, 50], 'Neon', { collide: false, shadow: false, tr: 0.7 }) };
  build('HieuUng', { $className: 'Folder', ...t }); }

// ===== ánh sáng =====
build('AnhSang', { $className: 'Folder', $attributes: { GioTrongNgay: 0.6, DoSang: 1.4, MauMoiTruong: { Color3: rgb(86, 84, 108) } },
  KhongKhi: { $className: 'Atmosphere', $properties: { Density: 0.36, Offset: 0.1, Color: rgb(120, 122, 150), Decay: rgb(60, 56, 80), Glare: 0, Haze: 1.6 } },
  ChinhMau: { $className: 'ColorCorrectionEffect', $properties: { Contrast: 0.12, Saturation: 0.05, TintColor: rgb(255, 244, 232) } },
  Loe: { $className: 'BloomEffect', $properties: { Intensity: 0.5, Size: 24, Threshold: 1.4 } } });
