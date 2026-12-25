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

-- ===== người chơi giả =====
local CAMPS = { { 1 }, { 1 }, { 1 }, { 2 }, { 2, true }, { 2 }, { 3, true }, { 3, true } } -- { Bac, có đội trưởng }, giống loot.spec
local CHESTS = { 1, 1, 1, 2, 2, 2, 2, 2, 3, 3, 3, 3 }

local function best(s) -- cầm món mạnh nhất cầm được
	for i, w in s.weapons do
		if K.tierNow(w, s.level) > K.tierNow(s.weapons[s.equip], s.level) then K.equip(s, i) end
	end
end
local function take(s, item) -- túi đầy thì đổi món yếu nhất không cầm trên tay
	if K.add(s, item) then return end
	local low
	for i, w in s.weapons do
		if i ~= s.equip and (not low or w.tier < s.weapons[low].tier) then low = i end
	end
	if s.weapons[low].tier < item.tier then K.replace(s, low, item) end
end
local function levels(s) while K.levelUp(s) do end end
local function pick(s, o) if o.kind == "bua" then table.insert(s.charms, o) else take(s, o.item) end end

-- 1 ngày farm. swap = có đổi sang vũ khí tốt hơn không
local function day(s, rand, seed, d, camps, chests, swap)
	local pool = table.clone(CAMPS)
	local function bac(b) return math.min(3, b + d - 1) end
	local function gain(n) s.souls += math.floor(n * K.mods(s).souls + 0.5) end
	for i = 1, math.max(camps, chests) do
		if i <= camps then
			local c = table.remove(pool, math.floor(rand() * #pool) + 1)
			local b = bac(c[1])
			for _ = 1, 3 do gain(K.mobSouls("LinhDaoNgu", false, b)) end
			if rand() < 0.5 then for _ = 1, 2 do gain(K.mobSouls("ChoTro", false, b)) end
			else for _ = 1, rand() < 0.5 and 1 or 2 do gain(K.mobSouls("XaThu", false, b)) end end
			if c[2] then
				gain(K.mobSouls("LinhDaoNgu", true, b))
				pick(s, K.reward(R.daySeed(seed, d), i, 1, b)[math.floor(rand() * 3) + 1])
			end
		end
		if i <= chests then
			local w, n = K.chest(R.daySeed(seed, d), "Ruong" .. i, 1, bac(CHESTS[math.floor(rand() * #CHESTS) + 1]))
			gain(n); take(s, w)
		end
		if i % 2 == 0 then levels(s) end
		if swap then best(s) end
	end
	levels(s)
	if swap then best(s) end
end

-- cả trận, trả về chỉ số lúc vào từng đêm
local function run(seed, camps, chests, swap1)
	local rand, s, out = K.rng("tran", seed), K.new(), {}
	for d = 1, 2 do
		day(s, rand, seed, d, camps, chests, d > 1 or swap1)
		if s.prayed + C.FLASKS < K.MAX_FLASKS then s.prayed += 1 end -- mỗi ngày ghé 1 nhà nguyện
		out[d] = { K.mods(s), s.level, s.weapons[s.equip].tier }
		s.souls += math.floor(K.NIGHT_SOULS[d] * K.mods(s).souls + 0.5)
		pick(s, K.nightReward(seed, d, 1)[math.floor(rand() * 3) + 1])
		best(s)
	end
	local shop = K.shop(seed, 1)
	if (K.sharpenCost(s) or 1e9) <= s.souls then K.buy(s, shop, "mai") end
	levels(s)
	best(s)
	K.buy(s, shop, "mai"); K.buy(s, shop, "bua", 1)
	out[3] = { K.mods(s), s.level, s.weapons[s.equip].tier }
	return out
end

local N = 2000
local function table3(name, camps, chests, swap1)
	print(("\n  %s (%d lượt)"):format(name, N))
	print("  đêm | cấp  | máu (đích)  | sát thương (đích) | bình (đích) | bậc vũ khí")
	local sum = {}
	for i = 1, 3 do sum[i] = { lv = 0, hp = 0, dmg = 0, fl = 0, tier = 0 } end
	for seed = 1, N do
		for i, r in run(seed, camps, chests, swap1) do
			local t = sum[i]
			t.lv += r[2] / N; t.hp += r[1].hpMax / N; t.dmg += r[1].dmg / N; t.fl += r[1].flasks / N; t.tier += r[3] / N
		end
	end
	for i, t in sum do
		local w = Night[i].who
		print(("  %d   | %4.1f | %3.0f (%d)   | x%.2f (x%.2f)     | %.1f (%d)     | %.1f"):format(i, t.lv, t.hp, w.hpMax, t.dmg, w.dmg, t.fl, w.flasks, t.tier))
	end
	return sum
end

local mid = table3("vừa phải: 5 trại + 5 rương mỗi ngày, ngày 1 vẫn dùng chùy đầu tiên như loot.spec", 5, 5, false)
for i, t in mid do
	local w = Night[i].who
	local a, b = t.hp / w.hpMax - 1, t.dmg / w.dmg - 1
	check(("đêm %d: máu và sát thương lệch không quá 12%% so với NightConfig"):format(i), math.abs(a) <= 0.12 and math.abs(b) <= 0.12, ("%+.0f%% %+.0f%%"):format(a * 100, b * 100))
	check(("đêm %d: đủ bình"):format(i), math.abs(t.fl - w.flasks) < 0.5)
end
table3("vừa phải, ngày 1 đã đổi vũ khí tốt hơn", 5, 5, true)
local slow = table3("chậm: 3 trại + 3 rương mỗi ngày", 3, 3, true)
local fast = table3("giỏi: 7 trại + 8 rương mỗi ngày", 7, 8, true)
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
