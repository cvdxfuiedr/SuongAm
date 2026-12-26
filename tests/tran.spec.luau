-- Cả trận 2 ngày + trại nghỉ: đồ, cấp, Đốm Sáng tới từng đêm có đúng chỉ số mà boss được cân theo (NightConfig.who) không. Kèm luật cổng sảnh, lái buôn.
local K = require("../src/shared/LootLogic")
local Lv = require("../src/shared/LevelLogic")
local C = require("../src/shared/CombatConfig")
local R = require("../src/shared/RunConfig")
local Night = require("../src/shared/NightConfig")
local pass, fail = 0, 0
local function check(name, ok, d)
	if ok then pass += 1 else fail += 1 end
	print(("%s | %s%s"):format(ok and "PASS" or "FAIL", name, d ~= nil and (" | " .. tostring(d)) or ""))
end

-- ===== chỉ số lúc vào từng đêm =====
-- Bước 9 đổi: trước đây giả lập 5 trại + 5 rương trên map nhỏ, giờ đi trên bố cục map lớn (lib/sim-nhip), trung bình của đội 1, 2, 3 người
local S = require("./lib/sim-nhip")
local N = 150
local function table3(name, cham)
	print(("\n  %s (%d lượt mỗi cỡ đội)"):format(name, N))
	print("  đêm | cấp  | máu (đích)  | sát thương (đích) | bình (đích) | bậc vũ khí")
	local sum = {}
	for i = 1, 3 do sum[i] = { lv = 0, hp = 0, dmg = 0, fl = 0, tier = 0 } end
	for team = 1, 3 do for seed = 1, N do
		for i, r in S.match(seed, team, cham) do
			local t, n = sum[i], N * 3
			t.lv += r.level / n; t.hp += r.mods.hpMax / n; t.dmg += r.mods.dmg / n; t.fl += r.mods.flasks / n; t.tier += r.tier / n
		end
	end end
	for i, t in sum do
		local w = Night[i].who
		print(("  %d   | %4.1f | %3.0f (%d)   | x%.2f (x%.2f)     | %.1f (%d)     | %.1f"):format(i, t.lv, t.hp, w.hpMax, t.dmg, w.dmg, t.fl, w.flasks, t.tier))
	end
	return sum
end

local mid = table3("vừa phải", nil)
for i, t in mid do
	local w = Night[i].who
	local a, b = t.hp / w.hpMax - 1, t.dmg / w.dmg - 1
	check(("đêm %d: máu và sát thương lệch không quá 12%% so với NightConfig"):format(i), math.abs(a) <= 0.12 and math.abs(b) <= 0.12, ("%+.0f%% %+.0f%%"):format(a * 100, b * 100))
	check(("đêm %d: đủ bình"):format(i), math.abs(t.fl - w.flasks) < 0.6, ("%.1f"):format(t.fl))
end
local slow = table3("chậm: mỗi chỗ mất thêm 50 giây", 60)
local fast = table3("giỏi: không ngó nghiêng", 0)
check("người chậm vẫn còn cửa, người giỏi không quá trớn", slow[3].dmg > Night[3].who.dmg * 0.7 and fast[3].dmg < Night[3].who.dmg * 1.35, ("%.2f / %.2f"):format(slow[3].dmg, fast[3].dmg))
check("càng về sau càng mạnh", mid[1].hp < mid[2].hp and mid[2].hp < mid[3].hp and mid[1].dmg < mid[2].dmg and mid[2].dmg < mid[3].dmg)

-- ===== thưởng boss đêm =====
do
	local ok, seen = true, {}
	for id = 1, 2000 do
		for n = 1, 2 do
			local o = K.nightReward(7, n, id)
			ok = ok and #o == 3 and o[1].kind == "vukhi" and o[2].kind == "bua"
			for _, x in o do
				if x.item then seen[n .. x.item.tier] = true; ok = ok and x.item.tier >= n + 1 end
			end
		end
	end
	check("thưởng đêm: đủ 3 món, bậc cao", ok and seen["24"] and not seen["14"] and not seen["22"])
	local a, b = K.nightReward(7, 1, 5), K.nightReward(7, 1, 5)
	check("cùng trận cùng người thì ra cùng món", a[1].item.id == b[1].item.id and a[2].fx == b[2].fx)
end

-- ===== lái buôn =====
do
	local a, b = K.shop(3, 9), K.shop(3, 9)
	check("hàng theo seed: 3 bùa khác nhau", #a.charms == 3 and a.charms[1].fx == b.charms[1].fx and a.charms[1].fx ~= a.charms[2].fx and a.charms[2].fx ~= a.charms[3].fx and a.charms[1].fx ~= a.charms[3].fx)
	local s = K.new()
	local ok, why = K.buy(s, a, "bua", 1)
	check("thiếu Đốm Sáng thì không bán", not ok and why == "thieu" and #s.charms == 0)
	s.souls = 5000
	ok, why = K.buy(s, a, "mai")
	check("chưa đủ cấp thì không mài", not ok and why == "cap" and s.souls == 5000 and s.weapons[1].tier == 1)
	s.level = 6
	check("mài lên 1 bậc, trừ đúng giá", K.buy(s, a, "mai") and s.weapons[1].tier == 2 and s.souls == 5000 - K.PRICE.mai[2])
	check("mài tiếp tới bậc mà cấp cho phép rồi thôi", K.buy(s, a, "mai") and s.weapons[1].tier == 3 and not K.buy(s, a, "mai"))
	s.weapons[1] = { id = "GuomDai", tier = 3, fx = "mau", val = K.FX.mau.val[3] }
	s.level = Lv.TIER_AT[4]
	check("mài thì hiệu ứng phụ cũng lên", K.buy(s, a, "mai") and s.weapons[1].val == K.FX.mau.val[4])
	ok, why = K.buy(s, a, "mai")
	check("hết bậc thì thôi", not ok and why == "max")
	s.souls = 5000
	check("bùa mua 1 lần", K.buy(s, a, "bua", 2) and #s.charms == 1 and s.charms[1].fx == a.charms[2].fx and not K.buy(s, a, "bua", 2) and #s.charms == 1)
	local before = K.mods(s).flasks
	check("bình mua 1 lần", K.buy(s, a, "binh") and K.mods(s).flasks == before + 1 and not K.buy(s, a, "binh") and K.mods(s).flasks == before + 1)
	s.prayed = K.MAX_FLASKS - C.FLASKS
	ok, why = K.buy(s, b, "binh")
	check("đủ trần bình thì không bán", not ok and why == "max" and not b.flask)
	local souls, bad = s.souls, false
	for _, row in { { "bua", 9 }, { "bua", 0 / 0 }, { "bua", "1" }, { "bua" }, { "x" }, {}, { 5, 1 }, { "bua", 1.5 } } do bad = bad or K.buy(s, a, row[1], row[2]) end
	check("lệnh bậy bạ thì không mất gì", not bad and s.souls == souls)
end

-- ===== cổng ở sảnh =====
do
	local rec, G = {}, R.GATE
	check("chưa ai vào vòng", R.gate(rec, 0, 3, 100) == nil and rec.first == nil)
	check("1/3 người: chờ 30 giây", R.gate(rec, 1, 3, 100) == 100 + G.wait and R.gate(rec, 2, 3, 110) == 100 + G.wait)
	check("đủ người: còn 5 giây", R.gate(rec, 3, 3, 112) == 112 + G.hold and R.gate(rec, 3, 3, 114) == 112 + G.hold)
	check("1 người bước ra: quay về mốc 30 giây", R.gate(rec, 2, 3, 115) == 100 + G.wait)
	check("đủ người lúc sắp hết giờ thì không chờ lâu thêm", R.gate(rec, 3, 3, 128) == 100 + G.wait)
	check("ra hết thì tính lại", R.gate(rec, 0, 3, 129) == nil and R.gate(rec, 1, 1, 140) == 140 + G.hold)
end
check("seed 2 ngày khác nhau, ngày 1 giữ seed trận", R.daySeed(7, 1) == 7 and R.daySeed(7, 2) ~= 7 and R.daySeed(7, 3) ~= R.daySeed(7, 2))
print(("KẾT QUẢ: %d PASS, %d FAIL"):format(pass, fail))
if fail > 0 then error("có test FAIL") end
