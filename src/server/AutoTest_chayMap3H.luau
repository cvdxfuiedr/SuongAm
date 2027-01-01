-- Autotest ba máy khách thật trên Map 3: gục ở chỗ nước sâu, cứu nhau trên bờ, túi nổi, ba người ở ba trại lớn, đánh boss đêm.
-- Chạy: tools\autotest.ps1 -Phan chayMap3H -Nguoi 3 (ít nhất 2 người)
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Shared = game:GetService("ReplicatedStorage").Shared
local M = require(Shared.MobConfig)
local MatDat = require(Shared.MatDat)
local R = require(Shared.RunConfig)
local N = require(Shared.NuocLogic)
local B = require(Shared.BossConfig)
local Night = require(Shared.NightConfig)

return function(t)
	local check, until_, Fight, Run, Mobs, Loot, rf = t.check, t.until_, t.Fight, t.Run, t.Mobs, t.Loot, t.rf
	local ChongHack, Nuoc, Fog = require(script.Parent.ChongHack), require(script.Parent.Nuoc), require(script.Parent.Fog)
	local muon = game:GetService("ServerStorage").AutoTestRequest:GetAttribute("SoNguoi") or 2
	local fighters = Fight.debug()
	local rf2 = Instance.new("RemoteFunction") -- phần client riêng của Map 3 (tools/ghep-map3.mjs) chờ đúng tên này
	rf2.Name, rf2.Parent = "ThuDuong", game:GetService("ReplicatedStorage")
	local function F(p) return fighters[p] end
	local function ask(p, ...) return rf:InvokeClient(p, ...) end
	check("đủ " .. muon .. " người vào trận Map 3", until_(function()
		local n = 0
		for _, p in Players:GetPlayers() do if F(p) and F(p).root and F(p).ready then n += 1 end end
		return n >= muon and Run.stage == "day"
	end, 90) and R.MAP == 3, #Players:GetPlayers())
	task.wait(2)
	local all = Players:GetPlayers()
	local a, b = all[1], all[2]
	local moc = workspace.BanDo.Moc
	Run.startAt = Fight.clock() + 9e4
	Fog.stop()
	local ray = RaycastParams.new()
	ray.FilterType, ray.RespectCanCollide, ray.IgnoreWater = Enum.RaycastFilterType.Include, true, true
	ray.FilterDescendantsInstances = MatDat.list()
	local function at(p) return F(p).root.Position end
	local function flat(u, v) return ((u - v) * Vector3.new(1, 0, 1)).Magnitude end
	local function down(p) return p:GetAttribute("ChoCuu") == true and F(p).f.dead end
	local function up(p) return not F(p).f.dead and p:GetAttribute("ChoCuu") ~= true end
	local function nuoc(kieu, giay) Nuoc.doi(kieu, Fight.clock() - giay) end
	local function hoi(p, cf) -- đứng dậy khỏe mạnh ở cf
		pcall(p.RequestStreamAroundAsync, p, cf.Position, 4)
		Fight.revive(p, cf)
		Fight.refill(p)
		task.wait(0.4)
	end
	local function tim(x0, z0, tren, duoi)
		for r = 0, 60, 6 do
			for i = 0, 11 do
				local g = i * math.pi / 6
				local h = workspace:Raycast(Vector3.new(x0 + math.cos(g) * r, 60, z0 + math.sin(g) * r), Vector3.new(0, -200, 0), ray)
				if h and h.Position.Y < tren and h.Position.Y > duoi then return h.Position end
			end
		end
		return nil
	end
	local kho = moc.SanBoss1.CFrame + Vector3.new(0, 0.5, 0)
	for i, p in all do F(p).f.invulnUntil = math.huge hoi(p, kho + Vector3.new(i * 7, 0, 0)) end
	Mobs.clear()

	-- ===== gục ở chỗ nước sâu =====
	local datTin = {}
	Nuoc.onDat = function(q, mat) table.insert(datTin, { q, mat }) end
	local cho = { { "Phố Chìm phía nam", tim(400, 850, -25, -40) }, { "Phố Chìm phía bắc", tim(560, 100, -25, -40) } }
	for _, c in cho do
		check("tìm được " .. c[1], c[2] ~= nil)
		for _, kieu in c[2] and { "cao" } or {} do -- nước rút thì đáy hồ đứng được
			nuoc(kieu, 60)
			hoi(a, kho)
			Fight.knock(a)
			local guc = until_(function() return down(a) end, 2)
			local left, luc = F(a).down and F(a).down.left, Fight.clock()
			ChongHack.place(a, CFrame.new(c[2] + Vector3.new(0, 4, 0)))
			local len = until_(function() return at(a).Y > (kieu == "cao" and 4 or -32) and flat(at(a), c[2]) > 3 end, 5)
			task.wait(0.5)
			local d = F(a).down
			check(("%s, nước %s, đang gục: đưa về chỗ khô, vẫn chờ cứu, giờ chạy tiếp"):format(c[1], kieu), guc and len and down(a) and not Nuoc.sau(at(a).Y - 3) and d and left and math.abs(left - d.left - (Fight.clock() - luc)) < 1.5,
				("%s | còn %s giây"):format(tostring(at(a)), d and ("%.1f"):format(d.left) or "không"))
		end
	end
	do -- gục giữa chỗ nước nông: nằm yên đó chờ cứu, không bị đưa đi
		local n = tim(605, 1500, 3.2, 1.5)
		nuoc("cao", 60)
		hoi(a, kho)
		Fight.knock(a)
		until_(function() return down(a) end, 2)
		local tin = #datTin
		if n then ChongHack.place(a, CFrame.new(n + Vector3.new(0, 4, 0))) end
		task.wait(1.5)
		check("gục ở chỗ nước nông: nằm yên chờ cứu, không bị cuốn", n ~= nil and down(a) and #datTin == tin and flat(at(a), n) < 6, at(a))
	end
	-- nước dâng lúc đang gục dưới đáy, rồi đồng đội cứu ngay chỗ dạt vào
	local day
	for i = 1, 48 do
		local m = moc:FindFirstChild("Trai" .. i)
		if m and m:GetAttribute("Ngap") then day = day or m.Position end
	end
	nuoc("ngay1", 470)
	hoi(a, CFrame.new(day + Vector3.new(0, 0.5, 0)))
	Mobs.clear()
	check("nước rút: a đứng dưới đáy", at(a).Y < -15, at(a).Y)
	F(a).downs = 0 -- các mục trên đã cho a gục mấy lần, gục càng nhiều thì cứu càng lâu: tính lại như lần gục đầu
	Fight.knock(a)
	until_(function() return down(a) end, 2)
	local n0 = #datTin
	nuoc("ngay1", 640)
	check("nước dâng lúc a đang gục dưới đáy: a dạt vào bờ, vẫn chờ cứu", until_(function() return at(a).Y > 4 end, 6) and #datTin > n0 and down(a), at(a))
	nuoc("cao", 60)
	task.wait(0.6)
	F(a).down.left = 60 -- đủ giờ cho b tới
	local s = at(a)
	local ok = false
	for i = 0, 7 do -- b tới chỗ khô cạnh a
		local g = i * math.pi / 4
		local h = not ok and workspace:Raycast(s + Vector3.new(math.cos(g) * 5, 8, math.sin(g) * 5), Vector3.new(0, -16, 0), ray)
		if h and h.Position.Y > N.CAO - 1 and math.abs(h.Position.Y - (s.Y - 3)) < 2.5 then
			ok = true
			pcall(b.RequestStreamAroundAsync, b, h.Position, 4)
			ChongHack.place(b, CFrame.lookAt(h.Position + Vector3.new(0, 3.2, 0), Vector3.new(s.X, h.Position.Y + 3.2, s.Z)))
		end
	end
	task.wait(1.2)
	Mobs.clear()
	local don = 0
	while don < 14 and down(a) do
		ask(b, "tap", "Danh")
		don += 1
		task.wait(0.5)
	end
	check("đồng đội đánh cứu được a ngay chỗ dạt vào", ok and up(a) and don <= 9, ("%d đòn, chỗ đứng %s, cách %s, b còn %.0f máu, gục %s, %d quái, a %s"):format(don, tostring(ok), tostring(at(b) - at(a)), F(b).f.hp, tostring(down(b)), #Mobs.list(), tostring(at(a))))

	-- ===== túi nổi =====
	nuoc("ngay1", 470)
	hoi(a, CFrame.new(day + Vector3.new(0, 0.5, 0)))
	local st = (Loot.debug())[a]
	st.s.souls = 400
	Loot.died(a, day.X + 3, day.Y, day.Z)
	task.wait(0.4)
	local tuiDay = st.bag and st.bag.model.Neo.Position.Y
	nuoc("ngay1", 660)
	check("túi của a nằm đáy, nước dâng thì nổi lên bờ, còn đủ", tuiDay and tuiDay < -15 and until_(function() return st.bag and st.bag.model.Neo.Position.Y > 5 end, 4) and st.bag.souls == 400, tuiDay)
	if st.bag then
		local q = st.bag.model.Neo.Position
		nuoc("cao", 60)
		hoi(b, CFrame.new(q))
		task.wait(1)
		check("b đứng lên túi của a thì không lấy được", st.bag ~= nil)
		hoi(b, kho)
		hoi(a, CFrame.new(q + Vector3.new(0, 0.5, 0)))
		for _ = 1, 4 do if st.bag then ask(a, "tap", "Nhat") task.wait(0.5) end end
		print(("[AUTOTEST] GHI | a đứng ở túi: %s, có %d Đốm"):format(st.bag and "chưa nhặt" or "đã nhặt", st.s.souls))
	end

	-- ===== ba người ba trại lớn =====
	local lon = {}
	for i = 1, 48 do
		local m = moc:FindFirstChild("Trai" .. i)
		if m and m:GetAttribute("Lon") and not m:GetAttribute("Ngap") then table.insert(lon, m) end
	end
	table.sort(lon, function(x, y) return x.Name < y.Name end)
	Mobs.clear()
	local khung, dem, nhip = 0, 0, 0
	local con = RunService.Heartbeat:Connect(function(dt) dem += 1 nhip += dt khung = math.max(khung, dt) end)
	local ten = {}
	for i, p in all do
		local m = lon[(i - 1) % #lon + 1]
		table.insert(ten, m.Name)
		pcall(p.RequestStreamAroundAsync, p, m.Position, 4)
		Fight.revive(p, m.CFrame + Vector3.new(22, 1, 0))
		F(p).f.invulnUntil = math.huge
	end
	task.wait(1)
	khung, dem, nhip = 0, 0, 0
	local coMat, thuc, gan = 0, 0, {}
	local t0 = os.clock()
	while os.clock() - t0 < 14 do
		local n = 0
		for _ in Mobs.list() do n += 1 end
		coMat, thuc = math.max(coMat, n), math.max(thuc, Mobs.awake())
		for i, p in all do
			local c = 0
			for _, m in Mobs.list() do if (m.x - at(p).X) ^ 2 + (m.z - at(p).Z) ^ 2 < 90 ^ 2 then c += 1 end end
			gan[i] = math.max(gan[i] or 0, c)
			F(p).f.invulnUntil = math.huge
		end
		task.wait(0.2)
	end
	con:Disconnect()
	check("có ba trại lớn khác nhau", #lon >= #all, #lon)
	check("ba trại lớn cùng lúc: không quá 25 con hoạt động, 60 con có mặt", thuc <= M.MAX_AWAKE and M.MAX_AWAKE <= 25 and coMat <= 60 and coMat >= 7 * #all and thuc > 0, ("%s | hoạt động %d, có mặt %d"):format(table.concat(ten, ", "), thuc, coMat))
	local du = true
	for i in all do du = du and (gan[i] or 0) >= 7 end
	check("trại nào cũng ra đủ quái", du, table.concat(gan, ", "))
	check("server không khựng", nhip / dem < 1 / 45 and khung < 0.15, ("trung bình %.1f ms, lâu nhất %.0f ms"):format(nhip / dem * 1000, khung * 1000))
	for i, p in all do
		local okk, v = pcall(ask, p, "status")
		print(("[AUTOTEST] GHI | máy %d: %s khung/giây"):format(i, okk and tostring(math.floor(v.fps)) or tostring(v)))
	end

	-- ===== boss đêm =====
	for i, p in all do F(p).f.invulnUntil = 0 hoi(p, kho + Vector3.new(i * 7, 0, 0)) end
	Run.toNight()
	check("sang đêm", until_(function() return Run.stage == "night" end, 6), Run.stage)
	task.wait(1.5)
	local _, boss = Fight.debug()
	check("máu boss theo số người", boss and math.abs(boss.maxHp - B.HP * B.HP_MULT[#all] * Night[1].hp) < 0.02 * boss.maxHp or boss and boss.maxHp > B.HP, ("%s, %s máu"):format(tostring(boss and boss.id), tostring(boss and boss.maxHp)))
	local hp0, xong, loi = boss.hp, 0, {}
	for _, p in all do
		task.spawn(function()
			local o, v = pcall(ask, p, "play", 14)
			if not o then table.insert(loi, tostring(v)) end
			xong += 1
		end)
	end
	local ca, giu = 0, os.clock()
	while xong < #all and os.clock() - giu < 24 do
		for _, p in all do if down(p) then ca += 1 Fight.revive(p, F(p).root.CFrame) end end
		task.wait(0.1)
	end
	_, boss = Fight.debug()
	check("cả đội tự đánh boss: boss mất máu, không máy nào lỗi", #loi == 0 and boss.hp < hp0, ("%d > %d, gục %d lần %s"):format(hp0, boss.hp, ca, table.concat(loi, "; ")))
	Fight.hold()
	for i, p in all do hoi(p, kho + Vector3.new(i * 5, 0, 0)) end
	Fight.knock(a)
	until_(function() return down(a) end, 2)
	ChongHack.place(b, CFrame.lookAt(at(a) + Vector3.new(4, 0, 0), at(a)))
	task.wait(0.6)
	don = 0
	while don < 20 and down(a) do ask(b, "tap", "Danh") don += 1 task.wait(0.5) end
	check("giữa trận boss vẫn cứu được nhau", up(a), don .. " đòn")
	Nuoc.onDat = nil
end
