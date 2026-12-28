-- Autotest hình lính vẽ lại (art/Map1_Quai.rbxm, LinhCanh trong art/CoQuan.rbxm): đứng, đi, đánh, trúng đòn, ngã có đúng như bản cũ không.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

return function(t)
	local check, until_, Fight, Run, Mobs, p = t.check, t.until_, t.Fight, t.Run, t.Mobs, t.p
	local rf = Instance.new("RemoteFunction")
	rf.Name, rf.Parent = "ThuLinhMoi", ReplicatedStorage
	local function may(...) return rf:InvokeClient(p, ...) end
	local cham = game:GetService("ServerStorage").AutoTestRequest:GetAttribute("Cham")
	check("vào ngày 1", until_(function() return Run.stage == "day" end, 70), Run.stage)
	task.wait(1.5)
	local at = p.Character.HumanoidRootPart.Position + Vector3.new(0, 90, 0)
	local san = Instance.new("Part")
	san.Anchored, san.Size, san.Position, san.Parent = true, Vector3.new(160, 2, 160), at - Vector3.new(0, 1, 0), workspace.BanDo.Hinh
	local function chup(name)
		if cham then
			print("[AUTOTEST] CHUP " .. name)
			task.wait(cham)
		end
	end
	for _, row in { { "LinhDaoNgu", false }, { "LinhDaoNgu", true }, { "XaThu", false }, { "HiepSiSat", false }, { "LinhCanh", false } } do
		local kind, elite = row[1], row[2]
		local ten = kind .. (elite and " đội trưởng" or "")
		Mobs.clear()
		Fight.revive(p, CFrame.lookAt(at + Vector3.new(0, 0, 40), at))
		task.wait(0.6)
		local m = Mobs.spawn(kind, at.X, at.Y, at.Z, { quiet = true, elite = elite, yaw = math.pi })
		m.senseAt, m.untilT = math.huge, math.huge -- đứng yên cho xem
		task.wait(1)
		local a = may("do_", kind)
		check(ten .. ": có hình mới, đủ 7 bộ phận", a and a.moi and a.phan == 7, a and ("%d bộ phận, %d khối, mới %s"):format(a.phan, a.khoi, tostring(a.moi)))
		check(ten .. ": chân chạm đất, mặt nhìn đúng hướng", a and math.abs(a.chan - at.Y) < 0.5 and a.huong > 0.9, a and ("chân %.2f hướng %.2f cao %.1f"):format(a.chan - at.Y, a.huong, a.cao - at.Y))
		chup(kind .. (elite and "+" or "") .. "-dung")
		-- thả ra: thấy người thì chạy tới rồi đánh
		m.senseAt, m.untilT, m.target = 0, 0, p
		local d0, hp0 = (may("do_", kind) or a), (Fight.debug())[p].f.hp
		local buoc = may("theo", kind, 1.5)
		check(ten .. ": đi thì hai chân bước so le", buoc and buoc.chan > 0.5, buoc and buoc.chan)
		Fight.revive(p, CFrame.lookAt(at + Vector3.new(0, 0, kind == "XaThu" and 26 or 7) + Vector3.new(m.x - at.X, 0, m.z - at.Z), Vector3.new(m.x, at.Y, m.z)))
		local danh = until_(function() return m.state == "windup" or m.strike ~= nil end, 9)
		local vung = may("theo", kind, 1.2)
		check(ten .. ": ra đòn thì vũ khí vung", danh and vung and vung.vukhi > 1.5, vung and vung.vukhi)
		local trung = until_(function() return (Fight.debug())[p].f.hp < hp0 end, 9)
		check(ten .. ": đòn trúng người", trung, hp0 - (Fight.debug())[p].f.hp)
		Fight.refill(p)
		local mau = m.hp
		Mobs.strike(p, m, { damage = 5, poise = 3 }, Fight.clock(), m.x, m.z)
		task.wait(0.15)
		check(ten .. ": trúng đòn thì mất máu, thanh máu hiện", m.hp < mau and until_(function() return may("thanh", kind) end, 1))
		m.senseAt = math.huge
		Mobs.strike(p, m, { damage = 1e6, poise = 0 }, Fight.clock(), m.x, m.z)
		task.wait(1.2)
		local b = may("do_", kind)
		check(ten .. ": chết thì ngã xuống", b and b.dau < a.dau - 1.5, b and a and ("đầu %.1f -> %.1f"):format(a.dau - at.Y, b.dau - at.Y))
		check(ten .. ": rồi biến mất", until_(function() return may("do_", kind) == nil end, 8))
	end
	-- sáu boss nhỏ: còn nửa máu thì đổi sang hình vỡ giáp
	for _, kind in { "VuaGiaSat", "KySiGiao", "CaiNgucXich", "KhongLoDa", "DoTe", "CanhMoBua" } do
		Mobs.clear()
		Fight.revive(p, CFrame.lookAt(at + Vector3.new(0, 0, 40), at))
		task.wait(0.4)
		local m = Mobs.spawn(kind, at.X, at.Y, at.Z, { quiet = true, yaw = math.pi })
		m.senseAt, m.untilT = math.huge, math.huge
		local dau = until_(function() return may("the", kind) == "lanh" end, 2)
		Mobs.strike(p, m, { damage = m.maxHp * 0.4, poise = 0 }, Fight.clock(), m.x, m.z)
		task.wait(0.4)
		local giua = may("the", kind)
		Mobs.strike(p, m, { damage = m.maxHp * 0.2, poise = 0 }, Fight.clock(), m.x, m.z)
		local sau = until_(function() return may("the", kind) == "vo" end, 2)
		check(kind .. ": giáp lành, còn nửa máu thì vỡ", dau and giua == "lanh" and sau, ("%s, %s, %s"):format(tostring(dau), giua, may("the", kind)))
	end
	san:Destroy()
end
