-- Autotest Chúa Nai Ba Bóng (trùm Map 2). Chạy: tools\autotest.ps1 -Phan chayNai -TimeoutSec 240. Cần art/Map2_Trum.rbxm.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

return function(t)
	local check, until_, ask, Fight, Run, p = t.check, t.until_, t.ask, t.Fight, t.Run, t.p
	local C = require(ReplicatedStorage.Shared.BossConfig).get("ChuaNaiBaBong")
	local rf = Instance.new("RemoteFunction")
	rf.Name, rf.Parent = "ThuNai", ReplicatedStorage
	local function may(...) return rf:InvokeClient(p, ...) end
	local function me() return (Fight.debug())[p] end
	local function boss() local _, b = Fight.debug() return b end
	check("vào ngày 1", until_(function() return Run.stage == "day" end, 70), Run.stage)
	Run.forceBoss = nil
	workspace:SetAttribute("MapSo", 2)
	Run.day = 3
	Run.toNight()
	check("Map 2, đêm cuối: gặp Chúa Nai", until_(function() local b = boss() return Run.stage == "night" and b and b.cfg.id == "ChuaNaiBaBong" end, 10), boss() and boss().cfg.id)
	task.wait(1.5)
	local tam = workspace.SanDau.TamSan.Position
	local function dung(x: number, z: number)
		Fight.revive(p, CFrame.lookAt(tam + Vector3.new(x, 0, z), tam))
		Fight.refill(p)
		task.wait(0.5)
	end
	Fight.hold()
	dung(0, 16)
	boss().x, boss().z, boss().yaw = 0, 0, math.pi
	task.wait(1.2)
	local h = may("hinh", 1)
	check("con thật: hình của map 2, đủ bộ phận, chân chạm đất", h.phan == 10 and h.union > 10 and math.abs(h.chan) < 0.7, ("%d bộ phận, %d khối gộp, chân %.2f, cao %.1f"):format(h.phan, h.union, h.chan, h.cao))
	check("pha 1: hai mặt phụ còn trên đầu, chưa có bóng", h.mat == 2 and may("bong") == 0, h.mat .. " mặt")

	-- từng đòn, đứng yên thì trúng, vạch và dáng có thật
	for name, a in C.ATTACKS do
		if name:sub(1, 4) == "Bong" or a.ba then continue end
		dung(0, 14)
		me().f.invulnUntil = 0
		local hp = me().f.hp
		task.spawn(function() task.wait(0.1) Fight.force(p, name, 9) end)
		local d = may("dang", a.windup / 2 + 0.2, 1)
		local trung = until_(function() return me().f.hp < hp end, 3)
		Fight.hold()
		check(name .. ": có dấu dưới đất, có vung, đứng yên thì trúng", d.dau > 0 and d.lech > 0.5 and trung, ("%d khối dấu, tay dời %.1f, mất %.0f"):format(d.dau, d.lech, hp - me().f.hp))
	end

	-- sang pha 2
	dung(0, 14)
	me().f.invulnUntil = math.huge
	local b = boss()
	b.hp, b.roarDue, b.state, b.untilT = b.maxHp * 0.69, true, "recover", 0
	check("tụt máu thì hai bóng bước ra", until_(function() return b.phase == 2 and b.clones and #b.clones == 2 end, 4))
	check("máy khách hiện hai bóng, cất hai mặt phụ", until_(function() return may("bong") == 2 and may("hinh", 1).mat == 0 end, 3), may("bong") .. " bóng, " .. may("hinh", 1).mat .. " mặt")
	local k = may("hinh", 2)
	check("bóng: hình riêng, không có chân, hơi trong", k.phan == 6 and k.trong, ("%d bộ phận, thấp nhất %.1f"):format(k.phan, k.thap))
	local xa = 0
	local ai = {}
	until_(function()
		me().f.invulnUntil = math.huge
		b.poise = C.POISE
		if b.atk then ai[b.atk.by or 0] = true end
		return ai[0] and ai[1] and ai[2]
	end, 45)
	check("ba con thay phiên ra đòn", ai[0] and ai[1] and ai[2])
	for i = 1, 6 do xa = math.max(xa, may("lech", b.x, b.z, b.clones[1].x, b.clones[1].z, b.clones[2].x, b.clones[2].z)) task.wait(0.3) end
	check("bóng trên máy khách theo kịp máy chủ", xa < 9, ("lệch nhiều nhất %.1f"):format(xa))

	-- chém bóng: chung máu, ăn một nửa
	Fight.hold()
	dung(0, 12)
	b.x, b.z = 0, -25
	b.clones[1].x, b.clones[1].z, b.clones[2].x, b.clones[2].z = 0, 7, 0, -30
	b.actor = nil
	-- bóng tự bước ra vòng ngoài: ghim nó lại, chờ máy người chơi vẽ tới chỗ mới rồi mới chém
	local ghimZ, troi = { 7, -30 }, 0
	local ghim = game:GetService("RunService").Heartbeat:Connect(function()
		for i, k in b.clones or {} do
			troi = math.max(troi, math.abs(k.z - ghimZ[i]))
			k.x, k.z = 0, ghimZ[i]
		end
	end)
	task.wait(0.6)
	local hp = b.hp
	ask("tap", "Danh")
	check("chém trúng bóng thì trừ máu chung, bóng không tan", until_(function() return b.hp < hp end, 1.5) and #b.clones == 2, ("%d, bóng trôi %.2f mỗi nhịp"):format(hp - b.hp, troi))
	local an = hp - b.hp
	Fight.hold()
	dung(0, 12)
	b.x, b.z = 0, 7
	b.clones[1].x, b.clones[1].z = 0, -25
	ghimZ[1] = -25
	task.wait(0.6)
	hp = b.hp
	ask("tap", "Danh")
	until_(function() return b.hp < hp end, 1.5)
	ghim:Disconnect()
	check("chém con thật ăn gấp đôi chém bóng", an > 0 and math.abs((hp - b.hp) / an - 2) < 0.25, ("%d so với %d"):format(hp - b.hp, an))

	-- pha 3: ba con cùng lao
	b.hp, b.roarDue, b.state, b.untilT = b.maxHp * 0.34, true, "recover", 0
	until_(function() return b.phase == 3 and b.state == "chase" end, 6)
	local lan
	until_(function()
		me().f.invulnUntil = math.huge
		b.poise = C.POISE
		if b.atk and b.atk.name == "BaLao" and not lan then
			lan = may("vach")
		end
		return lan ~= nil
	end, 60)
	check("pha 3: ba vạch lao cùng hiện dưới đất", lan == 3, lan)

	-- phá thế, rồi hạ
	until_(function() return b.state == "chase" end, 8)
	b.state, b.untilT = "recover", Fight.clock() + 9
	b.x, b.z, b.actor = 0, 8, nil -- bóng đang cầm đòn thì con thật cứ đi vòng quanh người: ghim nó lại
	local giuB = game:GetService("RunService").Heartbeat:Connect(function()
		if b.state ~= "dead" then
			b.x, b.z = 0, 8
		end
	end)
	dung(0, 14)
	task.wait(0.6) -- máy người chơi vẽ boss tới chỗ mới rồi mới chém
	b.poise = 0.1
	ask("tap", "Danh")
	check("phá thế: cả ba khựng, bóng vẫn còn", until_(function() return b.state == "stagger" end, 1.5) and may("bong") == 2, b.state)
	task.wait(0.6)
	b.hp = 1
	dung(b.x, b.z + 7)
	ask("tap", "Danh")
	check("hạ được", until_(function() return b.state == "dead" end, 2), b.state)
	giuB:Disconnect()
	check("hạ xong thì bóng tan hết", until_(function() return may("bong") == 0 end, 2), may("bong"))
	task.wait(1.6)
	h = may("hinh", 1)
	check("ngã thì nằm sát đất, không chìm hẳn", h.giua > 0.3 and h.giua < 4, ("thân cách đất %.1f, thấp nhất %.1f"):format(h.giua, h.thap))
end
