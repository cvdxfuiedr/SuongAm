-- Autotest map lớn: bố cục dựng đúng, chạy bứt, cột gió, dây gió, trèo gờ, vực, đi bộ vào lâu đài / hầm / nóc, bản đồ, dấu, sương, map nạp dần.
-- tools\autotest.ps1 -Phan chayMap   (thêm -Chup để có hình)
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local LogService = game:GetService("LogService")
local Shared = ReplicatedStorage.Shared
local M = require(Shared.DiChuyenLogic)
local B = require(Shared.BoCucLogic)
local R = require(Shared.RunConfig)

return function(t)
	local check, until_, ask, Fight, Run, Mobs, p = t.check, t.until_, t.ask, t.Fight, t.Run, t.Mobs, t.p
	local ChongHack, Fog, BoCuc = require(script.Parent.ChongHack), require(script.Parent.Fog), require(script.Parent.BoCuc)
	local rf = Instance.new("RemoteFunction")
	rf.Name, rf.Parent = "ThuMap", ReplicatedStorage
	local function tay(...) return rf:InvokeClient(p, ...) end
	local errors = {}
	LogService.MessageOut:Connect(function(msg, kind)
		if kind == Enum.MessageType.MessageError then table.insert(errors, msg) end
	end)
	local function chup(name)
		workspace:SetAttribute("ViecTest", "chụp cảnh")
		t.shot(name) -- xem bằng: node tools/xem-canh.mjs chayMap
		task.wait(0.3)
		workspace:SetAttribute("ViecTest", "chơi")
	end
	if not until_(function() return Run.stage == "day" end, 15) then
		for _ = 1, 8 do
			local d = (Fight.debug())[p]
			local r = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
			print(("[AUTOTEST] chưa vào trận: %s, nhân vật %s, thân %s, theo dõi %s"):format(Run.stage, tostring(p.Character), tostring(r and r.Position), tostring(d and d.root and d.root.Position)))
			task.wait(1)
		end
		for _, m in LogService:GetLogHistory() do
			if m.messageType == Enum.MessageType.MessageError then print("[AUTOTEST] lỗi: " .. m.message) end
		end
	end
	check("vào ngày 1", until_(function() return Run.stage == "day" end, 30), Run.stage)
	task.wait(2)
	local moc = workspace.BanDo.Moc
	local c = moc.TamBanDo.Position
	local function me() return (Fight.debug())[p] end
	local function at() return me().root.Position end
	local function flat(a, b) return ((a - b) * Vector3.new(1, 0, 1)).Magnitude end
	local pulls, why = 0, {}
	ChongHack.onPull = function(_, w)
		pulls += 1
		why[w] = (why[w] or 0) + 1
	end
	local function said()
		local out = {}
		for k, v in why do table.insert(out, k .. " x" .. v) end
		pulls = 0
		table.clear(why)
		return table.concat(out, ", ")
	end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = { workspace.BanDo, workspace.SanDau }
	params.RespectCanCollide = true
	local function put(x, z, from)
		pcall(p.RequestStreamAroundAsync, p, Vector3.new(x, 5, z), 6)
		local hit = workspace:Raycast(Vector3.new(x, from or 200, z), Vector3.new(0, -400, 0), params)
		p.Character:PivotTo(CFrame.new(x, (hit and hit.Position.Y or 0) + 3.2, z))
		task.wait(0.7)
		said()
	end
	-- đường đi do server dò (server có đủ map), máy khách bước theo
	local function go(to, secs)
		local path = game:GetService("PathfindingService"):CreatePath({ AgentRadius = 1.6, AgentHeight = 5, AgentCanJump = true, WaypointSpacing = 8 })
		workspace:SetAttribute("ViecTest", "dò đường")
		local ok, e = pcall(path.ComputeAsync, path, at() - Vector3.new(0, 2.5, 0), to)
		task.wait(0.3)
		workspace:SetAttribute("ViecTest", "chơi")
		local list = {}
		for _, w in ok and path:GetWaypoints() or {} do table.insert(list, w.Position) end
		if #list == 0 then return { found = ok and path.Status.Name or e, left = (at() - to).Magnitude, secs = 0, y = at().Y } end
		local r = tay("follow", list, secs)
		r.found, r.left = path.Status.Name, (at() - Vector3.new(0, 3, 0) - to).Magnitude
		return r
	end

	-- ===== bố cục =====
	local n = 0
	for _, d in workspace:GetDescendants() do if d:IsA("BasePart") then n += 1 end end
	local ai = {}
	for _, f in { workspace, workspace.BanDo } do
		for _, m in f:GetChildren() do
			local q = 0
			for _, d in m:GetDescendants() do if d:IsA("BasePart") then q += 1 end end
			if q > 60 and m ~= workspace.BanDo then table.insert(ai, m.Name .. " " .. q) end
		end
	end
	print("[AUTOTEST] khối theo nhóm: " .. table.concat(ai, ", "))
	check("server khoảng 14.000 khối", n < 14500, n)
	check("bố cục dựng theo seed của trận", workspace:GetAttribute("BoCuc") == Run.seed and BoCuc.plan.seed == Run.seed and #workspace.BanDo.CongTrinh:GetChildren() == #BoCuc.plan.o - 1, #workspace.BanDo.CongTrinh:GetChildren())
	check("bắt đầu đúng chỗ của bố cục", flat(at(), moc["XuatPhat" .. BoCuc.plan.xuatPhat.i].Position) < 30, flat(at(), moc["XuatPhat" .. BoCuc.plan.xuatPhat.i].Position))
	check("sân boss đêm 1 theo bố cục", flat(Run.site.Position, c + Vector3.new(BoCuc.plan.sanBoss[1].x, 0, BoCuc.plan.sanBoss[1].z)) < 1, Run.site.Name)
	local k = tay("count")
	check("máy người chơi chỉ nạp một phần map", k.parts < 4000, ("%d / %d khối, %.0f khung/giây"):format(k.parts, n, k.fps))
	chup("1-xuat-phat")
	Mobs.clear()
	Fight.refill(p)

	-- ===== chạy bứt =====
	do
		local s = at()
		local dir = flat(c, s) > 1 and ((c - s) * Vector3.new(1, 0, 1)).Unit or Vector3.xAxis
		task.spawn(ask, "tap", "Ne", 3.2)
		local r = tay("push", dir, 3)
		check("giữ nút né ngoài giao tranh: chạy bứt khoảng 40, tốn thể lực", r.top > 36 and r.top < 44 * 1.2 and me().f.stamina < 95, ("%.0f stud/giây, thể lực %.0f"):format(r.top, me().f.stamina))
		check("chạy bứt không bị kéo", pulls == 0, said())
	end

	-- ===== cột gió =====
	local Canh = require(script.Parent.CanhGac) -- quái canh địa điểm: tắt lúc đo đi lại
	local near = Canh.NEAR
	Canh.NEAR = 0
	local fell = 0 -- cột cạnh vực: lượn xong rơi xuống vực là đúng, khỏi tính máu
	require(script.Parent.DiChuyenMap).onFall = function() fell += 1 end
	local bad, info = {}, {}
	for i, w in B.COT_GIO do
		local m = moc["CotGio" .. i].Position
		local dir = -Vector3.new(w[1], 0, w[2]).Unit
		put(m.X - dir.X * 9, m.Z - dir.Z * 9, 12)
		Mobs.clear() -- khỏi bị quái đánh lẫn vào máu
		Fight.refill(p)
		local r = tay("push", dir, 1.5)
		local lift = r.high
		fell = 0
		r = tay("push", dir, 4.2)
		table.insert(info, ("%d: lên %.0f, tới y %.0f"):format(i, lift, r.pos.Y))
		if lift < 45 or not (r.kinds:find("gio") or lift > 45) or pulls > 0 then table.insert(bad, i .. " " .. said()) end
		if i <= 2 and r.pos.Y < 18 and Vector3.new(r.pos.X - c.X, 0, r.pos.Z - c.Z).Magnitude > 170 then table.insert(bad, i .. " không lên được tường lâu đài") end
		if me().f.hp < me().f.hpMax and fell == 0 then table.insert(bad, i .. " mất " .. me().f.hpMax - me().f.hp .. " máu") end
		said()
	end
	print("[AUTOTEST] cột gió " .. table.concat(info, " | "))
	check("12 cột gió: hất lên, lượn, không bị kéo, không mất máu", #bad == 0, table.concat(bad, "; "))

	-- ===== dây gió =====
	bad, info = {}, {}
	for i = 1, #B.DAY_GIO do
		for _, side in { "a", "b" } do
			local from, to = moc[`DayGio{i}{side}`].Position, moc[`DayGio{i}{side == "a" and "b" or "a"}`].Position
			put(from.X, from.Z, 12)
			local t0 = os.clock()
			tay("push", Vector3.zero, 1.2)
			local far = flat(from, to)
			until_(function() return flat(at(), to) < 14 and at().Y < 14 end, far / M.DAY.speed + 4)
			local gap = flat(at(), to)
			table.insert(info, ("%d%s %.0f stud %.1f giây"):format(i, side, far, os.clock() - t0))
			if gap > 16 or pulls > 0 then table.insert(bad, ("%d%s cách %.0f %s"):format(i, side, gap, said())) end
			said()
		end
	end
	print("[AUTOTEST] dây gió " .. table.concat(info, " | "))
	check("6 dây gió, cả hai chiều: tới nơi, không bị kéo", #bad == 0, table.concat(bad, "; "))

	-- ===== trèo gờ =====
	do
		local s = moc.SanBoss6.Position
		local function block(high)
			local b = Instance.new("Part")
			b.Anchored, b.Size, b.CFrame = true, Vector3.new(30, high, 60), CFrame.new(s.X, s.Y + high / 2, s.Z - 44)
			b.Parent = workspace.BanDo
			return b
		end
		for _, high in { 6, 9, 12, 16 } do
			local b = block(high)
			put(s.X, s.Z - 8, 12)
			local r = tay("push", Vector3.new(0, 0, -1), 1.6, true)
			local up = at().Y > s.Y + high
			check(high <= 12 and `trèo gờ {high} stud` or `gờ {high} stud thì không trèo được`, up == (high <= 12) and pulls == 0, ("y %.1f, %s %s"):format(r.pos.Y - s.Y, r.kinds, said()))
			b:Destroy()
		end
	end

	-- ===== vực =====
	do
		local v = B.VUC[1]
		put(c.X + v[1] + 60, c.Z + v[4] + 14, 12)
		Fight.refill(p)
		local hp = me().f.hp
		local r = tay("push", Vector3.new(0, 0, -1), 1.5) -- ngắn thôi, kẻo về mép rồi lại lao xuống
		until_(function() return at().Y > -5 end, 4)
		task.wait(0.6)
		local lost = hp - me().f.hp
		check("rơi vực: về mép, mất chút máu, không chết", r.low < -8 and at().Y > -2 and not me().f.dead and lost > 0 and lost <= math.ceil(me().f.hpMax * 0.15) + 1, ("y %.0f (thấp nhất %.0f), mất %d %s"):format(at().Y, r.low, lost, said()))
		Fight.refill(p)
	end

	Canh.NEAR = near
	-- ===== lâu đài đi bộ thật =====
	do
		local castle = {}
		for _, m in BoCuc.marks("LD") do
			local key = m.Name:match("^%a+") .. (m:GetAttribute("Khu") or "")
			castle[key] = castle[key] or m
		end
		for _, g in { { "cổng nam", 0, 196 }, { "cổng tây", -196, -40 }, { "cửa bắc", 60, -196 }, { "tường sập đông", 196, 42 } } do
			put(c.X + g[2], c.Z + g[3], 14)
			local r = go(c + Vector3.new(0, 0, 60), 25)
			check("vào sân lâu đài từ " .. g[1], r.left < 9, ("%s còn %.0f, %.0f giây, %s"):format(r.found, r.left, r.secs, said()))
			Fight.refill(p)
		end
		chup("2-san-lau-dai")
		for _, e in { { "BossNhoham", "hầm" }, { "BossNhonoc", "nóc" } } do
			local m = castle[e[1]]
			put(c.X, c.Z + 60, 14)
			local r = go(m.Position, 60)
			check("đi bộ từ sân tới boss " .. e[2], r.left < 12, ("%s còn %.0f, %.0f giây, y %.0f, điểm %s/%s %s"):format(r.found, r.left, r.secs, r.y, tostring(r.at), tostring(r.of), said()))
			chup("3-" .. (e[1]:sub(8)))
		end
	end

	-- ===== vào vài công trình lớn =====
	for _, o in BoCuc.plan.o do
		if ({ PheTich = true, HamMo = true, NhaThoLon = true })[o.loai] and not why["_" .. o.loai] then
			local boss
			for _, m in BoCuc.marks(o.id) do boss = m.Name:match("^BossNho") and m or boss end
			local out = c + Vector3.new(o.x, 0, o.z)
			local side = Vector3.new(-o.x, 0, -o.z).Unit
			put(out.X + side.X * 74, out.Z + side.Z * 74, 14)
			if boss then
				local r = go(boss.Position, 30)
				if r.found == "NoPath" then -- dò từng nấc xem kẹt ở đâu
					local cf, says = CFrame.new(out) * CFrame.Angles(0, math.rad(o.yaw or 0), 0), {}
					for z = 40, -20, -4 do
						local w = (cf * CFrame.new(0, 0, z)).Position
						local hit = workspace:Raycast(w + Vector3.new(0, 3, 0), Vector3.new(0, -40, 0))
						local path = game:GetService("PathfindingService"):CreatePath({ AgentRadius = 1.6, AgentHeight = 5, AgentCanJump = true })
						pcall(path.ComputeAsync, path, at() - Vector3.new(0, 2.5, 0), hit and hit.Position or w)
						table.insert(says, ("%d:%s %.0f %s"):format(z, hit and hit.Instance.Name or "-", hit and hit.Position.Y or 0, path.Status == Enum.PathStatus.Success and "tới" or "x"))
					end
					print("[AUTOTEST] dò " .. o.id .. " " .. table.concat(says, " | "))
				end
				check(("đi bộ vào %s %s tới boss"):format(o.loai, o.id), r.left < 12, ("%s còn %.0f, %.0f giây, y %.0f %s"):format(r.found, r.left, r.secs, r.y, said()))
			end
		end
	end
	k = tay("count")
	print(("[AUTOTEST] sau khi đi nhiều nơi: máy khách %d khối, %.0f khung/giây, %d khung trên 0,1 giây: %s"):format(k.parts, k.fps, k.slow, k.why))
	local lag = 0
	for w in k.why:gmatch("chơi %d+ ms") do lag += 1 end
	check("đi khắp map không khựng quá 0,1 giây (trừ lúc bài test chụp cảnh, dò đường)", lag == 0, lag)

	-- ===== bản đồ, dấu =====
	do
		local m = tay("map", true)
		check("mở bản đồ to, biểu tượng theo bố cục", m.zoomed and m.seed == Run.seed and m.icons > 35 and (m.kinds.BossMap or 0) == 0 and m.kinds.LauDai == 1, m.icons)
		chup("4-ban-do")
		local to = c + Vector3.new(300, 0, -420)
		tay("tap", to)
		check("chạm bản đồ thì cắm dấu", until_(function() local d = p:GetAttribute("Dau") return d and flat(d, to) < 6 end, 2), p:GetAttribute("Dau"))
		tay("map", false)
		task.wait(0.4)
		check("có mũi tên hoặc biển chỉ tới dấu", (tay("flags")[1] or ""):find("true") ~= nil, tay("flags")[1])
		tay("map", true)
		tay("tap", p:GetAttribute("Dau") - Vector3.new(0, 0, 8 / tay("map", true).s))
		check("chạm lại đúng dấu thì nhổ", until_(function() return p:GetAttribute("Dau") == nil end, 2))
		tay("map", false)
		BoCuc.setState("LD", "xong")
		BoCuc.reveal(BoCuc.plan.khoBau[1].o)
		task.wait(0.8)
		m = tay("map", true)
		check("đọc bản đồ pháo đài: kho báu và bọ hiện ra", (m.kinds.KhoBau or 0) >= 1 and (m.kinds.Bo or 0) >= 1)
		tay("map", false)
		for _, z in { { 667, 317 }, { 568, 262 }, { 844, 332 } } do
			for _, code in { "vi", "en" } do
				local e = tay("phone", z[1], z[2], code)
				check(("bản đồ trên điện thoại %dx%d %s"):format(z[1], z[2], code), e == "", e)
			end
		end
		tay("size", 568, 262)
		tay("map", true)
		chup("5-dien-thoai-nho")
		tay("map", false)
		tay("size", 844, 332)
		tay("map", true)
		chup("5-dien-thoai-to")
		tay("map", false)
		tay("size")
	end

	-- ===== sương =====
	do
		Fight.refill(p)
		Run.startAt = Fight.clock() - R.DAY[3].till - 5
		Fog.start(Run.plan, Run.startAt)
		task.wait(0.5)
		local s = Fog.state(Fight.clock())
		check("vòng 1 thu xong đúng cỡ", math.abs(s.r - R.R1) < 3, ("%.0f %s"):format(s.r, s.stage))
		local dir = Vector3.new(c.X - s.x, 0, c.Z - s.z)
		dir = dir.Magnitude > 1 and dir.Unit or Vector3.xAxis
		put(s.x + dir.X * (s.r - 50), s.z + dir.Z * (s.r - 50))
		chup("6-mep-suong")
		put(s.x + dir.X * (s.r + 60), s.z + dir.Z * (s.r + 60))
		Mobs.clear()
		Fight.refill(p)
		local h0 = me().f.hp
		task.wait(4)
		local lost = h0 - me().f.hp
		check("đứng trong sương: mới vào chỉ mất chừng 0,5% mỗi giây", lost >= 3 and lost <= 12, ("mất %d, ngoài vòng %.0f stud, chặng %s, y %.0f, gục %s"):format(lost, flat(at(), Vector3.new(s.x, 0, s.z)) - s.r, Run.stage, at().Y, tostring(me().f.dead)))
	end
	check("cả bài: server không có lỗi nào", #errors == 0, errors[1])
	ChongHack.onPull = nil
end
