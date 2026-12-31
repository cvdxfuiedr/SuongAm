-- Độ khó boss nhỏ Rừng Tro Tàn. Mỗi con một spec riêng cho chạy song song.
local K = require("../../src/shared/LootLogic")
local S = require("./sim-canh")
-- ===== độ khó: cùng thước đo với boss ngoài map =====
local H = { "TienPhong", "ThoSan", "ThoKhacAn", "KichSi" }
local function gear(level, tier) return function(id) local s = K.new(id); s.level, s.weapons[1].tier = level, tier; return K.mods(s) end end
local ban = nil
local function row(kind, bac, level, tier, team, skill, runs)
	local win, secs, lost, n = 0, 0, 0, 0
	for h = 1, 4 do for i = 1, runs do
		local hs = {}
		for j = 1, team do hs[j] = H[(h + j - 2) % 4 + 1] end
		local r, t, men = S.fight({ kind = kind, ban = ban, day = 1, bac = bac, heroes = hs, skill = skill, seed = i * 10 + h, mods = gear(level, tier), secs = 180 })
		n += 1; secs += t; win += r == "thắng" and 1 or 0
		for _, q in men do lost += q.lost / q.f.hpMax / #men end
	end end
	print(("  %-14s bậc %d | đội %d cấp %d né %.0f%%: thắng %3.0f%%, %3.0f giây, mỗi người mất %3.0f%% máu"):format(kind, bac, team, level, skill * 100, win / n * 100, secs / n, lost / n * 100))
	return win / n, secs / n, lost / n
end
return function(id, di, nhe) -- nhe: boss Map 3 đã giảm máu sau lần chơi thử 1, hạ nhanh hơn
	local giay, mat = nhe and 22 or 30, nhe and 0.3 or 0.4
	ban = di -- con đi cùng (Cặp Thợ Lặn)
	local w1, s1, l1 = row(id, 1, 4, 2, 1, 0.5, 8)
	local w3 = row(id, 1, 4, 2, 3, 0.5, 4)
	local ok = w1 >= 0.7 and l1 >= mat and l1 <= 0.95 and w3 >= 0.9 and s1 >= giay and s1 <= 95
	print((ok and "PASS" or "FAIL") .. " | " .. id .. ": một mình thắng được mà phải tốn máu, đội thì chắc hơn")
	print(ok and "KẾT QUẢ: 1 PASS, 0 FAIL" or "KẾT QUẢ: 0 PASS, 1 FAIL")
	if not ok then error("có test FAIL") end
end
