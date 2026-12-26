-- Autotest map nạp dần: máy khách giữ bao nhiêu khối ở 12 chỗ, khung nào chậm và vì sao, xa thì cái gì còn. tools\autotest.ps1 -Phan chayNap -TimeoutSec 600
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local GIU = 4000 -- máy khách giữ nhiều nhất chừng này khối

return function(t)
	local check, until_, Run, Mobs, Fight, p = t.check, t.until_, t.Run, t.Mobs, t.Fight, t.p
	local BoCuc = require(script.Parent.BoCuc)
	require(script.Parent.CanhGac).NEAR = 0
	local rf = Instance.new("RemoteFunction")
	rf.Name, rf.Parent = "ThuNap", ReplicatedStorage
	local function tay(...) return rf:InvokeClient(p, ...) end
	local late, serverSlow, phase = {}, {}, "mở máy"
	game:GetService("RunService").Heartbeat:Connect(function(dt)
		if dt > 0.1 then table.insert(serverSlow, ("%s %.0f ms"):format(phase, dt * 1000)) end
	end)
	local function step(name)
		for _, s in tay("phase", name) do table.insert(late, s) end
		phase = name
	end
	check("vào ngày 1", until_(function() return Run.stage == "day" end, 40), Run.stage)
	local heavy = {}
	for _, m in script.Parent:GetChildren() do
		if m:IsA("ModuleScript") and not m.Name:match("^AutoTest") then
			local ok, mod = pcall(require, m)
			for name, fn in ok and type(mod) == "table" and mod or {} do
				if type(fn) == "function" and not table.isfrozen(mod) then
					mod[name] = function(...)
						local t0 = os.clock()
						local out = table.pack(fn(...))
						local ms = (os.clock() - t0) * 1000
						if ms > 25 then table.insert(heavy, ("%s.%s %.0f"):format(m.Name, name, ms)) end
						return table.unpack(out, 1, out.n)
					end
				end
			end
		end
	end
	tay("wrap")
	step("vào trận mới (chia nhịp)")
	Run.stage, Run.skipLobby = "wait", true -- để Run.step tự vào trận như lúc chơi thật
	until_(function() return Run.stage == "day" end, 10)
	task.wait(4)
	print("[AUTOTEST] hàm nặng máy khách lúc vào trận: " .. table.concat(tay("heavy"), ", "))
	print("[AUTOTEST] hàm nặng lúc vào trận: " .. table.concat(heavy, ", "))
	table.clear(heavy)
	local moc, mid = workspace.BanDo.Moc, workspace.BanDo.Moc.TamBanDo.Position
	local function show(name)
		local k = tay("count")
		print(("[AUTOTEST] giữ %d ở %s: %s"):format(k.n, name, k.by))
		return k.n
	end
	local top, where = show("xuất phát"), "xuất phát"
	local spots = { { "giữa lâu đài", mid + Vector3.new(0, 0, 60) } }
	for i = 1, 6 do table.insert(spots, { "sân boss " .. i, moc["SanBoss" .. i].Position }) end
	for _, o in BoCuc.plan.o do
		if o.loai == "PhaoDai" or o.loai == "ThiTran" or o.loai == "NhaThoLon" or o.loai == "HamMo" then
			table.insert(spots, { o.loai .. " " .. o.id, mid + Vector3.new(o.x + 66, 0, o.z) })
		end
	end
	for _, s in spots do
		step("dời tới " .. s[1])
		pcall(p.RequestStreamAroundAsync, p, s[2], 6)
		p.Character:PivotTo(CFrame.new(s[2] + Vector3.new(0, 6, 0)))
		task.wait(2.5)
		Mobs.clear()
		Fight.refill(p)
		local n = show(s[1])
		if n > top then top, where = n, s[1] end
	end
	check(("máy khách giữ dưới %d khối ở mọi chỗ"):format(GIU), top < GIU, ("nhiều nhất %d ở %s"):format(top, where))
	-- chạy bộ đường dài, khối tới dần
	for _, r in { { 1, 3 }, { 7, 5 } } do
		local a, b = moc["XuatPhat" .. r[1]].Position, moc["SanBoss" .. r[2]].Position
		step("dời tới XuatPhat" .. r[1])
		pcall(p.RequestStreamAroundAsync, p, a, 6)
		p.Character:PivotTo(CFrame.new(a + Vector3.new(0, 4, 0)))
		task.wait(2)
		local path = game:GetService("PathfindingService"):CreatePath({ AgentRadius = 1.8, AgentHeight = 5, AgentCanJump = true, WaypointSpacing = 12 })
		pcall(path.ComputeAsync, path, a + Vector3.new(0, 0.5, 0), b + Vector3.new(0, 0.5, 0))
		local list = {}
		for _, w in path:GetWaypoints() do table.insert(list, w.Position) end
		task.wait(1)
		step("chạy bộ")
		local secs = tay("run", list, 70)
		local k = tay("count")
		print(("[AUTOTEST] chạy bộ %.0f giây, %d khung, khung lâu nhất %.0f ms, tới nơi giữ %d"):format(secs, k.frames, k.worst * 1000, k.n))
	end
	step("xong")
	print("[AUTOTEST] hàm nặng lúc đi: " .. table.concat(heavy, ", "))
	local walk = 0
	for _, s in late do if s:match("^chạy bộ") then walk += 1 end end
	print("[AUTOTEST] khung chậm máy khách: " .. #late .. " | " .. table.concat(late, " | "))
	print("[AUTOTEST] khung chậm server: " .. #serverSlow .. " | " .. table.concat(serverSlow, " | "))
	check("chạy bộ không khựng quá 0,1 giây", walk == 0, walk)
	local start = 0
	for _, s in late do if s:match("^vào trận mới") then start += 1 end end
	check("vào trận không khựng quá 0,1 giây", start == 0, start)
	-- vào thẳng giữa trận, chưa từng thấy sảnh, rồi mới về sảnh: ở xa thì không giữ sảnh, về tới thì đủ hình đủ chữ
	local far = tay("lobby")
	check("đang ở map thì không giữ sảnh", far.n == 0, far.n)
	Run.toLobby()
	task.wait(1)
	local soon = tay("lobby")
	check("về sảnh: không rơi khỏi sàn", soon.y > 0 and soon.y < 8, soon.y)
	task.wait(3)
	local k = tay("lobby")
	check("về sảnh: đủ hình, đủ biển, đủ chữ", k.n > 400 and k.signs == 5 and k.bad == "", ("%d khối (sau 1 giây %d), %d biển, %s"):format(k.n, soon.n, k.signs, k.bad))
end
