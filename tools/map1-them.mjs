// Chi tiết bổ sung Map 1: mái tháp canh, doanh trại, cầu thang lớn, nền sân tháp, đèn ngoài thành. Gọi từ tools/tao-map1.mjs.
const NGOI = [60, 50, 46], NGOI2 = [48, 40, 38], DA = [[88, 84, 80], [78, 75, 73], [96, 91, 85]], TOI = [54, 51, 52], GO = [70, 50, 38], GO_TOI = [48, 36, 29], VUA = [150, 138, 116], THAN = [38, 34, 34], AM = [255, 182, 92], DEN = [18, 16, 18];
const KINH = [[26, 40, 78], [84, 50, 16], [76, 18, 20], [24, 54, 56]], O = { va: false, bong: false, deu: true }, OB = { va: false, deu: true };
const chop8 = (f, w, h, y, c, m = 'Slate') => { f.chop(w, h, w, [0, y, 0], c, m, OB); f.__45.chop(w, h, w, [0, y, 0], c, m, OB); };

// mái nhọn tám cạnh: diềm xoè, các vành ngói, cửa sổ mái có đèn, cột thu lôi
export function maiThap(F, x, z, d, c, h) {
  const f = F(x, 0, z); f.__45 = F(x, 0, z, 45); const w = d - 1;
  f.cy(d - 5, 11, [0, c + 8.5, 0], DA[1], 'Slate', { deu: true }); f.cy(d + 2, 1.2, [0, c + 13.4, 0], GO_TOI, 'Wood', OB);
  chop8(f, w + 5, h * 0.42, c + 13.8, NGOI2); chop8(f, w - 3, h, c + 14.2, NGOI);
  for (const t of [0.22, 0.4, 0.58, 0.76]) f.cy((w - 3) * (1 - t) * 1.05, 0.9, [0, c + 14.2 + h * t, 0], NGOI2, 'Slate', O);
  for (let i = 0; i < 4; i++) { const g = F(x, 0, z, i * 90), q = w * 0.36, y = c + 15 + h * 0.12; g.b([4.4, 6.4, 6], [0, y + 3.2, -q], DA[0], 'Slate', [], OB); g.mai(6.4, 4.4, 7.6, [0, y + 6.4, -q], NGOI2, 'Slate', OB); g.cua(1.8, 3.4, [0, y + 1.2, -q - 3], i % 2 ? AM : DEN, { sang: i % 2 ? 0.55 : 0 }); }
  f.b([0.7, 12, 0.7], [0, c + 18 + h, 0], THAN, 'Metal', [], O); f.ball(2, [0, c + 14.6 + h, 0], THAN, 'Metal', O); f.b([4.4, 2.6, 0.25], [2.4, c + 22 + h, 0], [96, 28, 32], 'Fabric', [], O);
}

// doanh trại dài: chân đá, khung gỗ trát vữa, mái có vành ngói, ba cửa sổ mái, hiên cửa. g: mặt trước là -x
export function doanhTrai(F, g, yaw, L, lights, phong) {
  g.b([20, 13, L], [0, 6.5, 0], DA[1], 'Slate', [], { deu: true }); g.b([22, 4.4, L + 2], [0, 2.2, 0], TOI, 'Slate', [], { deu: true }); g.b([22.6, 0.6, L + 2.6], [0, 4.6, 0], DA[2], 'Slate', [], O);
  const n = 10, b = L / n;
  for (const k of [-1, 1]) { const x = k * 10.5; for (let i = 0; i <= n; i++) g.b([1.4, 9, 1.3], [x, 8.9, (i - n / 2) * b * 0.985], GO_TOI, 'Wood', [], OB); for (const y of [5.4, 12.6]) g.b([1.5, 1.1, L + 0.6], [x, y, 0], GO_TOI, 'Wood', [], OB);
    if (k > 0) { g.b([0.5, 6.4, L - 1], [x - 0.35, 9, 0], VUA, 'Concrete', [], O); continue; } // mặt sau sát tường thành
    for (let i = 0; i < n; i++) { const z = (i - n / 2 + 0.5) * b; if (k < 0 && Math.abs(z) < b * 1.01 && n % 2 === 0) continue; g.b([0.5, 6.4, b - 1], [x - k * 0.35, 9, z], VUA, 'Concrete', [], O); if (i % 3 === 1) { g.b([0.7, 3.8, 2.8], [x - k * 0.1, 9.2, z], i % 2 ? AM : [88, 58, 30], 'SmoothPlastic', [], { ...O, sang: i % 2 ? 0.5 : 0 }); g.b([0.9, 3.8, 0.35], [x, 9.2, z], GO_TOI, 'Wood', [], O); g.b([0.9, 0.35, 2.8], [x, 9.2, z], GO_TOI, 'Wood', [], O); g.b([1.4, 0.5, 3.8], [x, 7, z], GO, 'Wood', [], O); } else { const s = i % 2 ? 1 : -1; g.thanh([x, 6, z - s * b * 0.42], [x, 12, z + s * b * 0.42], 0.8, GO_TOI, 'Wood', O); } } }
  g.mai(26, 16, L + 5, [0, 13, 0], NGOI, 'Slate', { deu: true }); g.b([1.8, 1.4, L + 6.4], [0, 29, 0], NGOI2, 'Slate', [], OB);
  for (const k of [-1, 1]) for (let i = 0; i < 6; i++) { const t = i / 6; g.b([1.5, 0.5, L + 5.6], [k * 13 * (1 - t) - k * 0.5, 13.3 + 16 * t, 0], i % 2 ? NGOI2 : [70, 57, 51], 'Slate', [0, 0, -k * 51], O); }
  for (const e of [-1, 1]) { for (const k of [-1, 1]) g.thanh([k * 13.2, 12.8, e * (L / 2 + 2.6)], [0, 29.4, e * (L / 2 + 2.6)], 1.2, GO_TOI, 'Wood', OB); g.b([20, 1, 1.4], [0, 13, e * (L / 2 + 0.4)], GO_TOI, 'Wood', [], OB); g.b([1.2, 15, 1.2], [0, 20, e * (L / 2 + 0.4)], GO_TOI, 'Wood', [], OB); }
  for (const z of [-L * 0.3, L * 0.3]) { g.b([4, 15, 4], [4.5, 25, z], DA[0], 'Slate', [], OB); g.b([5, 1.4, 5], [4.5, 32.6, z], TOI, 'Slate', [], OB); for (const u of [-1, 1]) g.cy(1.3, 2.4, [4.5 + u, 34.4, z], [92, 58, 44], 'Slate', O); }
  for (const z of [-L * 0.32, 0, L * 0.32]) { const h = F(...g.at([-7.4, 0, z]), yaw + 90); h.b([6.4, 6.4, 8], [0, 18.4, 0], DA[0], 'Slate', [], OB); h.mai(9, 5.6, 10, [0, 21.6, 0], NGOI2, 'Slate', OB); h.cua(2.4, 3.2, [0, 16.8, -4], AM, { sang: 0.5 }); h.khung(2.4, 3.2, [0, 16.8, -4], GO_TOI, 0.6); }
  const h = F(...g.at([-10.4, 0, 0]), yaw + 90); h.cua(6.4, 7.6, [0, 0.4, -0.9], [44, 30, 22]); h.khung(6.4, 7.6, [0, 0.4, -1], DA[2], 1.3); h.b([0.5, 10, 0.4], [0, 5.4, -1.4], THAN, 'Metal', [], O); for (const y of [3, 6.6]) h.b([6, 0.5, 0.4], [0, y, -1.4], THAN, 'Metal', [], O);
  for (const k of [-1, 1]) { h.b([1.1, 11, 1.1], [k * 6.6, 5.5, -7], GO_TOI, 'Wood', [], OB); h.thanh([k * 6.6, 8.4, -7], [k * 3.6, 11.4, -7], 0.7, GO, 'Wood', O); h.b([2.6, 9, 0.3], [k * 9.6, 8, -1.2], [112, 26, 30], 'Fabric', [], O); h.b([0.5, 8, 0.34], [k * 9.6, 8, -1.25], [150, 116, 58], 'Fabric', [], O); } h.mai(17, 5.4, 9, [0, 11.2, -4], NGOI2, 'Slate', OB); lights.push({ p: phong(h.at([0, 8.6, -7])), k: 26, c: [1, 0.68, 0.36] });
}

// cầu thang lớn: gờ bậc, lan can, hai hiệp sĩ gác chân thang
export function cauThang(F, Y) {
  const f = F(0, 0, 0); for (let i = 0; i < 13; i++) f.b([34.4, 0.5, 0.9], [0, Y - i * 2 + 0.2, 124.8 + i * 4.46], i % 2 ? DA[2] : [106, 99, 90], 'Slate', [], O);
  for (const k of [-1, 1]) { f.thanh([k * 20, Y + 4.5, 118.5], [k * 20, 1.4, 177], 1.3, DA[2], 'Slate', OB); f.b([5.8, 1, 5], [k * 20, Y + 4.6, 117], DA[2], 'Slate', [], OB);
    f.b([11, 3, 11], [k * 22, 1.5, 182], TOI, 'Slate', [], { deu: true }); f.b([9, 6, 9], [k * 22, 6, 182], DA[1], 'Slate', [], { deu: true }); f.b([10, 1.1, 10], [k * 22, 9.4, 182], DA[2], 'Slate', [], OB); for (const s of [-1, 1]) f.b([3.4, 3.4, 0.6], [k * 22, 6, 182 + s * 4.4], TOI, 'Slate', [0, 0, 45], O);
    F(k * 22, 0, 182, 180).tuong([0, 9.9, 0], 1.35); f.luoi('chaulua', [k * 31, 0, 184], 0, 1.4); f.lua([k * 31, 0.9, 184], 1.4); }
}
// nền sân tháp: hai vành đá và các tia lát, mỏng nên không vấp
export function nenSan(F, Y) {
  const f = F(0, 0, 0), T = [62, 57, 57], S = [[86, 80, 77], [94, 87, 82]], y = Y + 0.7; for (const [d, c, m, i] of [[206, T, 'Slate', 1], [199, S[0], 'Cobblestone', 2], [128, T, 'Slate', 3], [122, S[1], 'Cobblestone', 4]]) f.cy(d, 0.1, [0, y + i * 0.06 - 0.03, 0], c, m, O);
  for (let i = 0; i < 16; i++) { const g = F(0, 0, 0, i * 22.5 + 11.25); g.b([1.8, 0.1, 35.5], [0, y + 0.13, -81.8], T, 'Slate', [], O); g.b([5, 0.1, 5], [0, y + 0.16, -81.8], [104, 90, 72], 'Slate', [0, 45, 0], O); }
}
// kính màu cho nhà nguyện mô hình cỡ 1.06
export function kinhNha(F, f, yaw) {
  for (const k of [-1, 1]) {
    for (const z of [-9.7, 5.7]) { const g = F(...f.at([k * 10.35, 0, z]), yaw - k * 90);
      for (let i = 0; i < 6; i++) g.b([2.2, 2, 0.3], [i % 2 ? 1.13 : -1.13, 5.5 + (i >> 1) * 2.05, 0], KINH[(i * 3 + (i >> 1)) & 3], 'Neon', [], O); g.b([3.2, 3.2, 0.26], [0, 10.6, 0.02], KINH[0], 'Neon', [0, 0, 45], O); // kính đầy khung
      g.b([0.25, 8.2, 0.5], [0, 8.6, 0], THAN, 'Metal', [], O); for (const y of [6.5, 8.6, 10.6]) g.b([4.5, 0.2, 0.46], [0, y, 0], THAN, 'Metal', [], O);
      for (const e of [-1, 1]) { g.b([1.7, 6.8, 0.9], [e * 3.05, 7.6, 0], DA[2], 'Slate', [], O); g.thanh([e * 3.2, 10.6, 0], [0, 13.8, 0], 1.3, DA[2], 'Slate', O); } g.b([1.3, 1.3, 1.36], [0, 13.8, 0], DA[2], 'Slate', [0, 0, 45], O); g.b([7.2, 0.7, 1.4], [0, 4.1, 0], DA[2], 'Slate', [], O); } // má và vòm đá che khe hở của mô hình
    const h = F(...f.at([k * 11.2, 0, -2]), yaw); h.b([2.8, 15, 3.4], [0, 7.5, 0], DA[0], 'Slate', [], { deu: true, bong: false }); h.b([3.3, 0.7, 3.9], [0, 15.2, 0], DA[2], 'Slate', [], O); h.b([3.4, 2.2, 4], [0, 1.1, 0], TOI, 'Slate', [], O); // trụ ốp che vệt đen
  }
}
// chậu lửa quanh sân boss, đèn trong làng cháy: chỗ này trước tối quá không nhìn ra đồ
export function denNgoai(F, SB, lang, lights) {
  for (const [x, z] of SB) for (let i = 0; i < 4; i++) { const a = (i * 90 + 20) * Math.PI / 180, f = F(x + Math.cos(a) * 88, 0, z + Math.sin(a) * 88); f.luoi('chaulua', [0, -0.2, 0], 0, 1.7); f.lua([0, 1, 0], 2); lights.at(-1).sang = 2.6; }
  for (const [x, z] of SB) for (let i = 0; i < 4; i++) { const a = (i * 120 + 50) * Math.PI / 180, q = i < 3 ? 48 : 0; lights.push({ p: F(x, 0, z).at([Math.cos(a) * q, 20, Math.sin(a) * q]), k: 34, c: [0.95, 0.68, 0.46], sang: 1.5 }); } // sáng lòng sân để thấy đòn của boss
  for (const [u, v] of [[22, 20], [-24, 16], [6, -26]]) { const f = F(lang[0] + u, 0, lang[1] + v, u * 7); f.luoi('cotden', [0, 0, 0], 0, 1.05); lights.push({ p: f.at([0, 10, -1.5]), k: 34, c: [1, 0.68, 0.36], sang: 1.5 }); }
  for (let i = 0; i < 5; i++) { const a = (i * 72 + 10) * Math.PI / 180, f = F(lang[0] + Math.cos(a) * 62, 0, lang[1] + Math.sin(a) * 62); f.luoi('chaulua', [0, -0.2, 0], 0, 1.3); f.lua([0, 0.8, 0], 1.6); lights.at(-1).k = 26; lights.at(-1).sang = 1; } // vòng lửa ngoài làng: soi mặt khuất nắng
}
