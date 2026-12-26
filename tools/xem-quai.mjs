// Xem mọi dáng của một con quái (art/Quai.rbxm, art/SuKien.rbxm hoặc art/QuaiMoi.rbxm) mà không cần Studio. Bản dành cho quái của tools/xem-dang.mjs.
// node tools/xem-quai.mjs CanhMoBua              mọi dáng, mỗi dáng 1 hàng: đầu đòn, giơ, sắp trúng, TRÚNG (u = 1), sau trúng
// node tools/xem-quai.mjs KeSan Dung SanLao      chỉ vài dáng, ảnh to hơn
// Góc xoay lấy từ src/shared/MobPoses.luau. Ảnh ra tmp/dang/<quái>-truoc.png và -ngang.png
import fs from 'node:fs'; import path from 'node:path'; import { execFileSync } from 'node:child_process';
const root = path.resolve(import.meta.dirname, '..'), [kind, ...only] = process.argv.slice(2), dir = path.join(root, 'tmp', 'dang'); fs.mkdirSync(dir, { recursive: true });
const pj = path.join(dir, kind + '.project.json'), xml = path.join(dir, kind + '.rbxmx'); let item = null;
for (const f of ['Quai', 'SuKien', 'QuaiMoi']) { const art = path.join(root, 'art', f + '.rbxm'); if (item || !fs.existsSync(art)) continue;
  fs.writeFileSync(pj, JSON.stringify({ name: f, tree: { $path: art } })); execFileSync('D:/tools/rojo/rojo.exe', ['build', pj, '-o', xml]); const s = fs.readFileSync(xml, 'utf8');
  const st = []; for (const m of s.matchAll(/<Item class="\w+"[^>]*>|<\/Item>/g)) { if (m[0][1] !== '/') { st.push(m.index); continue; } const from = st.pop(); if (st.length === 1 && s.slice(from, from + 4000).match(/<string name="Name">([^<]*)</)?.[1] === kind) item = s.slice(from, m.index + 7); } }
if (!item) throw new Error('Không thấy mẫu ' + kind); fs.writeFileSync(xml, `<roblox version="4">${item}</roblox>`);
const luau = path.join(dir, kind + '.luau');
fs.writeFileSync(luau, `local P, E = require("../../src/shared/MobPoses"), require("../../src/shared/Poses")
local set = P.BO["${kind}"]
print("CHA " .. table.concat(P.THU[set] and P.PHAN_CHO or P.PHAN_NGUOI, " "))
for a, b in P.THU[set] and P.CHA_CHO or P.CHA_NGUOI do print("NOI " .. a .. " " .. b) end
for name, track in P[set] do
	for i, u in #track == 1 and { 0 } or { 0, 0.5, 0.9, 1, 1.4 } do
		local out = {}
		for k, v in E.eval(track, u) do table.insert(out, ("%q:[%s]"):format(k, type(v) == "table" and table.concat(v, ",") or v)) end
		print("DANG " .. name .. " " .. u .. " {" .. table.concat(out, ",") .. "}")
	end
end`);
const lines = execFileSync('D:/tools/luau/luau.exe', [luau], { encoding: 'utf8' }).split(/\r?\n/), rows = {}, dad = {}; let order = [];
for (const l of lines) { const [k, a, b, c] = l.split(' '); if (k === 'CHA') order = l.split(' ').slice(1); if (k === 'NOI') dad[a] = b; if (k === 'DANG' && (!only.length || only.includes(a))) (rows[a] ||= []).push([+b, JSON.parse(c)]); }
const list = Object.entries(rows).filter(r => r[1].length > 1), one = Object.entries(rows).filter(r => r[1].length === 1);
if (one.length) list.push([one.map(r => r[0]).join('+'), one.map(r => r[1][0])]);
const job = path.join(dir, kind + '.json'); fs.writeFileSync(job, JSON.stringify({ boss: kind, order, dad, rows: list, xml, out: dir }));
execFileSync('D:/tools/Blender/blender.exe', ['-b', '-P', path.join(root, 'tools/xem-dang.py'), '--', job], { stdio: ['ignore', 'ignore', 'inherit'] });
list.forEach((r, i) => console.log(`hàng ${i + 1}: ${r[0]}`)); console.log(['truoc', 'ngang'].map(n => path.join(dir, `${kind}-${n}.png`)).join('\n'));
for (const f of [path.join(dir, `${kind}-thap.txt`), pj, xml, luau, job]) fs.rmSync(f, { force: true });
