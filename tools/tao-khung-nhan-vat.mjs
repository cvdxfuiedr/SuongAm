// Sinh khung mẫu để vẽ 4 nhân vật: art/mau/KhungNhanVat.rbxm. Vẽ thêm khối vào từng bộ phận rồi lưu thành art/NhanVat.rbxm (xem docs/huong-dan-do-hoa.md).
// Chạy: node tools/tao-khung-nhan-vat.mjs      File đã có thì BỎ QUA. "NguoiMau" = người mẫu xám, game không bao giờ mặc nó.
import fs from 'node:fs'; import path from 'node:path'; import { execFileSync } from 'node:child_process';
const root = path.resolve(import.meta.dirname, '..'), tmp = path.join(root, 'tmp', 'khung-nv'), out = path.join(root, 'art', 'mau', 'KhungNhanVat.rbxm');
if (fs.existsSync(out)) { console.log('BỎ QUA (đã có):', out); process.exit(0); }
const src = f => fs.readFileSync(path.join(root, 'src', f), 'utf8');
const names = src('shared/ArtNames.luau').match(/A\.NHAN_VAT = \{([^}]*)\}/)[1].match(/\w+/g);
const REF = Object.fromEntries([...src('server/TrangPhuc.luau').match(/local REF = \{([^}]*)\}/)[1].matchAll(/(\w+) = ([\d.]+)/g)].map(m => [m[1], +m[2]]));
// [bộ phận, x, rộng, sâu]: xếp chồng từ bàn chân lên, cao lấy từ REF trong TrangPhuc.luau. Mặt nhìn -Z
const FOOT = 0.3, y = {}, H = n => REF[n] ?? FOOT;
const limb = [];
let top = 0; for (const n of ['Foot', 'LowerLeg', 'UpperLeg']) { const h = H('Left' + n); for (const [s, k] of [['Left', -1], ['Right', 1]]) limb.push([s + n, k * 0.5, top + h / 2, 1, h, 1]); top += h; }
for (const [n, w] of [['LowerTorso', 2], ['UpperTorso', 2]]) { limb.push([n, 0, top + H(n) / 2, w, H(n), 1]); top += H(n); }
limb.push(['Head', 0, top + 0.6, 1.2, 1.2, 1.2]);
let arm = top; for (const n of ['UpperArm', 'LowerArm', 'Hand']) { const h = H('Left' + n); for (const [s, k] of [['Left', -1], ['Right', 1]]) limb.push([s + n, k * 1.5, arm - h / 2, 1, h, 1]); arm -= h; }
const part = (size, pos, color, o = {}) => ({ $className: 'Part', $properties: { Size: size, Position: pos, Color: color.map(v => v / 255), Material: 'SmoothPlastic', Anchored: true, CanCollide: false, CastShadow: false, Transparency: o.tr ?? 0, Locked: o.khoa ?? false, TopSurface: 'Smooth', BottomSurface: 'Smooth' } });
const tree = { $className: 'Folder' };
names.forEach((name, i) => {
  const x0 = (i - (names.length - 1) / 2) * 7, man = tree[name] = { $className: 'Model' };
  for (const [n, x, cy, w, h, d] of limb) man[n] = { $className: 'Model', Khop: part([0.3, 0.3, 0.3], [x0 + x, cy, 0], [255, 0, 255], { tr: 1 }), NguoiMau: part([w * 0.98, h * 0.98, d * 0.98], [x0 + x, cy, 0], [150, 150, 154], { tr: 0.6, khoa: true }) };
});
fs.mkdirSync(tmp, { recursive: true }); fs.mkdirSync(path.dirname(out), { recursive: true });
const pj = path.join(tmp, 'KhungNhanVat.project.json'); fs.writeFileSync(pj, JSON.stringify({ name: 'KhungNhanVat', tree }));
execFileSync('D:/tools/rojo/rojo.exe', ['build', pj, '-o', out], { stdio: 'inherit' });
console.log(names.join(', '), '|', limb.length, 'bộ phận mỗi người, cao', (top + 1.2).toFixed(2));
