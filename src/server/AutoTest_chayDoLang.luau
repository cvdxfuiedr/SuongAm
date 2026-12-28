-- Autotest ba món Mảnh Sành, Kẹo Lặng, Đầu Lâu Mồi và ba lá bùa có luật riêng. Chạy: tools\autotest.ps1 -Phan chayDoLang -TimeoutSec 200
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local D = require(ReplicatedStorage.Shared.DoDungLogic)

return function(t)
	local check, until_, Fight, Run, Mobs, Loot, p = t.check, t.until_, t.Fight, t.Run, t.Mobs, t.Loot, t.p
	local rf = Instance.new("RemoteFunction")
	rf.Name, rf.Parent = "ThuDoLang", ReplicatedStorage
	local function may(...) return rf:InvokeClient(p, ...) end
	local function me() return (Fight.debug())[p] end
	check("vào ngày 1", until_(function() return Run.stage == "day" end, 70), Run.stage)
	task.wait(1.5)
	local at = p.Character.HumanoidRootPart.Position + Vector3.new(0, 90, 0)
	local san = Instance.new("Part")
	san.Anchored, san.Size, san.Position, san.Material, san.Parent = true, Vector3.new(180, 2, 180), at - Vector3.new(0, 1, 0), Enum.Material.Slate, workspace.BanDo.Hinh
	local function go(x, z, lx, lz)
		Fight.revive(p, CFrame.lookAt(at + Vector3.new(x, 0, z), at + Vector3.new(lx, 0, lz)))
		task.wait(0.7)
	end
	local function spawn(kind, x, z, opt)
		opt = opt or {}
		opt.quiet, opt.thuong, opt.yaw = true, true, opt.yaw or 0
		local m = Mobs.spawn(kind, at.X + x, at.Y, at.Z + z, opt)
		m.untilT = math.huge -- đứng yên, không đi dạo
		return m
	end
	local s = Loot.state(p)
	local function use(id)
		table.clear(s.dung)
		D.add(s, id, 1)
		Loot.sync(p)
		task.wait(0.3)
		may("dung", 1, id)
		task.wait(0.3)
	end
	local function chup(name)
		print("[AUTOTEST] CHUP " .. name)
		task.wait(game:GetService("ServerStorage").AutoTestRequest:GetAttribute("Cham") or 0.05)
	end

	-- ===== mảnh sành =====
	go(0, 60, 0, 0)
	local a = spawn("LinhDaoNgu", 0, 6) -- quay lưng (nhìn về -Z)
	task.wait(0.4)
	local from = a.z
	use("sanh")
	check("ném sành: món mất khỏi túi", #s.dung == 0)
	check("lính quay lưng đi tới chỗ kêu, chưa thấy người", until_(function() return a.z > from + 6 end, 6) and a.state == "idle", ("%s %.1f"):format(a.state, a.z - from))
	Mobs.remove(a)

	-- ===== kẹo lặng =====
	go(0, 60, 0, 0)
	use("keo")
	check("ngậm kẹo: có đồng hồ trên người", me().dung and me().dung.keo ~= nil and p:GetAttribute("Dung_keo") ~= nil)
	chup("20-keo")
	local b = spawn("LinhDaoNgu", 0, 25, { yaw = math.pi }) -- nhìn thẳng vào người, cách 35
	task.wait(1.5)
	check("ngậm kẹo: lính nhìn thẳng ở 35 stud vẫn không thấy", b.state == "idle", b.state)
	Fight.act(p, "light", Fight.clock(), nil)
	check("vung kiếm là hết kẹo", me().dung.keo == nil and p:GetAttribute("Dung_keo") == nil)
	check("hết kẹo thì bị thấy ngay", until_(function() return b.state ~= "idle" end, 2), b.state)

	-- ===== đầu lâu mồi =====
	local c = spawn("LinhDaoNgu", 6, 30, { target = p })
	local big = spawn("LinhDaoNgu", -8, 30, { elite = true, target = p })
	task.wait(0.5)
	use("dau")
	local key = nil
	check("mồi rơi: lính thường bỏ người", until_(function() key = b.target return typeof(b.target) == "table" and typeof(c.target) == "table" end, 3))
	check("đội trưởng không mắc", big.target == p)
	chup("21-moi")
	Mobs.remove(big)
	check("mồi tan sau 6 giây, lính quay lại", until_(function() return b.target ~= key end, 8), tostring(b.target))
	Mobs.remove(b)
	Mobs.remove(c)

	-- ===== bùa có luật =====
	task.wait(0.3)
	Fight.refill(p)
	local dmg = me().f.mods.dmg
	Loot.offer(p, { { kind = "dom", n = 5 }, { kind = "luat", id = "cucdo" }, { kind = "luat", id = "vokiem" } }, "D9_CHON_KHOBUA")
	task.wait(1)
	until_(function() return may("bang") == "thuong" end, 15) -- hết giao tranh thì bảng tự mở
	task.wait(0.3)
	check("bảng chọn hiện tên và luật lá bùa", may("chu", "Cục Đỏ") and may("chu", "Đánh mạnh thêm 12%"), may("bang"))
	chup("22-chon-bua")
	may("chon", 2)
	check("chọn Cục Đỏ: đeo vào, mạnh thêm 12%", until_(function() return s.luat == "cucdo" end, 3) and math.abs(me().f.mods.dmg / dmg - 1.12) < 0.01, me().f.mods.dmg / dmg)
	table.clear(s.dung)
	D.add(s, "hoisinh", 1)
	check("Cục Đỏ: Bùa Hồi Sinh không cháy", Fight.selfCharm(p) == false and D.count(s, "hoisinh") == 1)
	Loot.offer(p, { { kind = "luat", id = "daydoi" }, { kind = "luat", id = "vokiem" } }, "D9_CHON_KHOBUA")
	task.wait(1)
	until_(function() return may("bang") == "thuong" end, 10)
	task.wait(0.3)
	check("lá mới báo sẽ thay lá đang đeo", may("chu", "Thay cho Cục Đỏ"))
	chup("23-thay-bua")
	may("chon", 1)
	check("đổi lá: lá cũ hết tác dụng", until_(function() return s.luat == "daydoi" end, 3) and math.abs(me().f.mods.dmg / dmg - 1) < 0.01)
	local f = me().f
	f.hp = 1
	Fight.act(p, "heal", Fight.clock(), nil)
	check("Dây Buộc Đôi: uống bình hồi 40%", until_(function() return f.hp > 1 end, 3) and math.abs((f.hp - 1) / f.hpMax - 0.4) < 0.02, f.hp / f.hpMax)
	s.luat = nil
	Loot.changed(p)
	san:Destroy()

	-- ===== ban đêm =====
	Run.toNight()
	until_(function() return Run.stage == "night" end, 8)
	task.wait(1)
	use("dau")
	check("đêm đánh boss: không cho phí món ban ngày", D.count(s, "dau") == 1, D.count(s, "dau"))
end
