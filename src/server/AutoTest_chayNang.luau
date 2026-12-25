-- Autotest đo tải: thời gian mỗi khung của server và client, số tin, cỡ gói, khối tạo / hủy, bộ nhớ qua nhiều trận.
-- Số in ra để so trước / sau. Mức PASS chỉ là hàng rào cho số ĐẾM (tin, khối, rò), thời gian đo trong Studio không đại diện cho điện thoại.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Stats = game:GetService("Stats")

return function(t)
	local check, until_, ask, Fight, Run, Mobs, Loot, p = t.check, t.until_, t.ask, t.Fight, t.Run, t.Mobs, t.Loot, t.p
	local Phep = require(script.Parent.PhepNhanVat)
	local hack = script.Parent:FindFirstChild("ChongHack")
	local ChongHack = hack and require(hack)
	local rf = Instance.new("RemoteFunction")
	rf.Name, rf.Parent = "DoTai", ReplicatedStorage
	local function client(name) return rf:InvokeClient(p, name) end
	check("vào ngày 1", until_(function() return Run.stage == "day" end, 12), Run.stage)
	task.wait(2)

	-- ===== đồng hồ: bọc hàm nhịp của từng phần =====
	local spent, depth = {}, false
	local function wrap(tbl, key, name)
		local old = tbl[key]
		if not old then return end
		tbl[key] = function(...)
			local t0 = os.clock()
			local r = table.pack(old(...))
			local e = spent[name]
			if depth and e then
				e[1] += os.clock() - t0
				e[2] = math.max(e[2], os.clock() - t0)
			end
			return table.unpack(r, 1, r.n)
		end
	end
	wrap(Fight, "step", "Fight")
	wrap(Run, "step", "Run")
	wrap(Mobs, "step", "Mobs")
	wrap(Phep, "step", "Phep")
	if ChongHack then wrap(ChongHack, "step", "ChongHack") end
	local born, gone = 0, 0
	workspace.DescendantAdded:Connect(function() born += depth and 1 or 0 end)
	workspace.DescendantRemoving:Connect(function() gone += depth and 1 or 0 end)
	local beats, slow, kb = 0, 0, {}
	RunService.Heartbeat:Connect(function(dt)
		if depth then
			beats += 1
			slow = math.max(slow, dt)
			table.insert(kb, { Stats.DataSendKbps, Stats.PhysicsSendKbps, Stats.HeartbeatTimeMs })
		end
	end)

	local out = {}
	-- đo trong lúc fn chạy
	local function measure(name, fn)
		for _, k in { "Fight", "Run", "Mobs", "Phep", "ChongHack" } do spent[k] = { 0, 0 } end
		beats, slow, born, gone = 0, 0, 0, 0
		table.clear(kb)
		client("start")
		depth = true
		local t0 = os.clock()
		fn()
		local secs = os.clock() - t0
		depth = false
		local c = client("stop")
		local n = client("count")
		local s = {}
		for k, e in spent do
			table.insert(s, ("%s %.3f (đỉnh %.2f)"):format(k, e[1] / math.max(1, beats) * 1000, e[2] * 1000))
		end
		table.sort(s)
		local avg = { 0, 0, 0 }
		for _, x in kb do for i = 1, 3 do avg[i] += x[i] / #kb end end
		local tin, msgs, bytes = {}, 0, 0
		for k, e in c.tin do
			table.insert(tin, { k, e[1] / secs, e[2] / secs })
			msgs += e[1] / secs
			bytes += e[2] / secs
		end
		table.sort(tin, function(a, b) return a[3] > b[3] end)
		local made, top = 0, {}
		for k, v in c.born do
			made += v
			table.insert(top, { k, v / secs * 60 })
		end
		table.sort(top, function(a, b) return a[2] > b[2] end)
		print(("[AUTOTEST] ĐO %s | %.0f giây | server ms/khung: %s | nhịp %.1f/giây, chậm nhất %.0f ms, HeartbeatTimeMs %.2f"):format(name, secs, table.concat(s, ", "), beats / secs, slow * 1000, avg[3]))
		print(("[AUTOTEST] ĐO %s | client hàm vẽ ms/khung: tb %.2f, 95%% dưới %.2f, đỉnh %.1f (%d khung, %.0f/giây)"):format(name, c.avg, c.p95, c.max, c.n, c.n / secs))
		local each = {}
		for k, v in c.spent do table.insert(each, { k, v / math.max(1, c.n) * 1000 }) end
		table.sort(each, function(x, y) return x[2] > y[2] end)
		for i, e in each do each[i] = ("%s %.3f"):format(e[1], e[2]) end
		print(("[AUTOTEST] ĐO %s |    từng phần ms/khung: %s"):format(name, table.concat(each, ", ")))
		if c.ab.tat and c.ab.bat then
			local x, y = c.ab.tat, c.ab.bat
			print(("[AUTOTEST] ĐO %s |    MobView vẽ đủ hết: %.0f khối/khung, %.3f ms | diễn thưa ngoài khung nhìn: %.0f khối/khung, %.3f ms"):format(name, x[3] / x[1], x[2] / x[1] * 1000, y[3] / y[1], y[2] / y[1] * 1000))
		end
		print(("[AUTOTEST] ĐO %s | tin %.0f/giây, %.1f KB/giây (Stats: dữ liệu %.1f, vật lý %.1f)"):format(name, msgs, bytes / 1024, avg[1], avg[2]))
		for i = 1, math.min(6, #tin) do print(("[AUTOTEST] ĐO %s |    %s: %.1f tin/giây, %.0f byte/giây"):format(name, tin[i][1], tin[i][2], tin[i][3])) end
		print(("[AUTOTEST] ĐO %s | mỗi phút: client tạo mới %.0f, lấy lại từ kho %.0f, gỡ ra %.0f; server tạo %.0f, hủy %.0f"):format(name, made / secs * 60, c.again / secs * 60, c.gone / secs * 60, born / secs * 60, gone / secs * 60))
		for i = 1, math.min(5, #top) do print(("[AUTOTEST] ĐO %s |    tạo trong %s: %.0f/phút"):format(name, top[i][1], top[i][2])) end
		print(("[AUTOTEST] ĐO %s | client: %d khối, %d vật trong workspace, %d vật giao diện, Lua %.1f MB"):format(name, n.parts, n.all, n.gui, n.lua / 1024))
		out[name] = { msgs = msgs, bytes = bytes, made = made / secs * 60, parts = n.parts, step = (spent.Fight[1] + spent.Run[1]) / math.max(1, beats) * 1000, hack = spent.ChongHack[1] / math.max(1, beats) * 1000 }
	end

	-- ===== ngày: chỗ đông quái nhất =====
	local function busiest()
		local best, most = nil, 0
		for _, a in Mobs.list() do
			local n = 0
			for _, b in Mobs.list() do
				if (a.x - b.x) ^ 2 + (a.z - b.z) ^ 2 < 90 ^ 2 then n += 1 end
			end
			if n > most then best, most = a, n end
		end
		return best, most
	end
	local alive = true
	task.spawn(function() -- không cho chết giữa lúc đo
		while alive do
			local d = (Fight.debug())[p]
			if d and not d.f.dead and d.f.hp < d.f.hpMax * 0.6 then d.f.hp = d.f.hpMax end
			task.wait(0.05)
		end
	end)
	local m, many = busiest()
	print(("[AUTOTEST] ĐO chỗ đông nhất: %d con trong 90 stud, cả map %d con"):format(many, (function() local n = 0 for _ in Mobs.list() do n += 1 end return n end)()))
	p.Character:PivotTo(CFrame.new(m.x, m.y + 3.2, m.z + 6))
	task.wait(1)
	measure("ngày, chỗ đông quái", function()
		for _ = 1, 5 do
			for _, x in Mobs.list() do x.hp = math.max(x.hp, x.maxHp * 0.6) end -- giữ cho đông
			ask("play", 4)
		end
	end)
	local d = Run.site.Position
	measure("ngày, chạy bộ", function()
		ask("walk", d + Vector3.new(0, 0, 60), 12)
	end)
	measure("ngày, chạy bộ quay lại", function() -- lần này quái đã dựng hình rồi
		ask("walk", Vector3.new(m.x, m.y, m.z), 12)
	end)

	-- ===== đêm =====
	local function boss(id: string, hp: number)
		Fight.start(nil, id)
		task.wait(1)
		local _, b = Fight.debug()
		b.hp = b.maxHp * hp -- cho vào pha sau: nhiều hiệu ứng nhất
		task.wait(6)
		local keep = true
		task.spawn(function()
			while keep do
				if b.hp < b.maxHp * 0.2 then b.hp = b.maxHp * hp end
				task.wait()
			end
		end)
		measure("đêm " .. id, function()
			for _ = 1, 4 do ask("play", 4) end
		end)
		keep = false
	end
	Run.toNight()
	until_(function() return Run.stage == "night" end, 5)
	boss("MeDamLay", 0.45)
	boss("NuHoangGuong", 0.45)

	-- ===== nhiều trận liền: có rò không =====
	local rows = {}
	for i = 1, 9 do
		Run.startMatch(i)
		task.wait(1)
		p.Character:PivotTo(CFrame.new(Run.site.Position + Vector3.new(0, 4, 60)))
		ask("play", 1.5)
		Run.toNight()
		until_(function() return Run.stage == "night" end, 5)
		task.wait(0.4)
		ask("play", 1.5)
		task.wait(1)
		local s = #workspace:GetDescendants()
		local c = client("count")
		table.insert(rows, { s = gcinfo() / 1024, all = s, cl = c.lua / 1024, call = c.all, gui = c.gui })
		print(("[AUTOTEST] ĐO trận %d | server Lua %.2f MB, %d vật | client Lua %.2f MB, %d vật, giao diện %d"):format(i, rows[i].s, s, rows[i].cl, c.all, c.gui))
	end
	alive = false
	local a, z = rows[4], rows[9]
	check("9 trận liền: vật trong server không tăng dần", z.all - a.all < 150, ("%d -> %d"):format(a.all, z.all))
	check("9 trận liền: vật ở client không tăng dần", z.call - a.call < 300, ("%d -> %d"):format(a.call, z.call))
	check("9 trận liền: giao diện không tăng dần", z.gui - a.gui < 40, ("%d -> %d"):format(a.gui, z.gui))
	check("9 trận liền: bộ nhớ Lua server không tăng dần", z.s - a.s < 3, ("%.2f -> %.2f MB"):format(a.s, z.s))
	for name, o in out do
		check(name .. ": dưới 60 KB/giây", o.bytes < 60 * 1024, ("%.1f"):format(o.bytes / 1024))
		check(name .. ": chống hack tốn dưới 0,3 ms/khung", o.hack < 0.3, ("%.3f"):format(o.hack))
	end
end
