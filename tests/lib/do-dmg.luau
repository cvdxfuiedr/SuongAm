-- luau tests/lib/do-dmg.luau -a <con> <dmg thử>: tỉ lệ thắng, máu mất khi đổi sát thương của một con to (MobConfig.KINDS[con].dmg)
local a = { ... }
local S, M, K = require("./sim-canh"), require("../../src/shared/MobConfig"), require("../../src/shared/LootLogic")
local H, id = { "TienPhong", "ThoSan", "ThoKhacAn", "KichSi" }, a[1]
M.KINDS[id].dmg = tonumber(a[2]) or M.KINDS[id].dmg
local out = {}
for _, c in { { 1, 1, 3, 1, 1, 0.5 }, { 1, 1, 4, 2, 1, 0.5 }, { 1, 1, 4, 2, 2, 0.5 }, { 1, 1, 4, 2, 3, 0.5 }, { 1, 2, 1, 1, 1, 0.5 }, { 1, 2, 5, 2, 1, 0.5 }, { 1, 2, 8, 3, 1, 0.6 }, { 1, 2, 8, 3, 3, 0.6 }, { 2, 3, 12, 4, 1, 0.6 } } do -- ngày, bậc, cấp, bậc vũ khí, số người, né
	local win, lo, q = 0, 0, 0
	for h = 1, 4 do for i = 1, 20 do
		local hs = {}
		for j = 1, c[5] do hs[j] = H[(h + j - 2) % 4 + 1] end
		local r, _, men = S.fight({ kind = id, day = c[1], bac = c[2], heroes = hs, skill = c[6], seed = i * 10 + h, secs = 240, mods = function(x) local s = K.new(x); s.level, s.weapons[1].tier = c[3], c[4]; return K.mods(s) end })
		q += 1
		if r == "thắng" then win += 1 end
		for _, w in men do lo += w.lost / w.f.hpMax / #men end
	end end
	table.insert(out, ("b%d c%d/%d x%d %.0f%%(%.0f)"):format(c[2], c[3], c[4], c[5], win / q * 100, lo / q * 100))
end
print(("%-10s dmg %.2f | %s"):format(id, M.KINDS[id].dmg, table.concat(out, " | ")))
