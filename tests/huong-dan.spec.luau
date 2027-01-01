-- Gợi ý người mới: đúng lúc, mỗi lúc 1 câu, làm được thì thôi, không lải nhải. Chỗ đặt khung gợi ý không đè gì ở mọi cỡ màn.
local H = require("../src/shared/HuongDanLogic")
local T = require("../src/shared/TouchLayout")
local Lang = require("../src/shared/Lang")
local pass, fail = 0, 0
local function check(name, ok, d)
	if ok then pass += 1 else fail += 1 end
	print(("%s | %s%s"):format(ok and "PASS" or "FAIL", name, d ~= nil and (" | " .. tostring(d)) or ""))
end
local function s(o) local x = { stage = "day", hp = 1, flasks = 3 } for k, v in o or {} do x[k] = v end return x end
-- chạy từ t0 tới t1, trả về chuỗi các câu đã hiện
local function run(st, t0, t1, fn)
	local seen, last = {}, nil
	for t = t0, t1, 0.1 do
		local id = H.step(st, fn(t), t)
		if id and id ~= last then table.insert(seen, id) end
		last = id
	end
	return table.concat(seen, " ")
end

-- ===== từng câu hiện đúng lúc =====
do
	local cases = {
		{ "cong", { stage = "lobby" } }, { "danh", { foe = 12 } }, { "ne", { foe = 8, threat = true } }, { "do", { foe = 8, threat = true }, { "ne" } }, { "binh", { hp = 0.3, foe = 5 } },
		{ "phathe", { stage = "night", foe = 9, boss = true }, { "ne", "danh" } }, { "ketlieu", { stage = "night", boss = true, stagger = true, threat = true } }, { "suong", { fogOut = true } },
		{ "cuu", { mate = true, hp = 0.2 } }, { "kynang", { foe = 9, skill = true }, { "danh" } }, { "chieucuoi", { foe = 9, skill = true, ult = true }, { "danh" } },
		{ "tru", { level = true } }, { "lo", { forge = true } }, { "chia", { key = true } }, { "bay", { trap = true } }, { "canh", { spied = true, foe = 14 } }, { "dodung", { item = true, foe = 9 }, { "ne", "danh" } }, { "thung", { crate = true } }, { "laudai", { castle = true } }, { "kynang", { stage = "lobby", foe = 9, skill = true }, { "danh" } },
	}
	local had = {}
	for _, c in cases do
		local learned = {}
		for _, id in c[3] or {} do learned[id] = true end
		local got = H.step(H.new(learned), s(c[2]), 10)
		check(("%s hiện khi cần (%s)"):format(c[1], c[2].stage or "day"), got == c[1], got)
		had[c[1]] = true
		for id in H.BY do learned[id] = true end
		check(c[1] .. ": học rồi thì im", H.step(H.new(learned), s(c[2]), 10) == nil)
	end
	local miss = ""
	for id in H.BY do
		if not had[id] then miss ..= id .. " " end
		if not Lang.TEXT["GY_" .. id] then miss ..= "thiếu chữ " .. id .. " " end
	end
	check("câu nào cũng có chữ, có lúc hiện", miss == "", miss)
	check("đủ 12 việc trong hợp đồng", #H.TIPS >= 12, #H.TIPS)
	check("ngày yên ổn, không có gì để nhắc: im", H.step(H.new(), s(), 5) == nil)
	check("đứng cạnh địch thì không nhắc đi lên cấp, rèn, mở cửa, coi chừng bẫy", H.step(H.new({ danh = true }), s({ foe = 5, level = true, forge = true, key = true, trap = true }), 5) == nil)
	check("tổng kết, bình minh: im", H.step(H.new(), s({ stage = "result", foe = 3, hp = 0.1 }), 5) == nil and H.step(H.new(), s({ stage = "dawn", level = true }), 5) == nil)
	check("hết bình thì không bảo uống", H.step(H.new({ danh = true }), s({ hp = 0.1, flasks = 0, foe = 5 }), 5) == nil)
end

-- ===== nhịp =====
do
	local st = H.new({ danh = true })
	-- địch giơ tay 0,6 giây rồi thôi: câu vẫn ở lại đủ đọc
	local on = 0
	for t = 0, 10, 0.1 do on += H.step(st, s({ foe = 8, threat = t < 0.6 }), t) == "ne" and 0.1 or 0 end
	check("đòn vụt qua: câu vẫn ở lại chừng 3,5 giây", on >= 3.3 and on <= 4.2, on)
	check("vừa nhắc xong thì nghỉ, không nhắc lại ngay", H.step(st, s({ foe = 8, threat = true }), 12) == nil)
	check("nghỉ đủ thì nhắc lại", H.step(st, s({ foe = 8, threat = true }), 45) == "ne")
	local n = H.new({ danh = true })
	local seen = run(n, 0, 1200, function() return s({ foe = 8, threat = true }) end)
	check("không chịu làm: nhắc đúng 4 lần rồi thôi", seen == "ne ne ne ne", seen)
	local a = H.new()
	check("hiện lâu nhất 14 giây", (function() local x = 0 for t = 0, 30, 0.1 do x += H.step(a, s({ level = true }), t) == "tru" and 0.1 or 0 end return math.abs(x - 14) < 0.3 end)())
	local b = H.new()
	H.step(b, s({ foe = 9 }), 0)
	check("việc gấp chen ngang việc thường", H.step(b, s({ foe = 9, hp = 0.2 }), 0.5) == "danh" and H.step(b, s({ foe = 9, hp = 0.2 }), 1.2) == "binh")
	check("việc thường không chen ngang việc gấp", H.step(b, s({ foe = 9, hp = 0.2, level = true }), 3) == "binh")
	check("làm được: tắt ngay, báo là mới học", H.done(b, "binh", 3) and H.step(b, s({ hp = 0.2 }), 3.1) == nil and not H.done(b, "binh", 4))
	check("chưa hiện mà đã biết làm: khỏi nhắc luôn", H.done(b, "ne", 5) and H.step(b, s({ foe = 40, threat = true }), 9) ~= "ne")
	check("mã lạ không lỗi", H.done(b, "x", 5) == false and next(H.new({ x = true }).learned) == nil)
	local c = H.new()
	H.step(c, s({ foe = 9 }), 0)
	check("mở bảng hoặc gục thì tắt", H.step(c, s({ foe = 9, busy = true }), 1) == nil and H.step(c, s({ foe = 9, dead = true }), 2) == nil)
	check("vừa hiện đã bị che thì không tính lần, đóng bảng là hiện lại", c.count.danh == 0 and H.step(c, s({ foe = 9 }), 4) == "danh")
	local d = H.new()
	H.step(d, s({ fogOut = true }), 0)
	local id, learned = H.step(d, s({ fogOut = false }), 8)
	check("vào được vòng thì tự coi là học xong", id == nil and learned == "suong" and d.learned.suong)
	local e = H.new()
	H.step(e, s({ fogOut = true }), 0)
	id, learned = H.step(e, s(), 4)
	check("hết vòng mà không vào: chưa học", learned == nil and not e.learned.suong)
	H.forget(d)
	check("xem lại: quên hết, hiện lại từ đầu", H.step(d, s({ fogOut = true }), 9) == "suong")
	-- vứt bừa tình hình vào: không lỗi, không bao giờ nhấp nháy dưới 1 giây (trừ khi bị che)
	local r, z = H.new(), 7
	local function rnd() z = z * 16807 % 2147483647 return z / 2147483647 end
	local cur, from, short, x, late, was = nil, 0, 99, s(), "", "day"
	for t = 0, 3000, 0.1 do
		if rnd() < 0.2 then
			x = s({ stage = rnd() < 0.7 and "day" or "night", foe = rnd() < 0.6 and rnd() * 40 or nil, boss = rnd() < 0.3, threat = rnd() < 0.3, hp = rnd(), flasks = math.floor(rnd() * 4), stagger = rnd() < 0.1, mate = rnd() < 0.1, skill = rnd() < 0.5, ult = rnd() < 0.2, level = rnd() < 0.3, forge = rnd() < 0.2, key = rnd() < 0.2, fogOut = rnd() < 0.2 or nil })
		end
		local now = H.step(r, x, t)
		if now ~= cur then
			if cur and x.stage == was then short = math.min(short, t - from) end
			cur, from = now, t
		end
		was = x.stage
		if now and not H.BY[now].stage[x.stage] then late ..= now .. " " end
	end
	check("tình hình đổi loạn xạ: không câu nào chớp dưới 1 giây", short >= 0.95, short)
	check("đêm xuống: câu của ban ngày tắt ngay", late == "", late)
end

-- ===== nút theo thiết bị =====
do
	local d = "phim"
	for _, x in { { "Gamepad1", "tay" }, { "MouseMovement", "tay" }, { "Accelerometer", "tay" }, { "Focus", "tay" }, { "Keyboard", "phim" }, { "Touch", "cham" }, { "TextInput", "cham" }, { "MouseButton1", "phim" }, { "Gamepad3", "tay" } } do
		d = H.device(x[1], d)
		check("vừa dùng " .. x[1] .. " -> " .. x[2], d == x[2], d)
	end
	check("tên phím", H.key("LeftShift", false) == "Shift" and H.key("F", false) == "F" and H.key("ButtonR1", false) == "RB" and H.key("ButtonR1", true) == "R1" and H.key("ButtonB", true) == "PHIM_TRON")
	local miss = ""
	for code, p in H.PAD do for _, n in p do if n:sub(1, 5) == "PHIM_" and not Lang.TEXT[n] then miss ..= code .. " " end end end
	check("tên nào của tay cầm cũng có chữ", miss == "", miss)
	local bad = ""
	for _, t in H.TIPS do
		local _, n = Lang.TEXT["GY_" .. t.id].vi:gsub("%%s", "")
		if n ~= #t.nut then bad ..= t.id .. " " end
	end
	check("số chỗ điền nút trong câu khớp với bảng", bad == "", bad)
end

-- ===== chỗ đặt khung =====
do
	local bad, least = {}, 999
	for _, z in { { 568, 262 }, { 667, 317 }, { 780, 332 }, { 844, 332 }, { 1024, 710 }, { 1280, 660 }, { 1920, 1000 } } do
		local w, h = z[1], z[2]
		for _, touch in { true, false } do for _, boss in { true, false } do for _, mates in { true, false } do
			if touch or w >= 1024 then
				local r = T.tip(w, h, touch, boss, mates)
				local what = ("%dx%d %s%s%s"):format(w, h, touch and "chạm" or "PC", boss and " boss" or "", mates and " có đồng đội" or "")
				least = math.min(least, r.w)
				local list = {
					{ "máu", 0, 0, 12 + w * 0.24, 67 }, { "cấp, túi", 0, 67, 13 + math.clamp(w * 0.24, 214, 260), 120 }, { "đồng hồ, máu boss", w * 0.29, 0, w * 0.71, 50 },
					{ "bản đồ nhỏ", w - (T.mapSize(w, h)) - 10, 0, w, select(2, T.mapSize(w, h)) + 10 },
				}
				if not boss then table.insert(list, { "dòng sự kiện", w * 0.29, 52, w * 0.71, 74 }) end
				if boss then table.insert(list, { "boss", w / 2 - h * 0.22, h * 0.12, w / 2 + h * 0.22, h * 0.76 }) end
				if mates then table.insert(list, { "đồng đội", 0, 120, T.MATES.x + T.MATES.w, 178 }) end
				if touch then
					local btns, jump = T.layout(w, h)
					btns.Nhay = jump
					for name, b in btns do table.insert(list, { name, b.x - b.size / 2, b.y - b.size / 2, b.x + b.size / 2, b.y + b.size / 2 }) end
				else
					table.insert(list, { "dòng phím", 0, h - 30, w, h })
					table.insert(list, { "nút nhân vật", w - 141, h - 111, w, h })
				end
				if r.x < 0 or r.y < 0 or r.x + r.w > w or r.y + r.h > h or r.w < 150 then table.insert(bad, what .. (" ra ngoài / hẹp %d"):format(r.w)) end
				for _, b in list do
					if r.x < b[4] and r.x + r.w > b[2] and r.y < b[5] and r.y + r.h > b[3] then table.insert(bad, what .. " đè " .. b[1]) end
				end
			end
		end end end
	end
	check("khung gợi ý không đè gì, không che boss, ở 7 cỡ màn", #bad == 0, table.concat(bad, "; "))
	print("  khung hẹp nhất: " .. least)
	-- mũi tên ở mép màn (xe tang, người bị săn, đồng đội gục, đòn ngoài khung nhìn), mọi hướng
	local hit, stuck, R, tilt = {}, 0, T.ARROW / 2, 0
	for _, z in { { 568, 262, true }, { 667, 317, true }, { 780, 332, true }, { 844, 332, true }, { 1024, 710, true }, { 1024, 710, false }, { 1920, 1000, false } } do
		local w, h, touch = z[1], z[2], z[3]
		for case = 0, 9 do -- có / không có dòng sự kiện, 4 chỗ của khung gợi ý và lúc không có khung
		local event, k = case >= 5, case % 5
		local r = k > 0 and T.tip(w, h, touch, k > 2, k % 2 == 0) or nil
		local edge = T.edges(w, h, touch, event, r)
		local list = {}
		local e = T.event(w, h, touch)
		if event then table.insert(list, { "dòng sự kiện", e.x, e.y, e.x + e.w, e.y + e.h }) end
		if r then table.insert(list, { "khung gợi ý", r.x, r.y, r.x + r.w, r.y + r.h }) end
		local sum = 0
		for deg = 0, 357, 3 do
			local x, y = edge(math.rad(deg))
			sum += math.abs((math.deg(math.atan2(x - w / 2, h / 2 - y)) - deg + 180) % 360 - 180)
			if x - R < 0 or y - R < 0 or x + R > w or y + R > h then stuck += 1 end
			for _, b in list do
				if x + R > b[2] and x - R < b[4] and y + R > b[3] and y - R < b[5] then table.insert(hit, ("%dx%d %d độ đè %s"):format(w, h, deg, b[1])) end
			end
		end
		tilt = math.max(tilt, sum / 120)
		if case % 5 == 0 or case == 1 or case == 3 then print(("  %dx%d %s sự kiện %s gợi ý %d: mũi tên lệch trung bình %.0f độ"):format(w, h, touch and "cảm ứng" or "PC", tostring(event), k, sum / 120)) end
		end
	end
	local over = {}
	for _, z in { { 568, 262, true }, { 667, 317, true }, { 780, 332, true }, { 844, 332, true }, { 1024, 710, true }, { 1024, 710, false }, { 1920, 1000, false } } do
		local w, h, touch = z[1], z[2], z[3]
		local e = T.event(w, h, touch)
		local list = { { "đồng hồ", 0, 0, w, 50 }, { "máu", 0, 0, 12 + w * 0.24, 67 }, { "TÚI", 0, 67, 110, 120 }, { "bản đồ", w - (T.mapSize(w, h)) - 8, 0, w, select(2, T.mapSize(w, h)) + 8 } }
		if touch then for name, b in (T.layout(w, h)) do table.insert(list, { name, b.x - b.size / 2, b.y - b.size / 2, b.x + b.size / 2, b.y + b.size / 2 }) end end
		for _, mates in { false, true } do
			local b, t = T.banner(w, h, mates), T.tip(w, h, touch, false, mates)
			table.insert(list, { "banner", b.x, b.y, b.x + b.w, b.y + b.h })
			table.insert(list, { "khung gợi ý", t.x, t.y, t.x + t.w, t.y + t.h })
		end
		if e.w < 170 then table.insert(over, ("%dx%d hẹp %d"):format(w, h, e.w)) end
		for _, b in list do
			if e.x < b[4] and e.x + e.w > b[2] and e.y < b[5] and e.y + e.h > b[3] then table.insert(over, ("%dx%d đè %s"):format(w, h, b[1])) end
		end
	end
	check("dòng sự kiện không đè, không bị nút nào che", #over == 0, table.concat(over, "; "))
	print(("  lệch nhiều nhất: %.0f độ"):format(tilt))
	check("mũi tên mép màn không đè dòng sự kiện, khung gợi ý, ở mọi hướng", #hit == 0 and stuck == 0, #hit .. " chỗ: " .. table.concat(hit, "; ", 1, math.min(6, #hit)))
end
print(("KẾT QUẢ: %d PASS, %d FAIL"):format(pass, fail))
if fail > 0 then error("có test FAIL") end
