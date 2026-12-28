-- Autotest hầm mộ, lò rèn, chìa khóa, đá mài. Chạy: tools\autotest.ps1 -Phan chayMo -TimeoutSec 240 (thêm -Chup để chụp hình).
-- Map 1 chỉ có 1 lò rèn, không có hầm nào: phần hầm mộ vẫn còn trong code nên bài này tự gắn 3 mốc Nguc ở mấy sân boss không dùng để giữ cho nó khỏi hỏng.
-- Mobs.spawn chưa có, hoặc Run chưa gọi DiaDiem, thì bài này tự thế tạm và ghi rõ chữ GIẢ trong kết quả.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local K = require(Shared.LootLogic)
local D = require(Shared.DiaDiemLogic)
local R = require(Shared.RunConfig)
local DiaDiem = require(script.Parent.DiaDiem)

return function(t)
	local check, until_, ask, Fight, Run, Mobs, Loot, p = t.check, t.until_, t.ask, t.Fight, t.Run, t.Mobs, t.Loot, t.p
	local rf = Instance.new("RemoteFunction")
	rf.Name, rf.Parent = "ThuMo", ReplicatedStorage
	local function mo(...) return rf:InvokeClient(p, ...) end
	local function me() return (Fight.debug())[p] end
	local function st() return (Loot.debug())[p] end
	local function world() return workspace.DoTranDau end
	local function find(name) return workspace.DiaDiem:FindFirstChild(name) or world():FindFirstChild(name) end
	check("vào ngày 1", until_(function() return Run.stage == "day" end, 70), Run.stage)
	task.wait(1.5)
	check("Map 1: không có hầm nào, có 1 lò rèn", next((DiaDiem.debug())) == nil and #select(2, DiaDiem.debug()) == 1)
	local used = 0
	for i = 1, 6 do
		local s = workspace.BanDo.Moc["SanBoss" .. i]
		if s ~= Run.site and used < 3 then
			used += 1
			local m = s:Clone()
			m.Name = "Nguc" .. used
			m:SetAttribute("O", "N" .. used)
			m.Parent = workspace.BanDo.Moc
		end
	end
	DiaDiem.start(R.daySeed(Run.seed, Run.day), Run.day, 1)
	local giau -- rương giấu chìa giờ hiếm: tự giấu vào một cái
	for i = 24, 64 do giau = giau or workspace.DoTranDau:FindFirstChild("Ruong" .. i) and "Ruong" .. i end
	Loot.hideKeys(giau, true)

	-- ===== phần của bên kia chưa có thì thế tạm =====
	local fakeRun = next((DiaDiem.debug())) == nil
	local hint = true
	local function newDay()
		if fakeRun then
			DiaDiem.start(R.daySeed(Run.seed, Run.day), Run.day, 1)
		end
	end
	if fakeRun then
		print("[AUTOTEST] GIẢ: Run chưa gọi DiaDiem, bài test tự gọi")
		newDay()
		task.spawn(function()
			while hint do
				DiaDiem.step(Fight.clock(), 0.1)
				task.wait(0.1)
			end
		end)
	end
	local spawned, refuse, realSpawn = {}, false, Mobs.spawn
	print("[AUTOTEST] " .. (realSpawn and "Mobs.spawn THẬT" or "GIẢ: chưa có Mobs.spawn"))
	Mobs.spawn = function(kind, x, y, z, opt)
		if refuse then return nil end
		local m = realSpawn and realSpawn(kind, x, y, z, opt) or not realSpawn and { kind = kind, x = x, y = y, z = z } or nil
		if m then table.insert(spawned, { m = m, kind = kind, x = x, y = y, z = z, opt = opt }) end
		return m
	end
	local function kill(s)
		if realSpawn then
			for _ = 1, 30 do
				if s.m.state == "dead" then break end
				Mobs.hit(p, s.m.x, s.m.y, s.m.z - 2, 0, 1, 12, -1, 1e6, 0, Fight.clock(), 9)
				task.wait(0.1)
			end
		else
			local info = { id = 9000 + #spawned, kind = s.kind, elite = false, bac = s.opt.bac, x = s.x, y = s.y, z = s.z, by = p, rieng = true }
			Loot.mobDead(info)
			s.opt.onDead(s.m, info)
		end
	end
	local function said(key) -- có dòng báo này trong những dòng vừa tới không
		local ok, all = false, ""
		until_(function()
			for _, r in (mo("tins")) do
				all ..= r[1] .. " "
				ok = ok or r[1] == key
			end
			return ok
		end, 1.5)
		return ok, all
	end
	local function stand(name, back)
		local neo = find(name).Neo
		local hinh = find(name).Hinh:GetPivot()
		local at = neo.Position + hinh.LookVector * (back or 4)
		pcall(p.RequestStreamAroundAsync, p, at, 6)
		p.Character:PivotTo(CFrame.lookAt(Vector3.new(at.X, neo.Position.Y + 0.4, at.Z), neo.Position + Vector3.new(0, 0.4, 0)))
		task.wait(0.7)
	end
	require(script.Parent.CanhGac).NEAR = 0 -- quái canh trên map đừng ra
	Mobs.clear() -- khỏi bị đánh lúc thử
	Fight.refill(p)

	-- ===== bày ra map =====
	local doors, forges = DiaDiem.debug()
	local ham, nDoor = {}, 0
	for i in doors do nDoor += 1; table.insert(ham, i) end
	table.sort(ham)
	local moc = workspace.BanDo.Moc
	local function many(kind) local n = 0; for i = 1, 20 do if moc:FindFirstChild(kind .. i) then n += 1 end end return n end
	check("mốc nào cũng có hầm, lò", nDoor == many("Nguc") and #forges == many("LoRen") and nDoor == 3 and #forges == 1, nDoor .. " " .. #forges)
	local mid = moc["XuatPhat" .. require(script.Parent.BoCuc).plan.xuatPhat.i].Position -- chỗ trống để đứng tạm
	local function yard(i) local m = moc["Nguc" .. i]; local look = m.CFrame.LookVector; return D.yard(m.Position.X, m.Position.Z, math.deg(math.atan2(-look.X, -look.Z))) end
	local floaty = ""
	for _, m in workspace.DiaDiem:GetChildren() do
		local kind = m:GetAttribute("Loai")
		if kind == "ham" or kind == "lo" then
			local y, mark = m.Hinh:GetPivot().Position.Y, moc[(kind == "ham" and "Nguc" or "LoRen") .. m.Name:match("%d+$")]
			if math.abs(y - mark.Position.Y) > 0.6 or kind == "ham" and not m.Hinh:FindFirstChild("Goc") then floaty ..= m.Name .. " " .. y end
		end
	end
	check("hình thật (không phải khối xám), chân chạm đất", floaty == "", floaty)
	local keyChest
	for _, m in world():GetChildren() do
		if m:GetAttribute("Chia") and m.Name:match("^Ruong%d") then keyChest = m.Name end
	end
	check("có rương giấu chìa", keyChest ~= nil, keyChest)
	stand(keyChest)
	check("client thấy chìa xoay trên rương", until_(function() return (mo("chest", keyChest)) end, 4))
	t.shot("1-xuat-phat")

	-- ===== chìa, đá từ đội trưởng =====
	mo("tins")
	local at = me().root.Position
	local function elite(id, extra)
		local info = { id = id, kind = "LinhDaoNgu", elite = true, bac = 2, x = at.X, y = at.Y - 3, z = at.Z, by = p }
		for k, v in extra or {} do info[k] = v end
		Loot.mobDead(info)
	end
	elite(1, { rieng = true })
	check("quái gọi riêng: không cho chìa, đá, thưởng hai lần", Loot.keys() == 0 and st().s.stones == 0 and #st().pending == 0)
	elite(2)
	check("đội trưởng đầu tiên: 1 chìa + 1 đá + 1 lần chọn", Loot.keys() == 1 and st().s.stones == 1 and #st().pending == 1, ("%d %d %d"):format(Loot.keys(), st().s.stones, #st().pending))
	check("có báo nhận đá", (said("TB_DA")))
	elite(3)
	check("đội trưởng thứ hai: không có chìa nữa", Loot.keys() == 1)
	table.clear(st().pending)
	-- rương có chìa
	stand(keyChest)
	mo("press", keyChest)
	check("mở rương có chìa: đội có 2 chìa", until_(function() return Loot.keys() == 2 end, 3), Loot.keys())
	check("lấy rồi thì rương thôi đánh dấu", world()[keyChest]:GetAttribute("Chia") == nil and until_(function() return not mo("chest", keyChest) end, 3))
	-- rời rồi vào lại: không mở lại được, đá và chìa giữ nguyên
	local stones, guns = st().s.stones, #st().s.weapons
	Loot.leave(p)
	Loot.join(p)
	mo("press", keyChest)
	mo("fire", "san sang")
	task.wait(0.6)
	check("rời ra vào lại: đá, chìa, rương y nguyên", st().s.stones == stones and Loot.keys() == 2 and #st().s.weapons == guns, ("%d đá, %d chìa"):format(st().s.stones, Loot.keys()))
	-- quá trần
	mo("tins")
	local souls = st().s.souls
	Loot.stone(p, 99)
	check("tối đa 5 đá, thừa thì đổi Đốm Sáng và báo", st().s.stones == K.MAX_STONES and st().s.souls > souls and (said("TB_DA_DU")), st().s.stones)

	-- ===== hầm mộ =====
	local name = "HamMo" .. ham[1]
	local x, z = yard(ham[1])
	local far = Vector3.new(x, mid.Y + 4, z) + (Vector3.new(x, 0, z) - moc["Nguc" .. ham[1]].Position * Vector3.new(1, 0, 1)).Unit * 45
	Loot.useKey()
	Loot.useKey()
	stand(name, 3)
	check("chữ lời nhắc khi thiếu chìa", until_(function() return mo("prompt", name) == "Needs 1 key" or mo("prompt", name) == "Cần 1 chìa khóa" end, 2), mo("prompt", name))
	local eye, door = Vector3.new(x, mid.Y + 7, z), find(name).Neo.Position + Vector3.new(0, 5, 0)
	mo("look", eye + (eye - door).Unit * 6, door)
	t.shot("2-ham-dong")
	mo("tins")
	mo("press", name)
	local ok, all = said("DD_THIEU_CHIA")
	check("không có chìa: báo rõ, cửa vẫn đóng", ok and doors[ham[1]].state == "dong" and #spawned == 0, all)
	Loot.backKey()
	Loot.backKey()
	refuse = true
	mo("press", name)
	ok, all = said("DD_HAM_KET")
	check("không gọi được quái: báo rõ, không mất chìa", ok and Loot.keys() == 2 and doors[ham[1]].state == "dong", all)
	refuse = false
	-- hack nhảy cóc tới cửa rồi về, đứng xa, đang gục
	p.Character:PivotTo(CFrame.new(far))
	task.wait(1)
	mo("snatch", find(name).Neo.Position + Vector3.new(0, 1, 0), 4, name)
	task.wait(1.2)
	check("hack nhảy cóc tới cửa hầm rồi bấm: cửa vẫn đóng, không mất chìa", Loot.keys() == 2 and doors[ham[1]].state == "dong", Loot.keys())
	p.Character:PivotTo(CFrame.new(x, mid.Y + 4, z) + Vector3.new(60, 0, 0))
	task.wait(0.7)
	local good, why = Loot.reach(p, x, mid.Y, z, 16)
	check("đứng xa: bị từ chối", not good and why == "DD_XA", why)
	stand(name, 3)
	Fight.refill(p)
	me().f.dead = true
	good, why = Loot.reach(p, me().root.Position.X, me().root.Position.Y - 3, me().root.Position.Z, 16)
	mo("tins")
	mo("press", name)
	ok, all = said("DD_CHET")
	check("đang gục: báo rõ, cửa không mở, không mất chìa", ok and why == "DD_CHET" and Loot.keys() == 2 and doors[ham[1]].state == "dong", all)
	me().f.dead = false
	Fight.refill(p)
	-- mở: hai người bấm sát nhau
	mo("tins")
	doors[ham[1]].press(p)
	doors[ham[1]].press(p)
	check("2 lần bấm cùng lúc: tốn đúng 1 chìa, ra đúng 1 kẻ canh", Loot.keys() == 1 and #spawned == 1, ("%d chìa, %d con"):format(Loot.keys(), #spawned))
	ok, all = said("DD_HAM_DANH")
	check("người bấm sau được báo hầm đã mở", ok, all)
	local s = spawned[1]
	check("kẻ canh đúng loại, đứng giữa sân", table.find(D.CANH, s.kind) ~= nil and (s.x - x) ^ 2 + (s.z - z) ^ 2 < 1 and s.opt.bac == 2, s.kind)
	check("client: xích mất, cửa lún, chỗ cửa vẫn chắn", until_(function()
		local chain, y, wall = mo("tomb", name)
		return not chain and y < mid.Y - 1 and wall
	end, 5), select(2, mo("tomb", name)))
	t.shot("3-ham-mo")
	mo("look")
	local _, _, on = mo("prompt", name)
	check("lời nhắc ở cửa tắt khi đang đánh", on == false)
	local was = #st().pending
	souls = st().s.souls
	kill(s)
	check("hạ kẻ canh: 1 lần chọn 1 trong 2, có Đốm Sáng, hầm xong", until_(function() return #st().pending == was + 1 end, 2) and #st().pending[#st().pending].options == 2 and st().s.souls > souls and doors[ham[1]].state == "xong", #st().pending - was)
	s.opt.onDead(s.m, { by = p, x = x, y = 0, z = z })
	check("báo chết 2 lần: không nhân đôi thưởng", #st().pending == was + 1)
	mo("tins")
	doors[ham[1]].press(p)
	check("hầm lấy rồi: báo trống, không mất chìa", (said("DD_HAM_XONG")) and Loot.keys() == 1)
	-- người đang gục thì không có phần, trừ khi chính họ hạ nó
	was = #st().pending
	doors[ham[2]].press(p)
	local s2 = spawned[2]
	if realSpawn and s2 and Mobs.remove and Mobs.has then
		Mobs.remove(s2.m)
		check("kẻ canh biến mất mà chưa bị hạ: cửa mở lại được, trả chìa", until_(function() return doors[ham[2]].state == "dong" and Loot.keys() == 1 end, 3), Loot.keys())
		doors[ham[2]].press(p)
		s2 = spawned[3]
	end
	if s2 then
		me().f.dead = true
		s2.opt.onDead(s2.m, { x = s2.x, y = 0, z = s2.z })
		me().f.dead = false
		Fight.refill(p)
		if realSpawn and Mobs.remove then Mobs.remove(s2.m) end
	end
	check("người đang gục không có phần thưởng của hầm", s2 ~= nil and #st().pending == was and doors[ham[2]].state == "xong")
	table.clear(st().pending)
	ask("bag", nil)

	-- ===== lò rèn =====
	local lo
	for _, m in workspace.DiaDiem:GetChildren() do
		if m:GetAttribute("Loai") == "lo" then lo = m.Name end
	end
	local L = st().s
	local function reset(level, tiers, n2)
		L.level, L.stones = level, n2
		for i = #L.weapons, 1, -1 do L.weapons[i] = nil end
		for i, tier in tiers do L.weapons[i] = { id = K.ORDER[i], tier = tier, fx = "mau", val = K.FX.mau.val[tier] } end
		L.equip = 1
		Loot.changed(p)
		Loot.sync(p)
	end
	reset(15, { 1, 1, 4, 2 }, 5)
	stand(lo, 3)
	local forge = find(lo).Hinh:GetPivot()
	mo("look", forge.Position + forge.LookVector * 24 + forge.RightVector * 9 + Vector3.new(0, 7, 0), forge.Position + Vector3.new(0, 6, 0))
	t.shot("4-lo-ren")
	mo("look")
	mo("press", lo)
	check("lời nhắc ở lò mở bảng rèn", until_(function() return mo("showing") == "ren" end, 3), mo("showing"))
	t.shot("5-bang-ren")
	local text, can = mo("click", "Ren1")
	check("nút rèn ghi giá, bấm được", can == true and text ~= nil and text:find("1") ~= nil, text)
	text, can = mo("click", "Ren3")
	check("món hết bậc: nút mờ, ghi lý do", can == false and text ~= "", text)
	local dmg, m1 = me().mods.dmg, K.mark(L.weapons[1])
	mo("tins")
	mo("fires", 6, "ren", 1, m1)
	ok, all = said("DD_REN_DOI")
	check("bấm rèn 6 lần liền: lên đúng 1 bậc, tốn đúng 1 đá, các lần sau có báo", ok and L.weapons[1].tier == 2 and L.stones == 4, ("bậc %d, %d đá, %s"):format(L.weapons[1].tier, L.stones, all))
	check("đang cầm món vừa rèn: sát thương lên ngay", me().mods.dmg > dmg, ("%.2f -> %.2f"):format(dmg, me().mods.dmg))
	-- đổi, bỏ vũ khí đúng lúc rèn
	local m2 = K.mark(L.weapons[2])
	mo("tins")
	mo("fire", "bo", 1 + 1) -- bỏ ô 2, ô 3 dồn xuống
	mo("fire", "ren", 2, m2)
	ok, all = said("DD_REN_DOI")
	check("bỏ vũ khí đúng lúc rèn: không rèn nhầm, không mất đá", ok and L.stones == 4 and #L.weapons == 3, all)
	mo("fire", "cam", 3)
	mo("fire", "ren", 1, K.mark(L.weapons[1]))
	check("đổi món cầm rồi rèn món khác: đúng món được rèn", until_(function() return L.weapons[1].tier == 3 end, 2) and L.equip == 3 and L.stones == 2, L.stones)
	mo("tins")
	mo("fire", "ren", 1, K.mark(L.weapons[1]))
	ok, all = said("DD_REN_THIEU")
	check("thiếu đá: báo cần mấy viên", ok and L.stones == 2 and L.weapons[1].tier == 3, all)
	reset(1, { 1, 4 }, 5)
	mo("tins")
	mo("fire", "ren", 1, K.mark(L.weapons[1]))
	ok, all = said("DD_REN_CAP")
	check("chưa đủ cấp: báo cần cấp mấy", ok and L.stones == 5, all)
	mo("fire", "ren", 2, K.mark(L.weapons[2]))
	ok, all = said("DD_REN_MAX")
	check("hết bậc: báo", ok and L.stones == 5, all)
	reset(15, { 1 }, 5)
	me().f.dead = true
	mo("tins")
	mo("fire", "ren", 1, K.mark(L.weapons[1]))
	ok, all = said("DD_CHET")
	check("đang gục: không rèn được, có báo", ok and L.stones == 5 and L.weapons[1].tier == 1, all)
	me().f.dead = false
	Fight.refill(p)
	p.Character:PivotTo(CFrame.new(forge.Position + forge.LookVector * 50 + Vector3.new(0, 5, 0)))
	task.wait(1)
	mo("tins")
	mo("fire", "ren", 1, K.mark(L.weapons[1]))
	ok, all = said("DD_XA")
	check("đứng xa lò: không rèn được, có báo", ok and L.stones == 5 and L.weapons[1].tier == 1, all)
	for _, frames in { 1, 4, 12 } do
		mo("tins")
		mo("snatch", find(lo).Neo.Position + Vector3.new(0, 1, 0), frames, nil, "ren", 1, K.mark(L.weapons[1]))
		task.wait(1.2)
		local _, heard = said("DD_VUA_DOI")
		check(("hack nhảy cóc tới lò %d khung hình rồi rèn: không ăn"):format(frames), L.stones == 5 and L.weapons[1].tier == 1, heard)
	end
	for _, bad in { { 0 / 0, "x" }, { "1", m1 }, { {}, {} }, { 99, m1 }, { -1 }, {} } do mo("fire", "ren", bad[1], bad[2]) end
	task.wait(0.5)
	check("lệnh rèn rác: không đổi gì", L.stones == 5 and #L.weapons == 1 and L.weapons[1].tier == 1)

	-- ===== rương riêng, Đốm Sáng =====
	at = mid + Vector3.new(6, 0, 0)
	local chest = Loot.chest(at.X, at.Y, at.Z, 3)
	guns = #L.weapons
	stand(chest.Name)
	mo("press", chest.Name)
	check("rương riêng mở được", until_(function() return #L.weapons == guns + 1 end, 3))
	guns = #L.weapons
	mo("press", chest.Name)
	task.wait(0.5)
	check("rương riêng chỉ mở 1 lần", #L.weapons == guns)
	souls = L.souls
	Loot.souls(p, 100)
	check("cho Đốm Sáng", L.souls >= souls + 100, L.souls - souls)

	-- ===== điện thoại =====
	for _, name2 in { "ren", "tui", "thay" } do
		for _, size in { { 568, 262 }, { 667, 317 }, { 780, 332 }, { 844, 332 }, { 1024, 710 } } do
			for _, code in { "vi", "en" } do
				local bad, seen, num = mo("phone", name2, size[1], size[2], code)
				check(("bảng %s ở màn %dx%d %s"):format(name2, size[1], size[2], code), bad == "" and seen > 8 and (num ~= nil or name2 == "thay"), bad ~= "" and bad or num)
			end
		end
	end
	for _, size in { { 568, 262 }, { 844, 332 } } do
		for _, code in { "vi", "en" } do
			local long = mo("toasts", size[1], size[2], code)
			check(("dòng báo mới vừa 1 dòng ở màn %dx%d %s"):format(size[1], size[2], code), long == "", long)
		end
	end
	-- ===== tiếng =====
	local dumb = ""
	for _, r in mo("sounds") do
		print(("[AUTOTEST] TIENG %s %s tải %s dài %.2f to %.0f vol %.2f"):format(r.name, r.id, tostring(r.ok), r.len, r.loud, r.vol))
		if not r.ok or r.loud <= 0 then dumb ..= r.name .. " " end
	end
	check("tiếng tải được, có kêu", dumb == "", dumb)
	local none = mo("kits")
	check("máy phát có đủ 4 tiếng mới", none == "", none)

	-- ===== sang ngày, hết trận =====
	reset(15, { 1 }, 3)
	Loot.backKey()
	local k = Loot.keys()
	local old = world():GetChildren()
	table.move(workspace.DiaDiem:GetChildren(), 1, #workspace.DiaDiem:GetChildren(), #old + 1, old)
	Run.toNight()
	until_(function() return Run.stage == "night" end, 5)
	if fakeRun then DiaDiem.stop() end
	check("đêm xuống: hầm, lò dọn sạch", next((DiaDiem.debug())) == nil)
	Fight.refill(p)
	local _, b = Fight.debug()
	if b then b.hp = 1 end
	Run.day = 1
	Loot.start(R.daySeed(Run.seed, 2), moc, 2)
	Run.day = 2
	newDay()
	if not fakeRun then DiaDiem.start(R.daySeed(Run.seed, 2), 2, 1) end
	doors = DiaDiem.debug()
	nDoor = 0
	for _ in doors do nDoor += 1 end
	local left = 0
	for _, m in old do if m.Parent and not m:IsA("Folder") then left += 1 end end
	check("ngày 2: đá, chìa còn nguyên, hầm cũ vẫn ghi đã lấy, đồ cũ dọn hết", L.stones == 3 and Loot.keys() == k and nDoor == many("Nguc") and doors[ham[1]].state == "xong" and left == 0, ("%d đá, %d chìa, %d hầm, sót %d"):format(L.stones, Loot.keys(), nDoor, left))
	DiaDiem.start(R.daySeed(Run.seed, 3), 3, 1)
	check("ngày 3 (trại nghỉ): không có hầm, lò", next((DiaDiem.debug())) == nil)
	DiaDiem.stop()
	DiaDiem.stop()
	Loot.clear()
	check("hết trận: đá, chìa về 0", st().s.stones == 0 and Loot.keys() == 0)
	hint = false
	Mobs.spawn = realSpawn
end
