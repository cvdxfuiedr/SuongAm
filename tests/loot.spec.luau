-- Đồ + cấp: cân vũ khí, giá cấp, tụt cấp, trần cộng dồn, rơi đồ lặp lại được, mô phỏng nhịp Đốm Sáng.
local C = require("../src/shared/CombatConfig")
local W = require("../src/shared/Weapons")
local K = require("../src/shared/LootLogic")
local V = require("../src/shared/LevelLogic")
local CL = require("../src/shared/CombatLogic")
local Chu = require("../src/shared/Chu/Do")
local R = require("../src/shared/RunConfig")
local pass, fail = 0, 0
local function check(name, ok, d)
	if ok then pass += 1 else fail += 1 end
	print(("%s | %s%s"):format(ok and "PASS" or "FAIL", name, d ~= nil and (" | " .. tostring(d)) or ""))
end
local function near(a, b, e) return math.abs(a - b) < (e or 1e-6) end

-- ===== vũ khí =====
check("ChuyDai giữ nguyên số CombatConfig", W.ChuyDai.LIGHT == C.LIGHT and W.ChuyDai.HEAVY == C.HEAVY and W.ChuyDai.range.light == C.RANGE.light and W.ChuyDai.range.heavy == C.RANGE.heavy
	and W.ChuyDai.targets.light == C.TARGETS.light and W.ChuyDai.targets.heavy == C.TARGETS.heavy)
for _, id in K.ORDER do
	local w, ok = W[id], true
	for _, m in { w.LIGHT[1], w.LIGHT[2], w.LIGHT[3], w.HEAVY } do
		ok = ok and m.damage > 0 and m.poise > 0 and m.cost > 0 and m.hit >= 0.1 and m.hit < m.cancel and m.cancel < m.free
	end
	check(id .. " đủ trường, mốc giờ đúng thứ tự", ok and #w.LIGHT == 3 and w.range.light > 0 and w.range.heavy > 0 and w.targets.light >= 1 and w.targets.heavy >= 1 and w.dot.light ~= nil)
end
local count = 0
for id in W do count += 1; check("ORDER có " .. id, table.find(K.ORDER, id) ~= nil) end
check("4 loại vũ khí", count == 4)

-- đánh bằng đúng luật CombatLogic. Người chơi biết giữ sức: luôn chừa đủ thể lực để né 1 cái
CL.WEAPONS = W
local function rate(id, plan, secs)
	local mods = table.clone(C.MODS)
	mods.weapon = id
	local f = CL.new(0, mods)
	local t, dmg, poise, i, spent = 0, 0, 0, 0, 0
	while t < secs do
		local kind = plan[i % #plan + 1]
		CL.settle(f, t)
		local need = kind == "heavy" and W[id].HEAVY.cost or W[id].LIGHT[1].cost
		if f.stamina >= need + C.DODGE.cost then
			local a = CL.start(f, kind, t)
			assert(a, "không ra được đòn")
			dmg += a.damage; poise += a.poise; spent += a.move.cost; i += 1
			t = a.freeAt
		else
			t += 0.05
		end
	end
	return dmg / t, poise / t
end
local PLANS = { { "nhẹ x3 + nặng", { "light", "light", "light", "heavy" } }, { "toàn nhẹ", { "light" } }, { "toàn nặng", { "heavy" } } }
print("\n  loại      | " .. "3 giây đầu: sát thương/giây, phá thế/giây | đánh dài 60 giây (chừa sức né)")
for _, plan in PLANS do
	local got = {}
	for _, secs in { 3, 60 } do
		local base, basep = rate("ChuyDai", plan[2], secs)
		for _, id in K.ORDER do
			local d, p = rate(id, plan[2], secs)
			got[id] = got[id] or {}
			table.insert(got[id], ("%5.1f (%+3.0f%%) %5.1f (%+3.0f%%)"):format(d, (d / base - 1) * 100, p, (p / basep - 1) * 100))
			if secs == 60 then
				check(("%s, %s: cân trong ±12%%"):format(id, plan[1]), math.abs(d / base - 1) <= 0.12 and math.abs(p / basep - 1) <= 0.12, ("%+.0f%% / %+.0f%%"):format((d / base - 1) * 100, (p / basep - 1) * 100))
			end
		end
	end
	for _, id in K.ORDER do print(("  %-9s | %-14s | %s"):format(id, plan[1], table.concat(got[id], " | "))) end
end
-- bung sức không tính thể lực: 1 chuỗi nhẹ + 1 nặng
local function burst(id)
	local w, d, p, t = W[id], 0, 0, 0
	for _, m in { w.LIGHT[1], w.LIGHT[2], w.LIGHT[3], w.HEAVY } do d += m.damage; p += m.poise; t += m.free end
	return d / t, p / t
end
local bd, bp = burst("ChuyDai")
for _, id in K.ORDER do
	local d, p = burst(id)
	check(id .. ": một chuỗi đầy đủ cân trong ±12%", math.abs(d / bd - 1) <= 0.12 and math.abs(p / bp - 1) <= 0.12, ("%.1f sát thương/giây (%+.0f%%), %.1f phá thế/giây (%+.0f%%)"):format(d, (d / bd - 1) * 100, p, (p / bp - 1) * 100))
end
check("chơi khác nhau: gươm rảnh tay sớm nhất, rìu muộn nhất", W.GuomDai.LIGHT[1].cancel < W.ChuyDai.LIGHT[1].cancel and W.RiuLon.LIGHT[1].cancel > W.ChuyDai.LIGHT[1].cancel * 1.5)
check("rìu quét nhiều nhất, giáo dài và hẹp nhất", W.RiuLon.targets.light >= 3 and W.GiaoDai.range.light >= W.ChuyDai.range.light + 3 and W.GiaoDai.dot.light >= 0.7)

-- ===== cấp =====
local total = 0
for n = 1, V.MAX - 1 do check("giá cấp " .. n, V.cost(n) == 100 + 60 * n + 90 * math.max(0, n - 6)); total += V.cost(n) end
check("tổng tới cấp 15 = 10.940", total == 10940, total)
check("cấp 15 là hết", V.cost(15) == nil and (V.afford(15, 1e6)) == 0)
check("lên được mấy cấp", (V.afford(1, 159)) == 0 and (V.afford(1, 160)) == 1 and (V.afford(1, 1000)) == 4 and (V.afford(1, 1e9)) == 14)
check("bậc theo cấp 1/3/6/10", V.maxTier(1) == 1 and V.maxTier(2) == 1 and V.maxTier(3) == 2 and V.maxTier(6) == 3 and V.maxTier(9) == 3 and V.maxTier(10) == 4)
do
	local s = K.new()
	s.souls = 379
	check("lên cấp trừ tiền đúng", K.levelUp(s) and s.level == 2 and s.souls == 219 and not K.levelUp(s) == true and s.level == 2)
	s.souls = 500
	check("chết: tụt 1 cấp, rơi hết", K.die(s) == 500 and s.level == 1 and s.souls == 0)
	check("cấp 1 chết không tụt nữa", K.die(s) == 0 and s.level == 1)
end

-- ===== chỉ số =====
do
	local m, same = K.mods(K.new()), true
	for k, v in C.MODS do same = same and m[k] == v end
	for k in m do same = same and C.MODS[k] ~= nil end
	check("người mới = CombatConfig.MODS", same)
	local want = { hpMax = 300, dmg = 1, poise = 1, stamina = 1, dodge = 1, cut = 0, heal = 0, speed = 1, souls = 1, flasks = 3, weapon = "ChuyDai" }
	for k, v in want do same = same and m[k] == v end
	check("người mới = số trong hợp đồng", same)
	local s = K.new()
	s.level = 6
	m = K.mods(s)
	check("cấp 6: +35% máu, +30% sát thương", m.hpMax == 405 and near(m.dmg, 1.3))
	s.weapons[1] = { id = "RiuLon", tier = 3 }
	check("bậc Bạc x1,32", near(K.mods(s).dmg, 1.3 * 1.32) and K.mods(s).weapon == "RiuLon")
	s.level = 5
	check("tụt dưới cấp cần thì món mạnh như bậc thấp hơn", near(K.mods(s).dmg, 1.24 * 1.15))
	s.prayed = 9
	check("bình tối đa 6", K.mods(s).flasks == 6)
end
do -- trần cộng dồn: cả đống đồ xịn nhất
	local over, bad = nil, ""
	for fx, def in K.FX do
		local s = K.new()
		s.level = 15
		s.weapons = {}
		for i = 1, 4 do s.weapons[i] = { id = "GuomDai", tier = 4, fx = fx, val = def.val[4] } end
		for i = 1, 20 do s.charms[i] = { fx = fx, val = def.val[4] } end
		if K.totals(s)[fx] ~= def.cap then bad ..= fx .. " " end
		if #def.val ~= 4 then bad ..= fx .. " thiếu bậc " end
		local m = K.mods(s)
		over = over or m.cut > 0.5 or m.dodge < 0.5 or m.speed > 1.2 or m.heal > 40
	end
	check("mọi hiệu ứng đều có trần", bad == "" and not over, bad)
	check("đủ thứ tự hiệu ứng", #K.FX_ORDER == 9)
	local s = K.new()
	s.weapons[2] = { id = "GiaoDai", tier = 4, fx = "mau", val = 0.13 }
	check("mang theo là ăn hiệu ứng, chưa đủ cấp vẫn ăn", K.mods(s).hpMax == 339 and not K.equip(s, 2))
end

-- ===== túi =====
do
	local s = K.new()
	for i = 1, 3 do K.add(s, { id = "GuomDai", tier = i }) end
	check("túi tối đa 4", not K.add(s, { id = "RiuLon", tier = 1 }) and #s.weapons == 4)
	check("cầm món dưới cấp thì không được", not K.equip(s, 4) and not K.equip(s, 3) and K.equip(s, 2) and s.equip == 2)
	check("ô bậy bạ thì bỏ qua", not K.equip(s, 9) and not K.equip(s, 0) and not K.equip(s, 1.5) and not K.equip(s, "2") and K.drop(s, 7) == nil and not K.canReplace(s, 5, {}))
	check("không bỏ được món đang cầm", K.drop(s, 2) == nil)
	check("bỏ món phía trước thì tay vẫn đúng món", K.drop(s, 1).id == "ChuyDai" and s.equip == 1 and s.weapons[1].tier == 1 and #s.weapons == 3)
	check("đổi vòng bỏ qua món chưa đủ cấp", K.nextSlot(s) == nil)
	s.level = 3
	check("đủ cấp thì đổi được", K.nextSlot(s) == 2)
	s.level = 1
	check("thay món đang cầm bằng món chưa cầm được, không còn món khác: từ chối", K.replace(s, 1, { id = "RiuLon", tier = 4 }) == nil and s.weapons[1].id == "GuomDai")
	s.level = 3
	local old = K.replace(s, 1, { id = "RiuLon", tier = 4 })
	check("còn món khác thì tự chuyển tay", old and old.tier == 1 and s.equip == 2 and s.weapons[1].id == "RiuLon")
end

-- ===== rơi đồ =====
do
	local function key(w) return w.id .. w.tier .. w.fx .. w.val end
	local a, b = K.chest(77, "Ruong3", 123456789, 2), K.chest(77, "Ruong3", 123456789, 2)
	check("cùng seed ra cùng món", key(a) == key(b))
	local seen, n = {}, 0
	for u = 1, 200 do local k = key((K.chest(77, "Ruong3", u, 2))); if not seen[k] then seen[k] = true; n += 1 end end
	check("người khác nhau ra món khác nhau", n > 40, n .. " kiểu / 200")
	local tiers, ids, fxs = { {}, {}, {} }, {}, {}
	for bac = 1, 3 do for i = 1, 6000 do
		local w = K.chest(i, "Ruong" .. i % 14 + 1, 5550000 + i * 7, bac)
		tiers[bac][w.tier] = (tiers[bac][w.tier] or 0) + 1; ids[w.id] = (ids[w.id] or 0) + 1; fxs[w.fx] = (fxs[w.fx] or 0) + 1
	end end
	local ok = true
	for bac = 1, 3 do for t = 1, 4 do ok = ok and near((tiers[bac][t] or 0) / 60, K.TIER_ODDS[bac][t], 2.5) end end
	check("tỉ lệ bậc đúng bảng", ok)
	local low = 1e9
	for _, k in K.FX_ORDER do low = math.min(low, fxs[k] or 0) end
	check("hiệu ứng ra đều", low > 1700, low .. " / 2000")
	local good, same = true, true
	for i = 1, 3000 do
		local o, o2 = K.reward(i, "q" .. i, 99, i % 3 + 1), K.reward(i, "q" .. i, 99, i % 3 + 1)
		local kinds, dup = { vukhi = 0, bua = 0 }, {}
		for j, x in o do
			kinds[x.kind] += 1
			local k = x.kind == "bua" and x.fx or x.item.id
			if dup[k] then good = false end
			dup[k] = true
			same = same and x.kind == o2[j].kind and k == (o2[j].kind == "bua" and o2[j].fx or o2[j].item.id)
		end
		good = good and #o == 3 and kinds.vukhi >= 1 and kinds.bua >= 1
	end
	check("thưởng: 3 món, có vũ khí và bùa, không trùng, lặp lại được", good and same)
	check("Bac lạ không lỗi", K.mobSouls("Linh gi", false, nil) == 25 and K.mobSouls("ChoTro", false, 99) == 30 and K.chest(1, "x", 1, "a") ~= nil)
end

-- ===== mô phỏng 1 ngày =====
do
	local CAMPS = { { 1 }, { 1 }, { 1 }, { 2 }, { 2, true }, { 2 }, { 3, true }, { 3, true } } -- { Bac, có đội trưởng }
	local function day(seed, camps, chests, deaths)
		local rand, s = K.rng("ngay", seed), K.new()
		local pool = table.clone(CAMPS)
		local all, elites = 0, 0
		local function gain(n) n = math.floor(n * K.mods(s).souls + 0.5); s.souls += n; all += n end
		local dieAt = {}
		for _ = 1, deaths do dieAt[math.floor(rand() * camps) + 1] = true end
		for i = 1, math.max(camps, chests) do
			if i <= camps then
				local c = table.remove(pool, math.floor(rand() * #pool) + 1)
				for _ = 1, 3 do gain(K.mobSouls("LinhDaoNgu", false, c[1])) end
				if rand() < 0.5 then for _ = 1, 2 do gain(K.mobSouls("ChoTro", false, c[1])) end
				else for _ = 1, rand() < 0.5 and 1 or 2 do gain(K.mobSouls("XaThu", false, c[1])) end end
				if c[2] then
					elites += 1
					gain(K.mobSouls("LinhDaoNgu", true, c[1]))
					local o = K.reward(seed, i, 1, c[1])[math.floor(rand() * 3) + 1]
					if o.kind == "bua" then table.insert(s.charms, o) else K.add(s, o.item) end
				end
			end
			if i <= chests then
				local w, n = K.chest(seed, "Ruong" .. i, 1, math.floor(rand() * 3) + 1)
				gain(n); K.add(s, w)
			end
			if dieAt[i] then K.die(s) end -- xấu nhất: không nhặt lại được túi
			if i % 2 == 0 then while K.levelUp(s) do end end -- ghé trụ mỗi 2 trại
		end
		while K.levelUp(s) do end
		return s, all, elites
	end
	print("\n  Mô phỏng 1 ngày 290 giây (2.000 lượt mỗi dòng):")
	local mainAvg, main56 = 0, 0
	for _, row in { { "vừa: 5 trại, 5 rương", 5, 5, 0 }, { "vừa, chết 1 lần mất túi", 5, 5, 1 }, { "chậm: 3 trại, 3 rương", 3, 3, 0 }, { "giỏi: 7 trại, 8 rương", 7, 8, 0 } } do
		local lv, sum, hp, dmg = {}, 0, 0, 0
		local avg = 0
		for i = 1, 2000 do
			local s, all = day(i, row[2], row[3], row[4])
			lv[s.level] = (lv[s.level] or 0) + 1
			avg += s.level; sum += all
			local m = K.mods(s); hp += m.hpMax; dmg += m.dmg
		end
		local parts = {}
		for n = 1, 15 do if lv[n] then table.insert(parts, ("cấp %d: %.0f%%"):format(n, lv[n] / 20)) end end
		print(("  %-26s | cấp TB %.1f | Đốm Sáng TB %4.0f | máu TB %.0f, sát thương x%.2f | %s"):format(row[1], avg / 2000, sum / 2000, hp / 2000, dmg / 2000, table.concat(parts, ", ")))
		if row[2] == 5 and row[4] == 0 then mainAvg, main56 = avg / 2000, ((lv[5] or 0) + (lv[6] or 0)) / 2000 end
	end
	check("dọn 5 trại, 5 rương: thường cấp 5-6 khi tới boss", mainAvg >= 5 and mainAvg <= 6.3 and main56 >= 0.7, ("TB %.2f, %.0f%% ở cấp 5-6"):format(mainAvg, main56 * 100))
	check("ngày vẫn là 290 giây", R.DAY[#R.DAY].at == 290)
end

-- ===== chữ =====
do
	local bad = ""
	local function need(k) if not Chu[k] then bad ..= k .. " " end end
	for _, id in K.ORDER do need("VK_" .. id); need("VKM_" .. id) end
	for i = 1, 4 do need("BAC_" .. i) end
	for _, k in K.FX_ORDER do need("FX_" .. k) end
	local function slots(s) local t = {}; for x in string.gmatch((string.gsub(s, "%%%%", "")), "%%%a") do table.insert(t, x) end; return table.concat(t) end
	for k, t in Chu do
		if not (t.vi and t.en and t.vi ~= "" and t.en ~= "") then bad ..= k .. " thiếu tiếng "
		elseif slots(t.vi) ~= slots(t.en) then bad ..= k .. " lệch chỗ điền " end
	end
	check("đủ chữ vi và en", bad == "", bad)
end
print(("KẾT QUẢ: %d PASS, %d FAIL"):format(pass, fail))
if fail > 0 then error("có test FAIL") end
