// Vẽ ba icon bản đồ DiaDiem_Trai, DiaDiem_BossNho, DiaDiem_LaiBuon bằng tấm phẳng cạnh sắc.   node tools/map1/icon-ban-do.mjs
// Ra hai bản cùng hình: khối Frame tên Net nằm sẵn trong art/GiaoDien.rbxm (mở file có sẵn, chỉ thay ba icon này), và ảnh nền trong 256 x 256 trong art/icon/ để dành cho lúc tải ảnh lên Roblox.
// Màu nền chính trùng COLOR trong src/client/BanDoView.luau, để chú thích và dấu cũ không lệch nghĩa.
import fs from 'node:fs'; import path from 'node:path'; import { execFileSync } from 'node:child_process';
const root = path.resolve(import.meta.dirname, '../..'), tmp = path.join(root, 'tmp', 'icon'), file = path.join(root, 'art', 'GiaoDien.rbxm'); fs.mkdirSync(tmp, { recursive: true }); fs.mkdirSync(path.join(root, 'art/icon'), { recursive: true });
const TOI = [26, 23, 27], DONG = [214, 166, 90];
// mỗi nét: [màu, tâm x, tâm y, rộng, cao, xoay theo chiều kim đồng hồ], khổ 256
const HINH = {
  Trai: (C = [226, 128, 108], T = [148, 72, 62]) => [ // lều chữ A, cọc bắt chéo, khe cửa tối
    [T, 98, 160, 52, 128, 28], [T, 158, 160, 52, 128, -28], [TOI, 128, 182, 34, 84, 0],
    [C, 84, 120, 36, 236, 28.4], [C, 172, 120, 36, 236, -28.4], [C, 60, 220, 104, 28, 0], [C, 196, 220, 104, 28, 0]],
  BossNho: (C = [255, 148, 92], T = [168, 82, 48]) => [ // sọ vát cạnh, mắt xếch, vết nứt. Không sừng: sừng là của boss ngoài map
    [C, 128, 34, 128, 28, 0], [C, 128, 92, 196, 100, 0], [T, 128, 148, 196, 20, 0], [C, 128, 162, 148, 40, 0], [T, 128, 188, 108, 14, 0], [C, 128, 216, 108, 44, 0],
    [TOI, 82, 108, 62, 44, 16], [TOI, 174, 108, 62, 44, -16], [TOI, 128, 152, 26, 26, 45], [TOI, 106, 218, 11, 42, 0], [TOI, 150, 218, 11, 42, 0], [TOI, 150, 42, 11, 46, 24]],
  LaiBuon: (C = [150, 206, 150], T = [82, 130, 90]) => [ // túi tiền thắt dây đồng, đồng xu trước bụng
    [T, 96, 48, 32, 66, -28], [T, 160, 48, 32, 66, 28], [C, 128, 54, 46, 60, 0], [DONG, 128, 90, 96, 22, 0],
    [C, 128, 116, 116, 32, 0], [C, 128, 148, 168, 36, 0], [C, 128, 194, 208, 62, 0], [T, 128, 234, 176, 22, 0],
    [TOI, 128, 176, 76, 76, 45], [DONG, 128, 176, 46, 46, 45]],
};
// ----- ảnh -----
const nen = Object.entries(HINH).map(([n, f]) => ({ n, net: f() })), ps = [`Add-Type -AssemblyName System.Drawing`];
for (const { n, net } of nen) {
  ps.push(`$b=New-Object System.Drawing.Bitmap 256,256;$g=[System.Drawing.Graphics]::FromImage($b);$g.SmoothingMode='AntiAlias';$g.Clear([System.Drawing.Color]::Transparent)`);
  for (const [c, x, y, w, h, a] of net) ps.push(`$g.ResetTransform();$g.TranslateTransform(${x},${y});$g.RotateTransform(${a});$k=New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(255,${c}));$g.FillRectangle($k,[single]${-w / 2},[single]${-h / 2},[single]${w},[single]${h});$k.Dispose()`);
  ps.push(`$g.Dispose();$b.Save('${path.join(root, 'art', 'icon', 'DiaDiem_' + n + '.png').replace(/'/g, "''")}',[System.Drawing.Imaging.ImageFormat]::Png);$b.Dispose()`);
}
fs.writeFileSync(path.join(tmp, 've.ps1'), '\ufeff' + ps.join('\n')); execFileSync('powershell', ['-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', path.join(tmp, 've.ps1')], { stdio: 'inherit' });
// ----- file giao diện -----
const rojo = (tu, ra) => { fs.writeFileSync(path.join(tmp, 'x.project.json'), JSON.stringify({ name: 'GiaoDien', tree: { $path: tu } })); execFileSync('D:/tools/rojo/rojo.exe', ['build', path.join(tmp, 'x.project.json'), '-o', ra], { stdio: ['ignore', 'ignore', 'inherit'] }); };
rojo(file, path.join(tmp, 'cu.rbxmx')); let x = fs.readFileSync(path.join(tmp, 'cu.rbxmx'), 'utf8').replace(/\r\n/g, '\n');
const dem = s => (s.match(/<Item class/g) || []).length, truoc = dem(x);
const tim = (s, ten, lop) => { const i = s.search(new RegExp(`<string name="Name">${ten}</string>`)); if (i < 0) return null; const a = s.lastIndexOf('<Item class="' + lop, i); let d = 0; for (const m of s.slice(a).matchAll(/<Item class|<\/Item>/g)) { d += m[0] === '</Item>' ? -1 : 1; if (!d) return [a, a + m.index + 7]; } };
for (const { n } of nen) { const t = tim(x, 'DiaDiem_' + n, 'ImageLabel'); if (t) x = x.slice(0, t[0]) + x.slice(t[1]); } // chạy lại thì thay bản cũ
let ref = 0; const u2 = (n, a, b, c, d) => `<UDim2 name="${n}"><XS>${a}</XS><XO>${b}</XO><YS>${c}</YS><YO>${d}</YO></UDim2>`, mau = (n, c) => `<Color3 name="${n}"><R>${c[0] / 255}</R><G>${c[1] / 255}</G><B>${c[2] / 255}</B></Color3>`, r4 = v => +(v / 256).toFixed(5);
const moi = nen.map(({ n, net }, i) => `<Item class="ImageLabel" referent="IC${++ref}"><Properties><string name="Name">DiaDiem_${n}</string>${mau('BackgroundColor3', [255, 255, 255])}<float name="BackgroundTransparency">0.88</float><int name="BorderSizePixel">0</int>${u2('Position', 0, [1080, 1124, 1168][i], 0, 919)}<token name="ScaleType">3</token>${u2('Size', 0, 40, 0, 40)}</Properties>${
  net.map(([c, cx, cy, w, h, a], k) => `<Item class="Frame" referent="IC${++ref}"><Properties><string name="Name">Net</string><Vector2 name="AnchorPoint"><X>0.5</X><Y>0.5</Y></Vector2>${mau('BackgroundColor3', c)}<int name="BorderSizePixel">0</int>${u2('Position', r4(cx), 0, r4(cy), 0)}<float name="Rotation">${a}</float>${u2('Size', r4(w), 0, r4(h), 0)}<int name="ZIndex">${k + 1}</int></Properties></Item>`).join('')}</Item>`).join('\n');
const o = tim(x, 'Icon', 'Folder'), cuoi = o[1] - 7; x = x.slice(0, cuoi) + moi + x.slice(cuoi); fs.writeFileSync(path.join(tmp, 'moi.rbxmx'), x);
rojo(path.join(tmp, 'moi.rbxmx'), file); rojo(file, path.join(tmp, 'lai.rbxmx')); const lai = fs.readFileSync(path.join(tmp, 'lai.rbxmx'), 'utf8');
// ----- tự kiểm: phần cũ còn nguyên từng thuộc tính, ba icon nằm đúng chỗ -----
const ke = (s, bo) => { const st = [], out = []; for (const m of s.matchAll(/<Item class="(\w+)"[^>]*>\s*<Properties>([\s\S]*?)<\/Properties>|<\/Item>/g)) { if (!m[1]) { st.pop(); continue; } st.push(m[2].match(/name="Name">([^<]*)/)?.[1]); if (bo && st.some(t => nen.some(({ n }) => t === 'DiaDiem_' + n))) continue; out.push(st.slice(1).join('/') + '|' + m[1] + '|' + m[2].replace(/<string name="Name">[^<]*<\/string>/, '').replace(/\s+/g, '')); } return out.sort(); };
const a = ke(fs.readFileSync(path.join(tmp, 'cu.rbxmx'), 'utf8'), true), b = ke(lai, true), khac = a.filter((v, i) => v !== b[i]);
console.log(a.length === b.length && !khac.length ? 'PASS' : 'FAIL', '| phần cũ giữ nguyên |', a.length, 'món', khac.slice(0, 2)); console.log(nen.every(({ n, net }) => dem(lai.slice(...tim(lai, 'DiaDiem_' + n, 'ImageLabel'))) === net.length + 1) ? 'PASS' : 'FAIL', '| đủ ba icon |', truoc, 'thành', dem(lai), 'món');
