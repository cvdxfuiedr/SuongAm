// Vòng kín động tác: đọc ngược art/mau/KhungDongTac.rbxm và KhungDongTac10.rbxm thật, cho đi qua DongTacLogic y như game, so với dáng cũ ở 81 điểm u của MỌI động tác. Kèm soi khung: đủ khớp, tên đúng, Motor6D ráp khít.
import fs from 'node:fs'; import path from 'node:path'; import { execFileSync } from 'node:child_process';
const root = path.resolve(import.meta.dirname, '..'), tmp = path.join(root, 'tmp', 'khung-dt'); fs.mkdirSync(tmp, { recursive: true });
const ok = (n, v, x = '') => console.log(`${v ? 'PASS' : 'FAIL'} | ${n} | ${x}`);
function doc(file, dau = '') { // dau: đầu mã riêng của mỗi file, để ghép hai file không trùng mã
  const pj = path.join(tmp, 'doc.project.json'), xml = path.join(tmp, 'doc.rbxmx'); fs.writeFileSync(pj, JSON.stringify({ name: 'Doc', tree: { $path: file } })); execFileSync('D:/tools/rojo/rojo.exe', ['build', pj, '-o', xml], { stdio: 'pipe' });
  const top = { kids: [] }, st = [top], so = (s, k) => +(s.match(new RegExp(`<${k}>([^<]*)<`))?.[1] ?? 0);
  for (const m of fs.readFileSync(xml, 'utf8').replace(/referent="/g, 'referent="' + dau).replace(/(<Ref name="\w+">)(?!null)([^<]+)/g, '$1' + dau + '$2').matchAll(/<Item class="(\w+)" referent="([^"]*)">\s*<Properties>([\s\S]*?)<\/Properties>|<\/Item>/g)) {
    if (!m[1]) { st.pop(); continue; } const it = { cls: m[1], ref: m[2], kids: [], up: st.at(-1), cf: {}, p: {} };
    for (const c of m[3].matchAll(/<CoordinateFrame name="(\w+)">([\s\S]*?)<\/CoordinateFrame>/g)) it.cf[c[1]] = ['X', 'Y', 'Z', 'R00', 'R01', 'R02', 'R10', 'R11', 'R12', 'R20', 'R21', 'R22'].map(k => so(c[2], k));
    for (const c of m[3].matchAll(/<(\w+) name="(\w+)">([^<]*)<\/\1>/g)) it.p[c[2]] = c[3]; it.name = it.p.Name ?? ''; it.up.kids.push(it); st.push(it);
  }
  return top.kids[0];
}
const all = (it, f, out = []) => { for (const k of it.kids) { if (f(k)) out.push(k); all(k, f, out); } return out; }, kid = (it, n) => it.kids.find(k => k.name === n);
const goc = doc(path.join(root, 'art', 'mau', 'KhungDongTac.rbxm'), 'A'), goc10 = doc(path.join(root, 'art', 'mau', 'KhungDongTac10.rbxm'), 'B'), kho = { kids: [...kid(goc, 'DongTac').kids, ...kid(goc10, 'DongTac').kids] }, rigs = [...goc.kids, ...goc10.kids].filter(k => k.cls === 'Model');

// ===== khung =====
const mul = (a, b) => { const r = [0, 0, 0]; for (let i = 0; i < 3; i++) r[i] = a[i] + a[3 + i * 3] * b[0] + a[4 + i * 3] * b[1] + a[5 + i * 3] * b[2]; for (let i = 0; i < 3; i++) for (let j = 0; j < 3; j++) r.push(a[3 + i * 3] * b[3 + j] + a[4 + i * 3] * b[6 + j] + a[5 + i * 3] * b[9 + j]); return r; };
let hong = [], ho = 0, nMotor = 0;
for (const r of rigs) {
  const parts = all(r, k => k.cf.CFrame && /Part$/.test(k.cls)), theoRef = new Map(parts.map(p => [p.ref, p])), motors = all(r, k => k.cls === 'Motor6D'), noi = all(r, k => k.cls === 'Weld' || k.cls === 'Motor6D'), ten = {}; nMotor += motors.length;
  for (const p of parts) if (motors.some(m => m.p.Part0 === p.ref || m.p.Part1 === p.ref)) { if (ten[p.name]) hong.push(`${r.name}: hai khối ${p.name}`); ten[p.name] = p; }
  for (const j of noi) { const a = theoRef.get(j.p.Part0), b = theoRef.get(j.p.Part1); if (!a || !b) { hong.push(`${r.name}.${j.name}: đứt`); continue; } const x = mul(a.cf.CFrame, j.cf.C0), y = mul(b.cf.CFrame, j.cf.C1); ho = Math.max(ho, ...x.map((v, i) => Math.abs(v - y[i]))); }
  const con = new Set(noi.map(j => j.p.Part1)); for (const p of parts) if (p.name !== 'HumanoidRootPart' && !con.has(p.ref)) hong.push(`${r.name}: ${p.name} không nối vào đâu`);
  if (noi.length !== parts.length - 1) hong.push(`${r.name}: ${parts.length} khối mà ${noi.length} mối nối`);
  if (parts.filter(p => p.p.Anchored === 'true').map(p => p.name).join() !== 'HumanoidRootPart') hong.push(`${r.name}: chỉ HumanoidRootPart được neo`);
  if (!r.kids.some(k => k.cls === 'AnimationController' || k.cls === 'Humanoid')) hong.push(`${r.name}: thiếu bộ diễn`);
  const save = kid(r, 'AnimSaves'), noiCat = save && kho.kids.find(k => k.ref === save.p.Value); if (!noiCat || noiCat.p.Value !== r.ref) hong.push(`${r.name}: AnimSaves trỏ sai`);
  for (const p of all(noiCat ?? { kids: [] }, k => k.cls === 'Pose')) if (!ten[p.name]) { hong.push(`${r.name}: động tác nhắc ${p.name} mà khung không có`); break; }
}
ok('khung: khối nào cũng nối, tên không trùng, động tác nằm đúng chỗ Animation Editor tìm', !hong.length, hong.slice(0, 5).join(' | ') || `${rigs.length} khung, ${nMotor} khớp`);
ok('khung: Motor6D, Weld ráp khít', ho < 2e-3, 'hở nhất ' + ho.toFixed(5));
let leKhung = 0; for (const k of all(kho, k => k.cls === 'Keyframe')) leKhung = Math.max(leKhung, Math.abs(k.p.Time * 120 - Math.round(k.p.Time * 120))); ok('mốc nào cũng rơi đúng khung hình 1/120 giây', leKhung < 1e-3, leKhung);

// ===== vòng kín =====
const lua = it => `G.cay("${it.cls}","${it.name}",{${it.cls === 'Keyframe' ? 'Time=' + it.p.Time : it.cls === 'KeyframeSequence' ? 'Loop=' + it.p.Loop : it.cls === 'Pose' ? `CFrame=G.tuBang({${it.cf.CFrame}}),Weight=${it.p.Weight},EasingStyle={Value=${it.p.EasingStyle}},EasingDirection={Value=${it.p.EasingDirection}}` : ''}},{${it.kids.map(lua).join(',')}})`;
const seqs = kho.kids.flatMap(f => f.kids.map(s => [f, s]));
fs.writeFileSync(path.join(tmp, 'vong-kin.luau'), `local G = require("../../tests/dong-tac.khung")
local D, P = require("../../src/shared/DongTacLogic"), require("../../src/shared/Poses")
D.dungCFrame(G, G.quay)
local ds = {}
${kho.kids.map(f => `do local k = {}\n${f.kids.map(s => `;(function() table.insert(k, ${lua(s)}) end)()`).join('\n')}\ntable.insert(ds, G.cay("Folder","${f.name}",nil,k)) end`).join('\n')}
local loi = D.nap(G.cay("Folder", "DongTac", nil, ds))
print((#loi == 0 and "PASS" or "FAIL") .. " | game đọc hết, không kêu chỗ nào | " .. D.so .. " động tác " .. table.concat(loi, " | ", 1, math.min(5, #loi)))
local te, teO, xa, thieu, n, nhay = 0, "", 0, {}, 0, 0
for id, bo in D.BO do
	for name, track in bo.dang do
		for _, vk in { "", "_GuomDai", "_RiuLon", "_GiaoDai", "_DaoGam", "_KiemBan", "_BuaTa", "_LuoiHai" } do
			local clip = D.lay(id, name .. vk)
			if not clip then
				if vk == "" or id == "NGUOI" and (name:match("^light%d$") or name == "heavy") then table.insert(thieu, id .. "/" .. name .. vk) end
				continue
			end
			n += 1
			for i = 0, 80 do
				local u = i / 40
				local cu, moi
				if name == "dodge" then cu, moi = P.eval(track, u / 2), D.mau(clip, u / 2 * clip.dai)
				elseif name == "guc" then cu, moi = P.eval(track, u % 2), D.theoVong(clip, u / 2)
				elseif D.GIU[name] then cu, moi = P.eval(track, u), D.theoGiay(clip, u / 2 * clip.dai)
				else cu, moi = P.eval(track, u), D.theoU(clip, u) end
				local cao = cu.cao
				cu.cao = nil
				local xet = {}
				for k in cu do xet[k] = true end
				for k in moi do if k ~= "dongTac" then xet[k] = true end end
				if id == "NGUOI" then for k in cu do if not moi[k] then table.insert(thieu, name .. "." .. k) end end end
				for k in xet do
					local y = (k == "CaNguoi" or id == "NGUOI" and k == "Root") and cao or 0
					local g, d = G.lech(G.new(0, y, 0) * D.xoay(cu[k] or { 0, 0, 0 }), moi[k] or G.new(0, 0, 0))
					xa = math.max(xa, d)
					if g > te then te, teO = g, id .. "/" .. name .. vk .. " " .. k .. " u=" .. u end
				end
				if not xet.CaNguoi and id ~= "NGUOI" then xa = math.max(xa, math.abs(cao)) end
			end
		end
	end
end
print((#thieu == 0 and "PASS" or "FAIL") .. " | động tác nào cũng có mặt | " .. n .. " " .. table.concat(thieu, " ", 1, math.min(8, #thieu)))
print((te < 0.75 and xa < 0.01 and "PASS" or "FAIL") .. (" | xuất ra đọc lại: lệch nhất %.3f độ (%s), %.5f stud"):format(te, teO, xa))
`);
console.log(execFileSync('D:/tools/luau/luau.exe', [path.join(tmp, 'vong-kin.luau')], { encoding: 'utf8', maxBuffer: 1 << 26 }).trim());
const trong = doc(path.join(root, 'art', 'DongTac.rbxm')), tenDung = [...new Set(kid(goc, 'DongTac').kids.map(k => k.name.replace(/^NGUOI_.*/, 'NGUOI')))].sort();
ok('art/DongTac.rbxm có đủ thư mục', trong.name === 'DongTac' || trong.kids.length > 0 ? tenDung.every(n => kid(trong, n)?.cls === 'Folder') : false, trong.kids.length);
