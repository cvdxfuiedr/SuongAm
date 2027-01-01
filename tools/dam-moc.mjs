// Sinh src/shared/BanDoDam.luau (mốc, đường, tầng đất của Map 3) từ hai file của phiên dựng map và chỗ rương, trụ chuông, lái buôn đo trên map thật:
//   node tools/dam-moc.mjs [tools/map3/moc-game.json] [tools/map3/bo-cuc.json] [tools/dam-moc-them.json]
// dam-moc-them.json: moc do tools/dam-tim-cho.luau dò trong Studio (cửa sổ đang mở place Map 3, chế độ Edit); xe = đường xe tang, đi theo đường khô, đã dò không vướng, không bậc
import fs from 'node:fs';
const [fm = 'tools/map3/moc-game.json', fb = 'tools/map3/bo-cuc.json', ft = 'tools/dam-moc-them.json'] = process.argv.slice(2), doc = f => JSON.parse(fs.readFileSync(f, 'utf8'));
const moc = doc(fm), bo = doc(fb), them = fs.existsSync(ft) ? doc(ft) : { moc: [], xe: [] };
const r = v => Math.round(v * 10) / 10, luau = v => typeof v === 'string' ? JSON.stringify(v) : String(v);
// bỏ bớt điểm gần thẳng hàng (Douglas-Peucker)
const gon = (p, e) => { if (p.length < 3) return p; const [a, b] = [p[0], p.at(-1)], dx = b[0] - a[0], dz = b[1] - a[1], L = Math.hypot(dx, dz); let k = 0, m = 0;
  p.forEach((q, i) => { const d = L < 1 ? Math.hypot(q[0] - a[0], q[1] - a[1]) : Math.abs((q[0] - a[0]) * dz - (q[1] - a[1]) * dx) / L; if (d > m) { m = d; k = i; } }); return m <= e ? [a, b] : [...gon(p.slice(0, k + 1), e).slice(0, -1), ...gon(p.slice(k), e)]; };
const vong = (p, e) => gon([...p, p[0]], e).slice(0, -1); // đa giác khép kín
const out = ['-- Mốc, đường, tầng đất của Map 3 "Đầm Chuông Chìm". File do tools/dam-moc.mjs sinh ra, đừng sửa tay. Toạ độ đo từ tâm map (0, 0).', 'local R = {}', '', 'R.HALF = 1800', '-- { loại, x, độ cao, z, thuộc tính, hướng (độ) }. Ngap = ở đáy chìm, chỉ dùng được lúc nước rút', 'R.MOC = {'], dem = {};
// tâm bản đồ của code là giữa map; cái bàn thật ở Ụ Cống Đê chỉ là cảnh
for (const m of [...moc.map(m => m.loai === 'TamBanDo' ? { ...m, x: 0, z: 0, cao: 0 } : m), ...them.moc]) {
  const at = Object.entries(m).filter(([k]) => /^[A-Z]/.test(k)); if (m.ngap) at.push(['Ngap', true]);
  dem[m.loai] = (dem[m.loai] || 0) + 1;
  out.push(`\t{ "${m.loai}", ${r(m.x)}, ${r(m.cao)}, ${r(m.z)}${at.length || m.yaw !== undefined ? `, { ${at.map(([k, v]) => `${k} = ${luau(v)}`).join(', ')} }`.replace('{  }', '{}') : ''}${m.yaw !== undefined ? `, ${Math.round(m.yaw)}` : ''} },`);
}
const doan = (list, loai, e, rong) => list.flatMap(d => { const p = gon(d.diem, e); return p.slice(1).map((q, i) => [p[i][0], p[i][1], q[0], q[1], rong || d.rong, loai].map(v => typeof v === 'number' ? Math.round(v) : v)); });
const dai = d => d.diem.slice(1).reduce((s, q, i) => s + Math.hypot(q[0] - d.diem[i][0], q[1] - d.diem[i][1]), 0), kho = bo.duong.filter(d => !d.doc);
const net = [...doan(kho.filter(d => d.cau), 'cauvan', 10), ...doan(kho.filter(d => d.mat === 'dat' && (dai(d) > 80 || !/^Nối/.test(d.ten))), 'duong', 26, 12), ...doan(kho.filter(d => d.mat === 'day' && !/^Nối/.test(d.ten)), 'loiday', 26, 12)];
out.push('}', '', '-- đoạn vẽ trên bản đồ: { x0, z0, x1, z1, rộng, loại }. cauvan = cầu trên mặt nước', 'R.NET = {', ...net.map(n => `\t{ ${n.map(luau).join(', ')} },`), '}', '');
const da = p => `{ ${p.map(q => `{ ${Math.round(q[0])}, ${Math.round(q[1])} }`).join(', ')} }`;
out.push('-- tầng đất, tầng sau đè tầng trước. loai: de (đê), long (lòng chìm), sau (rãnh luôn ngập), con (mái, cồn khô giữa nước)', 'R.TANG = {', ...bo.tang.map(t => `\t{ ten = ${luau(t.ten)}, loai = "${t.loai}", cao = ${t.cao}, vung = ${da(vong(t.vung, 9))} },`), '}', '',
  '-- viền: vành tường vô hình của map', `R.VIEN = ${da(bo.vien.map(p => p.map(v => v * (1 + 9 / 1650))))}`, '', '-- khu, tên ghi trên bản đồ (chữ ở Lang: DAM_1...)', 'R.KHU = {', ...bo.khu.map(k => `\t{ ten = ${luau(k.ten)}, x = ${k.x}, z = ${k.z} },`), '}', '', '-- đường của đoàn xe tang', 'R.XE = {', ...them.xe.map(p => `\t${da(gon(p, 2))},`), '}', '', 'return R', '');
fs.writeFileSync('src/shared/BanDoDam.luau', out.join('\n')); console.log(dem, 'đoạn', net.length);
