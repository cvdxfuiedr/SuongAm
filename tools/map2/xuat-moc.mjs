// Gom mọi điểm mốc cho code game thành một danh sách cùng dạng mảng diem của Map 1: bo-cuc.json (chưa có độ cao) + moc.json (rương, chuông, lái buôn).
// node tools/map2/xuat-moc.mjs [file ra, mặc định tools/map2/moc-game.json]        Không cần Studio. Chạy lại khi bo-cuc.json, moc.json hoặc cao.luau đổi.
// Độ cao lấy từ chính cao.luau (hàm H dựng ra đất), chạy bằng luau.exe. LUAU=đường dẫn nếu để chỗ khác.
import fs from 'node:fs'; import os from 'node:os'; import path from 'node:path'; import { execFileSync } from 'node:child_process'; import { thuVien } from './thu-vien.mjs';
const D = import.meta.dirname, doc = f => fs.readFileSync(path.join(D, f), 'utf8'), ra = process.argv[2] || path.join(D, 'moc-game.json');
const bc = JSON.parse(thuVien().match(/JSONDecode\(\[==\[(.*)\]==\]\)/)[1]), moc = JSON.parse(doc('moc.json')); // bố cục đã bớt điểm viền rễ, đúng bản dùng lúc dựng đất
// lúc dựng, nhà bị xê vì chỗ cũ chật: lấy đúng chỗ nhà đứng (đo trong place), không thì mốc nằm ngoài nhà. Dựng lại phần diem thì đo lại
const SUA = { 'Miếu Rêu': [282, 700], 'Lò rèn trong ụ than': [718, -190] }; for (const d of bc.diem) if (SUA[d.ten]) [d.x, d.z] = SUA[d.ten];
const lua = v => Array.isArray(v) ? '{' + v.map(lua).join(',') + '}' : v && typeof v === 'object' ? '{' + Object.entries(v).map(([k, x]) => `[${JSON.stringify(k)}]=${lua(x)}`).join(',') + '}' : v === null ? 'nil' : JSON.stringify(v);
// mốc thêm sau khi đã dựng đất, không đưa vào bo-cuc.json để khỏi phải nắn lại đất
bc.diem.push({ loai: 'BossNho', ten: 'Bà Mối Tổ Quạ (lưng Rễ Đông)', x: 770, z: -536 });
const hoi = [...bc.diem, ...moc], goc = path.resolve(D, '../../tmp/map2'); fs.mkdirSync(goc, { recursive: true }); const tam = path.join(goc, `moc-${process.pid}.luau`);
fs.writeFileSync(tam, `local BC = ${lua(bc)}\n${doc('cao.luau')}\nfor _, d in ${lua(hoi.map(d => [d.x, d.z]))} do print(string.format("%.1f", H(d[1], d[2]))) end\n`);
let cao; try { cao = execFileSync(process.env.LUAU || 'D:/tools/luau/luau.exe', [path.basename(tam)], { cwd: goc, encoding: 'utf8' }).trim().split(/\s+/).map(Number); } finally { fs.rmSync(tam); }
if (cao.length !== hoi.length || cao.some(Number.isNaN)) throw new Error('không tính được độ cao');
const ds = bc.diem.map((d, i) => ({ loai: d.loai, ten: d.ten, x: d.x, z: d.z, cao: cao[i] + 0 })).concat(moc);
// quái của 40 trại: loại theo vùng, 3 tới 5 con. c, p: các loại luân phiên của hai màu; Gấu Than đứng một mình một chỗ, canh trại gần đồ tốt; trại và trại gần nó nhất luôn khác loại chính (tô hai màu trên cây nối trại gần nhất)
{ const QUAI = { bac: [['NaiSo'], ['ThoNemRiu', 'KeGaiBay']], dong: [['GocCayRinh'], ['RetRe', 'KeGaiBay']], tay: [['ThoDotThan'], ['ChoTro', 'RetRe']] }, GAU = ['Trại Xe Than', 'Trại Sói Con', 'Trại Bè Gỗ', 'Trại Lưới Cá', 'Trại Tro Trắng', 'Trại Da Nai', 'Trại Ngà', 'Trại Cọc Nhọn'], luot = {}, lay = (vung, m) => { const l = QUAI[vung][m], k = vung + m; luot[k] = (luot[k] ?? -1) + 1; return l[luot[k] % l.length]; }, TEN = { bac: 'Bắc, Rừng Sừng', dong: 'Đông nam, rừng rêu', tay: 'Tây nam, than cháy' };
  const t = ds.filter(d => d.loai === 'Trai'), mien = bc.diem.filter(d => d.loai === 'Trai').map(d => d.mien), xa = (a, b) => Math.hypot(a.x - b.x, a.z - b.z), gan = t.map((a, i) => t.reduce((k, b, j) => j !== i && (k < 0 || xa(a, b) < xa(a, t[k])) ? j : k, -1)), mau = t.map(() => -1);
  t.forEach((_, s) => { if (mau[s] >= 0) return; const hang = [s]; mau[s] = 0; while (hang.length) { const i = hang.pop(); t.forEach((_, j) => { if ((gan[i] === j || gan[j] === i) && mau[j] < 0) { mau[j] = 1 - mau[i]; hang.push(j); } }); } });
  t.forEach((d, i) => { const gau = GAU.includes(d.ten), c = gau ? 'GauThan' : lay(mien[i], mau[i]), p = lay(mien[i], gau ? mau[i] : 1 - mau[i]), tong = 3 + (i * 7 + 1) % 3, so = gau ? 1 : c === 'NaiSo' ? 2 : Math.ceil(tong * 0.6); Object.assign(d, { Vung: TEN[mien[i]], Quai1: c, So1: so, Quai2: p, So2: tong - so }); });
  t.forEach((d, i) => { if (d.Quai1 === t[gan[i]].Quai1) throw new Error('hai trại sát nhau cùng quái chính: ' + d.ten); }); }
// code game lấy TamBanDo làm tâm map (vòng sương, bản đồ, độ cao chuẩn), như Map 1. Cái bàn thật nằm trong hốc cây, không phải tâm
for (const d of ds) if (d.loai === 'TamBanDo') Object.assign(d, { ten: 'Tâm bản đồ', x: 0, z: 0, cao: 0 });
fs.writeFileSync(ra, '[\n' + ds.map(d => '  ' + JSON.stringify(d)).join(',\n') + '\n]\n');
const dem = {}; for (const d of ds) dem[d.loai] = (dem[d.loai] || 0) + 1; console.log(ra, ds.length, 'mốc', JSON.stringify(dem));
// moc.json đo trong Studio lúc dựng: hai số lệch nhiều là đất đã đổi mà chưa chạy lại ghi-moc, hoặc mốc nằm trên vật (Tổ Quạ, chảng ba)
moc.forEach((d, i) => { const l = d.cao - cao[bc.diem.length + i]; if (Math.abs(l) > 1.5) console.log(`  ${d.ten}: moc.json ${d.cao}, mặt đất ${cao[bc.diem.length + i]}`); });
