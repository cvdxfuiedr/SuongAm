// Xem mọi dáng của một boss mà không cần Studio (dùng được cho boss bất kỳ trong ArtNames.BOSS).
// node tools/xem-dang.mjs CapChoXich            mọi dáng, mỗi dáng 1 hàng: đầu đòn, giơ, sắp trúng, TRÚNG (u = 1), sau trúng
// node tools/xem-dang.mjs MeDamLay Dung Vo      chỉ vài dáng, ảnh to hơn
// Kèm bảng điểm thấp nhất của từng chân (và bộ phận nào chạm / thụt xuống đất): số âm là lún, dương nhiều là lơ lửng.
// Hình lấy từ art/<boss>.rbxm, góc xoay từ src/shared/Poses.luau. Ảnh ra tmp/dang/<boss>-truoc.png (chéo trước mặt) và -ngang.png (nhìn ngang hông).
import fs from 'node:fs'; import path from 'node:path'; import { execFileSync } from 'node:child_process';
const root = path.resolve(import.meta.dirname, '..'), [boss, ...only] = process.argv.slice(2), dir = path.join(root, 'tmp', 'dang'); fs.mkdirSync(dir, { recursive: true });
const art = path.join(root, 'art', boss + '.rbxm'); if (!fs.existsSync(art)) throw new Error('Không có ' + art);
const pj = path.join(dir, boss + '.project.json'), xml = path.join(dir, boss + '.rbxmx');
fs.writeFileSync(pj, JSON.stringify({ name: boss, tree: { $path: art } })); execFileSync('D:/tools/rojo/rojo.exe', ['build', pj, '-o', xml]);
const luau = path.join(dir, boss + '.luau');
fs.writeFileSync(luau, `local P, A = require("../../src/shared/Poses"), require("../../src/shared/ArtNames").BOSS["${boss}"]
print("CHA " .. table.concat(A.BO_PHAN, " "))
for a, b in A.CHA do print("NOI " .. a .. " " .. b) end
for name, track in P["${boss}"] do
	for i, u in #track == 1 and { 0 } or { 0, 0.5, 0.9, 1, 1.4 } do
		local out = {}
		for k, v in P.eval(track, u) do table.insert(out, ("%q:[%s]"):format(k, type(v) == "table" and table.concat(v, ",") or v)) end
		print("DANG " .. name .. " " .. u .. " {" .. table.concat(out, ",") .. "}")
	end
end`);
const lines = execFileSync('D:/tools/luau/luau.exe', [luau], { encoding: 'utf8' }).split(/\r?\n/), rows = {}, dad = {}; let order = [];
for (const l of lines) { const [k, a, b, c] = l.split(' '); if (k === 'CHA') order = l.split(' ').slice(1); if (k === 'NOI') dad[a] = b; if (k === 'DANG' && (!only.length || only.includes(a))) (rows[a] ||= []).push([+b, JSON.parse(c)]); }
const list = Object.entries(rows).filter(r => r[1].length > 1), one = Object.entries(rows).filter(r => r[1].length === 1);
if (one.length) list.push([one.map(r => r[0]).join('+'), one.map(r => r[1][0])]);
const job = path.join(dir, boss + '.json'); fs.writeFileSync(job, JSON.stringify({ boss, order, dad, rows: list, xml, out: dir }));
execFileSync('D:/tools/Blender/blender.exe', ['-b', '-P', path.join(root, 'tools/xem-dang.py'), '--', job], { stdio: ['ignore', 'ignore', 'inherit'] });
list.forEach((r, i) => console.log(`hàng ${i + 1}: ${r[0]}`)); console.log(['truoc', 'ngang'].map(n => path.join(dir, `${boss}-${n}.png`)).join('\n'));
console.log(fs.readFileSync(path.join(dir, `${boss}-thap.txt`), 'utf8'));
for (const f of [path.join(dir, `${boss}-thap.txt`), pj, xml, luau, job]) fs.rmSync(f);
