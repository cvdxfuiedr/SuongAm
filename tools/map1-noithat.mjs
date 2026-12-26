// Nội thất thánh đường Map 1: sảnh dưới tháp chuông + gian thờ phía sau. Gọi từ tools/tao-map1.mjs khi K = 1.5.
// Mọi số theo khung nhỏ (chưa nhân K), gốc ở mặt sân tháp. Đồ trang trí đều đi xuyên qua được để không kẹt lúc đánh nhau.
const DA = [[86, 80, 78], [78, 73, 72], [94, 87, 82]], GO_DA = [72, 68, 66], TOI = [50, 47, 47], VANG = [150, 116, 58], SAT = [40, 38, 38], GO = [66, 46, 34], DO = [112, 26, 30], NEN = [206, 190, 156], LUA = [226, 104, 26];
const KINH = [[26, 40, 78], [84, 50, 16], [76, 18, 20], [24, 54, 56]], O = { va: false, bong: false, deu: true }, OB = { va: false, deu: true };
export function noiThat({ F, AN, r, pick, phong, lights, y0 }) {
  const f = F(0, y0, 0), den = (p, k, c, lua) => lights.push({ p: phong(f.at(p)), k, c, sang: 0.3, ...(lua ? { lua } : {}) }), AM = [1, 0.74, 0.48], LANH = [0.55, 0.7, 1];
  const vom = (R, y, h, n) => { const c = (h * h - R * R) / (2 * R), B = R + c, m = Math.acos(c / B); return Array.from({ length: n + 1 }, (_, i) => { const a = m * i / n; return [B * Math.cos(a) - c, y + B * Math.sin(a)]; }); }; // nửa cung nhọn từ chân (R, y) tới đỉnh (0, y + h)
  const cot = (x, z, h, w = 1.7) => { f.b([w * 2.1, 1.2, w * 2.1], [x, 0.6, z], TOI, 'Slate', [], OB); f.b([w * 1.7, 1, w * 1.7], [x, 1.7, z], GO_DA, 'Slate', [0, 45, 0], O); for (const a of [0, 45]) f.b([w, h - 2, w], [x, 1 + h / 2, z], DA[0], 'Slate', [0, a, 0], OB); f.b([w * 1.5, 0.6, w * 1.5], [x, h * 0.55, z], GO_DA, 'Slate', [0, 45, 0], O); f.b([w * 1.6, 1, w * 1.6], [x, h - 0.6, z], GO_DA, 'Slate', [0, 45, 0], O); f.b([w * 2.1, 0.9, w * 2.1], [x, h + 0.3, z], DA[2], 'Slate', [], O); };
  const nen = (p, h = 1, xa) => { f.cy(0.36, h, [p[0], p[1] + h / 2, p[2]], NEN, 'SmoothPlastic', O); if (!xa) f.ball(0.24, [p[0], p[1] + h + 0.17, p[2]], LUA, 'Neon', O); f.b([0.1, 0.32, 0.1], [p[0], p[1] + h + 0.32, p[2]], LUA, 'Neon', [4, 45, 4], O); };
  const gia = (x, z, sang) => { f.b([2, 0.3, 2], [x, 0.4, z], SAT, 'Metal', [0, 45, 0], O); f.b([0.35, 7, 0.35], [x, 3.8, z], SAT, 'Metal', [], { ...O, va: true }); for (const y of [5, 7.2]) f.b([y > 6 ? 2.4 : 4, 0.25, 0.4], [x, y, z], SAT, 'Metal', [], O); for (const [u, y] of [[-1.8, 5.1], [1.8, 5.1], [-1, 7.3], [1, 7.3], [0, 7.4]]) nen([x + u, y, z], 0.9); if (sang) den([x, 9, z], 17, AM); };
  const chum = (z, y, R, tran) => { const P = Array.from({ length: 8 }, (_, i) => [Math.cos(i * Math.PI / 4) * R, y, z + Math.sin(i * Math.PI / 4) * R]); P.forEach((p, i) => { f.thanh(p, P[(i + 1) % 8], 0.35, SAT, 'Metal', O); nen([p[0], y + 0.2, p[2]], 0.9, true); if (i % 2) f.thanh(p, [0, y + 4, z], 0.16, SAT, 'Metal', O); }); f.b([0.2, tran - y - 4, 0.2], [0, (tran + y + 4) / 2, z], SAT, 'Metal', [], O); den([0, y - 1.5, z], 26, AM); };
  const co = (x, y, z, w, h, yaw) => { const g = F(...f.at([x, 0, z]), yaw); g.b([w, h, 0.2], [0, y - h / 2, 0], DO, 'Fabric', [], O); g.b([w * 0.16, h * 0.9, 0.24], [0, y - h * 0.47, 0], VANG, 'Fabric', [], O); g.b([w * 0.4, w * 0.4, 0.26], [0, y - h * 0.3, 0], VANG, 'Fabric', [0, 0, 45], O); g.b([w * 0.2, w * 0.2, 0.3], [0, y - h * 0.3, 0], DO, 'Fabric', [0, 0, 45], O); for (const k of [-1, 1]) g.w([0.2, r(1.5, 3), w / 2], [k * w / 4, y - h - 1, 0], DO, 'Fabric', [180, k * 90, 0], O); g.b([w + 1, 0.4, 0.4], [0, y, 0], SAT, 'Metal', [], O); };
  // cửa sổ kính màu trên tường: mặt kính hướng -z của khung g
  const kinh = (x, z, yaw, w, h, y = 5) => { const g = F(...f.at([x, 0, z]), yaw), n = Math.max(3, Math.round(h / 3)); for (const k of [-1, 1]) for (let i = 0; i < n; i++) g.b([w / 2 - 0.2, h / n - 0.2, 0.3], [k * w / 4, y + h / n * (i + 0.5), -0.1], KINH[(i * 2 + (k > 0 ? 1 : 0) + Math.round(z)) & 3], 'Neon', [], O); for (let i = 0; i < n; i++) for (const k of [-1, 1]) g.b([Math.hypot(w, h / n) - 0.3, 0.14, 0.2], [0, y + h / n * (i + 0.5), -0.28], SAT, 'Metal', [0, 0, k * Math.atan2(h / n, w) * 180 / Math.PI], O); g.b([w * 0.68, w * 0.68, 0.28], [0, y + h, -0.08], KINH[0], 'Neon', [0, 0, 45], O); for (const k of [-1, 1]) { g.b([0.7, h, 0.9], [k * (w / 2 + 0.3), y + h / 2, -0.3], GO_DA, 'Slate', [], O); g.b([w * 0.707 + 1, 0.7, 0.9], [k * (w / 4 + 0.25), y + h + w / 4 + 0.25, -0.3], GO_DA, 'Slate', [0, 0, -k * 45], O); } g.b([w + 2, 0.8, 1.4], [0, y - 0.4, -0.5], GO_DA, 'Slate', [], O); };

  // ===== vỏ: tường trong thấy được và chặn người; khối ẩn lấp phần còn lại tới mặt ngoài mô hình =====
  const T1 = -5, T2 = -31, N1 = -42, N2 = -102, CT = 40, W = 13.6, G = 13.5, C = 6; // sảnh z T2..T1, gian thờ z N2..N1, C = nửa bề rộng cửa
  const tuong = (s, p) => f.b(s, p, pick(DA), 'Slate', [], { deu: true, bong: true });
  for (const k of [-1, 1]) { tuong([2, CT, 28], [k * (W + 1), CT / 2, -18]); f.b([7, 52, 46], [k * 19.2, 26, -18], TOI, 'Slate', [], AN);
    for (const [z, d] of [[T1 + 1, 2], [T2 - 1, 2]]) tuong([W - C, CT, d], [k * (C + (W - C) / 2), CT / 2, z]);
    f.b([17, 52, 8], [k * (C + 8.5), 26, 1.1], TOI, 'Slate', [], AN); f.b([1.4, 26, 10.6], [k * (C + 0.7), 13, 2.1], GO_DA, 'Slate'); // hốc cửa trước
    tuong([1.4, 26, 9.2], [k * (C + 0.7), 13, -37.5]); f.b([15, 52, 8.6], [k * 15.4, 26, -37.3], TOI, 'Slate', [], AN); // lối nối hai gian
    tuong([2, 23, 62], [k * (G + 1), 11.5, -73]); f.b([5, 34, 64], [k * 18, 17, -73], TOI, 'Slate', [], AN); tuong([G - C, 38, 1], [k * (C + (G - C) / 2), 19, N1 - 3.1]); f.b([1.4, 26, 3], [k * (C + 0.7), 13, N1 - 1.5], GO_DA, 'Slate'); f.b([0.9, 22, 0.9], [k * (C + 0.4), 11, N1 - 3.9], GO_DA, 'Slate', [], O); }
  for (const z of [T1 + 1, T2 - 1]) tuong([C * 2, CT - 22, 2], [0, 22 + (CT - 22) / 2, z]); tuong([C * 2, 16, 1], [0, 30, N1 - 3.1]); tuong([G * 2, 38, 2], [0, 19, N2 - 1]); f.b([34, 34, 5], [0, 17, -105.5], TOI, 'Slate', [], AN);
  f.b([C * 2 + 2.8, 1.2, 10], [0, 24.6, 2.1], GO_DA, 'Slate'); f.b([C * 2 + 2.8, 1.2, 9.6], [0, 24.6, -37.3], GO_DA, 'Slate');
  tuong([W * 2 + 3, 1.6, 34], [0, CT + 0.8, -18]); f.b([46, 10, 46], [0, 47, -18], TOI, 'Slate', [], AN); // trần sảnh, đỡ tầng trên
  for (const z of [T1 + 2.2, T2 - 2.2, N1 - 3.9]) for (const k of [-1, 1]) f.b([C * 1.414 + 1.6, 1.3, 0.9], [k * (C / 2 + 0.3), 20.5, z], GO_DA, 'Slate', [0, 0, -k * 40], O); // vòm nhọn trên cửa
  // màn sương vàng nhạt ở cửa: che cánh cửa của mô hình, đi xuyên qua
  for (const [z, t] of [[6.9, 0.35], [7.5, 0.6]]) { f.b([11.6, 23, 0.2], [0, 11.6, z], [34, 25, 17], 'Neon', [], { ...O, tr: t, ten: 'ManCua' }); } for (const z of [T1 - 0.2, T2 + 0.5, N1 - 2.9]) { f.b([11.8, 21.6, 0.3], [0, 10.9, z], [34, 25, 17], 'Neon', [], { ...O, tr: 0.3, ten: 'ManCua' }); } den([0, 10, 10], 14, [1, 0.84, 0.55]); den([0, 9, T2 + 4], 10, [1, 0.84, 0.55]); den([0, 9, N1 - 4], 10, [1, 0.84, 0.55]);

  for (const k of [-1, 1]) for (const [z, w] of [[-54, 11], [-66, 11], [-78, 11], [-90, 11]]) { f.luoi('mangda', [k * (G - 0.02), 0.3, z], k * 90, [w, 4.4, 0.5], { bong: false }); f.luoi('mangda', [k * (G - 0.02), 18.4, z], k * 90, [w, 3.6, 0.5], { bong: false }); }
  for (const k of [-1, 1]) for (const z of [-11.5, -24.5]) f.luoi('mangda', [k * (W - 0.02), 0.3, z], k * 90, [12.6, 12, 0.6], { bong: false });

  // ===== nền: gạch ô cờ, thảm =====
  f.b([W * 2, 0.3, 26], [0, 0.15, -18], TOI, 'Marble', [], O); f.b([G * 2, 0.3, 60], [0, 0.15, -72], TOI, 'Marble', [], O); f.b([C * 2, 0.3, 11.2], [0, 0.13, -36.6], TOI, 'Marble', [], O); f.b([C * 2, 0.3, 13], [0, 0.13, 1.5], TOI, 'Marble', [], O);
  for (let i = 0; i < 6; i++) for (let j = 0; j < 13; j++) if ((i + j) % 2 && (i + j * 7) % 11) f.b([4.3, 0.2, 4.3], [(i - 2.5) * 4.5, 0.26, -44.4 - j * 4.6], pick([[92, 86, 78], [84, 78, 72], [98, 91, 82]]), 'Marble', [0, r(-0.8, 0.8), 0], O);
  for (let i = 0; i < 6; i++) for (let j = 0; j < 6; j++) if ((i + j) % 2) f.b([4.2, 0.2, 4.1], [(i - 2.5) * 4.5, 0.26, -7.2 - j * 4.3], pick([[92, 86, 78], [84, 78, 72]]), 'Marble', [], O);
  for (const [z, d] of [[-16, 38], [-68, 50]]) { f.b([6, 0.12, d], [0, 0.44, z], DO, 'Fabric', [], O); for (const k of [-1, 1]) f.b([0.4, 0.14, d], [k * 2.6, 0.45, z], VANG, 'Fabric', [], O); }

  // ===== gian thờ: cột, vòm, kính màu =====
  const cz = [-48, -60, -72, -84, -96], V = vom(12.6, 21.6, 14, 4), VT = vom(14.4, 22.6, 15, 4);
  for (const z of cz) for (const k of [-1, 1]) { cot(k * 12.2, z, 21); for (let i = 0; i < 4; i++) f.thanh([k * V[i][0], V[i][1], z], [k * V[i + 1][0], V[i + 1][1], z], 1.1, GO_DA, 'Slate', O); }
  for (let b = 0; b < 4; b++) { const z0 = cz[b], z1 = cz[b + 1]; for (const k of [-1, 1]) for (const [u, v] of [[z0, z1], [z1, z0]]) { const q = i => [k * V[i][0], V[i][1] - 0.1, u + (v - u) / 2 * (1 - V[i][0] / V[0][0])]; for (const [i, j] of [[0, 1], [1, 2], [2, 4]]) f.thanh(q(i), q(j), 0.6, DA[0], 'Slate', O); } f.b([2, 1.4, 2], [0, 35, (z0 + z1) / 2], VANG, 'Metal', [0, 45, 0], O);
    for (const k of [-1, 1]) { kinh(k * (G - 0.1), (z0 + z1) / 2, k * 90, 4.6, 11); if ((b + (k > 0 ? 1 : 0)) % 2) den([k * 10, 12, (z0 + z1) / 2], 15, LANH); f.b([0.6, 0.8, 9], [k * (G - 0.3), 3.2, (z0 + z1) / 2], GO_DA, 'Slate', [], O); } }
  for (const k of [-1, 1]) for (let i = 0; i < 4; i++) { const a = [k * VT[i][0], VT[i][1], N1], c = [k * VT[i + 1][0], VT[i + 1][1], N1], L = Math.hypot(c[0] - a[0], c[1] - a[1]); f.b([L + 0.5, 1, 62], [(a[0] + c[0]) / 2, (a[1] + c[1]) / 2, -73], DA[i % 3], 'Slate', [0, 0, Math.atan2(c[1] - a[1], c[0] - a[0]) * 180 / Math.PI], OB); }
  chum(-56, 17, 4.2, 35); chum(-78, 17, 4.2, 35);
  // ghế dài: hàng còn nguyên, hàng đổ
  for (let i = 0; i < 6; i++) for (const k of [-1, 1]) { const do_ = (i * 3 + (k > 0 ? 1 : 0)) % 5 === 0, x = k * (do_ ? 8 : 7.2), z = -50 - i * 5.4, g = F(...f.at([x, do_ ? 0.6 : 0, z]), do_ ? r(-35, 35) : r(-3, 3)), t = do_ ? [0, 0, k * 14] : []; g.b([6.4, 0.45, 1.9], [0, 2, 0], GO, 'WoodPlanks', t, O); g.b([6.4, 2.6, 0.35], [0, 3.4, 1], GO, 'WoodPlanks', [t[0] || 6, 0, t[2] || 0], { ...O, va: true }); for (const e of [-1, 1]) { g.b([0.45, 4.8, 2.4], [e * 3.2, 2.4 + (do_ ? e * k * 0.8 : 0), 0.2], [50, 34, 26], 'Wood', t, { ...O, va: true }); g.b([0.7, 0.7, 0.7], [e * 3.2, 5 + (do_ ? e * k * 0.8 : 0), 0.2], [50, 34, 26], 'Wood', [45, 0, 45], O); } }
  for (const [x, z, s] of [[-9.6, -54, 1], [9.6, -66, 1], [-9.6, -78, 0], [9.6, -90, 0], [-4.6, -86, 1], [4.6, -86, 1]]) gia(x, z, s);

  // ===== bệ thờ: chuông câm nứt, bàn thờ, hai tượng gác, cửa hoa hồng =====
  for (let i = 0; i < 3; i++) f.b([24 - i * 3, 0.8, 15 - i * 2.2], [0, 0.6 + i * 0.8, -94.4 - i * 1.1], pick(DA), 'Slate', [], { deu: true, bong: false }); // bậc thấp, bước lên được
  f.b([9, 2.4, 3], [0, 3.6, -89.6], GO_DA, 'Marble', [], OB); f.b([10, 0.6, 3.8], [0, 5.1, -89.6], DA[2], 'Marble', [], O); f.b([3.4, 0.14, 4], [0, 5.45, -89.6], DO, 'Fabric', [], O); f.b([3.4, 2.8, 0.14], [0, 4, -87.65], DO, 'Fabric', [], O); f.b([0.5, 2, 0.16], [0, 3.9, -87.6], VANG, 'Fabric', [], O); f.b([1.1, 1.1, 0.17], [0, 4.1, -87.6], VANG, 'Fabric', [0, 0, 45], O); for (const x of [-4, -3.2, 3.2, 4]) nen([x, 5.4, -89.6], r(0.8, 1.6));
  { const g = F(...f.at([0, 2.2, -97]), 0, [[0.978, -0.208, 0], [0.208, 0.978, 0], [0, 0, 1]]), M = [84, 62, 34], M2 = [120, 88, 44]; // chuông câm nghiêng, chìm nửa miệng vào bệ, vết nứt phát sáng
    const DK = [[0, 13], [0.5, 12.9], [1.4, 11.7], [2.6, 10.7], [4.2, 9.9], [6, 9.3], [7.8, 8.8], [9, 8.2], [9.9, 7.2], [10.6, 5.6], [11, 3.6], [11.2, 2]], dk = y => { const i = Math.max(1, DK.findIndex(q => q[0] >= y)), [a, b] = [DK[i - 1], DK[i]]; return a[1] + (b[1] - a[1]) * (y - a[0]) / (b[0] - a[0]); };
    for (let y = 0; y < 11.1; y += y < 8.7 ? 0.3 : 0.2) { const h = y < 8.7 ? 0.3 : 0.2; g.cy(dk(Math.min(11.2, y + h / 2)), h + 0.04, [0, y + h / 2, 0], M, 'Metal', O); }
    for (const [y, h] of [[0.5, 0.5], [2.9, 0.26], [3.5, 0.26], [8.4, 0.3]]) g.cy(dk(y) + 0.26, h, [0, y, 0], M2, 'Metal', O); // gờ đúc
    for (const a of [0, 90]) for (const k of [-1, 1]) g.thanh([k * Math.cos(a * Math.PI / 180) * 1.3, 10.9, k * Math.sin(a * Math.PI / 180) * 1.3], [0, 12.9, 0], 0.6, M, 'Metal', O); g.ball(1.1, [0, 12.8, 0], M2, 'Metal', O); // quai
    const nut = (...q) => { for (let i = 1; i < q.length; i++) { const [a, b] = [q[i - 1], q[i]], c = t => { const x = a[0] + (b[0] - a[0]) * t, y = a[1] + (b[1] - a[1]) * t; return [x, y, Math.sqrt((dk(y) / 2) ** 2 - x * x) + 0.06]; }; for (const t of [0, 0.5]) g.thanh(c(t), c(t + 0.5), 0.26, [214, 104, 24], 'Neon', O); } };
    nut([0.6, 9.6], [-0.7, 7.8], [0.5, 6.2], [-0.6, 4.4], [0.8, 2.6], [-0.1, 0.4]); nut([0.5, 6.2], [2, 5.2], [2.5, 4]); nut([-0.6, 4.4], [-2, 3.2]); den([0, 9, -89.6], 22, [1, 0.78, 0.45]); }
  for (const k of [-1, 1]) F(...f.at([k * 9.4, 1.4, -98.4]), 180).tuong([0, 0, 0], 0.95);
  { const g = F(...f.at([0, 0, N2 + 0.2]), 180), vong = (d, h, c, m) => g.b([h, d, d], [0, 24, -h / 2], c, m, [0, 90, 0], { ...O, shape: 'Cylinder' }); vong(15, 0.6, GO_DA, 'Slate'); vong(12.6, 0.9, [92, 50, 14], 'Neon'); vong(4, 1.2, KINH[0], 'Neon'); for (let i = 0; i < 6; i++) g.b([0.5, 13, 0.5], [0, 24, -1.2], TOI, 'Metal', [0, 0, i * 30], O); for (let i = 0; i < 12; i++) { const a = (i * 30 + 15) * Math.PI / 180; g.b([1.5, 1.5, 0.3], [Math.cos(a) * 4.7, 24 + Math.sin(a) * 4.7, -1], KINH[i & 3], 'Neon', [0, 0, i * 30 + 60], O); } den([0, 22, -96], 20, [1, 0.72, 0.4]); }
  for (const k of [-1, 1]) co(k * 9.8, 20, N2 + 0.5, 4, 12, 180);

  // ===== sảnh dưới tháp: quan tài đá, cờ, tượng, đồ tế =====
  for (const x of [-1, 1]) for (const z of [T1 - 2, T2 + 2]) { cot(x * (W - 2), z, 27, 2.1); const c = vom(W - 2, 27.6, 11, 3); for (let i = 0; i < 3; i++) { const q = j => [x * c[j][0], c[j][1], -18 + (z + 18) * c[j][0] / c[0][0]]; f.thanh(q(i), q(i + 1), 1.1, GO_DA, 'Slate', O); } }
  f.b([3, 1.6, 3], [0, 38.4, -18], VANG, 'Metal', [0, 45, 0], O); chum(-18, 20, 5.6, 38);
  for (const y of [13, 29]) { for (const k of [-1, 1]) f.b([0.8, 0.9, 25.8], [k * (W - 0.3), y, -18], GO_DA, 'Slate', [], O); }
  for (const k of [-1, 1]) { kinh(k * (W - 0.1), -18, k * 90, 5.6, 9, 15); co(k * (W - 0.5), 27, -11.4, 3.8, 13, k * 90); co(k * (W - 0.5), 27, -24.6, 3.8, 13, k * 90);
    f.b([4.6, 1, 10], [k * 9.4, 0.5, -18], TOI, 'Slate', [], OB); f.b([3.8, 2.6, 9], [k * 9.4, 2.3, -18], DA[1], 'Marble', [], OB); f.b([4.5, 0.6, 9.8], [k * 9.4, 3.9, -18], GO_DA, 'Marble', [], O); for (let i = -1; i <= 1; i++) f.b([0.3, 1.8, 2.2], [k * 9.4 - k * 1.95, 2.2, -18 + i * 2.9], GO_DA, 'Slate', [45, 0, 0], O); f.luoi('MauTuong', [k * 9.4, 5.2 - 4, -18], 0, [3.5, 8, 3.4], { x: 90 });
    for (const z of [-22.5, -13.5]) for (const u of [-1.6, 1.6]) nen([k * 9.4 + u, 0.9, z], r(0.5, 1.4));
    gia(k * 7.6, -28.4, 1); f.luoi('chaulua', [k * 7.4, 0.2, -8], 0, 1.2); den([k * 7.4, 4.3, -8], 13, [1, 0.55, 0.25], 1); f.luoi('giavukhi', [k * 12, 0.2, -10.4], k * 90, 1); }
  for (const [x, z, s] of [[-11.6, -57, 0.6], [11.4, -78, 0.7], [-11, -90.5, 0.5]]) f.luoi('donatA', [x, -0.2, z], r(0, 360), s);
  f.moc('Ruong', [7, 0.4, -86], { Bac: 3, Kieu: 'laudai' });
}
