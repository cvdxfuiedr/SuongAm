-- Dựng cảnh để xem đồ đạc, quái, boss mới của bước 9. Chạy: tools\autotest.ps1 -Phan xemDo9 -TimeoutSec 300, rồi node tools/xem-canh.mjs xemDo9 (ảnh ở tmp\canh)
return function(t)
	local check, until_, ask, Fight, Run, Mobs, Loot, p = t.check, t.until_, t.ask, t.Fight, t.Run, t.Mobs, t.Loot, t.p
	local rf = Instance.new("RemoteFunction")
	rf.Name, rf.Parent = "ThuDo9", game:GetService("ReplicatedStorage")
	local function tay(...) return rf:InvokeClient(p, ...) end
	check("vào ngày 1", until_(function() return Run.stage == "day" end, 70), Run.stage)
	task.wait(2)
	require(script.Parent.CanhGac).NEAR = 0
	Mobs.clear()
	local moc = workspace.BanDo.Moc
	for _, r in { { "bom", 2 }, { "dao", 5 }, { "mo", 1 }, { "theluc", 3 } } do Loot.use(p, r[1], r[2]) end
	Loot.give(p, 3000)
	Loot.sync(p)
	local function chup(name)
		task.wait(0.4)
		t.shot(name)
	end
	local function stand(mark: BasePart, back: number, side: number?)
		local solid = RaycastParams.new()
		solid.FilterType, solid.FilterDescendantsInstances = Enum.RaycastFilterType.Include, require(game:GetService("ReplicatedStorage").Shared.MatDat).list()
		if workspace:Raycast(mark.Position + Vector3.yAxis * 5, mark.CFrame.LookVector * (back + 2), solid) then
			back = -back -- phía trước là vách: đứng phía bên kia
		end
		local at = mark.Position + mark.CFrame.LookVector * back + mark.CFrame.RightVector * (side or 0)
		local root = p.Character.HumanoidRootPart
		root.Anchored = true
		p.Character:PivotTo(CFrame.lookAt(Vector3.new(at.X, mark.Position.Y + 3.3, at.Z), Vector3.new(mark.Position.X, mark.Position.Y + 3.3, mark.Position.Z)))
		pcall(p.RequestStreamAroundAsync, p, at, 6)
		tay("floor", Vector3.new(at.X + 1.7, mark.Position.Y + 3, at.Z))
		task.wait(0.8)
		root.Anchored = false
		Fight.refill(p)
		tay("look", mark.Position + Vector3.new(0, 2, 0))
		task.wait(1)
	end
	local function first(kind, n) for i = n or 1, 120 do local m = moc:FindFirstChild(kind .. i); if m then return m end end end
	for _, r in { { "Thung", 7, 1 }, { "Quang", 9, 1 }, { "GiaVuKhi", 9, 3 }, { "BanDoKho", 9, 1 }, { "CuaThap", 13, 1 }, { "An", 9, 1 }, { "TuongGia", 12, 1 }, { "CuaKho", 14, 1 }, { "LaiBuon", 9, 1 } } do
		local m = first(r[1], r[3]) or first(r[1])
		if m then -- Map 1 chưa có thùng, quặng, ấn, tường giả...
			stand(m, r[2], 2)
			chup("do-" .. r[1])
		end
	end
	tay("press", first("LaiBuon").Name)
	until_(function() return tay("showing") == "cho" end, 3)
	chup("bang-cho")
	tay("close")
	ask("bag", "tui")
	chup("bang-tui")
	ask("bag", nil)
	-- quái, boss ở sân trống
	local site = Run.site
	for _, kind in { "KhongLoDa", "SoiXam", "PhuThuyTro", "KySiGiao", "HiepSiSat", "KeNemVac", "VeBinhLe", "DoTe", "CaiNgucXich", "VuaGiaSat", "DaiTuTe", "BoDeoBua" } do
		stand(site, 17, 0)
		local m = Mobs.spawn(kind, site.Position.X, site.Position.Y, site.Position.Z, { bac = 1, target = kind ~= "BoDeoBua" and p or nil })
		until_(function() return ask("skMob", m.id, kind) ~= nil end, 4)
		if kind == "BoDeoBua" then task.wait(0.2) else until_(function() return m.state == "windup" end, 5); Fight.refill(p) end
		t.shot("boss-" .. kind)
		Mobs.clear()
	end
	ask("small", 667, 317)
	chup("dien-thoai")
	check("dựng cảnh xong", true)
end
