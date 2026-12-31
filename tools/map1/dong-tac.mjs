// Xuất động tác trong tools/map1/dong-tac.luau vào art/DongTac.rbxm rồi tự kiểm.   node tools/map1/dong-tac.mjs [--chi-kiem]
// Mở file đang có, chỉ thay hai thư mục LaoTuong, QuaChanSat và thêm thư mục trống cho con chưa có. Động tác của con khác giữ nguyên.
// luau.exe không mở được đường dẫn có dấu: script tự chép phần cần đọc sang D:/sa-dt-tam rồi chạy ở đó.
import fs from 'node:fs'; import path from 'node:path'; import { execFileSync } from 'node:child_process';
const root = path.resolve(import.meta.dirname, '../..'), TAM = 'D:/sa-dt-tam', ra = path.join(root, 'art', 'DongTac.rbxm'), chiKiem = process.argv.includes('--chi-kiem');
fs.mkdirSync(TAM + '/tools/map1', { recursive: true }); fs.mkdirSync(TAM + '/tests', { recursive: true });
fs.cpSync(path.join(root, 'src/shared'), TAM + '/src/shared', { recursive: true }); fs.copyFileSync(path.join(root, 'tools/map1/dong-tac.luau'), TAM + '/tools/map1/dong-tac.luau'); fs.copyFileSync(path.join(root, 'tests/dong-tac.khung.luau'), TAM + '/tests/dong-tac.khung.luau');
const luau = (ten, ma) => { fs.writeFileSync(`${TAM}/${ten}.luau`, ma); return execFileSync('D:/tools/luau/luau.exe', [`${TAM}/${ten}.luau`], { cwd: TAM, encoding: 'utf8', maxBuffer: 1 << 28 }); };
const JSONL = `local function json(v) if type(v) ~= "table" then return type(v) == "string" and '"' .. v .. '"' or tostring(v) end local o = {} if #v > 0 then for _, x in v do table.insert(o, json(x)) end return "[" .. table.concat(o, ",") .. "]" end for k, x in v do table.insert(o, '"' .. tostring(k) .. '":' .. json(x)) end return "{" .. table.concat(o, ",") .. "}" end\n`;
const D = JSON.parse(luau('xuat', JSONL + `
local R, A, MP, B, M, D = require("./tools/map1/dong-tac"), require("./src/shared/ArtNames"), require("./src/shared/MobPoses"), require("./src/shared/BossConfig"), require("./src/shared/MobConfig"), require("./src/shared/DongTacLogic")
local bo = {} for id in D.BO do table.insert(bo, id) end table.sort(bo)
local gio = {}
for name, a in B.get("LaoTuong").ATTACKS do gio[name] = { a.windup, a.recover } end
gio.QuaBo = { M.ATTACKS.QuaBo.windup, M.ATTACKS.QuaBo.recover }
local _, cha = MP.boPhan("QUA")
print(json({ R = R, bo = bo, gio = gio, cha = { LaoTuong = A.BOSS.LaoTuong.CHA, QuaChanSat = cha } }))`));
const RAD = Math.PI / 180, num = v => String(+v.toFixed(6)), CON = ['LaoTuong', 'QuaChanSat'];
const mt = ([x, y, z]) => { const [a, b, c] = [x, y, z].map(v => v * RAD), [s1, c1, s2, c2, s3, c3] = [Math.sin(a), Math.cos(a), Math.sin(b), Math.cos(b), Math.sin(c), Math.cos(c)]; return [c2 * c3, -c2 * s3, s2, c1 * s3 + s1 * s2 * c3, c1 * c3 - s1 * s2 * s3, -s1 * c2, s1 * s3 - c1 * s2 * c3, s1 * c3 + c1 * s2 * s3, c1 * c2]; }; // = CFrame.Angles
// bàn chân Lão Tướng: hông cao 4,3 stud, đế từ gót +0,8 tới mũi -1,3. Hạ người cho đế thấp nhất chạm đất
const chamDat = k => { let thap = 99; for (const n of ['ChanTrai', 'ChanPhai']) { const m = mt(k[n]); for (const z of [0.8, -1.3]) for (const x of [-0.4, 0.4]) thap = Math.min(thap, 4.3 + m[3] * x + m[4] * -4.3 + m[5] * z); } return Math.max(-2, -thap); };
let tag = 0; const cf = (p, m) => `<CoordinateFrame name="CFrame">${['X', 'Y', 'Z'].map((n, i) => `<${n}>${num(p[i])}</${n}>`).join('')}${m.map((v, i) => `<R${Math.floor(i / 3)}${i % 3}>${num(v)}</R${Math.floor(i / 3)}${i % 3}>`).join('')}</CoordinateFrame>`;
const item = (cls, name, props, kids = '') => `<Item class="${cls}" referent="D${++tag}"><Properties><string name="Name">${name}</string>${props}</Properties>${kids}</Item>`;
const KIEU = { v: [5, 2], n: [5, 0], c: [5, 1], t: [0, 0] }, FPS = 120, I = [1, 0, 0, 0, 1, 0, 0, 0, 1];
function xuat(con, ten, moc) {
  const giay = D.R.GIAY[ten], lap = !!D.R.LAP[ten], g = D.gio[ten], cha = D.cha[con], t = u => Math.round((giay ? u : u <= 1 ? u * g[0] : g[0] + (u - 1) * g[1]) * FPS) / FPS;
  const kf = moc.map(k => { const [st, dr] = KIEU[k.kieu], cao = k.cao ?? chamDat(k), nut = Object.keys(k).filter(n => Array.isArray(k[n])), e = `<token name="EasingDirection">${dr}</token><token name="EasingStyle">${st}</token><float name="Weight">1</float>`;
    const cay = p => item('Pose', p, cf([0, 0, 0], mt(k[p])) + e, nut.filter(n => cha[n] === p).map(cay).join(''));
    const goc = item('Pose', 'CaNguoi', cf([0, cao, k.z ?? 0], I) + e, nut.filter(n => !cha[n]).map(cay).join(''));
    return item('Keyframe', !giay && k.u === 1 ? 'Trung' : 'Keyframe', `<float name="Time">${t(k.u)}</float>`, item('Pose', 'HumanoidRootPart', cf([0, 0, 0], I) + '<token name="EasingDirection">0</token><token name="EasingStyle">0</token><float name="Weight">0</float>', goc)); });
  return item('KeyframeSequence', ten, `<bool name="Loop">${lap}</bool><token name="Priority">2</token>`, kf.join(''));
}
const rojo = (tree, out) => { fs.writeFileSync(TAM + '/x.project.json', JSON.stringify({ name: 'DongTac', tree })); execFileSync('D:/tools/rojo/rojo.exe', ['build', TAM + '/x.project.json', '-o', out], { stdio: ['ignore', 'ignore', 'inherit'] }); };
const tachXml = f => { const top = { kids: [] }, st = [top], x = fs.readFileSync(f, 'utf8'); for (const m of x.matchAll(/<Item class="(\w+)" referent="[^"]*">\s*<Properties>([\s\S]*?)<\/Properties>|<\/Item>/g)) { if (!m[1]) { const it = st.pop(); it.xml = x.slice(it.dau, m.index + m[0].length); continue; } const it = { cls: m[1], ten: m[2].match(/name="Name">([^<]*)/)?.[1], props: m[2], kids: [], dau: m.index }; st.at(-1).kids.push(it); st.push(it); } return top.kids[0]; };
if (!chiKiem) {
  fs.copyFileSync(ra, TAM + '/cu.rbxm'); rojo({ $path: TAM + '/cu.rbxm' }, TAM + '/cu.rbxmx'); const cu = tachXml(TAM + '/cu.rbxmx');
  const giu = new Map(cu.kids.map(k => [k.ten, k])), con = [...new Set([...giu.keys(), ...D.bo])].sort();
  fs.writeFileSync(TAM + '/DongTac.rbxmx', `<roblox version="4">${item('Folder', 'DongTac', '', con.map(n => CON.includes(n) ? item('Folder', n, '', Object.keys(D.R[n]).sort().map(t => xuat(n, t, D.R[n][t])).join('')) : giu.has(n) ? giu.get(n).xml.replace(/referent="/, 'referent="C' + ++tag) : item('Folder', n, '')).join(''))}</roblox>`);
  rojo({ $path: TAM + '/DongTac.rbxmx' }, ra); console.log(`đã ghi ${ra} | ${con.length} thư mục, giữ nguyên ${[...giu.values()].filter(k => k.kids.length && !CON.includes(k.ten)).length} thư mục có động tác của con khác, ${(fs.statSync(ra).size / 1024).toFixed(0)} KB`);
}

// ===== tự kiểm: đọc ngược file đã ghi bằng đúng DongTacLogic của game =====
fs.copyFileSync(ra, TAM + '/moi.rbxm'); rojo({ $path: TAM + '/moi.rbxm' }, TAM + '/moi.rbxmx');
const goc = tachXml(TAM + '/moi.rbxmx'), so = (s, k) => s.match(new RegExp(`name="${k}">([^<]*)<`))?.[1] ?? 0;
const lua = it => `G.cay("${it.cls}","${it.ten}",{${it.cls === 'Keyframe' ? 'Time=' + so(it.props, 'Time') : it.cls === 'KeyframeSequence' ? 'Loop=' + so(it.props, 'Loop') : it.cls === 'Pose' ? `CFrame=G.tuBang({${[...it.props.matchAll(/<(?:X|Y|Z|R\d\d)>([^<]*)</g)].map(m => m[1])}}),Weight=${so(it.props, 'Weight')},EasingStyle={Value=${so(it.props, 'EasingStyle')}},EasingDirection={Value=${so(it.props, 'EasingDirection')}}` : ''}},{${it.kids.map(lua).join(',')}})`;
console.log(luau('kiem', `local G = require("./tests/dong-tac.khung")
local D, P, MP, A = require("./src/shared/DongTacLogic"), require("./src/shared/Poses"), require("./src/shared/MobPoses"), require("./src/shared/ArtNames")
D.dungCFrame(G, G.quay)
local ds = {}
${goc.kids.map(f => `do local k = {}\n${f.kids.map(s => `;(function() table.insert(k, ${lua(s)}) end)()`).join('\n')}\ntable.insert(ds, G.cay("Folder","${f.ten}",nil,k)) end`).join('\n')}
local loi, hong = D.nap(G.cay("Folder", "DongTac", nil, ds)), 0
local function ok(n, v, x) if not v then hong += 1 end print((v and "PASS | " or "FAIL | ") .. n .. " | " .. tostring(x or "")) end
ok("game đọc hết", #loi == 0, D.so .. " động tác " .. table.concat(loi, " | "))
-- khớp (stud, đo trong art/LaoTuong.rbxm, art/Map1_Quai2.rbxm) và các đầu nhọn cần theo dõi, tính từ khớp
local KH = {
	LaoTuong = { Than = { 0, 4.3, 0 }, Dau = { 0, 8.3, 0 }, TayTrai = { -2, 7.8, 0 }, TayPhai = { 2, 7.8, 0 }, ChanTrai = { -0.9, 4.3, 0 }, ChanPhai = { 0.9, 4.3, 0 }, Guom = { 2.4, 3.8, -0.1 }, Giao = { 2.4, 3.8, -0.1 } },
	QuaChanSat = { Than = { 0, 2.6, 0.2 }, Dau = { 0, 3.9, -1 }, CanhTrai = { -0.5, 3.7, -0.3 }, CanhPhai = { 0.5, 3.7, -0.3 }, CanhTraiNgoai = { -3, 3.7, -0.3 }, CanhPhaiNgoai = { 3, 3.7, -0.3 }, ChanTrai = { -0.5, 2.4, 0.1 }, ChanPhai = { 0.5, 2.4, 0.1 } } }
local NHON = { LaoTuong = { Guom = { 0, 8.6, 0 }, Giao = { 0, 10.1, 0 }, TayPhai = { 0.4, -4.8, 0 }, TayTrai = { -0.4, -4.8, 0 }, ChanTrai = { 0, -4.3, -1.3 }, ChanPhai = { 0, -4.3, -1.3 }, Dau = { 0, 2.4, 0 } },
	QuaChanSat = { CanhTraiNgoai = { -2.8, 0, 1 }, CanhPhaiNgoai = { 2.8, 0, 1 }, ChanTrai = { -0.3, -2.4, -0.8 }, ChanPhai = { 0, -2.4, -0.8 }, Dau = { 0, 0.4, -2.1 } } }
local _, chaQua = MP.boPhan("QUA")
local CHA = { LaoTuong = A.BOSS.LaoTuong.CHA, QuaChanSat = chaQua }
local function dung(id, d, ten) -- khung của một bộ phận
	local dad, k = CHA[id][ten], KH[id][ten]
	local r = d[ten] or G.new(0, 0, 0)
	if dad then local q = KH[id][dad] return dung(id, d, dad) * G.new(k[1] - q[1], k[2] - q[2], k[3] - q[3]) * r end
	return (d.CaNguoi or G.new(0, 0, 0)) * G.new(k[1], k[2], k[3]) * r
end
local function chot(id, d) local o = {} for n, v in NHON[id] do o[n] = dung(id, d, n) * G.new(v[1], v[2], v[3]) end return o end
local function dangCu(p) local o = {} for n, g in p do if n ~= "cao" then o[n] = D.xoay(g) end end o.CaNguoi = G.new(0, p.cao or 0, 0) return o end
for _, id in { "LaoTuong", "QuaChanSat" } do
	local cu, ten = id == "LaoTuong" and P.LaoTuong or MP.QUA, {}
	for n in cu do table.insert(ten, n) end
	table.sort(ten)
	for _, n in ten do
		local clip = D.lay(id, n)
		if not clip then print("---- | " .. id .. "/" .. n .. " để dáng trong code") continue end
		if not D.GIU[n] then
			local a, b = chot(id, table.clone(D.theoU(clip, 1))), chot(id, dangCu(P.eval(cu[n], 1)))
			local te, o, xuong = 0, "", 0
			for k in a do if k:sub(1, 4) ~= "Chan" and not ((k == "Guom" and n:sub(1, 4) ~= "Guom") or (k == "Giao" and n:sub(1, 4) ~= "Giao")) then xuong = math.max(xuong, math.abs(a[k].Y - b[k].Y)) local d = math.sqrt((a[k].X - b[k].X) ^ 2 + (a[k].Z - b[k].Z) ^ 2) if d > te then te, o = d, k end end end
			ok(id .. "/" .. n .. ": lúc trúng, đầu vũ khí đúng chỗ code đo tầm", te < 0.1 and xuong < 1, ("lệch ngang %.2f stud %s, thấp cao %.2f"):format(te, o, xuong))
		end
		-- 121 điểm: không giật, không chìm, chân không lơ lửng
		local truoc, nhanh, noi, thap, day, cao, bay = nil, 0, "", 9, "", 0, 0
		for i = 0, 120 do
			local u = i / 60
			local d = table.clone(D.GIU[n] and D.theoGiay(clip, u / 2 * clip.dai) or D.theoU(clip, u))
			local c = chot(id, d)
			for k, v in c do
				local dung_ = not (k == "Guom" and n:sub(1, 4) ~= "Guom" and not D.GIU[n]) and not (k == "Giao" and n:sub(1, 4) ~= "Giao" and not D.GIU[n])
				if dung_ and v.Y < thap then thap, day = v.Y, k .. (" u=%.2f"):format(u) end
			end
			local chan = math.min(c.ChanTrai.Y, c.ChanPhai.Y)
			if chan > bay then bay = chan end
			if truoc then for k, v in d do if type(v) == "table" and k ~= "Guom" and k ~= "Giao" then local g = G.lech(truoc[k], v) if g > nhanh then nhanh, noi = g, k .. (" u=%.2f"):format(u) end end end end
			truoc = d
		end
		print(("     | %s/%s: %.2f giây | thấp nhất %.2f (%s) | mũi chân cao nhất %.2f | nhanh nhất %.0f độ mỗi 1/60 (%s)"):format(id, n, clip.dai, thap, day, bay, nhanh, noi))
	end
end
ok("vòng lặp khép kín", (function() for _, x in { "Dung", "Di" } do local c = D.lay("QuaChanSat", x) local a = table.clone(D.mau(c, 0)) local b = D.mau(c, c.dai) for k, v in a do if type(v) == "table" and G.lech(v, b[k]) > 0.2 then return false end end end return true end)())
print(hong == 0 and "ĐẠT" or "HỎNG " .. hong)`).trim());
