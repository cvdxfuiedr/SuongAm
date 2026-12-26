-- Hầm mộ khóa, lò rèn, chìa, đá mài: kẻ canh, luật rèn, và đá nhặt được trên map lớn có đủ rèn không. Chỗ đặt trên map thì tests/dia-diem.mjs lo.
-- (Trước bước 9 bài này kiểm cách bốc chỗ của map cũ và mô phỏng 5 trại một ngày. Map lớn lấy chỗ từ mốc, nhịp cấp do nhip.spec lo.)
local D = require("../src/shared/DiaDiemLogic")
local K = require("../src/shared/LootLogic")
local S = require("./lib/sim-nhip")
local Chu = require("../src/shared/Chu/DiaDiem")
local pass, fail = 0, 0
local function check(name, ok, d)
	if ok then pass += 1 else fail += 1 end
	print(("%s | %s%s"):format(ok and "PASS" or "FAIL", name, d ~= nil and (" | " .. tostring(d)) or ""))
end

-- ===== kẻ canh, sân đánh =====
do
	local bad, use = "", {}
	for seed = 1, 3000 do
		local a, b = D.keepers(seed, 5), D.keepers(seed, 5)
		if #a ~= 5 or table.concat(a) ~= table.concat(b) then bad = "không lặp lại được" end
		if a[1] == a[2] or a[2] == a[3] or a[1] == a[3] then bad = "3 hầm đầu trùng kẻ canh" end
		for i = 2, 5 do if a[i] == a[i - 1] then bad = "hai hầm liền nhau trùng" end end
		use[a[1]] = (use[a[1]] or 0) + 1
	end
	check("kẻ canh: cùng seed ra y hệt, hết một lượt 3 loại mới lặp", bad == "", bad)
	local e = {}
	for _, id in D.CANH do table.insert(e, use[id] or 0) end
	check("3 kẻ canh ra đều", math.min(table.unpack(e)) > 800, table.concat(e, " "))
	local x, z = D.yard(100, 50, 0)
	local x2, z2 = D.yard(100, 50, 90)
	check("sân đánh nằm trước mặt nhà mồ", math.abs(x - 100) < 0.01 and math.abs(z - (50 - D.SAN)) < 0.01 and math.abs(x2 - (100 - D.SAN)) < 0.01 and math.abs(z2 - 50) < 0.01)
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

-- ===== đá mài trên map lớn: đi vòng vòng theo tests/lib/sim-nhip, đếm đá nhặt được =====
-- "đủ lên Hắc Kim" = 6 viên cả trận: rèn từ Sắt Gỉ lên hết (1 + 2 + 3). Đích: đội đi thường 40-50%, đội ghé 1 hầm mỏ khoảng 70%, vét hết các hầm cũng không chắc ăn
do
	local N = 600 -- 200 ván thì số nhảy tới 7%, bài lúc đạt lúc hỏng
	local function run(team, mo)
		local day1, three, six = 0, 0, 0
		for seed = 1, N do
			local m = S.match(seed, team, nil, mo)
			if m[1].da >= 1 then day1 += 100 / N end
			if m[1].da + m[2].da >= 3 then three += 100 / N end
			if m[1].da + m[2].da >= 6 then six += 100 / N end
		end
		return day1, three, six
	end
	for team = 1, 3 do
		local day1, three, six = run(team, false)
		local _, _, mine = run(team, true)
		check(("đội %d: đủ đá lên Thép trong ngày 1, lên Bạc trong ngày 2"):format(team), day1 >= 85 and three >= 85, ("%.0f%% / %.0f%%"):format(day1, three))
		check(("đội %d đi thường: đủ đá lên Hắc Kim khoảng 40-50%%"):format(team), six >= 36 and six <= 54, ("%.0f%%"):format(six))
		check(("đội %d ghé 1 hầm mỏ: khoảng 70%%"):format(team), mine >= 62 and mine <= 78, ("%.0f%%"):format(mine))
	end
	local _, _, all = run(3, nil)
	check("vét hết các hầm mỏ: vẫn không chắc ăn", all <= 90, ("%.0f%%"):format(all))
	local more = 0
	for i = 1, 4000 do if K.mineStone(i, 2, i) then more += 1 / 4000 end end
	check("boss hầm mỏ: hầm đầu chắc chắn 1 viên, hầm sau theo tỉ lệ", K.mineStone(3, 1, 9) and math.abs(more - K.STONE_MINE) < 0.03, ("%.2f"):format(more))
end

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
