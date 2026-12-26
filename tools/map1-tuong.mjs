// Tường thành và vòng cột sân boss của Map 1, gọi từ tools/tao-map1.mjs (truyền đồ nghề qua ctx).
// Số ngẫu nhiên riêng, không đụng chuỗi rnd chung: sửa tường không làm xê dịch nhà, cây ở các mục sau.
const D = Math.PI / 180;
const MT = 'Cobblestone', MD = 'Slate'; // vật liệu thân tường, vật liệu đá đẽo (gờ, trụ, mũ)
const THAN_T = [[73, 72, 72], [68, 67, 69], [77, 75, 73]], GO_DA = [[66, 65, 67], [59, 59, 62], [71, 69, 67]], TOI = [[47, 47, 51], [42, 42, 46]], SANG = [[88, 85, 80], [82, 80, 78]], REU = [[51, 53, 46], [57, 58, 50]];
const tao = s => { const q = () => { s = (s + 0x6D2B79F5) | 0; let t = Math.imul(s ^ (s >>> 15), 1 | s); t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t; return ((t ^ (t >>> 14)) >>> 0) / 4294967296; }; const r = (a, b) => a + q() * (b - a), pick = l => l[Math.floor(q() * l.length)]; return { q, r, pick, mau: l => { const c = pick(l), j = r(0.94, 1.06); return c.map(v => v * j); } }; };
const DAC = { deu: true }, TT = { deu: true, va: false, bong: false }, TB = { deu: true, va: false, bong: true }; // đặc; trang trí không bóng; trang trí có bóng

export function taoTuong(ctx) {
  const { F, DEN, GO_TOI, CO_DO, phong, thangTuong, TC, TD } = ctx, { q, r, pick, mau } = tao(41);
  let dot = 0; // đếm đoạn trên cả map để các đoạn kề nhau không giống nhau
  return function tuong(a, b, ho = [], cao = TC, day = TD, thang) { // cùng cách gọi với bản cũ: ho = quãng trống, thang = dốc lên mặt tường
    const L = Math.hypot(b[0] - a[0], b[1] - a[1]), yaw = Math.atan2(-(b[1] - a[1]), b[0] - a[0]) / D, f = F(a[0], 0, a[1], yaw), N = day / 2; let x = 0;
    const buong = (u, k) => thang && k === thang.k && u > thang.x - 72 && u < thang.x + 11; // phía có dốc: không bày đồ dưới chân
    // khối xuyên qua tường, thò ra cả hai mặt: một khối dùng cho hai bên. lo = thò mỗi bên
    const xuyen = (w, h, u, y, lo, c, m, xoay = 0, o = TT) => f.b([w, h, day + lo * 2], [u, y, 0], c, m, [0, 0, xoay], o);
    const nem = (w, h, sau, u, y, z, k, c, o) => f.w([w, h, sau], [u, y, k * (z + sau / 2)], c, MD, [0, k > 0 ? 180 : 0, 0], o); // mặt vát dốc ra ngoài
    const tru = u => { const h1 = cao * r(0.4, 0.5), h2 = cao - r(10.5, 12), c = mau(GO_DA); // trụ chống hai bậc, đầu vát
      f.b([5.2, h1, day + 7.2], [u, h1 / 2, 0], c, MD, [], DAC); xuyen(4.2, h2 - h1 + 1, u, (h1 + h2) / 2, 2, mau(GO_DA), MD, 0, TB);
      for (const k of [-1, 1]) { nem(5.5, 3.4, 2, u, h1 + 1.7, N + 1.7, k, mau(TOI), TT); nem(4.5, 4.6, 2.1, u, h2 + 2.8, N, k, mau(TOI), TT); } };
    for (const [x0, x1] of [...ho, [L, L]]) {
      const n = Math.max(1, Math.round((x0 - x) / (phong([1])[0] < 1 ? 62 : 40))), dai = x0 - x; // đồn canh vẽ thu nhỏ nên chia đoạn thưa hơn
      for (let i = 0; i < n && dai > 1; i++, dot++) { const w = dai / n, d0 = x + w * i, cx = d0 + w / 2, le = dot % 2 * 0.06, c0 = i ? 0 : 1, c1 = i < n - 1 ? 0 : 1; // c0, c1: đầu mút tường, thụt thân vào một chút cho mặt cắt không trùng nhau
        f.b([w - (c0 + c1) * 0.1, cao - 0.4, day - le], [cx + (c0 - c1) * 0.05, cao / 2 - 0.2, 0], mau(THAN_T), MT, [], DAC); // thân
        { const nm = Math.max(1, Math.round(w / 25)); for (const k of [-1, 1]) for (let j = 0; j < nm; j++) f.luoi('mangda', [d0 + w * (j + 0.5) / nm, 9.6, k * (N - le / 2)], k > 0 ? 180 : 0, [w / nm, cao - 14.4, 0.55], { bong: false }); } // lớp đá sứt mẻ
        f.b([w, 2.8, day + 3.2 - le], [cx, 1.4, 0], mau(TOI), MD, [], DAC); // bệ chân
        const hv = r(6.4, 7.4), chan = mau(GO_DA); for (const k of [-1, 1]) nem(w, hv, 1.3, cx, 2.8 + hv / 2, N, k, chan, { deu: true, bong: false }); // chân tường choãi
        f.b([w, 1.6, day + 2.4 - le], [cx, cao, 0], mau(GO_DA), MD, [], DAC); // mặt đi trên tường: cao và rộng như cũ
        xuyen(w - (c0 + c1) * 0.05, 0.9, cx + (c0 - c1) * 0.025, cao - 4.1, 0.55 + le, mau(GO_DA), MD); // gờ ngang dưới hàng đỡ
        const nc = Math.max(2, Math.round(w / 8.2)); for (let j = 0, mat = false; j < nc; j++) { mat = !mat && q() < 0.1; if (!mat) xuyen(2.2, 2.5, d0 + w * (j + 0.5) / nc, cao - 2.05, 0.95, mau(TOI), MD); } // hàng đá đỡ, thỉnh thoảng rụng một viên
        // chỗ đặt trụ: che mối nối hai đoạn; đầu quãng trống thì lùi vào để không lấn lối
        tru(i ? d0 : x ? d0 + 2.8 : d0);
        if (w > 20) {
          const u = cx + r(-0.16, 0.16) * w, cs = cao * r(0.5, 0.6), lo = dot % 3 !== 1; // khe bắn có khung
          if (lo) { xuyen(1.7, 7, u, cs, 0.42, DEN, 'SmoothPlastic'); const c = mau(SANG); for (const k of [-1, 1]) xuyen(0.9, 7.2, u + k * 1.2, cs, 0.7, c, MD); xuyen(4.2, 1, u, cs - 4, 0.8, mau(GO_DA), MD); xuyen(4, 1.5, u, cs + 4.2, 0.62, mau(GO_DA), MD); }
          // đá lồi: cụm thấp và cụm cao, xếp so le sát nhau, tông gần tông thân
          const vo = dot % 4 === 2; // đoạn bị bong mặt: lõi đá vụn lộ ra
          for (let g = 0; g < (vo ? 1 : 2); g++) { let v = cx + (g === dot % 2 ? -1 : 1) * r(0.12, 0.36) * w, y = (g ? r(0.44, 0.66) : r(0.3, 0.38)) * cao; const m = g ? 2 : 3; for (let j = 0; j < m; j++) { const wo = r(3, 7), ho2 = pick([1.8, 2.3, 2.8]), rv = w / 2 - wo / 2 - 0.4; v = Math.max(cx - rv, Math.min(cx + rv, v)); if (!(lo && Math.abs(v - u) < wo / 2 + 2.6 && Math.abs(y - cs) < 6.8)) xuyen(wo, ho2, v, y, 0.14 + (g * 3 + j) * 0.05 + q() * 0.03, mau(pick([GO_DA, THAN_T, TOI, SANG, REU])), MD, r(-1.5, 1.5)); y += ho2 / 2 + 1.2; v += pick([-1, 1]) * wo * r(0.3, 0.6); } }
          if (vo) { const v = u + (u > cx ? -1 : 1) * r(9, 11), y = cao * r(0.36, 0.6); let e = r(-1, 1); for (let j = 0; j < 3; j++) { xuyen([4.4, 7.2, 3.4][j] + r(-0.6, 0.6), 2.2, v + e, y + (1 - j) * 2.15, 0.08 + j * 0.02, [31 + j * 2, 30 + j * 2, 32 + j], MT); e += pick([-1, 1]) * r(0.8, 1.6); } for (let j = 0; j < 3; j++) xuyen(r(1.5, 2.7), r(1, 1.7), v + [-1.9, 0.4, 1.8][j], y + [-0.3, 0.9, -1.6][j], 0.2 + j * 0.05, mau(pick([GO_DA, THAN_T, TOI])), MD, r(-16, 16)); }
          else { const v = cx + r(-0.4, 0.4) * w, h = r(7, 15); xuyen(r(0.9, 1.7), h, v, cao - 4.6 - h / 2, 0.04 + le / 3, [50, 50, 52], MT); } // vệt nước chảy từ gờ xuống
          if (dot % 3 === 1) { let [p, y] = [cx + r(-6, 6), cao - 4.8], g = pick([-1, 1]) * r(10, 20); for (let j = 0; j < 3; j++) { const l = r(3.6, 6), z = g * D; xuyen(0.34 - j * 0.08, l + 0.3, p + Math.sin(z) * l / 2, y - Math.cos(z) * l / 2, 0.07 + j * 0.012, [26, 26, 30], MD, g); p += Math.sin(z) * l; y -= Math.cos(z) * l; g = -g * r(0.15, 1.5); } } // vết nứt chạy từ gờ xuống
          if (dot % 7 === 4 && !vo && !buong(cx + w * 0.3, 1)) { const u1 = cx + w * 0.3, h = r(11, 14), c = CO_DO.map(v => v * 0.62), z = N + 0.8; f.b([6.6, 0.5, 0.6], [u1, cao - 5.2, z], GO_TOI, 'Wood', [], TT); f.b([5, h, 0.25], [u1, cao - 5.3 - h / 2, z], c, 'Fabric', [], TT); f.w([0.25, 3.4, 5], [u1, cao - 5.3 - h - 1.7, z], c, 'Fabric', [180, 90, 0], TT); } // cờ rách mặt ngoài
          for (const k of [-1, 1]) if (q() < 0.45 && !buong(cx, k)) { const s = r(1.5, 2.9); f.b([s * r(1, 1.5), s * 0.8, s], [cx + r(-0.38, 0.38) * w, s * 0.26, k * (N + r(2.6, 4.4))], mau(pick([GO_DA, THAN_T])), MD, [r(-22, 22), r(0, 180), r(-18, 18)], TT); } // đá rơi dưới chân
        }
        // lan can: mặt ngoài liền, mặt trong còn từng khúc
        f.b([w, 1.7, 1.8], [cx, cao + 1.65, N], mau(THAN_T), MD, [], { deu: true, bong: false });
        { const lk = r(0.25, 0.5) * w, u = d0 + r(lk / 2 + 1, w - lk / 2 - 1); if (q() < 0.5 && !(thang && thang.k < 0 && Math.abs(u - thang.x) < lk / 2 + 8.5)) f.b([lk, pick([1.7, 2.4, 3.2]), 1.8], [u, cao + 1.6, -N], mau(THAN_T), MD, [], { deu: true, bong: false }); }
      }
      // ụ tường: đa số nguyên có mũ vát, số ít mẻ chéo hoặc mất hẳn
      const m = Math.max(1, Math.round(dai / 9.4)); for (let j = 0; j < m && dai > 6; j++) { const u = x + dai * (j + 0.5) / m, t = q(), wm = r(5, 5.9), h = r(4.9, 5.9), y = cao + 0.8; if (t < 0.07 || thang && thang.k > 0 && Math.abs(u - thang.x) < 10.6) continue;
        if (t < 0.2) { f.w([2.2, r(3.4, 5), wm], [u, y + 2, N], mau(GO_DA), MD, [0, pick([90, -90]), 0], DAC); continue; }
        if (t < 0.42) { const k = pick([-1, 1]), h1 = h * r(0.45, 0.65), w2 = wm * r(0.5, 0.68), c = mau(GO_DA); f.b([wm, h1, 2.2], [u, y + h1 / 2, N], c, MD, [], DAC); f.w([2.1, h - h1, w2], [u + k * (wm - w2) / 2, y + (h + h1) / 2, N], c, MD, [0, k * 90, 0], { deu: true, bong: false }); continue; } // mẻ một góc
        f.b([wm, h, 2.2], [u, y + h / 2, N], mau(GO_DA), MD, [], DAC); nem(wm + 0.5, 1.5, 2.7, u, y + h + 0.75, N - 1.35, 1, mau(TOI), TT); }
      x = x1;
    }
    if (thang) { const z = thang.k * (N + 8.6), Ld = 62; // dốc: kích thước, chỗ đặt y như cũ
      f.w([9, cao + 0.8, Ld], [thang.x - 7 - Ld / 2, (cao + 0.8) / 2, z], mau(GO_DA), MD, [0, 90, 0], DAC); f.b([15, cao + 0.8, 9], [thang.x, (cao + 0.8) / 2, z], mau(GO_DA), MD, [], DAC); f.b([14, 1, 6], [thang.x, cao + 0.32, thang.k * (N + 1.5)], mau(GO_DA), MD, [], DAC);
      for (let j = 0; j < 7; j++) { const u = r(2, 44), wo = r(3.4, 7); f.b([wo, pick([1.9, 2.4, 2.9]), 0.8], [thang.x + 5 - u, r(2.5, Math.max(4, cao * (1 - u / 58) - 5)), thang.k * (N + 12.9 + j * 0.04)], mau(pick([TOI, SANG, THAN_T, REU])), MD, [0, 0, r(-1.5, 1.5)], TT); } // đá lồi bên hông dốc
      for (const u of [0, -20, -40, -60]) thangTuong.push(phong(f.at([thang.x + u, 0, z]))); }
    return f;
  };
}

// vòng cột một sân boss, bán kính 84. Khối va chạm đều nằm ngoài bán kính 80; khúc cột đổ đi xuyên được
export function cotSan(ctx, x, z) {
  const { F, MAU } = ctx, { q, r, pick, mau } = tao(Math.round(x * 31 + z * 17) | 0), co = MAU.cotgay, AN = { tr: 1, bong: false, deu: true };
  // góc 118 và 298 độ có tượng đứng sát sau lưng (bán kính 97): không cho cột đổ ở đó
  const loai = ['nguyen', 'gay', 'cut', 'do', 'mat', 'nguyen', 'gay', 'nghieng', 'cut', 'mat'], xe = Math.floor(q() * 10);
  const dat = Array.from({ length: 10 }, (_, k) => loai[(k + xe) % 10]); for (const k of [3, 8]) if (['do', 'nghieng'].includes(dat[k])) { const j = k + 1; [dat[k], dat[j]] = [dat[j], dat[k]]; }
  dat.forEach((t, k) => { if (t === 'mat') return; const a = k * 36 + 10, g = F(x + Math.cos(a * D) * 84, 0, z + Math.sin(a * D) * 84, -a); // +x của khung = hướng ra ngoài sân
    g.b([7, 2.4, 7], [0, 1.2, 0], mau(TOI), MD, [], DAC); // đế vuông
    // thân cột nhiều cạnh sắc: hai khối vuông lồng nhau lệch 45 độ, ra tám gờ dọc
    const than = (d, h, y, xoay, o = DAC) => { const c = mau(GO_DA); g.b([d, h, d], [0, y + h / 2, 0], c, MD, [0, xoay, 0], o); g.b([d, h - 0.06, d], [0, y + h / 2 - 0.03, 0], c.map(v => v * 0.9), MD, [0, xoay + 45, 0], o); };
    if (t === 'nguyen') { const h = r(24, 31); g.b([5.9, 1.2, 5.9], [0, 3, 0], mau(GO_DA), MD, [0, r(-3, 3), 0], TT); than(4.2, h, 2.4, r(-6, 6)); g.b([5.6, 1.5, 5.6], [0, h + 2.7, 0], mau(TOI), MD, [], TT); g.b([7.2, 1.7, 7.2], [0, h + 4.2, 0], mau(GO_DA), MD, [r(-2, 2), r(-5, 5), r(-2, 2)], TB); return; }
    const h = { gay: r(13, 19), cut: r(4.5, 8), do: r(3.5, 5.5), nghieng: r(17, 21) }[t], ng = t === 'nghieng' ? r(7, 10) : 0;
    if (co) { const H = Math.max(h, 14); g.luoi('cotgay', [Math.sin(ng * D) * h / 2, 2.2 - H + h, 0], ng ? 0 : pick([0, 90, 180, 270]), [6.6, H, 6.6], { z: -ng }); } // gốc cụt: chôn bớt chân mô hình thay vì ép dẹt
    const s = Math.sin(ng * D), c = Math.cos(ng * D); const giua = [s * h / 2, 2.2 + c * h / 2, 0]; if (co) g.b([h * 0.94, 4.8, 4.8], giua, TOI[0], MD, [0, 0, 90 - ng], { ...AN, shape: 'Cylinder' }); else { const m = mau(GO_DA); g.b([4.1, h, 4.1], giua, m, MD, [0, 0, -ng], DAC); if (!ng) g.b([4.1, h - 0.4, 4.1], giua, m.map(v => v * 0.9), MD, [0, 45, 0], DAC); }
    if (t === 'gay' && !co) g.b([4.8, 2.6, 2.6], [r(-0.3, 0.3), h + 2.3, 0], mau(GO_DA), MD, [r(20, 40), r(0, 180), r(-15, 15)], TT); // miệng gãy lởm chởm
    if (t === 'do') { const l = r(13, 17), gx = r(9, 11.5), gy = r(-22, 22), d2 = 4.5; // khúc đổ nằm ngoài sân, kèm một khoanh rời
      if (co) F(...g.at([gx, 0, 0]), -a + gy).luoi('cotgay', [0, d2 / 2 - l / 2, 0], 0, [5.6, l, 5.6], { x: 90 }); else g.b([3.9, 3.9, l], [gx, 1.6, 0], mau(GO_DA), MD, [0, gy, 24], TB);
      g.b([3.6, 3.4, 2.6], [gx + r(-1, 1), 1.3, l / 2 + 5], mau(GO_DA), MD, [r(8, 20), r(20, 70), r(-15, 15)], TT); }
  });
}
