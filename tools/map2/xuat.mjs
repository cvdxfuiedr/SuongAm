// Xuất Map 2 cho bên code: lấy từng phần ra khỏi XemMap2.rbxlx đã lưu, ghi vào art/Map2_*.rbxm. Mẫu ghép: tools/map2/map2.project.json
// node tools/map2/xuat.mjs [place.rbxlx]
import { execFileSync } from 'node:child_process';
const place = process.argv[2] || 'XemMap2.rbxlx';
for (const [ten, ra] of [['Terrain', 'Dat'], ['Map2', 'Canh'], ['ThoiTiet', 'ThoiTiet'], ['XaGan', 'XaGan'], ['TiengMap', 'TiengMap']]) execFileSync(process.execPath, ['tools/tach-quai.mjs', place, ten, `art/Map2_${ra}.rbxm`], { stdio: 'inherit' });
