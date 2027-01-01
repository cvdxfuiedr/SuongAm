// Chép bo-cuc.json thành bảng Luau cho game đọc: node tools/map1/xuat-bo-cuc.mjs
// Sửa vị trí thì sửa bo-cuc.json rồi chạy lại, đừng sửa tay src/shared/Map1Data.luau. Thêm --kiem: chỉ so, lệch thì báo lỗi
import fs from 'node:fs';
import path from 'node:path';
const D = import.meta.dirname, ra = path.join(D, '../../src/shared/Map1Data.luau');
const b = JSON.parse(fs.readFileSync(path.join(D, 'bo-cuc.json'), 'utf8'));
const lua = v => v === null || v === undefined ? 'nil' : typeof v === 'string' ? JSON.stringify(v)
  : typeof v !== 'object' ? String(v) : Array.isArray(v) ? '{ ' + v.map(lua).join(', ') + ' }'
  : '{ ' + Object.entries(v).filter(([, x]) => x !== undefined).map(([k, x]) => `${k} = ${lua(x)}`).join(', ') + ' }';
const bang = (ten, ds, note) => `M.${ten} = { -- ${note}\n${ds.map(x => '\t' + lua(x) + ',').join('\n')}\n}\n`;
const chon = (o, ...k) => Object.fromEntries(k.filter(x => o[x] !== undefined).map(x => [x, o[x]]));
const dem = {}, diem = {};
for (const { canh, loai, ...d } of b.diem) { dem[loai] = (dem[loai] || 0) + 1; (diem[loai] ??= []).push({ i: dem[loai], ...d }); }
const tam = diem.TamBanDo[0]; delete diem.TamBanDo;
let s = `-- TỰ SINH từ tools/map1/bo-cuc.json bằng tools/map1/xuat-bo-cuc.mjs, ĐỪNG SỬA TAY.
-- Map 1 "${b.ten}": x sang đông, z xuống nam, tâm map (0, 0), cao so với mặt phố.
local M: any = {}
M.TEN = ${lua(b.ten)}
M.HALF = ${b.canh_map / 2}
M.TAM = { x = ${tam.x}, z = ${tam.z}, cao = ${tam.cao} }
`;
s += '-- mốc của map: loại -> { i = số thứ tự trong loại, x, z, cao, ... }. Tên mốc = loại + i. Trường viết hoa chép thành thuộc tính của mốc\nM.DIEM = {} :: any\n';
for (const k in diem) s += bang('DIEM.' + k, diem[k], diem[k].length + ' chỗ');
s += bang('KHU', b.khu.map(k => chon(k, 'ten', 'x', 'z', 'r', 'doKho')), 'khu lớn có tên');
s += bang('NOI', b.noi.map(k => chon(k, 'ten', 'x', 'z', 'r')), 'chỗ nhỏ có tên');
s += bang('VIEN', b.vien, 'viền map, đa giác { x, z }');
s += bang('TANG', b.tang.map(k => chon(k, 'ten', 'cao', 'suon', 'vung')), 'mặt đất cao thấp, suon = bề rộng dốc ngoài mép (0 = vách đứng)');
s += bang('NUOC', b.nuoc.map(k => chon(k, 'ten', 'rong', 'sau', 'bo', 'diem')), 'nước nông lội được, không độc');
s += bang('TUONG', b.tuong.map(k => chon(k, 'day', 'diem')), 'tường thành, day = bề dày');
s += bang('DUONG', b.duong.map(k => chon(k, 'rong', 'kieu', 'diem')), 'đường: lat = lát đá, mon = lối mòn');
s += bang('CAU_DAN', b.dai.map(k => chon(k, 'rong', 'diem', 'gay')), 'cầu dẫn nước, gay = { x, z, nửa dài } đoạn đã sập');
s += bang('LOI_TAT', b.loiTat.map(k => chon(k, 'ten', 'tu', 'den')), 'lối tắt vào thành');
s += bang('MOC_NHIN', b.moc.map(k => chon(k, 'ten', 'x', 'z', 'cao', 'rong', 'chinh')), 'công trình cao nhìn từ xa');
s += '\nreturn M\n';
if (process.argv[2] === '--kiem') { const ok = fs.existsSync(ra) && fs.readFileSync(ra, 'utf8').replace(/\r\n/g, '\n') === s; console.log(ok ? 'PASS Map1Data khớp bo-cuc.json' : 'FAIL Map1Data cũ, chạy lại tools/map1/xuat-bo-cuc.mjs'); process.exit(ok ? 0 : 1); }
fs.writeFileSync(ra, s); console.log(ra, (s.length / 1024).toFixed(0) + ' KB', JSON.stringify(dem));
