-- Autotest Map 1: đủ mốc, mốc đứng trên đất thật, chỗ xuất phát đứng được, sân boss trống, trại thả quái được, lọt map thì được kéo về,
-- rồi đi trọn một trận: ngày 1 -> đêm 1 -> ngày 2 -> đêm 2 -> trại -> đêm 3 -> tổng kết (giờ trong ngày thì tua, sương vẫn chạy đúng tốc độ thật).
-- Chạy: tools\autotest.ps1 -Phan chayM1 -TimeoutSec 600.  chayM1do: chỉ đo mốc, không đánh trận.
local LogService = game:GetService("LogService")
local Shared = game:GetService("ReplicatedStorage").Shared
local BM = require(Shared.BossMapLogic)
local B = require(Shared.BoCucLogic)
local BossConfig = require(Shared.BossConfig)
local D = require(Shared.Map1Data)
local FogLogic = require(Shared.FogLogic)
local L = require(Shared.MobLogic)
local MatDat = require(Shared.MatDat)
local Night = require(Shared.NightConfig)
local R = require(Shared.RunConfig)
local S = require(Shared.SuKienLogic)

return function(t)
	local check, until_, ask, Fight, Run, Mobs, Loot, p = t.check, t.until_, t.ask, t.Fight, t.Run, t.Mobs, t.Loot, t.p
	local CanhGac, ChongHack, Dat, DiaDiem, Fog = require(script.Parent.CanhGac), require(script.Parent.ChongHack), require(script.Parent.DatDung), require(script.Parent.DiaDiem), require(script.Parent.Fog)
	local Di = require(script.Parent.DiChuyenMap)
	local short = game:GetService("ServerStorage").AutoTestRequest:GetAttribute("Phan") == "chayM1do"
	local errors = {}
	LogService.MessageOut:Connect(function(msg, kind)
		if kind == Enum.MessageType.MessageError then
			table.insert(errors, msg)
		end
	end)
	local function note(...)
		print("[AUTOTEST] " .. string.format(...))
	end
	local function join(list, n: number?)
		return #list .. (#list > 0 and ": " .. table.concat(list, "; ", 1, math.min(#list, n or 10)) or "")
	end
	local function me() return (Fight.debug())[p] end
	local function boss() local _, b = Fight.debug() return b end
	local function stage(name: string, secs: number): boolean
		return until_(function() return Run.stage == name end, secs)
	end

	check("vào ngày 1", stage("day", 70), Run.stage)
	task.wait(3)
	local moc = workspace.BanDo.Moc
	local list = MatDat.list()
	local solid, box = RaycastParams.new(), OverlapParams.new()
	solid.FilterType, box.FilterType = Enum.RaycastFilterType.Include, Enum.RaycastFilterType.Include
	solid.FilterDescendantsInstances, box.FilterDescendantsInstances = list, list
	solid.RespectCanCollide, box.RespectCanCollide, solid.IgnoreWater = true, true, true
	local function floorAt(x: number, y: number, z: number, up: number?): number?
		local hit = workspace:Raycast(Vector3.new(x, y + (up or 5), z), Vector3.new(0, -40, 0), solid)
		return hit and hit.Position.Y
	end
	-- khối vướng trong hộp đứng trên sàn y
	local function stuck(x: number, y: number, z: number, wide: number, high: number): string?
		local hits = workspace:GetPartBoundsInBox(CFrame.new(x, y + high / 2 + 0.6, z), Vector3.new(wide, high, wide), box)
		return hits[1] and hits[1].Name or nil
	end
	local function put(x: number, y: number, z: number)
		local at = Vector3.new(x, y + 3.2, z)
		pcall(p.RequestStreamAroundAsync, p, at, 6)
		ChongHack.place(p, CFrame.new(at))
		local root = p.Character.HumanoidRootPart
		root.Anchored = true -- giữ tới khi máy khách có nền dưới chân
		task.wait(1.2)
		root.Anchored = false
		task.wait(0.3)
		Fight.refill(p)
	end

	-- ===== mốc =====
	do
		local miss, off, tight = {}, {}, {}
		local want = { SanBoss = 6, XuatPhat = 6, Trai = 37, BossNho = 6, Ruong = 64, LaiBuon = 8, TruChuong = 20, LoRen = 1 }
		for kind, n in want do
			for i = 1, n do
				if not moc:FindFirstChild(kind .. i) then
					table.insert(miss, kind .. i)
				end
			end
		end
		local lit = 0
		for i = 1, 7 do lit += moc:FindFirstChild("NhaNguyen" .. i) and 1 or 0 end
		if lit ~= B.NHA_NGUYEN then table.insert(miss, "nhà nguyện " .. lit) end
		check("đủ mốc: 6 sân, 6 chỗ xuất phát, 37 trại, 6 boss nhỏ, 64 rương, 8 lái buôn, 20 trụ chuông, 4 nhà nguyện, 1 lò rèn", #miss == 0 and moc:FindFirstChild("TamBanDo") ~= nil, join(miss))
		local need = { Trai = 6, BossNho = 9, BossMap = 12, XuatPhat = 8, SanBoss = 30, Ruong = 1.6 } -- bề rộng phải trống ngay tại mốc
		local n = 0
		for _, m in moc:GetChildren() do
			local kind, at = m.Name:gsub("%d+$", ""), m.Position
			if kind == "TamBanDo" or kind == "LaiBuon" or kind == "NhaNguyen" or kind == "LoRen" or kind == "TruChuong" then
				continue -- nằm giữa công trình dựng sẵn, xem phần dưới
			end
			n += 1
			local y = floorAt(at.X, at.Y, at.Z, 4)
			if not y or math.abs(y - at.Y) > 2.6 then
				table.insert(off, ("%s (%.0f, %.0f) lệch %s"):format(m.Name, at.X, at.Z, y and ("%.1f"):format(y - at.Y) or "không có đất"))
			elseif stuck(at.X, y, at.Z, need[kind] or 4, 5) then
				table.insert(tight, ("%s (%.0f, %.0f) vướng %s"):format(m.Name, at.X, at.Z, stuck(at.X, y, at.Z, need[kind] or 4, 5) :: string))
			end
		end
		check("mốc nào cũng đứng trên đất thật, không chìm không lơ lửng", #off == 0, n .. " mốc. " .. join(off))
		check("không mốc nào kẹt trong tường", #tight == 0, join(tight))

		-- đồ để bấm: đứng được trong tầm bấm, chân ở đúng tầng
		local far = {}
		local function reach(name: string, neo: BasePart, range: number)
			local q = neo.Position
			for r = 0, range - 1.5, 1.5 do
				for i = 1, r == 0 and 1 or 12 do
					local a = i / 12 * math.pi * 2
					local x, z = q.X + math.cos(a) * r, q.Z + math.sin(a) * r
					local y = floorAt(x, q.Y - 3, z, 3)
					if y and math.abs(y - (q.Y - 3)) < 3.5 and not stuck(x, y, z, 2.4, 5) then
						return
					end
				end
			end
			table.insert(far, ("%s (%.0f, %.0f, %.0f)"):format(name, q.X, q.Y, q.Z))
		end
		local count = 0
		for _, root in { workspace.DoTranDau, workspace.DiaDiem, workspace.DiaDiem.KhamPha } do
			for _, m in root:GetChildren() do
				local neo = m:IsA("Model") and m:FindFirstChild("Neo")
				local pr = neo and neo:FindFirstChildOfClass("ProximityPrompt")
				if pr then
					count += 1
					reach(m.Name, neo, pr.MaxActivationDistance)
				end
			end
		end
		check("rương, trụ chuông, nhà nguyện, lò rèn, lái buôn: chỗ nào cũng đứng bấm được", #far == 0 and count >= 64 + 20 + B.NHA_NGUYEN + 1 + 8, count .. " món. " .. join(far))
	end

	-- ===== chỗ xuất phát, sân boss =====
	do
		local bad = {}
		for i = 1, 6 do
			local m = moc["XuatPhat" .. i].Position
			for _, dx in { -5, 0, 5 } do
				local y = floorAt(m.X + dx, m.Y, m.Z)
				local why = not y and "không có đất" or stuck(m.X + dx, y :: number, m.Z, 4, 6)
				if why then
					table.insert(bad, ("%d (%.0f, %.0f) %s"):format(i, m.X + dx, m.Z, why))
				end
			end
		end
		check("6 chỗ xuất phát: đủ 3 người đứng", #bad == 0, join(bad))
		for i = 1, 6 do
			local m, hits, low, high = moc["SanBoss" .. i].Position, {}, math.huge, -math.huge
			for r = 0, 60, 6 do
				for k = 1, r == 0 and 1 or math.ceil(r) do
					local a = k / math.ceil(math.max(r, 1)) * math.pi * 2
					local x, z = m.X + math.cos(a) * r, m.Z + math.sin(a) * r
					local y = floorAt(x, m.Y, z, 12)
					if y then
						low, high = math.min(low, y - m.Y), math.max(high, y - m.Y)
					end
					local s = not y and "hố" or stuck(x, y :: number, z, 6, 10)
					if s then
						table.insert(hits, ("%s (%.0f, %.0f)"):format(s, x, z))
					end
				end
			end
			check(("sân boss %d trống, phẳng trong vòng sương"):format(i), #hits == 0 and low > -0.6 and high < 0.6, ("cao thấp %.2f..%.2f, vướng %s"):format(low, high, join(hits, 4)))
		end
		local ring = workspace.SanDau:FindFirstChild("VongSuong")
		check("sân cũ đã dọn: chỉ còn 3 mốc luật và vòng sương, ban ngày mở toang", ring ~= nil and #workspace.SanDau:GetChildren() == 4 and ring.Tuong1.CanCollide == false and ring:GetAttribute("Dong") == false, #workspace.SanDau:GetChildren())
		check("sân đang nằm đúng mốc của đêm 1", (workspace.SanDau.TamSan.Position - Run.site.Position).Magnitude < 0.1, Run.site.Name)
	end

	-- ===== chỗ đứng của quái: rải thử mọi nhóm, không cần tới nơi =====
	do
		local groups = CanhGac.debug()
		local bad, n = {}, 0
		for _, g in groups do
			local spots = L.scatter(g, (function()
				local out = {}
				for _, one in g.men do
					table.insert(out, { one.kind, one.elite, one.near, one.far })
				end
				return out
			end)(), Mobs.env)
			for i, at in spots do
				n += 1
				local y = Mobs.env.ground(at[1], at[3], at[2])
				if not y or math.abs(y - at[2]) > 1 or stuck(at[1], at[2], at[3], 2, 4) then
					table.insert(bad, ("%s con %d (%.0f, %.0f)"):format(g.id, i, at[1], at[3]))
				end
			end
		end
		check("rải quái: con nào cũng đứng trên đất, không kẹt", #bad == 0, ("%d nhóm, %d con. %s"):format(#groups, n, join(bad)))
		local kinds = {}
		for _, g in groups do
			if g.what ~= "trai" then
				table.insert(kinds, g.id .. "=" .. g.men[1].kind)
			end
		end
		note("BOSS NGÀY 1: %s | quân thành: %s", table.concat(kinds, " "), BM.army(Run.seed))
	end

	-- ===== đường xe tang =====
	do
		local bad = {}
		for i, route in S.DUONG do
			local y = floorAt(route[1][1], 0, route[1][2], 12) or 0
			for g = 0, S.length(route), 4 do
				local x, z = S.along(route, g)
				local ny = Mobs.env.ground(x, z, y)
				if not ny then
					table.insert(bad, ("đường %d hụt đất (%.0f, %.0f)"):format(i, x, z))
				else
					y = ny
					local s = stuck(x, y + 1, z, 7, 7)
					if s then
						table.insert(bad, ("đường %d vướng %s (%.0f, %.0f)"):format(i, s, x, z))
					end
				end
			end
		end
		check("đường xe tang: có đất suốt đường, xe không đâm vào gì", #bad == 0, join(bad, 14))
	end
	-- đi từ ngoài vào tới chỗ bấm: cả 7 nhà nguyện (trận này chỉ B.NHA_NGUYEN cái có đèn) và 8 lái buôn
	do
		local goal, closed = {}, {}
		for seed = 1, 60 do
			for _, o in B.plan(seed).o do
				if o.loai == "NhaNguyen" then
					goal[o.id] = (CFrame.new(o.x, o.y, o.z) * CFrame.Angles(0, math.rad(o.yaw), 0) * CFrame.new(0, 1.5, 11)).Position
				end
			end
		end
		for i = 1, 8 do
			goal["LB" .. i] = workspace.DiaDiem.KhamPha["LaiBuon" .. i].Neo.Position - Vector3.new(0, 1.5, 0)
		end
		local path = game:GetService("PathfindingService"):CreatePath({ AgentRadius = 2, AgentHeight = 5, AgentCanJump = true })
		for id, to in goal do
			local open, tried = 0, 0
			for i = 0, 7 do
				local a = i / 8 * math.pi * 2
				local from = Dat.gan(to.X + math.cos(a) * 45, to.Z + math.sin(a) * 45, nil, 0, 20)
				if from then
					tried += 1
					path:ComputeAsync(from + Vector3.yAxis, to)
					open += path.Status == Enum.PathStatus.Success and 1 or 0
				end
			end
			if open == 0 then
				table.insert(closed, ("%s (%.0f, %.0f) thử %d hướng"):format(id, to.X, to.Z, tried))
			end
		end
		check("7 nhà nguyện, 8 lái buôn: có đường đi bộ vào", #closed == 0, join(closed))
	end

	-- ===== chỗ dậy, kéo về =====
	do
		local bad = {}
		for _, at in { 0, 200, 300, 400, 455, 600, 700, 780, 850, 895 } do
			local s = FogLogic.at(Run.plan, at)
			local cf = Run.outdoor(s)
			local q = cf and cf.Position
			if not q or FogLogic.outside(s, q.X, q.Z) > -4 or math.sqrt(q.X ^ 2 + q.Z ^ 2) < 600 or stuck(q.X, q.Y, q.Z, 4, 6) then
				table.insert(bad, ("giây %d: %s"):format(at, tostring(q)))
			end
		end
		check("lúc nào trong ngày cũng tìm được chỗ dậy ngoài thành, trong vùng sáng", #bad == 0, join(bad))
		CanhGac.NEAR = 0
		Mobs.clear()
		local fell = 0
		Di.onFall = function() fell += 1 end
		local pulled = 0 -- lính chống gian lận kéo về trước cũng tính là đã cứu
		ChongHack.onPull = function() pulled += 1 end
		local hp
		for _, q in { { 300, -150, 300, "lọt dưới đất" }, { 1790, 10, 1700, "ngoài góc đông nam" }, { 0, 20, -2100, "ngoài phía bắc" }, { 962, -90, -640, "lọt dưới đáy mỏ" } } do
			Fight.refill(p)
			hp = me().f.hp
			local before, char, ok = fell, p.Character, false
			pulled = 0
			for n = 1, 2 do -- máy người chơi đang đơ thì gói vị trí cũ đè lên lệnh dời, coi như chưa rơi: thả lại
				ChongHack.place(p, CFrame.new(q[1], q[2], q[3]))
				ok = until_(function() return fell > before or pulled > 0 end, 3)
				if ok then break end
				note("%s: thả lần %d không ăn", q[4], n)
			end
			task.wait(1)
			local at = me().root.Position
			check(("%s: được kéo về chỗ hợp lệ, không mất máu"):format(q[4]), ok and Dat.vien(at.X, at.Z) > 0 and at.Y > -35 and at.Y < Dat.NOC + 6 and not stuck(at.X, at.Y - 2.6, at.Z, 2, 4) and me().f.hp >= hp - 1, ("về (%.0f, %.0f, %.0f), cứu %d, chống gian lận kéo %d%s, máu %.0f/%.0f"):format(at.X, at.Y, at.Z, fell - before, pulled, char ~= p.Character and ", MẤT NHÂN VẬT" or "", me().f.hp, hp))
		end
		fell = 0
		ChongHack.onPull = nil
		put(962, -28, -600)
		task.wait(1)
		check("đứng dưới đáy mỏ (-28) thì để yên", fell == 0 and me().root.Position.Y < -15, me().root.Position)
		put(11, 198, -20)
		task.wait(1)
		check("đứng trên nóc tháp (198) thì để yên", fell == 0 and me().root.Position.Y > 190, me().root.Position)
		Di.onFall = nil
	end

	-- ===== đi bộ thật trên Terrain: máy chủ không được tưởng là bay mà kéo về =====
	do
		CanhGac.NEAR = 0
		Mobs.clear()
		local why = {}
		ChongHack.onPull = function(_, w) table.insert(why, w) end
		for _, name in { "XuatPhat1", "XuatPhat4" } do
			local s = moc[name].Position
			local goal = Dat.gan(s.X * 0.9, s.Z * 0.9, nil, 0, 60)
			put(s.X, s.Y, s.Z)
			table.clear(why)
			local r = ask("walk", goal, 16)
			local at = me().root.Position
			local hit = workspace:Raycast(at, Vector3.new(0, -8, 0), solid)
			check("đi bộ từ " .. name .. ": tới nơi, không bị kéo", r.left < 25 and #why == 0, ("%s còn %.0f, %.0f giây, kéo %s, chân trên %s"):format(tostring(r.found), r.left, r.secs, join(why), hit and hit.Instance.Name or "?"))
		end
		ChongHack.onPull = nil
	end

	-- ===== trại thả quái thật =====
	do
		CanhGac.NEAR = 260
		local groups = CanhGac.debug()
		local function visit(id: string, back: number)
			local g
			for _, x in groups do
				if x.id == id then
					g = x
				end
			end
			if not g then
				return check("có nhóm " .. id, false)
			end
			local at = Dat.gan(g.x + back, g.z, nil, 0, 60)
			if g.y > 100 then
				at = Vector3.new(g.x, g.y, g.z + 14)
			end
			CanhGac.NEAR = 0
			Mobs.clear()
			put(at.X, at.Y, at.Z)
			CanhGac.NEAR = 80
			local function out() local n = 0 for _, one in g.men do if one.m then n += 1 end end return n end
			local ok = until_(function()
				Fight.refill(p)
				return out() == #g.men
			end, 6)
			local low = {}
			for _, one in g.men do
				if one.m and one.m.y < Dat.DAY then
					table.insert(low, one.kind)
				end
			end
			check(("lại gần %s thì đủ quân (%s bậc %d)"):format(id, g.men[1].kind, g.bac), ok and #low == 0, out() .. "/" .. #g.men)
		end
		visit("Trai19", 50)
		visit("Trai13", 40)
		visit("Trai23", 40)
		visit("BossNho1", 0)
		visit("BossNho2", 40)
		visit("BossNho5", 40)
		-- hạ thử một trại: bản đồ phải ghi đã dọn
		visit("Trai5", 40)
		local g
		for _, x in groups do if x.id == "Trai5" then g = x end end
		for _, one in g.men do
			for _ = 1, 40 do
				local m = one.m
				if one.dead or not m then break end
				Fight.refill(p)
				Mobs.hit(p, m.x, m.y, m.z - 2, 0, 1, 12, -1, 1e6, 0, Fight.clock(), 1)
				task.wait(0.05)
			end
		end
		check("dọn hết trại thì bản đồ ghi đã dọn", until_(function() return moc.Trai5:GetAttribute("Xong") == true end, 3) and tostring(workspace.BanDo.TrangThai:GetAttribute("Trai5")):match("|x$") ~= nil, workspace.BanDo.TrangThai:GetAttribute("Trai5"))
		check("đội trưởng hay rương mới có chìa: số chìa hợp lệ", Loot.keys() <= 3, Loot.keys())
	end
	local tombs, forges = DiaDiem.debug()
	check("không có hầm mộ khóa, có 1 lò rèn", next(tombs) == nil and #forges == 1, #forges)
	if short then
		check("không có lỗi đỏ", #errors == 0, join(errors, 5))
		return
	end

	-- ===== đi trọn một trận mới =====
	CanhGac.NEAR = 0
	Mobs.clear()
	Run.forceBoss = nil
	Run.startMatch(21)
	CanhGac.NEAR = 260
	local function kill(): boolean
		Fight.refill(p)
		local b, at = boss(), me().root.Position - workspace.SanDau.TamSan.Position
		Fight.setBoss({ hp = 5, state = "recover", untilT = Fight.clock() + 99, x = at.X, z = at.Z - (b.cfg or BossConfig).RADIUS - 3 })
		if b.cfg and b.cfg.PAIR then
			b.own, b.clones[1].own, b.clones[1].fallen = 5, 0, true
		end
		task.wait(0.8)
		for _ = 1, 5 do
			ask("tap", "Danh")
			if until_(function() return boss() == nil or boss().state == "dead" end, 1.2) then
				return true
			end
		end
		return false
	end
	-- tua đồng hồ của ngày tới giây sec, sương tính lại theo đúng kế hoạch
	local function tua(sec: number)
		Run.startAt = Fight.clock() - sec
		Fog.start(Run.plan, Run.startAt)
	end
	local sites = {}
	for n = 1, 3 do
		if n < 3 then
			check(("trận mới: tới ngày %d"):format(n), stage("day", 20) and Run.day == n, Run.stage .. Run.day)
			task.wait(2)
			local at = me().root.Position
			local from = n == 1 and moc["XuatPhat" .. B.plan(21).xuatPhat.i].Position or sites[n - 1]
			check(("ngày %d: đứng đúng chỗ bắt đầu, trên đất"):format(n), (at - from).Magnitude < 14 and not me().f.dead, at)
			for _, w in { { 200, "vòng 1 chưa khép", R.R0 }, { 452, "vòng 1 khép xong", R.R1 }, { 842, "vòng 2 khép xong", R.R2 } } do
				tua(w[1])
				local s = Fog.state(Fight.clock())
				check(("ngày %d giây %d: %s"):format(n, w[1], w[2]), s ~= nil and math.abs(s.r - w[3]) < 12, s and s.r)
				if w[1] == 452 then
					-- đứng ngoài vòng thì mất máu, vào vòng thì thôi. Chết thì dậy lại trong vùng sáng
					local spot = Dat.gan(s.x, s.z, function(x, z) return FogLogic.outside(s, x, z) > 60 end, R.R1 + 60, R.R1 + 900)
					put(spot.X, spot.Y, spot.Z)
					local hp = me().f.hp
					check(("ngày %d: ngoài sương thì mất máu"):format(n), until_(function() return me().f.hp < hp end, 4), ("%.0f -> %.0f"):format(hp, me().f.hp))
					Fight.knock(p)
					check(("ngày %d: gục trong sương"):format(n), until_(function() return me().f.dead or me().down end, 3))
					local woke = until_(function() return not me().f.dead and me().down == nil end, R.RESPAWN + 25)
					task.wait(1)
					local q = me().root.Position
					check(("ngày %d: dậy lại trong vùng sáng, trên đất"):format(n), woke and FogLogic.outside(Fog.state(Fight.clock()), q.X, q.Z) < 0 and Dat.vien(q.X, q.Z) > 0, q)
				end
			end
			put(Run.site.Position.X, Run.site.Position.Y, Run.site.Position.Z + 30)
			tua(897)
			check(("ngày %d hết giờ thì tự sang đêm"):format(n), stage("night", 12), Run.stage)
		else
			check("sau đêm 2 là trại nghỉ", stage("camp", 20) and Run.day == 3, Run.stage)
			task.wait(2)
			local at, tam = me().root.Position, workspace.SanDau.TamSan.Position
			local d = (at - tam) * Vector3.new(1, 0, 1)
			check("trại đứng ngoài vòng sương, trên đất", d.Magnitude > 62 and d.Magnitude < 95 and math.abs(at.Y - tam.Y) < 6 and workspace.SanDau.VongSuong.Tuong1.CanCollide, at)
			local world, bad = workspace.DoTranDau, {}
			for _, name in { "TruChuong1", "XeHang" } do
				local q = world[name].Neo.Position
				local y = floorAt(q.X, q.Y - 3, q.Z, 3)
				if not y or math.abs(y - (q.Y - 3)) > 1.5 or stuck(q.X, y, q.Z, 5, 5) and name == "TruChuong1" then
					table.insert(bad, name)
				end
			end
			check("trụ chuông, xe lái buôn của trại đứng trên đất, không lún vào cảnh", #bad == 0, join(bad))
			ask("fire", "Sanh", "di")
			check("bấm sẵn sàng thì vào đêm 3", stage("night", 12), Run.stage)
		end
		sites[n] = workspace.SanDau.TamSan.Position
		check(("đêm %d ở đúng sân của trận"):format(n), (sites[n] - Run.site.Position).Magnitude < 0.1 and Run.site.Name == "SanBoss" .. B.plan(21).sanBoss[n].i, Run.site.Name)
		task.wait(1.5)
		local cfg, b = Night[n], boss()
		check(("đêm %d ra đúng boss"):format(n), b ~= nil and table.find(cfg.list or { cfg.boss }, Run.boss) ~= nil, Run.boss)
		local ring, at = workspace.SanDau.VongSuong, me().root.Position
		check(("đêm %d: vòng sương khép, người đứng trong"):format(n), ring:GetAttribute("Dong") and ring.Tuong1.CanCollide and ((at - sites[n]) * Vector3.new(1, 0, 1)).Magnitude < 56, at)
		if n == 1 then -- chạy thẳng ra mọi phía: không ai lọt qua màn sương
			local worst = 0
			for i = 0, 3 do
				local a = i * math.pi / 2 + 0.3
				Fight.hold()
				Fight.refill(p)
				ask("runTo", sites[n] + Vector3.new(math.cos(a), 0, math.sin(a)) * 90, 4)
				worst = math.max(worst, ((me().root.Position - sites[n]) * Vector3.new(1, 0, 1)).Magnitude)
			end
			check("đêm: chạy thẳng vào màn sương thì bị chặn", worst < 57.5 and worst > 40, ("xa nhất %.1f"):format(worst))
			ChongHack.place(p, CFrame.new(sites[n] + Vector3.new(0, 3.2, 20)))
			task.wait(0.5)
		end
		check(("đêm %d: hạ được boss"):format(n), kill())
		if n < 3 then
			check(("đêm %d xong thì bình minh"):format(n), stage("dawn", 5), Run.stage)
			until_(function() return Run.stage ~= "dawn" end, R.DAWN_SECS + 3)
		end
	end
	check("3 đêm 3 sân khác nhau", (sites[1] - sites[2]).Magnitude > 100 and (sites[2] - sites[3]).Magnitude > 100 and (sites[1] - sites[3]).Magnitude > 100)
	check("hạ trùm cuối thì tổng kết", stage("result", 6), Run.stage)
	check("không có lỗi đỏ suốt bài", #errors == 0, join(errors, 5))
end
