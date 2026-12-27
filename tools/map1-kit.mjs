// Bộ công trình Map 1 kiểu cũ nát, cạnh sắc: mỗi viên đá, thanh gỗ, viên ngói là một khối thật.
// tools/nau-kit-map1.mjs gộp chúng trong Studio thành vài UnionOperation (mỗi vật liệu một cái), không tải gì lên tài khoản.
// Gốc: giữa đáy, y từ 0, mặt trước là -z. `co` = hộp bao thiết kế, khớp cỡ mô hình cũ để giữ nguyên chỗ đặt và khối va chạm.
import { KIT2 } from './map1-kit2.mjs';
const D = Math.PI / 180, mul = (a, b) => a.map(q => [0, 1, 2].map(j => q[0] * b[0][j] + q[1] * b[1][j] + q[2] * b[2][j])), ap = (m, v) => m.map(q => q[0] * v[0] + q[1] * v[1] + q[2] * v[2]);
const rot = (x = 0, y = 0, z = 0) => { const [a, b, c] = [x * D, y * D, z * D], [ca, sa, cb, sb, cc, sc] = [Math.cos(a), Math.sin(a), Math.cos(b), Math.sin(b), Math.cos(c), Math.sin(c)]; return [[cb * cc, -cb * sc, sb], [ca * sc + sa * sb * cc, ca * cc - sa * sb * sc, -sa * cb], [sa * sc - ca * sb * cc, sa * cc + ca * sb * sc, ca * cb]]; };
// màu phẳng, không vân (theo ảnh sếp gợi ý): hình khối và mép sứt làm chi tiết, đèn cam trên nền xanh làm màu
export const MAU = { da: [106, 100, 98], daAm: [122, 106, 92], daDo: [92, 66, 58], daToi: [72, 67, 72], khe: [46, 42, 48], go: [96, 64, 44], goToi: [66, 46, 36], vua: [148, 128, 102], vuaXam: [122, 114, 108], ngoi: [52, 52, 60], ngoiDo: [74, 50, 43], than: [40, 33, 33], sat: [46, 45, 53], den: [16, 15, 21], sang: [208, 104, 32], reu: [70, 80, 54], do: [112, 24, 28], vang: [158, 116, 56], xuong: [172, 160, 136] };

export class Bo {
  constructor(hat) { this.h = hat | 0; this.khoi = []; this.am = []; this.R = rot(); this.g = [0, 0, 0]; this.con = 1; }
  q() { this.h = (this.h + 0x6D2B79F5) | 0; let t = Math.imul(this.h ^ (this.h >>> 15), 1 | this.h); t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t; return ((t ^ (t >>> 14)) >>> 0) / 4294967296; }
  r(a, b) { return a + this.q() * (b - a); }
  chon(l) { return l[Math.floor(this.q() * l.length)]; }
  at(p) { return ap(this.R, p).map((v, i) => v + this.g[i]); }
  trong(p, yaw, fn, R1) { const [R, g] = [this.R, this.g]; this.g = this.at(p); this.R = mul(R, R1 || rot(0, yaw, 0)); fn(this); this.R = R; this.g = g; }
  // khối âm: gọt sứt góc, mặt cắt sáng hơn một chút
  got(c, s, p, rr = [45, 35, 45]) { this.am.push({ i: this.khoi.length - 1, cls: 'Part', c: c.map(v => Math.min(255, Math.round(v * 1.18 + 6))), s: Array.isArray(s) ? s : [s, s, s], p: this.at(p), R: mul(this.R, rot(...rr)) }); }
  put(cls, m, c, s, p, rr = [], lech = 0.1) { if (m !== 'Neon') m = 'Plaster'; const j = 1 + this.r(-lech, lech), l = lech ? this.r(-0.03, 0.03) : 0; this.khoi.push({ cls, m, c: [c[0] * (j + l), c[1] * j, c[2] * (j - l)].map(v => Math.max(0, Math.min(255, Math.round(v)))), s, p: this.at(p), R: mul(this.R, Array.isArray(rr[0]) ? rr : rot(...rr)) }); }
  b(m, c, s, p, rr, l) { this.put('Part', m, c, s, p, rr, l); }
  w(m, c, s, p, rr, l) { this.put('WedgePart', m, c, s, p, rr, l); }
  thanh(m, c, w, a, b, d = w) { const v = b.map((q, i) => q - a[i]), L = Math.hypot(...v); this.put('Part', m, c, [w, d, L], a.map((q, i) => (q + b[i]) / 2), mul(rot(0, Math.atan2(v[0], v[2]) / D, 0), rot(-Math.asin(v[1] / L) / D, 0, 0))); }
  // trụ tám cạnh sắc, d = khoảng cách hai mặt đối
  bat(m, c, d, h, p, xoay = 0, l = 0.05) { const j = c.map(v => v * (1 + this.r(-l, l))); for (let i = 0; i < 4; i++) this.put('Part', m, j, [d, h, d * 0.4142], p, [0, xoay + i * 45, 0], 0); }
  // chóp bốn mặt
  chop(m, c, w, h, d, p, l = 0.05) { for (let i = 0; i < 4; i++) { const [a, b] = i % 2 ? [d / 2, w / 2] : [w / 2, d / 2], q = ap(rot(0, i * 90, 0), [-a / 2, h / 2, b / 2]); this.put('CornerWedgePart', m, c, [a, h, b], p.map((v, k) => v + q[k]), [0, i * 90, 0], l); } }
  // bốn mặt của hộp w x d: fn(khung, bề rộng mặt, số mặt), trong khung mặt tường là z = 0, ngoài là -z
  mat(w, d, fn, y = 0) { [[0, -d / 2, 0, w], [w / 2, 0, -90, d], [0, d / 2, 180, w], [-w / 2, 0, 90, d]].forEach(([x, z, yaw, l], i) => this.trong([x, y, z], yaw, () => fn(this, l, i))); }
  // đá xây lồi lõm trên mặt tường; lo(x, y) = true thì chừa
  da(x0, x1, y0, y1, { cao = 1.6, dai = 3, day = 0.45, thua = 0.2, sut = 0.4, mau = MAU.da, lo = () => false, m = 'Slate' } = {}) {
    const n = Math.max(1, Math.round((y1 - y0) / cao)), h = (y1 - y0) / n;
    for (let i = 0; i < n; i++) { let x = x0; while (x < x1 - 0.2) { let l = Math.min(x1 - x, dai * this.r(0.6, 1.4)); if (x1 - x - l < dai * 0.35) l = x1 - x; const cx = x + l / 2, cy = y0 + h * (i + 0.5); x += l; if (this.q() < thua || [-0.45, 0, 0.45].some(u => lo(cx + u * l, cy - h * 0.4) || lo(cx + u * l, cy + h * 0.4))) continue;
      const t = this.r(day * 0.35, day), q = this.q(), c = q < 0.1 ? MAU.daAm : q < 0.2 ? MAU.daDo : q < 0.27 ? MAU.daToi : mau, k = h * 0.09, g = 2.2 / Math.max(1, l / 3); this.b(m, c, [l - k, h - k, t + day], [cx, cy, day / 2 - t / 2], [this.r(-1.5, 1.5), this.r(-1.5, 1.5) * g, this.r(-g, g)], 0.1); if (this.q() < sut) this.got(c, h * this.r(0.3, 0.62), [cx + this.chon([-1, 1]) * (l - k) / 2, cy + this.chon([-1, 1, 1]) * (h - k) / 2, -t], [this.r(30, 60), this.r(15, 50), this.r(20, 70)]); } }
  }
  // đá góc nhà xen kẽ dài ngắn, đặt ở góc hộp w x d
  goc(w, d, y0, y1, { cao = 1.6, to = 1.9, mau = MAU.da, m = 'Slate' } = {}) { const n = Math.round((y1 - y0) / cao), h = (y1 - y0) / n; for (const a of [-1, 1]) for (const b of [-1, 1]) for (let i = 0; i < n; i++) { const [u, v] = i % 2 ? [to * 1.5, to] : [to, to * 1.5]; { this.b(m, mau, [u, h * 0.93, v], [a * (w / 2 - u / 2 + to * 0.16), y0 + h * (i + 0.5), b * (d / 2 - v / 2 + to * 0.16)], [0, this.r(-2, 2), this.r(-1, 1)], 0.12); if (this.q() < 0.45) this.got(mau, h * this.r(0.4, 0.75), [a * (w / 2 + to * 0.16), y0 + h * (i + this.chon([0.03, 0.97])), b * (d / 2 + to * 0.16)], [this.r(30, 60), this.r(20, 60), this.r(20, 60)]); } } }
  // cửa sổ khung gỗ trên mặt tường: x giữa, y đáy
  cuaSo(x, y, w, h, { sang = false, canh = true } = {}) { this.b(sang ? 'Neon' : 'Wood', sang ? MAU.sang.map(v => v * 0.72) : MAU.den, [w, h, 0.3], [x, y + h / 2, -0.05], [], 0); const G = MAU.goToi, o = [0, 0, 0];
    for (const k of [-1, 1]) this.b('Wood', G, [0.36, h + 0.5, 0.7], [x + k * (w / 2 + 0.1), y + h / 2, -0.2]); this.b('Wood', G, [w + 1.1, 0.42, 0.95], [x, y + h + 0.15, -0.25], o); this.b('Wood', G, [w + 1.3, 0.36, 1.3], [x, y - 0.15, -0.4], o); this.b('Wood', G, [0.16, h, 0.44], [x, y + h / 2, -0.1]); this.b('Wood', G, [w, 0.16, 0.44], [x, y + h * 0.55, -0.1]);
    if (canh) for (const k of [-1, 1]) { if (this.q() < 0.25) continue; const roi = this.q() < 0.3 ? this.r(6, 16) * k : 0, mo = this.r(8, 38); this.trong([x + k * (w / 2 + 0.3), y + h / 2, -0.4], -k * mo * -1, () => { this.b('Wood', MAU.go, [w * 0.5, h - this.r(0, 0.3), 0.18], [k * w * 0.25, 0, 0], [0, 0, roi], 0.16); }); } }
  // cửa ra vào gỗ ghép, khung đá hoặc gỗ
  cua(x, w, h, { da = true } = {}) { this.b('Wood', MAU.den, [w, h, 0.5], [x, h / 2, 0], [], 0); const n = Math.round(w / 1.05); for (let i = 0; i < n; i++) this.b('Wood', MAU.go, [w / n - 0.06, h - this.r(0, 0.25), 0.3], [x - w / 2 + w / n * (i + 0.5), h / 2, -0.25], [], 0.18); for (const y of [0.2, 0.75]) this.b('Wood', MAU.sat, [w * 0.92, 0.3, 0.2], [x, h * y + 0.2, -0.45], [], 0.05);
    const c = da ? MAU.daToi : MAU.goToi, m = da ? 'Slate' : 'Wood'; for (const k of [-1, 1]) if (da) for (let i = 0; i < 4; i++) this.b(m, c, [i % 2 ? 0.9 : 1.3, h / 4 - 0.06, 1], [x + k * (w / 2 + (i % 2 ? 0.45 : 0.65)), h / 4 * (i + 0.5), -0.3], [], 0.14); else this.b(m, c, [0.6, h, 0.9], [x + k * (w / 2 + 0.3), h / 2, -0.3]); this.b(m, c, [w + 2.8, 0.95, 1.2], [x, h + 0.45, -0.35], [0, 0, this.r(-1, 1)]); this.b('Slate', MAU.daToi, [w + 1.6, 0.5, 1.6], [x, 0.25, -0.9]); }
  // khung gỗ + vữa trên một mặt: rộng w, cao h, từ y = 0; so = danh sách x của cửa sổ
  khungGo(w, h, { so = [], cs = [2.2, 3], sang = () => false, cheo = true, tu = 0.62 } = {}) { const G = MAU.goToi, z = -0.12; for (const y of [0.35, h - 0.35]) this.b('Wood', G, [w + 0.5, 0.7, 0.75], [0, y, z], [0, 0, this.r(-0.5, 0.5)]); for (const k of [-1, 1]) this.b('Wood', G, [0.85, h, 0.85], [k * (w / 2 - 0.2), h / 2, z]);
    const yb = h * 0.3; for (const x of so) { this.cuaSo(x, yb, ...cs, { sang: sang(x) }); this.b('Wood', G, [0.45, yb, 0.6], [x, yb / 2 + 0.2, z]); }
    const moc = [-w / 2, ...so.flatMap(x => [x - cs[0] / 2 - 0.45, x + cs[0] / 2 + 0.45]), w / 2]; for (let i = 0; i < moc.length; i += 2) { const a = moc[i], b = moc[i + 1], l = b - a; if (l < 0.5) continue; for (const e of [a, b]) if (Math.abs(e) < w / 2 - 0.3) this.b('Wood', G, [0.5, h, 0.62], [e, h / 2, z]); this.b('Wood', G, [l, 0.45, 0.6], [(a + b) / 2, h * tu * 0.8, z], [0, 0, this.r(-0.8, 0.8)]);
      if (cheo && l > 1.6) { const s = a + b < 0 ? 1 : -1; this.thanh('Wood', G, 0.45, [s > 0 ? a + 0.3 : b - 0.3, 0.6, z], [s > 0 ? b - 0.2 : a + 0.2, h * tu * 0.8, z], 0.58); } } }
  // mái dốc hai bên, sống chạy dọc z: rộng w, dài d, đáy ở y, cao h. ho = tỉ lệ ngói mất
  mai(w, d, y, h, { mau = MAU.ngoi, m = 'Slate', hang = 6, ban = 3.3, ho = 0.05, lung = [] } = {}) { const L = Math.hypot(w / 2, h), a = Math.atan2(h, w / 2) / D;
    for (const k of [-1, 1]) this.trong([k * w / 4, y + h / 2, 0], 0, () => { this.b('Wood', MAU.than, [L, 0.4, d - 0.5], [0, -0.3, 0], [], 0); const hl = L / hang;
      for (let i = 0; i < hang; i++) { let z = -d / 2; const vo = 0.14 * Math.sin(i * 2.1 + k); while (z < d / 2 - 0.1) { let l = Math.min(d / 2 - z, ban * this.r(0.55, 1.35)); if (d / 2 - z - l < ban * 0.3) l = d / 2 - z; const cz = z + l / 2, u = (-L / 2 + hl * (i + 0.5)) * -k; z += l; if (this.q() < ho || lung.some(e => e[0] === k && Math.hypot((i + 0.5) / hang - e[1], (cz / d + 0.5 - e[2]) * 1.3) < e[3])) continue;
        this.b(m, mau, [hl * 1.28 + this.r(0, 0.25), 0.3, l - 0.07], [u, 0.12 + this.r(0, 0.08), cz + vo * 0.2], [this.r(-0.8, 0.8), this.r(-2.5, 2.5), k * 3.4 + this.r(-1, 1)], 0.17); if (this.q() < 0.22) this.got(mau, hl * this.r(0.35, 0.6), [u + k * hl * 0.62, 0.2, cz + this.chon([-1, 1]) * l / 2], [0, 45, 0]); } }
      for (const e of [-1, 1]) this.b('Wood', MAU.goToi, [L + 0.5, 0.95, 0.45], [0, -0.15, e * (d / 2 - 0.1)]); // ván diềm
    }, rot(0, 0, -k * a)); for (let i = 0; i < Math.round(d / 2.6); i++) this.b(m, mau.map(v => v * 0.75), [1.1, 0.5, 2.5], [0, y + h + 0.12, -d / 2 + 1.3 + i * (d - 2.6) / (Math.round(d / 2.6) - 1)], [this.r(-3, 3), 0, 0]); }
  // đầu hồi tam giác vữa + gỗ ở z, w rộng đáy, h cao
  hoi(w, h, { so = true, sang = false, mau = MAU.vua } = {}) { for (const k of [-1, 1]) this.w('Plaster', mau, [0.7, h, w / 2], [k * w / 4, h / 2, 0.4], [0, k * -90, 0], 0); const G = MAU.goToi; this.b('Wood', G, [w, 0.6, 0.7], [0, 0.3, -0.05]); this.b('Wood', G, [0.55, h * 0.94, 0.6], [0, h * 0.47, -0.02]); this.b('Wood', G, [w * 0.5, 0.5, 0.62], [0, h * 0.5, -0.04]); for (const k of [-1, 1]) { this.thanh('Wood', G, 0.42, [k * w * 0.36, 0.5, 0], [k * w * 0.13, h * 0.5, 0], 0.55); } if (so) this.cuaSo(0, h * 0.12, Math.min(1.7, w * 0.16), h * 0.27, { sang, canh: false }); }
  ong(x, z, y0, y1, w = 2.2) { this.b('Slate', MAU.khe, [w, y1 - y0, w], [x, (y0 + y1) / 2, z]); this.trong([x, y0, z], 0, () => this.goc(w - 0.2, w - 0.2, 0, y1 - y0, { cao: 1.05, to: 0.95 })); this.b('Slate', MAU.daToi, [w + 1.1, 0.6, w + 1.1], [x, y1, z]); for (const [a, b] of [[-1, -1], [1, -1], [1, 1]]) this.b('Slate', MAU.da, [0.6, 1, 0.6], [x + a * w * 0.32, y1 + 0.7, z + b * w * 0.32], [0, 12, 0]); }
}

const V = MAU.vua, G = MAU.goToi;
// thân nhà: tầng trệt đá, tầng trên nhô ra, gỗ và vữa
function nha(hat, { W, L, tret, tang, nho = 0.8, maiH, ngang = false, mau, ong, ho = 0.06, lung, vua = V, so = 2, che = false }) {
  const o = new Bo(hat); let y = tret, w = W, l = L; o.b('Slate', MAU.khe, [w, tret + 0.5, l], [0, tret / 2 - 0.25, 0], [], 0); o.b('Slate', MAU.daToi, [w + 1, 1.2, l + 1], [0, 0.4, 0]); o.goc(w, l, 0.9, tret, { cao: 2.1, to: 2.2 });
  const cx = -W * 0.2; o.mat(w, l, (g, b, i) => { const cs = i === 0 ? W * 0.26 : 0; g.da(-b / 2 + 1.4, b / 2 - 1.4, 0.9, tret, { cao: 2.1, dai: 4, lo: (x, yy) => i === 0 && Math.abs(x - cx) < 2.9 && yy < 7.3 || i < 3 && Math.abs(x - cs) < 1.5 && yy > 2.6 && yy < 6 }); if (i === 0) g.cua(cx, 3.2, 6.2); if (i < 3) g.cuaSo(cs, 3, 1.8, 2.4, { sang: i === 0, canh: i !== 2 }); });
  for (const [j, h] of tang.entries()) { w += nho * 2; l += nho * 2; for (let i = 0; i < Math.round(w / 4.6); i++) for (const k of [-1, 1]) o.b('Wood', MAU.go, [0.6, 0.65, 1.6], [-w / 2 + 1 + i * (w - 2) / (Math.round(w / 4.6) - 1), y - 0.25, k * (l / 2 - 0.5)]); // đầu dầm
    o.b('Plaster', vua, [w - 0.3, h, l - 0.3], [0, y + h / 2, 0], [], 0); o.trong([0, y, 0], 0, () => o.mat(w - 0.3, l - 0.3, (g, b, i) => { const n = i % 2 ? Math.max(1, so - 1) : so; g.khungGo(b, h, { so: Array.from({ length: n }, (_, q) => (q - (n - 1) / 2) * b / (n + 0.1)), cs: [Math.min(2.1, b / n * 0.32), h * 0.42], sang: () => g.q() < 0.3 });
      for (let q = 0; q < 1; q++) g.b('Plaster', vua.map(v => v * 0.62), [g.r(0.8, 1.8), g.r(0.6, 1.5), 0.3], [g.r(-0.42, 0.42) * b, g.r(0.12, 0.8) * h, -0.02], [0, 0, g.r(-40, 40)], 0.1); })); y += h; }
  const md = (ngang ? w : l), mw = (ngang ? l : w), F2 = () => { o.trong([0, y, 0], 0, () => { for (const k of [0, 180]) o.trong([0, 0, k ? md / 2 - 0.15 : -md / 2 + 0.15], k, g => g.hoi(mw - 0.4, maiH * (mw - 0.4) / (mw + 2), { sang: !k, mau: vua })); }); o.mai(mw + 2, md + 1.8, y - 0.7, maiH + 0.7, { mau, ho, lung, hang: 5, ban: 4.6 }); if (che) for (const k of [-1, 1]) o.trong([k * mw * 0.3, y + maiH * 0.1, 0], -k * 90, g => { g.b('Plaster', vua, [3, 3.6, 4.4], [0, 1.8, 1.2], [], 0); g.cuaSo(0, 0.7, 1.6, 2.1, { sang: k > 0, canh: false }); g.trong([0, 3.4, 1.4], 0, q => q.mai(4.4, 5.4, 0, 2.6, { mau, hang: 3, ban: 1.8 })); }); };
  if (ngang) o.trong([0, 0, 0], 90, F2); else F2(); if (ong) o.ong(ong[0], ong[1], y - 1, ong[2]); return o;
}
export const KIT = {
  nha1: { co: [16.15, 22.99, 16], quay: 180, dung: () => nha(11, { W: 11.6, L: 11.6, tret: 6.6, tang: [6], maiH: 9.2, mau: MAU.ngoi, ong: [3.6, 2.5, 21.6], lung: [[1, 0.6, 0.25, 0.16]], che: true }) },
  nha2: { co: [15.18, 24, 15.67], dung: () => nha(23, { W: 9.8, L: 10.6, tret: 6.2, tang: [5, 4.6], nho: 0.7, maiH: 7.4, mau: MAU.ngoiDo, ong: [-3.4, 2.8, 22.4], lung: [[-1, 0.5, 0.75, 0.2]] }) },
  nha3: { co: [14.01, 42, 13.86], dung: () => { const o = nha(37, { W: 8.6, L: 8.6, tret: 9.5, tang: [6.4, 6, 5.6], nho: 0.55, maiH: 12.4, mau: MAU.ngoi, so: 2 }); o.b('Wood', MAU.sat, [0.3, 3, 0.3], [0, 41, -5]); return o; } },
  nha4: { co: [16, 22.22, 12.84], dung: () => nha(41, { W: 12, L: 8.6, tret: 6.2, tang: [5.8], nho: 0.7, maiH: 8.4, ngang: true, mau: [64, 58, 60], ong: [5, 0.6, 21.2], so: 3, lung: [[1, 0.7, 0.7, 0.22], [-1, 0.4, 0.3, 0.14]], vua: MAU.vuaXam }) },
  nhachay: { co: [22, 16.28, 17.37], dung: () => { const o = new Bo(53), W = 18, L = 13.4; // chỉ còn vách đá so le, cột cháy, xà đổ
    o.mat(W, L, (g, b, i) => { const n = Math.round(b / 1.9), c = Array.from({ length: n }, (_, k) => { const t = Math.abs(k / (n - 1) - 0.5) * 2; return Math.max(2.4, (i === 2 ? 10.5 : i === 0 ? 6 : 8) * (0.45 + 0.6 * t) + g.r(-1.6, 1.6)); }); for (let k = 0; k < n; k++) { const x = -b / 2 + b / n * (k + 0.5); if (i === 0 && Math.abs(x + 1.5) < 2.4) continue; g.b('Slate', MAU.khe, [b / n + 0.02, c[k], 1.3], [x, c[k] / 2, 0.65], [], 0.05); g.b('Slate', MAU.da, [b / n * 0.75, 0.9, 1.1], [x + g.r(-0.2, 0.2), c[k] + 0.3, 0.6], [g.r(-9, 9), g.r(-14, 14), g.r(-9, 9)]); }
      g.da(-b / 2, b / 2, 0, 11, { thua: 0.18, day: 0.42, lo: (x, y) => { const k = Math.max(0, Math.min(n - 1, Math.floor((x / b + 0.5) * n))); return y > c[k] - 0.2 || i === 0 && Math.abs(x + 1.5) < 2.5; } }); }); o.goc(W, L, 0, 7, {});
    for (const [x, z, h, a, b] of [[-7, -4.6, 13, 3, 2], [7.2, -4.4, 11, -4, 3], [-7.2, 4.8, 15.4, 2, -2], [7, 4.8, 14, -2, -4], [0, 5, 15.6, 0, -3]]) { o.b('Wood', MAU.than, [0.95, h, 0.95], [x, h / 2, z], [a, 0, b]); o.b('Wood', [60, 40, 30], [0.5, 1.3, 0.5], [x, h, z], [a + 12, 30, b]); }
    o.thanh('Wood', MAU.than, 0.9, [-7.2, 13, 4.8], [7, 12.4, 4.8]); o.thanh('Wood', MAU.than, 0.9, [-7.2, 12.4, 5], [-7, 10.4, -5]); o.thanh('Wood', MAU.than, 0.8, [7, 12, 4.6], [1.5, 0.6, -3.6]); o.thanh('Wood', MAU.than, 0.8, [0, 15, 5], [-4.6, 0.8, -2]); o.thanh('Wood', MAU.go, 0.7, [-7, 12, 2], [3, 3.2, 1.5]);
    for (let i = 0; i < 4; i++) o.thanh('Wood', MAU.than, 0.45, [-6 + i * 3.6, 12.8, 5.4], [-6 + i * 3.6 + o.r(-1, 1), 15.8, 1.6 + o.r(-1, 1)]); for (let i = 0; i < 26; i++) { const s = o.r(0.7, 2.2); o.b(i % 4 ? 'Slate' : 'Wood', i % 4 ? o.chon([MAU.da, MAU.daToi, MAU.daAm]) : MAU.than, [s, s * 0.7, s * o.r(0.7, 1.5)], [o.r(-7.5, 7.5), s * 0.25, o.r(-5, 7)], [o.r(-25, 25), o.r(0, 90), o.r(-25, 25)]); } return o; } },
};
Object.assign(KIT, KIT2);
export function lapKit(ten) { const k = KIT[ten], o = k.dung(), Q = rot(0, k.quay || 0, 0), x = e => ({ ...e, p: ap(Q, e.p), R: mul(Q, e.R) }); return { khoi: o.khoi.map(x), am: o.am.map(x) }; }
