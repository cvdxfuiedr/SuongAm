// Sinh src/shared/BanDoRung.luau (mốc, đường, suối của Map 2) từ hai file của phiên dựng map trên nhánh map2-ban-cuoi:
//   node tools/rung-moc.mjs <moc-game.json> <bo-cuc.json>
import fs from 'node:fs';
const [moc, bo] = process.argv.slice(2).map(f => JSON.parse(fs.readFileSync(f, 'utf8')));
const TRUM = ['PhuThuyTro', 'SoiXam', 'LonThan', 'ThoSanCutSung', 'NguoiGanhThan', 'BaMoiToQua']; // boss nhỏ theo thứ tự mốc
const r = v => Math.round(v * 10) / 10, luau = v => typeof v === 'string' ? JSON.stringify(v) : String(v);
// bỏ bớt điểm gần thẳng hàng (Douglas-Peucker)
const gon = (p, e) => { if (p.length < 3) return p; const [a, b] = [p[0], p.at(-1)], dx = b[0] - a[0], dz = b[1] - a[1], L = Math.hypot(dx, dz) || 1; let k = 0, m = 0;
  p.forEach((q, i) => { const d = Math.abs((q[0] - a[0]) * dz - (q[1] - a[1]) * dx) / L; if (d > m) { m = d; k = i; } }); return m <= e ? [a, b] : [...gon(p.slice(0, k + 1), e).slice(0, -1), ...gon(p.slice(k), e)]; };
const out = ['-- Mốc, đường, suối của Map 2 "Rừng Tro Tàn". File do tools/rung-moc.mjs sinh ra, đừng sửa tay. Toạ độ đo từ tâm map (0, 0).', 'local R = {}', '', '-- { loại, x, độ cao, z, thuộc tính }', 'R.MOC = {'];
let bn = 0; const dem = {};
for (const m of moc) {
  const at = Object.entries(m).filter(([k]) => /^[A-Z]/.test(k)); if (m.loai === 'BossNho') at.push(['Loai', TRUM[bn++]]);
  dem[m.loai] = (dem[m.loai] || 0) + 1;
  out.push(`\t{ "${m.loai}", ${r(m.x)}, ${r(m.cao)}, ${r(m.z)}${at.length ? `, { ${at.map(([k, v]) => `${k} = ${luau(v)}`).join(', ')} }` : ''} },`);
}
if (bn > TRUM.length) throw Error('nhiều BossNho hơn số tên');
const doan = (list, loai, e, rong) => list.flatMap(d => { const p = gon(d.diem, e); return p.slice(1).map((q, i) => [p[i][0], p[i][1], q[0], q[1], rong || d.rong, loai].map(v => typeof v === 'number' ? Math.round(v) : v)); });
const net = [...doan(bo.nuoc.filter(n => n.loai === 'doc'), 'suoi', 14), ...doan(bo.nuoc.filter(n => n.loai === 'vuc'), 'khe', 14), ...doan(bo.duong.filter(d => !d.tren && !/^Lối Dốc|^Lối sân/.test(d.ten)), 'duong', 14, 12), ...doan(bo.duong.filter(d => d.tren && !/^Lối/.test(d.ten)), 're', 10, 22)];
out.push('}', '', '-- đoạn vẽ trên bản đồ: { x0, z0, x1, z1, rộng, loại }. re = lưng rễ trên cao', 'R.NET = {', ...net.map(n => `\t{ ${n.map(luau).join(', ')} },`), '}', '', '-- ba miền, đa giác { x, z }', 'R.MIEN = {');
for (const [k, p] of Object.entries(bo.mien)) out.push(`\t${k} = { ${gon(p, 25).map(q => `{ ${Math.round(q[0])}, ${Math.round(q[1])} }`).join(', ')} },`);
// nối nhiều đoạn đường thành một: '-' ở đầu tên = đi ngược, [từ, tới] = chỉ lấy khúc giữa hai điểm gần nhất
const noi = (list, e) => { const p = []; for (const t of list) { const [ten, tu, toi] = [t].flat(), nguoc = ten[0] === '-', d = bo.duong.find(x => x.ten === ten.replace(/^-/, '')); if (!d) throw Error('thiếu đường ' + ten);
  let q = nguoc ? [...d.diem].reverse() : d.diem; if (d.tren) q = q.filter(v => Math.hypot(v[0] + 380, v[1] + 420) > 110); /* chừa Cổ Thụ: hốc cây hẹp */ const gan = m => q.reduce((b, v, i) => Math.hypot(v[0] - m[0], v[1] - m[1]) < Math.hypot(q[b][0] - m[0], q[b][1] - m[1]) ? i : b, 0); if (tu) q = q.slice(gan(tu), gan(toi) + 1);
  for (const v of q) if (!p.length || Math.hypot(v[0] - p.at(-1)[0], v[1] - p.at(-1)[1]) > 4) p.push(v); } return `{ ${gon(p, e).map(v => `{ ${Math.round(v[0])}, ${Math.round(v[1])} }`).join(', ')} }`; };
out.push('}', '', '-- ba lưng rễ, đi từ hốc cây ra ngọn: đường của lái buôn đi rong', 'R.RE = {', ...[['Lưng Rễ Nam 1', 'Lưng Rễ Nam 2', 'Lưng Rễ Nam 3'], ['Lưng Rễ Đông 1', 'Lưng Rễ Đông 2', 'Lưng Rễ Đông 3'], ['Lưng Rễ Tây 1', 'Lưng Rễ Tây 2']].map(l => `\t${noi(l, 1.5)},`),
  '}', '', '-- đường của đoàn xe tang', 'R.XE = {', ...[['Lối Rừng Sừng', 'Lối Lá Sắt'], ['-Lối bờ hồ', '-Lối gãy Rễ Đông'], ['-Lối Vòng Rễ', 'Lối gãy Rễ Nam dưới'], ['Lối gãy Rễ Tây', ['Lối sân tây', [-1180, -130], [-1250, 250]], 'Lối Trại Săn']].map(l => `\t${noi(l, 2)},`), '}', '', 'return R', '');
fs.writeFileSync('src/shared/BanDoRung.luau', out.join('\n')); console.log(dem, 'đoạn', net.length);
