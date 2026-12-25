-- Autotest 2 người thật với sự kiện trong ngày: dấu người bị săn, con mồi gục, chia thưởng, con mồi thoát game thật.
-- Chạy: tools\autotest.ps1 -Phan chayN5 -Nguoi 2. Phần đọc màn hình ở tools/Autotest_chayN5.client.luau
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local S = require(ReplicatedStorage.Shared.SuKienLogic)
local SuKien = require(script.Parent.SuKien)

return function(t)
	local check, until_, Fight, Run, Mobs, Loot, rf = t.check, t.until_, t.Fight, t.Run, t.Mobs, t.Loot, t.rf
	check("đủ 2 người vào", until_(function() return #Players:GetPlayers() >= 2 end, 30), #Players:GetPlayers())
	local a, b = Players:GetPlayers()[1], Players:GetPlayers()[2]
	local fighters = Fight.debug()
	local function F(p) return fighters[p] end
	local function ask(p, ...) return rf:InvokeClient(p, ...) end
	check("cả 2 vào trận", until_(function() return F(a) and F(b) and F(a).root and F(b).root and Run.stage == "day" end, 20), Run.stage)
	local view = Instance.new("RemoteFunction")
	view.Name, view.Parent = "ThuN5", ReplicatedStorage
	task.wait(2)
	local function other(p) return p == a and b or a end
	local function st(p) return (Loot.debug())[p] end
	local function up(p) return not F(p).f.dead end
	local api = Fight.api(Instance.new("Folder"))
	local site = Run.site.Position
	local function put(p, x, z)
		p.Character:PivotTo(CFrame.new(x, site.Y + 3.2, z))
	end
	local function heal()
		for _, p in Players:GetPlayers() do
			if F(p) and up(p) then Fight.refill(p) end
		end
	end
	local function go(kind)
		SuKien.force = { kind = kind, day = Run.day, at = 0 }
		SuKien.start(Run.seed, Run.day, 2, Run.plan)
		until_(function() return SuKien.debug() and SuKien.debug().stage ~= "cho" end, 3)
		return SuKien.debug()
	end
	for _, p in { a, b } do ask(p, "skWatch") end
	Mobs.clear()
	put(a, site.X - 6, site.Z)
	put(b, site.X + 6, site.Z)
	task.wait(0.6)

	-- ===== xe tang: 2 máy thấy cùng một chỗ, đội 2 người thì thêm lính =====
	local e = go("xetang")
	check("2 người thì đoàn xe đông lính hơn", #e.guards == #S.LINH[2] and #S.LINH[2] > #S.LINH[1], #e.guards)
	task.wait(1)
	local got = {}
	for _, p in { a, b } do
		task.spawn(function() got[p] = ask(p, "sk") end)
	end
	until_(function() return got[a] and got[b] end, 4)
	local gap = got[a] and got[b] and got[a].at and got[b].at and (got[a].at - got[b].at).Magnitude or 99
	check("2 máy thấy xe cùng một chỗ", gap < 2.5, ("lệch %.2f stud"):format(gap))
	SuKien.stop()

	-- ===== kẻ săn =====
	local warn = S.SAN.warn
	S.SAN.warn = 2
	e = go("kesan")
	local prey = e.prey
	local mate = other(prey)
	check("cả 2 máy biết ai bị nhắm", until_(function()
		local x, y = ask(prey, "sk"), ask(mate, "sk")
		return x.state and y.state and x.state.userId == prey.UserId and y.state.userId == prey.UserId
	end, 3))
	check("máy người bị nhắm báo là chính mình", until_(function() return ask(prey, "skBanner", "B_SK_SAN_MINH") end, 3))
	check("máy đồng đội báo tên người kia", until_(function() return ask(mate, "skBanner", "B_SK_SAN_SAP") end, 3))
	local m1, m2 = view:InvokeClient(mate), view:InvokeClient(prey)
	check("dấu trên đầu: chỉ đồng đội thấy", m1.mark == prey.Name and m2.mark == nil, ("%s / %s"):format(tostring(m1.mark), tostring(m2.mark)))
	check("kẻ săn hiện ra, chỉ nhắm con mồi", until_(function() heal() return e.stage == "san" and e.mob.only == prey end, 6))
	-- đứng cạnh nhau, nó chỉ đuổi theo con mồi
	put(mate, e.mob.x + 6, e.mob.z)
	task.wait(1.5)
	heal()
	check("đồng đội đứng sát nó cũng không đổi mục tiêu", e.mob.target == prey or e.mob.target == nil, tostring(e.mob.target))
	-- đồng đội nhìn đi chỗ khác thì có mũi tên
	check("con mồi ở sau lưng: máy đồng đội có mũi tên chỉ", (function()
		put(prey, site.X, site.Z)
		task.wait(0.4)
		local cam = Vector3.new(site.X + 40, site.Y + 12, site.Z)
		ask(mate, "skLook", cam, cam + Vector3.new(30, -4, 0))
		local ok = until_(function() heal() return view:InvokeClient(mate).arrow end, 3)
		ask(mate, "skLook")
		return ok
	end)())
	-- con mồi gục: đổi sang người kia
	put(prey, site.X - 6, site.Z)
	put(mate, site.X + 6, site.Z)
	Mobs.jump(e.mob, site.X, site.Y, site.Z + 16)
	task.wait(0.3)
	api.hurt(prey, 1e6, "test")
	check("con mồi gục: chuyển sang đồng đội, cả 2 máy cập nhật", until_(function()
		if up(mate) then Fight.refill(mate) end
		return e.prey == mate and e.mob.only == mate
	end, 3) and until_(function() return ask(prey, "sk").state.userId == mate.UserId and ask(mate, "sk").state.userId == mate.UserId end, 3))
	check("người vừa bị nhắm được báo", until_(function() if up(mate) then Fight.refill(mate) end return ask(mate, "skBanner", "B_SK_SAN_MINH") end, 3))
	-- hạ kẻ săn lúc bạn còn gục: người đứng được thưởng, trận không hỏng
	local function kill(by)
		for _ = 1, 40 do
			if e.stage ~= "san" then break end
			heal()
			Mobs.hit(by, e.mob.x, e.mob.y, e.mob.z + 3, 0, -1, 12, -1, 1e5, 0, Fight.clock(), 9)
			task.wait(0.05)
		end
	end
	local s1, s2 = st(prey).s.stones, st(mate).s.stones
	kill(mate)
	check("hạ lúc bạn đang gục cạnh đó: cả 2 có thưởng", e.stage == "xong" and st(mate).s.stones == math.min(5, s2 + 1) and st(prey).s.stones == math.min(5, s1 + 1), ("%d→%d, %d→%d"):format(s2, st(mate).s.stones, s1, st(prey).s.stones))
	-- không chờ hết giờ: cho chết hẳn rồi dậy ở trụ
	if F(prey).down then F(prey).down.left = 0.3 end
	check("bạn dậy lại được", until_(function() return up(prey) end, 15))
	task.wait(1)
	-- cả hai đứng gần: cùng có thưởng
	e = go("kesan")
	until_(function() heal() return e.stage == "san" end, 6)
	put(a, e.mob.x - 8, e.mob.z)
	put(b, e.mob.x + 8, e.mob.z)
	task.wait(0.4)
	local pa, pb = #st(a).pending, #st(b).pending
	kill(e.prey)
	check("2 người đứng gần: ai cũng được chọn thưởng", #st(a).pending == pa + 1 and #st(b).pending == pb + 1, ("%d→%d, %d→%d"):format(pa, #st(a).pending, pb, #st(b).pending))

	-- ===== con mồi thoát game thật =====
	e = go("kesan")
	until_(function() heal() return e.stage == "san" end, 6)
	prey = e.prey
	mate = other(prey)
	put(prey, e.mob.x + 8, e.mob.z)
	put(mate, e.mob.x - 8, e.mob.z)
	task.wait(0.3)
	task.spawn(pcall, ask, prey, "leave")
	check("con mồi thoát game", until_(function() heal() return #Players:GetPlayers() == 1 end, 10), #Players:GetPlayers())
	check("kẻ săn chuyển sang người còn lại hoặc bỏ đi, không kẹt", until_(function()
		if up(mate) then Fight.refill(mate) end
		return e.stage == "xong" or e.prey == mate and e.mob.only == mate
	end, 4), ("%s %s"):format(e.stage, tostring(e.prey)))
	check("máy người còn lại không còn dấu trên đầu ai", until_(function() return view:InvokeClient(mate).mark == nil end, 3))
	-- xe tang vẫn chạy khi còn 1 người, đêm xuống thì dọn
	e = go("xetang")
	task.wait(1)
	Run.toNight()
	check("đêm xuống: hết sự kiện, trận đi tiếp", until_(function() return Run.stage == "night" end, 8) and SuKien.debug() == nil, Run.stage)
	S.SAN.warn = warn
end
