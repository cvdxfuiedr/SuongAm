// Sinh bản THÔ hiệu ứng kỹ năng 4 nhân vật: art/HieuUngNhanVat.rbxm. File đã có thì BỎ QUA, không ghi đè.
// Chạy: node tools/tao-hieu-ung-nhan-vat.mjs      Tên khai ở ArtNames.HIEU_UNG_NHAN_VAT, cách dùng ở src/client/NhanVatView.luau.
// Khối gốc giữ đúng trục: mũi tên dài theo -Z, dây dài theo X, dấu ấn là trụ nằm (X là bề dày), còn lại dựng theo Y.
import fs from 'node:fs'; import path from 'node:path'; import { execFileSync } from 'node:child_process';
const root = path.resolve(import.meta.dirname, '..'), tmp = path.join(root, 'tmp', 'hieu-ung-nv'), out = path.join(root, 'art', 'HieuUngNhanVat.rbxm');
if (fs.existsSync(out)) { console.log('BỎ QUA (đã có):', out); process.exit(0); }
const rgb = c => c.map(v => v / 255);
const part = (size, color, material, o = {}) => ({ $className: 'Part', $properties: { Size: size, Color: rgb(color), Material: material, Anchored: true, CanCollide: false, CanQuery: false, CanTouch: false,
  CastShadow: o.shadow ?? false, Transparency: o.tr ?? 0, TopSurface: 'Smooth', BottomSurface: 'Smooth', ...(o.shape ? { Shape: o.shape } : {}) }, ...(o.kids || {}) });
const ns = (...k) => ({ NumberSequence: { keypoints: k.map(([time, value]) => ({ time, value, envelope: 0 })) } }), cs = c => ({ ColorSequence: { keypoints: [0, 1].map(time => ({ time, color: rgb(c) })) } });
// n = số hạt phun một lần (SoHat). flat: tỏa ngang sát đất. rate: phun liền khi đang hiện
const em = (n, c, o = {}) => ({ $className: 'ParticleEmitter', $attributes: { SoHat: n }, $properties: { Enabled: false, Rate: o.rate ?? 0, Texture: `rbxasset://textures/particles/${o.khoi ? 'smoke' : 'sparkles'}_main.dds`, Color: cs(c),
  Size: ns([0, o.s ?? 0.6], [1, o.e ?? 0]), Transparency: ns([0, o.khoi ? 0.4 : 0], [1, 1]), Lifetime: { NumberRange: [o.l ?? 0.25, (o.l ?? 0.25) * 1.8] }, Speed: { NumberRange: [(o.v ?? 14) * 0.5, o.v ?? 14] },
  SpreadAngle: o.len ? [16, 16] : [180, o.flat ? 8 : 180], Acceleration: [0, o.g ?? -20, 0], LightEmission: o.khoi ? 0 : 0.8, Rotation: { NumberRange: [0, 360] } } });
const snd = (f, sp, v) => ({ $className: 'Sound', $properties: { SoundId: `rbxasset://sounds/${f}`, PlaybackSpeed: sp, Volume: v, RollOffMaxDistance: 120 } });
const NO = 'impact_explosion_03.mp3', DAP = 'action_jump_land.mp3', KENG = 'volume_slider.ogg';
const fx = kids => part([1, 1, 1], [255, 0, 255], 'SmoothPlastic', { tr: 1, kids });
const SAT = [92, 96, 104], DONG = [176, 138, 74], GO = [78, 56, 40], THEP = [206, 210, 216], BUI = [104, 90, 76];

const tree = { $className: 'Folder',
  // khiên: tấm sắt dựng, cạnh sáng vàng để thấy vòng từ xa
  KhienSat: part([3.6, 5, 0.5], SAT, 'Metal', { shadow: true, kids: { Bui: em(0, DONG, { rate: 5, s: 0.25, v: 3, g: 3, l: 0.5, len: 1 }) } }),
  // tên: đuôi vệt sáng nhẹ, mũi xuyên to và cháy sáng
  MuiTen: part([0.18, 0.18, 3], THEP, 'Neon', { kids: { Vet: em(0, [206, 236, 210], { rate: 40, s: 0.3, v: 1, g: 0, l: 0.12 }) } }),
  MuiTenXuyen: part([0.4, 0.4, 5], [170, 255, 190], 'Neon', { kids: { Vet: em(0, [126, 240, 150], { rate: 90, s: 0.7, v: 2, g: 0, l: 0.2 }) } }),
  CocDay: part([0.3, 3, 0.3], GO, 'Wood', { shadow: true }),
  SoiDay: part([16, 0.08, 0.08], [206, 196, 170], 'Fabric'),
  TenRoi: part([0.18, 3, 0.18], [196, 226, 200], 'Neon', { tr: 0.1 }),
  DauAn: part([0.1, 10, 10], [255, 255, 255], 'Neon', { shape: 'Cylinder', tr: 0.72 }),
  BongMua: part([2, 5, 1], [226, 86, 84], 'ForceField', { tr: 0.2 }),
  QuatDat: fx({ Dat: em(26, BUI, { khoi: 1, s: 1.6, e: 4, v: 20, g: -4, l: 0.45, flat: 1 }), Da: em(14, [150, 132, 112], { s: 0.5, v: 24, g: -60, l: 0.4 }), Tieng: snd(NO, 1.15, 0.8), Tieng2: snd(DAP, 0.6, 0.8) }),
  NoAn: fx({ Sang: em(30, [255, 190, 120], { s: 1.2, v: 26, g: 0, l: 0.3 }), Khoi: em(8, [86, 80, 90], { khoi: 1, s: 2, e: 5, v: 9, g: 2, l: 0.5 }), Tieng: snd(NO, 1.35, 0.7) }),
  DoiMatNa: fx({ Vai: em(18, [226, 86, 84], { s: 0.6, v: 10, g: 2, l: 0.35 }), Khoi: em(4, [60, 48, 54], { khoi: 1, s: 1.2, e: 3, v: 5, g: 2, l: 0.35 }), Tieng: snd(KENG, 1.6, 0.6) }),
  TungChieu: fx({ Vong: em(30, [255, 224, 150], { s: 0.9, v: 22, g: 0, l: 0.35, flat: 1 }), Len: em(14, [255, 240, 200], { s: 0.6, v: 14, g: 8, l: 0.5 }), Tieng: snd(NO, 1.8, 0.45), Tieng2: snd(KENG, 0.8, 0.6) }),
  BanCung: fx({ Tia: em(5, [220, 240, 220], { s: 0.35, v: 10, g: 0, l: 0.12 }), Tieng: snd(DAP, 2.4, 0.5) }),
};
const names = fs.readFileSync(path.join(root, 'src/shared/ArtNames.luau'), 'utf8').match(/HIEU_UNG_NHAN_VAT = \{([^}]*)\}/)[1].match(/\w+/g);
const lech = names.filter(n => !tree[n]).concat(Object.keys(tree).filter(n => n[0] !== '$' && !names.includes(n)));
if (lech.length) throw new Error('Tên lệch với ArtNames: ' + lech.join(', '));
fs.mkdirSync(tmp, { recursive: true });
const pj = path.join(tmp, 'HieuUngNhanVat.project.json'); fs.writeFileSync(pj, JSON.stringify({ name: 'HieuUngNhanVat', tree }));
execFileSync('D:/tools/rojo/rojo.exe', ['build', pj, '-o', out], { stdio: 'inherit' });
console.log(names.length, 'mẫu');
