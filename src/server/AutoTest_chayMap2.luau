-- Autotest chơi thử Map 2 thật (tools/ghep-map2.mjs). Phần: chayMap2A, chayMap2B: mỗi phần nửa số trại, boss nhỏ, sân boss.
-- chayMap2E: lái buôn đi rong, xe tang đi hết đường, nanh và gạc gãy rơi ra.
-- chayMap2C: một ngày chạy bộ qua các trại (NHANH = 3) rồi đêm; chayMap2D: trận Chúa Nai có người đánh thật. Cần art hoặc tmp/m2 có Map2_*.rbxm.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local M = require(Shared.MobConfig)
local Nen = require(Shared.Nen)
local R = require(Shared.RunConfig)
local FogLogic = require(Shared.FogLogic)

return function(t)
	local check, until_, ask, Fight, Run, Mobs, p = t.check, t.until_, t.ask, t.Fight, t.Run, t.Mobs, t.p
	local phan = game:GetService("ServerStorage").AutoTestRequest:GetAttribute("Phan"):sub(-1)
	local CanhGac, Fog, ChongHack = require(script.Parent.CanhGac), require(script.Parent.Fog), require(script.Parent.ChongHack)
	local rf = Instance.new("RemoteFunction")
	rf.Name, rf.Parent = "ThuDuong", ReplicatedStorage
	local ghi = {} -- chuyện cần biết mà không phải lỗi code
	local function note(s: string) print("[AUTOTEST] GHI | " .. s) table.insert(ghi, s) end
	local function me() return (Fight.debug())[p] end
	local function boss() local _, b = Fight.debug() return b end
	local function flat(a, b) return ((a - b) * Vector3.new(1, 0, 1)).Magnitude end
	check("vào ngày 1 trên Map 2", until_(function() return Run.stage == "day" end, 90) and R.MAP == 2, Run.stage)
	task.wait(1)
	local moc = workspace.BanDo.Moc
	local function at() return me().root.Position end
	do
		local xp = moc["XuatPhat" .. require(script.Parent.BoCuc).plan.xuatPhat.i].Position
		check("đứng đúng chỗ xuất phát, trên mặt đất", flat(at(), xp) < 25 and math.abs(at().Y - 3 - xp.Y) < 3, at())
	end
	local ray = RaycastParams.new()
	ray.FilterType, ray.RespectCanCollide = Enum.RaycastFilterType.Include, true
	ray.FilterDescendantsInstances = Nen.list()
	local over = OverlapParams.new()
	over.FilterType, over.RespectCanCollide = Enum.RaycastFilterType.Include, true
	local vat = {}
	for _, x in Nen.list() do if x ~= workspace.Terrain and x.Name ~= "SanDau" then table.insert(vat, x) end end
	over.FilterDescendantsInstances = vat
	local function dat(x, z, y) local h = workspace:Raycast(Vector3.new(x, y + 6, z), Vector3.new(0, -24, 0), ray) return h and h.Position.Y end
	local function go(x, y, z)
		pcall(p.RequestStreamAroundAsync, p, Vector3.new(x, y, z), 4)
		Fight.revive(p, CFrame.new(x, y, z))
		Fight.refill(p)
		me().f.invulnUntil = math.huge
		task.wait(0.3)
	end
	-- vòng trống quanh một chỗ: ở 16 hướng, từ ngực người đi được bao xa mới đụng vật
	local function trong(x, y, z, far)
		local gan, tong = far, 0
		for i = 1, 16 do
			local a = i * math.pi / 8
			local h = workspace:Spherecast(Vector3.new(x, y + 3.5, z), 1, Vector3.new(math.cos(a), 0, math.sin(a)) * far, ray)
			local d = h and h.Distance or far
			gan, tong = math.min(gan, d), tong + d
		end
		return gan, tong / 16
	end

	local function trai(mark: BasePart, boss_: boolean)
		local q = mark.Position
		-- chỗ người đứng: cách tâm trại 26 stud, có đất cùng tầng, không kẹt trong vật
		local px, py, pz
		for r = 26, 10, -4 do
			for i = 1, 12 do
				local a = i * math.pi / 6
				local x, z = q.X + math.cos(a) * r, q.Z + math.sin(a) * r
				local y = dat(x, z, q.Y)
				if y and math.abs(y - q.Y) < 7 and #workspace:GetPartBoundsInBox(CFrame.new(x, y + 3.6, z), Vector3.new(4, 5, 4), over) == 0 and Mobs.see(q.X, q.Y, q.Z, x, y, z) then
					px, py, pz = x, y, z
					break
				end
			end
			if px then break end
		end
		if not px then
			check(mark.Name .. ": có chỗ đứng quanh trại", false, q)
			return
		end
		go(px, py, pz)
		local g
		until_(function()
			for _, x in CanhGac.debug() do if x.mark == mark then g = x end end
			if not g then return true end
			for _, o in g.men do if not o.m then return false end end
			return true
		end, 4)
		local n, lo, ket = 0, {}, {}
		for _, o in g and g.men or {} do
			local m = o.m
			if m then
				n += 1
				local y = dat(m.x, m.z, m.y)
				if not y or math.abs(y - m.y) > 1.2 then table.insert(lo, ("%s %.1f"):format(m.kind or "?", y and y - m.y or 99)) end
				if #workspace:GetPartBoundsInBox(CFrame.new(m.x, m.y + 4, m.z), Vector3.new(1.4, 3, 1.4), over) > 0 then table.insert(ket, m.kind or "?") end
			end
		end
		check(mark.Name .. ": quái ra đủ, đứng trên đất, không kẹt trong vật", g ~= nil and n == #g.men and #lo == 0 and #ket == 0, ("%d/%d con | lơ lửng %s | kẹt %s"):format(n, g and #g.men or 0, table.concat(lo, ","), table.concat(ket, ",")))
		if not g then return end
		-- quái có tới được người không: con nào cũng phải từng ở trong tầm 16 stud (hoặc bắn, gài từ xa)
		local gan, t0 = {}, os.clock()
		until_(function()
			me().f.invulnUntil = math.huge
			local r = at()
			local xong = true
			for i, o in g.men do
				local m = o.m
				if m then
					if m.state == "idle" then m.target, m.state = p, "chase" end
					local d = math.sqrt((m.x - r.X) ^ 2 + (m.z - r.Z) ^ 2)
					gan[i] = math.min(gan[i] or 999, d)
				end
				xong = xong and (gan[i] or 0) < 16
			end
			return xong
		end, boss_ and 7 or 5)
		local xa = {}
		for i, o in g.men do
			local k = M.KINDS[o.kind]
			if (gan[i] or 999) >= (k.back and 40 or 16) then table.insert(xa, ("%s còn %.0f"):format(o.kind, gan[i] or 999)) end
		end
		check(mark.Name .. ": quái tới được người", #xa == 0, #xa == 0 and ("%.1f giây"):format(os.clock() - t0) or table.concat(xa, ", ") .. (" | người %.0f %.0f %.0f, trại %.0f %.0f %.0f"):format(px, py, pz, q.X, q.Y, q.Z))
		local hep, tb = trong(q.X, dat(q.X, q.Z, q.Y) or q.Y, q.Z, 40)
		if tb < (boss_ and 26 or 18) then note(("%s chật: trung bình %.0f stud, hẹp nhất %.0f (%.0f, %.0f)"):format(mark.Name, tb, hep, q.X, q.Z)) end
		for _, o in g.men do if o.m then Mobs.strike(p, o.m, { damage = 1e7, poise = 0 }, Fight.clock(), o.m.x, o.m.z) end end
	end

	if phan == "A" or phan == "B" then
		local le = phan == "A" and 1 or 0
		Run.startAt = Fight.clock() + 9e4 -- đứng giờ: sương không khép trong lúc thử
		Fog.stop()
		for i = 1, 40 do if i % 2 == le then trai(moc["Trai" .. i], false) end end
		for i = 1, 6 do if i % 2 == le then trai(moc["BossNho" .. i], true) end end
		for i = 1, 6 do
			if i % 2 ~= le then continue end
			local s = moc["SanBoss" .. i].Position
			local thap, cao, vuong = 0, 0, {}
			for r = 0, 50, 10 do
				for k = 1, 16 do
					local a = k * math.pi / 8
					local x, z = s.X + math.cos(a) * r, s.Z + math.sin(a) * r
					local y = dat(x, z, s.Y)
					if not y then table.insert(vuong, "hụt đất") continue end
					thap, cao = math.min(thap, y - s.Y), math.max(cao, y - s.Y)
				end
			end
			for _, b in workspace:GetPartBoundsInBox(CFrame.new(s + Vector3.new(0, 6, 0)), Vector3.new(100, 9, 100), over) do table.insert(vuong, b.Name) end
			check(("SanBoss%d: bằng phẳng, không vướng gì trong ô 100 stud"):format(i), cao - thap < 1.6 and #vuong == 0, ("đất %.1f tới %.1f | %d vật: %s"):format(thap, cao, #vuong, table.concat(vuong, ",", 1, math.min(6, #vuong))))
		end
	elseif phan == "E" then
		Run.startAt = Fight.clock() + 9e4
		Fog.stop()
		local SuKien, KhamPha, BuonRong, Loot = require(script.Parent.SuKien), require(script.Parent.KhamPha), require(script.Parent.BuonRong), t.Loot
		local L, S = require(Shared.BuonRongLogic), require(Shared.SuKienLogic)
		CanhGac.NEAR = 0
		local function hinh() local ok, v = pcall(rf.InvokeClient, rf, p, "hinh") return ok and v or {} end
		local canh = task.spawn(function() while true do if me() and me().f then me().f.invulnUntil = math.huge end task.wait(0.1) end end)
		local function chup(ten, tu, nhin)
			ask("skLook", tu, nhin)
			task.wait(1)
			print("[AUTOTEST] CHUP " .. ten)
			task.wait(2.5)
			ask("skLook")
		end
		-- ===== lái buôn đi rong =====
		local o = BuonRong.debug()
		check("ngày 1 có lái buôn đi rong trên rễ Nam", o ~= nil and o.re == 1)
		local mark = moc.LaiBuonRong1.Position
		local x0, z0 = L.cho(1, o.s)
		check("bắt đầu gần mốc trên map", flat(Vector3.new(x0, 0, z0), mark) < 60, flat(Vector3.new(x0, 0, z0), mark))
		for ngay = 1, 3 do -- cả ba rễ: chỗ nào trên đường cũng có đất để đứng, ở tầng trên
			local hut, lo, hi = 0, 99, -99
			for s = 0, L.dai(ngay), 8 do
				local x, z = L.cho(ngay, s)
				local y = dat(x, z, L.san)
				if y and math.abs(y - L.san) < 7 then lo, hi = math.min(lo, y), math.max(hi, y) else hut += 1 note(("rễ %d hụt ở quãng %d (%.0f, %.0f), đất %s"):format(ngay, s, x, z, tostring(y))) end
			end
			check(("rễ %d: cả đường có chỗ đứng"):format(ngay), hut == 0, ("%d chỗ hụt, cao %.1f tới %.1f"):format(hut, lo, hi))
		end
		local s1 = L.toi(o, Fight.clock and workspace:GetServerTimeNow())
		task.wait(2)
		local s2 = L.toi(o, workspace:GetServerTimeNow())
		check("không ai gần thì ông đi", o.dir ~= 0 and math.abs(s2 - s1) > 6, s2 - s1)
		local function ben(xa) -- đứng trên rễ, cách ông chừng này về phía trước mặt ông
			local s = L.toi(o, workspace:GetServerTimeNow())
			local x, z = L.cho(o.re, math.clamp(s + xa * o.di, 0, L.dai(o.re)))
			go(x, (dat(x, z, L.san) or L.san) + 0.5, z)
		end
		ben(45)
		local h
		check("máy khách thấy ông đang đi", until_(function() h = hinh() return h.buon ~= nil end, 4), h.buon)
		check("ông đi tới gặp người thì đứng lại, có chỗ bấm", until_(function() return o.dir == 0 and o.model ~= nil end, 9), o.dir)
		task.wait(0.6)
		h = hinh()
		local bx, bz = L.cho(o.re, o.s)
		check("hình đứng đúng chỗ server tính", h.buon and flat(h.buon, Vector3.new(bx, 0, bz)) < 4 and math.abs(h.buon.Y - L.san) < 9, h.buon)
		local bam = o.model and o.model:FindFirstChildWhichIsA("ProximityPrompt", true)
		check("nút xem hàng ở ngay chỗ ông", bam ~= nil and bam.Enabled and flat(o.model:GetPivot().Position, Vector3.new(bx, 0, bz)) < 6)
		do
			local huong = (at() - Vector3.new(bx, at().Y, bz)).Unit
			local chan = Vector3.new(bx, dat(bx, bz, L.san) or L.san, bz)
			chup("lai-buon", chan + huong * 13 + Vector3.new(5, 6, 5), chan + Vector3.new(0, 4.5, 0))
		end
		Loot.market(p, "LaiBuonRong1", true, bx, L.san + 4, bz)
		local cho = (Loot.debug())[p].cho
		check("mở được bảng hàng, có món", cho ~= nil and #cho.list > 0, cho and #cho.list)
		go(mark.X + 300, 24, mark.Z)
		check("người đi rồi thì ông đi tiếp, chỗ bấm mất", until_(function() return o.dir ~= 0 and o.model == nil end, 5), o.dir)
		-- đứng ngay dưới chân rễ thì không gọi được
		local s = L.toi(o, workspace:GetServerTimeNow())
		local ux, uz = L.cho(o.re, s)
		me().root.Parent:PivotTo(CFrame.new(ux + 6, 20, uz))
		task.wait(0.6)
		check("đứng dưới rừng không làm ông dừng", math.abs(at().Y - L.san) < L.cao or o.dir ~= 0, at())
		KhamPha.stop()
		check("hết ngày thì ông biến mất", BuonRong.debug() == nil and workspace:GetAttribute(L.TIN) == nil)
		KhamPha.start(2)
		o = BuonRong.debug()
		check("ngày 2 đi rễ khác", o ~= nil and o.re ~= 1, o and o.re)

		-- ===== xe tang: đi hết từng đường, tua nhanh =====
		local tam = moc.TamBanDo.Position
		for i, d in S.DUONG do
			local lech, xa, y = 0, 0, nil
			for g = 0, S.length(d), 6 do
				local x, z = S.along(d, g)
				local ny = Mobs.env.ground(tam.X + x, tam.Z + z, y or tam.Y)
				if not ny then lech += 1 elseif y and math.abs(ny - y) > 4 then xa = math.max(xa, math.abs(ny - y)) end
				y = ny or y
			end
			check(("xe tang đường %d: xe luôn bám đất, không bậc cao"):format(i), lech == 0 and xa == 0, ("%d chỗ hụt, bậc %.1f"):format(lech, xa))
		end
		SuKien.force = { kind = "xetang", day = Run.day, at = 0 }
		SuKien.start(Run.seed, Run.day, 1, Run.plan)
		until_(function() return SuKien.debug() and SuKien.debug().stage ~= "cho" end, 3)
		local e = SuKien.debug()
		check("xe tang Map 2 lên đường, có lính rừng", e and e.stage == "di" and #e.guards == #S.LINH[1] and e.guards[1].m.kind == "ThoDotThan", e and #(e.guards or {}))
		local function toiXe(g, xa)
			e.gone = g
			local x, z = S.along(e.route, g)
			local y = dat(tam.X + x, tam.Z + z, e.y) or e.y
			for _, q in e.guards do Mobs.jump(q.m, tam.X + x + q.spot[2], y, tam.Z + z + q.spot[3]) end
			go(tam.X + x + xa, (dat(tam.X + x + xa, tam.Z + z, y) or y) + 0.5, tam.Z + z)
			e.moving, e.movedAt = false, Fight.clock()
		end
		toiXe(200, 26)
		task.wait(1.5)
		h = hinh()
		check("máy khách thấy xe bằng hình riêng của Map 2", h.xe ~= nil and h.xeCo.Z > 18, h.xeCo)
		local xa = 0
		for _, g in e.guards do xa = math.max(xa, math.sqrt((g.m.x - g.m.hx) ^ 2 + (g.m.z - g.m.hz) ^ 2)) end
		check("lính đi sát xe", xa < 9, xa)
		if h.xe then chup("xe-tang", h.xe + Vector3.new(19, 9, 17), h.xe + Vector3.new(0, 4, 0)) chup("xe-tang-truoc", h.xe + Vector3.new(-17, 7, -19), h.xe + Vector3.new(0, 4, 0)) end
		for _ = 1, 40 do
			if #e.guards == 0 then break end
			local m = e.guards[1].m
			Mobs.strike(p, m, { damage = 1e7, poise = 0 }, Fight.clock(), m.x, m.z)
			task.wait(0.05)
		end
		check("hạ hết lính thì xe nhả rương", until_(function() return e.stage == "xong" end, 3), e.stage)
		SuKien.stop()
		SuKien.force = nil

		-- ===== nanh, gạc gãy =====
		for _, kind in { "LonThan", "ThoSanCutSung" } do
			Mobs.clear()
			local bai
			for i = 1, 6 do local b = moc["BossNho" .. i] if b:GetAttribute("Loai") == kind then bai = b.Position end end
			go(bai.X, bai.Y + 0.5, bai.Z + 14)
			local m = Mobs.spawn(kind, bai.X, bai.Y, bai.Z, { yaw = math.pi, bac = 1 })
			if not check(kind .. ": ra được", m ~= nil) and not m then continue end
			task.wait(1.2)
			m.yaw = math.pi
			Mobs.strike(p, m, { damage = m.maxHp * 0.2, poise = 0 }, Fight.clock(), m.x, m.z + 8)
			local co
			check(kind .. ": gãy rồi thì có mảnh văng ra", until_(function() co = hinh() return co.manh ~= nil end, 2), co and co.manhCo)
			chup("gay-" .. kind, Vector3.new(m.x + 7, m.y + 7, m.z + 12), Vector3.new(m.x, m.y + 3, m.z))
			task.wait(0.5)
			co = hinh()
			local y = co.manh and dat(co.manh.X, co.manh.Z, bai.Y)
			check(kind .. ": mảnh nằm trên đất, gần chỗ gãy", y and math.abs(co.manh.Y - y) < 2.5 and flat(co.manh, Vector3.new(m.x, 0, m.z)) < 30, co.manh)
			task.wait(23)
			check(kind .. ": một lúc sau thì mảnh tan", hinh().manh == nil)
		end
		Mobs.clear()
		task.cancel(canh)
	elseif phan == "C" then
		-- thiếu phần máy khách thì InvokeClient chờ mãi: báo hỏng ngay, đừng treo
		local co = false
		task.spawn(function() co = rf:InvokeClient(p, "co") end)
		if not until_(function() return co end, 10) then
			check("place thử có gắn tools/Autotest_chayMap2.client.luau", false)
			return
		end
		if R.NHANH == 1 then note("ngày dài thật 15 phút: bài này cần khoảng 1.100 giây") end
		local ds, keo = {}, 0
		ChongHack.onPull = function(_, w) keo += 1 note("kéo về: " .. tostring(w) .. " ở " .. tostring(at())) end
		for i = 1, 40 do table.insert(ds, moc["Trai" .. i]) end
		local qua, ket = 0, 0
		local function song() return Run.stage == "day" end
		local function chay(goal: Vector3, secs: number)
			local path = game:GetService("PathfindingService"):CreatePath({ AgentRadius = 2, AgentHeight = 5, AgentCanJump = true, WaypointSpacing = 10 })
			local ok = pcall(path.ComputeAsync, path, at() - Vector3.new(0, 2.5, 0), goal + Vector3.new(0, 0.5, 0))
			local list = {}
			for _, w in ok and path:GetWaypoints() or {} do table.insert(list, w.Position) end
			if #list == 0 then return nil, "không tìm ra đường (" .. path.Status.Name .. ")" end
			return rf:InvokeClient(p, list, secs)
		end
		local canh = task.spawn(function() while true do if me() and me().f then me().f.invulnUntil = math.huge end task.wait(0.1) end end)
		while song() and #ds > 0 do
			local s = Fog.state(Fight.clock())
			local vong = s and s.next or s
			local best, far = nil, 1e9
			for i, m in ds do
				local d = flat(m.Position, at())
				if d < far and (not vong or FogLogic.outside(vong, m.Position.X, m.Position.Z) < -30) then best, far = i, d end
			end
			if not best then break end
			local m = table.remove(ds, best)
			local tu = at()
			local r, why = chay(m.Position + Vector3.new(6, 0, 0), math.min(40, far / 14 + 6))
			local con = flat(at(), m.Position)
			if song() then
				if con < 22 then qua += 1 elseif r then ket += 1 end
				if con >= 22 then note(("đi tới %s không trọn, còn %.0f stud: %s | từ %.0f %.0f %.0f"):format(m.Name, con, r and (r.stuck ~= "" and r.stuck or "hết giờ") or why, tu.X, tu.Y, tu.Z)) end
				task.wait(0.6)
				for _, q in Mobs.list() do if (q.x - at().X) ^ 2 + (q.z - at().Z) ^ 2 < 1600 then Mobs.strike(p, q, { damage = 1e7, poise = 0 }, Fight.clock(), q.x, q.z) end end
				if con >= 22 then go(m.Position.X + 5, m.Position.Y, m.Position.Z) end
			end
		end
		if song() then -- hết trại trong vòng: chạy tới sân
			local r, why = chay(Run.site.Position + Vector3.new(0, 0, 40), 60)
			if song() then check("chạy bộ tới được sân boss", flat(at(), Run.site.Position) < 70, r and r.stuck or why) end
		end
		check("chạy bộ cả ngày qua được các trại", qua >= 5 and ket <= qua / 4, ("%d trại tới nơi, %d lần kẹt hoặc hết giờ"):format(qua, ket))
		check("đi lại bình thường không bị kéo về", keo == 0, keo)
		if song() then -- còn giờ: máy bị sửa lơ lửng trên đất Terrain thì phải bị kéo về
			local n = keo
			rf:InvokeClient(p, 6, 3)
			check("lơ lửng 6 stud trên đất thì bị kéo về", keo > n, keo - n)
		end
		-- chờ theo giờ thật còn lại của ngày (ngày thật 900 giây)
		if not check("hết giờ thì trời tối, vào trận đêm", until_(function() return Run.stage == "night" and boss() ~= nil end, R.DAY[#R.DAY].at + 30), ("%s, giây %.0f của ngày"):format(Run.stage, Fight.clock() - Run.startAt)) and boss() == nil then
			task.cancel(canh)
			ChongHack.onPull = nil
			return
		end
		task.wait(2)
		check("đêm: người và boss đứng trong sân của map", flat(at(), Run.site.Position) < 50 and math.abs(at().Y - 3 - Run.site.Position.Y) < 3, at())
		boss().hp = 1
		until_(function() ask("play", 3) return Run.stage ~= "night" end, 25)
		check("thắng đêm 1 thì sang rạng sáng", Run.stage == "dawn", Run.stage)
		check("rồi sang ngày 2, đứng trên đất, quái vẫn ra", until_(function() return Run.stage == "day" and Run.day == 2 end, 40) and until_(function() return at().Y > -10 end, 3), Run.stage .. " " .. tostring(at()))
		task.cancel(canh)
		ChongHack.onPull = nil
	else
		Run.forceBoss = nil
		Run.day = 3
		local s = Run.sites[3]
		go(s.Position.X, s.Position.Y, s.Position.Z + 30)
		Run.site = s
		Run.toNight()
		check("đêm cuối gặp Chúa Nai", until_(function() local b = boss() return Run.stage == "night" and b and b.cfg.id == "ChuaNaiBaBong" end, 12), boss() and boss().cfg.id)
		local t0, pha, xaNhat, ngoai = os.clock(), {}, 0, 0
		local tam = workspace.SanDau.TamSan.Position
		local con = game:GetService("RunService").Heartbeat:Connect(function()
			local b = boss()
			if not b then return end
			pha[b.phase or 1] = pha[b.phase or 1] or os.clock() - t0
			xaNhat = math.max(xaNhat, math.abs(b.x), math.abs(b.z))
			if math.abs(at().Y - 3 - tam.Y) > 14 then ngoai += 1 end
		end)
		-- máy đánh thật bằng nút, máu người đầy lại khi sắp gục để đi hết ba pha; boss bớt máu cho trận gọn
		local chet, trung = 0, 0
		boss().maxHp, boss().hp = boss().maxHp * 0.15, boss().hp * 0.15
		local mau = me().f.hp
		local canh = game:GetService("RunService").Heartbeat:Connect(function()
			local f = me() and me().f
			if f then
				if f.hp < mau then trung += 1 end
				if f.dead then chet += 1 end
				if f.hp < f.hpMax then f.hp = f.hpMax end
				mau = f.hp
			end
		end)
		until_(function() ask("play", 5) return Run.stage ~= "night" end, 230)
		canh:Disconnect()
		con:Disconnect()
		check("trận Chúa Nai: đủ ba pha, đánh tới thắng", pha[2] ~= nil and pha[3] ~= nil and Run.stage ~= "night" and chet == 0, ("pha 2 lúc %.0f giây, pha 3 lúc %.0f giây, xong %.0f giây, dính %d đòn, gục %d lần, còn %.0f máu"):format(pha[2] or -1, pha[3] or -1, os.clock() - t0, trung, chet, boss() and boss().hp or 0))
		check("boss và người không ra khỏi sân", xaNhat <= 52 and ngoai < 10, ("boss xa tâm nhất %.0f, người lạc tầng %d nhịp"):format(xaNhat, ngoai))
		check("thắng đêm cuối thì ra bảng kết quả", until_(function() return Run.stage == "result" end, 6), Run.stage)
	end
	print(("[AUTOTEST] GHI | tổng %d điều cần xem"):format(#ghi))
end
