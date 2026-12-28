-- Autotest quái Rừng Tro Tàn (Map 2). Chạy: tools\autotest.ps1 -Phan chayQuaiRung -TimeoutSec 300. Cần art/Map2_Quai.rbxm.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local M = require(ReplicatedStorage.Shared.MobConfig)

return function(t)
	local check, until_, Fight, Run, Mobs, p = t.check, t.until_, t.Fight, t.Run, t.Mobs, t.p
	local rf = Instance.new("RemoteFunction")
	rf.Name, rf.Parent = "ThuQuaiRung", ReplicatedStorage
	local function may(...) return rf:InvokeClient(p, ...) end
	local function f() return (Fight.debug())[p].f end
	check("vào ngày 1", until_(function() return Run.stage == "day" end, 70), Run.stage)
	task.wait(1.5)
	local at = p.Character.HumanoidRootPart.Position + Vector3.new(0, 90, 0)
	local function box(x, y, z, sx, sy, sz)
		local b = Instance.new("Part")
		b.Anchored, b.Size, b.Position, b.Parent = true, Vector3.new(sx, sy, sz), at + Vector3.new(x, y, z), workspace.BanDo.Hinh
		return b
	end
	local san = box(0, -1, 0, 260, 2, 260)
	local function go(x, z, lz)
		local pos = at + Vector3.new(x, 0, z)
		Fight.revive(p, CFrame.lookAt(pos, at + Vector3.new(x, 0, lz or 0)))
		Fight.refill(p)
		task.wait(0.6)
	end
	local function kill(m) Mobs.strike(p, m, { damage = 1e6, poise = 0 }, Fight.clock(), m.x, m.z) end
	local tatCu = Mobs.tat
	for _, kind in { "GocCayRinh", "NaiSo", "ThoDotThan", "KeGaiBay", "ThoNemRiu", "RetRe", "GauThan", "BaMoiToQua", "LonThan", "ThoSanCutSung", "NguoiGanhThan" } do
		local k = M.KINDS[kind]
		Mobs.clear()
		go(0, 60)
		local m = Mobs.spawn(kind, at.X, at.Y, at.Z, { quiet = true, yaw = math.pi })
		check(kind .. ": gọi ra được", m ~= nil)
		if not m then continue end
		m.senseAt, m.untilT = math.huge, math.huge
		task.wait(1.2)
		local a = may("do_", kind)
		check(kind .. ": hình thật của map 2, đủ bộ phận", a and a.moi and a.phan == ({ GocCayRinh = 6, LonThan = 8, ThoSanCutSung = 8, NguoiGanhThan = 9 })[kind] or 7, a and a.phan)
		check(kind .. ": chân chạm đất (con rình thì chìm)", a and (k.rinh and a.chan < at.Y - 1 or not k.rinh and math.abs(a.chan - at.Y - a.mau) < 0.4), a and ("%.2f %s, hình gốc %.2f"):format(a.chan - at.Y, tostring(a.thap), a.mau))
		check(kind .. ": mặt nhìn đúng hướng", a and a.huong > 0.9, a and a.huong)
		-- từng đòn: người đứng trong tầm, không né thì trúng
		for don in k.attacks do
			local cfg = M.ATTACKS[don]
			Mobs.clear()
			local xa = cfg.sau and -5 or cfg.hang and 6 or cfg.from and cfg.from + 6 or math.min(cfg.range - 2, 6)
			go(0, xa)
			local q = Mobs.spawn(kind, at.X, at.Y, at.Z, { quiet = true, yaw = math.pi })
			q.k = table.clone(q.k)
			q.k.attacks, q.k.doi, q.k.bay = { [don] = 1 }, nil, nil
			q.k.back = q.k.back and 0 -- đừng lùi mất khỏi tầm
			q.senseAt, q.untilT = math.huge, math.huge
			local hp = f().hp
			if cfg.sau then
				q.k.turn = 0
			end
			q.target, q.state, q.cool = p, "chase", 0
			local bao, mat = nil, nil
			until_(function()
				if q.atk and not bao then bao = q.atk.hitAt - q.atk.startAt end
				if f().hp < hp then mat = hp - f().hp end
				return mat ~= nil
			end, 7)
			check(("%s: đòn %s báo trước rồi trúng người đứng yên"):format(kind, don), bao and bao >= 0.5 and mat ~= nil, ("báo %s, mất %s"):format(tostring(bao), tostring(mat)))
		end
	end

	-- ném rìu: vật bay đúng hình rìu, tay không một lát rồi có rìu lại
	Mobs.clear()
	go(0, 26)
	local nem = Mobs.spawn("ThoNemRiu", at.X, at.Y, at.Z, { quiet = true, yaw = math.pi })
	nem.k = table.clone(nem.k)
	nem.k.attacks, nem.k.back = { RiuNem = 1 }, 0
	nem.target, nem.state, nem.cool = p, "chase", 0
	check("ném rìu: có rìu bay, tay đang trống", until_(function() local v = may("vat") return v and v.RiuNem and not may("cam", "ThoNemRiu") end, 6))
	check("ném rìu: rút cây khác ra", until_(function() return may("cam", "ThoNemRiu") end, 3))
	-- rết chôn dưới đất, một con thấy người thì cả bầy trồi lên
	Mobs.clear()
	go(0, 60)
	local ret = {}
	for i = 1, 3 do ret[i] = Mobs.spawn("RetRe", at.X + i * 5, at.Y, at.Z, { quiet = true, thuong = true }) end
	task.wait(1)
	local a = may("do_", "RetRe")
	check("rết rễ: chôn hẳn dưới đất", a and a.cao < at.Y, a and a.cao - at.Y)
	go(6, 10)
	check("rết rễ: tới gần thì con vừa thấy trồi lên cắn", until_(function() for _, m in ret do if m.state == "windup" then return true end end return false end, 5))
	-- gấu: hạ thì rơi một vũ khí
	Mobs.clear()
	go(0, 14)
	local n0 = 0
	for _, d in workspace.DoTranDau:GetChildren() do n0 += d:GetAttribute("Chu") == p.UserId and 1 or 0 end
	local gau = Mobs.spawn("GauThan", at.X, at.Y, at.Z, { quiet = true, thuong = true, yaw = math.pi })
	gau.senseAt = math.huge
	kill(gau)
	task.wait(0.4)
	local n1 = 0
	for _, d in workspace.DoTranDau:GetChildren() do n1 += d:GetAttribute("Chu") == p.UserId and 1 or 0 end
	check("gấu than: hạ thì có vũ khí rơi", n1 > n0, n1 - n0)
	-- bà mối: quạ bay ra, tơ buộc; chạy xa thì đứt, không mất máu
	Mobs.clear()
	go(0, 20)
	local moi = Mobs.spawn("BaMoiToQua", at.X, at.Y, at.Z, { quiet = true, yaw = math.pi })
	moi.k = table.clone(moi.k)
	moi.k.attacks, moi.k.back = { MoiGoi = 1 }, 0
	moi.target, moi.state, moi.cool = p, "chase", 0
	check("bà mối: quạ bay ra", until_(function() local v = may("vat") return v and v.QuaChanSat end, 6))
	Mobs.clear()
	go(0, 18)
	moi = Mobs.spawn("BaMoiToQua", at.X, at.Y, at.Z, { quiet = true, yaw = math.pi })
	moi.k = table.clone(moi.k)
	moi.k.attacks, moi.k.back, moi.k.run, moi.k.strafe = { MoiTo = 1 }, 0, 0, 0
	moi.target, moi.state, moi.cool = p, "chase", 0
	check("bà mối: tơ buộc vào người", until_(function() local v = may("vat") return v and v.ToHong end, 6))
	local mauTo = f().hp
	p.Character:PivotTo(CFrame.new(at + Vector3.new(0, 3, 40)))
	check("bà mối: chạy xa thì tơ đứt", until_(function() local v = may("vat") return v and not v.ToHong end, 1.5))
	task.wait(2.5)
	check("bà mối: tơ đứt rồi thì không siết", f().hp >= mauTo, mauTo - f().hp)

	-- Người Gánh Than: đánh vào lưng thì vỡ sọt
	Mobs.clear()
	go(0, 60)
	local ganh = Mobs.spawn("NguoiGanhThan", at.X, at.Y, at.Z, { quiet = true, yaw = math.pi })
	ganh.senseAt, ganh.untilT = math.huge, math.huge
	task.wait(1)
	check("gánh than: đủ hai sọt", (may("sot") or {}).trai and may("sot").phai)
	Mobs.strike(p, ganh, { damage = ganh.maxHp * 0.11, poise = 0 }, Fight.clock(), at.X, at.Z - 8)
	check("gánh than: đánh lưng thì vỡ sọt trái, khuỵu xuống", until_(function() local s = may("sot") return s and not s.trai and s.phai end, 2) and ganh.state == "stagger", ganh.state)
	go(0, -9)
	local hp = f().hp
	check("gánh than: đứng chỗ than đổ thì bỏng", until_(function() return f().hp < hp end, 4), hp - f().hp)

	-- Lợn Than, Thợ Săn: đánh trước mặt đủ đau thì gãy nanh, gạc và rơi một món
	local function roi()
		local n = 0
		for _, d in workspace.DoTranDau:GetChildren() do n += d:GetAttribute("Chu") == p.UserId and 1 or 0 end
		return n
	end
	for _, kind in { "LonThan", "ThoSanCutSung", "NguoiGanhThan" } do
		Mobs.clear()
		go(0, 12)
		local m = Mobs.spawn(kind, at.X, at.Y, at.Z, { quiet = true, yaw = math.pi })
		m.senseAt, m.untilT = math.huge, math.huge
		task.wait(0.3)
		local n, sot, gay = roi(), m.sot, kind ~= "NguoiGanhThan"
		Mobs.strike(p, m, { damage = m.maxHp * 0.2, poise = 0 }, Fight.clock(), at.X, at.Z + (gay and 8 or -8))
		task.wait(0.3)
		check(kind .. (gay and ": gãy thì rơi đúng một món" or ": vỡ sọt thì không rơi đồ"), m.sot == sot - 1 and roi() - n == (gay and 1 or 0), roi() - n)
	end

	-- Thợ Săn: áp sát thì đổi chỗ
	Mobs.clear()
	go(0, 5)
	local san1 = Mobs.spawn("ThoSanCutSung", at.X, at.Y, at.Z, { quiet = true, target = p })
	san1.k = table.clone(san1.k)
	san1.k.back, san1.k.attacks = 0, {}
	check("thợ săn: áp sát thì nhảy ra xa", until_(function() return (san1.x - at.X) ^ 2 + (san1.z - at.Z) ^ 2 > 20 ^ 2 end, 8))
	check("thợ săn: hình trên máy khách theo kịp", until_(function() local a = may("do_", "ThoSanCutSung") return a and math.abs(a.x - san1.x) + math.abs(a.z - san1.z) < 5 end, 2))

	-- lợn húc vỡ tường nứt được tính ở CoQuan (charges), ở đây chỉ thử tường thường
	-- nai húc vào tường
	Mobs.clear()
	local tuong = box(0, 10, 32, 60, 20, 2)
	go(0, 27)
	local nai = Mobs.spawn("NaiSo", at.X, at.Y, at.Z, { quiet = true, yaw = math.pi })
	nai.k = table.clone(nai.k)
	nai.k.attacks = { NaiHuc = 1 }
	nai.target, nai.state = p, "chase"
	check("nai húc vào tường thì choáng", until_(function() return nai.state == "stagger" end, 8), nai.state)
	Mobs.clear()
	go(0, 27)
	local lon = Mobs.spawn("LonThan", at.X, at.Y, at.Z, { quiet = true, yaw = math.pi })
	lon.k = table.clone(lon.k)
	lon.k.attacks = { LonHuc = 1 }
	lon.target, lon.state = p, "chase"
	check("lợn húc vào tường thì choáng 3 giây", until_(function() return lon.state == "stagger" and lon.untilT - Fight.clock() > 2.5 end, 8), lon.state)
	tuong:Destroy()

	-- gốc cây rình: không bị khóa mục tiêu, tới gần thì vồ
	Mobs.clear()
	go(0, 40)
	local goc = Mobs.spawn("GocCayRinh", at.X, at.Y, at.Z, { quiet = true, thuong = true })
	task.wait(1.2)
	check("gốc cây đang rình thì khóa mục tiêu không lộ ra", may("gan", 60) == nil)
	go(0, 10)
	check("tới gần thì vồ", until_(function() return goc.state == "windup" or goc.state == "dash" end, 4), goc.state)
	check("lộ rồi thì khóa được", until_(function() return may("gan", 60) ~= nil end, 2))

	-- thợ than gục thì nổ
	for _, tat in { false, true } do
		Mobs.clear()
		Mobs.tat = function() return tat end
		go(0, 4)
		local than = Mobs.spawn("ThoDotThan", at.X, at.Y, at.Z, { quiet = true })
		local cho = Mobs.spawn("ChoTro", at.X + 5, at.Y, at.Z, { quiet = true })
		cho.senseAt, cho.untilT = math.huge, math.huge -- đừng đi dạo ra khỏi vòng nổ
		local hp, mau = f().hp, cho.hp
		kill(than)
		task.wait(0.6)
		check("thợ than" .. (tat and " (đã dập mắt than)" or "") .. ": chưa nổ ngay", f().hp == hp and cho.hp == mau)
		task.wait(1.3)
		if tat then
			check("đã dập mắt than thì không nổ", f().hp == hp and cho.hp == mau)
		else
			check("nổ: người đứng yên dính, chó đứng cạnh cũng dính", f().hp < hp and (cho.hp < mau or cho.state == "dead"), hp - f().hp)
		end
	end
	Mobs.tat = tatCu

	-- bẫy
	Mobs.clear()
	go(0, 5)
	local bay = Mobs.spawn("KeGaiBay", at.X, at.Y, at.Z, { quiet = true, target = p })
	bay.k = table.clone(bay.k)
	bay.k.attacks = {}
	check("áp sát thì thả bẫy", until_(function() return (may("bay") or 0) > 0 end, 5), may("bay"))
	local ok = until_(function() local b = may("bayCho") return b and b.mo > 1.2 and math.abs(b.day - at.Y) < 0.4 end, 3)
	local b = may("bayCho") or {}
	check("bẫy từ từ há răng, không lún, không lơ lửng", ok, ("hai hàm cách %s, đáy lệch %s"):format(tostring(b.mo), tostring(b.day and b.day - at.Y)))
	local cho = may("bayCho")
	Mobs.remove(bay)
	hp = f().hp
	go(cho.x - at.X, cho.z - at.Z)
	check("giẫm bẫy: đau và chậm chân", until_(function() return f().hp < hp end, 2) and (p:GetAttribute("Cham") or 0) > Fight.clock(), hp - f().hp)
	check("bẫy sập rồi thì mất", until_(function() return may("bay") == 0 end, 4), may("bay"))
	Mobs.clear()
	san:Destroy()
end
