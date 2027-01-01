-- Autotest Mỡ Đổi Chất, chuông lớn, Vật Tế. Chạy: tools\autotest.ps1 -Phan chayBaMon -TimeoutSec 420
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local C = require(Shared.CoQuanLogic)
local D = require(Shared.DoDungLogic)
local Night = require(Shared.NightConfig)
local BL = require(Shared.BossLogic)
local BC = require(Shared.BossConfig)
local CoQuan = require(script.Parent.CoQuan)

return function(t)
	local check, until_, ask, Fight, Run, Mobs, Loot, p = t.check, t.until_, t.ask, t.Fight, t.Run, t.Mobs, t.Loot, t.p
	local rf = Instance.new("RemoteFunction")
	rf.Name, rf.Parent = "ThuBaMon", ReplicatedStorage
	local function may(...) return rf:InvokeClient(p, ...) end
	local function me() return (Fight.debug())[p] end
	local function st() return Loot.debug()[p] end
	local function quan() -- quái của chuông còn trên map
		local n = 0
		for _, m in Mobs.list() do n += m.camp == 950 and 1 or 0 end
		return n
	end
	local function boss() return (select(2, Fight.debug())) end
	local function chup(name)
		task.wait(0.4)
		print("[AUTOTEST] CHUP " .. name)
		local secs = game:GetService("ServerStorage").AutoTestRequest:GetAttribute("Cham") or 1.2
		for i = 1, secs do
			local o = p.Character.HumanoidRootPart.Position
			if secs > 2 then print(("[XEM] %s %d: %.0f %.0f %.0f máu %.0f"):format(name, i, o.X, o.Y, o.Z, me().f.hp)) end
			task.wait(1)
		end
		task.wait(secs % 1)
	end
	Run.forceBoss = "QuyDaBao"
	check("vào ngày 1", until_(function() return Run.stage == "day" end, 70), Run.stage)
	task.wait(1.5)
	local s = Loot.state(p)
	local at = p.Character.HumanoidRootPart.Position + Vector3.new(0, 90, 0)
	local san = Instance.new("Part")
	san.Anchored, san.Size, san.Position, san.Material, san.Parent = true, Vector3.new(220, 2, 220), at - Vector3.new(0, 1, 0), Enum.Material.Slate, workspace.BanDo.Hinh
	local function go(x, z, lx, lz)
		Fight.revive(p, CFrame.lookAt(at + Vector3.new(x, 0, z), at + Vector3.new(lx, 0, lz)))
		task.wait(0.7)
	end

	-- ===== sáu lọ mỡ =====
	local function use(id)
		table.clear(s.dung)
		D.add(s, id, 1)
		Loot.sync(p)
		task.wait(0.3)
		may("dung", 1, id)
		task.wait(0.5)
	end
	go(0, 0, 0, -10)
	local a = { startAt = 0, freeAt = 1, chat = "doc" }
	local function chat() return Fight.chatOf(me(), a, Fight.clock()).chat end
	check("chưa bôi: đòn theo chất của vũ khí", chat() == "doc", chat())
	local ok = ""
	for _, id in D.MO do
		use(id)
		local n = 0
		for _, k in D.MO do n += p:GetAttribute("Dung_" .. k) and 1 or 0 end
		if chat() ~= D.KINDS[id].chat or n ~= 1 or #s.dung ~= 0 or not may("dongho", id) then ok ..= id .. " " end
	end
	check("6 lọ: đè lên chất của vũ khí, lọ mới thay lọ cũ, mất khỏi túi, có đồng hồ trên màn hình", ok == "", ok)
	chup("1-mo")
	use("mo_bang")
	local m = Mobs.spawn("LinhDaoNgu", at.X, at.Y, at.Z - 5, { quiet = true })
	m.hp, m.maxHp = 9999, 9999
	task.wait(0.3)
	-- con lính cũng đánh lại, có lúc làm mình khựng mất nhát chém: chém tới khi trúng, nhát trúng đầu tiên phải tính băng
	for _ = 1, 4 do
		ask("tap", "Danh")
		if until_(function() return m.hp < 9999 end, 1.6) then break end
	end
	check("chém thật: con trúng đòn bắt đầu tích băng", m.hp < 9999 and m.chat ~= nil and (m.chat.diem.bang or 0) > 0, ("máu còn %.0f, băng %s"):format(m.hp, tostring(m.chat and m.chat.diem.bang)))
	Mobs.remove(m)
	me().dung.mo_bang = Fight.clock() - 0.1
	check("hết giờ: trả lại chất cũ", chat() == "doc", chat())
	table.clear(s.dung)
	may("dung", 1, "mo_set")
	task.wait(0.4)
	check("gửi bừa món không có: không được gì", chat() == "doc")
	for _, id in D.MO do if #s.dung < 4 then D.add(s, id, 2) end end
	Loot.sync(p)
	ask("bag", "tui")
	chup("2-tui-mo")
	ask("bag", nil)
	table.clear(s.dung)

	-- ===== chuông lớn =====
	local mark = Instance.new("Part")
	mark.Name, mark.Anchored, mark.Size, mark.Position = "Moc", true, Vector3.new(9, 11, 3), at + Vector3.new(0, 5.5, 0)
	mark.Parent = workspace.BanDo.Hinh
	CollectionService:AddTag(mark, C.THE.ChuongLon)
	CoQuan.start(1)
	local all, by, mem = CoQuan.debug()
	local e = nil -- map có sẵn chuông thật ở chỗ khác, thứ tự trong danh sách không cố định: lấy đúng cái vừa dựng
	for _, x in by.ChuongLon or {} do
		if (x.model:GetPivot().Position - at).Magnitude < 40 then e = x end
	end
	check("đọc được mốc chuông lớn", e ~= nil and #CoQuan.bad == 0, table.concat(CoQuan.bad, "; "))
	go(0, 8, 0, 0)
	may("cam", at + Vector3.new(14, 12, 26), at + Vector3.new(0, 5, 0))
	chup("3-chuong")
	may("bam", e.model.Name)
	check("bấm chuông: bắt đầu giữ, chưa ra quái ngay", e.giu ~= nil and #e.quan == 0)
	check("đợt 1 ra sau 3 giây, máy khách có dòng báo và vòng cọc", until_(function() return #e.quan >= 1 end, 5) and may("giu").dong and may("giu").coc >= 20, may("giu").coc)
	may("cam", at + Vector3.new(30, 26, 60), at + Vector3.new(0, 2, 0))
	chup("4-giu-chuong")
	may("bam", e.model.Name)
	check("đang giữ mà bấm nữa: không đếm lại", e.giu.giu > 1 and e.giu.dot == 1)
	may("quayve")
	-- chạy khỏi vòng
	local giu = nil
	Fight.revive(p, CFrame.new(at + Vector3.new(80, 0, 80)))
	task.wait(1)
	giu = e.giu.giu
	task.wait(2)
	check("ra khỏi vòng: đứng giờ, màn hình gọi quay lại", e.giu and e.giu.giu - giu < 0.05 and may("giu").chu:find("Quay lại") ~= nil, may("giu").chu)
	chup("5-bo-chuong")
	check("bỏ 10 giây: hỏng, quái tan, chưa có thưởng", until_(function() return e.giu == nil end, 10) and quan() == 0 and not mem[e.key] and #st().pending == 0, quan())
	go(0, 8, 0, 0)
	may("bam", e.model.Name)
	check("vừa hỏng thì phải đợi", e.giu == nil)
	e.freeAt = 0
	may("bam", e.model.Name)
	check("đợi xong thì rung lại được, đếm từ đầu", e.giu ~= nil and e.giu.giu < 2)
	-- giữ đủ 60 giây thật, bài thử được bơm máu
	local t0, waves, souls, pend = os.clock(), {}, s.souls, #st().pending
	s.stones = 0
	while e.giu and os.clock() - t0 < 75 do
		me().f.hp, me().f.dead = me().f.hpMax, false
		waves[e.giu.dot] = math.max(waves[e.giu.dot] or 0, #e.quan)
		if (p.Character.HumanoidRootPart.Position - at).Magnitude > 30 then go(0, 8, 0, 0) end
		task.wait(0.4)
	end
	local secs = os.clock() - t0
	check("giữ đủ: khoảng 63 giây, 3 đợt, đúng số quái", mem[e.key] == true and secs > 58 and secs < 70 and waves[1] == 1 and waves[2] == 3 and waves[3] == 4, ("%.0f giây, %s/%s/%s"):format(secs, tostring(waves[1]), tostring(waves[2]), tostring(waves[3])))
	check("xong: quái tan, được bảng chọn, Đốm Sáng, đá mài", quan() == 0 and #st().pending == pend + 1 and #st().pending[pend + 1].options == 3 and s.souls > souls and s.stones == 1, ("%d quái, %d chờ, +%d"):format(quan(), #st().pending, s.souls - souls))
	may("bam", e.model.Name)
	check("xong rồi thì hết cả trận", e.giu == nil)
	table.clear(st().pending)
	Loot.sync(p)
	CollectionService:RemoveTag(mark, C.THE.ChuongLon)
	san:Destroy()

	-- ===== Vật Tế =====
	Run.toNight() -- đêm 1 không dâng gì
	check("đêm 1 không dâng: boss như thường", until_(function() return Run.stage == "night" and boss() ~= nil end, 8) and math.abs(boss().maxHp - boss().cfg.HP * Night[1].hp) < 1 and boss().cfg.DAU == BC.get("QuyDaBao").DAU, boss() and boss().maxHp)
	local function kill()
		Fight.refill(p)
		local pos = me().root.Position - workspace.SanDau.TamSan.Position
		Fight.setBoss({ hp = 5, state = "recover", untilT = Fight.clock() + 99, x = pos.X, z = pos.Z - boss().cfg.RADIUS - 3 })
		task.wait(0.8)
		for _ = 1, 4 do
			ask("tap", "Danh")
			if until_(function() return boss() == nil or boss().state == "dead" end, 1.2) then return true end
		end
		return false
	end
	check("hạ boss đêm 1: 3 món để chọn như cũ", kill() and until_(function() Loot.moHom(p) return #st().pending == 1 end, 5) and #st().pending[1].options == 3, #st().pending)
	table.clear(st().pending)
	Loot.sync(p)
	check("sang ngày 2", until_(function() return Run.stage == "day" and Run.day == 2 end, 25), Run.stage)
	task.wait(1.5)
	local cq = workspace.DiaDiem.CoQuan
	local ban = cq:FindFirstChild("BanTho")
	local tam = workspace.SanDau.TamSan
	check("có bàn thờ cạnh sân boss", ban ~= nil and (ban:GetPivot().Position - tam.Position).Magnitude < 110, ban and (ban:GetPivot().Position - tam.Position).Magnitude)
	local neo = ban.Neo.Position
	local side = tam.CFrame.RightVector
	Fight.revive(p, CFrame.lookAt(neo - Vector3.new(0, 3, 0) + side * 6, neo))
	pcall(p.RequestStreamAroundAsync, p, neo, 6)
	task.wait(1.5)
	may("bam", "BanTho")
	check("chưa có Vật Tế: không dâng được", not CoQuan.te)
	-- hạ một boss ngoài map thật
	local g
	for _, x in require(script.Parent.CanhGac).debug() do if x.what == "ngoai" and not g then g = x end end
	check("ngày 2 có boss ngoài map", g ~= nil)
	Fight.revive(p, CFrame.new(g.x + 40, g.y + 1, g.z))
	check("boss ngoài map hiện ra", until_(function() return g.men[1].m ~= nil end, 6))
	Mobs.strike(p, g.men[1].m, { damage = 1e7, poise = 0 }, Fight.clock(), g.x, g.z)
	check("hạ nó: đội có Vật Tế", until_(function() return Loot.te() == 1 end, 3), Loot.te())
	souls = s.souls
	Loot.gainTe(g.x, g.y, g.z)
	check("chỉ giữ được 1, cái thừa đổi ra Đốm Sáng", Loot.te() == 1 and s.souls > souls)
	task.wait(0.6)
	Loot.moHom(p) -- mở luôn hòm của boss này, kẻo lát nữa lẫn với hòm boss đêm
	Loot.sync(p)
	table.clear(st().pending)
	ask("bag", "tui")
	task.wait(0.4)
	check("túi đồ ghi đang có Vật Tế", may("chu", "Vật Tế 1"))
	ask("bag", nil)
	Fight.revive(p, CFrame.lookAt(neo - Vector3.new(0, 3, 0) + side * 6, neo))
	task.wait(1.5)
	may("cam", neo + side * 12 + Vector3.new(0, 5, 7), neo)
	chup("6-ban-tho")
	may("bam", "BanTho")
	check("dâng được, đội hết Vật Tế, lửa bàn thờ cháy", CoQuan.te and Loot.te() == 0 and ban:GetAttribute("Sang") == true)
	chup("7-da-dang")
	may("bam", "BanTho")
	check("dâng rồi thì thôi", CoQuan.te and Loot.te() == 0)
	may("quayve")
	Run.toNight()
	check("đêm 2: boss trâu thêm", until_(function() return Run.stage == "night" and boss() ~= nil end, 8) and math.abs(boss().maxHp - boss().cfg.HP * Night[2].hp * C.TE.mau) < 1, boss() and boss().maxHp)
	local name = next(BC.get("QuyDaBao").ATTACKS)
	check("và đánh đau thêm, bảng gốc không bị sửa", math.abs(BL.damageOf(boss(), { name = name }) / BC.get("QuyDaBao").ATTACKS[name].damage - C.TE_DOI[1]) < 1e-6 and BC.get("QuyDaBao").DAU == nil)
	check("máy khách vẫn dựng đúng boss", until_(function() return ask("bossName") == "QuyDaBao" end, 4))
	check("hạ được: 4 món để chọn", kill() and until_(function() Loot.moHom(p) return #st().pending == 1 end, 5) and #st().pending[1].options == 4, st().pending[1] and #st().pending[1].options)
	until_(function() ask("openPending") return ask("bagOpen") end, 4)
	task.wait(0.5)
	chup("8-bon-mon")
	check("bảng hiện nút món thứ 4", may("nut", "Chon4"))
	local had = #s.weapons
	local want = st().pending[1].options[4].item
	may("fire", "chon", st().pending[1].id, 5)
	task.wait(0.3)
	check("gửi bừa món thứ 5: không được gì", #st().pending == 1 and #s.weapons == had)
	may("fire", "chon", st().pending[1].id, 4)
	check("chọn món thứ 4 thì được đúng món đó", until_(function() for _, w in s.weapons do if w.id == want.id and w.tier == want.tier then return true end end return false end, 2) or #st().pending > 0 and st().pending[1].kind == "thay", want.id)
	table.clear(st().pending)
	Loot.sync(p)
	check("sang trại nghỉ", until_(function() return Run.stage == "camp" end, 25), Run.stage)
	task.wait(1.5)
	ban = cq:FindFirstChild("BanTho")
	check("trại nghỉ cũng có bàn thờ, đêm trước dâng rồi thì lần này tính lại", ban ~= nil and not CoQuan.te and ban:GetAttribute("Sang") == nil)
	local box = OverlapParams.new()
	box.FilterDescendantsInstances = { ban, p.Character }
	local hit = {}
	for _, x in workspace:GetPartBoundsInBox(ban.Neo.CFrame + Vector3.new(0, 0.6, 0), Vector3.new(6, 5, 4), box) do
		if x.CanCollide then table.insert(hit, x:GetFullName()) end
	end
	check("bàn thờ không lún vào đồ khác của trại", #hit == 0, table.concat(hit, "; "))
	neo = ban.Neo.Position
	side = tam.CFrame.RightVector
	may("cam", neo + side * 26 + tam.CFrame.LookVector * -14 + Vector3.new(0, 14, 0), neo)
	chup("9-trai")
	may("quayve")

	-- ===== map không đặt mốc: tự có chuông =====
	CoQuan.force = true
	Run.startMatch(Run.forceSeed)
	task.wait(1)
	e = (select(2, CoQuan.debug())).ChuongLon
	check("map chưa đặt mốc: tự dựng một chuông lớn ngoài trời", e ~= nil and #e == 1, e and tostring(e[1].box.x // 1) .. " " .. tostring(e[1].box.z // 1))
	if e then
		local b = e[1].box
		Fight.revive(p, CFrame.new(b.x + 8, b.y - 5, b.z + 8))
		task.wait(2)
		may("cam", Vector3.new(b.x + 24, b.y + 14, b.z + 24), Vector3.new(b.x, b.y, b.z))
		chup("10-chuong-tu-dat")
		may("quayve")
	end
	Run.startMatch(Run.forceSeed)
	e = (select(2, CoQuan.debug())).ChuongLon
	check("trận sau: vẫn đúng một cái", e ~= nil and #e == 1, e and #e)
end
