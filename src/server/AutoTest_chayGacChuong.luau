-- Autotest Kẻ Gác Chuông bản vẽ lại (art/Map1_Trum.rbxm): hình ráp đúng, tầm đòn khớp chỗ lưỡi hái quét tới, gõ chuông thì choáng.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local B = require(ReplicatedStorage.Shared.BossConfig)

return function(t)
	local check, until_, ask, Fight, Run, p = t.check, t.until_, t.ask, t.Fight, t.Run, t.p
	local rf = Instance.new("RemoteFunction")
	rf.Name, rf.Parent = "ThuGacChuong", ReplicatedStorage
	local function may(...) return rf:InvokeClient(p, ...) end
	local function me() return (Fight.debug())[p] end
	local function boss() local _, b = Fight.debug() return b end
	local cham = game:GetService("ServerStorage").AutoTestRequest:GetAttribute("Cham")
	check("vào ngày 1", until_(function() return Run.stage == "day" end, 70), Run.stage)
	Run.forceBoss = "KeGacChuong"
	Run.toNight()
	check("ra Kẻ Gác Chuông", until_(function() local b = boss() return Run.stage == "night" and b and b.cfg.id == "KeGacChuong" end, 10))
	task.wait(1.5)
	local tam = workspace.SanDau.TamSan.Position
	local function dung(x: number, z: number, lx: number, lz: number)
		Fight.revive(p, CFrame.lookAt(tam + Vector3.new(x, 0, z), tam + Vector3.new(lx, 0, lz)))
		task.wait(0.5)
	end
	Fight.hold()
	dung(0, 14, 0, 0)
	boss().x, boss().z, boss().yaw = 0, 0, math.pi
	task.wait(1.2)
	local h = may("hinh")
	check("hình mới, đủ bộ phận, chân chạm đất", h.phan == 7 and h.union > 20 and math.abs(h.chan) < 0.6, ("%d bộ phận, %d khối gộp, chân %.2f, cao %.1f"):format(h.phan, h.union, h.chan, h.cao))
	check("lúc đầu: áo giáp lành, chuông lành", may("the") == "chuong0 pha1", may("the"))
	if cham then print("[AUTOTEST] CHUP dung") task.wait(cham) end

	-- tầm: đo lưỡi thật ở máy khách, rồi đứng trong / ngoài mép
	for _, name in { "BoChuy", "QuetVong" } do
		local a = B.ATTACKS[name]
		Fight.refill(p)
		dung(0, 14, 0, 0)
		me().f.invulnUntil = math.huge
		task.spawn(function() task.wait(0.15) Fight.force(p, name, 11) end)
		local d = may("do_", name)
		check(name .. ": lưỡi hái phủ hết tầm trúng", d.xa >= a.range and d.gan <= 11, ("lưỡi từ %.1f tới %.1f (khung va chạm, phình hơn hình), tầm %.0f"):format(d.gan, d.xa, a.range))
		check(name .. ": lưỡi quét ngang tầm người, không trượt trên đầu", d.thap < 4.5, ("chỗ thấp nhất cách đất %.1f"):format(d.thap))
		if d.chuong then
			print(("[AUTOTEST] DO CHUONG lệch phải %.1f trước %.1f cao %.1f"):format(d.chuong.X, -d.chuong.Z, d.chuong.Y))
			check("chuông ở đúng chỗ code tính", math.abs(d.chuong.X - B.CHUONG.phai) < 1.5 and math.abs(-d.chuong.Z - B.CHUONG.truoc) < 1.5, tostring(d.chuong))
		end
		for _, r in { { a.range - 0.6, true }, { a.range + 0.8, false } } do
			Fight.hold()
			Fight.refill(p)
			dung(0, 14, 0, 0)
			me().f.invulnUntil = 0
			local hp = me().f.hp
			Fight.force(p, name, r[1])
			task.wait(1.6)
			Fight.hold()
			check(("%s: đứng cách %.1f stud thì %s"):format(name, r[1], r[2] and "trúng" or "không trúng"), (me().f.hp < hp) == r[2], hp - me().f.hp)
		end
	end
	if cham then
		for _, name in { "BoChuy", "QuetVong" } do
			dung(0, 14, 0, 0)
			me().f.invulnUntil = math.huge
			Fight.force(p, name, 11)
			until_(function() return boss().state == "recover" end, 3)
			Fight.paused = true -- đứng hình ở máy chủ, máy khách tự chụp dáng u = 1
			print("[AUTOTEST] CHUP " .. name)
			task.wait(cham)
			Fight.paused = false
		end
	end

	-- gõ chuông bằng đòn đánh thật
	local nut = {}
	Fight.hold()
	Fight.refill(p)
	local b, lan, choang = boss(), 0, 0
	for _ = 1, 9 do
		if choang > 0 then break end
		dung(0, 14, 0, 0)
		Fight.refill(p)
		me().f.invulnUntil = math.huge
		Fight.force(p, "BoChuy", 12)
		until_(function() return boss().state == "recover" end, 3)
		local n = b.bellHits or 0
		ask("tap", "Danh")
		until_(function() return (b.bellHits or 0) ~= n or b.state == "daze" end, 0.8)
		lan += ((b.bellHits or 0) ~= n or b.state == "daze") and 1 or 0
		if (b.bellHits or 0) ~= n and not nut[lan] then
			local mong = "chuong" .. math.min(lan, 3) .. " pha1"
			nut[lan] = until_(function() return may("the") == mong end, 1) and "đúng" or may("the")
		end
		choang += b.state == "daze" and 1 or 0
	end
	check("đánh trúng chuông đủ số lần thì boss choáng", choang == 1 and lan == B.CHUONG.can, ("gõ %d lần, trạng thái %s"):format(lan, b.state))
	check("máy khách thấy boss choáng", until_(function() return may("dang") == "daze" end, 1), may("dang"))
	check("rồi tỉnh lại đánh tiếp", until_(function() return b.state ~= "daze" end, B.CHUONG.choang + 1), b.state)

	check("gõ cái nào chuông nứt thêm nấc đó", nut[1] == "đúng" and nut[2] == "đúng" and nut[3] == "đúng", ("%s, %s, %s"):format(tostring(nut[1]), tostring(nut[2]), tostring(nut[3])))
	check("tỉnh lại thì chuông lành", until_(function() return may("the") == "chuong0 pha1" end, 1), may("the"))
	local BL = require(ReplicatedStorage.Shared.BossLogic)
	for _ = 1, 3 do Fight.toAll("boss", BL.ringBell(b, Fight.clock())[1]) task.wait(0.1) end
	task.wait(B.CHUONG.choang + 1)
	check("ngân lần cuối thì chuông vỡ luôn", may("the") == "chuong3 pha1", may("the"))
	b.hp, b.roarDue, b.state, b.untilT = b.maxHp * 0.4, true, "recover", 0
	me().f.invulnUntil = math.huge
	check("sang pha 2 thì áo rách, giáp toác", until_(function() return b.phase == 2 and may("the") == "chuong3 pha2" end, 6), may("the"))

	-- ngã: nằm xuống đất, không lơ lửng
	me().f.invulnUntil = math.huge
	Fight.hold()
	b.state = "dead"
	task.wait(2.5)
	h = may("hinh")
	check("ngã thì nằm sát đất", h.giua > 0.5 and h.giua < 3.5, ("thấp nhất %.1f, thân ở %.1f"):format(h.chan, h.giua))
	if cham then print("[AUTOTEST] CHUP nga") task.wait(cham) end
end
