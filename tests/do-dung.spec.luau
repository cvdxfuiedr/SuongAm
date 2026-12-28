-- Đồ dùng một lần + chỗ rơi đồ của map lớn: túi 4 loại, nhắm ném, 4 kiểu rương, quái rơi đồ, đập thùng quặng, hầm mộ chọn 1 trong 2, giá vũ khí, lái buôn, nút trên điện thoại, đủ chữ.
local D = require("../src/shared/DoDungLogic")
local K = require("../src/shared/LootLogic")
local T = require("../src/shared/TouchLayout")
local Lang = require("../src/shared/Lang")
local pass, fail = 0, 0
local function check(name, ok, d)
	if ok then pass += 1 else fail += 1 end
	print(("%s | %s%s"):format(ok and "PASS" or "FAIL", name, d ~= nil and (" | " .. tostring(d)) or ""))
end
local function near(a, b, e) return math.abs(a - b) <= e end

-- ===== túi đồ dùng =====
do
	local s = K.new()
	check("mới vào chưa có đồ dùng", #s.dung == 0)
	local got, over, why = D.add(s, "bom", 3)
	check("nhận đồ", got == 3 and over == 0 and why == nil and D.count(s, "bom") == 3)
	got, over, why = D.add(s, "bom", 3)
	check("chồng đủ thì thừa trả ra", got == 1 and over == 2 and why == "chong" and D.count(s, "bom") == D.KINDS.bom.max)
	D.add(s, "dao", 2); D.add(s, "mo", 1); D.add(s, "theluc", 1)
	got, over, why = D.add(s, "bui", 1)
	check("tối đa 4 loại, loại thứ 5 không vào", got == 0 and over == 1 and why == "day" and #s.dung == 4)
	got = D.add(s, "dao", 1)
	check("đủ 4 loại vẫn chồng thêm loại đã có", got == 1 and D.count(s, "dao") == 3)
	local bad = false
	for _, row in { { "la", 1 }, { "bom", 0 }, { "bom", -5 } } do bad = bad or D.add(s, row[1], row[2]) ~= 0 end
	check("món lạ, số bậy: không đổi gì", not bad and D.count(s, "bom") == 4)
	local f = { ult = 0, hero = true }
	check("bấm đúng món đang thấy thì dùng được", D.check(s, 1, "bom", f) == "bom")
	local ok = true
	for _, row in { { 1, "dao" }, { 9, "bom" }, { 0, "bom" }, { 1.5, "bom" }, { "1", "bom" }, { 0 / 0, "bom" }, { nil, "bom" }, { {}, {} }, { 1, nil } } do
		local id, no = D.check(s, row[1], row[2], f)
		ok = ok and id == nil and no == "doi" and D.drop(s, row[1], row[2]) == nil
	end
	check("túi vừa dịch ô hay lệnh bậy: không dùng nhầm, không bỏ nhầm", ok and #s.dung == 4)
	for _ = 1, 4 do D.take(s, "bom") end
	check("dùng hết thì ô trống, ô sau dồn lên", #s.dung == 3 and s.dung[1].id == "dao" and not D.take(s, "bom"))
	check("bỏ cả ô", D.drop(s, 1, "dao").n == 3 and #s.dung == 2)
	D.add(s, "hoisinh", 1); D.add(s, "bui", 1)
	local id, no = D.check(s, 3, "hoisinh", f)
	check("bùa tự hồi sinh không bấm được", id == nil and no == "tu")
	id, no = D.check(s, 4, "bui", { ult = 100, hero = true })
	check("chiêu cuối đầy rồi thì không phí bụi", id == nil and no == "day" and D.check(s, 4, "bui", { ult = 60, hero = true }) == "bui")
	local function mo(dung, now) return table.concat({ tostring((D.grease(dung, now))), tostring(select(2, D.grease(dung, now))) }, "/") end
	check("mỡ, bùa trốn sương chỉ ăn trong hạn", mo({ mo = 10 }, 5) == "1.2/lua" and mo({ mo = 10 }, 11) == "1/nil" and mo(nil, 0) == "1/nil" and mo({ mo_bang = 10 }, 5) == "1.2/bang" and near(D.fogCut(10, 5), 0.35, 1e-6) and D.fogCut(10, 11) == 1)
end

-- ===== ném =====
do
	local function foe(x, z, y) return { x = x, y = y or 0, z = z, radius = 1.5 } end
	local a, far, back = foe(0, -12), foe(3, -40), foe(0, 10)
	local x, _, z, e = D.aim("bom", 0, 0, 0, 0, { far, back, a })
	check("nhắm con trước mặt trong tầm", e == a and x == 0 and z == -12)
	_, _, z, e = D.aim("bom", 0, 0, 0, 0, { far, back })
	check("không ai trong tầm: ném ra trước mặt", e == nil and near(z, -18, 0.01))
	_, _, _, e = D.aim("dao", 0, 0, 0, 0, { far, back })
	check("dao bay xa hơn bom", e == far)
	_, _, _, e = D.aim("bom", 0, 0, 0, 0, { foe(0, -12, 30) })
	check("con ở tầng khác thì không nhắm", e == nil)
	check("bom nổ trúng đúng những con trong vòng", #D.blast("bom", 0, 0, -12, { a, far, back, foe(8, -12), foe(0, -12, 30) }) == 2)
end

-- ===== tỉ lệ rơi =====
do
	local N = 20000
	local w, i2, solo, none = 0, 0, 0, true
	for i = 1, N do
		local d = K.mobDrop(5, "Trai1/" .. i, 77, 1, true)
		if d and d.kind == "vukhi" then w += 1 elseif d then i2 += 1; none = none and d.id ~= "hoisinh" and D.KINDS[d.id] ~= nil and d.n >= 1 end
		local id = D.roll(K.rng(i, "x"), "ruong", false)
		if id == "hoisinh" then solo += 1 end
	end
	check("quái thường: đôi khi rơi vũ khí, đồ dùng", near(w / N, K.DROP_WEAPON, 0.01) and near(i2 / N, K.DROP_ITEM, 0.01) and none, ("%.1f%% %.1f%%"):format(w / N * 100, i2 / N * 100))
	check("có đồng đội thì không ra bùa tự hồi sinh", solo == 0)
	local same, diff = true, 0
	for i = 1, 300 do
		local a, b, c = K.mobDrop(5, i, 77, 1, false), K.mobDrop(5, i, 77, 1, false), K.mobDrop(5, i, 78, 1, false)
		local function key(d) return d and (d.id or d.item.id .. d.item.tier) or "-" end
		same = same and key(a) == key(b)
		if key(a) ~= key(c) then diff += 1 end
	end
	check("mỗi người bốc riêng, cùng seed ra y hệt", same and diff > 40, diff)
	local bad = ""
	for kieu, c in K.CHEST do
		for bac = 1, 3 do
			local t, items, stones, keys, worst = {}, 0, 0, 0, true
			for i = 1, 4000 do
				local item, souls = K.chest(i, "Ruong2", 9, bac, kieu)
				t[item.tier] = (t[item.tier] or 0) + 1
				worst = worst and souls == c.souls[bac]
				if K.chestItem(i, "Ruong2", 9, kieu, false) then items += 1 end
				if K.chestStone(i, "Ruong2", 9, bac, kieu) then stones += 1 end
				if K.chestKey(i, "Ruong2", kieu) then keys += 1 end
			end
			for tier = 1, 4 do if not near((t[tier] or 0) / 40, c.odds[bac][tier], 3.5) then bad ..= kieu .. bac .. " " end end
			if not (worst and near(items / 4000, c.dung, 0.035) and near(stones / 4000, c.da[bac], 0.035) and near(keys / 4000, c.chia, 0.035)) then bad ..= kieu .. bac .. " kèm " end
		end
	end
	check("4 kiểu rương đúng bảng: bậc, đồ dùng, đá, chìa", bad == "", bad)
	local function mean(kieu) local n = 0; for i = 1, 3000 do n += K.chest(i, "r", 1, 2, kieu).tier / 3000 end return n end
	check("rương quý hơn rương gỗ, rương lâu đài hơn rương quý", mean("go") + 0.3 < mean("quy") and mean("quy") + 0.2 < mean("laudai"), ("%.2f %.2f %.2f"):format(mean("go"), mean("quy"), mean("laudai")))
	local souls, stone, dung, wrong = 0, 0, 0, false
	for i = 1, 5000 do
		local a, id, n, da = K.smash(i, "Thung1", 3, "thung", false)
		souls += a / 5000
		if id then dung += 1; wrong = wrong or id == "hoisinh" or n < 1 end
		wrong = wrong or da ~= 0
		local _, id2, _, da2 = K.smash(i, "Quang1", 3, "quang", false)
		wrong = wrong or id2 ~= nil
		stone += da2
	end
	check("thùng ra Đốm Sáng lẻ và đồ dùng, quặng ra đá mài", not wrong and souls > 5 and souls < 9 and near(dung / 5000, K.BREAK.thung.dung, 0.02) and near(stone / 5000, K.BREAK.quang.da, 0.03), ("%.1f"):format(souls))
end

-- ===== sáu lọ mỡ =====
do
	local seen, n = {}, 0
	for i = 1, 6000 do
		local id = D.roll(K.rng(i, "mo"), "ruong", true)
		if D.KINDS[id].chat then seen[id] = (seen[id] or 0) + 1; n += 1 end
	end
	local ok = #D.MO == 6
	for _, id in D.MO do ok = ok and near((seen[id] or 0) / n, 1 / 6, 0.05) end
	check("mỡ: đủ 6 lọ, rơi đều nhau, tổng phần không đổi", ok and near(n / 6000, 3 / 16, 0.02), ("%.3f"):format(n / 6000))
	local chat = {}
	for _, id in D.MO do chat[D.KINDS[id].chat] = true end
	ok = true
	for _, c in require("../src/shared/ChatLogic").ORDER do ok = ok and chat[c] == true end
	check("mỡ: mỗi chất đúng một lọ", ok)
	ok = true
	for i = 1, 400 do
		local jar = false
		for _, g in K.market(i, "LaiBuon1", 8, false, i % 2 + 1, false) do jar = jar or g.id ~= nil and D.KINDS[g.id].chat ~= nil end
		ok = ok and jar
	end
	check("mỡ: quầy thường nào cũng có bán", ok)
end

-- ===== bảng chọn =====
do
	local bad = ""
	for i = 1, 1500 do
		for _, what in { "bossMap", "bossNoc", "nho", "thap", "khoBau" } do if #K.prize(i, what, "x", 4, i % 3 + 1) ~= 3 then bad = what end end
		for _, what in { "khoBua", "bo" } do
			local o = K.charmPick(i, what, "x", 4)
			if #o ~= 3 or o[1].fx == o[2].fx or o[2].fx == o[3].fx or o[1].fx == o[3].fx or o[1].kind ~= "bua" then bad = what end
		end
		local r = K.rack(i, "Gia1", 4, 2)
		if #r ~= 2 or r[1].item.id == r[2].item.id then bad = "giá" end
		local m = K.tomb(i, 1, 4, i % 2 + 1)
		if #m ~= 2 or m[2].kind ~= "dom" and m[1].kind ~= "dom" or m[1].kind == m[2].kind then bad = "mộ" end
	end
	check("bảng chọn: boss 3 món, bùa 3 lá khác nhau, giá 2 món khác loại, mộ 1 món quý hoặc túi Đốm Sáng", bad == "", bad)
end

-- ===== lái buôn =====
do
	local bad, sees = "", {}
	for i = 1, 600 do
		for _, hiem in { false, true } do
			local list = K.market(i, "LaiBuon1", 8, hiem, i % 2 + 1, i % 3 == 0)
			if #list ~= 6 then bad = "số hàng " .. #list end
			local keys = {}
			for _, g in list do
				sees[g.what] = true
				if keys[K.goods(g)] then bad = "trùng hàng" end
				keys[K.goods(g)] = true
				if g.gia <= 0 or g.left < 1 or g.what == "chia" and not hiem or g.id == "hoisinh" and i % 3 ~= 0 then bad = "hàng sai" end
			end
		end
	end
	check("lái buôn: 6 món không trùng, chìa chỉ bán ở thị trấn, bùa hồi sinh chỉ bán cho người một mình", bad == "" and sees.da and sees.chia and sees.bua and sees.vukhi and sees["do"], bad)
	local s, list = K.new(), K.market(3, "LaiBuon1", 8, true, 1, false)
	local da, chia = list[1], list[2]
	local g, why = K.buyGoods(s, list, 1, K.goods(da), 0)
	check("thiếu Đốm Sáng: không bán", not g and why == "thieu" and da.left == 3)
	s.souls = 5000
	g, why = K.buyGoods(s, list, 1, K.goods(chia), 0)
	check("bảng cũ, bấm nhầm món: không bán", not g and why == "la" and s.souls == 5000)
	check("mua được, trừ đúng giá", K.buyGoods(s, list, 1, K.goods(da), 0) == da and s.souls == 5000 - da.gia and da.left == 2)
	s.stones = K.MAX_STONES
	g, why = K.buyGoods(s, list, 1, K.goods(da), 0)
	check("đủ đá rồi: không bán", not g and why == "max")
	g, why = K.buyGoods(s, list, 2, K.goods(chia), K.MAX_KEYS)
	check("đội đủ chìa rồi: không bán", not g and why == "max")
	K.buyGoods(s, list, 2, K.goods(chia), 0)
	g, why = K.buyGoods(s, list, 2, K.goods(chia), 0)
	check("hết hàng", not g and why == "het")
	local item = list[#list]
	for _, id in D.ORDER do if id ~= item.id and #s.dung < 4 then D.add(s, id, 1) end end
	g, why = K.buyGoods(s, list, #list, K.goods(item), 0)
	local left = s.souls
	check("túi đồ dùng đầy: không bán, không trừ tiền", not g and why == "tui" and s.souls == left)
	local ok = true
	for _, row in { { nil, "x" }, { "1", K.goods(da) }, { 0, "x" }, { 1.5, K.goods(da) }, { 0 / 0, "x" }, { 99, "x" }, { 1, nil }, { 1, {} } } do ok = ok and K.buyGoods(s, list, row[1], row[2], 0) == nil end
	check("lệnh mua bậy: không mất gì", ok and s.souls == left)
end

-- ===== nút trên điện thoại =====
do
	local bad = {}
	for _, z in { { 568, 262 }, { 640, 302 }, { 667, 317 }, { 736, 356 }, { 780, 332 }, { 812, 317 }, { 844, 332 }, { 932, 372 }, { 1024, 710 }, { 1180, 760 }, { 1366, 966 } } do
		local w, h = z[1], z[2]
		local r, btns, jump = T.items(w, h), T.layout(w, h)
		btns.Nhay = jump
		local function box(b) return b.x - b.size / 2, b.y - b.size / 2, b.x + b.size / 2, b.y + b.size / 2 end
		for name, b in r do
			local x1, y1, x2, y2 = box(b)
			if b.size < 44 then table.insert(bad, w .. " " .. name .. " nhỏ") end
			if x1 < w * 0.4 - 0.5 or y1 < 0 or x2 > w or y2 > h then table.insert(bad, w .. " " .. name .. " lấn vùng cần di chuyển / ra ngoài") end
			for other, o in btns do
				local a1, b1, a2, b2 = box(o)
				if x1 < a2 and x2 > a1 and y1 < b2 and y2 > b1 then table.insert(bad, w .. " " .. name .. " đè " .. other) end
			end
		end
		local a, b = r.use, r.swap
		if a.x - a.size / 2 < b.x + b.size / 2 then table.insert(bad, w .. " hai nút đè nhau") end
	end
	check("nút đồ dùng: từ 44, không đè nút nào, không lấn vùng cần di chuyển, 11 cỡ màn", #bad == 0, table.concat(bad, "; "))
end

-- ===== chữ =====
do
	local bad = ""
	local function need(k) if not Lang.TEXT[k] then bad ..= k .. " " end end
	for _, id in D.ORDER do need("DU_" .. id); need("DUM_" .. id) end
	check("món nào cũng có tên và lời tả", bad == "", bad)
end
print(("KẾT QUẢ: %d PASS, %d FAIL"):format(pass, fail))
if fail > 0 then error("có test FAIL") end
