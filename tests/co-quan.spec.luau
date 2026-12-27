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
		out = out and table.find(C.THU_TU, k) ~= nil
	end
	check("thẻ nào cũng có trong thứ tự dựng", out)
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

do
	local bad = ""
	for k, c in Chu do
		if type(c.vi) ~= "string" or type(c.en) ~= "string" or c.vi == "" or c.en == "" then bad ..= k .. " " end
	end
	check("chữ nào cũng đủ Việt và Anh", bad == "", bad)
end

print(("%d PASS, %d FAIL"):format(pass, fail))
if fail > 0 then error("có bài hỏng") end
