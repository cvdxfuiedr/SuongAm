-- Autotest 2 người thật với đồ bước 9: rương, giá vũ khí mỗi người lấy một phần; đập thùng thì cả hai cùng thấy vỡ; đồ dùng của ai người đó giữ.
-- Chạy: tools\autotest.ps1 -Phan chayDoN2 -Nguoi 2. Phần đọc màn hình ở tools/Autotest_chayDoN2.client.luau
local Players = game:GetService("Players")

return function(t)
	local check, until_, Fight, Run, Mobs, Loot = t.check, t.until_, t.Fight, t.Run, t.Mobs, t.Loot
	check("đủ 2 người vào", until_(function() return #Players:GetPlayers() >= 2 end, 30), #Players:GetPlayers())
	local a, b = Players:GetPlayers()[1], Players:GetPlayers()[2]
	check("cả 2 vào trận", until_(function() local d = Fight.debug() return d[a] and d[b] and d[a].root and d[b].root and Run.stage == "day" end, 70), Run.stage)
	local rf = Instance.new("RemoteFunction")
	rf.Name, rf.Parent = "ThuDo9", game:GetService("ReplicatedStorage")
	task.wait(3)
	require(script.Parent.CanhGac).NEAR = 0
	Mobs.clear()
	local moc, world = workspace.BanDo.Moc, workspace.DiaDiem.KhamPha
	local function st(p) return (Loot.debug())[p] end
	local function stand(p, mark, back, side)
		local at = mark.Position + mark.CFrame.LookVector * back + mark.CFrame.RightVector * side
		local root = p.Character.HumanoidRootPart
		root.Anchored = true
		p.Character:PivotTo(CFrame.lookAt(Vector3.new(at.X, mark.Position.Y + 3.3, at.Z), Vector3.new(mark.Position.X, mark.Position.Y + 3.3, mark.Position.Z)))
		pcall(p.RequestStreamAroundAsync, p, at, 6)
		rf:InvokeClient(p, "floor", Vector3.new(at.X, mark.Position.Y + 3, at.Z))
		task.wait(0.8)
		root.Anchored = false
		Fight.refill(p)
	end
	-- Map 1 chưa đặt thùng, giá vũ khí: gắn tạm ở một sân boss đang trống (như chayDo9)
	local open
	for i = 1, 6 do open = open or moc["SanBoss" .. i] ~= Run.site and moc["SanBoss" .. i] or nil end
	for _, r in { { "Thung1", -30 }, { "GiaVuKhi1", 30 } } do
		local m = Instance.new("Part")
		m.Name, m.Anchored, m.Transparency, m.CanCollide, m.CanQuery = r[1], true, 1, false, false
		m.Size, m.CFrame = Vector3.one, open.CFrame * CFrame.new(r[2], 0, 0)
		m:SetAttribute("O", "thu" .. r[1])
		m.Parent = moc
	end
	require(script.Parent.KhamPha).start(Run.day)
	local rack = moc:FindFirstChild("GiaVuKhi1")
	stand(a, rack, 6, -2)
	stand(b, rack, 6, 2)
	task.wait(1)
	local n = { [a] = #st(a).pending, [b] = #st(b).pending }
	rf:InvokeClient(a, "press", rack.Name)
	check("giá vũ khí: người bấm trước được chọn", until_(function() return #st(a).pending == n[a] + 1 end, 3), #st(a).pending)
	check("người kia chưa mất phần", #st(b).pending == n[b] and world:FindFirstChild(rack.Name) ~= nil)
	rf:InvokeClient(b, "press", rack.Name)
	check("người kia cũng lấy được phần của mình", until_(function() return #st(b).pending == n[b] + 1 end, 3), #st(b).pending)
	rf:InvokeClient(a, "press", rack.Name)
	task.wait(1)
	check("bấm lần hai không được thêm", #st(a).pending == n[a] + 1, #st(a).pending)
	for _, p in { a, b } do
		table.clear(st(p).pending)
		Loot.sync(p)
	end
	-- đập thùng: 1 người đập, 2 máy cùng thấy vỡ
	local crate = moc:FindFirstChild("Thung1")
	stand(a, crate, 4, 0)
	stand(b, crate, 10, 0)
	rf:InvokeClient(b, "tins")
	for _ = 1, 3 do
		if not world:FindFirstChild(crate.Name) then break end
		t.rf:InvokeClient(a, "tap", "Danh")
		task.wait(0.9)
	end
	check("thùng vỡ", world:FindFirstChild(crate.Name) == nil)
	local _, fx = rf:InvokeClient(b, "tins")
	check("người đứng cạnh cũng thấy thùng vỡ", type(fx) == "table" and table.find(fx, "vo:thung") ~= nil, type(fx) == "table" and table.concat(fx, " ") or "nil")
	-- đồ dùng: của ai người đó giữ
	local function knives(p)
		for _, x in st(p).s.dung do if x.id == "dao" then return x.n end end
		return 0
	end
	local ha, hb = knives(a), knives(b)
	Loot.use(a, "dao", 3)
	Loot.sync(a)
	task.wait(0.5)
	check("đưa đồ cho 1 người thì người kia không có thêm", knives(a) == ha + 3 and knives(b) == hb, knives(a) .. " / " .. knives(b))
end
