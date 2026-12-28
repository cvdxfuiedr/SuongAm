-- Autotest cơ quan trong map. Chạy: tools\autotest.ps1 -Phan chayCoQuan -TimeoutSec 300 (thêm -Chup để chụp hình).
-- Map đang chạy chưa đặt thẻ nào nên bài này dựng một sân thử trên cao, gắn đủ thẻ như bên vẽ map sẽ làm, rồi gọi CoQuan đọc lại.
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local C = require(ReplicatedStorage.Shared.CoQuanLogic)
local CoQuan = require(script.Parent.CoQuan)

local San = {}
-- dựng sân thử, tâm ở at (mặt sàn). Trả về thư mục
function San.build(at: Vector3): Folder
	local f = Instance.new("Folder")
	f.Name = "SanThuCoQuan"
	local function box(x, y, z, sx, sy, sz, color)
		local p = Instance.new("Part")
		p.Anchored, p.Size, p.Position = true, Vector3.new(sx, sy, sz), at + Vector3.new(x, y, z)
		p.Material, p.Color, p.Parent = Enum.Material.Slate, color or Color3.fromRGB(84, 84, 92), f
		return p
	end
	local function mark(kind, x, y, z, sx, sy, sz, yaw, attrs)
		local p = box(x, y, z, sx, sy, sz)
		p.CFrame = CFrame.new(p.Position) * CFrame.Angles(0, math.rad(yaw or 0), 0)
		for k, v in attrs or {} do
			p:SetAttribute(k, v)
		end
		CollectionService:AddTag(p, C.THE[kind])
		return p
	end
	box(0, -1, 0, 170, 2, 150, Color3.fromRGB(70, 70, 76))
	-- tường dọc z = 0, chừa 3 cửa ở x = 0, 30, 60
	for _, w in { { -44, 78 }, { 15, 20 }, { 45, 20 }, { 75.5, 21 } } do
		box(w[1], 7, 0, w[2], 14, 2)
	end
	for _, x in { 0, 30, 60 } do
		box(x, 13, 0, 10, 2, 2)
	end
	mark("CuaTat", 0, 6, 0, 10, 12, 1.4, 0, { Id = "tat" })
	mark("Cua", 30, 6, 0, 10, 12, 1, 0, { Id = "song" })
	mark("CanGat", 20, 2.5, 5, 2, 5, 2, 0, { Noi = "song, bay" })
	mark("TuongNut", 60, 6, 0, 10, 12, 1.6, 0)
	mark("LoTen", -30, 3.6, 2, 4, 2, 2, 180, { Id = "ten" })
	mark("BanDap", -30, 0.15, 24, 5, 0.3, 5, 0, { Id = "bay", Noi = "ten" })
	mark("DenTru", -14, 4.5, 26, 2, 9, 2, 0)
	mark("BaoDong", -52, 3, -45, 3, 6, 3, 180)
	mark("Khu", -42, 20, 0, 84, 60, 150, 0, { Mau = "tro", Ten = "thu" })
	f.Parent = workspace.BanDo.Hinh -- để quái, ChongHack tính là đất
	return f
end

local function run(t)
	local check, until_, Fight, Run, Mobs, Loot, p = t.check, t.until_, t.Fight, t.Run, t.Mobs, t.Loot, t.p
	local rf = Instance.new("RemoteFunction")
	rf.Name, rf.Parent = "ThuCoQuan", ReplicatedStorage
	local function may(...) return rf:InvokeClient(p, ...) end
	local function me() return (Fight.debug())[p] end
	check("vào ngày 1", until_(function() return Run.stage == "day" end, 70), Run.stage)
	check("map chưa có thẻ: không dựng gì, không nhắc gì", #CoQuan.bad == 0, table.concat(CoQuan.bad, "; "))
	task.wait(1.5)
	local at = p.Character.HumanoidRootPart.Position + Vector3.new(0, 90, 0)
	local san = San.build(at)
	CoQuan.start(1)
	local all, by, mem = CoQuan.debug()
	check("đọc đủ thẻ của sân thử, không mốc nào sai", #CoQuan.bad == 0 and #by.CuaTat == 1 and #by.BanDap == 1 and #by.Khu == 1, table.concat(CoQuan.bad, "; "))
	local function go(x, z, lx, lz)
		local pos = at + Vector3.new(x, 3.2, z)
		Fight.revive(p, CFrame.lookAt(pos - Vector3.new(0, 3.2, 0), at + Vector3.new(lx or x, 0, lz or z - 5)))
		task.wait(0.7)
	end
	local function keys() return Loot.keys() end
	local function chup(name, x, y, z, lx, ly, lz)
		local from, to = at + Vector3.new(x, y, z), at + Vector3.new(lx, ly, lz)
		may("cam", from, to)
		if game:GetService("ServerStorage").AutoTestRequest:GetAttribute("Cham") then -- in mọi khối quanh đó ra log, để dựng lại hình khi máy không chụp được
			task.wait(1.2)
			local all_ = may("khoi", to, 70)
			for i = 1, #all_, 12 do
				print(("[KHOI] %s %s"):format(name, table.concat(all_, "|", i, math.min(#all_, i + 11))))
			end
			print(("[KHOICAM] %s %.2f %.2f %.2f %.2f %.2f %.2f"):format(name, from.X, from.Y, from.Z, to.X, to.Y, to.Z))
		end
		print("[AUTOTEST] CHUP " .. name)
		task.wait(game:GetService("ServerStorage").AutoTestRequest:GetAttribute("Cham") or 0.1) -- Cham: đứng lại chừng này giây cho người ngoài chụp
	end
	chup("1-san", 10, 45, 75, 5, 0, 0)

	-- ===== cửa lối tắt =====
	local tat = by.CuaTat[1]
	go(0, -4, 0, 0)
	while Loot.useKey() do end
	may("bam", tat.model.Name, "NeoNgoai")
	check("từ ngoài, hết chìa: không mở", not tat.open)
	check("máy khách: đứng ngoài chỉ thấy lời nhắc phía ngoài", may("nhac", tat.model.Name) == "NeoNgoai", may("nhac", tat.model.Name))
	chup("2-cua-ngoai", 6, 6, -16, 0, 5, 0)
	Loot.backKey()
	may("bam", tat.model.Name, "NeoTrong")
	check("hack bấm lời nhắc phía trong khi đang đứng ngoài: tính theo chỗ đứng thật, vẫn tốn chìa", tat.open and keys() == 0, keys())
	task.wait(1.4)
	check("mở rồi thì đi qua được", not tat.model.Chan.CanCollide and may("mo", tat.model.Name) == 1)
	CoQuan.start(2) -- như sang ngày: nhớ cửa đã mở
	check("sang ngày khác vẫn mở", by.CuaTat[1].open == true)
	table.clear(mem)
	CoQuan.start(2)
	tat = by.CuaTat[1]
	go(0, 4, 0, 0)
	check("máy khách: đứng trong thấy lời nhắc rút then", until_(function() return may("nhac", tat.model.Name) == "NeoTrong" end, 2))
	may("bam", tat.model.Name, "NeoTrong")
	check("từ trong: mở, không tốn chìa", until_(function() return tat.open end, 2) and keys() == 0)
	chup("3-cua-mo", 6, 6, 16, 0, 5, 0)

	-- ===== cần gạt, cửa song =====
	local can, song, bay = by.CanGat[1], by.Cua[1], by.BanDap[1]
	go(20, 8, 20, 0)
	chup("4-can-gat", 26, 8, 22, 24, 4, 0)
	may("bam", can.model.Name, "Neo")
	check("gạt cần: cửa mở, bẫy tắt", song.open and bay.trap.tat, tostring(song.open))
	go(30, 0, 30, -5)
	task.wait(0.3)
	local key = song.key
	-- gạt lại trong lúc có người đứng dưới cửa
	song.shutAt = Fight.clock() + 0.5
	task.wait(1.2)
	check("đang đứng dưới cửa thì cửa chưa sập", song.open and song.shutAt ~= nil)
	go(20, 8, 20, 0)
	check("bước ra thì cửa đóng", until_(function() return not song.open and song.model.Chan.CanCollide end, 2), key)
	bay.trap.tat = false
	bay.model:SetAttribute("Tat", false)

	-- ===== bẫy tên =====
	go(-30, 36, -30, 0)
	local hp = me().f.hp
	local lun, ban
	local t0 = os.clock()
	go(-30, 24, -30, 0)
	until_(function()
		if not lun and bay.trap.state == "lun" then lun = Fight.clock() end
		local _, _, _, bays = CoQuan.debug()
		if not ban and #bays > 0 then ban = Fight.clock() end
		return ban ~= nil
	end, 3)
	check("giẫm lên thì bẫy bắn", ban ~= nil, os.clock() - t0)
	print("[AUTOTEST] CHUP 5-ten")
	check("đứng yên thì trúng tên", until_(function() return me().f.hp < hp end, 2), hp - me().f.hp)
	check("trúng 1 mũi không chết", not me().f.dead, me().f.hp)
	go(-24, 32, -30, 24)
	until_(function() return bay.trap.state == "san" end, 7)
	chup("6-bay", -20, 10, 40, -30, 0, 12)
	-- quái giẫm phải: đứng cùng đường tên, quái ở giữa
	go(-30, 42, -30, 24)
	local con = Mobs.spawn("LinhDaoNgu", at.X - 30, at.Y, at.Z + 24, { quiet = true })
	con.senseAt, con.untilT = math.huge, math.huge -- đứng yên trên phiến, không đuổi theo người
	local mau = con.hp
	check("quái giẫm bẫy cũng dính tên", until_(function() return con.hp < mau end, 4), mau - con.hp)
	Mobs.remove(con)
	go(-10, 40)
	-- cho đi bộ thật ra khỏi đường tên
	until_(function() return bay.trap.state == "san" end, 7)
	go(-40, 24, -20, 24)
	hp = me().f.hp
	may("di", Vector3.new(1, 0, 0), 1.2)
	task.wait(1)
	check("đi bộ băng qua phiến đá, không dừng lại thì thoát", bay.trap.state ~= "san" and me().f.hp >= hp, hp - me().f.hp)

	-- ===== tường nứt =====
	go(60, 6, 60, 0)
	local nut = by.TuongNut[1]
	chup("7-tuong-nut", 66, 7, 18, 60, 5, 0)
	Fight.act(p, "light", Fight.clock(), nil)
	task.wait(1.2)
	check("đòn nhẹ không vỡ", nut.left == 2, nut.left)
	for i = 1, 2 do
		Fight.refill(p)
		Fight.act(p, "heavy", Fight.clock(), 0)
		until_(function() return nut.left == 2 - i end, 2.5)
		task.wait(0.8)
	end
	check("2 đòn nặng thật thì vỡ", nut.left == 0 and nut.model.Parent == nil, nut.left)
	check("vỡ rồi thì nhớ", mem[nut.key] == true)
	table.clear(mem)
	CoQuan.start(2)
	nut = by.TuongNut[1]
	local bua = Mobs.spawn("CanhMoBua", at.X + 60, at.Y, at.Z + 14, { quiet = true, target = p })
	go(60, -8, 60, 0)
	if bua then
		bua.state, bua.untilT, bua.yaw = "dash", Fight.clock() + 5, 0
		bua.strike, bua.gone = { t = Fight.clock(), x = bua.x, z = bua.z, yaw = 0, name = "BuaHuc", cfg = { shape = "dash", range = 12, speed = 34, half = 2, front = 1, tail = 1 } }, 0
	end
	check("kẻ canh mộ húc vỡ tường", until_(function() return nut.model.Parent == nil end, 2))
	Mobs.remove(bua)

	-- ===== đèn trụ =====
	local den = by.DenTru[1]
	go(-14, 32, -14, 26)
	may("bam", den.model.Name, "Neo")
	check("thắp đèn", mem[den.key] == true)
	task.wait(0.8)
	check("đèn soi ra bẫy", (may("soi")) >= 1, may("soi"))
	chup("8-den", -4, 12, 50, -22, 2, 12)

	-- ===== kẻ báo động =====
	go(-52, 20, -52, 0)
	local gac = by.BaoDong[1]
	check("có người tới gần thì lính canh ra đứng", until_(function() return gac.mob ~= nil end, 3))
	check("lính canh có 1 máu", gac.mob and gac.mob.maxHp == 1)
	local ban_ = {}
	for i = 1, 3 do
		table.insert(ban_, Mobs.spawn("LinhDaoNgu", at.X + 10 + i * 6, at.Y, at.Z - 60, { quiet = true, thuong = true, yaw = 0 }))
	end
	task.wait(0.5)
	may("quayve")
	-- lính canh nhìn về +Z (yaw 180), tường chắn. Nhảy sang phía nó
	local luc = os.clock()
	go(-52, -15, -52, -45)
	check("lính canh nghi trước rồi mới báo", until_(function() return may("mat") == 1 end, 3) and ban_[1].state == "idle", ban_[1].state .. " " .. may("log"))
	print("[AUTOTEST] CHUP 9-nghi")
	task.wait(0.5)
	local mau, khoi, xa = may("canh")
	check("lính canh có hình riêng, đưa tù và lên gần miệng", mau == "LinhCanh" and khoi > 1 and xa < 1.3, tostring(mau) .. " " .. tostring(khoi) .. " " .. tostring(xa))
	local keu = until_(function() return ban_[1].state ~= "idle" and ban_[3].state ~= "idle" end, 6)
	check("báo xong thì lính quanh đó kéo tới", keu, os.clock() - luc)
	check("báo không sớm hơn 1,5 giây", os.clock() - luc >= 1.4, os.clock() - luc)
	chup("10-bao-dong", -30, 14, 8, -45, 2, -40)
	Fight.refill(p)
	Mobs.hit(p, gac.mob.x, gac.mob.y, gac.mob.z - 2, 0, 1, 12, -1, 5, 0, Fight.clock(), 1)
	check("một nhát là hạ", until_(function() return mem[gac.key] == true end, 2))
	for _, m in ban_ do Mobs.remove(m) end

	-- ===== khu =====
	check("vào khu thì trời đổi màu", until_(function() return may("troi") end, 5))
	check("vào khu thì có tiếng nền", until_(function() return may("tieng") ~= nil end, 6), may("tieng"))
	go(50, 40)
	check("ra khỏi khu thì trời trở lại", until_(function() return not may("troi") end, 6))

	-- ===== sương cửa =====
	may("quayve")
	CoQuan.stop()
	-- Model vẽ sẵn, đặt thẳng trong workspace
	local ve, tam = Instance.new("Model"), Instance.new("Part")
	tam.Anchored, tam.Size, tam.Position, tam.Parent = true, Vector3.new(8, 10, 1), at + Vector3.new(0, 5, 60), ve
	ve:SetAttribute("Id", "VeSan")
	ve.Parent = workspace
	CollectionService:AddTag(ve, C.THE.Cua)
	CoQuan.start(2)
	local dung = ve.Parent == nil and all["map/Cua/VeSan"] ~= nil
	CoQuan.stop()
	check("Model trong workspace: dùng hình của nó, xong ngày thì trả lại chỗ cũ", dung and ve.Parent == workspace)
	ve:Destroy()
	san:Destroy()
	check("dọn sạch", next(all) == nil and #workspace.DiaDiem.CoQuan:GetChildren() == 0)
	Run.toNight()
	check("đêm xuống có sương ở cửa sân", until_(function() return Run.stage == "night" and #workspace.DiaDiem.SuongCua:GetChildren() > 0 end, 8), #workspace.DiaDiem.SuongCua:GetChildren())
	local man = workspace.DiaDiem.SuongCua:FindFirstChildWhichIsA("Model")
	if man then
		task.wait(2)
		local c, s = man:GetBoundingBox()
		local tam = workspace.SanDau.TamSan.Position
		check("màn sương dùng hình vẽ sẵn, có hạt bay", man:FindFirstChildWhichIsA("ParticleEmitter", true) ~= nil)
		check("sương vừa khung cổng, không phủ cả cạnh sân", math.max(s.X, s.Z) < 30 and s.Y < 20, s)
		may("cam", tam + Vector3.new(0, 14, 0) + (c.Position - tam) * Vector3.new(0.3, 0, 0.3), c.Position)
		print("[AUTOTEST] CHUP 11-suong-cua")
		task.wait(game:GetService("ServerStorage").AutoTestRequest:GetAttribute("Cham") or 0.1)
	end
end

return run
