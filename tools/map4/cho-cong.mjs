// Chọn hướng cho 8 cặp Cổng Gương: trước mỗi cổng một vòng trống bằng phẳng bán kính 25 (món Bóng Của Mình), cạnh cổng một chỗ đặt rương. Điểm cổng trên mặt bằng là ngã đường, thành tâm vòng trống; khung cổng lùi ra sau 29 stud. Ghi cong.json
import fs from 'node:fs'; import { trong, xaDoan } from './hinh-hoc.mjs';
const b = JSON.parse(fs.readFileSync(new URL('./bo-cuc.json', import.meta.url), 'utf8')), g = -b.goc * Math.PI / 180, n = [Math.sin(g), Math.cos(g)];
const lat = p => { const k = 2 * (p[0] * n[0] + p[1] * n[1]); return [p[0] - k * n[0], p[1] - k * n[1]]; }, latV = lat;
const mep = (p, v) => { let m = 1e9; v.forEach((a, i) => { m = Math.min(m, xaDoan(p[0], p[1], a, v[(i + 1) % v.length])); }); return m; };
const kc = (p, q) => Math.hypot(p[0] - q[0], p[1] - q[1]), BK = { SanBoss: 152, BossNho: 48, Trai: 30, XuatPhat: 26, NhaNguyen: 20, LoRen: 16 };
// độ trống: càng lớn càng tốt; dưới 0 là vướng
const ho = (p, r) => Math.min(...b.tang.map(t => mep(p, t.vung) - r - 7), ...b.duong.filter(d => d.doc || d.cau).map(d => xaDoan(...p, d.diem[0], d.diem.at(-1)) - d.rong / 2 - r - 3), ...b.diem.filter(d => BK[d.loai]).map(d => kc(p, [d.x, d.z]) - BK[d.loai] - r), ...b.noi.map(d => kc(p, [d.x, d.z]) - 12 - r), ...b.diemThem.map(d => kc(p, [d.x, d.z]) - 12 - r));
// đường không được đi xuyên khung cổng
const duong = p => Math.min(...b.duong.map(d => Math.min(...d.diem.slice(1).map((q, i) => xaDoan(...p, d.diem[i], q))) - d.rong / 2 - 16));
const ra = []; for (const c of b.diem.filter(d => d.loai === 'CongGuong' && d.ben === 'that')) { const p = [c.x, c.z], q = b.diem.find(d => d.loai === 'CongGuong' && d.ben === 'guong' && d.ten === c.ten); let tot;
  for (let i = 0; i < 128; i++) { const a = i * Math.PI / 64, f = [Math.cos(a), Math.sin(a)], c2 = [p[0] - f[0] * 29, p[1] - f[1] * 29], h = Math.min(ho(p, 25), ho(lat(p), 25), ho(c2, 14), ho(lat(c2), 14), duong(c2), duong(lat(c2))); if (!tot || h > tot.h) tot = { h, f }; }
  const f2 = latV(tot.f), A = [c.x - tot.f[0] * 29, c.z - tot.f[1] * 29], B = [q.x - f2[0] * 29, q.z - f2[1] * 29]; ra.push({ ten: c.ten, ben: 'that', x: +A[0].toFixed(1), z: +A[1].toFixed(1), fx: +tot.f[0].toFixed(3), fz: +tot.f[1].toFixed(3) }, { ten: c.ten, ben: 'guong', x: +B[0].toFixed(1), z: +B[1].toFixed(1), fx: +f2[0].toFixed(3), fz: +f2[1].toFixed(3) }); console.log(tot.h >= 0 ? 'ĐẠT ' : 'VƯỚNG', c.ten, 'dư', tot.h.toFixed(0)); }
fs.writeFileSync(new URL('./cong.json', import.meta.url), '[\n' + ra.map(e => '  ' + JSON.stringify(e)).join(',\n') + '\n]\n');
