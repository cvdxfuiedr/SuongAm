-- Mảnh kính, xu: sức mạnh có trần, kho không mất không nhân đôi, dữ liệu hỏng không làm sập, không có vòng lặp ra xu.
local K = require("../src/shared/KinhLogic")
local L = require("../src/shared/LootLogic")
local Chu = require("../src/shared/Chu/Sanh")
local pass, fail = 0, 0
local function check(name, ok, d)
	if ok then pass += 1 else fail += 1 end
	print(("%s | %s%s"):format(ok and "PASS" or "FAIL", name, d ~= nil and (" | " .. tostring(d)) or ""))
end
local function near(a, b) return math.abs(a - b) < 1e-6 end

-- ===== sức mạnh =====
-- sức mạnh = sát thương x máu thật / (1 - giảm đòn) x phần nhỏ của các hiệu ứng tiện ích (ước lượng rộng tay)
local WEIGHT = { phathe = 0.25, theluc = 0.35, nere = 0.3, chanhanh = 0.3, domsang = 0.25, hutmau = 0.003 }
local function power(d)
	local s = L.new()
	s.kinh = K.worn(d)
	local t = L.totals(s)
	local p = (1 + t.satthuong) * (1 + t.mau) / (1 - t.giap)
	for fx, w in WEIGHT do p *= 1 + t[fx] * w end
	return p - 1
end
do
	-- vét mọi mảnh 3 hiệu ứng có thể ra, lấy 3 bản mạnh nhất
	local best, name = 0, ""
	local all = {}
	for a in K.STEP do for b in K.STEP do for c in K.STEP do
		local strong = (K.STRONG[a] and 1 or 0) + (K.STRONG[b] and 1 or 0) + (K.STRONG[c] and 1 or 0)
		if a ~= b and b ~= c and a ~= c and strong <= 2 then table.insert(all, { { a, 2 }, { b, 1 }, { c, 1 } }) end
	end end end
	for a in K.STEP do table.insert(all, { { a, 3 } }); for b in K.STEP do if a ~= b then table.insert(all, { { a, 2 }, { b, 1 } }) end end end
	for _, f in all do
		local d = K.new()
		for i = 1, 3 do K.add(d, { f = f }); K.wear(d, i) end
		local p = power(d)
		if p > best then best, name = p, f[1][1] .. "+" .. (f[2] and f[2][1] or "") .. "+" .. (f[3] and f[3][1] or "") end
	end
	check("3 mảnh tốt nhất 8-12% sức mạnh", best <= 0.12 and best >= 0.08, ("%.1f%% (%s)"):format(best * 100, name))
	local sum = 0
	local rand = L.rng("tb", 1)
	for _ = 1, 4000 do
		local d = K.new()
		for i = 1, 3 do K.add(d, K.roll(rand, K.ODDS.thoi)); K.wear(d, i) end
		sum += power(d)
	end
	print(("  3 mảnh thổi bừa: trung bình +%.1f%% sức mạnh"):format(sum / 40))
end
do -- cộng chung với đồ, chung trần
	local d = K.new()
	K.add(d, { f = { { "satthuong", 3 } } }); K.wear(d, 1)
	local s = L.new()
	check("không đeo gì thì như người mới", near(L.mods(s).dmg, 1))
	s.kinh = K.worn(d)
	check("đeo vào thì cộng từ đầu trận", near(L.mods(s).dmg, 1.03))
	for i = 1, 20 do s.charms[i] = { fx = "satthuong", val = 0.1 } end
	check("vẫn chịu trần chung với đồ", near(L.totals(s).satthuong, L.FX.satthuong.cap))
	for fx in K.STEP do check("hiệu ứng " .. fx .. " có trong LootLogic, có màu", L.FX[fx] ~= nil and K.COLOR[fx] ~= nil) end
end

-- ===== đổ mảnh =====
do
	local rand, ok = L.rng("do", 5), true
	local n = { 0, 0, 0 }
	for _ = 1, 20000 do
		local m = K.roll(rand, K.ODDS.thoi)
		n[#m.f] += 1
		local used, strong = {}, 0
		for i, e in m.f do
			ok = ok and not used[e[1]] and e[2] == K.STEPS[#m.f][i]
			used[e[1]] = true
			strong += K.STRONG[e[1]] and 1 or 0
		end
		ok = ok and strong <= 2
	end
	check("mảnh hợp lệ: không trùng hiệu ứng, tối đa 2 hiệu ứng mạnh", ok)
	check("tỉ lệ thổi đúng bảng", math.abs(n[1] / 200 - 55) < 1.5 and math.abs(n[2] / 200 - 32) < 1.5 and math.abs(n[3] / 200 - 13) < 1.5, table.concat(n, "/"))
	local back = 0
	for i = 1, 3 do back += K.ODDS.thoi[i] / 100 * K.MELT[i] end
	check("thổi rồi nấu lại thì lỗ", K.MELT[3] < K.FORGE and back < K.FORGE * 0.5, ("lấy lại TB %.1f / %d xu"):format(back, K.FORGE))
end

-- ===== lò kính =====
do
	local rand = L.rng("lo", 1)
	local d = K.new()
	local ok, why = K.forge(d, rand)
	check("thiếu xu thì không thổi được", not ok and why == "thieu" and d.xu == 0 and #d.kinh == 0)
	d.xu = 200
	check("thổi: trừ xu, thêm mảnh", K.forge(d, rand) and K.forge(d, rand) and K.forge(d, rand) and d.xu == 20 and #d.kinh == 3 and d.kinh[3].i == 3)
	check("đeo, tháo", K.wear(d, 2) and d.deo[1] == 2 and K.wear(d, 2) and #d.deo == 0)
	K.wear(d, 1); K.wear(d, 2); K.wear(d, 3); d.xu = 60; K.forge(d, rand)
	ok, why = K.wear(d, 4)
	check("đủ 3 mảnh thì không đeo thêm", not ok and why == "du" and #d.deo == 3)
	ok, why = K.melt(d, 1)
	check("đang đeo thì không nấu được", not ok and why == "deo" and #d.kinh == 4)
	local value = K.meltValue(d.kinh[4])
	check("nấu: mất mảnh, được xu", K.melt(d, 4) and d.xu == value and #d.kinh == 3 and not K.melt(d, 4) and d.xu == value)
	for _, bad in { 99, -1, "1", 0 / 0, {}, true } do
		ok = K.melt(d, bad) or K.wear(d, bad)
		if ok then break end
	end
	check("số thứ tự bậy bạ thì bỏ qua", ok == false and not K.melt(d, nil) and #d.kinh == 3)
	d.xu = 60; K.forge(d, rand)
	check("số thứ tự không dùng lại sau khi nấu", d.kinh[4].i == 5)
	while #d.kinh < K.MAX do d.xu = 60; K.forge(d, rand) end
	d.xu = 500
	ok, why = K.forge(d, rand)
	check("kho đầy thì không thổi, không mất xu", not ok and why == "day" and d.xu == 500 and #d.kinh == 40)
	local extra = K.receive(d, { xu = 100, kinh = { { f = { { "mau", 3 } } } }, dem = 1 })
	check("kho đầy mà được thưởng mảnh: nấu thành xu", extra == 15 and d.xu == 615 and #d.kinh == 40)
end

-- ===== thưởng =====
do
	local last = -1
	local ok = true
	for n = 0, 3 do ok = ok and K.XU[n] > last; last = K.XU[n] end
	check("đi xa hơn thì nhiều xu hơn, thua ngay vẫn có", ok and K.XU[0] > 0)
	local a, b = K.award(9, 77, 3), K.award(9, 77, 3)
	check("cùng trận cùng người thì ra cùng thưởng", #a.kinh == 2 and a.kinh[1].f[1][1] == b.kinh[1].f[1][1] and a.kinh[2].f[1][1] == b.kinh[2].f[1][1])
	check("số đêm lạ không lỗi", K.award(1, 1, 9).xu == K.XU[3] and K.award(1, 1, -2).xu == K.XU[0])
	local d = K.new()
	K.receive(d, K.award(1, 5, 0))
	local w = K.award(2, 5, 3); w.trum = true
	K.receive(d, w)
	K.receive(d, K.award(3, 5, 1))
	check("kỷ lục", d.kl.tran == 3 and d.kl.xa == 3 and d.kl.trum == 1 and d.xu == K.XU[0] + K.XU[3] + K.XU[1] and #d.kinh == 3)
	print("  đêm đã qua | xu | mảnh | đổi ra số lần thổi")
	for n = 0, 3 do print(("  %d          | %3d | %d    | %.1f"):format(n, K.XU[n], K.GIVE[n], K.XU[n] / K.FORGE)) end
end

-- ===== dữ liệu đọc về =====
do
	check("chưa có dữ liệu thì tạo mới", K.clean(nil).xu == 0)
	check("dữ liệu lạ hoặc bản mới hơn: không đụng vào", K.clean("x") == nil and K.clean({}) == nil and K.clean({ v = K.VERSION + 1, xu = 5 }) == nil)
	local d = K.clean({ v = 1, xu = -5, so = "a", kinh = { { i = 3, f = { { "mau", 2 }, { "mau", 1 }, { "x", 1 } } }, { i = 3, f = { { "giap", 1 } } }, { i = 4 }, 7, { i = 9, f = { { "giap", 99 } } } }, deo = { 3, 3, 55, 9 }, kl = { tran = 2.7, xa = 50 } })
	check("phần hỏng bị bỏ, phần đúng còn nguyên", d.xu == 0 and #d.kinh == 2 and #d.kinh[1].f == 1 and d.kinh[2].f[1][2] == 3 and d.so == 10 and #d.deo == 2 and d.kl.tran == 2 and d.kl.xa == 3 and d.kl.trum == 0)
	local x = K.new(); x.xu = 1000
	local rand = L.rng("luu", 3)
	for _ = 1, 10 do K.forge(x, rand) end
	K.wear(x, 4); K.wear(x, 7)
	local y = K.clean(x)
	local same = y.xu == x.xu and y.so == x.so and #y.kinh == 10 and y.deo[1] == 4 and y.deo[2] == 7
	for i, m in x.kinh do same = same and y.kinh[i].i == m.i and #y.kinh[i].f == #m.f and y.kinh[i].f[1][1] == m.f[1][1] and y.kinh[i].f[1][2] == m.f[1][2] end
	check("lưu rồi đọc lại y nguyên", same)
end

-- ===== bản 1 lên bản 2: thêm cài đặt, gợi ý đã học, bậc Sương Đặc =====
do
	local function std(c) for k, v in K.CAI_DAT do if c[k] ~= v then return false end end return true end
	local function old() return { v = 1, xu = 777, nv = "x", so = 9, kinh = { { i = 3, f = { { "mau", 2 } } }, { i = 8, f = { { "giap", 1 }, { "mau", 3 } } } }, deo = { 8 }, kl = { tran = 12, xa = 3, trum = 2 } } end
	local raw = old()
	raw.kl.trum = 0
	local d = K.clean(raw)
	check("bản 1: xu, mảnh, kỷ lục còn nguyên", d.xu == 777 and #d.kinh == 2 and d.kinh[2].i == 8 and #d.kinh[2].f == 2 and d.deo[1] == 8 and d.kl.tran == 12 and d.so == 9)
	check("bản 1: cài đặt lấy mặc định (rung, tự khóa, gợi ý vẫn BẬT)", std(d.caiDat) and next(d.daHoc) == nil)
	check("bản 1: chưa hạ trùm cuối thì chưa mở bậc nào, hạ rồi thì tính bậc 0", d.kho == -1 and K.clean(old()).kho == 0)
	local new, opened = K.open(old(), "A", 5)
	check("mở kho bản 1: ghi lại thành bản mới, không mất gì", new.v == K.VERSION and new.xu == 777 and #new.kinh == 2 and new.kho == 0 and std(new.caiDat) and opened.xu == 777)
	-- hỏng từng phần: phần kia không bị vạ lây
	local good = K.new()
	good.xu, good.kho, good.daHoc = 500, 3, { ne = true, danh = true }
	good.caiDat = { nhac = 0.25, tieng = 0, rung = false, tuKhoa = false, so = 0, goiY = false }
	K.add(good, { f = { { "mau", 3 } } })
	local y = K.clean(good)
	check("lưu rồi đọc lại đủ 3 phần mới, kể cả số 0 và TẮT", y.kho == 3 and y.daHoc.ne and y.daHoc.danh and y.caiDat.nhac == 0.25 and y.caiDat.tieng == 0 and y.caiDat.so == 0 and y.caiDat.rung == false and y.caiDat.tuKhoa == false and y.caiDat.goiY == false)
	local lost = {}
	for _, bad in { "x", 5, true, {}, { nhac = "to", tieng = 0 / 0, rung = 1, tuKhoa = "co", so = {}, goiY = 0, la = 9 } } do
		for _, part in { "caiDat", "daHoc", "kho", "kl", "deo", "nv" } do
			local r = table.clone(good)
			r[part] = bad
			local ok, c = pcall(K.clean, r)
			if not ok or not c or c.xu ~= 500 or #c.kinh ~= 1 or c.kho < -1 or c.kho > 5 or c.kho % 1 ~= 0 or part ~= "kho" and c.kho ~= 3 or part ~= "caiDat" and c.caiDat.nhac ~= 0.25 or part == "caiDat" and not std(c.caiDat) or c.caiDat.la ~= nil then
				table.insert(lost, part .. "=" .. tostring(bad))
			end
		end
	end
	check("hỏng phần nào chỉ mất phần đó, không bao giờ mất xu, mảnh", #lost == 0, table.concat(lost, " "))
	local r = table.clone(good)
	r.caiDat, r.daHoc = { nhac = 9, so = -4, rung = false }, { ne = true, danh = "co", la = true, [1] = true }
	local c = K.clean(r)
	check("cài đặt sai một món thì món khác vẫn giữ", c.caiDat.nhac == 1 and c.caiDat.so == 0 and c.caiDat.rung == false and c.caiDat.tieng == 0.8)
	check("gợi ý: chỉ giữ mã có thật với giá trị true", c.daHoc.ne and not c.daHoc.danh and not c.daHoc.la and c.daHoc[1] == nil)
	for _, v in { 6, -2, 1 / 0, 0 / 0, "3" } do r.kho = v; c = c and K.clean(r).kho == -1 and c end
	check("bậc ngoài khoảng, vô cực, NaN: coi như chưa có", c ~= false)
	-- đổi từ client
	local s = K.new()
	check("đặt cài đặt: đúng thì đổi, giống cũ thì thôi", K.set(s, "nhac", 0.33) and s.caiDat.nhac == 0.35 and not K.set(s, "nhac", 0.35) and K.set(s, "rung", false) and K.set(s, "so", 99) and s.caiDat.so == 3)
	local bad = false
	for _, x in { { "nhac", "1" }, { "nhac", 0 / 0 }, { "nhac", true }, { "rung", 1 }, { "rung", nil }, { "xu", 999 }, { 5, 5 }, { nil, 1 }, { {}, {} }, { "so", {} } } do bad = K.set(s, x[1], x[2]) or bad end
	check("đặt bậy: không đổi gì, không thêm được món lạ", not bad and s.xu == 0 and s.caiDat.xu == nil and s.caiDat.nhac == 0.35)
	check("vô cực kéo về mức cuối", K.setting("nhac", math.huge) == 1 and K.setting("so", -math.huge) == 0)
	check("học gợi ý: mã thật mới nhận, một lần", K.learn(s, "ne") and not K.learn(s, "ne") and not K.learn(s, "la") and not K.learn(s, 5) and not K.learn(s, nil))
	local kho = nil
	kho = K.save((K.open(nil, "E", 1)), "E", s, 2)
	s.caiDat.nhac, s.daHoc.ne = 0, nil
	check("bản ghi tách hẳn khỏi cài đặt đang chỉnh", kho.caiDat.nhac == 0.35 and kho.daHoc.ne == true)
	check("server chạy code cũ gặp bản 2 thì không đụng vào", K.VERSION > 1)
end

-- ===== thưởng theo bậc Sương Đặc =====
do
	local function key(a) local t = { a.xu, a.dem } for _, m in a.kinh do for _, f in m.f do table.insert(t, f[1] .. f[2]) end table.insert(t, "|") end return table.concat(t, " ") end
	local same = true
	for n = 0, 3 do for seed = 1, 200 do
		-- cách tính cũ, chép nguyên từ bước 5
		local rand, list = L.rng(seed, "kinh", 7), {}
		for _ = 1, K.GIVE[n] do table.insert(list, K.roll(rand, K.ODDS[n])) end
		local was = key({ xu = K.XU[n], kinh = list, dem = n })
		same = same and key(K.award(seed, 7, n)) == was and key(K.award(seed, 7, n, 0)) == was
	end end
	check("bậc 0 (hoặc không truyền) y hệt trước đây", same)
	local up, sum = true, true
	for n = 1, 3 do for b = 1, 5 do
		local lo, hi = K.award(1, 1, n, b - 1), K.award(1, 1, n, b)
		up = up and hi.xu > lo.xu and #hi.kinh >= #lo.kinh and K.odds(n, b)[3] > K.odds(n, b - 1)[3]
		local o = K.odds(n, b)
		sum = sum and math.abs(o[1] + o[2] + o[3] - 100) < 1e-9 and math.min(o[1], o[2], o[3]) >= 0
	end end
	check("bậc cao hơn: xu nhiều hơn, mảnh không ít đi, dễ ra mảnh xịn hơn", up)
	check("tỉ lệ luôn đủ 100, không âm", sum)
	check("vào bậc cao chết ngay: không hơn gì bậc 0", K.award(1, 1, 0, 5).xu == K.XU[0] and #K.award(1, 1, 0, 5).kinh == 0)
	check("thêm mảnh chỉ khi qua đủ 3 đêm", #K.award(1, 1, 2, 5).kinh == K.GIVE[2] and #K.award(1, 1, 3, 5).kinh == K.GIVE[3] + 2)
	local odd = true
	for _, b in { -1, 9, "5", 0 / 0, {}, true } do odd = odd and K.award(1, 1, 3, b).bac == 0 end
	check("bậc truyền sai thì tính như bậc 0", odd)
	local d = K.new()
	local function win(b, trum) local a = K.award(1, 1, 3, b); a.trum = trum; K.receive(d, a) end
	win(0, false); local a0 = d.kho
	win(0, true); local a1 = d.kho
	win(3, true); local a2 = d.kho
	win(1, true); local a3 = d.kho
	win(5, false)
	check("bậc đã thắng: chỉ lên khi hạ trùm cuối, không bao giờ tụt", a0 == -1 and a1 == 0 and a2 == 3 and a3 == 3 and d.kho == 3)
	print("  bậc | xu 3 đêm | mảnh | ra 1/2/3 hiệu ứng")
	for b = 0, 5 do local a, o = K.award(1, 1, 3, b), K.odds(3, b) print(("  %d   | %3d      | %d    | %d/%d/%d"):format(b, a.xu, #a.kinh, o[1], o[2], o[3])) end
end

-- ===== 2 server tranh nhau 1 người =====
do
	local kho = nil -- kho giả: ghi nguyên bảng, nil thì bỏ
	local function write(new) if new then kho = new end return new ~= nil end
	local rand = L.rng("khoa", 1)
	local new, a, b, why
	new, a = K.open(kho, "A", 100); write(new)
	check("người mới: mở được, kho có khóa", a.xu == 0 and kho.khoa.ma == "A")
	a.xu = 300; K.forge(a, rand)
	new, b, why = K.open(kho, "B", 110)
	check("server A chưa nhả thì B phải chờ", new == nil and b == nil and why == "ban")
	check("A ghi rồi nhả", write(K.save(kho, "A", a, 112, true)) and kho.khoa == nil)
	new, b = K.open(kho, "B", 113); write(new)
	check("B đọc đúng bản mới nhất", b.xu == 240 and #b.kinh == 1)
	check("A tỉnh lại ghi trễ: bị chặn", not write(K.save(kho, "A", a, 114)) and not write(K.save(kho, "A", a, 114, true)) and kho.khoa.ma == "B")
	K.melt(b, 1); write(K.save(kho, "B", b, 120))
	check("mảnh nấu ở B không sống lại", #K.clean(kho).kinh == 0)
	new, a, why = K.open(kho, "C", 120 + K.LOCK_OLD - 1)
	check("B im chưa đủ lâu: chưa cướp", why == "ban")
	new, a = K.open(kho, "C", 120 + K.LOCK_OLD); write(new)
	check("B sập: C lấy khóa, B hết quyền ghi", a ~= nil and not write(K.save(kho, "B", b, 400)) and kho.khoa.ma == "C")
	new, a = K.open(kho, "C", 130)
	check("cùng phiên gọi mở lại (mạng chập chờn) vẫn được", new ~= nil)
	kho = { v = 99, xu = 7 }
	new, a, why = K.open(kho, "D", 1)
	check("dữ liệu bản mới hơn: không mở, không ghi", new == nil and why == "hong" and K.save(kho, "D", K.new(), 1) == nil)
	local d = K.new(); d.xu = 1; K.add(d, { f = { { "mau", 3 } } })
	kho = nil; write((K.open(nil, "E", 1))); write(K.save(kho, "E", d, 2)); d.kinh[1].f[1][2] = 1; d.kl.tran = 9
	check("bản ghi tách hẳn khỏi bản đang chơi", kho.kinh[1].f[1][2] == 3 and kho.kl.tran == 0)
end

-- ===== chữ =====
do
	local bad = ""
	for _, c in { "do", "lam", "luc", "vang" } do if not Chu["KINH_" .. c] then bad ..= c .. " " end end
	check("đủ tên màu kính", bad == "", bad)
end
print(("KẾT QUẢ: %d PASS, %d FAIL"):format(pass, fail))
if fail > 0 then error("có test FAIL") end
