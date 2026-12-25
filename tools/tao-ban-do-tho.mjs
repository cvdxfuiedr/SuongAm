// Sinh bản THÔ của map và đồ bước 2: art/BanDo, Quai, VuKhiMoi, DoVat (.rbxm). File đã có thì BỎ QUA, không ghi đè.
// Chạy:             node tools/tao-ban-do-tho.mjs
// Làm lại 1 file:   node tools/tao-ban-do-tho.mjs --lam-lai BanDo     (MẤT mọi sửa tay trong file đó)
// Kiểm map:         node tests/ban-do.mjs        Xem ảnh: đầu file tools/xem-anh-map.py
import fs from 'node:fs'; import path from 'node:path'; import { execFileSync } from 'node:child_process';
const root = path.resolve(import.meta.dirname, '..'), tmp = path.join(root, 'tmp', 'map'); fs.mkdirSync(tmp, { recursive: true });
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
const W = { cls: 'WedgePart' }, CW = { cls: 'CornerWedgePart' }, CY = { shape: 'Cylinder' }, NHO = { nho: 1 };
const cyl = (f, d, h, pos, c, m, o = {}) => part(f, [h, d, d], pos, c, m, { ...CY, ...o, rot: o.rot || [0, 0, 90] });
const GO_DAM = [52, 42, 38], GO = [74, 61, 52], GO_BAC = [92, 84, 76], DA = [96, 98, 106], DA_TOI = [68, 70, 79], DA_SANG = [120, 122, 128], REU = [62, 72, 60], SAT = [92, 97, 108], SAT_TOI = [50, 53, 62], DONG = [138, 112, 66], VAI = [70, 28, 34], VAI_XAM = [78, 76, 78], THAN_HONG = [255, 128, 52], TOI = [18, 18, 23], XUONG = [150, 142, 124];
const light = (range, b = 1.6) => ({ $className: 'PointLight', $properties: { Color: rgb(255, 150, 80), Range: range, Brightness: b, Shadows: false } });
const fire = (size, heat = 7) => ({ $className: 'Fire', $properties: { Size: size, Heat: heat, Color: rgb(255, 140, 60), SecondaryColor: rgb(120, 40, 30) } });
const ember = (f, size, pos, o = {}) => part(f, size, pos, THAN_HONG, 'Neon', { nho: 1, ...o, kids: { ...(o.den ? { Den: light(o.den, o.sang) } : {}), ...(o.lua ? { Lua: fire(o.lua) } : {}) } });
let seed = 1; const srand = s => (seed = s), rnd = () => (seed = seed * 16807 % 2147483647) / 2147483647, ri = (a, b) => a + rnd() * (b - a), pick = l => l[Math.floor(rnd() * l.length)];
const shade = (c, k) => c.map(v => Math.max(0, Math.min(255, Math.round(v * k))));

const MINE = ['BanDo', 'Quai', 'VuKhiMoi', 'DoVat'];
for (const n of redo) if (!MINE.includes(n)) throw new Error(`--lam-lai chỉ nhận: ${MINE.join(', ')}`);
function build(name, make) {
  const out = path.join(root, 'art', name + '.rbxm');
  if (fs.existsSync(out) && !redo.includes(name)) return console.log('BỎ QUA (đã có):', name);
  const pj = path.join(tmp, name + '.project.json'); fs.writeFileSync(pj, JSON.stringify({ name, tree: make() }));
  execFileSync('D:\\tools\\rojo\\rojo.exe', ['build', pj, '-o', out], { stdio: 'inherit' }); console.log('TẠO:', name);
}

// ===== MAP: toạ độ dưới đây tính từ tâm map, lúc xuất mới cộng (0, 0, 700) =====
build('BanDo', () => {
  const MAP = frame([0, 0, 700], rot()), at = (x, z, yaw = 0, y = 0) => MAP.to(x, y, z, yaw);
  const H = 274, CUT = 405, CUT_DB = 375, CUT_TB = 398; // vùng chơi hình bát giác: |x|, |z| <= H và |x| + |z| <= CUT (cạnh đông bắc CUT_DB, tây bắc CUT_TB)
  // ---- mốc ----
  const SAN = [[-80, -131], [172, 40], [-25, 160]];
  const XP = [[-256, 28, -90], [75, -254, 180], [257, -84, 90], [68, 256, 0]]; // hướng nhìn: vào giữa map
  const TRU = [[-136, 181], [-27, -229], [162, -61], [-149, -37], [125, 149]];
  const NN = [[-235, -105, -90], [142, 222, 0]];
  // x, z, góc mở trại (độ, hướng trống), Bac, Linh, Cho, Xa, TinhNhue
  const TRAI = [[-215, -48, 20, 1, 3, 2, 0], [110, -202, 60, 1, 4, 0, 1], [190, 168, 200, 1, 2, 3, 0], [-177, 122, -30, 1, 3, 1, 1], [180, -121, 150, 2, 3, 1, 2], [90, -84, 200, 2, 4, 1, 1, true], [-122, 34, 10, 2, 3, 2, 1, true], [0, 0, 0, 3, 5, 2, 3, true]];
  const GO_CAO = [[-207, 163, 12, 16, 16, 7, 12], [60, -149, -8, 20, 16, 9, 15], [92, 131, 5, 16, 14, 6, 10.5]]; // x, z, quay, mặt trên, cao, dốc
  const DUONG = [
    [[-256, 28], [-205, 8], [-150, -4], [-80, 0], [-36, 0]], [[75, -254], [38, -214], [20, -150], [20, -85], [42, -40], [36, 0]],
    [[257, -84], [206, -86], [150, -88], [124, -60], [86, -53], [58, -24], [36, 0]], [[68, 256], [64, 188], [66, 108], [62, 66], [42, 50], [0, 44]],
    [[-150, -4], [-160, 60], [-145, 105], [-150, 165], [-120, 238], [-60, 250], [68, 256]], [[38, -214], [94, -172], [145, -164], [210, -136], [206, -86]],
    [[64, 188], [115, 178], [160, 140], [205, 124], [250, 117], [265, 98], [265, -30], [257, -84]], [[-150, -4], [-182, -80], [-178, -150], [-167, -232], [-90, -252], [75, -254]] ];
  const RUONG = [...TRAI.slice(0, 7).map(([x, z, r, bac]) => [Math.round(x + Math.sin((r - 16) * D) * 17.5), Math.round(z + Math.cos((r - 16) * D) * 17.5), bac]), [-18, 18, 3], // 1-8 nằm cạnh trại cùng số
    [60, -149, 2, 9], [-187, 184, 1], [146, -199, 2], [230, 126, 3], [-195, -165, 2], [0, -47, 3]];
  // loại, x, z, quay (0 = cửa nhìn về -z), rộng, sâu, cao, có đèn
  const NHA = [['hollow', 146, -196, 175, 20, 18, 10], ['house', 175, -183, 160, 16, 14, 9], ['ruin', 194, -160, 150, 14, 12], ['house', 227, -129, 96, 16, 14, 10, true], ['house', 236, -104, 84, 15, 14, 9], ['house', 132, -130, 8, 17, 15, 11, true], ['ruin', 107, -133, 20, 14, 12], ['house', 214, -62, -4, 18, 13, 9], ['ruin', 112, -241, 190, 14, 12]];
  const AO = [[100, 206, 22], [152, 184, 15], [110, 240, 20], [184, 197, 16], [136, 197, 12], [80, 165, 14], [92, 262, 11], [267, 20, 12], [178, 118, 12], [212, 140, 11]]; // vũng nước: x, z, đường kính
  const moc = group('Folder'), hinh = group('Folder'), M = (n, x, z, y = 0, a, yaw = 0) => (moc[n] = mark([x, y, z + 700], [1, 1, 1], a, yaw));
  M('TamBanDo', 0, 0); SAN.forEach(([x, z], i) => M(`SanBoss${i + 1}`, x, z, 0.2)); XP.forEach(([x, z, r], i) => M(`XuatPhat${i + 1}`, x, z, 0, null, r));
  TRU.forEach(([x, z], i) => M(`TruChuong${i + 1}`, x, z)); NN.forEach(([x, z, r], i) => M(`NhaNguyen${i + 1}`, x, z, 0, null, r));
  TRAI.forEach(([x, z, , Bac, Linh, Cho, Xa, tn], i) => M(`Trai${i + 1}`, x, z, 0, { Bac, Linh, Cho, Xa, TinhNhue: !!tn }));
  RUONG.forEach(([x, z, Bac, y], i) => M(`Ruong${i + 1}`, x, z, y || 0, { Bac }, Math.atan2(x, z) / D)); // mặt rương nhìn vào giữa map

  // ---- chỗ đã có đồ, để rải cây đá không đè lên ----
  const busy = [];
  const segD = (x, z, a, b) => { const dx = b[0] - a[0], dz = b[1] - a[1], t = Math.max(0, Math.min(1, ((x - a[0]) * dx + (z - a[1]) * dz) / (dx * dx + dz * dz))); return Math.hypot(x - a[0] - t * dx, z - a[1] - t * dz); };
  const roadD = (x, z) => Math.min(...DUONG.flatMap(l => l.slice(1).map((b, i) => segD(x, z, l[i], b))));
  const inside = (x, z, m) => Math.abs(x) <= H - m && Math.abs(z) <= H - m && Math.abs(x) + Math.abs(z) <= (z > 0 ? CUT : x > 0 ? CUT_DB : CUT_TB) - m * 1.42;
  const free = (x, z, r, road = 7) => inside(x, z, r + 6) && SAN.every(p => Math.abs(x - p[0]) > 86 + r || Math.abs(z - p[1] + 10) > 81 + r) && roadD(x, z) > road + r
    && TRAI.every(t => Math.hypot(x - t[0], z - t[1]) > 25 + r) && TRU.every(t => Math.hypot(x - t[0], z - t[1]) > 11 + r) && NN.every(t => Math.hypot(x - t[0], z - t[1]) > 20 + r) && XP.every(t => Math.hypot(x - t[0], z - t[1]) > 14 + r)
    && GO_CAO.every(g => Math.hypot(x - g[0], z - g[1]) > 26 + r) && RUONG.every(t => Math.hypot(x - t[0], z - t[1]) > 5 + r) && Math.hypot(x, z) > 62 + r && busy.every(b => Math.hypot(x - b[0], z - b[1]) > b[2] + r);
  const take = (x, z, r) => busy.push([x, z, r]);
  const scatter = (n, box, r, fn, road) => { let k = 0; for (let i = 0; i < n * 60 && k < n; i++) { const x = ri(box[0], box[1]), z = ri(box[2], box[3]); if (free(x, z, r, road)) { take(x, z, r); fn(x, z, k++); } } };

  // ---- nền: đất thật là 1 tấm mặt trên y = 0. Mọi mảng màu, đường mòn chỉ là lớp mỏng không va chạm ----
  const nen = hinh.DatNen = group('Folder'), dat = [58, 61, 52];
  nen.MatDat = part(MAP, [720, 8, 720], [0, -4, 0], dat, 'Ground');
  const disc = (x, z, d, top, c, m, n = 'MangDat') => nen.add(n, cyl(MAP, d, 0.4, [x, top - 0.2, z], c, m, NHO));
  for (const [x, z, d, k] of [[-215, 150, 190, 0], [-140, 205, 150, 1], [-200, 65, 110, 1]]) disc(x, z, d, 0.05 + k * 0.05, [78, 70, 48], 'Ground'); // lúa
  for (const [x, z, d, k] of [[-225, -90, 200, 0], [-150, -40, 120, 1], [-165, -190, 150, 1], [-20, -250, 110, 0]]) disc(x, z, d, 0.05 + k * 0.05, [44, 44, 42], 'Ground'); // rừng
  for (const [x, z, d, k] of [[180, -140, 210, 0], [90, -190, 170, 1]]) disc(x, z, d, 0.05 + k * 0.05, [70, 68, 66], 'Ground'); // làng
  for (const [x, z, d, k] of [[190, 185, 200, 0], [100, 190, 140, 1]]) disc(x, z, d, 0.05 + k * 0.05, [42, 50, 42], 'Mud'); // đầm
  const doan = []; DUONG.forEach(l => l.slice(1).forEach((b, k) => { const a = l[k], len = Math.hypot(b[0] - a[0], b[1] - a[1]), chung = doan.filter(d => [d.a, d.b].some(p => segD(...p, a, b) < 12) || [a, b].some(p => segD(...p, d.a, d.b) < 12)), lv = [0, 1, 2, 3, 4].find(v => !chung.some(d => d.lv === v)); doan.push({ a, b, lv });
    nen.add('DuongMon', part(at((a[0] + b[0]) / 2, (a[1] + b[1]) / 2, Math.atan2(b[0] - a[0], b[1] - a[1]) / D), [9, 0.4, len + 7], [0, -0.05 + 0.05 * lv, 0], [87, 78, 67], 'Ground', NHO)); }));
  const san = hinh.NenSanBoss = group('Folder'); SAN.forEach(([x, z], i) => (san[`Nen${i + 1}`] = part(MAP, [160, 2, 150], [x, -0.85, z - 10], [66, 67, 68], 'Cobblestone')));

  // ---- rìa: vách đá, phía đông bắc là tường thành đổ ----
  const ria = hinh.RiaMap = group('Folder'), chan = ria.TuongVoHinh = group('Folder'), vach = ria.VachDa = group('Folder'), thanh = ria.TuongThanh = group('Folder'); srand(11);
  const K = CUT - H, K2 = CUT_DB - H, K3 = CUT_TB - H, V = [[-K3, -H], [K2, -H], [H, -K2], [H, K], [K, H], [-K, H], [-H, K], [-H, -K3]];
  V.forEach((a, i) => { const b = V[(i + 1) % 8], len = Math.hypot(b[0] - a[0], b[1] - a[1]), yaw = Math.atan2(b[0] - a[0], b[1] - a[1]) / D, f = at((a[0] + b[0]) / 2, (a[1] + b[1]) / 2, yaw); // +x của khung = ra ngoài?
    const out = ap(f.R, [1, 0, 0]), s = out[0] * (a[0] + b[0]) + out[2] * (a[1] + b[1]) > 0 ? 1 : -1;
    chan.add('Chan', part(f, [4, 160, len + 6], [s * 2, 76, 0], [255, 255, 255], 'SmoothPlastic', { tr: 1, shadow: false, query: false }));
    if (i === 1 || i === 2) { // tường thành
      const n = Math.round(len / 36), w = len / n; for (let k = 0; k < n; k++) { const z = -len / 2 + w * (k + 0.5), h = pick([34, 34, 27, 19]); thanh.add('Tuong', part(f, [9, h, w], [s * 10, h / 2 - 1, z], shade(DA_TOI, ri(0.92, 1.06)), 'Cobblestone'));
        if (h > 30) for (const t of [-1, 1]) thanh.add('RangCua', part(f, [9.4, 5, 8], [s * 10, 34.9, z + t * w / 4], DA_TOI, 'Cobblestone', NHO)); else thanh.add('GachDo', part(f, [10, 7, 14], [s * 7.5, 1.5, z + 3], DA, 'Slate', { rot: [ri(-14, 14), ri(0, 80), ri(-12, 12)] })); }
      for (const z of i === 1 ? [-len / 2, len / 2] : [len / 2, 0]) { const h = z ? 52 : 40; thanh.add('ThapCanh', cyl(f, 25, h, [s * 14, h / 2 - 1, z], shade(DA_TOI, 0.95), 'Cobblestone')); thanh.add('VanhThap', cyl(f, 28, 4, [s * 14, h - 2, z], DA, 'Slate')); if (z) thanh.add('ChopThap', cyl(f, 20, 9, [s * 14, h + 4, z], SAT_TOI, 'Slate')), thanh.add('ChopThap', cyl(f, 11, 10, [s * 14, h + 13, z], SAT_TOI, 'Slate')); }
    } else { const n = Math.round(len / 32); for (let k = 0; k < n; k++) { const z = -len / 2 + len / n * (k + 0.5), h = ri(26, 46), dd = ri(20, 28);
        vach.add('Da', part(f, [dd, h + 6, len / n + ri(8, 14)], [s * (dd / 2 + ri(5, 9)), h / 2 - 3, z], shade(pick([DA_TOI, DA_TOI, [62, 64, 70], REU]), ri(0.86, 1.08)), 'Slate', { rot: [ri(-7, 7), ri(-14, 14), s * ri(-10, -2)] }));
        if (k % 2 === 0) { const g = ri(58, 92); vach.add('NuiSau', part(f, [ri(44, 58), g, 40], [s * ri(44, 50), g / 2 - 4, z + ri(-8, 8)], shade([58, 61, 70], ri(0.85, 1)), 'Slate', { ...W, rot: [ri(-5, 5), pick([0, 180, s * 90]) + ri(-20, 20), ri(-5, 5)] })); }
      } } });

  // ---- gò cao: 1 đỉnh + 4 dốc + 4 góc, dốc khoảng 30 độ ----
  const go = hinh.GoCao = group('Folder');
  GO_CAO.forEach(([x, z, yaw, w, d, h, run], i) => { const g = go[`Go${i + 1}`] = group(), f = at(x, z, yaw), c = [[80, 72, 50], [66, 66, 60], [50, 58, 46]][i], y = h / 2, m = 'Ground';
    g.Dinh = part(f, [w, h, d], [0, y, 0], c, m); const X = w / 2 + run / 2, Z = d / 2 + run / 2;
    g.Doc1 = part(f, [w, h, run], [0, y, -Z], c, m, W); g.Doc2 = part(f, [w, h, run], [0, y, Z], c, m, { ...W, rot: [0, 180, 0] }); g.Doc3 = part(f, [d, h, run], [-X, y, 0], c, m, { ...W, rot: [0, 90, 0] }); g.Doc4 = part(f, [d, h, run], [X, y, 0], c, m, { ...W, rot: [0, -90, 0] });
    g.Goc1 = part(f, [run, h, run], [-X, y, Z], c, m, CW); g.Goc2 = part(f, [run, h, run], [X, y, Z], c, m, { ...CW, rot: [0, 90, 0] }); g.Goc3 = part(f, [run, h, run], [X, y, -Z], c, m, { ...CW, rot: [0, 180, 0] }); g.Goc4 = part(f, [run, h, run], [-X, y, -Z], c, m, { ...CW, rot: [0, -90, 0] }); });

  // ---- món dùng chung ----
  const rock = (g, x, z, s) => { g.add('Da', part(at(x, z, ri(0, 180)), [s, s * ri(0.7, 1.1), s * ri(0.7, 1)], [0, s * 0.22, 0], shade(pick([DA_TOI, DA, REU]), ri(0.85, 1.05)), 'Slate', { rot: [ri(-18, 18), 0, ri(-18, 18)] })); };
  const pine = (g, x, z) => { const t = g.sub('Thong'), f = at(x, z, ri(0, 360)), h = ri(27, 42), lean = ri(-3, 3), c = shade(pick([GO_DAM, [60, 54, 52], [46, 40, 40]]), ri(0.9, 1.1)); t.Than = part(f, [1.9, h + 2, 1.9], [0, h / 2 - 1, 0], c, 'Wood', { rot: [lean, 0, 0] });
    for (let k = 0; k < 3; k++) { const y = h * (0.44 + k * 0.2), l = (13 - k * 3.4) * ri(0.8, 1.1), o = (y - h / 2 + 1) * lean * D; t.add('Canh', part(f, [l, 0.55, 0.55], [ri(-1.2, 1.2), y, o], c, 'Wood', { nho: 1, shadow: k < 2, rot: [0, k * 63 + ri(-15, 15), ri(-13, 13)] })); } };
  const deadTree = (g, x, z, s = 1, moss, y = 0) => { const t = g.sub('CayKho'), f = at(x, z, ri(0, 360), y), c = shade(GO_DAM, ri(0.9, 1.15)); t.Goc = part(f, [2.4 * s, 9 * s, 2.4 * s], [0, 4 * s, 0], c, 'Wood', { rot: [0, 0, 7] }); t.Than = part(f, [1.6 * s, 9 * s, 1.6 * s], [0.6 * s, 11.6 * s, 0], c, 'Wood', { rot: [0, 30, -15] });
    for (const [px, py, pz, l, ry, rz] of [[-3.8, 12.1, 0, 11, 0, -38], [5, 16, 0.4, 11, 12, 34], [0.8, 18.4, -2.6, 10, 80, 52], [1.6, 14, 3.4, 9, -80, 40]]) t.add('Canh', part(f, [l * s, 0.65 * s, 0.65 * s], [px * s, py * s, pz * s], c, 'Wood', { nho: 1, shadow: true, rot: [0, ry, rz] }));
    if (moss) for (const [px, py, pz] of [[-5.6, 11.4, 0], [6.6, 15, 0]]) t.add('ReuRu', part(f, [1.5 * s, 6.4 * s, 0.25], [px * s, (py - 1) * s, pz * s], [60, 70, 54], 'Fabric', { nho: 1, rot: [0, ri(-40, 40), 0] })); };
  const fence = (g, a, b) => { const l = Math.hypot(b[0] - a[0], b[1] - a[1]), n = Math.max(1, Math.round(l / 9)), f = at(a[0], a[1], Math.atan2(b[0] - a[0], b[1] - a[1]) / D), t = g.sub('HangRao'); for (let k = 0; k <= n; k++) t.add('Coc', part(f, [0.6, 4, 0.6], [0, 1.5, l / n * k], GO_BAC, 'Wood', { nho: 1, rot: [ri(-8, 8), 0, ri(-8, 8)] })); for (let k = 0; k < n; k++) if (rnd() > 0.25) t.add('Thanh', part(f, [0.3, 0.5, l / n + 0.6], [0.1, ri(1.9, 2.7), l / n * (k + 0.5)], GO_BAC, 'Wood', { nho: 1, rot: [ri(-6, 6), 0, 0] })); };
  const cart = (g, x, z, yaw) => { const t = g.sub('XeHang'), f = at(x, z, yaw); t.Thung = part(f, [5, 1, 9], [0, 2.4, 0], GO, 'WoodPlanks', { rot: [9, 0, 0] }); for (const s of [-1, 1]) t.add('Thanh', part(f, [0.4, 1.8, 9], [s * 2.5, 3.6, 0], GO_DAM, 'WoodPlanks', { nho: 1, rot: [9, 0, 0] })), t.add('Banh', part(f, [0.5, 4.4, 4.4], [s * 3, 2.2, 1.5], GO_DAM, 'Wood', CY)); t.Cang = part(f, [0.5, 0.5, 7], [0, 1.2, -6.5], GO_DAM, 'Wood', { nho: 1, rot: [16, 0, 0] }); };

  // ---- giữa map: tàn tích tu viện + tháp chuông gãy ----
  { const g = hinh.TuVien = group('Folder'); srand(23); const f = MAP, st = 'Cobblestone';
    g.SanTuVien = part(f, [64, 0.6, 74], [0, 0, 0], [84, 85, 90], 'Slate', NHO); for (const [x, z] of [[-16, -18], [16, -18], [0, 0], [-16, 18], [16, 18]]) g.add('GachLat', part(f, [15.6, 0.4, 17], [x, 0.15, z], DA_TOI, 'Slate', NHO));
    // tường hông: bệ, trụ cửa sổ, xà
    [[-31, -23, [24, 18, 26]], [-31, 23, [22, 13, 9]], [31, -23, [26, 26, 20]], [31, 23, [10, 16, 24]]].forEach(([x, z, hs]) => { const t = g.sub('TuongHong'), s = Math.sign(x); t.Be = part(f, [3, 7, 23], [x, 3.5, z], DA_TOI, st);
      hs.forEach((h, k) => { const pz = z + (k - 1) * 10; t.add('TruCua', part(f, [3.4, h - 6.5, 3], [x, 6.5 + (h - 6.5) / 2, pz], DA_TOI, st)); if (h > 17) t.add('OpNgoai', part(f, [6, h * 0.62, 3.2], [x + s * 3.4, h * 0.31, pz], DA, st)), t.add('OpDoc', part(f, [3.2, h * 0.3, 6], [x + s * 3.4, h * 0.77, pz], DA, st, { ...W, rot: [0, s > 0 ? -90 : 90, 0] })); });
      if (Math.min(hs[0], hs[1]) > 17) t.Xa = part(f, [2.9, 2.6, 12.2], [x, Math.min(hs[0], hs[1]) - 1, z - 5], DA, 'Slate'); });
    // mặt tiền phía nam: cổng, ô tròn rỗng, đầu hồi gãy
    { const t = g.sub('MatTien'), z = 38; for (const s of [-1, 1]) { t.add('Tuong', part(f, [23, 26, 4], [s * 19.5, 13, z], DA_TOI, st)); t.add('Tru', part(f, [5, s < 0 ? 44 : 33, 7], [s * 31, s < 0 ? 22 : 16.5, z], DA, st)); t.add('VomCua', part(f, [3.6, 7, 7.2], [s * 3.8, 14.5, z], DA, 'Slate', { ...W, rot: [180, s > 0 ? -90 : 90, 0], collide: false })); t.add('TruCong', part(f, [2, 18, 5.6], [s * 8.4, 9, z], DA_SANG, 'Slate')); }
      t.DamCong = part(f, [18, 4.4, 5], [0, 20, z], DA, 'Slate'); for (let k = 0; k < 8; k++) if (k !== 1) { const a = k * 45 * D; t.add('VongTron', part(f, [7.4, 3, 3.6], [Math.sin(a) * 8, 30 + Math.cos(a) * 8, z], DA_SANG, 'Slate', { rot: [0, 0, -k * 45], collide: false })); }
      t.VaiTrai = part(f, [18, 14, 4], [-19, 32.9, z], DA_TOI, st); t.VaiPhai = part(f, [9, 6, 4], [14, 28.9, z], DA_TOI, st); t.HoiTrai = part(f, [4, 12, 18], [-19, 45.8, z], DA_TOI, st, { ...W, rot: [0, 90, 0] }); }
    // tháp chuông gãy: đi xuyên dưới chân được
    { const t = g.sub('ThapChuong'), c = f.to(0, 0, -47); for (const x of [-1, 1]) for (const z of [-1, 1]) t.add('ChanThap', part(c, [6, 19, 6], [x * 8, 9.5, z * 8], DA_TOI, st)), t.add('GocThap', part(c, [4.4, x + z > 0 ? 24 : 34, 4.4], [x * 10, (x + z > 0 ? 24 : 34) / 2 + 18.5, z * 10], DA, st));
      for (const z of [-1, 1]) t.add('Vom', part(c, [10.4, 5, 5], [0, 17.4, z * 8], DA, 'Slate')), t.add('Vom', part(c, [5, 5, 10.4], [z * 8, 17.45, 0], DA, 'Slate'));
      t.ThanThap = part(c, [20.6, 34, 20.6], [0, 36, 0], shade(DA_TOI, 0.96), st); for (const [x, z, y] of [[0, -1, 34], [0, 1, 36], [1, 0, 34], [-1, 0, 36]]) t.add('KheCua', part(c, x ? [0.6, 14, 4] : [4, 14, 0.6], [x * 10.3, y, z * 10.3], TOI, 'Slate', NHO));
      t.Gio1 = part(c, [24.6, 2.4, 24.6], [0, 54, 0], DA, 'Slate'); for (const [x, z, h] of [[-1, -1, 17], [1, -1, 17], [-1, 1, 17], [1, 1, 6]]) t.add('CotChuong', part(c, [4.4, h, 4.4], [x * 9, 55 + h / 2, z * 9], DA_TOI, st));
      t.XaSau = part(c, [23, 3.4, 5], [0, 73.5, -9], DA, 'Slate'); t.XaTrai = part(c, [5, 3.3, 23], [-9, 73.5, 0], DA, 'Slate'); t.MaiVo1 = part(c, [5, 21, 15], [-9.5, 85.4, -2], SAT_TOI, 'Slate', { ...W, rot: [0, 180, 0] }); t.MaiVo2 = part(c, [5, 27, 17], [0, 88.4, -9.4], SAT_TOI, 'Slate', { ...W, rot: [0, 90, 0] });
      const b = c.to(0, 63.5, 0); t.XaTreo = part(c, [1.8, 1.8, 24], [-1, 71.4, 0], GO_DAM, 'Wood', { rot: [0, 45, 0] }); t.VaiChuong = cyl(b, 5, 3, [-1, 5.2, 0], DONG, 'CorrodedMetal', { rot: [0, 0, 82] }); t.ThanChuong = cyl(b, 7.4, 5, [-0.5, 1.8, 0], DONG, 'CorrodedMetal', { rot: [0, 0, 82] }); t.LoeChuong = cyl(b, 9.6, 1.6, [0, -1.4, 0], DONG, 'CorrodedMetal', { rot: [0, 0, 82] });
      t.BatLua = cyl(c, 9, 1.6, [0, 56, 0], SAT_TOI, 'CorrodedMetal'); t.LuaThap = ember(c, [1, 7.6, 7.6], [0, 56.7, 0], { ...CY, rot: [0, 0, 90], den: 60, sang: 3, lua: 16 }); }
    // cột đổ và gạch vỡ, chừa giữa bán kính 20
    for (const [x, z, h] of [[-23, -28, 17], [23, -28, 9], [-24, -10, 6], [24, 12, 13], [-24, 29, 8], [23, 29, 18]]) { g.add('Cot', cyl(f, 3.6, h, [x, h / 2, z], DA, 'Slate')); g.add('DeCot', part(f, [5, 1.4, 5], [x, 0.7, z], DA_TOI, 'Slate', NHO)); }
    g.add('CotDo', part(f, [15, 3.4, 3.4], [21, 1.9, -17], DA, 'Slate', { ...CY, rot: [0, 62, 4] })); for (const [x, z, s] of [[-37, -9, 4], [38, 13, 5], [-14, 44, 4], [17, 45, 3.4], [-18, -38, 5], [19, -37, 4], [39, -40, 5]]) rock(g, x, z, s);
    for (const s of [-1, 1]) { g.add('ChanLo', part(f, [1, 4.6, 1], [s * 12.5, 2.3, 43], SAT_TOI, 'Metal')); g.add('LoLua', cyl(f, 3.6, 1.2, [s * 12.5, 5, 43], SAT_TOI, 'CorrodedMetal', { collide: false })); g.add('Than', ember(f, [0.5, 2.9, 2.9], [s * 12.5, 5.5, 43], { ...CY, rot: [0, 0, 90], den: 34, lua: 5 })); } }

  // ---- trại quái: giữa trống bán kính 14, đồ xếp nửa vòng sau lưng ----
  { const all = hinh.TraiQuai = group('Folder'); srand(31);
    TRAI.forEach(([x, z, open, bac, , , , tn], i) => { const g = all[`Trai${i + 1}`] = group(), f = at(x, z, open), ring = (a, r) => f.to(Math.sin(a * D) * r, 0, Math.cos(a * D) * r, a); // a = 0 là lưng trại, 180 là cửa trại
      if (i < 7) g.DatNen = cyl(f, 38, 0.4, [0, 0.19, 0], [66, 58, 50], 'Ground', NHO);
      const l = ring(i < 7 ? 12 : 90, 17); g.VongDa = cyl(l, 4.6, 0.8, [0, 0.4, 0], DA_TOI, 'Slate', { collide: false }); g.Than = ember(l, [0.5, 3.4, 3.4], [0, 0.75, 0], { ...CY, rot: [0, 0, 90], den: 34, sang: 2, lua: 6 }); for (const r of [20, 100]) g.add('Cui', part(l, [4, 0.7, 0.7], [0, 1.1, 0], GO_DAM, 'Wood', { nho: 1, rot: [0, r, 10] }));
      if (i === 7) return;
      for (const a of bac > 1 ? [-62, 48] : [-44]) { const t = g.sub('Leu'), c = ring(a, 20.5), v = pick([VAI_XAM, [88, 80, 70], VAI]); for (const s of [-1, 1]) t.add('Vai', part(c, [0.3, 8, 9], [s * 2.5, 3.1, 0], v, 'Fabric', { rot: [0, 0, s * 38], query: false })); t.SongLeu = part(c, [0.4, 0.4, 11], [0, 6.25, 0], GO_DAM, 'Wood', NHO); t.LungLeu = part(c, [7, 5.4, 0.2], [0, 2.4, 4.2], shade(v, 0.6), 'Fabric', NHO); }
      for (const a of bac > 1 ? [-100, -88, 14, 26, 84, 96] : [-82, -72, 26, 38, 50]) { const c = ring(a, 22.5); g.add('CocNhon', part(c, [1.2, 8.5, 1.2], [0, 3.2, 0], shade(GO, ri(0.85, 1.05)), 'Wood', { rot: [ri(20, 30), ri(-10, 10), 0] })); }
      const b = ring(tn ? 116 : -112, 19); g.CanCo = part(b, [0.5, 13, 0.5], [0, 6.4, 0], GO_DAM, 'Wood', { rot: [3, 0, 0], query: false }); g.CoRach = part(b, [tn ? 4 : 2.8, tn ? 7 : 5, 0.2], [0, 9, 0.5], VAI, 'Fabric', { nho: 1, shadow: true, rot: [3, 0, 4] });
      const k = ring(66, 18.5); g.Thung = part(k, [3, 2.6, 3], [0, 1.3, 0], GO, 'WoodPlanks'); }); }

  // ---- ĐỒNG LÚA HOANG (tây nam): cối xay gió gãy cánh trên gò ----
  { const g = hinh.DongLua = group('Folder'); srand(41); const lua = [132, 114, 72];
    { const t = g.sub('CoiXay'), f = at(-207, 163, 140, 7); t.Than1 = cyl(f, 13, 12, [0, 5.6, 0], DA_TOI, 'Cobblestone'); t.Than2 = cyl(f, 10.6, 11, [0, 17, 0], GO_BAC, 'WoodPlanks'); t.Mai1 = cyl(f, 12, 2.4, [0, 23.4, 0], GO_DAM, 'WoodPlanks'); t.Mai2 = cyl(f, 7, 4, [0, 26.4, 0], GO_DAM, 'WoodPlanks'); t.Cua = part(f, [4, 7, 0.6], [0, 3.6, -6.4], TOI, 'Wood', NHO); t.Truc = part(f, [6, 1.4, 1.4], [0, 20, -7.4], GO_DAM, 'Wood', { nho: 1, rot: [0, 90, 0] });
      for (const [r, l] of [[18, 17], [108, 17], [198, 8], [288, 17]]) { const s = f.to(Math.sin(r * D) * l / 2, 20 + Math.cos(r * D) * l / 2, -9.6); t.add('Canh', part(s, [0.7, l, 0.6], [0, 0, 0], GO_DAM, 'Wood', { nho: 1, shadow: true, rot: [0, 0, -r] })); if (l > 9) t.add('VaiCanh', part(s, [3.2, l * 0.7, 0.2], [Math.cos(r * D) * 1.7, -Math.sin(r * D) * 1.7, 0.1], VAI_XAM, 'Fabric', { nho: 1, shadow: true, rot: [0, 0, -r] })); } }
    // thửa lúa: hàng lúa cao ngang ngực, chạy xuyên được
    for (const [x, z, yaw, w, l] of [[-236, 100, 4, 30, 34], [-222, 66, -20, 24, 26], [-178, 78, -8, 22, 22], [-159, 226, 24, 30, 26], [-92, 263, 86, 14, 40], [-124, 122, 6, 12, 32]]) { const t = g.sub('ThuaLua'), f = at(x, z, yaw), n = Math.round(w / 4); for (let k = 0; k < n; k++) { const L = l * ri(0.62, 1), h = ri(2.6, 4); t.add('Lua', part(f, [L, h * 1.15, 1.3], [-w / 2 + (k + 0.5) * w / n, h / 2 - 0.1, ri(-1, 1) * (l - L) / 2], shade(lua, ri(0.72, 1.08)), 'Grass', { ...W, nho: 1, rot: [0, 90 + ri(-4, 4), ri(-2, 2)] })); } take(x, z, Math.max(w, l) * 0.5); }
    for (const [x, z, y] of [[-222, 66, 30], [-159, 226, -40], [-236, 100, -70]]) { const t = g.sub('BuNhin'), f = at(x, z, y); t.Coc = part(f, [0.6, 8, 0.6], [0, 3.8, 0], GO_DAM, 'Wood', NHO); t.Tay = part(f, [6.4, 0.5, 0.5], [0, 5.8, 0], GO_DAM, 'Wood', { nho: 1, rot: [0, 0, 6] }); t.Ao = part(f, [2.4, 3.6, 1], [0, 4.8, 0], VAI_XAM, 'Fabric', NHO); t.Dau = part(f, [1.7, 1.7, 1.7], [0, 7.7, 0], [116, 102, 74], 'Fabric', { nho: 1, rot: [0, 10, 14] }); }
    fence(g, [-262, 50], [-232, 44]); fence(g, [-174, 212], [-140, 246]); fence(g, [-110, 268], [-64, 268]);
    for (const [x, z] of [[-240, 126], [-184, 60], [-112, 90 + 14], [-172, 196], [-100, 246 + 20]]) if (roadD(x, z) > 8) g.add('DongRom', part(at(x, z, ri(0, 90)), [5, 4.6, 4.6], [0, 2.1, 0], shade(lua, 0.82), 'Grass', CY));
    cart(g, -166, 36 + 60, 40); scatter(4, [-270, -110, 40, 260], 3, (x, z) => deadTree(g, x, z, ri(0.9, 1.2))); scatter(5, [-270, -110, 40, 270], 2.5, (x, z) => rock(g, x, z, ri(2.5, 5))); }

  // ---- RỪNG THÔNG CHẾT (tây bắc): vòng đá cổ ----
  { const g = hinh.RungThong = group('Folder'); srand(53);
    { const t = g.sub('VongDaCo'), f = at(-195, -165); take(-195, -165, 15); for (let k = 0; k < 7; k++) { const h = ri(8, 14); t.add('DaDung', part(f.to(Math.sin(k * 51.4 * D) * 12, 0, Math.cos(k * 51.4 * D) * 12, k * 51.4), [4, h + 2, 2.2], [0, h / 2 - 1, 0], shade(k % 3 ? DA_TOI : REU, ri(0.9, 1.1)), 'Slate', { rot: [ri(-7, 7), 0, ri(-6, 6)] })); }
      t.DaNgang = part(f.to(Math.sin(25.7 * D) * 11.2, 0, Math.cos(25.7 * D) * 11.2, 25.7), [12, 2, 2.8], [0, 1.1, -5], DA, 'Slate', { rot: [0, 30, 5] }); t.NenVong = cyl(f, 16, 0.4, [0, 0.12, 0], [52, 52, 54], 'Slate', NHO); }
    { const t = g.sub('CayDo'), f = at(-196, -8, 74); take(-196, -8, 10); t.Than = part(f, [26, 3, 3], [0, 1.4, 0], GO_DAM, 'Wood', { ...CY, rot: [0, 0, 3] }); t.Re = part(f, [2, 8, 8], [-13, 2.6, 0], GO_DAM, 'Wood', { rot: [20, 0, 8] }); for (const s of [-1, 1]) t.add('Canh', part(f, [8, 0.8, 0.8], [6 + s, 3, s * 3], GO_DAM, 'Wood', { nho: 1, rot: [0, s * 50, 14] })); }
    scatter(23, [-272, -164, -215, 20], 4.2, (x, z) => pine(g, x, z), 5); scatter(7, [-165, 20, -272, -218], 3.6, (x, z) => pine(g, x, z), 5); scatter(3, [-160, -60, -52, -14], 3.6, (x, z) => pine(g, x, z), 5);
    scatter(4, [-272, -165, -230, 10], 1.6, (x, z) => g.add('GocCay', cyl(at(x, z), 3.2, 2.4, [0, 1, 0], GO, 'Wood'))); scatter(8, [-272, -60, -272, 10], 2.5, (x, z) => rock(g, x, z, ri(3, 6))); }

  // ---- LÀNG BỎ HOANG (đông bắc) ----
  { const g = hinh.LangHoang = group('Folder'); srand(67); const TUONG = [106, 101, 92], MAI = [54, 48, 48];
    const roof = (t, f, w, d, h, rh, short = 1) => { const a = Math.atan2(rh, w / 2), L = Math.hypot(rh, w / 2) + 1.8; for (const s of [-1, 1]) { const k = s > 0 ? short : 1, e = 0.9 + (1 - k) * L / 2; // short < 1: mái một bên sập, chỉ còn phần sát hiên
        t.add('Mai', part(f, [L * k, 0.8, d + 2.6], [s * (w / 4 + Math.cos(a) * e + Math.sin(a) * 0.4), h + rh / 2 - Math.sin(a) * e + Math.cos(a) * 0.4, 0], shade(MAI, ri(0.92, 1.1)), 'WoodPlanks', { rot: [0, 0, -s * a / D] })); } t.DonNoc = part(f, [1.1, 1, d + 3.2], [0, h + rh + 0.5, 0], GO_DAM, 'Wood', NHO); };
    const house = (x, z, yaw, w, d, h, lit) => { take(x, z, Math.hypot(w, d) / 2 + 1); const t = g.sub('Nha'), f = at(x, z, yaw), rh = w * 0.62; t.Be = part(f, [w + 0.8, 2.6, d + 0.8], [0, 0.6, 0], DA_TOI, 'Cobblestone'); t.Than = part(f, [w, h, d], [0, h / 2, 0], shade(TUONG, ri(0.88, 1.05)), 'Plaster');
      for (const s of [-1, 1]) t.add('DauHoi', part(f, [d - 0.2, rh, w / 2], [s * w / 4, h + rh / 2, 0], TUONG, 'Plaster', { ...W, rot: [0, -s * 90, 0] })); roof(t, f, w, d, h, rh);
      for (const s of [-1, 1]) t.add('CotGo', part(f, [1, h, 1], [s * w / 2, h / 2, -d / 2], GO_DAM, 'Wood', NHO)); t.XaGo = part(f, [w + 0.6, 0.9, 0.7], [0, h - 0.3, -d / 2], GO_DAM, 'Wood', NHO); t.XaCheo = part(f, [0.8, h * 0.8, 0.5], [w * 0.36, h / 2 + 0.6, -d / 2 - 0.1], GO_DAM, 'Wood', { nho: 1, rot: [0, 0, 24] });
      t.Cua = part(f, [4.4, 7.4, 0.5], [-w * 0.12, 3.7, -d / 2 - 0.3], [36, 30, 28], 'WoodPlanks', NHO); t.CuaSo = lit ? ember(f, [2.6, 2.8, 0.4], [w * 0.17, 6, -d / 2 - 0.15], { den: 22, sang: 1.2 }) : part(f, [2.6, 2.8, 0.4], [w * 0.17, 6, -d / 2 - 0.15], TOI, 'Slate', NHO); t.OngKhoi = part(f, [3, h + rh + 3, 3], [w / 2 + 0.6, (h + rh + 3) / 2, d * 0.2], DA_TOI, 'Cobblestone'); };
    const hollow = (x, z, yaw, w, d, h) => { take(x, z, Math.hypot(w, d) / 2 + 1); const t = g.sub('NhaTrong'), f = at(x, z, yaw), rh = w * 0.6, c = TUONG, m = 'Plaster', q = (w - 6) / 2; t.Lung = part(f, [w, h, 1], [0, h / 2, d / 2 - 0.5], c, m); for (const s of [-1, 1]) t.add('Hong', part(f, [1, s > 0 ? h * 0.7 : h, d - 2], [s * (w / 2 - 0.5), (s > 0 ? h * 0.7 : h) / 2, 0], c, m)), t.add('Truoc', part(f, [q, h, 1], [s * (w / 2 - q / 2), h / 2, -d / 2 + 0.5], c, m)), t.add('CotGo', part(f, [1, h - 0.2, 1.4], [s * 3.2, h / 2 - 0.1, -d / 2 + 0.5], GO_DAM, 'Wood', NHO));
      t.Lanh = part(f, [6, 1.6, 1], [0, h - 0.8, -d / 2 + 0.5], GO_DAM, 'Wood'); for (const e of [-1, 1]) for (const s of [-1, 1]) t.add('DauHoi', part(f, [0.9, rh, w / 2], [s * w / 4, h + rh / 2, e * (d / 2 - 0.5)], c, m, { ...W, rot: [0, -s * 90, 0] })); roof(t, f, w, d, h, rh, 0.4); t.NenNha = part(f, [w - 1, 0.6, d - 1], [0, 0.02, 0], GO, 'WoodPlanks', NHO); };
    const ruin = (x, z, yaw, w, d) => { take(x, z, Math.hypot(w, d) / 2 + 1); const t = g.sub('NhaDo'), f = at(x, z, yaw); t.Lung = part(f, [w, 7, 1.4], [0, 3.5, d / 2], DA_TOI, 'Cobblestone'); t.Hong1 = part(f, [1.4, 4, d - 1.6], [-w / 2, 2, 0], DA_TOI, 'Cobblestone'); t.Hong2 = part(f, [1.4, 2.4, d * 0.5], [w / 2, 1.2, d * 0.2], DA_TOI, 'Cobblestone'); t.OngKhoi = part(f, [4, 19, 4], [w * 0.2, 9.5, d / 2 + 1.4], DA, 'Cobblestone'); for (const [px, r] of [[-w * 0.3, 40], [w * 0.05, 34], [w * 0.36, -30]]) t.add('XaChay', part(f, [0.9, 14, 0.9], [px, 5.4, d * 0.14], TOI, 'Wood', { nho: 1, shadow: true, rot: [r, 0, 6] })); };
    NHA.forEach(([k, ...a]) => ({ house, hollow, ruin })[k](...a));
    { const t = g.sub('Gieng'), f = at(150, -113, 15); take(150, -113, 5); t.Thanh = cyl(f, 7, 3, [0, 1.4, 0], DA_TOI, 'Cobblestone'); t.Nuoc = cyl(f, 5.2, 0.2, [0, 2.9, 0], TOI, 'Slate', NHO); for (const s of [-1, 1]) t.add('Cot', part(f, [0.7, 10.8, 0.7], [s * 3, 5.3, 0], GO_DAM, 'Wood', NHO)), t.add('Mai', part(f, [8, 0.4, 3.6], [0, 9.4, s * 1.4], [54, 48, 48], 'WoodPlanks', { nho: 1, shadow: true, rot: [s * 38, 0, 0] })); t.Truc = part(f, [6.6, 0.7, 0.7], [0, 7, 0], GO_DAM, 'Wood', NHO); }
    { const t = g.sub('GiaTreo'), f = at(60, -149, -30, 9); t.Cot = part(f, [1.3, 17, 1.3], [-6, 8.4, 4], GO_DAM, 'Wood'); t.Ngang = part(f, [11, 1.1, 1.1], [-1.4, 16, 4], GO_DAM, 'Wood', { nho: 1, shadow: true }); t.Cheo = part(f, [6, 0.8, 0.8], [-3.9, 13.8, 4], GO_DAM, 'Wood', { nho: 1, rot: [0, 0, 45] }); t.Xich = part(f, [0.3, 4.4, 0.3], [2.4, 13.4, 4], SAT_TOI, 'Metal', NHO); t.Long = part(f, [2.6, 4.4, 2.6], [2.4, 9.2, 4], SAT_TOI, 'CorrodedMetal', { nho: 1, shadow: true }); t.DomLua = ember(f, [2.8, 1, 2.8], [2.4, 8.4, 4], { den: 30, sang: 1.6 }); }
    cart(g, 170, -96, 60); fence(g, [186, -196], [166, -204]); fence(g, [46, -112], [50, -92]);
    scatter(3, [40, 270, -270, -40], 3, (x, z) => deadTree(g, x, z, ri(0.9, 1.3))); scatter(6, [20, 270, -270, -45], 2.2, (x, z) => rock(g, x, z, ri(2.5, 4.5))); scatter(3, [100, 240, -230, -60], 1.8, (x, z) => g.add('Thung', cyl(at(x, z), 2.6, 3.4, [0, 1.7, 0], GO, 'WoodPlanks'))); }

  // ---- ĐẦM LẦY (đông nam): tượng hiệp sĩ quỳ chìm nửa người. Nước chỉ là lớp mỏng, chạy qua được ----
  { const g = hinh.DamLay = group('Folder'); srand(79);
    const pool = (x, z, d) => { const t = g.sub('VungNuoc'); t.Bun = cyl(at(x, z), d + 5, 0.4, [0, 0.13, 0], [36, 40, 34], 'Mud', NHO); t.Nuoc = cyl(at(x, z), d, 0.3, [0, 0.3, 0], [40, 58, 56], 'Glass', { nho: 1, tr: 0.25 }); for (let k = 0; k < 2; k++) { const a = ri(0, 360) * D, r = d / 2 + 1; t.add('Lau', part(at(x + Math.sin(a) * r, z + Math.cos(a) * r, ri(0, 180)), [0.35, ri(5, 7.5), ri(1.4, 2.2)], [0, 2.4, 0], [74, 78, 52], 'Grass', { ...W, nho: 1, rot: [ri(-8, 8), 0, ri(-8, 8)] })); } };
    AO.forEach(a => pool(...a));
    { const t = g.sub('TuongHiepSi'), f = at(232, 142, 58), c = shade(DA, 0.9); take(232, 142, 17), take(212, 134, 8); t.HoNuoc = cyl(f, 34, 0.3, [0, 0.42, 0], [40, 58, 56], 'Glass', { nho: 1, tr: 0.25 }); t.Bung = part(f, [11, 9, 8], [0, 3, 2], DA_TOI, 'Slate', { rot: [-8, 0, 0] }); t.Nguc = part(f, [15, 12, 9.4], [0, 12, 1], c, 'Slate', { rot: [-14, 0, 0] }); t.Dau = cyl(f, 7, 8.4, [0, 21.4, -2], c, 'Slate', { rot: [-20, 0, 90] }); t.KheMat = part(f, [5, 0.9, 1.4], [0, 21, -5.4], TOI, 'Slate', { nho: 1, rot: [-20, 0, 0] }); t.Mao = part(f, [1, 4, 8], [0, 26, -3], REU, 'Slate', { nho: 1, shadow: true, rot: [-20, 0, 0] });
      for (const s of [-1, 1]) t.add('Vai', part(f, [6.6, 5, 8], [s * 9, 16.6, 0], s > 0 ? REU : c, 'Slate', { rot: [-14, 0, s * -18] })), t.add('CanhTay', part(f, [4, 11, 4], [s * 7.6, 11, -5], c, 'Slate', { rot: [38, 0, s * -28] })); t.BanTay = part(f, [6, 4.4, 4.4], [0, 9, -9.4], c, 'Slate'); t.LuoiGuom = part(f, [3.4, 22, 1.2], [0, -2, -9.4], SAT, 'CorrodedMetal'); t.ChanGuom = part(f, [12, 1.8, 2], [0, 6.2, -9.4], SAT_TOI, 'CorrodedMetal'); t.ChuoiGuom = part(f, [1.5, 6, 1.5], [0, 12.4, -9.4], SAT_TOI, 'CorrodedMetal'); t.AoChoang = part(f, [15.4, 17, 1.6], [0, 8, 7.2], DA_TOI, 'Slate', { rot: [12, 0, 0] }); }
    deadTree(g, 92, 131, 1.7, true, 5.6); // cây lớn trên gò
    for (const [x, z, y] of [[180, 203, 20], [84, 235, -60]]) if (free(x, z, 5, 3)) { take(x, z, 6); const t = g.sub('BiaMo'); for (let k = 0; k < 4; k++) t.add('Bia', part(at(x + (k % 2) * 6 - 3, z + (k > 1 ? 3 : -3), y + ri(-15, 15)), [2.6, 4.4, 0.8], [0, 1.8, 0], shade(DA_TOI, ri(0.9, 1.2)), 'Slate', { rot: [ri(-14, 14), 0, ri(-10, 10)] })); }
    { const t = g.sub('CauVan'); for (const [x, z, y, n] of [[88, 183, 101, 5], [222, 121, 99, 5]]) { const f = at(x, z, y); for (let k = 0; k < n; k++) t.add('Van', part(f, [7, 0.4, 2.2], [ri(-0.4, 0.4), 0.42, (k - n / 2) * 3], GO_BAC, 'WoodPlanks', { nho: 1, rot: [ri(-2, 2), ri(-6, 6), ri(-2, 2)] })); } }
    scatter(6, [62, 274, 108, 274], 3.4, (x, z) => deadTree(g, x, z, ri(0.9, 1.25), true), 5); scatter(6, [60, 274, 100, 274], 2.5, (x, z) => rock(g, x, z, ri(2.5, 5))); }

  // ---- chỗ xuất phát: cột chỉ đường + đuốc ----
  { const g = hinh.XuatPhat = group('Folder'); XP.forEach(([x, z, yaw], i) => { const t = g[`Cho${i + 1}`] = group(), f = at(x, z, yaw); t.Coc = part(f, [0.8, 9, 0.8], [9, 4.4, -3], GO_DAM, 'Wood', { rot: [0, 0, 4] }); for (const [y, r] of [[7.4, 12], [5.8, -20]]) t.add('BienGo', part(f, [4.6, 1.2, 0.3], [9, y, -3.5], GO_BAC, 'WoodPlanks', { nho: 1, rot: [0, r, -4] }));
    t.CocDuoc = part(f, [0.7, 6.4, 0.7], [-9, 3.2, -3], SAT_TOI, 'Metal'); t.BatDuoc = cyl(f, 1.9, 1, [-9, 6.8, -3], SAT_TOI, 'CorrodedMetal', NHO); t.Lua = ember(f, [0.4, 1.5, 1.5], [-9, 7.2, -3], { ...CY, rot: [0, 0, 90], den: 30, lua: 3 }); }); }
  return { $className: 'Model', Moc: moc, Hinh: hinh };
});

// ===== QUÁI: ráp như boss. Khop = điểm xoay, chân ở y = 0, nhìn về -Z. Ở góc 0: gươm dựng thẳng lên +Y (giống chùy của boss), nỏ nằm ngang mũi nhìn -Z =====
const N = { nho: 1, shadow: true }, lp = (size, pos, c, m, o = {}) => part(O, size, pos, c, m, { ...N, ...o }), ball = (d, pos, c, m, o = {}) => lp([d, d, d], pos, c, m, { shape: 'Ball', ...o });
const limb = (khop, parts) => ({ $className: 'Model', Khop: mark(khop, [0.3, 0.3, 0.3]), ...parts }), lcy = (d, h, pos, c, m, o = {}) => lp([h, d, d], pos, c, m, { ...CY, rot: [0, 0, 90], ...o });
build('Quai', () => ({ $className: 'Folder',
  // Lính đào ngũ: lùn, vai ngang, mũ sắt rộng vành, một vai giáp, áo choàng rách, gươm mẻ
  LinhDaoNgu: { $className: 'Model',
    Than: limb([0, 2.6, 0], { Hong: lp([1.9, 0.9, 1.2], [0, 2.8, 0], VAI, 'Fabric'), Nguc: lp([2.3, 1.7, 1.4], [0, 4.05, 0], SAT_TOI, 'Metal'), TamNguc: lp([1.7, 1.2, 0.3], [0, 4.2, -0.75], SAT, 'CorrodedMetal'), DaiLung: lp([2.1, 0.3, 1.45], [0, 3.2, 0], GO_DAM, 'Fabric'), VatAo: lp([1.5, 1.3, 0.2], [0, 2.2, -0.62], VAI, 'Fabric'), AoChoang: lp([2.5, 3, 0.2], [0, 3.4, 0.86], shade(VAI, 0.8), 'Fabric', { rot: [-8, 0, 0] }) }),
    Dau: limb([0, 4.9, 0], { Mat: lcy(1.1, 0.95, [0, 5.35, 0], [96, 84, 76], 'Fabric'), VanhMu: lcy(2.3, 0.18, [0, 5.72, 0], SAT, 'CorrodedMetal'), ChopMu: lcy(1.35, 0.5, [0, 6, 0], SAT_TOI, 'Metal'), KheMat: lp([0.7, 0.14, 0.14], [0, 5.48, -0.53], THAN_HONG, 'Neon', { shadow: false }) }),
    TayTrai: limb([-1.35, 4.6, 0], { Bap: lp([0.75, 1.2, 0.8], [-1.55, 4.1, 0], VAI_XAM, 'Fabric'), Cang: lp([0.65, 1.1, 0.7], [-1.55, 3, 0], SAT_TOI, 'Metal'), Ban: lp([0.6, 0.5, 0.6], [-1.55, 2.3, 0], GO_DAM, 'Fabric') }),
    TayPhai: limb([1.35, 4.6, 0], { GiapVai: ball(1.7, [1.6, 4.65, 0], SAT, 'CorrodedMetal'), Bap: lp([0.75, 1.1, 0.8], [1.55, 4, 0], VAI_XAM, 'Fabric'), Cang: lp([0.65, 1.1, 0.7], [1.55, 3, 0], SAT_TOI, 'Metal'), Ban: lp([0.6, 0.5, 0.6], [1.55, 2.3, 0], GO_DAM, 'Fabric') }),
    ChanTrai: limb([-0.55, 2.6, 0], { Dui: lp([0.85, 1.4, 0.95], [-0.55, 1.9, 0], VAI_XAM, 'Fabric'), Ung: lp([0.85, 1.25, 1.25], [-0.55, 0.62, -0.12], GO_DAM, 'Fabric') }),
    ChanPhai: limb([0.55, 2.6, 0], { Dui: lp([0.85, 1.4, 0.95], [0.55, 1.9, 0], VAI_XAM, 'Fabric'), Ung: lp([0.85, 1.25, 1.25], [0.55, 0.62, -0.12], GO_DAM, 'Fabric') }),
    VuKhi: limb([1.55, 2.3, -0.1], { Chuoi: lp([0.24, 1.1, 0.24], [1.55, 2.3, -0.1], GO_DAM, 'Wood'), Chan: lp([1.1, 0.2, 0.3], [1.55, 2.95, -0.1], SAT_TOI, 'Metal'), Luoi: lp([0.5, 2.4, 0.14], [1.55, 4.2, -0.1], SAT, 'CorrodedMetal'), MuiGay: part(O, [0.14, 0.8, 0.5], [1.55, 5.8, -0.1], SAT, 'CorrodedMetal', { ...N, ...W, rot: [0, 90, 0] }) }) },
  // Xạ thủ: gầy cao, mũ trùm nhọn, áo dài tới gối, ống tên chéo lưng, nỏ
  XaThu: { $className: 'Model',
    Than: limb([0, 2.8, 0], { AoDai: lp([1.6, 1.7, 1.15], [0, 2.6, 0], [56, 62, 56], 'Fabric'), Nguc: lp([1.5, 1.9, 1], [0, 4.2, 0], [66, 72, 64], 'Fabric'), DayCheo: lp([0.3, 2.3, 1.08], [0, 4.1, 0], GO_DAM, 'Fabric', { rot: [0, 0, 38] }), OngTen: lp([0.75, 2.2, 0.75], [0.35, 4.6, 0.85], GO_DAM, 'Wood', { rot: [0, 0, -24] }), DuoiTen: lp([0.55, 0.7, 0.55], [0.92, 5.9, 0.85], XUONG, 'Fabric', { rot: [0, 0, -24] }) }),
    Dau: limb([0, 5.15, 0], { TrumDau: lp([1.15, 1.1, 1.2], [0, 5.6, 0.05], [52, 58, 52], 'Fabric'), ChopTrum: part(O, [1.15, 0.6, 1.25], [0, 6.44, 0.07], [52, 58, 52], 'Fabric', { ...N, ...W }), MatToi: lp([0.8, 0.75, 0.1], [0, 5.55, -0.57], TOI, 'Fabric'), MatSang: lp([0.55, 0.12, 0.08], [0, 5.65, -0.64], THAN_HONG, 'Neon', { shadow: false }) }),
    TayTrai: limb([-0.9, 4.95, 0], { Tay: lp([0.5, 1.5, 0.55], [-1.02, 4.3, 0], [56, 62, 56], 'Fabric'), Cang: lp([0.45, 1.3, 0.5], [-1.02, 3, 0], GO_DAM, 'Fabric') }),
    TayPhai: limb([0.9, 4.95, 0], { Tay: lp([0.5, 1.5, 0.55], [1.02, 4.3, 0], [56, 62, 56], 'Fabric'), Cang: lp([0.45, 1.3, 0.5], [1.02, 3, 0], GO_DAM, 'Fabric') }),
    ChanTrai: limb([-0.45, 2.8, 0], { Dui: lp([0.5, 1.6, 0.6], [-0.45, 2, 0], TOI, 'Fabric'), Ung: lp([0.56, 1.25, 0.95], [-0.45, 0.62, -0.1], GO_DAM, 'Fabric') }),
    ChanPhai: limb([0.45, 2.8, 0], { Dui: lp([0.5, 1.6, 0.6], [0.45, 2, 0], TOI, 'Fabric'), Ung: lp([0.56, 1.25, 0.95], [0.45, 0.62, -0.1], GO_DAM, 'Fabric') }),
    VuKhi: limb([1.02, 2.55, -0.15], { BaNo: lp([0.4, 0.5, 3], [1.02, 2.65, -0.8], GO, 'Wood'), CanhTrai: lp([1.5, 0.3, 0.25], [0.33, 2.7, -1.95], SAT, 'Metal', { rot: [0, 20, 0] }), CanhPhai: lp([1.5, 0.3, 0.25], [1.71, 2.7, -1.95], SAT, 'Metal', { rot: [0, -20, 0] }), DayNo: lp([2.7, 0.07, 0.07], [1.02, 2.78, -1.62], XUONG, 'Fabric'), MuiTen: lp([0.14, 0.14, 2], [1.02, 2.95, -1.7], SAT_TOI, 'Metal') }) },
  // Chó tro: thấp dài, ngực sâu bụng thót, xương sống gai, khe than hồng
  ChoTro: { $className: 'Model',
    Than: limb([0, 2, 0.2], { Nguc: lp([1.3, 1.45, 1.9], [0, 2.1, -0.75], [58, 56, 58], 'Slate'), Bung: lp([0.9, 0.95, 1.7], [0, 2.25, 0.85], [48, 46, 48], 'Slate'), Mong: lp([1.1, 1.15, 0.9], [0, 2.15, 1.65], [58, 56, 58], 'Slate'), SuonTrai: lp([0.08, 0.75, 0.9], [-0.66, 2, -0.6], THAN_HONG, 'Neon', { shadow: false, rot: [18, 0, 0] }), SuonPhai: lp([0.08, 0.75, 0.9], [0.66, 2, -0.6], THAN_HONG, 'Neon', { shadow: false, rot: [18, 0, 0] }),
      Gai1: lp([0.25, 0.8, 0.45], [0, 2.85, -1.05], TOI, 'Slate', { rot: [24, 0, 0] }), Gai2: lp([0.25, 0.7, 0.4], [0, 2.9, -0.25], TOI, 'Slate', { rot: [24, 0, 0] }), Gai3: lp([0.2, 0.55, 0.35], [0, 2.8, 0.65], TOI, 'Slate', { rot: [24, 0, 0] }) }),
    Dau: limb([0, 2.4, -1.6], { Co: lp([0.85, 0.95, 1.1], [0, 2.45, -1.75], [48, 46, 48], 'Slate', { rot: [28, 0, 0] }), So: lp([0.95, 0.85, 0.95], [0, 2.65, -2.35], [58, 56, 58], 'Slate'), Mom: lp([0.55, 0.45, 0.95], [0, 2.52, -3.1], [48, 46, 48], 'Slate'), Ham: lp([0.45, 0.2, 0.8], [0, 2.18, -2.95], XUONG, 'Slate', { rot: [10, 0, 0] }), TaiTrai: lp([0.2, 0.65, 0.35], [-0.35, 3.05, -2.1], TOI, 'Slate', { rot: [20, 0, 14] }), TaiPhai: lp([0.2, 0.65, 0.35], [0.35, 3.05, -2.1], TOI, 'Slate', { rot: [20, 0, -14] }), Mat: lp([0.99, 0.14, 0.2], [0, 2.78, -2.6], THAN_HONG, 'Neon', { shadow: false }) }),
    ...Object.fromEntries([['ChanTT', -1, -1.2, 0], ['ChanTP', 1, -1.2, 0], ['ChanST', -1, 1.65, 1], ['ChanSP', 1, 1.65, 1]].map(([n, s, z, back]) => [n, limb([s * 0.5, 2, z], { Dui: lp([0.42, 1.2, 0.6 + back * 0.25], [s * 0.55, 1.5, z + back * 0.12], [58, 56, 58], 'Slate', { rot: [back ? 18 : -8, 0, 0] }), Chan: lp([0.32, 1.1, 0.34], [s * 0.55, 0.55, z + (back ? 0.25 : 0.05)], TOI, 'Slate', { rot: [back ? -10 : 0, 0, 0] }), Ban: lp([0.42, 0.24, 0.6], [s * 0.55, 0.12, z + (back ? 0.05 : -0.1)], TOI, 'Slate') })])),
    Duoi: limb([0, 2.4, 2], { Duoi1: lp([0.25, 0.25, 1], [0, 2.55, 2.4], TOI, 'Slate', { rot: [-20, 0, 0] }) }) } }));

// ===== VŨ KHÍ MỚI: Cam = chỗ tay nắm, thân hướng +Y, lưỡi hướng -Z / +Z =====
build('VuKhiMoi', () => { const cam = () => ({ $className: 'Model', Cam: mark([0, 0, 0], [0.3, 0.3, 0.3]) }), wd = (size, pos, c, m, r) => part(O, size, pos, c, m, { ...N, ...W, rot: r }); return { $className: 'Folder',
  GuomDai: { ...cam(), ChuoiCam: lp([0.28, 1.1, 0.28], [0, 0, 0], GO_DAM, 'Fabric'), NumChuoi: ball(0.5, [0, -0.7, 0], DONG, 'CorrodedMetal'), ChanGuom: lp([0.3, 0.24, 1.7], [0, 0.65, 0], DONG, 'CorrodedMetal'), Luoi: lp([0.12, 2.4, 0.5], [0, 1.95, 0], SAT, 'Metal'), RanhGuom: lp([0.16, 2, 0.14], [0, 1.8, 0], SAT_TOI, 'Metal'), Mui1: wd([0.12, 0.6, 0.25], [0, 3.45, -0.125], SAT, 'Metal', [0, 0, 0]), Mui2: wd([0.12, 0.6, 0.25], [0, 3.45, 0.125], SAT, 'Metal', [0, 180, 0]) },
  RiuLon: { ...cam(), Can: lp([0.32, 4.6, 0.32], [0, 1.4, 0], GO_DAM, 'Wood'), QuanTay: lp([0.42, 1.1, 0.42], [0, 0, 0], VAI, 'Fabric'), DaiSat: lp([0.5, 1.3, 0.5], [0, 3.1, 0], SAT_TOI, 'Metal'), MaRiu: lp([0.24, 1.1, 1], [0, 3.1, -0.7], SAT_TOI, 'Metal'), Luoi: lp([0.14, 2.1, 0.5], [0, 3.1, -1.35], SAT, 'Metal'), LuoiTren: wd([0.14, 0.6, 0.6], [0, 3.85, -0.8], SAT, 'Metal', [0, 180, 0]), LuoiDuoi: wd([0.14, 0.6, 0.6], [0, 2.35, -0.8], SAT, 'Metal', [180, 0, 0]), GaiSau: wd([0.3, 0.7, 0.9], [0, 3.15, 0.65], SAT_TOI, 'Metal', [0, 180, 0]) },
  GiaoDai: { ...cam(), Can: lp([0.26, 5.2, 0.26], [0, 0.8, 0], GO_DAM, 'Wood'), QuanTay: lp([0.34, 1.3, 0.34], [0, 0, 0], VAI, 'Fabric'), CoGiao: lp([0.4, 0.5, 0.4], [0, 3.4, 0], DONG, 'CorrodedMetal'), CoRach: lp([0.06, 1, 0.6], [0, 2.7, 0.35], VAI, 'Fabric'), Luoi: lp([0.12, 0.7, 0.55], [0, 3.95, 0], SAT, 'Metal'), Mui1: wd([0.12, 0.9, 0.275], [0, 4.75, -0.1375], SAT, 'Metal', [0, 0, 0]), Mui2: wd([0.12, 0.9, 0.275], [0, 4.75, 0.1375], SAT, 'Metal', [0, 180, 0]), ChuoiSat: lp([0.34, 0.4, 0.34], [0, -1.8, 0], SAT_TOI, 'Metal') } }; });

// ===== ĐỒ VẬT đặt ra map lúc chạy. Goc = điểm đặt (PrimaryPart), ở y = 0, mặt trước là -Z =====
build('DoVat', () => { const model = (n, parts) => ({ $className: 'Model', $attributes: { Rojo_Target_PrimaryPart: 'goc' + n }, Goc: { ...mark([0, 0, 0]), $id: 'goc' + n }, ...parts }), solid = { collide: true, query: true }, o = { $className: 'Folder' };
  { const p = { Be1: cyl(O, 10, 0.8, [0, 0.4, 0], DA_TOI, 'Cobblestone'), Be2: cyl(O, 7.6, 0.8, [0, 1.2, 0], DA, 'Slate') };
    for (const s of [-1, 1]) { const k = s < 0 ? 'Trai' : 'Phai'; p['Cot' + k] = part(O, [1.7, 9.4, 1.9], [s * 2.7, 6, 0], DA, 'Slate'); p['ChanCot' + k] = part(O, [2.3, 1.2, 2.5], [s * 2.7, 2.1, 0], DA_TOI, 'Cobblestone', NHO); p['Mai' + k] = part(O, [3.4, 1.9, 4], [s * 2.05, 12.55, 0], SAT_TOI, 'Slate', { ...N, ...W, rot: [0, -s * 90, 0] }); p['Mai' + k].$properties.Size = [4, 1.9, 4.1]; p['ThanCot' + k] = ember(O, [0.3, 3.2, 0.12], [s * 2.7, 6, -0.98]); }
    Object.assign(p, { DamNgang: part(O, [7.6, 1.2, 2.4], [0, 11, 0], DA_TOI, 'Slate'), Mong: lp([0.5, 0.9, 0.5], [0, 10, 0], SAT_TOI, 'Metal'), VaiChuong: lcy(1.7, 0.9, [0, 9.3, 0], DONG, 'CorrodedMetal'), ThanChuong: lcy(2.4, 1.5, [0, 8.2, 0], DONG, 'CorrodedMetal'), LoeChuong: lcy(3.1, 0.6, [0, 7.2, 0], DONG, 'CorrodedMetal'), QuaLac: ball(0.8, [0, 6.8, 0], SAT_TOI, 'Metal'),
      BatThan: cyl(O, 3, 1.2, [0, 2.2, 0], SAT_TOI, 'CorrodedMetal'), Than: ember(O, [0.4, 2.4, 2.4], [0, 2.75, 0], { ...CY, rot: [0, 0, 90], den: 60, sang: 2.6, lua: 4 }), DinhLua: ember(O, [0.9, 1.3, 0.9], [0, 13.6, 0], { rot: [0, 45, 0] }) }); o.TruChuong = model('Tru', p); }
  o.Ruong = model('Ruong', { Day: part(O, [4.2, 1.9, 2.6], [0, 1.05, 0], SAT_TOI, 'CorrodedMetal'), Chan: part(O, [4.5, 0.3, 2.9], [0, 0.15, 0], SAT, 'Metal', NHO), DaiTrai: lp([0.4, 1.95, 2.75], [-1.3, 1.05, 0], SAT, 'Metal'), DaiPhai: lp([0.4, 1.95, 2.75], [1.3, 1.05, 0], SAT, 'Metal'), LongRuong: ember(O, [3.7, 0.12, 2.1], [0, 1.98, 0]),
    Nap: limb([0, 2, 1.3], { TamNap: lp([4.3, 0.5, 2.7], [0, 2.3, 0], SAT_TOI, 'CorrodedMetal'), LungNap: lp([4.2, 0.5, 1.7], [0, 2.75, 0], SAT_TOI, 'CorrodedMetal'), DaiNapTrai: lp([0.42, 1.1, 2.8], [-1.3, 2.56, 0], SAT, 'Metal'), DaiNapPhai: lp([0.42, 1.1, 2.8], [1.3, 2.56, 0], SAT, 'Metal'), O_Khoa: lp([0.8, 0.9, 0.2], [0, 2.1, -1.42], DONG, 'CorrodedMetal') }) });
  o.TuiSang = model('Tui', { Tui: ball(1.5, [0, 0.72, 0], [96, 74, 52], 'Fabric'), CoTui: lcy(0.7, 0.4, [0, 1.5, 0], [96, 74, 52], 'Fabric'), DayBuoc: lcy(0.85, 0.16, [0, 1.42, 0], DONG, 'Metal'), Sang: ember(O, [0.6, 0.6, 0.6], [0, 1.9, 0], { shape: 'Ball', den: 14, sang: 1.6 }), Quang: part(O, [0.08, 3, 3], [0, 0.1, 0], THAN_HONG, 'Neon', { nho: 1, ...CY, rot: [0, 0, 90], tr: 0.6 }) });
  o.DoRoi = model('Roi', { BocVai: lp([0.8, 0.7, 2.4], [0, 1.2, 0.2], VAI_XAM, 'Fabric'), DayBuoc: lp([0.9, 0.8, 0.25], [0, 1.2, 0.5], GO_DAM, 'Fabric'), Chan: lp([1.5, 0.3, 0.25], [0, 1.2, -1.1], DONG, 'CorrodedMetal'), Chuoi: lp([0.25, 0.25, 0.9], [0, 1.2, -1.6], GO_DAM, 'Wood'), VongSang: { ...cyl(O, 2.6, 0.12, [0, 0.1, 0], THAN_HONG, 'Neon', { nho: 1, tr: 0.45 }), Den: light(12, 1.2) } }); // game tự cho lơ lửng, xoay và thêm cột sáng
  { const w = 20, d = 26, h = 11, p = { NenNha: part(O, [w, 0.4, d], [0, 0.02, 0], DA_TOI, 'Slate', NHO), Lung: part(O, [w, h, 1.4], [0, h / 2, d / 2 - 0.7], DA_TOI, 'Cobblestone'), Lanh: part(O, [8, 2, 1.4], [0, h - 1, -d / 2 + 0.7], DA, 'Slate') }, rh = 11, a = Math.atan2(rh, w / 2), L = Math.hypot(rh, w / 2) + 1.6;
    for (const s of [-1, 1]) { const k = s < 0 ? 'Trai' : 'Phai'; p['Hong' + k] = part(O, [1.4, h, d - 2.8], [s * (w / 2 - 0.7), h / 2, 0], DA_TOI, 'Cobblestone'); p['Truoc' + k] = part(O, [6, h, 1.4], [s * 7, h / 2, -d / 2 + 0.7], DA_TOI, 'Cobblestone'); p['OpGoc' + k] = part(O, [2.6, h - 1.5, 2.6], [s * (w / 2), (h - 1.5) / 2, -d / 2], DA, 'Slate');
      p['HoiTruoc' + k] = part(O, [1.3, rh, w / 2], [s * w / 4, h + rh / 2, -d / 2 + 0.7], DA_TOI, 'Cobblestone', { ...W, rot: [0, -s * 90, 0] }); p['HoiSau' + k] = part(O, [1.3, rh, w / 2], [s * w / 4, h + rh / 2, d / 2 - 0.7], DA_TOI, 'Cobblestone', { ...W, rot: [0, -s * 90, 0] });
      p['Mai' + k] = part(O, [L, 0.8, d + 2], [s * (w / 4 + Math.cos(a) * 0.8 + Math.sin(a) * 0.4), h + rh / 2 - Math.sin(a) * 0.8 + Math.cos(a) * 0.4, 0], SAT_TOI, 'Slate', { rot: [0, 0, -s * a / D], query: false }); p['KheHong' + k] = part(O, [0.2, 6, 1.6], [s * (w / 2 + 0.05), 6, 2], TOI, 'Slate', NHO);
      p['Ghe' + k] = part(O, [5.4, 1.6, 1.6], [s * 5, 0.8, -3], GO, 'WoodPlanks'); p['Nen' + k] = part(O, [0.5, 1.2, 0.5], [s * 2, 4.3, 8.6], XUONG, 'SmoothPlastic', NHO); p['LuaNen' + k] = ember(O, [0.3, 0.5, 0.3], [s * 2, 5.15, 8.6]); }
    Object.assign(p, { DonNoc: part(O, [1.2, 1.2, d + 2.6], [0, h + rh + 0.6, 0], DA, 'Slate', N), ThapChuong: part(O, [4.4, 1.2, 4.4], [0, h + rh + 1.8, -9], DA, 'Slate', N), ChopThap: part(O, [3, 5, 3], [0, h + rh + 4.6, -9], SAT_TOI, 'Slate', { ...N, rot: [0, 45, 0] }), CuaSoTron: ember(O, [0.3, 3.6, 3.6], [0, 15.4, -d / 2 - 0.1], { ...CY, rot: [0, 90, 0] }), NanDoc: part(O, [0.4, 3.8, 0.3], [0, 15.4, -d / 2 - 0.3], SAT_TOI, 'Metal', NHO), NanNgang: part(O, [3.8, 0.4, 0.34], [0, 15.4, -d / 2 - 0.3], SAT_TOI, 'Metal', NHO),
      BucTho: part(O, [10, 0.6, 6], [0, 0.3, 9], DA, 'Slate'), BanTho: part(O, [6, 3, 2.4], [0, 2.1, 8.8], DA_SANG, 'Slate'), KhanBan: part(O, [2, 3.1, 2.6], [0, 2.12, 8.8], VAI, 'Fabric', NHO), BinhThieng: ember(O, [1, 1.3, 1], [0, 4.35, 8.8], { shape: 'Block', den: 26, sang: 1.8 }), TranhSau: part(O, [5, 6, 0.3], [0, 7.6, 11.5], VAI, 'Fabric', NHO) });
    o.NhaNguyen = model('Nha', p); }
  return o; });
