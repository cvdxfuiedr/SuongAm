// Lấy một thư mục hình (có khối gộp) ra khỏi place đã lưu, ghi thành file art/*.rbxm. Khối gộp chỉ Studio dựng được nên phải đi đường này.
// node tools/tach-quai.mjs <place.rbxlx> <tên thư mục trong place> <file ra .rbxm>
import fs from 'node:fs'; import path from 'node:path'; import { execFileSync } from 'node:child_process';
const [place, ten, ra] = process.argv.slice(2), root = path.resolve(import.meta.dirname, '..'), tmp = path.join(root, 'tmp', 'tach'); fs.mkdirSync(tmp, { recursive: true });
const s = fs.readFileSync(place, 'latin1'), dau = s.indexOf(`<string name="Name">${ten}</string>`); if (dau < 0) throw new Error('không thấy ' + ten);
const tu = s.lastIndexOf('<Item ', dau), re = /<Item |<\/Item>/g; re.lastIndex = tu; let sau = 0, den = -1; for (let m; (m = re.exec(s));) { sau += m[0] === '<Item ' ? 1 : -1; if (!sau) { den = re.lastIndex; break; } }
let khuc = s.slice(tu, den).replace(/<Item class="PackageLink"[\s\S]*?<\/Item>/g, '');
const can = new Set([...khuc.matchAll(/<(?:SharedString|NetAssetRef) name="[^"]*">([^<]*)</g)].map(m => m[1].trim())), kho = s.indexOf('<SharedStrings>'), chung = [];
for (const m of s.slice(kho).matchAll(/<SharedString md5="([^"]*)">[^<]*<\/SharedString>/g)) if (can.has(m[1])) { chung.push(m[0]); can.delete(m[1]); }
can.delete(''); if (can.size) console.log('thiếu chuỗi chung', can.size);
// lưới của khối gộp nằm ở SolidMeshHolder: thiếu là vào game khối tàng hình
const xml = path.join(tmp, ten + '.rbxmx'), pj = path.join(tmp, ten + '.project.json'); fs.writeFileSync(xml, Buffer.from(`<roblox version="4">${khuc}<SharedStrings>${chung.join('')}</SharedStrings></roblox>`, 'latin1'));
fs.writeFileSync(pj, JSON.stringify({ name: ten, tree: { $path: xml } })); execFileSync('D:/tools/rojo/rojo.exe', ['build', pj, '-o', path.resolve(ra)], { stdio: 'inherit' });
console.log(ra, (fs.statSync(ra).size / 1024).toFixed(0) + ' KB, khối gộp', (khuc.match(/class="UnionOperation"/g) || []).length, 'part', (khuc.match(/class="(Wedge|CornerWedge)?Part"/g) || []).length); fs.rmSync(xml); fs.rmSync(pj);
