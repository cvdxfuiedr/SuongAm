// Sinh bản ĐẦU của art/GiaoDien.rbxm: bảng mẫu giao diện (thư mục Mau) và ô trống cho icon (thư mục Icon), giống hệt hình game đang có. File đã có thì BỎ QUA, không ghi đè.
// Chạy:             node tools/tao-giao-dien.mjs [--ra <file khác>]
// Làm lại:          node tools/tao-giao-dien.mjs --lam-lai     (MẤT mọi sửa tay trong file đó)
// Số liệu đọc từ Theme.KHUNG, Theme.ICON (src/shared/Theme.luau). Thêm mẫu mới: thêm ở đó, sinh ra file khác bằng --ra rồi chép mẫu mới sang file đang dùng.
import fs from 'node:fs'; import path from 'node:path'; import { execFileSync } from 'node:child_process';
const root = path.resolve(import.meta.dirname, '..'), tmp = path.join(root, 'tmp', 'giao-dien'), arg = process.argv.slice(2);
const out = arg.includes('--ra') ? path.resolve(arg[arg.indexOf('--ra') + 1]) : path.join(root, 'art', 'GiaoDien.rbxm');
if (fs.existsSync(out) && !arg.includes('--lam-lai')) { console.log('BỎ QUA (đã có):', out); process.exit(0); }
fs.mkdirSync(tmp, { recursive: true });

// ===== đọc Theme =====
fs.writeFileSync(path.join(tmp, 'doc.luau'), `local T = require("../../src/shared/Theme")
local function json(v)
	if type(v) == "table" then
		local out = {}
		if #v > 0 then for _, x in v do table.insert(out, json(x)) end return "[" .. table.concat(out, ",") .. "]" end
		for k, x in v do table.insert(out, json(k) .. ":" .. json(x)) end
		return "{" .. table.concat(out, ",") .. "}"
	end
	return type(v) == "string" and '"' .. v:gsub("\\n", "\\\\n") .. '"' or tostring(v)
end
print(json({ KHUNG = T.KHUNG, ICON = T.ICON, NEN = T.NEN }))`);
const T = JSON.parse(execFileSync('D:\\tools\\luau\\luau.exe', [path.join(tmp, 'doc.luau')], { cwd: tmp, encoding: 'utf8' }));

// ===== dựng mẫu: cùng cách với GiaoDien.dung trong src/client/GiaoDien.luau =====
const mau = c => c.map(v => v / 255), u2 = (xs, xo, ys, yo) => ({ UDim2: [[xs, xo], [ys, yo]] }), FONT = w => ({ Font: { family: 'rbxasset://fonts/families/Nunito.json', weight: w, style: 'Normal' } });
const boVien = (goc, vien) => ({ ...(goc ? { UICorner: { $className: 'UICorner', $properties: { CornerRadius: { UDim: goc } } } } : {}), ...(vien ? { [vien[3] || 'UIStroke']: { $className: 'UIStroke', $properties: { Color: mau(vien[0]), Thickness: vien[1], Transparency: vien[2], ApplyStrokeMode: 'Border' } } } : {}) });
const nhan = (chu, z) => ({ BackgroundTransparency: 1, BorderSizePixel: 0, ZIndex: z, FontFace: FONT('ExtraBold'), TextColor3: mau(chu[0]), TextStrokeTransparency: 0.6, Text: chu[1], TextSize: 15 });
function dung(d) {
  const lop = d.lop || 'Frame', la = lop === 'TextLabel', con = {}; // tên trùng nhau thì rojo bỏ mất, nên mỗi con 1 tên
  if (d.day) { const [c, tr, goc, tron] = d.day; con.Day = { $className: 'Frame', $properties: { AnchorPoint: tron ? [0.5, 0.5] : [0, 0], Position: tron ? u2(0.5, 0, 0.5, 0) : u2(0, 0, 0, 0), Size: u2(0.7, 0, tron ? 0.7 : 1, 0), BackgroundColor3: mau(c), BackgroundTransparency: tr, BorderSizePixel: 0, ZIndex: 5 }, ...boVien(goc) }; }
  if (d.chu && !la) con.Chu = { $className: 'TextLabel', $properties: { Size: u2(1, 0, 1, 0), ...nhan(d.chu, d.day ? 8 : 5) } };
  for (const [i, c] of (d.con || []).entries()) con[c.ten] = { $className: 'Frame', $properties: { AnchorPoint: [0.5, 0.5], Position: u2(0.5 + c.x, 0, 0.5 + c.y, 0), Size: u2(c.phu ? 1 : 0, c.w, c.phu ? 1 : 0, c.h), Rotation: c.xoay || 0, ZIndex: i + 1, BackgroundColor3: mau(c.mau), BorderSizePixel: 0 }, ...boVien(c.goc, c.vien) };
  return { $className: lop, $properties: { BackgroundColor3: mau(d.nen || T.NEN), BackgroundTransparency: d.trong, BorderSizePixel: 0, ...(d.cuon ? { ScrollBarImageColor3: mau(d.cuon) } : {}), ...(lop === 'TextButton' ? { Text: '' } : {}), ...(la ? { ...nhan(d.chu, 1) } : {}) }, ...boVien(d.goc, d.vien), ...con };
}

// ===== xếp thành bảng cho dễ xem: từng nhóm, từ trái sang phải, tên nằm trên mẫu =====
const n = Math.round, RONG = 1240, Mau = { $className: 'Folder' }, Icon = { $className: 'Folder' }, ChuThich = { $className: 'Folder' };
let x = 12, y = 8, cao = 0, so = 0;
const xuong = () => { x = 12; y += cao; cao = 0; };
const ghi = (chu, px, py, w, h, co, c, them = {}) => { ChuThich['Dong' + ++so] = { $className: 'TextLabel', $properties: { Position: u2(0, px, 0, py), Size: u2(0, w, 0, h), BackgroundTransparency: 1, FontFace: FONT('Bold'), Text: chu, TextSize: co, TextColor3: mau(c), TextXAlignment: 'Left', ...them } }; };
const tieuDe = chu => { xuong(); ghi(chu, 12, y + 4, 700, 18, 14, [255, 176, 78]); y += 24; };
function dat(kho, ten, nut, w, h) {
  const o = Math.max(w, ten.length * 5.7 + 2) + 10; if (x + o > RONG) xuong();
  ghi(ten, x, y, n(o), 13, 10, [170, 172, 180]); nut.$properties.Position = u2(0, x, 0, y + 15); nut.$properties.Size = u2(0, w, 0, h); kho[ten] = nut; x += n(o); cao = Math.max(cao, h + 25);
}
for (const [nhom, ten] of [['Nut', 'NÚT'], ['Thanh', 'THANH'], ['Khung', 'BẢNG, KHUNG'], ['Dau', 'BẢN ĐỒ, DẤU'], ['Chu', 'CHỮ (chỉ lấy font và màu viền chữ)']]) { tieuDe(ten); for (const d of T.KHUNG.filter(d => d.nhom === nhom)) dat(Mau, d.ten, dung(d), d.co[0], d.co[1]); }
tieuDe('ICON (điền ảnh vào ô Image, để trống thì game dùng chữ / hình cũ)');
for (const [ten] of T.ICON) dat(Icon, ten, { $className: 'ImageLabel', $properties: { BackgroundColor3: [1, 1, 1], BackgroundTransparency: 0.88, BorderSizePixel: 0, Image: '', ScaleType: 'Fit' } }, 40, 40);
xuong();
const Nen = { $className: 'Frame', $properties: { Size: u2(0, RONG + 12, 0, y + 6), BackgroundColor3: mau([44, 47, 56]), BorderSizePixel: 0, ZIndex: 0 } };
const tree = { $className: 'ScreenGui', $properties: { ZIndexBehavior: 'Sibling', ResetOnSpawn: false, DisplayOrder: 100 }, ChuThich: { ...ChuThich, Nen }, Mau, Icon };

const pj = path.join(tmp, 'GiaoDien.project.json'); fs.writeFileSync(pj, JSON.stringify({ name: 'GiaoDien', tree }));
execFileSync('D:\\tools\\rojo\\rojo.exe', ['build', pj, '-o', out], { stdio: 'inherit' });
console.log(`TẠO: ${out} | ${T.KHUNG.length} mẫu, ${T.ICON.length} icon, bảng ${RONG + 12} x ${Math.round(y + 6)} chấm`);
