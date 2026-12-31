// Tách hình Map 3 từ place đã lưu ra sáu tệp cho Rojo: node tools/map3/xuat.mjs XemMap3.rbxlx [thư mục, mặc định art] [--kiem: chỉ soi]
// Lưu lúc nước cao. Thiếu nhóm, thiếu thẻ, có script lạ thì dừng, không ghi gì. Tên tệp là tên game đang đọc, đừng đổi
import fs from 'node:fs'; import path from 'node:path'; import { execFileSync } from 'node:child_process';
const kiem = process.argv.includes('--kiem'), [vao, noi = 'art'] = process.argv.slice(2).filter(a => a !== '--kiem');
const s = fs.readFileSync(vao, 'latin1'), kho = s.indexOf('<SharedStrings>'), u8 = t => Buffer.from(t, 'latin1').toString('utf8'), loi = [], cay = new Map(), sc = [], st = [];
for (const m of s.slice(0, kho).matchAll(/<Item class="([^"]+)"|<\/Item>/g)) { if (m[0] === '</Item>') { st.pop(); continue; } const a = s.indexOf('<string name="Name">', m.index) + 20, d = [...st, u8(s.slice(a, s.indexOf('<', a)))]; st.push(d.at(-1)); if (/Script$/.test(m[1])) sc.push(d.join('/')); if (d.length < 4) cay.set(d.join('/'), (cay.get(d.join('/')) || 0) + 1); }
const S = ['NuocDep', 'XaGan', 'ThoiTiet', 'TiengMap'];
for (const d of ['Workspace/Terrain', 'Workspace/Map3', ...['TuongVien', 'Nuoc', 'NuocTrangTri', 'NhaTho', 'Cau', 'Khu', 'Diem', 'Cay', 'PhongAn', 'CoQuan'].map(t => 'Workspace/Map3/' + t), ...S.map(t => 'StarterPlayer/StarterPlayerScripts/' + t)]) if (cay.get(d) !== 1) loi.push(`${d}: có ${cay.get(d) || 0}, cần 1`);
for (const d of sc) if (!S.some(t => d === 'StarterPlayer/StarterPlayerScripts/' + t)) loi.push('script lạ ' + d);
for (const d of cay.keys()) if (/^Workspace\/[^/]+$/.test(d) && !/\/(Terrain|Map3|Camera)$/.test(d)) console.log('không giao', d);
const chuoi = new Map([...s.slice(kho).matchAll(/<SharedString md5="([^"]*)">([^<]{0,2000})<\/SharedString>/g)].map(m => [m[1], m[2]])), the = {};
for (const m of s.matchAll(/<(?:SharedString|BinaryString) name="Tags">([^<]*)</g)) for (const t of Buffer.from(chuoi.get(m[1].trim()) ?? m[1].trim(), 'base64').toString('utf8').split('\0')) if (t) the[t] = (the[t] || 0) + 1;
for (const [t, n] of Object.entries({ PhongAn_TuongGia: 6, PhongAn_Ruong: 7, PhongAn_Quai: 4, Map3_BeCong: 3, Map3_SanBanhXe: 3, Map3_BeKeoDay: 4, Map3_CauVanMuc: 6, Map3_ChuongThuyen: 8, CoQuan_BaoDong: 8, Map3_ThungNoi: 12, Map3_ThuyenTang: 1, Map3_LoTrinhTang: 1, Map3_LongChuong: 1, Map3_TheoNuoc: 16, Map3_MatNuoc: 4, Map3_CuaNhaTho: 4 })) if (the[t] !== n) loi.push(`thẻ ${t}: có ${the[t] || 0}, cần ${n}`);
if (loi.length) { console.log('CHƯA XUẤT ĐƯỢC:\n  ' + loi.join('\n  ')); process.exit(1); } console.log('đủ nhóm, đủ thẻ', JSON.stringify(the)); if (kiem) process.exit(0);
fs.mkdirSync(noi, { recursive: true }); for (const [ten, f] of [['Terrain', 'Dat'], ['Map3', 'Canh'], ...S.map(t => [t, t])]) execFileSync(process.execPath, [path.join(import.meta.dirname, '../tach-quai.mjs'), vao, ten, path.join(noi, `Map3_${f}.rbxm`)], { stdio: 'inherit' });
