// Lọc place xem thử Map 2 thành place sạch để giao, rồi tách các file rbxm cho Rojo. Lưu place trong Studio trước. Xem docs/ban-giao-map2.md.
// node tools/map2/xuat.mjs <place vào.rbxlx> <file ra .rbxlx hoặc .rbxl> [thư mục để các file rbxm, ví dụ art]
// Phần lọc dùng nguyên của Map 1; ở đây chỉ soi lại kết quả: thiếu đồ hay còn đồ lạ thì dừng, không tách.
import fs from 'node:fs'; import path from 'node:path'; import { execFileSync } from 'node:child_process';
const [vao, ra, noi] = process.argv.slice(2); if (!vao || !ra || path.resolve(vao) === path.resolve(ra)) { console.log('node tools/map2/xuat.mjs <place vào> <file ra, khác file vào> [thư mục rbxm]'); process.exit(1); }
await import('../map1/xuat.mjs');
const s = fs.readFileSync(ra, 'latin1'), kho = s.indexOf('<SharedStrings>'), u8 = t => Buffer.from(t, 'latin1').toString('utf8');
const re = /<Item class="([^"]+)"|<\/Item>/g, st = [], cay = new Map(), dem = {}, loi = [];
for (let m; (m = re.exec(s)) && (kho < 0 || m.index < kho);) {
  if (m[0] === '</Item>') { st.pop(); continue; } dem[m[1]] = (dem[m[1]] || 0) + 1; if (st.length > 3) { st.push(null); continue; }
  const a = s.indexOf('<string name="Name">', m.index) + 20, d = [...st, u8(s.slice(a, s.indexOf('<', a)))].join('/'); st.push(d.split('/').at(-1)); cay.set(d, (cay.get(d) || 0) + 1);
}
// phải có đúng một cái, không thì bản giao thiếu hoặc chồng hai bản
const CAN = ['Workspace/Terrain', 'Workspace/Map2', ...['CoThu', 'Re', 'Khu', 'Cau', 'Diem', 'PhongAn', 'Moc', 'Rung', 'NetRieng', 'Vien'].map(t => 'Workspace/Map2/' + t), ...['ThoiTiet', 'XaGan'].map(t => 'StarterPlayer/StarterPlayerScripts/' + t)];
for (const d of CAN) if (cay.get(d) !== 1) loi.push(`${d}: có ${cay.get(d) || 0}, cần 1`);
// Workspace chỉ được có ba thứ này; ngoài ra không giao script nào khác
for (const d of cay.keys()) if (/^Workspace\/[^/]+$/.test(d) && !/\/(Terrain|Map2|Camera)$/.test(d)) loi.push('đồ lạ ' + d);
const tieng = cay.has('StarterPlayer/StarterPlayerScripts/TiengMap'), sc = ['Script', 'LocalScript', 'ModuleScript'].reduce((n, c) => n + (dem[c] || 0), 0); if (sc !== 2 + tieng) loi.push(`có ${sc} script, chỉ được có ThoiTiet, XaGan, TiengMap`); if (!tieng) console.log('chưa có tiếng (TiengMap), bỏ qua');
// mỗi vật trỏ tới một chuỗi chung; chuỗi đó mã base64, các thẻ cách nhau bằng số 0
const chuoi = new Map(); if (kho >= 0) for (const m of s.slice(kho).matchAll(/<SharedString md5="([^"]*)">([^<]{0,2000})<\/SharedString>/g)) chuoi.set(m[1], m[2]);
const the = {}; for (const m of s.matchAll(/<SharedString name="Tags">([^<]*)</g)) for (const t of Buffer.from(chuoi.get(m[1].trim()) || '', 'base64').toString('utf8').split('\0')) if (t) the[t] = (the[t] || 0) + 1;
for (const [t, n] of Object.entries({ PhongAn_TuongGia: 6, PhongAn_Ruong: 7, PhongAn_Quai: 4, Map2_MatThan: 3, Map2_NhuaSong: 1, Map2_VongDayLeo: 8, Map2_ThanCayTreo: 6, Map2_HoLa: 10, CoQuan_TuongNut: 6, Map2_SanKeoDay: 3, CoQuan_BaoDong: 9, Map2_HinhQua: 9, Map2_ToQuaTreo: 10 })) if (the[t] !== n) loi.push(`thẻ ${t}: có ${the[t] || 0}, tài liệu ghi ${n}`);
console.log('khối gộp', dem.UnionOperation || 0, 'khối thường', ['Part', 'WedgePart', 'CornerWedgePart'].reduce((n, c) => n + (dem[c] || 0), 0), 'thẻ', JSON.stringify(the));
if (loi.length) { console.log('CHƯA GIAO ĐƯỢC:\n  ' + loi.join('\n  ')); process.exit(1); }
if (noi) { fs.mkdirSync(noi, { recursive: true }); for (const [ten, f] of [['Terrain', 'Dat'], ['Map2', 'Canh'], ['ThoiTiet', 'ThoiTiet'], ['XaGan', 'XaGan'], ...(tieng ? [['TiengMap', 'Tieng']] : [])]) execFileSync(process.execPath, [path.join(import.meta.dirname, '../tach-quai.mjs'), ra, ten, path.join(noi, `Map2_${f}.rbxm`)], { stdio: 'inherit' }); }
