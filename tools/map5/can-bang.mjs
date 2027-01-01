// Thử cân bằng Map 5 bằng bài mô phỏng nhịp có sẵn (tests/lib/sim-nhip.luau), chỉ thay chỗ đứng của trại, rương, boss.
// node tools/map5/can-bang.mjs <thư mục chép src/shared và tests, đường dẫn không dấu>. Không sửa src/, tests/ trong repo.
import { readFileSync, writeFileSync, copyFileSync } from 'node:fs'
import { execFile } from 'node:child_process'
import { promisify } from 'node:util'
const D = process.argv[2], thay = (s, a, b) => { if (!s.includes(a)) throw Error('bài mô phỏng đã đổi, không thấy: ' + a); return s.replace(a, b) }
let s = readFileSync(D + '/tests/lib/sim-nhip.luau', 'utf8')
s = thay(s, 'local S = {}', `local S = { kieu = "gan", lo = { true, true } }
local P = require("./phac5")
local LINH = { { 2, 1, 1 }, { 3, 1, 0 }, { 3, 1, 1 } }
local gan = {}
for i, d in P.diem do
	local o: any = { id = d.id, loai = d.loai, x = d.x, z = d.z, y = 0, i = 100 + i, ngay = d.ngay, ph = d.ph, noc = d.noc }
	if d.loai == "Trai" then local q = LINH[d.bac] o.quan = { Bac = d.bac, Linh = q[1], Cho = q[2], Xa = q[3], TinhNhue = d.bac == 3 } end
	table.insert(gan, o)
end
B.plan = function(seed) return { seed = seed, o = gan, xuatPhat = S.xp or { x = 0, z = 1500 } } end
D.DIEM.Ruong = {}
for i, r in P.ruong do D.DIEM.Ruong[i] = { i = i, x = r.x, z = r.z, cao = 0, Bac = r.bac, Kieu = r.kieu, ph = r.ph, noc = r.noc } end
D.DIEM.BossNho = setmetatable({}, { __index = function() return {} end })
-- phường lộ ngày 1 thì ngày 2 bị vùi, và ngược lại
local function mo(o, day) if o.ph < 0 then return true end local lo = (S.lo[o.ph + 1] == true) == (day == 1) return lo == not o.noc end`)
s = thay(s, 'and math.abs(o.y - c.cao) < 30', 'and o.ph == c.ph and (o.noc == true) == (c.noc == true)')
s = thay(s, '(o.ngay or 1) <= day and', '(o.ngay or 1) <= day and mo(o, day) and not (S.kieu == "ria" and o.ph >= 0 and not o.noc) and')
s = thay(s, 'if mo and day == 1 and visits == 3 and o.khu == "mo" then', 'if S.kieu == "phuong" and o.ph >= 0 and not o.noc then d *= 0.35 end\n\t\t\t\t\tif false then')
s = s.replace('mo: boolean?, ngan', 'mo_: boolean?, ngan').replace('and not (o.khu == "mo" and mo == false)', '')
writeFileSync(D + '/tests/lib/sim5.luau', s); copyFileSync(new URL('phac.luau', import.meta.url), D + '/tests/lib/phac5.luau')
const bai = k => `local KIEU = "${k}"
local S = require("./lib/sim5") local Night = require("../src/shared/NightConfig")
local CAP = { { 1, 2 }, { 1, 3 }, { 1, 4 }, { 2, 3 }, { 2, 4 }, { 3, 4 } }
local XP = { { x = 0, z = 1600 }, { x = 0, z = -1620 }, { x = 1600, z = 300 }, { x = -1600, z = 250 }, { x = 1500, z = 1500 }, { x = -1500, z = -1500 } }
for _, k in { ({ gan = { "gan", "gặp đâu ghé đó" }, phuong = { "phuong", "săn phường lộ" }, ria = { "ria", "né hẳn phường" } })[KIEU] } do
	S.kieu = k[1]
	print("== " .. k[2] .. " | lệch so với chỉ số boss được cân: máu, sát thương | cấp | bậc vũ khí | chỗ ghé")
	for team = 1, 3 do
		local sum, lo, hi = { {}, {}, {} }, { 9, 9, 9 }, { -9, -9, -9 }
		for i = 1, 3 do sum[i] = { hp = 0, dmg = 0, lv = 0, tier = 0, v = 0 } end
		for _, c in CAP do
			S.lo = { c[1] == 1, c[1] == 2 or c[2] == 2, c[1] == 3 or c[2] == 3, c[2] == 4 }
			local mot = { 0, 0, 0 }
			for seed = 1, 120 do S.xp = XP[seed % 6 + 1]
				for i, r in S.match(seed, team) do local t, n = sum[i], 720
					t.hp += r.mods.hpMax / n t.dmg += r.mods.dmg / n t.lv += r.level / n t.tier += r.tier / n t.v += r.visits / n mot[i] += r.mods.dmg / 120 end
			end
			for i = 1, 3 do local w = mot[i] / Night[i].who.dmg - 1 lo[i] = math.min(lo[i], w) hi[i] = math.max(hi[i], w) end
		end
		for i, t in sum do local w = Night[i].who
			print(("đội %d đêm %d | %+3.0f%% %+3.0f%% (6 cặp phường: %+.0f%% tới %+.0f%%) | %.1f | %.1f | %.1f"):format(team, i, (t.hp / w.hpMax - 1) * 100, (t.dmg / w.dmg - 1) * 100, lo[i] * 100, hi[i] * 100, t.lv, t.tier, t.v)) end
	end
end`
// ba lối chơi chạy song song
const ra = await Promise.all(['gan', 'phuong', 'ria'].map(k => { writeFileSync(`${D}/tests/can-bang-5-${k}.luau`, bai(k)); return promisify(execFile)('D:/tools/luau/luau.exe', [`tests/can-bang-5-${k}.luau`], { cwd: D, encoding: 'utf8' }) }))
console.log(ra.map(r => r.stdout).join(''))
