// Sinh bản THÔ của sảnh và xe lái buôn: art/Sanh, DoVatMoi (.rbxm). File đã có thì BỎ QUA, không ghi đè.
// Chạy:             node tools/tao-sanh.mjs
// Làm lại 1 file:   node tools/tao-sanh.mjs --lam-lai Sanh     (MẤT mọi sửa tay trong file đó)
// Kiểm:             node tests/sanh.mjs
import fs from 'node:fs'; import path from 'node:path'; import { execFileSync } from 'node:child_process';
const root = path.resolve(import.meta.dirname, '..'), tmp = path.join(root, 'tmp', 'sanh'); fs.mkdirSync(tmp, { recursive: true });
const redo = process.argv.flatMap((a, i, l) => a === '--lam-lai' && l[i + 1] ? l[i + 1].split(',') : []);

// ===== đồ nghề =====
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

const MINE = ['Sanh', 'DoVatMoi'];
for (const n of redo) if (!MINE.includes(n)) throw new Error(`--lam-lai chỉ nhận: ${MINE.join(', ')}`);
function build(name, make) {
  const out = path.join(root, 'art', name + '.rbxm');
  if (fs.existsSync(out) && !redo.includes(name)) return console.log('BỎ QUA (đã có):', name);
  const pj = path.join(tmp, name + '.project.json'); fs.writeFileSync(pj, JSON.stringify({ name, tree: make() }));
  execFileSync('D:\\tools\\rojo\\rojo.exe', ['build', pj, '-o', out], { stdio: 'inherit' }); console.log('TẠO:', name);
}
const KINH = [[170, 44, 48], [56, 104, 190], [62, 150, 92], [224, 168, 62]]; // đỏ, lam, lục, vàng
const LANH = [132, 158, 190], GACH = [98, 70, 62], ROM = [150, 124, 78], CO = [46, 56, 48];
const lamp = (color, range, b) => ({ $className: 'PointLight', $properties: { Color: rgb(...color), Range: range, Brightness: b, Shadows: false } });

// ===== SẢNH: sân trong của tu viện, tâm (0, 0, -900), mặt sân y = 0. -Z là phía cổng sương =====
build('Sanh', () => {
  srand(41);
  const S = frame([0, 0, -900], rot()), moc = group('Folder'), hinh = group('Folder');
  const M = (n, x, z, yaw = 0) => (moc[n] = mark([x, 0, z - 900], [1, 1, 1], null, yaw));
  M('TamSanh', 0, 0); M('DiemVao', 0, 26); M('CongTran', 0, -27); M('LoKinh', -19, -4, -90); M('NguoiRom', 20, 2, 90); M('BiaDa', 13, 17, 40);
  const box = (g, n, f, size, pos, c, m, o) => g.add(n, part(f, size, pos, c, m, o));
  const candle = (g, f, x, y, z, h, den) => { g.add('Nen', cyl(f, 0.42, h, [x, y + h / 2, z], XUONG, 'SmoothPlastic', NHO)); g.add('Lua', ember(f, [0.24, 0.42, 0.24], [x, y + h + 0.26, z], { rot: [0, 45, 0], ...(den ? { den, sang: 1.3 } : {}) })); };

  // ---- nền ----
  const nen = hinh.sub('Nen');
  box(nen, 'NenDa', S, [100, 3, 110], [0, -1.5, 0], DA_TOI, 'Cobblestone');
  for (const s of [-1, 1]) { box(nen, 'BaiCo', S, [22, 0.24, 26], [s * 18, 0.02, 11], CO, 'Grass', { nho: 1, query: true }); box(nen, 'BaiCo', S, [22, 0.24, 18], [s * 18, 0.02, -15], CO, 'Grass', { nho: 1, query: true }); }
  for (let i = 0; i < 9; i++) box(nen, 'LatDa', S, [ri(8, 10.5), 0.3, 5.2], [ri(-0.7, 0.7), 0.02, 33 - i * 5.8], pick([DA, DA_TOI, [84, 86, 94]]), 'Slate', { nho: 1, query: true, rot: [0, ri(-3, 3), 0] });
  for (const s of [-1, 1]) for (let i = 0; i < 2; i++) box(nen, 'LatDa', S, [6.5, 0.28, 5.5], [s * (9 + i * 7.5), 0.03, -3], pick([DA, [84, 86, 94]]), 'Slate', { nho: 1, query: true, rot: [0, ri(-4, 4), 0] });

  // ---- hành lang vòm: chạy dọc z của khung con, phía ngoài là -x ----
  function arcade(name, f, bays) {
    const g = hinh.sub(name), L = bays * 10, z0 = -L / 2;
    for (let i = 0; i <= bays; i++) { const z = z0 + i * 10; box(g, 'DeCot', f, [2.8, 1.2, 2.8], [0, 0.6, z], DA_TOI, 'Slate'); g.add('ThanCot', cyl(f, 1.7, 7.4, [0, 4.9, z], DA, 'Slate')); box(g, 'DauCot', f, [2.6, 0.9, 2.6], [0, 9, z], DA_SANG, 'Slate'); }
    for (let i = 0; i < bays; i++) { const z = z0 + i * 10 + 5; for (const s of [-1, 1]) g.add('Vom', part(f, [1.5, 4.8, 4.4], [0, 11.8, z + s * 2.8], DA, 'Slate', { ...W, rot: s < 0 ? [180, 0, 0] : [180, 180, 0] })); }
    box(g, 'XaDai', f, [2, 2.2, L + 3], [0, 15.3, 0], DA_TOI, 'Slate'); box(g, 'Goto', f, [2.7, 0.6, L + 3.6], [0, 16.6, 0], DA, 'Slate', NHO);
    box(g, 'Mai', f, [12.6, 0.7, L + 3], [-5.2, 18.6, 0], SAT_TOI, 'Slate', { rot: [0, 0, -18], query: false });
    for (let i = 0; i < bays; i += 2) box(g, 'Ken', f, [10, 0.7, 0.8], [-5.4, 15.6, z0 + i * 10 + 5], GO_DAM, 'Wood', NHO);
    return g;
  }
  const trai = arcade('HanhLangTrai', S.to(-34, 0, 3), 7), phai = arcade('HanhLangPhai', S.to(34, 0, 3, 180), 7), sau = arcade('HanhLangSau', S.to(0, 0, 40, 90), 6);

  // ---- tường ngoài + cửa sổ kính màu ----
  const tuong = hinh.sub('Tuong');
  for (const s of [-1, 1]) { box(tuong, 'TuongBen', S, [2.4, 24, 98], [s * 45.2, 12, 3], DA_TOI, 'Cobblestone'); box(tuong, 'GoTuong', S, [3.2, 1, 98], [s * 45.2, 24.4, 3], DA, 'Slate', NHO); }
  box(tuong, 'TuongSau', S, [92, 24, 2.4], [0, 12, 51.2], DA_TOI, 'Cobblestone');
  for (let i = 0; i < 4; i++) { // 4 cửa sổ nhọn sau lò kính, mỗi cửa 1 màu
    const z = -19 + i * 10, f = S.to(-43.9, 0, z);
    box(tuong, 'KinhMau', f, [0.3, 6.4, 3], [0, 7.6, 0], KINH[i], 'Neon', { nho: 1, tr: 0.25, }); box(tuong, 'KinhMau', f, [0.3, 2.1, 2.1], [0, 10.8, 0], KINH[i], 'Neon', { nho: 1, tr: 0.25, rot: [45, 0, 0] });
    box(tuong, 'NanKinh', f, [0.5, 7.8, 0.24], [0.1, 8.2, 0], SAT_TOI, 'Metal', NHO); box(tuong, 'NanKinh', f, [0.5, 0.24, 3.2], [0.1, 6.4, 0], SAT_TOI, 'Metal', NHO); box(tuong, 'BeCua', f, [1.4, 0.5, 4.2], [0.4, 4.1, 0], DA, 'Slate', NHO);
  }

  // ---- cổng sương ----
  const cong = hinh.sub('CongSuong'), C = S.to(0, 0, -44);
  for (const s of [-1, 1]) {
    box(cong, 'TuongCong', C, [30, 24, 4], [s * 30.4, 12, 0], DA_TOI, 'Cobblestone'); box(cong, 'TruCong', C, [5, 25, 7], [s * 13, 12.5, 0], DA, 'Slate'); box(cong, 'DeTru', C, [6.4, 2.4, 8.4], [s * 13, 1.2, 0], DA_TOI, 'Slate');
    cong.add('VomCong', part(C.to(s * 5.3, 19.4, 0, -s * 90), [4.4, 11, 10.6], [0, 0, 0], DA, 'Slate', { ...W, rot: [180, 0, 0] }));
    box(cong, 'MuTru', C, [6, 1, 8], [s * 13, 25.4, 0], DA_SANG, 'Slate', NHO); cong.add('ChopTru', part(C, [4.4, 7, 4.4], [s * 13, 29.4, 0], SAT_TOI, 'Slate', { nho: 1, rot: [0, 0, 0] })); cong.add('NgonTru', part(C, [2.4, 4, 2.4], [s * 13, 34.6, 0], SAT_TOI, 'Slate', NHO));
    for (let i = 0; i < 3; i++) box(cong, 'GoVom', C, [0.7, 6.2, 1.2], [s * (9.4 - i * 3.1), 15.4 + i * 3.25, 2.6], DA_SANG, 'Slate', { nho: 1, rot: [0, 0, s * 44] });
    // chậu lửa hai bên
    const b = S.to(s * 13, 0, -35.5); cong.add('ChanChau', cyl(b, 1, 3.6, [0, 1.8, 0], SAT_TOI, 'Metal')); cong.add('Chau', cyl(b, 3, 1, [0, 4, 0], SAT_TOI, 'CorrodedMetal')); cong.add('LuaChau', ember(b, [0.5, 2.3, 2.3], [0, 4.6, 0], { ...CY, rot: [0, 0, 90], den: 30, sang: 2, lua: 5 }));
  }
  box(cong, 'DinhCong', C, [22, 3.4, 5], [0, 26.4, 0], DA_TOI, 'Slate'); box(cong, 'GoDinh', C, [24, 0.8, 6], [0, 28.4, 0], DA, 'Slate', NHO);
  for (let i = -3; i <= 3; i++) { box(cong, 'SongSatKeo', C, [0.45, 7, 0.45], [i * 2.6, 21.6 + Math.abs(i) * -0.2, -1], SAT_TOI, 'Metal', NHO); cong.add('MuiSong', part(C, [0.45, 1, 0.45], [i * 2.6, 17.6 + Math.abs(i) * -0.2, -1], SAT, 'Metal', { nho: 1, rot: [0, 45, 0] })); }
  box(cong, 'ManSuong', C, [21, 24, 0.6], [0, 12, 0.6], [66, 86, 116], 'Neon', { tr: 0.45, collide: true, query: true, shadow: false, kids: { Den: lamp(LANH, 46, 2.2) } });
  box(cong, 'ManSuong2', C, [21, 24, 0.4], [0, 12, -0.8], [40, 52, 72], 'SmoothPlastic', { nho: 1 });
  for (let i = 0; i < 3; i++) box(cong, 'BacThem', C, [21 - i * 0, 0.5, 2.2], [0, 0.25 + i * 0.0, 3 + i * 2.2], [DA, DA_TOI, DA][i], 'Slate', { nho: 1, query: true });
  // vòng lên đường
  const vong = hinh.sub('VongLenDuong'), V = S.to(0, 0, -27);
  vong.add('MatVong', { ...cyl(V, 18, 0.3, [0, 0.12, 0], [76, 80, 92], 'Slate', { nho: 1, query: true }) });
  for (let i = 0; i < 16; i++) { const a = i * 22.5, f = V.to(0, 0, 0, a); box(vong, 'VienVong', f, [3.1, 0.34, 0.5], [0, 0.16, 8.6], LANH, 'Neon', { nho: 1, tr: 0.15 }); if (i % 4 === 0) box(vong, 'ChuKhac', f, [0.4, 0.33, 4], [0, 0.15, 4.2], LANH, 'Neon', { nho: 1, tr: 0.45 }); }
  vong.add('TamVong', { ...cyl(V, 3.4, 0.36, [0, 0.14, 0], LANH, 'Neon', { nho: 1, tr: 0.4, kids: { Den: lamp(LANH, 22, 1.3) } }) });

  // ---- lò thổi kính, miệng lò nhìn về +x ----
  const lo = hinh.sub('Lo'), K = S.to(-25, 0, -4, -90); // -z của khung = +x của sân
  box(lo, 'BeLo', K, [11, 1.6, 9], [0, 0.8, 0.6], DA_TOI, 'Cobblestone'); lo.add('ThanLo', cyl(K, 8.4, 4.4, [0, 3.8, 0.8], GACH, 'Brick')); lo.add('VaiLo', cyl(K, 7.2, 1.4, [0, 6.7, 0.8], GACH, 'Brick', NHO)); lo.add('VomLo', cyl(K, 5.4, 1.3, [0, 8, 0.8], shade(GACH, 0.85), 'Brick', NHO)); lo.add('OngKhoi', cyl(K, 2.6, 9, [0, 13, 0.8], shade(GACH, 0.75), 'Brick', NHO)); box(lo, 'MuOng', K, [3.6, 0.7, 3.6], [0, 17.6, 0.8], DA_TOI, 'Slate', NHO);
  for (const y of [2.3, 5.6]) lo.add('DaiLo', cyl(K, 8.7, 0.35, [0, y, 0.8], SAT_TOI, 'CorrodedMetal', NHO));
  box(lo, 'MiengLo', K, [3.6, 2.6, 0.8], [0, 3.6, -3.4], SAT_TOI, 'Metal', NHO); box(lo, 'LuaLo', K, [2.8, 1.9, 0.5], [0, 3.6, -3.7], THAN_HONG, 'Neon', { nho: 1, kids: { Den: lamp([255, 150, 80], 30, 2.6) } }); box(lo, 'TranLo', K, [4.4, 0.6, 1.8], [0, 5.2, -3.6], DA, 'Slate', NHO);
  { const b = S.to(-24, 0, 7.5, -90); box(lo, 'MatBan', b, [8, 0.5, 3], [0, 3.1, 0], GO, 'WoodPlanks'); for (const x of [-3.4, 3.4]) box(lo, 'ChanBan', b, [0.6, 2.9, 2.6], [x, 1.45, 0], GO_DAM, 'Wood', NHO);
    KINH.forEach((c, i) => { box(lo, 'TamKinh', b, [1.4, 2, 0.16], [-2.7 + i * 1.8, 4.4, 0.7], c, 'Neon', { nho: 1, tr: 0.2, rot: [-12, 0, 0] }); }); box(lo, 'GiaKinh', b, [7.6, 0.3, 0.3], [0, 3.5, 0.4], GO_DAM, 'Wood', NHO); lo.add('OngThoi', cyl(b, 0.2, 5, [0.4, 3.45, -0.9], SAT, 'Metal', { nho: 1, rot: [0, 12, 0] })); lo.add('BauKinh', part(b, [0.9, 0.9, 0.9], [2.9, 3.7, -1.4], THAN_HONG, 'Neon', { nho: 1, shape: 'Ball', tr: 0.2 })); }
  { const b = S.to(-25, 0, -13.5); for (let i = 0; i < 5; i++) lo.add('CuiLo', cyl(b, 0.9, 4.6, [0, 0.45 + (i > 2 ? 0.8 : 0), (i % 3) - 1 + (i > 2 ? 0.5 : 0)], GO_DAM, 'Wood', { nho: 1, rot: [0, 0, 0] })); }

  // ---- giếng ----
  const gieng = hinh.sub('Gieng'), G = S.to(14, 0, -13);
  for (let i = 0; i < 8; i++) box(gieng, 'ThanhGieng', G.to(0, 0, 0, i * 45), [2.7, 2.4, 1], [0, 1.2, 2.8], pick([DA, DA_TOI]), 'Cobblestone'); gieng.add('NuocGieng', cyl(G, 5, 0.3, [0, 1.1, 0], [30, 40, 54], 'Glass', { nho: 1, shadow: false }));
  for (const s of [-1, 1]) box(gieng, 'CotGieng', G, [0.7, 7, 0.7], [s * 3, 3.5, 0], GO_DAM, 'Wood'); gieng.add('TrucGieng', cyl(G, 0.7, 6, [0, 5.6, 0], GO, 'Wood', { nho: 1, rot: [0, 0, 0] })); for (const s of [-1, 1]) box(gieng, 'MaiGieng', G, [8, 0.4, 3.6], [0, 6.4, s * 1.45], SAT_TOI, 'Slate', { nho: 1, rot: [s * 34, 0, 0] });
  box(gieng, 'DayGau', G, [0.12, 2.4, 0.12], [0.8, 4.2, 0], VAI_XAM, 'Fabric', NHO); gieng.add('Gau', cyl(G, 1.2, 1.2, [0.8, 2.6, 0], GO, 'Wood', NHO));

  // ---- người rơm: chân cọc ở mốc, mặt nhìn về giữa sân ----
  const rom = hinh.sub('Rom'), R = S.to(20, 0, 2, 90);
  box(rom, 'DeCoc', R, [2.6, 0.5, 2.6], [0, 0.25, 0], GO_DAM, 'Wood'); rom.add('Coc', cyl(R, 0.5, 5.4, [0, 2.9, 0], GO, 'Wood', NHO)); box(rom, 'ThanRom', R, [2, 2.4, 1.4], [0, 3.7, 0], ROM, 'Fabric'); box(rom, 'AoVai', R, [2.2, 1.5, 1.6], [0, 3.9, 0], VAI, 'Fabric', NHO); box(rom, 'DayLung', R, [2.3, 0.3, 1.7], [0, 3.1, 0], GO_DAM, 'Fabric', NHO);
  rom.add('TayRom', cyl(R, 0.7, 5, [0, 4.4, 0], ROM, 'Fabric', { nho: 1, rot: [0, 0, 0] })); rom.add('DauRom', part(R, [1.5, 1.5, 1.5], [0, 5.9, 0], ROM, 'Fabric', { nho: 1, shape: 'Ball' })); rom.add('MuSat', cyl(R, 1.9, 0.5, [0, 6.5, 0], SAT, 'CorrodedMetal', NHO)); box(rom, 'KhienGo', R, [1.7, 2, 0.3], [-2.2, 4, -0.6], GO, 'WoodPlanks', NHO);
  for (const s of [-1, 1]) for (let i = 0; i < 2; i++) box(rom, 'TuaRom', R, [0.2, 0.9, 0.7], [s * 2.6, 4.4 - i * 0.3, i * 0.3], ROM, 'Fabric', { nho: 1, rot: [i * 25, 0, s * 20] });
  for (const [x, z, h, den] of [[2.6, 1.6, 1.4, 17], [3.1, 1.2, 0.8], [2.3, 2.1, 0.6], [-2.8, 1.5, 1]]) candle(rom, R, x, 0, z, h, den);
  { const r = S.to(27, 0, -3, 90); box(rom, 'GiaVuKhi', r, [6, 0.4, 0.5], [0, 4.2, 0], GO_DAM, 'Wood', NHO); for (const s of [-1, 1]) box(rom, 'ChanGia', r, [0.5, 4.4, 1.6], [s * 2.8, 2.2, 0], GO_DAM, 'Wood', NHO); [-1.7, -0.4, 0.9, 2].forEach((x, i) => { box(rom, 'CanVuKhi', r, [0.25, 5.6, 0.25], [x, 2.9, -0.4], GO, 'Wood', { nho: 1, rot: [8, 0, 0] }); box(rom, 'LuoiVuKhi', r, [i % 2 ? 0.9 : 0.4, 1.4, 0.16], [x, 6, 0], SAT, 'Metal', { nho: 1, rot: [8, 0, 0] }); }); }

  // ---- bia đá ghi kỷ lục (code vẽ chữ lên mặt trước của MatBia) ----
  const bia = hinh.sub('Bia'), B = S.to(13, 0, 17, 40);
  box(bia, 'BeBia', B, [7.4, 1, 3.6], [0, 0.5, 0], DA_TOI, 'Slate'); box(bia, 'ThanBia', B, [6, 8, 1.2], [0, 5, 0.2], DA, 'Slate'); for (const s of [-1, 1]) { bia.add('DinhBia', part(B, [1.2, 2, 3], [s * 1.5, 10, 0.2], DA, 'Slate', { ...N1, ...W, rot: [0, -s * 90, 0] })); candle(bia, B, s * 3, 1, -1, 0.8 + (s > 0 ? 0.5 : 0), s > 0 ? 13 : 0); }
  bia.MatBia = part(B, [5.2, 6.4, 0.2], [0, 5, -0.46], [44, 46, 54], 'Slate', NHO);

  // ---- cây khô, nến, ghế, cờ ----
  const le = hinh.sub('Le');
  { const T = S.to(-15, 0, 17); le.add('ThanCay', cyl(T, 2, 7, [0, 3.4, 0], [58, 50, 48], 'Wood', { rot: [0, 0, 84] })); for (const [y, a, b, l] of [[6.5, 20, 40, 7], [7, 150, 50, 6], [8, 260, 60, 6.5], [5.6, 310, 30, 5]]) { const f = T.to(0.5, y, 0, a); le.add('Canh', cyl(f, 0.7, l, [Math.cos(b * D) * l / 2, Math.sin(b * D) * l / 2, 0], [58, 50, 48], 'Wood', { nho: 1, rot: [0, 0, b] })); le.add('CanhNho', cyl(f, 0.4, 3.4, [Math.cos(b * D) * l * 0.8 + 0.8, Math.sin(b * D) * l * 0.8 + 1.2, 0.5], [58, 50, 48], 'Wood', { nho: 1, rot: [0, 30, b + 25] })); } for (let i = 0; i < 6; i++) candle(le, T, Math.cos(i * 1.05) * ri(1.9, 2.8), 0, Math.sin(i * 1.05) * ri(1.9, 2.8), ri(0.5, 1.3), i === 0 ? 15 : 0); }
  for (const s of [-1, 1]) for (const z of [22, 10, -12]) { const f = S.to(s * 7, 0, z); box(le, 'TruNen', f, [1.1, 2.2, 1.1], [0, 1.1, 0], DA, 'Slate'); candle(le, f, -0.2, 2.2, 0, 0.9, 14); candle(le, f, 0.28, 2.2, 0.2, 0.55); }
  for (const s of [-1, 1]) for (const z of [-17, 13]) { const f = S.to(s * 42, 0, z, -s * 90); box(le, 'GheDai', f, [8, 0.5, 2], [0, 2, 0], GO, 'WoodPlanks'); for (const x of [-3, 3]) box(le, 'ChanGhe', f, [0.6, 1.8, 1.7], [x, 0.9, 0], GO_DAM, 'Wood', NHO); }
  for (const [x, z, y] of [[-36, 33, 1], [36, 33, 2], [36, -27, 3]]) { const f = S.to(x, 0, z); le.add('DenTreo', cyl(f, 0.12, 7.4, [Math.sign(x) * 3, 15, 0], SAT_TOI, 'Metal', NHO)); le.add('LongDen', ember(f, [1, 1.4, 1], [Math.sign(x) * 3, 10.4, 0], { den: 22, sang: 1.2 })); box(le, 'KhungDen', f, [1.4, 0.3, 1.4], [Math.sign(x) * 3, 11.3, 0], SAT_TOI, 'Metal', NHO); }
  for (const s of [-1, 1]) { box(le, 'CoDai', S, [4, 13, 0.25], [s * 20, 14, -41.6], VAI, 'Fabric', NHO); box(le, 'VienCo', S, [4.4, 0.4, 0.5], [s * 20, 20.6, -41.6], DONG, 'CorrodedMetal', NHO); box(le, 'HuyHieu', S, [1.7, 1.7, 0.3], [s * 20, 15, -41.45], DONG, 'CorrodedMetal', { nho: 1, rot: [0, 0, 45] }); le.add('DuoiCo', part(S, [4 / 1.4142, 4 / 1.4142, 0.24], [s * 20, 7.5, -41.6], VAI, 'Fabric', { nho: 1, rot: [0, 0, 45] })); }
  // đá vụn, rêu ở góc
  for (let i = 0; i < 11; i++) { const s = pick([-1, 1]), a = ri(1, 2.2); box(le, 'DaVun', S, [a, a * 0.6, a * 0.8], [s * ri(37, 42), a * 0.2, ri(-36, 44)], pick([DA, DA_TOI, REU]), 'Slate', { nho: 1, rot: [ri(-8, 8), ri(0, 90), ri(-8, 8)] }); }

  // ---- nhà thờ phía sau cổng: chỉ để nhìn ----
  const nha = hinh.sub('NhaTho'), T = S.to(0, 0, -92), xa = { nho: 1 };
  box(nha, 'MatTien', T, [40, 52, 10], [0, 26, 0], [58, 60, 70], 'Slate', xa); for (const s of [-1, 1]) { nha.add('HoiMat', part(T, [8, 18, 20], [s * 10, 61, 0], [58, 60, 70], 'Slate', { ...xa, ...W, rot: [0, -s * 90, 0] })); box(nha, 'Thap', T, [15, s < 0 ? 74 : 58, 15], [s * 27, s < 0 ? 37 : 29, 0], [52, 54, 64], 'Slate', xa);
    if (s < 0) { nha.add('ChopThap', part(T, [11, 14, 11], [s * 27, 81, 0], SAT_TOI, 'Slate', xa)); nha.add('ChopThap', part(T, [6, 16, 6], [s * 27, 96, 0], SAT_TOI, 'Slate', xa)); } else { box(nha, 'ThapGay', T, [7, 12, 14], [s * 30, 63, 0], [52, 54, 64], 'Slate', { ...xa, rot: [0, 0, 6] }); }
    for (const y of [44, 30]) box(nha, 'CuaThap', T, [2.6, 9, 0.6], [s * 27, y, 7.6], s < 0 && y === 44 ? THAN_HONG : TOI, s < 0 && y === 44 ? 'Neon' : 'Slate', { ...xa, shadow: false, tr: s < 0 && y === 44 ? 0.2 : 0 }); }
  nha.add('HoaHong', { ...part(T, [0.6, 15, 15], [0, 43, 5.2], LANH, 'Neon', { ...xa, ...CY, tr: 0.35, rot: [0, 90, 0] }) }); for (let i = 0; i < 4; i++) box(nha, 'NanHoa', T, [0.7, 15.4, 0.7], [0, 43, 5.8], TOI, 'Slate', { ...xa, rot: [0, 0, i * 45] }); for (let i = 0; i < 4; i++) nha.add('CanhHoa', part(T, [0.5, 3.4, 3.4], [Math.cos((i * 90 + 22) * D) * 4.8, 43 + Math.sin((i * 90 + 22) * D) * 4.8, 5.6], KINH[i], 'Neon', { ...xa, ...CY, tr: 0.2, rot: [0, 90, 0] }));

  // ---- rào vô hình để không nhảy ra ngoài ----
  const rao = hinh.sub('Rao'), wall = (size, pos) => rao.add('RaoVoHinh', part(S, size, pos, TOI, 'SmoothPlastic', { tr: 1, collide: true, query: false, shadow: false }));
  for (const s of [-1, 1]) wall([2, 60, 104], [s * 45.2, 54, 3]); wall([96, 60, 2], [0, 54, 51.2]); wall([96, 60, 2], [0, 54, -44]);
  return { $className: 'Model', Moc: moc, Hinh: hinh };
});

// ===== XE LÁI BUÔN: Goc ở y = 0, quầy hàng quay về -Z =====
build('DoVatMoi', () => {
  const lp = (size, pos, c, m, o = {}) => part(O, size, pos, c, m, { nho: 1, shadow: true, ...o }), solid = { collide: true, query: true }, p = {}; let n = 0; const add = (k, x) => (p[`${k}_${++n}`] = x);
  const model = (id, parts) => ({ $className: 'Model', $attributes: { Rojo_Target_PrimaryPart: 'goc' + id }, Goc: { ...mark([0, 0, 0]), $id: 'goc' + id }, ...parts });
  add('Thung', part(O, [10, 0.7, 5], [0, 2.4, 0.6], GO, 'WoodPlanks')); add('VachSau', part(O, [10, 4.6, 0.4], [0, 5, 3], GO_DAM, 'WoodPlanks')); add('Quay', part(O, [9.4, 1.6, 0.5], [0, 3.2, -1.9], GO_DAM, 'WoodPlanks')); add('MatQuay', part(O, [10.2, 0.35, 1.8], [0, 4.1, -2.1], GO, 'WoodPlanks')); add('KhanQuay', lp([3.4, 1.7, 0.1], [0, 3.35, -2.98], VAI, 'Fabric'));
  for (const s of [-1, 1]) { add('CotLeu', lp([0.45, 6.4, 0.45], [s * 4.7, 5.9, -1.7], GO_DAM, 'Wood')); add('CotLeu', lp([0.45, 7.4, 0.45], [s * 4.7, 6.3, 2.9], GO_DAM, 'Wood')); add('VachBen', part(O, [0.4, 1.8, 4.6], [s * 4.8, 3.6, 0.6], GO_DAM, 'WoodPlanks'));
  }
  for (const x of [-3.3, 3.3]) for (const z of [-2.25, 3.55]) { add('Banh', lp([0.45, 3.8, 3.8], [x, 1.9, z], GO_DAM, 'Wood', { ...CY, rot: [0, 90, 0] })); add('VanhBanh', lp([0.55, 1, 1], [x, 1.9, z], SAT, 'CorrodedMetal', { ...CY, rot: [0, 90, 0] })); for (const a of [0, 60, 120]) add('NanBanh', lp([0.3, 3.5, 0.52], [x, 1.9, z], GO_BAC, 'Wood', { rot: [0, 0, a] })); }

  add('MaiTruoc', part(O, [11.4, 0.3, 4], [0, 9.55, -1.1], VAI, 'Fabric', { rot: [14, 0, 0], query: false, collide: false })); add('MaiSau', part(O, [11.4, 0.3, 3], [0, 9.6, 2.2], shade(VAI, 0.8), 'Fabric', { rot: [-16, 0, 0], query: false, collide: false }));
  for (let i = 0; i < 6; i++) add('DiemMai', lp([1.9, i % 2 ? 1.3 : 0.9, 0.12], [-4.75 + i * 1.9, 8.55 - (i % 2 ? 0.2 : 0), -3.1], i % 2 ? VAI : VAI_XAM, 'Fabric'));
  // hàng bày trên quầy: đá mài, bình, bùa treo
  add('DaMai', lp([0.5, 1.4, 1.4], [-3.4, 5, -2.1], DA, 'Slate', { ...CY, rot: [0, 90, 0] })); add('GiaDaMai', lp([1.8, 0.7, 0.9], [-3.4, 4.5, -2.1], GO_DAM, 'Wood'));
  for (let i = 0; i < 3; i++) { add('Binh', lp([1, 0.75, 0.75], [0.3 + i * 0.95, 4.75, -2.3 + (i % 2) * 0.5], [150, 40, 44], 'Glass', { ...CY, rot: [0, 0, 90] })); add('NutBinh', lp([0.35, 0.32, 0.32], [0.3 + i * 0.95, 5.4, -2.3 + (i % 2) * 0.5], GO_BAC, 'Wood', { ...CY, rot: [0, 0, 90] })); }
  [[214, 176, 96], [126, 190, 140], [126, 156, 214]].forEach((c, i) => { add('DayBua', lp([0.08, 1.5, 0.08], [2 + i * 1.1, 7.9, -1.8], VAI_XAM, 'Fabric')); add('Bua', lp([0.7, 0.9, 0.12], [2 + i * 1.1, 6.8, -1.8], c, 'Neon', { rot: [0, 0, 45], tr: 0.15, shadow: false })); });
  add('Hom', lp([1.6, 1, 1.1], [3.9, 4.8, -2.2], GO_DAM, 'Wood')); add('NepHom', lp([0.25, 1.05, 1.15], [3.9, 4.8, -2.2], DONG, 'CorrodedMetal'));
  // lái buôn đứng sau quầy, trùm mũ
  add('AoBuon', lp([2.2, 3, 1.5], [-0.9, 4.3, 0.4], [44, 46, 58], 'Fabric')); add('VaiBuon', lp([2.8, 0.8, 1.7], [-0.9, 6, 0.4], [54, 56, 70], 'Fabric')); add('DauBuon', lp([1.3, 1.3, 1.3], [-0.9, 6.9, 0.35], [44, 46, 58], 'Fabric')); add('ChopMu', part(O, [1.3, 0.7, 1.4], [-0.9, 7.9, 0.4], [44, 46, 58], 'Fabric', { nho: 1, ...W })); add('MatToi', lp([0.95, 0.85, 0.1], [-0.9, 6.8, -0.33], TOI, 'Fabric')); for (const s of [-1, 1]) { add('MatSang', lp([0.16, 0.12, 0.08], [-0.9 + s * 0.22, 6.9, -0.4], [255, 214, 130], 'Neon', { shadow: false })); add('TayBuon', lp([0.6, 0.6, 1.9], [-0.9 + s * 1.3, 4.9, -0.7], [54, 56, 70], 'Fabric', { rot: [-16, 0, 0] })); }
  // đèn lồng, tay kéo, đồ chất sau xe
  add('MocDen', lp([1.2, 0.2, 0.2], [-5.2, 8.6, -1.9], SAT_TOI, 'Metal')); add('DenLong', ember(O, [0.8, 1.1, 0.8], [-5.6, 7.7, -1.9], { den: 32, sang: 2.2 })); add('NapDen', lp([1.1, 0.25, 1.1], [-5.6, 8.35, -1.9], SAT_TOI, 'Metal'));
  for (const z of [-0.8, 2]) add('CangXe', lp([5, 0.35, 0.35], [7, 1.7, z], GO_DAM, 'Wood', { rot: [0, 0, -14] })); add('BaoTai', lp([2, 1.8, 2], [6.6, 0.9, 3.4], [96, 74, 52], 'Fabric', { rot: [0, 20, 0] })); add('ThungGo', lp([2.4, 2, 2], [-6.4, 1.2, 1.6], GO, 'Wood', { ...CY, rot: [0, 0, 90] }));
  return { $className: 'Folder', XeHang: model('Xe', p) };
});
