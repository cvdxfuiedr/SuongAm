// Kiểm dãy phố, tính lại từ đầu, không dùng mã xếp:  node tools/map4/kiem-pho.mjs [--hong=ngo|cong|duong|lech]
import { boCuc } from './thu-vien.mjs'; import { xaDoan } from './hinh-hoc.mjs';
const b = boCuc(), h = process.argv[2]?.split('=')[1], g = -b.goc * Math.PI / 180, nx = Math.sin(g), nz = Math.cos(g), lat = ([x, z]) => { const k = 2 * (x * nx + z * nz); return [x - k * nx, z - k * nz]; };
const N = b.pho.nha.map(e => ({ ...e })); if (h === 'ngo') { N[1].x += nx * 9; N[1].z += nz * 9; N[0].x -= nz * 9; N[0].z += nx * 9; } if (h === 'cong') { const c = b.cong[0]; N[0].x = c.x + c.fx * 27; N[0].z = c.z + c.fz * 27; } if (h === 'duong') { const p = b.duong.find(d => !d.cau).diem[1]; N[0].x = p[0]; N[0].z = p[1]; }
// bốn góc + điểm trên cạnh của nhà, ở Bờ Thật và chỗ soi
const diem = e => { const c = Math.cos(e.g), s = Math.sin(e.g), o = []; for (let i = -1; i <= 1; i += 0.25) for (let j = -1; j <= 1; j += 0.25) { const u = i * e.r / 2, v = j * e.d / 2; o.push([e.x + u * c + v * s, e.z - u * s + v * c]); } return o; };
const D = N.map(diem), S = D.map(q => q.map(lat)); if (h === 'lech') S[0] = S[0].map(([x, z]) => [x + 40, z]);
const loi = [], xa = (A, B) => { let m = 1e9; for (const p of A) for (const q of B) { const d = Math.hypot(p[0] - q[0], p[1] - q[1]); if (d < m) m = d; } return m; }, can = (A, x, z) => Math.min(...A.map(p => Math.hypot(p[0] - x, p[1] - z)));
// 1. hai nhà sát nhau hoặc cách một ngõ từ 20 (đo theo điểm nên cho sai 0,2)
// Nhà đầu và nhà cuối của một dãy ba nhà thì bỏ qua, vì ở giữa là nhà chứ không phải ngõ
let hep = 1e9; const sat = N.map(() => new Set()), cap = [], trong = (e, [x, z]) => { const c = Math.cos(e.g), s = Math.sin(e.g), p = x - e.x, q = z - e.z; return Math.abs(p * c - q * s) < e.r / 2 - 0.5 && Math.abs(p * s + q * c) < e.d / 2 - 0.5; };
for (let i = 0; i < N.length; i++) for (let j = i + 1; j < N.length; j++) { if (Math.hypot(N[i].x - N[j].x, N[i].z - N[j].z) > 90) continue; const d = xa(D[i], D[j]); if (D[i].some(p => trong(N[j], p)) || D[j].some(p => trong(N[i], p))) loi.push(`nhà chồng nhau ở ${N[i].x | 0},${N[i].z | 0}`); else if (d < 0.9) { sat[i].add(j); sat[j].add(i); } else cap.push([i, j, d]); }
for (const [i, j, d] of cap) { if ([...sat[i]].some(k => sat[j].has(k))) continue; hep = Math.min(hep, d); if (d < 19.8) loi.push(`khe hẹp ${d.toFixed(1)} ở ${N[i].x | 0},${N[i].z | 0}`); }
// 2. không lấn vòng cổng, gương, bệ rương, sân boss, trại, điểm khác, đường, cầu, dốc; cả hai bờ
const R = { SanBoss: 150, BossNho: 46, Trai: 30, XuatPhat: 26, NhaNguyen: 20, LoRen: 16, TamBanDo: 10 };
for (const [ten, T] of [['thật', D], ['gương', S]]) T.forEach((q, i) => { const o = `${N[i].khu} ${ten} ${N[i].x | 0},${N[i].z | 0}`;
  for (const c of b.cong) { if (can(q, c.x + c.fx * 27, c.z + c.fz * 27) < 25) loi.push(`lấn vòng cổng ${c.ten}: ${o}`); if (can(q, c.x, c.z) < 24) loi.push(`sát gương, bệ rương ${c.ten}: ${o}`); }
  for (const d of b.diem) if (R[d.loai] && can(q, d.x, d.z) < R[d.loai]) loi.push(`lấn ${d.loai} ${d.ten}: ${o}`);
  for (const d of b.duong) for (let k = 0; k < d.diem.length - 1; k++) if (q.some(p => xaDoan(p[0], p[1], d.diem[k], d.diem[k + 1]) < d.rong / 2 + 1)) { loi.push(`lấn đường ${d.ten}: ${o}`); break; }
  const t = lat(q[40]); if (Math.hypot(t[0] - [D, S][ten === 'thật' ? 1 : 0][i][40][0], t[1] - [D, S][ten === 'thật' ? 1 : 0][i][40][1]) > 0.1) loi.push(`không soi nhau: ${o}`); });
console.log(loi.length ? 'HỎNG ' + loi.length : 'ĐẠT', '| nhà', N.length, 'cặp | ngõ hẹp nhất', hep.toFixed(1)); for (const l of [...new Set(loi)].slice(0, 12)) console.log('  ', l);
