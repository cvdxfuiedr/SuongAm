-- Autotest người mới: gợi ý hiện đúng lúc và tắt khi làm được, đổi nút theo thiết bị, vừa mọi cỡ màn, cài đặt có tác dụng và được cất,
-- tin bậy không lọt, rời ra vào lại không mất và không nhân đôi đồ. Chạy: tools\autotest.ps1 -Phan tranMoi -TimeoutSec 400
local Shared = game:GetService("ReplicatedStorage").Shared
local K = require(Shared.KinhLogic)
local R = require(Shared.RunConfig)
local Tips = require(Shared.HuongDanLogic)
local Fog = require(script.Parent.Fog)
local SuKien = require(script.Parent.SuKien)
local Kho = require(script.Parent.Kho)
local CaiDatKho = require(script.Parent.CaiDatKho)

return function(t)
	local check, until_, ask, Fight, Run, Loot, p = t.check, t.until_, t.ask, t.Fight, t.Run, t.Loot, t.p
	local function me() return (Fight.debug())[p] end
	local function boss() local _, b = Fight.debug() return b end
	local function st() return (Loot.debug())[p] end
	local function data() return (Kho.get(p)) end
	local function stage(name: string, secs: number): boolean
		return until_(function() return Run.stage == name end, secs)
	end
	-- câu này đang hiện trên màn
	local function shows(id: string, secs: number): (boolean, string)
		local g
		local ok = until_(function()
			g = ask("goiY")
			return g.cur == id and g.visible
		end, secs)
		return ok, ("đang hiện %s: %s"):format(tostring(g.cur), g.text)
	end
	-- máy mình và kho của server đều nhớ là đã học
	local function knows(id: string): (boolean, string)
		return until_(function() return ask("goiY").learned[id] == true and data().daHoc[id] == true end, 3), id
	end
	-- coi như đã học mọi câu trừ mấy câu này, để thử từng câu một
	local function only(...)
		local keep, list = { ... }, {}
		ask("goiYQuen")
		until_(function() return next(data().daHoc) == nil end, 2)
		for _, x in Tips.TIPS do
			if not table.find(keep, x.id) then table.insert(list, x.id) end
		end
		task.wait(1.2)
		ask("goiYHoc", list)
		task.wait(1.6)
	end

	check("vào game thì ở sảnh", stage("lobby", 15), Run.stage)
	until_(function() return data() ~= nil end, 5)
	check("người mới: chưa học gì, cài đặt mặc định", next(data().daHoc) == nil and data().caiDat.goiY and data().kho == -1)
	-- ===== ở sảnh =====
	check("sảnh: có gợi ý ngay", until_(function() return ask("goiY").visible end, 6), ask("goiY").text)
	t.shot("1-sanh")
	local one = ask("sanhMotCau")
	check("sảnh: gợi ý trùm kín dòng của sảnh, chỉ đọc 1 câu", one.tip and one.over, one.why)
	for _, x in { { "phim", "vi", "chuột trái" }, { "tay", "vi", "RB" }, { "cham", "vi", "ĐÁNH" }, { "phim", "en", "left mouse" }, { "tay", "en", "RB" }, { "cham", "en", "ATTACK" }, { "phim", "vi", "chuột trái" } } do
		ask("goiYEp", "danh")
		ask("tieng", x[2])
		ask("thietBi", x[1])
		check(("đổi sang %s giữa chừng: câu đổi nút theo (%s)"):format(x[1], x[2]), until_(function() return ask("goiY").text:find(x[3], 1, true) ~= nil end, 1), ask("goiY").text)
	end
	ask("goiYEp", nil)
	local straw = workspace:FindFirstChild("NguoiRom", true)
	local function beside(at: Vector3)
		local hit = workspace:Raycast(at + Vector3.new(0, 12, 8), Vector3.new(0, -60, 0))
		p.Character:PivotTo(CFrame.new((hit and hit.Position or at) + Vector3.new(0, 4, 0)))
	end
	check("có mốc người rơm", straw ~= nil)
	if straw then
		local home = p.Character:GetPivot()
		only("kynang", "chieucuoi")
		beside(straw:IsA("Model") and straw:GetPivot().Position or straw.Position)
		check("cạnh người rơm, chiêu cuối đầy: nhắc chiêu cuối", shows("chieucuoi", 5))
		ask("goiYHoc", { "chieucuoi" })
		check("rồi nhắc kỹ năng", shows("kynang", 5))
		ask("tap", "KyNang")
		check("bấm kỹ năng là học xong", knows("kynang"))
		p.Character:PivotTo(home)
		ask("goiYQuen")
		task.wait(1.5)
	end
	ask("tap", "Danh")
	check("đánh một nhát là học xong câu đánh", knows("danh"))
	-- ===== vừa mọi cỡ màn =====
	for _, s in { { 568, 262, true }, { 667, 317, true }, { 780, 332, true }, { 844, 332, true }, { 1024, 710, true }, { 1024, 710, false }, { 1280, 660, false } } do
		for _, code in { "vi", "en" } do
			local miss = ask("goiYPhone", s[1], s[2], code, s[3])
			check(("mọi câu ở màn %dx%d %s %s"):format(s[1], s[2], s[3] and "cảm ứng" or "phím + tay cầm", code), miss == "", miss)
			miss = ask("muiTenPhone", s[1], s[2], code, s[3])
			check(("mũi tên mép màn không đè dòng sự kiện, gợi ý ở %dx%d %s"):format(s[1], s[2], code), miss == "", miss)
		end
	end
	-- ===== cài đặt =====
	local sent, to = ask("keoNhanh", 60)
	check("kéo thanh âm lượng 60 nhịp: gửi tối đa 2 tin", sent >= 1 and sent <= 2, sent)
	check("server nhớ mức cuối cùng", until_(function() return data().caiDat.nhac == to end, 2) and to == 0.3, data().caiDat.nhac)
	local shake, size = ask("soVaRung")
	check("bình thường: có rung, số cỡ vừa", shake == 0.9 and size["123"] == 22 and size["-45"] == 22, ("%.1f %s"):format(shake, tostring(size["123"])))
	ask("caiDat", "rung", false)
	ask("caiDat", "so", 3)
	shake, size = ask("soVaRung")
	check("tắt rung thì đứng yên, số TO thì to hơn", shake == 0 and size["123"] == 31, ("%.1f %s"):format(shake, tostring(size["123"])))
	task.wait(1)
	ask("caiDat", "so", 0)
	shake, size = ask("soVaRung")
	check("tắt số sát thương: số không hiện, chữ vẫn hiện", size["123"] == nil and size["-45"] == nil and size["ĐỠ CHUẨN"] ~= nil)
	ask("caiDat", "tuKhoa", false)
	check("server nhớ cả bốn món", until_(function() local c = data().caiDat return c.rung == false and c.so == 0 and c.tuKhoa == false and c.nhac == 0.3 end, 2))
	ask("bag", "am")
	check("bảng cài đặt mở thì gợi ý nhường chỗ", until_(function() return not ask("goiY").visible end, 1))
	t.shot("2-bang-cai-dat")
	ask("bag", nil)
	ask("small", 667, 317)
	ask("bag", "am")
	t.shot("3-bang-cai-dat-dien-thoai")
	ask("bag", nil)
	ask("manThuong")
	-- ===== tin bậy gửi thẳng tới server =====
	local touched, change = 0, Kho.onChange
	Kho.onChange = function(q) touched += 1 return change(q) end
	local before = table.clone(data().caiDat)
	local xu = data().xu
	task.wait(2.5) -- cho đầy lại hạn mức tin
	local ok, err = pcall(function()
		for _, x in { { nil, nil }, { 5, 5 }, { "dat", 5 }, { "dat", { nhac = "to", tieng = 0 / 0, rung = 1, xu = 999, so = {} } }, { "hoc", "la" }, { "hoc", {} }, { "hoc", 0 / 0 }, { {}, {} } } do
			CaiDatKho.receive(p, x[1], x[2])
		end
	end)
	local same = true
	for k, v in data().caiDat do same = same and before[k] == v end
	check("tin sai kiểu, tên lạ: không lỗi, không đổi gì", ok and same and data().xu == xu and data().daHoc.la == nil, err)
	task.wait(2.5)
	for i = 1, 200 do CaiDatKho.receive(p, "dat", { tieng = (i % 20) / 20 }) end
	check("200 tin một lúc: chỉ nhận trong hạn mức", data().caiDat.tieng == 0.5 or data().caiDat.tieng == 0.55, data().caiDat.tieng)
	check("đổi cài đặt không bắt kho ghi ngay", touched == 0, touched)
	Kho.onChange = change
	task.wait(2.5)
	-- ===== rời ra vào lại: cất và đọc lại kho thật (bộ nhớ) =====
	local function again()
		Fight.onLeave(p)
		task.wait(1)
		Fight.onJoin(p)
		return until_(function() return data() ~= nil end, 10)
	end
	check("rời ra vào lại: đọc được kho", again())
	local c = data().caiDat
	check("cài đặt, gợi ý đã học còn nguyên", c.rung == false and c.so == 0 and c.tuKhoa == false and c.nhac == 0.3 and data().daHoc.danh == true)
	ask("caiDat", "rung", true)
	ask("caiDat", "so", 2)
	-- ===== trong trận =====
	only("cong", "binh", "tru", "lo", "chia", "suong")
	Run.startMatch(7)
	check("vào ngày 1", stage("day", 2))
	check("lên đường là học xong câu vào cổng", knows("cong"))
	task.wait(3.5)
	me().f.hp = me().f.hpMax * 0.3
	Fight.sync(p)
	check("máu thấp: nhắc uống bình", shows("binh", 3))
	t.shot("4-mau-thap")
	ask("tap", "Binh")
	check("uống là học xong, khen rồi tắt", knows("binh"))
	check("lời khen tự tắt", until_(function() return not ask("goiY").visible end, 4), ask("goiY").text)
	Fight.refill(p)
	Loot.souls(p, 400)
	check("đủ Đốm Sáng: nhắc tới Trụ Chuông", shows("tru", 5))
	ask("goiYHoc", { "tru" })
	Loot.mobDead({ id = 9001, kind = "LinhDaoNgu", elite = true, bac = 1, x = 0, y = 0, z = 0, by = p })
	check("có 1 chìa, 1 đá", Loot.keys() == 1 and st().s.stones == 1, ("%d %d"):format(Loot.keys(), st().s.stones))
	task.wait(1)
	ask("bag", nil) -- bảng chọn thưởng tự mở
	st().s.level = 5
	Loot.changed(p)
	check("có đá, đủ cấp: nhắc tới lò rèn", shows("lo", 6))
	ask("goiYHoc", { "lo" })
	-- đứng phía ngoài một cửa lối tắt còn cài then
	local _, by = require(script.Parent.CoQuan).debug()
	local e = by.CuaTat and by.CuaTat[1]
	check("map có cửa lối tắt", e ~= nil)
	if e then
		local look = (e.cf.LookVector * Vector3.new(1, 0, 1)).Unit
		local at = e.cf.Position - Vector3.new(0, e.size.Y / 2, 0) + look * 9
		pcall(p.RequestStreamAroundAsync, p, at, 8)
		Fight.revive(p, CFrame.lookAt(at, at - look))
		task.wait(1.5)
	end
	check("có chìa, gần cửa lối tắt: nhắc mở cửa", shows("chia", 6))
	t.shot("5-chia-khoa")
	-- rớt mạng rồi vào lại, 2 lần liền
	local a = st().s
	local was = { a.stones, Loot.keys(), #st().pending, a.souls, #a.weapons, st().pending[1] and st().pending[1].id }
	Fight.onLeave(p) Fight.onJoin(p)
	Fight.onLeave(p) task.wait(0.5) Fight.onJoin(p)
	a = st().s
	local now = { a.stones, Loot.keys(), #st().pending, a.souls, #a.weapons, st().pending[1] and st().pending[1].id }
	check("rớt mạng vào lại: đá, chìa, thưởng chờ, Đốm Sáng y nguyên, không nhân đôi", table.concat(was, " ") == table.concat(now, " ") and was[3] == 1, table.concat(was, " ") .. " -> " .. table.concat(now, " "))
	until_(function() return data() ~= nil end, 10)
	ask("goiYHoc", { "chia" })
	-- sự kiện: dấu trên bản đồ nhỏ, tiếng báo
	local heard = {}
	local function listen() -- amLog đưa những tiếng đã kêu rồi đếm lại từ đầu
		for name in ask("amLog", true) do heard[name] = true end
		return heard
	end
	listen()
	table.clear(heard)
	local function event(kind: string)
		SuKien.force = { kind = kind, day = Run.day, at = 0 }
		SuKien.start(Run.seed, Run.day, 1, Run.plan)
	end
	local d
	event("xetang")
	check("xe tang: có ô trên bản đồ nhỏ, đúng chỗ, có chú thích", until_(function() d = ask("dauSuKien") return d.cart and not d.prey and d.key ~= "" and d.off < 0.02 and d.inside end, 5), d and ("%s lệch %s"):format(d.key, tostring(d.off)))
	t.shot("9-xe-tang")
	ask("small", 667, 317)
	task.wait(0.3)
	t.shot("10-xe-tang-dien-thoai")
	ask("manThuong")
	for _, x in ask("chuThichSuKien") do check("chú thích xe tang vừa ô: " .. x.text, x.fits) end
	SuKien.stop()
	check("xe tang hết thì dấu tắt", until_(function() d = ask("dauSuKien") return not d.cart and d.key == "" end, 3))
	event("kesan")
	check("kẻ săn: người bị nhắm có vòng đỏ trên bản đồ", until_(function() d = ask("dauSuKien") return d.prey and not d.cart and d.key ~= "" end, 5), d and d.key)
	task.wait(4.2) -- chữ báo giữa màn tắt
	ask("small", 568, 262)
	task.wait(0.3)
	t.shot("11-ke-san-dien-thoai-nho")
	ask("manThuong")
	for _, x in ask("chuThichSuKien") do check("chú thích người bị săn vừa ô: " .. x.text, x.fits) end
	SuKien.stop()
	check("kẻ săn đi thì vòng tắt", until_(function() d = ask("dauSuKien") return not d.prey and d.key == "" end, 3))
	event("tanlua")
	until_(function() return listen().SK_TanLua end, 5)
	SuKien.stop()
	SuKien.force = nil
	check("ba sự kiện đều có tiếng báo riêng", heard.SK_XeTang and heard.SK_KeSan and heard.SK_TanLua, ("%s %s %s"):format(tostring(heard.SK_XeTang), tostring(heard.SK_KeSan), tostring(heard.SK_TanLua)))
	-- lính canh mộ giơ kiếm gạt đòn: có tiếng riêng
	local at = me().root.Position
	local m = t.Mobs.spawn("CanhMoKiem", at.X, at.Y, at.Z - 7, { bac = 1, leash = 46, target = p })
	local blocked = until_(function()
		Fight.refill(p)
		m.blockAt, m.hp = 0, m.maxHp
		t.Mobs.hit(p, m.x - math.sin(m.yaw) * 4, at.Y, m.z - math.cos(m.yaw) * 4, math.sin(m.yaw), math.cos(m.yaw), 8, -1, 1, 1, Fight.clock(), 1)
		return m.state == "guard"
	end, 15)
	task.wait(0.4)
	check("lính gạt đòn: có tiếng GatDon", blocked and listen().GatDon ~= nil, ("gạt %s"):format(tostring(blocked)))
	t.Mobs.clear()
	ask("amLog", false)
	Fight.refill(p)
	-- sương: đứng ngoài vòng sắp tới
	Run.startAt = Fight.clock() - R.DAY[2].at - 0.5
	Fog.start(Run.plan, Run.startAt)
	local ring = Run.plan.rings[2]
	local far = Vector3.new(ring.x + (ring.x > 0 and -1 or 1) * (ring.r + 25), 0, ring.z)
	ask("goiYHoc", { "ne", "danh" })
	local function put(at: Vector3) -- đặt xuống đất
		local hit = workspace:Raycast(at + Vector3.new(0, 150, 0), Vector3.new(0, -400, 0))
		p.Character:PivotTo(CFrame.new((hit and hit.Position or at) + Vector3.new(0, 4, 0)))
	end
	put(far)
	check("ngoài vòng lúc sương sắp thu: nhắc chạy vào", shows("suong", 7))
	t.shot("6-suong")
	put(Vector3.new(ring.x, 0, ring.z))
	check("vào vòng rồi thì tự hiểu là học xong", knows("suong"))
	-- ===== boss =====
	only("ne", "do", "phathe", "ketlieu")
	Run.forceBoss = "KeGacChuong"
	Run.toNight()
	check("tới đêm", stage("night", 5) and until_(function() return ask("status").boss ~= "none" end, 3))
	check("tắt tự khóa: vào trận boss không tự khóa", ask("dangKhoa") == false)
	ask("caiDat", "tuKhoa", true)
	check("bật lại thì khóa ngay", until_(function() return ask("dangKhoa") == true end, 1))
	check("boss giơ đòn: nhắc né", until_(function()
		Fight.refill(p)
		return ask("goiY").cur == "ne"
	end, 20), ask("goiY").text)
	t.shot("7-boss")
	ask("small", 667, 317)
	task.wait(0.3)
	t.shot("8-boss-dien-thoai")
	ask("manThuong")
	Fight.refill(p)
	until_(function() ask("tap", "Ne") task.wait(0.4) return ask("goiY").learned.ne == true end, 6)
	check("né là học xong", knows("ne"))
	Fight.refill(p)
	until_(function() ask("tap", "Do") task.wait(0.4) return ask("goiY").learned["do"] == true end, 6)
	check("đỡ là học xong", knows("do"))
	check("đánh boss: nhắc phá thế", until_(function() Fight.refill(p) return ask("goiY").cur == "phathe" end, 15), ask("goiY").text)
	Fight.refill(p)
	local at = me().root.Position - workspace.SanDau.TamSan.Position
	Fight.setBoss({ state = "stagger", untilT = Fight.clock() + 9, x = at.X, z = at.Z - boss().cfg.RADIUS - 3 })
	check("boss choáng: nhắc kết liễu", shows("ketlieu", 5))
	until_(function() ask("tap", "Danh") task.wait(0.5) return ask("goiY").learned.ketlieu == true end, 5)
	check("kết liễu là học xong", knows("ketlieu"))
	-- ===== tắt gợi ý, xem lại =====
	ask("caiDat", "goiY", false)
	check("tắt gợi ý là tắt ngay", until_(function() return not ask("goiY").visible end, 1))
	task.wait(0.8)
	ask("goiYQuen")
	check("xem lại: quên hết ở cả máy lẫn kho, bật lại", until_(function() return next(data().daHoc) == nil and data().caiDat.goiY == true end, 3))
	check("bảng DEV có trong Studio", ask("dev"))
end
