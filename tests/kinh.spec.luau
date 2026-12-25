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
