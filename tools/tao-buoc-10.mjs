// Sinh bản THÔ của bước 10b: art/VuKhi10 (4 vũ khí), QuyDaBao, VuaSuong (2 trùm), HieuUng10 (hiệu ứng) .rbxm.
// File nào đã có thì BỎ QUA, không bao giờ ghi đè đồ người khác sửa. Chạy: node tools/tao-buoc-10.mjs
// Muốn làm lại một file thô: tự xóa file đó trong art/ rồi chạy lại. Tên bộ phận khai ở src/shared/ArtNames.luau.
// Trùm: mỗi bộ phận có khối tàng hình "Khop" = điểm xoay, chân ở y = 0, mặt nhìn -Z. Vũ khí: "Cam" = chỗ tay nắm, thân hướng +Y, lưỡi -Z / +Z.
import fs from 'node:fs'; import path from 'node:path'; import { execFileSync } from 'node:child_process';
const root = path.resolve(import.meta.dirname, '..'), tmp = path.join(root, 'tmp', 'buoc-10'); fs.mkdirSync(tmp, { recursive: true });
const D = Math.PI / 180, rgb = c => c.map(v => v / 255);
function rot(x = 0, y = 0, z = 0) { // CFrame.Angles(x,y,z) = Rx*Ry*Rz
  const [a, b, c] = [x * D, y * D, z * D], [ca, sa, cb, sb, cc, sc] = [Math.cos(a), Math.sin(a), Math.cos(b), Math.sin(b), Math.cos(c), Math.sin(c)];
  return [[cb * cc, -cb * sc, sb], [ca * sc + sa * sb * cc, ca * cc - sa * sb * sc, -sa * cb], [sa * sc - ca * sb * cc, sa * cc + ca * sb * sc, ca * cb]];
}
const part = (size, pos, color, material, o = {}) => ({ $className: o.wedge ? 'WedgePart' : 'Part', $properties: {
  Size: size, CFrame: { CFrame: { position: pos, orientation: o.m || rot(...(o.rot || [])) } }, Color: rgb(color), Material: material, Anchored: true, CanCollide: false, CanQuery: false, CanTouch: false,
  Transparency: o.tr ?? 0, CastShadow: o.shadow ?? true, TopSurface: 'Smooth', BottomSurface: 'Smooth', ...(o.shape ? { Shape: o.shape } : {}) }, ...(o.kids || {}) });
const mark = (pos, s = 0.4) => part([s, s, s], pos, [255, 0, 255], 'SmoothPlastic', { tr: 1, shadow: false });
const sub = (a, b) => a.map((v, i) => v - b[i]), len = v => Math.hypot(...v), nor = v => v.map(x => x / len(v)), cross = (a, b) => [a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0]];
// khối dài từ điểm a tới b (trục Y chạy dọc). w = [rộng, dày], ra = hướng mặt trước của khối
const seg = (a, b, w, color, material, o = {}) => { const y = nor(sub(b, a)); let z = o.ra || [0, 0, 1]; if (Math.abs(y[0] * z[0] + y[1] * z[1] + y[2] * z[2]) > 0.95) z = [1, 0, 0];
  const x = nor(cross(y, z)); z = cross(x, y); return part([w[0], len(sub(b, a)) + (o.thua ?? 0.2), w[1]], a.map((v, i) => (v + b[i]) / 2), color, material, { ...o, m: [0, 1, 2].map(i => [x[i], y[i], z[i]]) }); };
const bag = khop => { const g = { $className: 'Model', Khop: mark(khop) }; let i = 0; return [g, (n, p) => { g[n + ++i] = p; }]; };
const names = (key) => fs.readFileSync(path.join(root, 'src/shared/ArtNames.luau'), 'utf8').match(new RegExp(key + ' = \\{([^}]*)\\}'))[1].match(/\w+/g);
const build = (name, tree, want) => {
  const out = path.join(root, 'art', name + '.rbxm'), have = Object.keys(tree).filter(n => n[0] !== '$');
  const lech = want.filter(n => !have.includes(n)).concat(have.filter(n => !want.includes(n))); if (lech.length) throw new Error(name + ': tên lệch với ArtNames: ' + lech.join(', '));
  if (fs.existsSync(out)) return console.log('BỎ QUA (đã có):', name);
  const pj = path.join(tmp, name + '.project.json'); fs.writeFileSync(pj, JSON.stringify({ name, tree }));
  execFileSync('D:/tools/rojo/rojo.exe', ['build', pj, '-o', out], { stdio: 'inherit' });
};
const boPhan = id => fs.readFileSync(path.join(root, 'src/shared/ArtNames.luau'), 'utf8').split(`\t${id} = {`)[1].match(/BO_PHAN = \{([^}]*)\}/)[1].match(/\w+/g);
const SAT = [92, 96, 104], SAT_TOI = [56, 58, 64], THEP = [168, 174, 182], DONG = [150, 116, 62], GO = [72, 52, 38], VAI = [96, 40, 40], nl = { shadow: false };

// ===== 4 vũ khí =====
{ const nc = { shadow: false }, lp = (s, p, c, m, o = {}) => part(s, p, c, m, { ...nc, ...o }), mui = (s, p, c, r) => part(s, p, c, 'Metal', { ...nc, wedge: true, rot: r });
  const cam = () => ({ $className: 'Model', Cam: mark([0, 0, 0], 0.3) });
  build('VuKhi10', { $className: 'Folder',
    // dao găm: lưỡi ngắn, cong nhẹ
    DaoGam: { ...cam(), Chuoi: lp([0.24, 0.8, 0.28], [0, 0, 0], GO, 'Fabric'), NumChuoi: lp([0.34, 0.24, 0.34], [0, -0.5, 0], DONG, 'CorrodedMetal'), Chan: lp([0.3, 0.2, 0.9], [0, 0.5, 0], DONG, 'CorrodedMetal'), Luoi: lp([0.1, 1.1, 0.42], [0, 1.1, 0], THEP, 'Metal'), Song: lp([0.14, 1, 0.12], [0, 1.05, 0.1], SAT_TOI, 'Metal'), Mui: mui([0.1, 0.6, 0.42], [0, 1.95, 0], THEP, [0, 180, 0]) },
    // kiếm bản: tấm thép to gần bằng người
    KiemBan: { ...cam(), Chuoi: lp([0.34, 1.7, 0.34], [0, -0.2, 0], GO, 'Fabric'), NumChuoi: lp([0.6, 0.4, 0.6], [0, -1.2, 0], SAT_TOI, 'Metal'), Chan: lp([0.5, 0.4, 2.1], [0, 0.85, 0], SAT_TOI, 'Metal'), Luoi: lp([0.2, 4.2, 1.35], [0, 3.1, 0], SAT, 'Metal'), Ranh: lp([0.26, 3.4, 0.3], [0, 2.8, 0], SAT_TOI, 'Metal'), Me: lp([0.24, 0.3, 0.2], [0, 3.6, -0.66], SAT_TOI, 'Slate', { rot: [45, 0, 0] }), Mui1: mui([0.2, 0.9, 0.675], [0, 5.6, -0.3375], SAT, [0, 0, 0]), Mui2: mui([0.2, 0.9, 0.675], [0, 5.6, 0.3375], SAT, [0, 180, 0]) },
    // búa tạ: khối đá bọc sắt
    BuaTa: { ...cam(), Can: lp([0.38, 5, 0.38], [0, 1.2, 0], GO, 'Wood'), QuanTay: lp([0.5, 1.2, 0.5], [0, 0, 0], VAI, 'Fabric'), Chuoi: lp([0.6, 0.4, 0.6], [0, -1.4, 0], SAT_TOI, 'Metal'), Dau: lp([1.3, 1.5, 2.3], [0, 3.9, 0], [98, 94, 90], 'Slate'), Dai: lp([1.42, 1.62, 0.5], [0, 3.9, 0], SAT_TOI, 'Metal'), Mat1: lp([1.44, 1.6, 0.3], [0, 3.9, -1.15], SAT, 'Metal'), Mat2: lp([1.44, 1.6, 0.3], [0, 3.9, 1.15], SAT, 'Metal'), Dinh: lp([0.5, 0.6, 0.5], [0, 4.9, 0], SAT_TOI, 'Metal', { rot: [0, 45, 0] }) },
    // lưỡi hái: cán dài, lưỡi cong về trước
    LuoiHai: { ...cam(), Can: lp([0.26, 6, 0.26], [0, 1.2, 0], GO, 'Wood'), QuanTay: lp([0.36, 1.2, 0.36], [0, 0, 0], VAI, 'Fabric'), Chuoi: lp([0.36, 0.4, 0.36], [0, -1.8, 0], SAT_TOI, 'Metal'), CoLuoi: lp([0.44, 0.7, 0.6], [0, 4.1, 0], SAT_TOI, 'Metal'),
      Luoi1: seg([0, 4.2, -0.1], [0, 4.45, -1.3], [0.14, 0.75], THEP, 'Metal', { ...nc, ra: [0, 1, 0] }), Luoi2: seg([0, 4.4, -1.2], [0, 4.05, -2.3], [0.12, 0.6], THEP, 'Metal', { ...nc, ra: [0, 1, 0] }), Luoi3: seg([0, 4.05, -2.2], [0, 3.2, -3], [0.1, 0.38], THEP, 'Metal', { ...nc, ra: [0, 1, 0] }), Gai: lp([0.2, 0.3, 0.8], [0, 4.2, 0.55], SAT_TOI, 'Metal') },
  }, names('VU_KHI_10')); }

// ===== Quỷ Đá Gọi Bão: tượng đá gù có cánh, khe nứt rực ánh sét =====
{ const DA = [104, 106, 112], DA2 = [84, 86, 94], TOI = [58, 60, 68], REU = [82, 92, 74], SET = [255, 226, 110];
  const [than, T] = bag([0, 4.6, 0]);
  T('Hong', part([3.2, 1.8, 2.6], [0, 4.7, 0.1], DA2, 'Slate')); T('Bung', part([3, 2, 2.4], [0, 6, 0], DA, 'Slate', { rot: [-6, 0, 0] })); T('Nguc', part([5, 2.8, 3.2], [0, 8, -0.1], DA, 'Slate', { rot: [-8, 0, 0] })); T('Gu', part([3.8, 2, 2.6], [0, 9.2, 0.9], DA2, 'Slate', { rot: [20, 0, 0] }));
  for (const k of [-1, 1]) { T('Vai', part([2, 1.8, 2.4], [k * 2.7, 8.9, 0], DA2, 'Slate', { rot: [0, 0, k * -18] })); T('GaiVai', seg([k * 3, 9.6, 0], [k * 3.7, 11.2, 0.4], [0.5, 0.5], TOI, 'Slate')); T('CoNguc', part([2, 1.5, 0.5], [k * 1.1, 8.3, -1.8], DA2, 'Slate', { rot: [-8, k * -10, 0] })); }
  T('KheNut', part([0.24, 2.6, 0.3], [0.3, 7.4, -1.85], SET, 'Neon', { ...nl, rot: [0, 0, 18], kids: { Den: { $className: 'PointLight', $properties: { Color: rgb(SET), Range: 16, Brightness: 1.2 } } } })); T('KheNut', part([0.2, 1.5, 0.3], [-0.4, 6.3, -1.4], SET, 'Neon', { ...nl, rot: [0, 0, -30] }));
  for (const [y, z] of [[10.3, 1.4], [9, 2.3], [7.4, 1.9]]) T('GaiLung', part([0.4, 1.3, 0.7], [0, y, z], TOI, 'Slate', { rot: [40, 0, 0] })); T('Reu', part([2.4, 0.2, 1.6], [-1.2, 10.15, 0.8], REU, 'Grass', { rot: [20, 0, 6], ...nl }));
  T('Duoi', seg([0, 4.6, 1.2], [0.3, 2.6, 3.2], [0.9, 0.9], DA2, 'Slate')); T('Duoi', seg([0.3, 2.7, 3.1], [1.2, 2.2, 5], [0.55, 0.55], TOI, 'Slate'));

  const [dau, H] = bag([0, 9.4, -0.8]);
  H('Co', part([1.6, 1.4, 1.6], [0, 9.6, -1.1], DA2, 'Slate', { rot: [-20, 0, 0] })); H('So', part([2.1, 1.8, 2.1], [0, 10.6, -1.7], DA, 'Slate')); H('Mom', part([1.4, 0.8, 1.2], [0, 10.2, -3], DA2, 'Slate')); H('Ham', part([1.3, 0.4, 1.3], [0, 9.6, -2.8], TOI, 'Slate', { rot: [12, 0, 0] }));
  for (const k of [-1, 1]) { H('Mat', part([0.55, 0.26, 0.2], [k * 0.55, 10.9, -2.76], SET, 'Neon', { ...nl, rot: [0, 0, k * 20] })); H('May', part([1, 0.4, 0.6], [k * 0.55, 11.25, -2.6], TOI, 'Slate', { rot: [0, 0, k * 18] })); H('Sung', seg([k * 0.8, 11.2, -1.5], [k * 1.9, 12.4, -1], [0.6, 0.6], TOI, 'Slate')); H('Sung', seg([k * 1.85, 12.3, -1], [k * 1.7, 13.8, -1.6], [0.35, 0.35], TOI, 'Slate')); H('Nanh', part([0.18, 0.6, 0.18], [k * 0.5, 9.95, -3.45], [206, 200, 186], 'Slate')); H('Tai', part([0.2, 0.9, 0.5], [k * 1.15, 10.9, -1.4], DA2, 'Slate', { rot: [0, 0, k * -40] })); }

  const arm = k => { const [t, A] = bag([k * 3, 8.8, 0]); A('BapTay', seg([k * 3, 8.8, 0], [k * 3.5, 6.4, 0.2], [1.4, 1.5], DA, 'Slate')); A('Khuyu', part([1.3, 1.1, 1.3], [k * 3.5, 6.3, 0.2], DA2, 'Slate', { rot: [30, 20, 0] })); A('Cang', seg([k * 3.5, 6.2, 0.2], [k * 3.5, 3.6, -0.2], [1.5, 1.6], DA2, 'Slate')); A('BanTay', part([1.6, 1.1, 1.6], [k * 3.5, 3.1, -0.2], DA, 'Slate'));
    for (const [dx, dz] of [[-0.55, -0.6], [0, -0.75], [0.55, -0.6], [k * -0.7, 0.3]]) A('Vuot', seg([k * 3.5 + dx, 2.8, -0.2 + dz], [k * 3.5 + dx * 1.2, 1.5, -0.3 + dz * 1.5], [0.32, 0.32], TOI, 'Slate')); A('NutTay', part([0.2, 1.3, 0.2], [k * 3.5, 4.9, -0.85], SET, 'Neon', { ...nl, rot: [0, 0, k * 14] })); return t; };
  const leg = k => { const [c, L] = bag([k * 1.2, 4.6, 0]); L('Dui', seg([k * 1.2, 4.6, 0], [k * 1.6, 2.7, -0.8], [1.6, 1.8], DA, 'Slate')); L('Cang', seg([k * 1.6, 2.7, -0.7], [k * 1.6, 0.9, 0.5], [1.1, 1.2], DA2, 'Slate')); L('Ban', part([1.6, 0.7, 2.2], [k * 1.6, 0.4, -0.2], DA2, 'Slate'));
    for (const dx of [-0.5, 0, 0.5]) L('VuotChan', part([0.32, 0.35, 0.9], [k * 1.6 + dx, 0.2, -1.6], TOI, 'Slate')); return c; };
  // cánh dơi: xương tỏa ra sau lưng, màng đá mỏng giữa các xương
  const wing = k => { const [w, W] = bag([k * 1.2, 9.4, 1.4]), p = (x, y, z) => [k * x, y, z], goc = p(1.2, 9.4, 1.4), kh = p(3.6, 13.2, 3), dau = [p(7.6, 12.6, 4.6), p(7.4, 9.4, 5), p(5.6, 6.6, 4.4), p(3, 5.6, 3)];
    W('Xuong', seg(goc, kh, [0.7, 0.7], DA2, 'Slate')); W('Moc', seg(kh, p(3.5, 14.5, 2.4), [0.3, 0.3], TOI, 'Slate'));
    dau.forEach((d, i) => { W('Xuong', seg(kh, d, [0.36, 0.36], DA2, 'Slate')); const nx = dau[i + 1]; if (nx) { const giua = d.map((v, j) => (v + nx[j]) / 2), e = kh.map((v, j) => v + (giua[j] - v) * 0.96), rong = len(sub(d, nx)) * 0.62; W('Mang', seg(kh.map((v, j) => v + (giua[j] - v) * 0.12), e, [rong, 0.14], TOI, 'Slate', { ra: nor(cross(sub(d, kh), sub(nx, kh))) })); } }); return w; };
  build('QuyDaBao', { $className: 'Model', Than: than, Dau: dau, TayTrai: arm(-1), TayPhai: arm(1), ChanTrai: leg(-1), ChanPhai: leg(1), CanhTrai: wing(-1), CanhPhai: wing(1) }, boPhan('QuyDaBao')); }

// ===== Vua Trong Sương: giáp bạc xỉn, vương miện gãy, áo choàng rách tan thành sương, kiếm lớn =====
{ const GIAP = [128, 136, 148], GIAP2 = [92, 100, 114], TOI = [48, 54, 66], VANG = [176, 154, 98], AO = [70, 84, 104], SUONG = [186, 216, 236], KM = 'Metal';
  const [than, T] = bag([0, 4.8, 0]);
  T('Hong', part([3, 1.3, 2.1], [0, 5, 0], TOI, KM)); T('ThatLung', part([3.2, 0.5, 2.3], [0, 5.7, 0], VANG, KM)); T('Bung', part([2.6, 1.3, 1.8], [0, 6.5, 0], TOI, KM)); T('Nguc', part([3.9, 2.5, 2.5], [0, 8.2, 0], GIAP2, KM)); T('CoGiap', part([2.6, 0.7, 2.2], [0, 9.6, 0], GIAP, KM));
  for (const k of [-1, 1]) { T('TamNguc', part([1.9, 2.1, 0.5], [k * 0.9, 8.3, -1.3], GIAP, KM, { rot: [0, k * -16, 0] })); T('VaiGiap', part([2, 1, 2.4], [k * 2.5, 9.5, 0], GIAP, KM, { rot: [0, 0, k * -20] })); T('VaiVien', part([2.1, 0.22, 2.5], [k * 2.55, 9.05, 0], VANG, KM, { rot: [0, 0, k * -20] })); T('Ta', part([1.3, 2.2, 0.3], [k * 0.85, 4.1, -1.05], GIAP2, KM, { rot: [6, k * -8, 0] })); }
  T('NgucSang', part([0.5, 0.5, 0.3], [0, 8.8, -1.7], SUONG, 'Neon', { ...nl, rot: [0, 0, 45], kids: { Den: { $className: 'PointLight', $properties: { Color: rgb(SUONG), Range: 18, Brightness: 1.1 } } } })); T('VatTruoc', part([1.1, 3.2, 0.14], [0, 3.8, -1.2], AO, 'Fabric'));

  const [dau, H] = bag([0, 9.9, 0]);
  H('Mu', part([1.6, 1.9, 1.8], [0, 10.9, 0], GIAP2, KM)); H('MatNa', part([1.3, 1.5, 0.4], [0, 10.7, -0.95], GIAP, KM)); H('SongMui', part([0.2, 1.4, 0.3], [0, 10.7, -1.2], VANG, KM)); H('KheMat', part([1.1, 0.16, 0.2], [0, 11.05, -1.14], SUONG, 'Neon', nl)); H('VanhMien', part([1.9, 0.5, 2.1], [0, 11.8, 0], VANG, KM));
  [[-0.8, -0.9, 1.5], [0, -1, 2.2], [0.8, -0.9, 0.6], [-0.9, 0.2, 1.3], [0.9, 0.2, 1.4], [-0.5, 0.95, 1.1], [0.5, 0.95, 1.2]].forEach(([x, z, h]) => H('GaiMien', part([0.32, h, 0.32], [x, 12 + h / 2, z], VANG, KM, { rot: [z * -8, 45, x * -8] })));

  const [ao, A] = bag([0, 9.5, 1.1]); [-1.5, -0.5, 0.5, 1.5].forEach((x, i) => { const h = [6.6, 7.6, 7.2, 6]; A('Vat', seg([x, 9.5, 1.2], [x * 1.5, 9.5 - h[i], 2.6], [1.1, 0.14], AO, 'Fabric')); A('VatTan', seg([x * 1.5, 9.6 - h[i], 2.55], [x * 1.65, 8.2 - h[i], 3], [0.9, 0.12], SUONG, 'ForceField', nl)); });
  A('SuongAo', part([3.4, 0.4, 1], [0, 2, 2.9], SUONG, 'SmoothPlastic', { tr: 1, shadow: false, kids: { Khoi: { $className: 'ParticleEmitter', $properties: { Rate: 7, Texture: 'rbxasset://textures/particles/smoke_main.dds', Color: { ColorSequence: { keypoints: [0, 1].map(time => ({ time, color: rgb(SUONG) })) } }, Size: { NumberSequence: { keypoints: [{ time: 0, value: 1.4, envelope: 0 }, { time: 1, value: 3.6, envelope: 0 }] } }, Transparency: { NumberSequence: { keypoints: [{ time: 0, value: 0.75, envelope: 0 }, { time: 1, value: 1, envelope: 0 }] } }, Lifetime: { NumberRange: [0.9, 1.6] }, Speed: { NumberRange: [0.5, 1.4] }, SpreadAngle: [60, 60] } } } }));

  const arm = k => { const [t, P] = bag([k * 2.5, 9, 0]); P('BapTay', part([1.1, 2, 1.2], [k * 2.7, 8, 0], TOI, KM)); P('Khuyu', part([1.3, 0.8, 1.4], [k * 2.7, 6.9, 0], GIAP, KM)); P('BaoTay', part([1.3, 1.6, 1.4], [k * 2.7, 5.8, 0], GIAP2, KM)); P('Vien', part([1.45, 0.22, 1.55], [k * 2.7, 6.5, 0], VANG, KM)); P('BanTay', part([1, 0.9, 1.1], [k * 2.7, 4.7, 0], TOI, KM)); return t; };
  const leg = k => { const [c, L] = bag([k * 0.9, 4.8, 0]); L('Dui', part([1.3, 2.2, 1.4], [k * 0.95, 3.8, 0], TOI, KM)); L('Goi', part([1.1, 0.8, 0.6], [k * 0.95, 2.8, -0.7], GIAP, KM, { rot: [20, 0, 0] })); L('Cang', part([1.25, 2, 1.35], [k * 0.95, 1.6, 0], GIAP2, KM)); L('Ban', part([1.3, 0.6, 2.1], [k * 0.95, 0.3, -0.3], GIAP, KM)); return c; };
  const x = 2.7, [kiem, K] = bag([x, 4.7, 0]); // kiếm chúc xuống theo cánh tay
  K('Chuoi', part([0.34, 2.4, 0.34], [x, 5, 0], GO, 'Fabric')); K('Num', part([0.6, 0.6, 0.6], [x, 6.4, 0], VANG, KM, { rot: [0, 45, 0] })); K('Chan', part([0.5, 0.45, 2.6], [x, 3.6, 0], VANG, KM)); K('Luoi', part([0.24, 6.4, 1], [x, 0.3, 0], GIAP, KM)); K('Ranh', part([0.3, 5, 0.22], [x, 0.9, 0], SUONG, 'Neon', nl)); K('Mui', part([0.24, 1.2, 0.5], [x, -3.5, -0.25], GIAP, KM, { wedge: true, rot: [180, 180, 0] })); K('Mui', part([0.24, 1.2, 0.5], [x, -3.5, 0.25], GIAP, KM, { wedge: true, rot: [180, 0, 0] }));
  build('VuaSuong', { $className: 'Model', Than: than, Dau: dau, Ao: ao, TayTrai: arm(-1), TayPhai: arm(1), Kiem: kiem, ChanTrai: leg(-1), ChanPhai: leg(1) }, boPhan('VuaSuong')); }

// ===== hiệu ứng: khối tàng hình chứa hạt (SoHat = số hạt phun một lần), hoặc một khối bay theo -Z =====
{ const ns = (...k) => ({ NumberSequence: { keypoints: k.map(([time, value]) => ({ time, value, envelope: 0 })) } }), cs = c => ({ ColorSequence: { keypoints: [0, 1].map(time => ({ time, color: rgb(c) })) } });
  const em = (n, c, o = {}) => ({ $className: 'ParticleEmitter', $attributes: { SoHat: n }, $properties: { Enabled: false, Rate: o.rate ?? 0, Texture: `rbxasset://textures/particles/${o.khoi ? 'smoke' : 'sparkles'}_main.dds`, Color: cs(c), Size: ns([0, o.s ?? 0.6], [1, o.e ?? 0]), Transparency: ns([0, o.khoi ? 0.4 : 0], [1, 1]), Lifetime: { NumberRange: [o.l ?? 0.25, (o.l ?? 0.25) * 1.8] }, Speed: { NumberRange: [(o.v ?? 14) * 0.5, o.v ?? 14] }, SpreadAngle: [180, o.flat ? 8 : 180], Acceleration: [0, o.g ?? -20, 0], LightEmission: o.khoi ? 0 : 0.8, Rotation: { NumberRange: [0, 360] } } });
  const fx = kids => part([1, 1, 1], [0, 0, 0], [255, 0, 255], 'SmoothPlastic', { tr: 1, shadow: false, kids }), kh = (s, c, m, tr, kids) => part(s, [0, 0, 0], c, m, { tr, shadow: false, kids });
  build('HieuUng10', { $className: 'Folder',
    Chat_mau: fx({ Giot: em(34, [214, 40, 44], { s: 0.8, v: 22, g: -50, l: 0.4 }), Suong: em(5, [120, 18, 22], { khoi: 1, s: 1.6, e: 4, v: 7, g: 0, l: 0.4 }) }),
    Chat_bang: fx({ Manh: em(26, [176, 226, 255], { s: 0.8, v: 20, g: -30, l: 0.4 }), Hoi: em(8, [206, 232, 246], { khoi: 1, s: 2, e: 5, v: 7, g: 1, l: 0.6 }) }),
    Chat_doc: fx({ Bot: em(20, [150, 220, 90], { s: 0.6, v: 9, g: 6, l: 0.6 }), Hoi: em(9, [92, 140, 62], { khoi: 1, s: 2, e: 5, v: 6, g: 2, l: 0.8 }) }),
    SetDanh: fx({ Tia: em(30, [255, 232, 130], { s: 1, v: 34, g: -20, l: 0.25 }), Khoi: em(6, [90, 90, 98], { khoi: 1, s: 2, e: 5, v: 9, g: 3, l: 0.5 }) }),
    TiaSet: kh([0.8, 0.8, 7], [255, 230, 120], 'Neon', 0.1, { Tia: em(0, [255, 240, 170], { rate: 40, s: 0.5, v: 8, g: 0, l: 0.12 }) }),
    LuoiSuong: kh([3.2, 0.3, 2.4], [190, 220, 240], 'Neon', 0.35, { Vet: em(0, [190, 216, 232], { khoi: 1, rate: 30, s: 1.4, e: 2.6, v: 2, g: 0, l: 0.3 }) }),
    SongGio: kh([3, 2, 1.4], [206, 216, 224], 'ForceField', 0.2),
    TiengVong: fx({ Suong: em(12, [186, 212, 230], { khoi: 1, s: 2, e: 5, v: 12, g: 1, l: 0.5 }), Lap: em(16, [206, 230, 246], { s: 0.6, v: 18, g: 0, l: 0.3 }) }),
  }, names('HIEU_UNG_10')); }
