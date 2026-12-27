// Bóng xa: vài khối thô thay cho công trình khi bản chi tiết chưa được tải tới (kiểu game thế giới mở).
// Lấy ngay các mảng lớn trong bản vẽ công trình, co vào một chút: bản chi tiết tới nơi thì tự che kín bóng, không cần code bật tắt.
import { cham } from './chia-nhom.mjs';
// nhà ở: thân + hai khối nêm đặc làm mái (nối hai đầu hồi trước sau), khoảng 6 khối một căn
function gopMai(khoi) { const W = khoi.filter(k => k.cls === 'WedgePart' && k.s[0] < 1 && k.s[1] > 4), ra = [], xong = new Set(), than = khoi.filter(k => k.cls === 'Part' && k.s[1] < 0.5 && Math.min(k.s[0], k.s[2]) > 6), mau = than.length ? than[0] : null;
  for (const a of W) for (const b of W) { if (a === b || xong.has(a) || xong.has(b)) continue; const d = b.p.map((v, i) => v - a.p[i]), t = [0, 1, 2].map(i => a.R[i][0]), L = d[0] * t[0] + d[1] * t[1] + d[2] * t[2]; if (Math.hypot(...d.map((v, i) => v - L * t[i])) > 0.05 || Math.abs(a.R[0][2] - b.R[0][2]) + Math.abs(a.R[2][2] - b.R[2][2]) > 0.01) continue; xong.add(a); xong.add(b); ra.push({ ...a, p: a.p.map((v, i) => v + d[i] / 2), s: [Math.abs(L) + a.s[0], a.s[1], a.s[2]], mai: true }); }
  return ra.length ? { them: ra, bo: new Set([...W, ...than]), mau } : null; }
export function bongXa(khoi0, n, nSang = 2, CO = 0.14) {
  const gm = gopMai(khoi0), khoi = gm ? [...khoi0.filter(k => !gm.bo.has(k)), ...gm.them] : khoi0;
  const mat = k => { const s = [...k.s].sort((a, b) => b - a); return s[0] * s[1]; }, dac = khoi.filter(k => k.m !== 'Neon'), to = [...dac].sort((a, b) => mat(b) - mat(a)), nguong = mat(to[0]) * 0.02, ra = [];
  const trong = (p, k) => { const d = p.map((v, i) => v - k.p[i]); return [0, 1, 2].every(a => Math.abs(d[0] * k.R[0][a] + d[1] * k.R[1][a] + d[2] * k.R[2][a]) <= k.s[a] / 2 + 0.05); };
  for (const k of to) { if (ra.length >= n || mat(k) < nguong) break; if (k.cls === 'Part' && ra.some(q => q.cls === 'Part' && [-1, 1].every(a => [-1, 1].every(b => [-1, 1].every(c => trong([0, 1, 2].map(i => k.p[i] + (k.R[i][0] * a * k.s[0] + k.R[i][1] * b * k.s[1] + k.R[i][2] * c * k.s[2]) / 2), q)))))) continue; ra.push(k); } // khối nằm lọt trong khối khác thì bỏ
  const kq = ra.map(k => { if (k.mai && gm.mau) k = { ...k, c: gm.mau.c, soi: gm.mau }; let m = 0, c = [0, 0, 0]; for (const e of dac) if (e !== k && mat(e) < mat(k) * 0.4 && cham(e, k.soi || k)) { const w = mat(e); m += w; c = c.map((v, i) => v + e.c[i] * w); } // màu: trộn theo diện tích các viên đá, ngói phủ lên nó
    const phu = Math.min(0.85, m / mat(k.soi || k)); return { cls: k.cls, p: k.p, R: k.R, s: k.s.map(v => Math.max(0.12, v - 2 * Math.min(CO, v * 0.3))), c: m ? k.c.map((v, i) => Math.round(v * (1 - phu) + c[i] / m * phu)) : k.c, m: 'Plaster' }; });
  for (const k of khoi.filter(k => k.m === 'Neon').sort((a, b) => mat(b) - mat(a)).slice(0, nSang)) kq.push({ cls: k.cls, p: k.p, R: k.R, s: k.s.map(v => Math.max(0.1, v - 0.06)), c: k.c, m: 'Neon' });
  return kq; }
export const SO_BONG = { nha1: [6, 1], nha2: [6, 1], nha3: [7, 1], nha4: [6, 1], nhachay: [7, 0], thaptron: [24, 2], congthanh: [64, 6], thapchuong: [48, 6], thanhduong: [36, 6], nhanguyen: [18, 3], coixay: [24, 1] };
