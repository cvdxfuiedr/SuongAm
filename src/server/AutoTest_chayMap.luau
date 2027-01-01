-- Autotest đi lại trên Map 1: bố cục dựng đúng, chạy bứt, trèo gờ, đi bộ vào thành / sân duyệt binh / tháp / mỏ, bản đồ, dấu, sương, map nạp dần.
-- Mốc, chỗ đứng, cả trận: xem chayM1.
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
	params.FilterDescendantsInstances = require(Shared.MatDat).list()
	params.RespectCanCollide = true
	-- from: dò sàn từ độ cao này xuống (đúng chỗ x, z). Bỏ trống: chỗ trống gần đó nhất
	local function put(x, z, from)
		local hit = from and workspace:Raycast(Vector3.new(x, from, z), Vector3.new(0, -400, 0), params)
		local spot = hit and hit.Position or require(script.Parent.DatDung).gan(x, z) or Vector3.new(x, 0, z)
		workspace:SetAttribute("ViecTest", "nhảy cóc") -- bài test ném người qua đầu kia map: cả nghìn khối tới trong một khung, đi bộ không gặp
		task.wait(0.1)
		pcall(p.RequestStreamAroundAsync, p, spot, 6)
		p.Character:PivotTo(CFrame.new(spot + Vector3.new(0, 3.2, 0)))
		task.wait(0.7)
		workspace:SetAttribute("ViecTest", "chơi")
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
	print("[AUTOTEST] server giữ " .. n .. " khối")
	check("bố cục dựng theo seed của trận", workspace:GetAttribute("BoCuc") == Run.seed and BoCuc.plan.seed == Run.seed, Run.seed)
	check("bắt đầu đúng chỗ của bố cục", flat(at(), moc["XuatPhat" .. BoCuc.plan.xuatPhat.i].Position) < 30, flat(at(), moc["XuatPhat" .. BoCuc.plan.xuatPhat.i].Position))
	check("sân boss đêm 1 theo bố cục", flat(Run.site.Position, c + Vector3.new(BoCuc.plan.sanBoss[1].x, 0, BoCuc.plan.sanBoss[1].z)) < 1, Run.site.Name)
	local k = tay("count")
	check("máy người chơi chỉ nạp một phần map", k.parts < n * 0.75, ("%d / %d khối, %.0f khung/giây"):format(k.parts, n, k.fps))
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

	local Canh = require(script.Parent.CanhGac) -- quái canh địa điểm: tắt lúc đo đi lại
	Canh.NEAR = 0
	Mobs.clear()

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

	-- ===== đi bộ thật tới các chỗ chính =====
	for _, r in {
		{ "cổng nam -> Phố Dưới", 0, 640, "Trai19" }, { "tường vỡ phía đông -> sân duyệt binh", 640, -14, "BossNho2" }, { "đường nam -> nền tháp", 0, 300, "Trai23" },
		{ "đường -> đáy mỏ đá", 925, -480, "BossNho4" }, { "đường -> gò giá treo", -885, -290, "BossNho5" }, { "đường -> trại vây", -800, 640, "BossNho6" },
	} do
		put(r[2], r[3])
		Mobs.clear()
		Fight.refill(p)
		local to = moc[r[4]].Position
		local e = go(to, flat(at(), to) / 28 * 2.5 + 8)
		check("đi bộ " .. r[1], e.left < 14, ("%s còn %.0f, %.0f giây, y %.0f, điểm %s/%s %s"):format(e.found, e.left, e.secs, e.y, tostring(e.at), tostring(e.of), said()))
	end
	-- nóc tháp: đường lên có thang, gờ phải trèo nên chỉ dò đường, không đi thật
	do
		local path = game:GetService("PathfindingService"):CreatePath({ AgentRadius = 1.6, AgentHeight = 5, AgentCanJump = true, AgentCanClimb = true })
		local ok = pcall(path.ComputeAsync, path, moc.Trai23.Position + Vector3.yAxis, moc.BossNho1.Position + Vector3.yAxis)
		print("[AUTOTEST] dò đường nền tháp -> nóc tháp: " .. (ok and path.Status.Name or "lỗi"))
	end
	k = tay("count")
	print(("[AUTOTEST] sau khi đi nhiều nơi: máy khách %d khối, %.0f khung/giây, %d khung trên 0,1 giây: %s"):format(k.parts, k.fps, k.slow, k.why))
	local lag = 0
	for w in k.why:gmatch("chơi %d+ ms") do lag += 1 end
	check("đi khắp map không khựng quá 0,1 giây (trừ lúc bài test chụp cảnh, dò đường, nhảy cóc)", lag == 0, lag)
	local hop = 0
	for ms in k.why:gmatch("nhảy cóc (%d+) ms") do hop = math.max(hop, tonumber(ms) :: number) end
	check("nhảy cóc qua đầu kia map: khựng không quá 0,2 giây", hop <= 200, hop .. " ms")

	-- ===== bản đồ, dấu =====
	do
		local m = tay("map", true)
		check("mở bản đồ to, biểu tượng theo bố cục", m.zoomed and m.seed == Run.seed and m.icons > 35 and (m.kinds.BossMap or 0) == 0 and m.kinds.BossNho == 6 and m.kinds.LoRen == 1, m.icons)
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
