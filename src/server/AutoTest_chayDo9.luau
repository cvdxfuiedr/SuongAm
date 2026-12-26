-- Autotest đồ đạc trên map lớn (bước 9): đồ đặt đủ theo mốc, quái canh sinh / cất / nhớ, tháp ấn, tường giả, thùng, quặng, bản đồ kho báu, bọ, kho bùa, giá vũ khí, lái buôn, đồ dùng, cỡ điện thoại.
-- Chạy: tools\autotest.ps1 -Phan chayDo9 -TimeoutSec 420
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local LogService = game:GetService("LogService")
local Shared = ReplicatedStorage.Shared
local K = require(Shared.LootLogic)
local D = require(Shared.DoDungLogic)
local M = require(Shared.MobConfig)

return function(t)
	local check, until_, ask, Fight, Run, Mobs, Loot, p = t.check, t.until_, t.ask, t.Fight, t.Run, t.Mobs, t.Loot, t.p
	local BoCuc, CanhGac, KhamPha = require(script.Parent.BoCuc), require(script.Parent.CanhGac), require(script.Parent.KhamPha)
	local rf = Instance.new("RemoteFunction")
	rf.Name, rf.Parent = "ThuDo9", ReplicatedStorage
	local function tay(...) return rf:InvokeClient(p, ...) end
	local errors = {}
	LogService.MessageOut:Connect(function(msg, kind)
		if kind == Enum.MessageType.MessageError then table.insert(errors, msg) end
	end)
	local function me() return (Fight.debug())[p] end
	local function st() return (Loot.debug())[p] end
	check("vào ngày 1", until_(function() return Run.stage == "day" end, 70), Run.stage)
	task.wait(2)
	local moc, world = workspace.BanDo.Moc, workspace.DiaDiem.KhamPha
	local c = moc.TamBanDo.Position
	local function heard(key)
		local ok, all = false, ""
		until_(function()
			for _, k in (tay("tins")) do all ..= k .. " "; ok = ok or k == key end
			return ok
		end, 1.6)
		return ok, all
	end
	-- đứng cách mốc back stud về phía trước mặt nó, quay mặt vào nó
	local function stand(mark: BasePart, back: number)
		local at = mark.Position + mark.CFrame.LookVector * math.max(back, 1) -- 0 thì lookAt ra NaN, nhân vật mất xác
		local solid = RaycastParams.new()
		solid.FilterType, solid.FilterDescendantsInstances = Enum.RaycastFilterType.Include, { workspace.BanDo }
		if workspace:Raycast(mark.Position + Vector3.yAxis * 5, (at - mark.Position) * (1 + 2 / math.max(back, 1)), solid) then
			at = mark.Position * 2 - at -- phía trước là vách hầm (quặng dựa vách): đứng phía bên kia
		end
		pcall(p.RequestStreamAroundAsync, p, at, 6)
		local root = p.Character.HumanoidRootPart
		root.Anchored = true -- giữ lại tới khi máy khách nạp xong nền dưới chân, không thì rơi xuyên sàn hầm
		p.Character:PivotTo(CFrame.lookAt(Vector3.new(at.X, mark.Position.Y + 3.3, at.Z), Vector3.new(mark.Position.X, mark.Position.Y + 3.3, mark.Position.Z)))
		pcall(p.RequestStreamAroundAsync, p, at, 6)
		local secs = tay("floor", Vector3.new(at.X + 1.7, mark.Position.Y + 3, at.Z))
		if not secs or secs > 2 then print(("[AUTOTEST] NẠP CHẬM %s: %s giây"):format(mark.Name, tostring(secs))) end
		task.wait(0.6)
		root.Anchored = false
		task.wait(0.5)
		if (root.Position - at).Magnitude > 9 then print(("[AUTOTEST] ĐỨNG LỆCH %s: %.0f %.0f %.0f, cần %.0f %.0f %.0f"):format(mark.Name, root.Position.X, root.Position.Y, root.Position.Z, at.X, at.Y, at.Z)) end
		Fight.refill(p)
	end
	local function list(kind)
		local out = {}
		for i = 1, 120 do local m = moc:FindFirstChild(kind .. i); if m then table.insert(out, m) end end
		return out
	end
	local near0 = CanhGac.NEAR

	-- ===== đồ đặt đủ theo mốc, đứng đúng mặt sàn =====
	local bad, total = {}, 0
	for _, kind in { "Thung", "Quang", "An", "TuongGia", "CuaThap", "CuaKho", "GiaVuKhi", "LaiBuon", "BanDoKho" } do
		local marks = list(kind)
		if #marks == 0 then table.insert(bad, "không có mốc " .. kind) end
		for _, m in marks do
			total += 1
			local model = world:FindFirstChild(m.Name)
			local hinh = model and model:FindFirstChild("Hinh")
			if not model then table.insert(bad, "thiếu " .. m.Name) continue end
			local y = (hinh and hinh:GetPivot() or model:GetPivot()).Position.Y
			if not hinh or not hinh:IsA("Model") then table.insert(bad, m.Name .. " khối xám") end
			if math.abs(y - m.Position.Y) > 0.5 then table.insert(bad, ("%s lệch sàn %.1f"):format(m.Name, y - m.Position.Y)) end
			local chan = model:FindFirstChild("Chan")
			if chan and (chan.Size ~= m.Size or math.abs(chan.Position.Y - m.Size.Y / 2 - m.Position.Y) > 0.5 or chan.CFrame.LookVector:Dot(m.CFrame.LookVector) < 0.99) then table.insert(bad, m.Name .. " tấm chắn lệch") end
		end
	end
	for kind, name in { Ruong = "Ruong", TruChuong = "TruChuong", NhaNguyen = "NhaNguyen" } do
		for _, m in list(kind) do
			total += 1
			if not workspace.DoTranDau:FindFirstChild(m.Name) then table.insert(bad, "thiếu " .. name .. m.Name) end
		end
	end
	for kind, name in { Nguc = "HamMo", LoRen = "LoRen" } do
		for i in list(kind) do
			total += 1
			if not workspace.DiaDiem:FindFirstChild(name .. i) then table.insert(bad, "thiếu " .. name .. i) end
		end
	end
	check("mốc nào cũng có đồ, hình thật, đứng đúng sàn", #bad == 0 and total > 150, total .. " món. " .. table.concat(bad, "; ", 1, math.min(#bad, 8)))
	check("kho báu chưa đọc bản đồ, kho bùa chưa mở cửa thì chưa hiện", world:FindFirstChild("KhoBau1") == nil and world:FindFirstChild("KhoBua1") == nil)

	-- ===== quái canh sinh, cất, nhớ =====
	local groups, dead = CanhGac.debug()
	local g
	for _, x in groups do
		if x.what == "trai" and x.mark:GetAttribute("DiaDiem") == "Trai" then g = x break end
	end
	check("có nhóm quái cho trại ngoài map", g ~= nil and #groups >= 40, #groups)
	local function out() local n = 0; for _, one in g.men do if one.m then n += 1 end end return n end
	CanhGac.NEAR = 0
	Mobs.clear()
	-- tới gần thì đủ con, chân đứng đúng đất, không kẹt
	CanhGac.NEAR = near0
	stand(g.mark, 60)
	check("lại gần thì trại đủ quân", until_(function() return out() == #g.men end, 6), out() .. "/" .. #g.men)
	local stuck = ""
	for _, one in g.men do
		if one.m and not Mobs.env.clear(one.m.x, one.m.y, one.m.z, one.m.radius * 0.7) then stuck ..= one.kind .. " " end
	end
	check("không con nào kẹt trong tường", stuck == "", stuck)
	Fight.refill(p)
	local total2 = 0
	for _ in Mobs.list() do total2 += 1 end
	check("số quái trong trần", total2 <= M.MAX_TOTAL, total2)
	local first = g.men[1].m
	for _ = 1, 40 do
		if first.state == "dead" or not Mobs.has(first) then break end
		Mobs.hit(p, first.x, first.y, first.z - 2, 0, 1, 12, -1, 1e6, 0, Fight.clock(), 1)
		task.wait(0.05)
	end
	check("hạ 1 con: nhớ con đó đã chết", until_(function() local n = 0; for _, one in g.men do if one.dead then n += 1 end end return n >= 1 end, 2))
	for _, one in g.men do if one.m then one.m.state = "home" end end
	local home = moc["XuatPhat" .. BoCuc.plan.xuatPhat.i]
	if (home.Position - g.mark.Position).Magnitude < CanhGac.FAR + 60 then home = Run.site end
	stand(home, 0)
	check("đi xa thì cất quái", until_(function() for _, one in g.men do if one.m then one.m.state = "home" end end return out() == 0 end, 25), out())
	stand(g.mark, 60)
	local alive = 0
	for _, one in g.men do if not one.dead then alive += 1 end end
	check("quay lại: con chết không sống lại", until_(function() return out() == alive end, 6) and alive < #g.men, ("%d/%d"):format(out(), #g.men))
	local souls0 = st().s.souls
	for _ = 1, 60 do
		Fight.refill(p)
		local left = false
		for _, one in g.men do
			local m = one.m
			if m and not one.dead then left = true; Mobs.hit(p, m.x, m.y, m.z - 2, 0, 1, 12, -1, 1e6, 0, Fight.clock(), 9) end
		end
		if not left then break end
		task.wait(0.1)
	end
	check("dọn sạch trại: ô ghi là xong, mốc báo Xong cho bản đồ, có Đốm Sáng", until_(function() return BoCuc.state(g.o) == "xong" end, 3) and g.mark:GetAttribute("Xong") == true and st().s.souls > souls0, tostring(BoCuc.state(g.o)))
	CanhGac.NEAR = 0
	Mobs.clear()
	table.clear(st().pending)
	tay("close")

	-- ===== thùng, quặng: vung thật =====
	local function swing(name, times)
		for _ = 1, times do
			Fight.refill(p)
			ask("tap", "Danh")
			if until_(function() return not world:FindFirstChild(name) end, 0.9) then return true end
		end
		return false
	end
	local crate
	for _, m in list("Thung") do if m:GetAttribute("DiaDiem") == "Trai" or m:GetAttribute("DiaDiem") == "TraiChinh" or m:GetAttribute("DiaDiem") == "ThiTran" then crate = m break end end
	crate = crate or list("Thung")[1]
	stand(crate, 4)
	tay("tins")
	souls0 = st().s.souls
	check("vung 1 nhát vỡ thùng, có Đốm Sáng", swing(crate.Name, 2) and until_(function() return st().s.souls > souls0 end, 1), st().s.souls - souls0)
	local _, fx = tay("tins")
	check("client nhận hiệu ứng vỡ", table.find(fx, "vo:thung") ~= nil, table.concat(fx, " "))
	local ore = list("Quang")[1]
	stand(ore, 5)
	local before = os.clock()
	check("quặng trong hầm: vài nhát thì vỡ", swing(ore.Name, 6), ("%.1f giây"):format(os.clock() - before))
	-- đứng xa vung thì không vỡ
	local crate2 = list("Thung")[2]
	if crate2 == crate then crate2 = list("Thung")[3] end
	stand(crate2, 22)
	ask("tap", "Danh")
	task.wait(0.8)
	local tq = KhamPha.debug()[ore.Name]
	if tq then local q = me().root.Position; print(("[AUTOTEST] quặng: còn %d, ở %.1f %.1f %.1f, người %.1f %.1f %.1f, mốc %.1f %.1f %.1f"):format(tq.hits, tq.x, tq.y, tq.z, q.X, q.Y, q.Z, ore.Position.X, ore.Position.Y, ore.Position.Z)) end
	check("đứng xa vung thì thùng còn nguyên", world:FindFirstChild(crate2.Name) ~= nil)

	-- ===== tháp ấn =====
	local gate = list("CuaThap")[1]
	local o = gate:GetAttribute("O")
	stand(gate, 7)
	check("client thấy cửa tháp và lời nhắc", until_(function() local s = tay("see", gate.Name); return s and s.text and s.text ~= "..." end, 5), (function() local s = tay("see", gate.Name); return s and ("%s | %s | %d khối"):format(tostring(s.text), tostring(s.sub), s.parts) end)())
	tay("tins")
	tay("press", gate.Name)
	local ok, all = heard("D9_AN_CON")
	check("bấm cửa tháp: báo còn mấy ấn", ok and world:FindFirstChild(gate.Name) ~= nil, all)
	local seals, slow = 0, ""
	for _, m in BoCuc.marks(o) do
		if m.Name:match("^An%d") then
			stand(m, 4.5)
			if swing(m.Name, 3) then seals += 1 else slow ..= m.Name .. " " end
			if seals < 3 and not world:FindFirstChild(gate.Name) then slow ..= "cửa mở sớm " end
		end
	end
	check("phá đủ 3 ấn thì cửa tháp mở, ô ghi là xong", seals == 3 and slow == "" and world:FindFirstChild(gate.Name) == nil and BoCuc.state(o) == "xong", ("%d ấn %s"):format(seals, slow))

	-- ===== tường giả =====
	local fake = list("TuongGia")[1]
	stand(fake, 6)
	local s0 = tay("see", fake.Name)
	check("tường giả không có lời nhắc lộ bí mật", s0 ~= nil and s0.text == nil, s0 and s0.text)
	tay("tins")
	check("chém tường giả thì vỡ", swing(fake.Name, 3) and (heard("D9_TUONG")))

	-- ===== giá vũ khí, bản đồ kho báu, bọ, kho báu =====
	local function answer(n)
		local pend = st().pending[1]
		if pend then tay("fire", "chon", pend.id, n or 1) end
		return pend
	end
	local rack = list("GiaVuKhi")[3]
	stand(rack, 5)
	tay("press", rack.Name)
	check("giá vũ khí: chọn 1 trong 2", until_(function() return #st().pending == 1 end, 2) and #st().pending[1].options == 2, #st().pending)
	check("client mở bảng chọn", until_(function() return tay("showing") == "thuong" end, 3), tay("showing"))
	local n0 = #st().s.weapons
	answer(2)
	check("chọn xong nhận đúng 1 món", until_(function() return #st().pending == 0 and #st().s.weapons == n0 + 1 end, 3), #st().s.weapons - n0)
	tay("tins")
	tay("press", rack.Name)
	task.wait(0.5)
	check("giá vũ khí: mỗi người chỉ lấy 1 lần", #st().pending == 0)
	local map = list("BanDoKho")[1]
	stand(map, 5)
	tay("tins")
	tay("press", map.Name)
	ok, all = heard("D9_BANDO_DOC")
	local bau
	for _, m in list("KhoBau") do if m:GetAttribute("O") == map:GetAttribute("O") then bau = m end end
	check("đọc bản đồ: báo cả đội, hiện kho báu của pháo đài đó", ok and bau ~= nil and bau:GetAttribute("Lo") == true and world:FindFirstChild(bau.Name) ~= nil, all)
	stand(bau, 3)
	tay("tins")
	tay("press", bau.Name)
	check("đào kho báu: 1 lần chọn 3 món", until_(function() return #st().pending == 1 end, 2) and #st().pending[1].options == 3 and bau:GetAttribute("Xong") == true, #st().pending)
	answer(2)
	until_(function() return #st().pending == 0 end, 2)
	tay("press", bau.Name)
	task.wait(0.5)
	check("đào lần nữa thì không có gì", #st().pending == 0)

	-- ===== hầm lâu đài: cửa kho bùa =====
	local kho = list("CuaKho")[1]
	stand(kho, 7)
	tay("tins")
	tay("press", kho.Name)
	ok, all = heard("D9_KHO_KHOA")
	check("cửa kho bùa: khóa khi boss hầm còn sống", ok and world:FindFirstChild(kho.Name) ~= nil, all)
	local ham
	for _, x in groups do if x.what == "ham" then ham = x end end
	CanhGac.NEAR = near0
	stand(ham.mark, 30)
	check("boss hầm hiện ra, đứng trong hầm", until_(function() return ham.men[1].m ~= nil end, 6) and math.abs(ham.men[1].m.y - ham.mark.Position.Y) < 1.5, ham.men[1].m and ham.men[1].m.y)
	local strong, hamM = true, ham.men[1].m -- chỉ boss hầm lâu đài được mạnh thêm, phế tích và hầm mỏ thì không
	for _, x in groups do
		if x.what == "nho" and (x.manh or 1) ~= 1 then strong = false end
	end
	check("boss hầm lâu đài mạnh thêm, boss nhỏ chỗ khác như thường", strong and hamM ~= nil and hamM.manh == require(Shared.BossMapLogic).HAM_MANH, hamM and hamM.manh)
	for _ = 1, 80 do
		local m = ham.men[1].m
		if not m then break end
		Fight.refill(p)
		Mobs.hit(p, m.x, m.y, m.z - 2, 0, 1, 16, -1, 1e6, 0, Fight.clock(), 9)
		task.wait(0.1)
	end
	CanhGac.NEAR = 0
	Mobs.clear()
	check("hạ boss hầm: có thưởng, cửa kho bùa mở", until_(function() return world:FindFirstChild(kho.Name) == nil end, 3) and #st().pending >= 1, #st().pending)
	table.clear(st().pending)
	tay("close")
	local bua = list("KhoBua")[1]
	stand(bua, 5)
	tay("press", bua.Name)
	check("kho bùa: chọn 1 trong 3 lá", until_(function() return #st().pending == 1 end, 2) and #st().pending[1].options == 3 and st().pending[1].options[1].kind == "bua", #st().pending)
	table.clear(st().pending)
	tay("close")

	-- ===== lái buôn =====
	local shop = list("LaiBuon")[1]
	stand(shop, 6)
	st().s.souls = 0
	tay("press", shop.Name)
	check("lái buôn mở bảng", until_(function() return tay("showing") == "cho" end, 3), tay("showing"))
	local goods = st().cho and st().cho.list
	check("có 6 món hàng", goods ~= nil and #goods == 6, goods and #goods)
	tay("tins")
	tay("fire", "cho", 1, K.goods(goods[1]))
	task.wait(0.4)
	check("không có Đốm Sáng: không mua được", st().s.stones == 0 or goods[1].what ~= "da")
	Loot.give(p, 9000)
	st().s.stones = 0
	local s9 = st().s.souls
	tay("fires", 5, "cho", 1, K.goods(goods[1]))
	task.wait(0.6)
	local gia, left = goods[1].gia, goods[1].left
	check("bấm mua 5 lần liền: chỉ bán đúng số còn lại, trừ đúng giá", s9 - st().s.souls == gia * st().s.stones and st().s.stones >= 1 and left >= 0, ("%d viên, còn %d"):format(st().s.stones, left))
	local s8 = st().s.souls
	for _, r in { { 99, "x" }, { "1", {} }, { 0 / 0, "do" }, { 2, "sai" }, { -1 }, {} } do tay("fire", "cho", r[1], r[2]) end
	task.wait(0.4)
	check("lệnh mua bậy: không mất gì", st().s.souls == s8)
	stand((home.Position - shop.Position).Magnitude > 60 and home or Run.site, 0)
	local stones = st().s.stones
	tay("fire", "cho", 1, K.goods(goods[1]))
	task.wait(0.5)
	check("đứng xa lái buôn: không mua được", st().s.stones == stones and st().s.souls == s8, ("đá %d -> %d, đốm %d -> %d"):format(stones, st().s.stones, s8, st().s.souls))
	tay("close")

	-- ===== đồ dùng =====
	local site = Run.site.Position
	pcall(p.RequestStreamAroundAsync, p, site, 6)
	p.Character:PivotTo(CFrame.new(site + Vector3.new(0, 3.3, 20)))
	task.wait(1.2)
	Fight.refill(p)
	table.clear(st().s.dung)
	for _, r in { { "bom", 2 }, { "dao", 4 }, { "mo", 1 }, { "theluc", 1 } } do Loot.use(p, r[1], r[2]) end
	Loot.sync(p)
	check("thanh đồ dùng hiện đủ 4 món", until_(function() return (tay("bar")) == "2 4 1 1" end, 3), (tay("bar")))
	local m = Mobs.spawn("LinhDaoNgu", site.X, site.Y, site.Z, { bac = 1, quiet = true })
	m.hp, m.maxHp = 5000, 5000
	tay("look", site)
	task.wait(0.6)
	tay("tins")
	local h0 = m.hp
	tay("use", 1)
	check("ném bom: trúng quái, mất 1 quả", until_(function() return m.hp < h0 end, 2.5) and D.count(st().s, "bom") == 1, ("%d máu, còn %d quả, quái cách %.0f"):format(h0 - m.hp, D.count(st().s, "bom"), (Vector3.new(m.x, m.y, m.z) - me().root.Position).Magnitude))
	local tin
	tin, fx = tay("tins")
	check("client thấy bom bay rồi nổ", table.find(fx, "nem") ~= nil and table.find(fx, "no") ~= nil, table.concat(fx, " ") .. " | " .. table.concat(tin, " "))
	task.wait(0.8)
	h0 = m.hp
	Fight.refill(p)
	tay("use", 2)
	check("ném dao: trúng quái, mất 1 con", until_(function() return m.hp < h0 end, 2) and D.count(st().s, "dao") == 3, ("%d máu"):format(h0 - m.hp))
	task.wait(0.8)
	Fight.refill(p)
	me().f.stamina = 5
	tay("use", 4)
	check("thuốc thể lực: đầy lại, có đồng hồ", until_(function() return D.count(st().s, "theluc") == 0 end, 2) and me().f.stamina > 60 and until_(function() local _, b = tay("bar"); return b:find("theluc") ~= nil end, 2), select(2, tay("bar")))
	task.wait(0.8)
	tay("use", 3)
	check("mỡ bôi vũ khí: có hạn, ghi lên người chơi", until_(function() return me().dung and me().dung.mo and me().dung.mo > Fight.clock() + 20 end, 2) and (p:GetAttribute("Dung_mo") or 0) > 0)
	-- hack: gửi dồn, gửi bậy, dùng món không có
	local n1 = D.count(st().s, "dao")
	task.wait(0.8)
	tay("fires", 12, "dung", 2, "dao", 0)
	task.wait(1)
	check("gửi 12 lệnh dùng trong 1 khung hình: chỉ ăn 1", n1 - D.count(st().s, "dao") == 1, n1 - D.count(st().s, "dao"))
	local sum = 0
	for _, x in st().s.dung do sum += x.n end
	for _, r in { { 1, "hoisinh", 0 }, { 9, "bom", 0 }, { "1", "bom", 0 }, { 0 / 0, "bom", 0 }, { 1, {}, {} }, { nil, nil, nil } } do
		tay("fire", "dung", r[1], r[2], r[3])
		task.wait(0.1)
	end
	task.wait(0.8)
	local sum2 = 0
	for _, x in st().s.dung do sum2 += x.n end
	check("lệnh dùng bậy: túi không đổi", sum == sum2, sum - sum2)
	me().f.dead = true
	tay("fire", "dung", 1, "bom", 0)
	task.wait(0.6)
	me().f.dead = false
	Fight.refill(p)
	check("đang gục thì không dùng được", D.count(st().s, "bom") == 1)
	tay("fire", "bo dung", 1, "bom")
	check("bỏ món khỏi túi", until_(function() return D.count(st().s, "bom") == 0 end, 2))
	tay("look", nil)
	Mobs.clear()
	-- bùa tự hồi sinh: chơi một mình gục thì đứng dậy tại chỗ
	Loot.use(p, "hoisinh", 1)
	Loot.sync(p)
	tay("tins")
	Fight.refill(p)
	Fight.knock(p)
	check("bùa tự hồi sinh: gục rồi đứng dậy, mất bùa", until_(function() return D.count(st().s, "hoisinh") == 0 and not me().f.dead and me().f.hp > 0 end, 8), ("còn %d, máu %.0f"):format(D.count(st().s, "hoisinh"), me().f.hp))

	-- ===== rơi đồ từ quái =====
	table.clear(st().s.dung)
	local got, bags = 0, 0
	local at = me().root.Position
	for i = 1, 120 do
		Loot.mobDead({ id = 70000 + i, kind = "LinhDaoNgu", elite = false, bac = 1, x = at.X, y = at.Y - 3, z = at.Z, by = p, khoa = "thu/" .. i })
	end
	task.wait(0.5)
	for _, x in st().s.dung do got += x.n end
	for _, d in workspace.DoTranDau:GetChildren() do if d:GetAttribute("Chu") == p.UserId then bags += 1 end end
	check("hạ nhiều quái thường: có rơi đồ dùng và vũ khí riêng", got > 0 and bags > 0, ("%d đồ dùng, %d vũ khí dưới đất"):format(got, bags))

	-- ===== điện thoại =====
	table.clear(st().s.dung)
	for _, r in { { "bom", 2 }, { "dao", 4 }, { "mo", 1 } } do Loot.use(p, r[1], r[2]) end
	Loot.sync(p)
	task.wait(0.5)
	local two = { tua = "D9_CHON_MO", list = { { kind = "vukhi", item = { id = "GuomDai", tier = 4, fx = "giap", val = 0.09 } }, { kind = "dom", n = 1500 } } }
	for _, size in { { 568, 262 }, { 667, 317 }, { 780, 332 }, { 844, 332 }, { 1024, 710 } } do
		for _, code in { "vi", "en" } do
			for _, name in { "tui", "cho", "thuong" } do
				local wrong, seen = tay("phone", name, size[1], size[2], code)
				check(("bảng %s ở màn %dx%d %s"):format(name, size[1], size[2], code), wrong == "" and seen > 6, wrong ~= "" and wrong or seen)
			end
			local wrong, seen = tay("phone", "thuong", size[1], size[2], code, two)
			check(("bảng chọn 1 trong 2 ở màn %dx%d %s"):format(size[1], size[2], code), wrong == "" and seen > 4, wrong ~= "" and wrong or seen)
			wrong, seen = tay("buttons", size[1], size[2], code)
			check(("nút đồ dùng ở màn %dx%d %s"):format(size[1], size[2], code), wrong == "", wrong ~= "" and wrong or seen)
		end
	end
	for _, code in { "vi", "en" } do
		local wrong = tay("toasts", 568, 262, code)
		check("dòng báo mới vừa 1 dòng ở màn nhỏ nhất " .. code, wrong == "", wrong)
	end

	-- ===== sang ngày 2: đã vỡ, đã lấy thì thôi =====
	local DiaDiem = require(script.Parent.DiaDiem)
	Loot.start(require(Shared.RunConfig).daySeed(Run.seed, 2), moc, 2)
	DiaDiem.start(require(Shared.RunConfig).daySeed(Run.seed, 2), 2, 1)
	local back = ""
	for _, name in { crate.Name, ore.Name, gate.Name, fake.Name, kho.Name } do if world:FindFirstChild(name) then back ..= name .. " " end end
	check("ngày 2: thùng, quặng, cửa, tường đã phá không mọc lại", back == "", back)
	check("ngày 2: ai lấy giá vũ khí rồi vẫn được nhớ", table.find(KhamPha.taken(p), rack.Name) ~= nil and world:FindFirstChild(rack.Name) ~= nil)
	groups = CanhGac.debug()
	local g2, g3
	for _, x in groups do
		if x.id == g.id then g2 = x end
		if x.what == "trai" and x.id ~= g.id and x.mark:GetAttribute("DiaDiem") == "Trai" then g3 = x end
	end
	local alive2 = 0
	for _, one in g2.men do if not one.dead then alive2 += 1 end end
	check("ngày 2: trại đã dọn vẫn trống, trại khác mạnh thêm 1 bậc", alive2 == 0 and g3.bac == math.min(3, (g3.mark:GetAttribute("Bac") or 1) + 1), ("%d con, bậc %d"):format(alive2, g3.bac))
	check("ngày 2 có nhiều boss ngoài map hơn", (function() local n = 0; for _, x in groups do if x.what == "ngoai" then n += 1 end end return n end)() >= 5)
	check("không có lỗi đỏ nào", #errors == 0, table.concat(errors, " || ", 1, math.min(3, #errors)))
end
