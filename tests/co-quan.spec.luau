-- Cơ quan trong map: đọc thuộc tính, nối nhau, cửa lối tắt, bẫy tên, tường nứt, kẻ báo động, khu trời
local C = require("../src/shared/CoQuanLogic")
local M = require("../src/shared/MobLogic")
local MC = require("../src/shared/MobConfig")
local Chu = require("../src/shared/Chu/CoQuan")
local pass, fail = 0, 0
local function check(name, ok, d)
	if ok then pass += 1 else fail += 1 end
	print(("%s | %s%s"):format(ok and "PASS" or "FAIL", name, d ~= nil and (" | " .. tostring(d)) or ""))
end
local function yes() return true end
local function no() return false end

-- ===== đọc thuộc tính =====
do
	check("bẫy không bao giờ báo trước dưới 0,5 giây, map ghi gì cũng vậy", C.read("BanDap", { TreMs = 50 }).tre == 0.5 and C.read("BanDap", {}).tre >= 0.5 and C.read("BanDap", { TreMs = 0 / 0 }).tre == 0.5)
	check("trễ dài hơn thì giữ", C.read("BanDap", { TreMs = 900 }).tre == 0.9)
	check("số bậy kéo về khoảng cho phép", C.read("LoTen", { SoTen = 999, Tam = -5 }).n == 6 and C.read("LoTen", { SoTen = 999, Tam = -5 }).range == 10)
	check("sai kiểu thì lấy mặc định", C.read("TuongNut", { DoBen = "hai" }).ben == C.NUT.ben)
	local n = C.names(" a, b ,,c ")
	check("Noi: tách theo dấu phẩy, bỏ khoảng trắng", #n == 3 and n[1] == "a" and n[2] == "b" and n[3] == "c")
	check("khu có màu sẵn, màu lạ thì để nguyên trời", C.read("Khu", { Mau = "tro" }).troi[3] < 1 and C.read("Khu", { Mau = "???" }).troi[3] == 1)
	local out = true
	for k in C.THE do
		out = out and (k == "BanTho" or table.find(C.THU_TU, k) ~= nil) -- bàn thờ dựng riêng, theo sân boss
	end
	check("thẻ nào cũng có trong thứ tự dựng", out)
end

-- ===== phòng ẩn =====
do
	check("rương ẩn: đọc bậc, kiểu, ghi bậy thì về mặc định", C.read("RuongAn", { Bac = 3, Kieu = "quy" }).kieu == "quy" and C.read("RuongAn", { Bac = 9 }).bac == 3 and C.read("RuongAn", { Kieu = 5 }).kieu == "go")
	check("quái canh phòng ẩn là loại có thật", MC.KINDS[C.read("QuaiAn", {}).quai] ~= nil)
	local b = { x = 0, y = 5, z = -20, lx = 0, lz = 1, sx = 9, sy = 10, sz = 2 }
	local function s(x, lx, lz, reach) return { x = x, y = 0, z = 0, lx = lx, lz = lz, reach = reach or 60 } end
	check("tên bắn thẳng trúng tường giả, đúng quãng", math.abs((C.shotAt(b, s(0, 0, -1)) or 0) - 19) < 0.01)
	check("bắn lệch, bắn ngược, ngoài tầm thì không trúng", not C.shotAt(b, s(6, 0, -1)) and not C.shotAt(b, s(0, 0, 1)) and not C.shotAt(b, s(0, 0, -1, 15)))
	check("bắn chéo vào mép vẫn trúng", C.shotAt(b, s(-19, 0.7, -0.7)) ~= nil)
	check("bắn từ tầng khác thì không", not C.shotAt(b, { x = 0, y = 30, z = 0, lx = 0, lz = -1, reach = 60 }))
end

-- ===== nối =====
do
	local list = {
		{ key = "A/Cua/c", kind = "Cua", id = "c", scope = "A" }, { key = "B/Cua/c", kind = "Cua", id = "c", scope = "B" },
		{ key = "map/LoTen/t", kind = "LoTen", id = "t", scope = "map" },
		{ key = "A/CanGat/1", kind = "CanGat", scope = "A", noi = { "c" } }, { key = "B/CanGat/1", kind = "CanGat", scope = "B", noi = { "c", "t" } },
	}
	local to, bad = C.link(list)
	check("cùng một công trình dựng 2 lần: cần nào mở cửa nhà nấy", to["A/CanGat/1"][1].key == "A/Cua/c" and to["B/CanGat/1"][1].key == "B/Cua/c")
	check("trong ô không có thì tìm cả map", to["B/CanGat/1"][2].key == "map/LoTen/t" and #bad == 0)
	table.insert(list, { key = "A/CanGat/2", kind = "CanGat", scope = "A", noi = {} })
	table.insert(list, { key = "A/BanDap/2", kind = "BanDap", scope = "A", noi = { "khong-co" } })
	table.insert(list, { key = "A/Cua/c2", kind = "Cua", id = "c", scope = "A" })
	_, bad = C.link(list)
	check("đặt sai thì nhắc: cần mồ côi, Id không có, Id trùng, bẫy không lỗ tên", #bad == 4, table.concat(bad, "; "))
end

-- ===== cửa lối tắt =====
do
	-- mốc nhìn về -Z: phía -Z là ngoài
	check("phía ngoài, phía trong", C.side(0, -3, 0, -1) == "ngoai" and C.side(0, 3, 0, -1) == "trong")
	check("mở từ trong: không tốn gì", C.unlock(false, "trong", 0, true) == 0)
	check("mở từ ngoài: tốn 1 chìa", C.unlock(false, "ngoai", 1, true) == 1)
	local n, why = C.unlock(false, "ngoai", 0, true)
	check("từ ngoài mà hết chìa: không mở", n == nil and why == "thieu")
	n, why = C.unlock(false, "ngoai", 3, false)
	check("cửa cấm dùng chìa: phải đi vòng", n == nil and why == "khoa")
	n, why = C.unlock(true, "ngoai", 3, true)
	check("mở rồi thì không trừ chìa nữa", n == nil and why == "mo")
end

-- ===== hộp xoay =====
do
	local b = { x = 10, y = 5, z = 20, lx = -1, lz = 0, sx = 8, sy = 10, sz = 2 } -- cửa quay mặt về -X: rộng theo Z
	check("hộp xoay 90 độ: rộng theo trục kia", C.within(b, 10, 5, 23.9, 0) and not C.within(b, 13.9, 5, 20, 0))
	local x, z = C.nearest(b, 0, 20)
	check("điểm gần nhất nằm trên mặt hộp", math.abs(x - 9) < 1e-6 and math.abs(z - 20) < 1e-6)
	local s = { x = 5, y = 0, z = 20, lx = 1, lz = 0, reach = 6, dot = 0.5, kind = "heavy" }
	check("chém về phía tường thì chạm, quay lưng thì không", C.struck(b, s) and not C.struck(b, { x = 5, y = 0, z = 20, lx = -1, lz = 0, reach = 6, dot = 0.5, kind = "heavy" }))
	s.reach = 3
	check("đứng xa quá thì không chạm", not C.struck(b, s))
	check("khác tầng thì không chạm", not C.struck(b, { x = 5, y = 30, z = 20, lx = 1, lz = 0, reach = 6, dot = 0.5, kind = "heavy" }))
end

-- ===== bàn đạp =====
do
	local t = C.trap(C.read("BanDap", {}))
	check("chưa ai giẫm thì yên", C.trapStep(t, 0, false) == nil)
	check("giẫm thì lún", C.trapStep(t, 1, true) == "lun")
	local at = nil
	for i = 1, 200 do
		local now = 1 + i / 60
		if C.trapStep(t, now, false) == "ban" then at = now break end
	end
	check("từ lúc lún tới lúc bắn không dưới 0,5 giây, bước ra rồi vẫn bắn", at and at - 1 >= 0.5 and at - 1 < 0.55, at and at - 1)
	check("đang nghỉ thì giẫm không bắn", C.trapStep(t, at + 1, true) == nil)
	check("còn đứng trên thì chưa lên lại", C.trapStep(t, at + 9, true) == nil)
	check("bước ra thì lên, rồi giẫm tiếp lại lún", C.trapStep(t, at + 9.1, false) == "len" and C.trapStep(t, at + 9.2, true) == "lun")
	t.tat = true
	check("gạt cần tắt lúc vừa lún: tên không bay", C.trapStep(t, at + 12, false) == nil and C.trapStep(t, at + 30, false) == "len" and C.trapStep(t, at + 31, true) == nil)

	-- người đi bộ 18 stud/giây bước vào giữa phiến thì có ra khỏi đường tên kịp không
	check("đi bộ kịp ra khỏi đường tên", 18 * C.BAO_TRUOC > C.TEN.half + 2 + 4, 18 * C.BAO_TRUOC)
	local s = { t = 0, x = 0, z = 0, yaw = 0, cfg = { shape = "arrow", range = 60, half = C.TEN.half, speed = C.TEN.speed, front = 1, tail = 2 } }
	local r = "wait"
	for i = 1, 60 do
		local prev = i > 1 and (i - 1) / 60 or nil
		r = C.arrow(s, i / 60, 0, -30, false, prev)
		if r ~= "wait" then break end
	end
	check("tên bay thẳng trúng người đứng giữa đường", r == "hit", r)
	check("đứng lệch 2 stud thì trượt", C.arrow(s, 1, 2, -30, false, nil) ~= "hit")
end

-- ===== tên trúng quái =====
do
	local a = { x = 0, y = 0, z = 0, dx = 0, dz = -1, range = 50 }
	local near, far = { x = 0.5, y = 0, z = -20, radius = 1.5 }, { x = 0, y = 0, z = -30, radius = 1.5 }
	check("trúng con gần trước", C.pierce(a, 0, 60, { far, near }, 1) == near)
	check("quét cả đoạn: bay nhanh cỡ nào cũng không xuyên qua", C.pierce(a, 15, 26, { near }, 1) == near)
	check("đứng ngoài đường tên, khác tầng, quá tầm: không trúng", not C.pierce(a, 0, 60, { { x = 4, y = 0, z = -20, radius = 1.5 }, { x = 0, y = 12, z = -20, radius = 1.5 }, { x = 0, y = 0, z = -58, radius = 1.5 } }, 1))
end

-- ===== tường nứt =====
do
	local left, ok = C.crack(2, "light")
	check("đòn nhẹ không ăn thua", left == 2 and not ok)
	check("2 đòn nặng thì vỡ", C.crack(C.crack(2, "heavy"), "heavy") == 0)
	check("1 quả bom thì vỡ", C.crack(2, "bom") == 0)
	local b = { x = 0, y = 5, z = -10, lx = 0, lz = 1, sx = 10, sy = 10, sz = 2 }
	check("boss lao thẳng vào thì vỡ, lao ngang qua thì không", C.rams(b, { x = 0, y = 0, z = -4, radius = 3 }, 0, -1) and not C.rams(b, { x = 0, y = 0, z = -4, radius = 3 }, 1, 0))
end

-- ===== kẻ báo động =====
do
	local m = { x = 0, y = 0, z = 0, yaw = 0 } -- nhìn về -Z
	check("thấy người trước mặt", C.spots(m, { x = 0, y = 0, z = -40 }, yes))
	check("sau lưng thì không thấy, trừ khi sát bên", not C.spots(m, { x = 0, y = 0, z = 30 }, yes) and C.spots(m, { x = 0, y = 0, z = 10 }, yes))
	check("có tường chắn thì không thấy", not C.spots(m, { x = 0, y = 0, z = -20 }, no))
	check("người gục, người ở tầng khác: bỏ qua", not C.spots(m, { x = 0, y = 0, z = -20, dead = true }, yes) and not C.spots(m, { x = 0, y = 30, z = -20 }, yes))
	local g, t, got = C.guard(), 0, nil
	check("vừa thấy thì nghi", C.guardStep(g, true, 1 / 60) == "nghi")
	repeat
		t += 1 / 60
		got = C.guardStep(g, true, 1 / 60)
	until got == "bao" or t > 5
	check("nhìn liền 1,5 giây mới thổi", got == "bao" and math.abs(t - 1.5) < 0.1, t)
	check("báo một lần thôi", C.guardStep(g, true, 1) == nil)
	g = C.guard()
	for _ = 1, 40 do C.guardStep(g, true, 1 / 60) end
	got = nil
	for _ = 1, 200 do got = got or C.guardStep(g, false, 1 / 60) end
	check("núp kịp thì nó thôi nghi", got == "thoi" and g.muc == 0)
	local k = MC.KINDS.LinhDaoNgu
	local function mob(over)
		local o = { x = 10, z = 0, state = "idle", k = k }
		for a, v in over or {} do o[a] = v end
		return o
	end
	check("kèn gọi quái rảnh trong tầm", C.hears(mob(), 0, 0, 90) and not C.hears(mob({ x = 95 }), 0, 0, 90) and not C.hears(mob({ state = "chase" }), 0, 0, 90))
	check("không gọi boss, kẻ săn, quân hộ tống, bọ", not C.hears(mob({ rieng = true }), 0, 0, 90) and not C.hears(mob({ only = 1 }), 0, 0, 90) and not C.hears(mob({ march = true }), 0, 0, 90) and not C.hears(mob({ k = { flee = true } }), 0, 0, 90))

	-- cắm vào não quái thật: canh thì không đuổi, canh xong thì đuổi
	local w = M.world(1)
	local flat = { rand = function() return 0.5 end, ground = function(_, _, y) return y end, wall = function() return nil end, see = yes, shot = function(_, _, _, _, _, _, d) return d end, clear = yes }
	local a = M.add(w, "LinhDaoNgu", false, 1, 0, 0, 0, 0, 1)
	local calls = 0
	a.gac = function() calls += 1 return true end
	local you = { player = "toi", x = 0, y = 0, z = -12, dead = false }
	for i = 1, 60 do M.step(w, { you }, i / 60, 1 / 60, flat) end
	check("đang canh: luật riêng thay cho luật đuổi", calls > 50 and a.state == "idle", a.state)
	a.wakeAt, a.wakeKey = 1.5, "toi"
	for i = 61, 120 do M.step(w, { you }, i / 60, 1 / 60, flat) end
	check("báo xong thì tự lao vào đánh", a.state ~= "idle", a.state)
end

-- ===== mảnh sành, kẹo lặng, đầu lâu mồi =====
do
	local D = require("../src/shared/DoDungLogic")
	local kin = D.hidden(10, 5)
	check("kẹo lặng: trong hạn thì kín, hết hạn thì thôi", kin ~= nil and D.hidden(10, 11) == nil and D.hidden(nil, 0) == nil)
	local m = { x = 0, y = 0, z = 0, yaw = 0 }
	check("ngậm kẹo: lính canh khó thấy hơn hẳn", not C.spots(m, { x = 0, y = 0, z = -40, kin = kin }, yes) and C.spots(m, { x = 0, y = 0, z = -15, kin = kin }, yes) and not C.spots(m, { x = 0, y = 0, z = 10, kin = kin }, yes))
	local flat = { rand = function() return 0.5 end, ground = function(_, _, y) return y end, wall = function() return nil end, see = yes, shot = function(_, _, _, _, _, _, d) return d end, clear = yes }
	local function run(kind, elite, people, secs, set)
		local w = M.world(1)
		local a = M.add(w, kind, elite, 1, 0, 0, 0, 0, 1)
		if set then set(w, a) end
		for i = 1, secs * 60 do M.step(w, type(people) == "function" and people(i / 60) or people, i / 60, 1 / 60, flat) end
		return a, w
	end
	local you = { player = "toi", x = 0, y = 0, z = -35, dead = false }
	local hid = table.clone(you)
	hid.kin = kin
	check("không kẹo thì bị thấy ở 35 stud, có kẹo thì không", run("LinhDaoNgu", false, { you }, 2).state ~= "idle" and run("LinhDaoNgu", false, { hid }, 2).state == "idle")

	local a = run("LinhDaoNgu", false, { { player = "toi", x = 0, y = 0, z = 90, dead = false } }, 8, function(w, one) one.yaw = math.pi / 2 C.noise(w.mobs, 0, -25, 34, 0) end)
	check("sành vỡ: lính rảnh đi tới gần chỗ kêu", a.z < -15 and a.state == "idle", a.z)
	local n = C.noise({ { x = 0, z = 0, state = "idle", k = {}, rieng = true }, { x = 0, z = 0, state = "chase", k = {} }, { x = 0, z = 99, state = "idle", k = {} } }, 0, 0, 34, 0)
	check("boss, con đang đánh, con ở xa: không nghe", n == 0)

	local key = { UserId = 0 }
	local function people(t)
		local out = { { player = "toi", x = 0, y = 0, z = -12, dead = false } }
		if t > 2 and t < 8 then table.insert(out, { player = key, x = 14, y = 0, z = 0, dead = false, decoy = true, xuong = true, tam = 40 }) end
		return out
	end
	local w = M.world(1)
	local b, big, elite = M.add(w, "LinhDaoNgu", false, 1, 0, 0, 0, 0, 1), M.add(w, "CanhMoBua", false, 1, 4, 0, 0, 0, 2), M.add(w, "LinhDaoNgu", true, 1, -4, 0, 0, 0, 3)
	local mid, over
	for i = 1, 60 * 12 do
		M.step(w, people(i / 60), i / 60, 1 / 60, flat)
		if i == 60 * 6 then mid = { b.target, big.target, elite.target } end
		over = b.target
	end
	check("mồi: lính thường bỏ người vây lấy nó", mid[1] == key, tostring(mid[1]))
	check("mồi: kẻ canh mộ và đội trưởng không mắc", mid[2] ~= key and mid[3] ~= key)
	check("mồi tan thì quay lại đánh người", over == "toi", tostring(over))
	local w2 = M.world(1)
	local cap = M.add(w2, "LinhDaoNgu", true, 1, 0, 0, 0, 0, 9)
	cap.yaw, cap.wakeAt, cap.wakeKey = 0, 0, key
	M.step(w2, { { player = key, x = 0, y = 0, z = 14, dead = false, decoy = true, xuong = true, tam = 40 } }, 1, 1 / 60, flat)
	check("lính gọi thì đội trưởng cũng không chạy theo mồi", cap.target ~= key and cap.state == "idle", cap.state)
	local x, _, z, e = D.aim("sanh", 0, 0, 0, 0, { { x = 0, y = 0, z = -9, radius = 1 } })
	check("mảnh sành bay tới chỗ đang nhìn, không tự nhắm quái", e == nil and x == 0 and math.abs(z + D.KINDS.sanh.far) < 0.01)
end

-- ===== bùa có luật riêng =====
do
	local W = require("../src/shared/BuaLuat")
	local K = require("../src/shared/LootLogic")
	local F = require("../src/shared/CombatLogic")
	local CC = require("../src/shared/CombatConfig")
	local got, solo = {}, false
	for i = 1, 600 do
		got[W.pick(K.rng(i, "a"), false)] = true
		solo = solo or W.pick(K.rng(i, "a"), true) == "daydoi"
	end
	local again = false
	for i = 1, 300 do
		again = again or W.pick(K.rng(i, "b"), false, "cucdo") == "cucdo" or W.pick(K.rng(i, "b"), true, "vokiem") ~= "cucdo"
	end
	check("lá đang đeo thì không mời lại", not again)
	check("đủ 3 lá, chơi một mình thì không ra Dây Buộc Đôi", got.cucdo and got.daydoi and got.vokiem and not solo)
	local n, always, same = 0, true, true
	for i = 1, 2000 do
		local list = K.prize(i, "khoBau", "KhoBau1", 7, 2, nil, false)
		if list[3].kind == "luat" then n += 1 end
		always = always and K.charmPick(i, "khoBua", "KhoBua1", 7, false)[3].kind == "luat" and K.charmPick(i, "bo", "Bo1", 7, false)[3].kind == "bua"
		same = same and K.prize(i, "khoBau", "KhoBau1", 7, 2)[3].kind ~= "luat" and #list == 3
	end
	check("kho báu, tháp ấn: chừng 35% có lá luật. Kho bùa thì chắc chắn", math.abs(n / 2000 - W.CHANCE) < 0.04 and always and same, n / 2000)
	local s = K.new()
	local base = K.mods(s).dmg
	s.luat = "cucdo"
	check("Cục Đỏ: mạnh thêm 12%", math.abs(K.mods(s).dmg / base - 1.12) < 1e-6)
	local function fighter(luat)
		s.luat = luat
		return F.new(0, K.mods(s))
	end
	local f = fighter("cucdo")
	F.start(f, "heavy", 1)
	local r = F.takeHit(f, 10, 1.05, false)
	check("Cục Đỏ: đang vung trúng đòn vẫn vung tiếp", r == "tough" and f.act ~= nil, r)
	f = fighter(nil)
	F.start(f, "heavy", 1)
	r = F.takeHit(f, 10, 1.05, false)
	check("không có thì bị ngắt", r == "hit" and f.act == nil, r)
	f = fighter("cucdo")
	F.start(f, "dodge", 1)
	r = F.takeHit(f, 10, 1 + CC.DODGE.iframe + 0.05, false)
	check("Cục Đỏ: né hụt thì vẫn bị choáng", r == "hit", r)
	local function drink(luat)
		local g = fighter(luat)
		g.hp = 1
		F.start(g, "heal", 1)
		F.tickHeal(g, 5)
		return (g.hp - 1) / g.hpMax
	end
	check("Dây Buộc Đôi: mình hồi 40% thay vì 50%", math.abs(drink("daydoi") - 0.4) < 0.01 and math.abs(drink(nil) - 0.5) < 0.01)
	local function guard(luat, wait)
		local g = fighter(luat)
		g.stamina, g.stAt = 60, 1
		F.guardDown(g, 1)
		g.restUntil = 99
		local res = F.takeHit(g, 20, 1 + wait, true)
		return res, g.stamina
	end
	local r1, s1 = guard("vokiem", 0.02)
	local r2, s2 = guard(nil, 0.02)
	check("Vỏ Kiếm Rỗng: đỡ chuẩn được 15 thể lực", r1 == "parry" and r2 == "parry" and math.abs(s1 - s2 - 15) < 0.5, s1 - s2)
	r1, s1 = guard("vokiem", 0.9)
	r2, s2 = guard(nil, 0.9)
	check("Vỏ Kiếm Rỗng: đỡ thường tốn hơn 20%", r1 == "block" and r2 == "block" and math.abs((60 - s1) / (60 - s2) - 1.2) < 0.05, (60 - s1) / (60 - s2))
end

-- ===== khu =====
do
	local to = { x = 0, y = 0, z = 0, lx = 0, lz = -1, sx = 200, sy = 100, sz = 200 }
	local be = { x = 20, y = 0, z = 0, lx = 0, lz = -1, sx = 40, sy = 40, sz = 40 }
	check("khu nhỏ nằm trong khu to thì tính khu nhỏ", C.khuAt({ to, be }, 20, 0, 0) == be and C.khuAt({ to, be }, -50, 0, 0) == to and C.khuAt({ to, be }, 300, 0, 0) == nil)
	local v, t = 0, 0
	while v < 1 do
		v = C.ease(v, 1, 1, 1 / 60)
		t += 1 / 60
	end
	check("đổi khu mất chừng 3 giây, không giật", math.abs(t - C.KHU.secs) < 0.1, t)
end

-- ===== chuông lớn =====
do
	local k = C.CHUONG
	-- inside(t): lúc t có người trong vòng không. Trả về nhật ký "dot@giây"
	local function run(inside)
		local b, t, log = C.bell(), 0, {}
		while t < 200 do
			t += 0.1
			local e = C.bellStep(b, 0.1, inside(t))
			if e then
				table.insert(log, ("%s@%d"):format(e, math.floor(t + 0.05)))
				if e ~= "dot" then break end
			end
		end
		return table.concat(log, " ")
	end
	local r = run(function() return true end)
	check("chuông: đứng yên trong vòng thì đủ 3 đợt rồi xong", r == "dot@3 dot@23 dot@43 xong@63" or r == "dot@3 dot@23 dot@43 xong@62", r)
	r = run(function(t) return t < 12 end)
	check("chuông: bỏ đi 10 giây liền thì hỏng", r == "dot@3 hong@22" or r == "dot@3 hong@21", r)
	r = run(function(t) return t % 14 < 6 end)
	check("chuông: ra vào thì vẫn giữ được, nhưng giờ ở ngoài không tính", r:find("xong") ~= nil and tonumber(r:match("xong@(%d+)")) > 110, r)
	local ok, more = #k.luc == 3 and k.secs == 60 and k.cho >= C.BAO_TRUOC, true
	for n = 1, 4 do
		for i = 1, #k.luc do
			local l = C.bellTroops(n, i)
			local boss = 0
			for _, q in l do ok = ok and MC.KINDS[q[1]] ~= nil; boss += q[2] and 1 or 0 end
			ok = ok and boss >= 1 -- đợt nào cũng có đội trưởng
			more = more and (n == 1 or #l >= #C.bellTroops(n - 1, i))
		end
	end
	check("chuông: quái có thật, đợt nào cũng có đội trưởng, đông người thì quái không ít đi", ok and more)
	check("chuông: vòng giữ map ghi bậy thì kéo về", C.read("ChuongLon", {}).tam == k.tam and C.read("ChuongLon", { Tam = 3 }).tam == 18 and C.read("ChuongLon", { Tam = 0 / 0 }).tam == k.tam)
end

-- ===== Vật Tế =====
do
	local B = require("../src/shared/BossConfig")
	local BL = require("../src/shared/BossLogic")
	local goc = B.get("QuyDaBao")
	local dau = goc.DAU
	local c = C.offered(goc)
	local m1, m2, m3, m4 = C.offered(goc, 1).DAU, C.offered(goc, 2).DAU, C.offered(goc, 3).DAU, C.offered(goc, 4).DAU
	check("Vật Tế: đông người thì boss đánh đau hơn, quá ba người như ba", m1 < m2 and m2 < m3 and m3 == m4 and m1 > (goc.DAU or 1), ("%.2f %.2f %.2f"):format(m1, m2, m3))
	local name = next(goc.ATTACKS)
	local a, b = BL.damageOf({ cfg = goc }, { name = name }), BL.damageOf({ cfg = c }, { name = name })
	check("Vật Tế: boss đánh đau thêm đúng hệ số, bảng gốc không đổi", math.abs(b / a - C.TE.dau) < 1e-6 and goc.DAU == dau and c.id == goc.id)
	local nghi = #c.REST == #goc.REST and c.COMBO_CHANCE > goc.COMBO_CHANCE and c.COMBO_CHANCE < 1
	for i, s in goc.REST do nghi = nghi and math.abs(c.REST[i] - s * C.TE.nghi) < 1e-6 and c.REST[i] < s end
	check("Vật Tế: nghỉ ngắn hơn, hay đánh nối hơn, giờ báo trước đòn y nguyên", nghi and c.ATTACKS == goc.ATTACKS)
	local K = require("../src/shared/LootLogic")
	local bad = ""
	for i = 1, 800 do
		for n = 1, 2 do
			local x, y = K.nightReward(i, n, 9), K.nightReward(i, n, 9, true)
			if #x ~= 3 or #y ~= 4 or y[4].kind ~= "vukhi" then bad = "số món" end
			for j = 1, 3 do
				if x[j].kind ~= y[j].kind or x[j].fx ~= y[j].fx or (x[j].item and x[j].item.id) ~= (y[j].item and y[j].item.id) then bad = "3 món đầu bị đổi" end
				if y[j].item and y[j].item.id == y[4].item.id then bad = "trùng vũ khí" end
			end
			if y[4].item.tier < 3 then bad = "bậc thấp" end
		end
	end
	check("Vật Tế: 3 món cũ y nguyên, thêm món thứ 4 là vũ khí bậc cao khác loại", bad == "", bad)
	local Kinh = require("../src/shared/KinhLogic")
	check("Vật Tế ở đêm trùm cuối: thêm 1 mảnh kính, chỉ khi có mặt đủ 3 đêm", #Kinh.award(5, 9, 3, 0, 1).kinh == #Kinh.award(5, 9, 3, 0).kinh + 1 and #Kinh.award(5, 9, 2, 0, 1).kinh == #Kinh.award(5, 9, 2, 0).kinh)
end

do
	local bad = ""
	for k, c in Chu do
		if type(c.vi) ~= "string" or type(c.en) ~= "string" or c.vi == "" or c.en == "" then bad ..= k .. " " end
	end
	check("chữ nào cũng đủ Việt và Anh", bad == "", bad)
end

print(("%d PASS, %d FAIL"):format(pass, fail))
if fail > 0 then error("có bài hỏng") end
