-- Địa điểm (hầm mộ, lò rèn, chìa, đá mài): chọn chỗ theo ngày, luật rèn, và mô phỏng nhịp đá mài + sức mạnh tới từng đêm khi có rẽ vào hầm, lò.
local D = require("../src/shared/DiaDiemLogic")
local K = require("../src/shared/LootLogic")
local Lv = require("../src/shared/LevelLogic")
local C = require("../src/shared/CombatConfig")
local F = require("../src/shared/FogLogic")
local R = require("../src/shared/RunConfig")
local Night = require("../src/shared/NightConfig")
local Chu = require("../src/shared/Chu/DiaDiem")
local pass, fail = 0, 0
local function check(name, ok, d)
	if ok then pass += 1 else fail += 1 end
	print(("%s | %s%s"):format(ok and "PASS" or "FAIL", name, d ~= nil and (" | " .. tostring(d)) or ""))
end

-- sân boss, đo từ TamBanDo (tests/dia-diem.mjs kiểm khớp với map)
local SITES = { { x = -80, z = -131 }, { x = 172, z = 40 }, { x = -25, z = 160 } }

-- ===== chọn chỗ =====
do
	local names = {}
	for i = 1, 14 do names[i] = "Ruong" .. i end
	local bad, hamUse, loUse, canhUse, chests, inside, loIn, both, n = "", { 0, 0, 0 }, table.create(#D.LO, 0), {}, {}, 0, 0, 0, 0
	local kinds = {}
	for seed = 1, 4000 do
		for si, site in SITES do
			local plan = F.plan(seed * 31, { x = 0, z = 0 }, site)
			local ring = plan.rings[2]
			local p, q = D.pick(seed * 31, ring, names), D.pick(seed * 31, ring, names)
			n += 1
			if #p.ham ~= D.OPEN or p.ham[1] >= p.ham[2] or #p.lo ~= 2 or p.lo[1] >= p.lo[2] then bad = "số chỗ" end
			if p.canh[p.ham[1]] == p.canh[p.ham[2]] or not p.canh[p.ham[1]] or not p.canh[p.ham[2]] then bad = "kẻ canh" end
			if p.ham[1] ~= q.ham[1] or p.ham[2] ~= q.ham[2] or p.lo[1] ~= q.lo[1] or p.lo[2] ~= q.lo[2] or p.chest ~= q.chest then bad = "không lặp lại được" end
			local a, b = D.LO[p.lo[1]], D.LO[p.lo[2]]
			if (a.x - b.x) ^ 2 + (a.z - b.z) ^ 2 < D.LO_XA ^ 2 then bad = "2 lò gần nhau" end
			local k = 0
			for _, i in p.ham do
				hamUse[i] += 1
				canhUse[p.canh[i]] = (canhUse[p.canh[i]] or 0) + 1
				local x, z = D.yard(D.HAM[i])
				if F.outside(ring, x, z) <= -D.SAN_R then k += 1 end
			end
			if k > 0 then inside += 1 end
			if k > 1 then both += 1 end
			if F.outside(ring, a.x, a.z) < -10 or F.outside(ring, b.x, b.z) < -10 then loIn += 1 end
			for _, i in p.lo do loUse[i] += 1 end
			chests[p.chest] = true
			kinds[table.concat(p.ham, "") .. "-" .. table.concat(p.lo, "") .. "-" .. si] = true
			for _, i in p.ham do -- lúc mở map: sương chưa có, chỗ nào cũng trong sáng
				if F.outside(plan.rings[1], D.HAM[i].x, D.HAM[i].z) > -40 then bad = "nằm trong sương lúc mở map" end
			end
		end
	end
	check("mỗi ngày 2 cửa khác nhau, 2 kẻ canh khác loại, 2 lò xa nhau, cùng seed ra y hệt", bad == "", bad)
	check("ngày nào cũng có 1 hầm với trọn sân đánh còn trong vòng 1", inside / n >= 0.97, ("%.1f%% (cả 2 hầm: %.0f%%)"):format(inside / n * 100, both / n * 100))
	check("ngày nào cũng có 1 lò còn trong vòng 1", loIn / n >= 0.99, ("%.1f%%"):format(loIn / n * 100))
	local lo, hi = math.huge, 0
	for _, v in loUse do lo, hi = math.min(lo, v), math.max(hi, v) end
	check("chỗ đặt nào cũng có lúc dùng", math.min(table.unpack(hamUse)) > n * 0.3 and lo > n * 0.1, "hầm " .. table.concat(hamUse, " ") .. ", lò " .. table.concat(loUse, " "))
	local c, ways = 0, 0
	for _ in chests do c += 1 end
	for _ in kinds do ways += 1 end
	check("chìa trong rương đổi chỗ, mỗi trận một kiểu", c == 14 and ways > 40, ways .. " kiểu bày")
	local e = {}
	for _, id in D.CANH do table.insert(e, canhUse[id] or 0) end
	check("3 kẻ canh ra đều", math.min(table.unpack(e)) > n * 0.6, table.concat(e, " "))
	local p = D.pick(7, nil, {})
	check("thiếu vòng sương, thiếu rương vẫn chọn được", #p.ham == 2 and #p.lo == 2 and p.chest == nil)
end

-- ===== đá mài và rèn =====
do
	local s = K.new()
	check("mới vào chưa có đá", s.stones == 0)
	local got, over = K.addStones(s, 3)
	check("nhận đá", got == 3 and over == 0 and s.stones == 3)
	got, over = K.addStones(s, 4)
	check("tối đa 5 viên, phần thừa trả ra", got == 2 and over == 2 and s.stones == K.MAX_STONES)
	local m = K.mark(s.weapons[1])
	local ok, why = K.forge(s, 1, m)
	check("chưa đủ cấp thì không rèn, không mất đá", not ok and why == "cap" and s.stones == 5)
	s.level = 3
	s.weapons[1] = { id = "ChuyDai", tier = 1, fx = "mau", val = K.FX.mau.val[1] }
	m = K.mark(s.weapons[1])
	check("lên Thép tốn 1 viên, hiệu ứng phụ lên theo", K.forge(s, 1, m) and s.stones == 4 and s.weapons[1].tier == 2 and s.weapons[1].val == K.FX.mau.val[2])
	ok, why = K.forge(s, 1, m)
	check("bấm liền 2 lần: lần sau thấy món đã đổi, không rèn thêm", not ok and why == "doi" and s.stones == 4 and s.weapons[1].tier == 2)
	s.level = 15
	check("lên Bạc 2 viên", K.forge(s, 1, K.mark(s.weapons[1])) and s.stones == 2 and s.weapons[1].tier == 3)
	ok, why = K.forge(s, 1, K.mark(s.weapons[1]))
	check("lên Hắc Kim cần 3 viên, thiếu thì báo thiếu", not ok and why == "thieu" and s.stones == 2)
	s.stones = 3
	check("đủ 3 viên thì lên", K.forge(s, 1, K.mark(s.weapons[1])) and s.stones == 0 and s.weapons[1].tier == 4)
	s.stones = 5
	ok, why = K.forge(s, 1, K.mark(s.weapons[1]))
	check("hết bậc thì thôi", not ok and why == "max" and s.stones == 5)
	-- túi dịch ô đúng lúc bấm: bảng đang chỉ ô 2, người chơi vừa bỏ ô 1
	s = K.new()
	s.level, s.stones = 15, 5
	K.add(s, { id = "GuomDai", tier = 1, fx = "mau", val = 0.06 })
	K.add(s, { id = "RiuLon", tier = 1, fx = "giap", val = 0.04 })
	K.equip(s, 3)
	m = K.mark(s.weapons[2])
	K.drop(s, 1)
	ok, why = K.forge(s, 2, m)
	check("túi vừa dịch ô: không rèn nhầm món khác", not ok and why == "doi" and s.stones == 5 and s.weapons[2].tier == 1)
	local bad = false
	for _, row in { { nil, m }, { 0, m }, { 9, m }, { 1.5, m }, { "1", m }, { 0 / 0, m }, { 1, nil }, { 1, 5 }, { 1, {} }, { {}, m } } do bad = bad or K.forge(s, row[1], row[2]) end
	check("lệnh bậy bạ thì không mất gì", not bad and s.stones == 5)
	local w = K.gift(3, 1, 9, 4)
	local same = K.gift(3, 1, 9, 4)
	local worst, silver = 4, true
	for i = 1, 3000 do for _, o in K.gift(i, i, 9, 4) do if o.item then worst = math.min(worst, o.item.tier) end end end
	for i = 1, 300 do silver = silver and #K.gift(i, 1, 9, i % 5) == 3 end
	check("thưởng bậc 4: 3 món, thấp nhất là Bạc, lặp lại được", #w == 3 and worst == 3 and silver and w[1].item.id == same[1].item.id)
	local hits = { 0, 0, 0 }
	for bac = 1, 3 do for i = 1, 6000 do if K.chestStone(i, "Ruong" .. i % 14, 5e6 + i, bac) then hits[bac] += 1 end end end
	check("đá trong rương đúng tỉ lệ", hits[1] == 0 and math.abs(hits[2] / 6000 - K.STONE_CHEST[2]) < 0.02 and math.abs(hits[3] / 6000 - K.STONE_CHEST[3]) < 0.02, table.concat(hits, " "))
end

-- ===== mô phỏng: người chơi giả như tests/tran.spec.luau, thêm chìa, hầm, lò =====
local CAMPS = { { 1 }, { 1 }, { 1 }, { 2 }, { 2, true }, { 2 }, { 3, true }, { 3, true } }
local CHESTS = { 1, 1, 1, 2, 2, 2, 2, 2, 3, 3, 3, 3 }
local function best(s)
	for i, w in s.weapons do
		if K.tierNow(w, s.level) > K.tierNow(s.weapons[s.equip], s.level) then K.equip(s, i) end
	end
end
local function take(s, item)
	if K.add(s, item) then return end
	local low
	for i, w in s.weapons do
		if i ~= s.equip and (not low or w.tier < s.weapons[low].tier) then low = i end
	end
	if s.weapons[low].tier < item.tier then K.replace(s, low, item) end
end
local function levels(s) while K.levelUp(s) do end end
local function pick(s, o) if o.kind == "bua" then table.insert(s.charms, o) else take(s, o.item) end end
local function forge(s) -- rèn món đang cầm tới khi hết đá, hết cấp
	while K.forge(s, s.equip, K.mark(s.weapons[s.equip])) do s.made = math.max(s.made or 1, s.weapons[s.equip].tier) end
end

-- plan = { camps, chests, ham = có vào hầm, lo = có ghé lò, swap1 = ngày 1 có đổi vũ khí }
local function run(seed, plan)
	local rand, s, out = K.rng("dia diem", seed), K.new(), {}
	for d = 1, 2 do
		local ds, pool = R.daySeed(seed, d), table.clone(CAMPS)
		local function bac(b) return math.min(3, b + d - 1) end
		local function gain(n) s.souls += math.floor(n * K.mods(s).souls + 0.5) end
		local swap, got, elites = d > 1 or plan.swap1, 0, 0
		local keys = 0
		for i = 1, math.max(plan.camps, plan.chests) do
			if i <= plan.camps then
				local c = table.remove(pool, math.floor(rand() * #pool) + 1)
				local b = bac(c[1])
				for _ = 1, 3 do gain(K.mobSouls("LinhDaoNgu", false, b)) end
				if rand() < 0.5 then for _ = 1, 2 do gain(K.mobSouls("ChoTro", false, b)) end
				else for _ = 1, rand() < 0.5 and 1 or 2 do gain(K.mobSouls("XaThu", false, b)) end end
				if c[2] then
					gain(K.mobSouls("LinhDaoNgu", true, b))
					pick(s, K.reward(ds, i, 1, b)[math.floor(rand() * 3) + 1])
					elites += 1
					if K.eliteStone(ds, elites, 1) then K.addStones(s, 1); got += 1 end
					if keys == 0 then keys = 1 end
				end
			end
			if i <= plan.chests then
				local b = bac(CHESTS[math.floor(rand() * #CHESTS) + 1])
				local w, n = K.chest(ds, "Ruong" .. i, 1, b)
				gain(n); take(s, w)
				if K.chestStone(ds, "Ruong" .. i .. seed, 1, b) then K.addStones(s, 1); got += 1 end
			end
			if i % 2 == 0 then levels(s) end
			if swap then best(s) end
			if plan.lo and i == 3 then forge(s) end
		end
		levels(s)
		if swap then best(s) end
		if plan.ham and keys > 0 then
			gain(K.mobSouls("CanhMoBua", false, math.min(3, d + 1)))
			pick(s, K.gift(ds, 1, 1, D.HAM_BAC[d])[math.floor(rand() * 3) + 1])
			levels(s)
			if swap then best(s) end
		end
		if plan.lo then forge(s) end
		if s.prayed + C.FLASKS < K.MAX_FLASKS then s.prayed += 1 end
		out[d] = { K.mods(s), s.level, K.tierNow(s.weapons[s.equip], s.level), got, s.made or 1 }
		s.souls += math.floor(K.NIGHT_SOULS[d] * K.mods(s).souls + 0.5)
		pick(s, K.nightReward(seed, d, 1)[math.floor(rand() * 3) + 1])
		best(s)
	end
	local shop = K.shop(seed, 1)
	if (K.sharpenCost(s) or 1e9) <= s.souls then K.buy(s, shop, "mai") end
	levels(s)
	best(s)
	K.buy(s, shop, "mai"); K.buy(s, shop, "bua", 1)
	out[3] = { K.mods(s), s.level, K.tierNow(s.weapons[s.equip], s.level), 0, s.made or 1 }
	return out
end

local N = 2000
local function rows(name, plan)
	local sum, made, sure = {}, { {}, {} }, { 0, 0, 0 }
	for i = 1, 3 do sum[i] = { lv = 0, hp = 0, dmg = 0, tier = 0, da = 0 } end
	for seed = 1, N do
		local all = run(seed, plan)
		if all[1][4] >= 1 then sure[1] += 100 / N end -- đủ 1 viên lên Thép
		if all[1][4] + all[2][4] >= 3 then sure[2] += 100 / N end -- thêm 2 viên lên Bạc
		if all[1][4] + all[2][4] >= 6 then sure[3] += 100 / N end -- thêm 3 viên lên Hắc Kim
		for i, r in all do
			local t = sum[i]
			t.lv += r[2] / N; t.hp += r[1].hpMax / N; t.dmg += r[1].dmg / N; t.tier += r[3] / N; t.da += r[4] / N
			if made[i] then for k = 2, 4 do if r[5] >= k then made[i][k] = (made[i][k] or 0) + 100 / N end end end
		end
	end
	print(("\n  %s"):format(name))
	print("  đêm | cấp  | máu (đích) | sát thương (đích) | bậc cầm | đá nhặt | đã rèn lên Thép / Bạc / Hắc Kim")
	for i, t in sum do
		local w = Night[i].who
		print(("  %d   | %4.1f | %3.0f (%d)  | x%.2f (x%.2f)     | %.1f     | %.1f     | %s"):format(i, t.lv, t.hp, w.hpMax, t.dmg, w.dmg, t.tier, t.da, made[i] and ("%.0f%% / %.0f%% / %.0f%%"):format(made[i][2] or 0, made[i][3] or 0, made[i][4] or 0) or ""))
	end
	print(("  đủ đá: Thép trong ngày 1 %.0f%%, Bạc trong ngày 2 %.0f%%, Hắc Kim %.0f%%"):format(sure[1], sure[2], sure[3]))
	return sum, sure
end
rows("không rẽ (5 trại + 5 rương), như tran.spec", { camps = 5, chests = 5 })
local base = rows("không rẽ, ngày 1 đã đổi vũ khí", { camps = 5, chests = 5, swap1 = true })
local keep = rows("thường: 5 trại + 4 rương, 1 hầm, ghé lò. Ngày 1 giữ chùy đầu", { camps = 5, chests = 4, ham = true, lo = true })
local mid, sure = rows("thường, ngày 1 đã đổi vũ khí", { camps = 5, chests = 4, ham = true, lo = true, swap1 = true })
rows("bận: 4 trại + 4 rương, 1 hầm, ghé lò", { camps = 4, chests = 4, ham = true, lo = true, swap1 = true })
local _, sure2 = rows("cố: 7 trại + 8 rương, 1 hầm, ghé lò", { camps = 7, chests = 8, ham = true, lo = true, swap1 = true })
check("người thường đủ đá lên Thép trong ngày 1", sure[1] >= 85, ("%.0f%%"):format(sure[1]))
check("người thường đủ đá lên Bạc trong ngày 2 (chưa kể sự kiện)", sure[2] >= 55, ("%.0f%%"):format(sure[2]))
check("Hắc Kim phải cố", sure[3] <= 10 and sure2[3] > sure[3] * 2, ("thường %.0f%%, cố %.0f%%"):format(sure[3], sure2[3]))
for i = 1, 3 do
	check(("đêm %d: rẽ vào hầm, lò có lời mà không vượt quá 10%%"):format(i), mid[i].dmg >= base[i].dmg and mid[i].dmg <= base[i].dmg * 1.1 and mid[i].hp <= base[i].hp * 1.05, ("sát thương x%.2f so với x%.2f"):format(mid[i].dmg, base[i].dmg))
end
print(("  giữ chùy đầu + lò, đêm 1: x%.2f so với đích x%.2f"):format(keep[1].dmg, Night[1].who.dmg))

-- ===== chữ =====
do
	local bad = ""
	local function slots(s) local t = {}; for x in string.gmatch((string.gsub(s, "%%%%", "")), "%%%a") do table.insert(t, x) end; return table.concat(t) end
	for k, t in Chu do
		if not (t.vi and t.en and t.vi ~= "" and t.en ~= "") then bad ..= k .. " thiếu tiếng "
		elseif slots(t.vi) ~= slots(t.en) then bad ..= k .. " lệch chỗ điền " end
	end
	check("đủ chữ vi và en", bad == "", bad)
end
print(("KẾT QUẢ: %d PASS, %d FAIL"):format(pass, fail))
if fail > 0 then error("có test FAIL") end
